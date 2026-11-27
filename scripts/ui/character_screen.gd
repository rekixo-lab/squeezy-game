class_name CharacterScreen
extends Control

# Characters: har character ka card (photo, naam, button). Squeezy Man free; baaki coins se khulte hain.
# Button: SELECTED (abhi wala) / SELECT (khareeda hua) / coin + daam (khareedo).
# Har tab mein kam se kam SLOTS card: asli characters ke baad bache khane "COMING SOON" (Rahul, Nov 2026).
# Ye card dabte nahi (koi khaali screen nahi khulti). Band karna ho to SHOW_COMING_SOON = false.

signal closed
signal open_store
signal changed(id: String)

const HEADER_H := 150.0
const HEADER_COL := Color(0.204, 0.345, 0.992)
const BODY_COL := Color(0.122, 0.157, 0.373)
const CARD := Vector2(318, 470)
const SHOW_COMING_SOON := true
const SLOTS := 4

var hdr: Control
var scroll: ScrollContainer
var grid: GridContainer
var coin_lbl: Label
var gem_lbl: Label
var tab := ""                 # "human" / "animal" (khali = abhi wale character ka)
var tab_row: HBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var base := ColorRect.new()
	base.color = BODY_COL
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)

	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 22)
	scroll.add_child(col)
	col.add_child(_spacer(10))
	col.add_child(_balances())
	tab_row = HBoxContainer.new()            # HUMAN / ANIMALS tab
	tab_row.alignment = BoxContainer.ALIGNMENT_CENTER
	tab_row.add_theme_constant_override("separation", 18)
	col.add_child(tab_row)
	grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 22)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	col.add_child(grid)
	col.add_child(_spacer(40))

	hdr = ColorRect.new()
	hdr.color = HEADER_COL
	hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hdr)
	var title := UIKit.label("CHARACTERS", 64, Color.WHITE, Color(0.1, 0.15, 0.5), 14)
	title.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	title.offset_top = -HEADER_H
	hdr.add_child(title)
	var close := UIKit.tex_button("v2/btn_close.png", "", Vector2.ZERO, Vector2(98, 98))
	close.pressed.connect(func(): closed.emit())
	close.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	close.offset_left = -114
	close.offset_right = -16
	close.offset_top = -HEADER_H + 26
	close.offset_bottom = -HEADER_H + 124
	hdr.add_child(close)

	resized.connect(_layout)
	_layout()
	refresh()


func _layout() -> void:
	var sz := size
	if sz.x <= 0 or sz.y <= 0:
		return
	var safe := UIKit.safe_insets(self)
	hdr.position = Vector2.ZERO
	hdr.size = Vector2(sz.x, safe.top + HEADER_H)
	scroll.position = Vector2(0, safe.top + HEADER_H)
	scroll.size = Vector2(sz.x, sz.y - safe.top - HEADER_H - safe.bottom)


func refresh() -> void:
	coin_lbl.text = StoreScreen._fmt(GameData.coins)
	gem_lbl.text = StoreScreen._fmt(GameData.diamonds)
	if tab == "":
		tab = str(Characters.current().get("type", "human"))
	_build_tabs()
	for ch in grid.get_children():
		ch.queue_free()
	var n := 0
	for c in Characters.LIST:
		if c.get("type", "human") == tab:
			grid.add_child(_card(c))
			n += 1
	if SHOW_COMING_SOON:
		for i in maxi(0, SLOTS - n):
			grid.add_child(_soon_card())


# Aane wala character: dhundhla card + chhota taala (Rahul: "?" nahi), button "COMING SOON" (dabta nahi)
func _soon_card() -> Control:
	var card := Panel.new()
	card.custom_minimum_size = CARD
	card.add_theme_stylebox_override("panel", _box(Color(0.13, 0.16, 0.42), Color(0.27, 0.31, 0.7), 34, 5))
	var lock := UIKit.image(card, "v2/lock.png", Vector2(CARD.x - 88, 22), Vector2(62, 62))
	lock.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var b := UIKit.text_button("purple", "COMING SOON", Vector2(266, 74), 30)
	b.disabled = true
	b.modulate = Color(0.8, 0.8, 0.9)
	b.position = Vector2((CARD.x - 266) / 2.0, 388)
	card.add_child(b)
	return card


# HUMAN / ANIMALS: chuna hua tab chamakdaar (peela), doosra purple
func _build_tabs() -> void:
	for ch in tab_row.get_children():
		ch.queue_free()
	for t in [["human", "HUMAN"], ["animal", "ANIMALS"]]:
		var on: bool = tab == t[0]
		var b := UIKit.text_button("yellow" if on else "purple", t[1], Vector2(300, 84), 40)
		b.pressed.connect(func():
			if tab != t[0]:
				tab = t[0]
				refresh())
		tab_row.add_child(b)


# ---------- upar: kitne coins / diamonds ----------
func _balances() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	coin_lbl = _balance_pill(row, "v2/coin.png")
	gem_lbl = _balance_pill(row, "v2/gem.png")
	return row


