class_name HomeScreen
extends Control

# Pehli screen: SQUEEZY GAME logo, barrel pe baitha hero, Play, Settings, Character, Trophy (levels), coins
# Layout: background + logo/barrel/hero ek "scene" mein hain jo poori screen "cover" karta hai
# (lambe phone par bhi), aur buttons kinaaron se anchor hain (coin bar upar, Play neeche,
# gear/character/trophy daayein), notch ke hisaab se.

signal play
signal open_settings
signal open_levels
signal open_shop       # character button (5 characters, baad mein)
signal open_store      # coin bar ka (+): coins / diamonds Store

## Character button = Character screen (Characters.LIST), coin bar ka "+" = Shop (diamonds coins se).
## Mail button hata diya (naye design mein nahi tha, Rahul Nov 2026).
const SHOW_SHOP := true

const MARGIN := 10.0
const PLAY_SIZE := Vector2(486.7, 158)
const PLAY_BOTTOM_GAP := 64.0      # Play ke neeche (Level N label ke liye) jagah
const SIDE_BTN := Vector2(120, 120)

# 720x1280 design frame mein jagah (home_bg.jpg ka pillar: beech x~341, upar y~905)
const LOGO_RECT := Rect2(125, 118, 470, 197)   # coin bar ke neeche
# Barrel bilkul pillar ke beech (x 343) aur pillar ki upari sataah par khada.
# Hero ka dhad (image ki chaudai ka ~43%) barrel ke beech; uske pair daayein nikle rehte hain.
const BARREL_RECT := Rect2(193, 710, 300, 238)   # pillar ke dhakkan par thoda saamne (Rahul)
const HERO_RECT := Rect2(147, 374, 410, 422)    # thoda bada; hips barrel ke dhakkan par, thoda baayein (Rahul)

var coin_bar: CoinBar
var level_label: Label
var scene: Control
var hero: TextureRect
var logo: TextureRect
var sparkles: Sparkles
var play_b: TextureButton
var gear: TextureButton
var character: TextureButton
var lvl: TextureButton
var t := 0.0


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UIKit.gradient_bg(self, Color("00c1fd"), Color("fc71dd"))

	# Background + logo + barrel + hero: sab 720x1280 design units mein, _layout() ise cover-scale karta hai
	scene = Control.new()
	scene.size = Vector2(UIKit.W, UIKit.H)
	scene.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scene)
	UIKit.image(scene, "v2/home_bg.jpg", Vector2.ZERO, scene.size)
	UIKit.image(scene, "v2/barrel.png", BARREL_RECT.position, BARREL_RECT.size)
	hero = UIKit.image(scene, "v2/hero.png", HERO_RECT.position, HERO_RECT.size)   # bina animation (Rahul)
	logo = UIKit.image(scene, "v2/logo.png", LOGO_RECT.position, LOGO_RECT.size)
	logo.pivot_offset = LOGO_RECT.size / 2.0

	sparkles = Sparkles.new()
	sparkles.size = scene.size
	scene.add_child(sparkles)

	play_b = UIKit.tex_button("v2/btn_play.png", "", Vector2.ZERO, PLAY_SIZE)
	play_b.pressed.connect(func(): play.emit())
	add_child(play_b)
	gear = UIKit.tex_button("v2/btn_settings.png", "", Vector2.ZERO, SIDE_BTN)
	gear.pressed.connect(func(): open_settings.emit())
	add_child(gear)
	character = UIKit.tex_button("v2/btn_character.png", "", Vector2.ZERO, SIDE_BTN)
	character.pressed.connect(func(): open_shop.emit())
	character.visible = SHOW_SHOP
	add_child(character)
	lvl = UIKit.tex_button("v2/btn_trophy.png", "", Vector2.ZERO, SIDE_BTN)
	lvl.pressed.connect(func(): open_levels.emit())
	add_child(lvl)

	coin_bar = CoinBar.new(true, SHOW_SHOP)
	coin_bar.plus_pressed.connect(func(): open_store.emit())
	add_child(coin_bar)

	level_label = UIKit.label("", 34, Color.WHITE, UIKit.PURPLE_DARK, 10)
	level_label.size = Vector2(400, 50)
	add_child(level_label)

	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var sz := size
	if sz.x <= 0 or sz.y <= 0:
		return
	var safe := UIKit.safe_insets(self)
	var cv := UIKit.cover(sz)
	var s: float = cv.scale
	var off: Vector2 = cv.offset
	scene.position = off
	scene.scale = Vector2(s, s)

	# Upar: coin bar (notch ke neeche, daayein)
	coin_bar.position = Vector2(sz.x - safe.right - coin_bar.size.x - MARGIN, safe.top + MARGIN)

	# Neeche: Play + "Level N"
	var play_y: float = sz.y - safe.bottom - PLAY_BOTTOM_GAP - PLAY_SIZE.y
	play_b.position = Vector2((sz.x - PLAY_SIZE.x) / 2.0, play_y)
	level_label.position = Vector2((sz.x - level_label.size.x) / 2.0, play_y + PLAY_SIZE.y - 2.0)

	# Daayein: settings / trophy / character ek ke neeche ek.
	# Coin bar ke neeche aur Play ke upar hi rahein.
	var right_x: float = sz.x - safe.right - MARGIN
	var top_min: float = coin_bar.position.y + coin_bar.size.y + 16.0
	var y := maxf(off.y + 430.0 * s, top_min)
	for b in [gear, lvl, character]:
		if not b.visible:
			continue
		b.position = Vector2(right_x - b.size.x, minf(y, play_y - b.size.y - 12.0))
		y += b.size.y + 10.0


func _process(delta: float) -> void:
	if not visible:
		return
	t += delta
	# Logo dheere se phoolta hai (hero sthir rehta hai)
	var k := 1.0 + 0.025 * sin(t * 2.0)
	logo.scale = Vector2(k, k)


func refresh() -> void:
	coin_bar.refresh()
	level_label.text = "Level %d" % GameData.unlocked


# Logo ke aas-paas timtimate taare (design units, scene ke saath scale hote hain)
class Sparkles extends Control:
	const SPOTS := [Vector2(74.6, 120.5), Vector2(650.0, 300.0), Vector2(560.0, 470.0), Vector2(85.9, 430.0)]
	var t := 0.0

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE

	func _process(delta: float) -> void:
		t += delta
		queue_redraw()

	func _draw() -> void:
		for i in SPOTS.size():
			var k := 0.5 + 0.5 * sin(t * 2.2 + i * 1.7)
			var c: Vector2 = SPOTS[i]
			var r := 7.0 + 10.0 * k
			var pts := PackedVector2Array()
			for j in 8:
				var a := j * PI / 4.0
				var rr := r if j % 2 == 0 else r * 0.22
				pts.append(c + Vector2(cos(a), sin(a)) * rr)
			draw_colored_polygon(pts, Color(1, 1, 1, 0.35 + 0.65 * k))
			draw_circle(c, 2.5 + 2.0 * k, Color(1, 1, 1, 0.5 * k))