func _balance_pill(parent: Control, icon: String) -> Label:
	var p := Control.new()
	p.custom_minimum_size = Vector2(300, 86)
	parent.add_child(p)
	var bg := Panel.new()
	bg.add_theme_stylebox_override("panel", _box(Color(0.42, 0.1, 0.78), Color.WHITE, 43, 4))
	bg.position = Vector2(30, 10)
	bg.size = Vector2(270, 66)
	p.add_child(bg)
	var ic := UIKit.image(p, icon, Vector2(0, 2), Vector2(82, 82))       # sikka / diamond
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if icon == "v2/gem.png":
		ic.position.x = 12           # diamond thoda daayein (Rahul)
	var l := UIKit.label("0", 40, Color.WHITE, UIKit.PURPLE_DARK, 10)
	l.position = Vector2(90, 13)
	l.size = Vector2(200, 60)
	p.add_child(l)
	return l


# ---------- ek character ka card ----------
func _card(c: Dictionary) -> Control:
	var selected: bool = GameData.character == c.id
	var owned := Characters.owned(c.id)
	var card := Panel.new()
	card.custom_minimum_size = CARD
	var border := Color(1.0, 0.82, 0.2) if selected else Color(0.36, 0.42, 0.95)
	card.add_theme_stylebox_override("panel", _box(Color(0.17, 0.21, 0.52), border, 34, 7 if selected else 5))

	# photo: card ke upar wale hisse mein, aspect same
	var tex: Texture2D = UIKit.tex(c.portrait)
	var box := Rect2(14, 14, CARD.x - 28, 320)
	var k := minf(box.size.x / tex.get_width(), box.size.y / tex.get_height())
	var ps := Vector2(tex.get_width(), tex.get_height()) * k
	var photo := UIKit.image(card, c.portrait, box.position + Vector2((box.size.x - ps.x) / 2.0, box.size.y - ps.y), ps)
	if not owned:
		photo.modulate = Color(0.75, 0.75, 0.85)      # band wala thoda feeka

	var name_l := UIKit.label(c.name, 40, Color.WHITE, UIKit.PURPLE_DARK, 12)
	name_l.position = Vector2(0, 334)
	name_l.size = Vector2(CARD.x, 50)
	card.add_child(name_l)

	var bsize := Vector2(266, 74)
	var b: TextureButton
	if selected:
		b = UIKit.text_button("yellow", "SELECTED", bsize, 34)
		b.disabled = true
	elif owned:
		b = UIKit.text_button("green", "SELECT", bsize, 38)
		b.pressed.connect(_select.bind(c.id))
	else:
		var gems := int(c.diamonds) > 0
		b = UIKit.text_button("purple", "      " + StoreScreen._fmt(int(c.diamonds) if gems else int(c.coins)), bsize, 36)
		var ic := UIKit.image(b, "v2/gem.png" if gems else "v2/coin.png", Vector2(18, 9), Vector2(54, 54))
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		b.pressed.connect(_buy.bind(c))
	b.position = Vector2((CARD.x - bsize.x) / 2.0, 388)
	card.add_child(b)
	return card


func _select(id: String) -> void:
	GameData.character = id
	GameData.save_data()
	changed.emit(id)
	refresh()


func _buy(c: Dictionary) -> void:
	# daam coins ya diamonds mein (Characters.LIST)
	var gems := int(c.diamonds) > 0
	var price := int(c.diamonds) if gems else int(c.coins)
	var have: int = GameData.diamonds if gems else GameData.coins
	var unit := "diamonds" if gems else "coins"
	if have < price:
		if gems:
			# diamonds Shop mein coins se milte hain
			var m := ModalBox.open(self, "NOT ENOUGH\nDIAMONDS", "You need %s more diamonds." % StoreScreen._fmt(price - have))
			m.add_button("green", "GET DIAMONDS", func():
				m.close()
				open_store.emit())
			m.add_button("purple", "OK", m.close)
		else:
			# coins sirf levels khel kar milte hain
			var m := ModalBox.open(self, "NOT ENOUGH\nCOINS", "You need %s more coins.\nPlay levels to earn more coins!" % StoreScreen._fmt(price - have))
			m.add_button("green", "OK", m.close)
		return
	var m := ModalBox.open(self, "BUY %s?" % c.name.to_upper(), "%s %s" % [StoreScreen._fmt(price), unit])
	m.add_button("green", "BUY", func():
		m.close()
		if gems:
			GameData.diamonds -= price
		else:
			GameData.coins -= price
		if not GameData.owned_chars.has(c.id):
			GameData.owned_chars.append(c.id)
		Audio.play("coin")
		_select(c.id))
	m.add_button("purple", "CANCEL", m.close)


func _box(bg: Color, border: Color, radius: int, border_w: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0, 0, 0, 0.3)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 6)
	return sb


func _spacer(h: float) -> Control:
	var s := Control.new()
	s.custom_minimum_size = Vector2(0, h)
	return s
