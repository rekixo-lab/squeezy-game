class_name ConfettiRain
extends Control

# Jeetne par poori screen par upar se girte rangeen kaagaz (Rahul ki tasveer jaisa, Nov 2026):
#  - chamakdaar mudi / ainthi hui pattiyaan (ribbon): ek kinaara roshan, doosra chhaaya mein
#  - jamuni tikone (tri)
#  - chhote chaukor tukde (chip)
# Lehraate, ghoomte aur palatte hue girte hain, phir dheere se gaayab.
# Sirf drawing hai (koi texture nahi), touch ko rokta nahi. Jeet ka EKLAUTA confetti (3D wala hata diya).

# Tasveer wale rang: laal, gulabi, aasmani neela, sunehra peela
const RIBBON_COLORS := [Color("e8232f"), Color("f58db6"), Color("2bb3e6"), Color("f5b51b"), Color("e8232f")]
const TRI_COLORS := [Color("93307f"), Color("a8327f"), Color("7d2a8c")]
const DURATION := 4.0
const SEG := 5                  # patti ke kitne hisse (mod / ainthan smooth dikhe)

var pieces: Array = []
var t := 0.0


static func play(parent: Control, amount: int = 120) -> ConfettiRain:
	var c := ConfettiRain.new()
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c._spawn(amount)
	return c


func _spawn(amount: int) -> void:
	var w := maxf(size.x, 720.0)
	var rng := RandomNumberGenerator.new()
	rng.randomize()
	for i in amount:
		var r := rng.randi_range(0, 9)          # 0-5 patti, 6-7 tikona, 8-9 chaukor
		var kind := "ribbon" if r <= 5 else ("tri" if r <= 7 else "chip")
		var cols: Array = TRI_COLORS if kind == "tri" else RIBBON_COLORS
		pieces.append({
			"x": rng.randf_range(-20.0, w + 20.0),
			"y": rng.randf_range(-700.0, -20.0),          # upar se, alag-alag der se
			"vy": rng.randf_range(240.0, 400.0),
			"sway": rng.randf_range(20.0, 55.0),
			"sway_f": rng.randf_range(1.5, 3.2),
			"ph": rng.randf_range(0.0, TAU),
			"rot": rng.randf_range(0.0, TAU),
			"spin": rng.randf_range(-3.0, 3.0),
			"flip_f": rng.randf_range(3.0, 7.0),           # palatna (3D jaisa) kitni tezi se
			"kind": kind,
			"len": rng.randf_range(34.0, 50.0) if kind == "ribbon" else rng.randf_range(16.0, 24.0),
			"wid": rng.randf_range(17.0, 24.0),
			"bend": rng.randf_range(-0.45, 0.45),           # patti kitni mudi hai
			"twist": rng.randf_range(0.8, 2.2),             # patti kitni ainthi hai
			"col": cols[rng.randi_range(0, cols.size() - 1)],
		})


func _process(delta: float) -> void:
	t += delta
	for p in pieces:
		p.y += p.vy * delta
		p.rot += p.spin * delta
	queue_redraw()
	if t > DURATION:
		queue_free()


func _draw() -> void:
	var fade := clampf((DURATION - t) / 0.8, 0.0, 1.0)     # aakhri 0.8 sec mein dheere gaayab
	for p in pieces:
		if p.y < -80.0 or p.y > size.y + 80.0:
			continue
		var pos := Vector2(p.x + sin(t * p.sway_f + p.ph) * p.sway, p.y)
		var flip := cos(t * p.flip_f + p.ph)                   # -1..1: palatna
		# Palatne par patla dikhta hai (3D jaisa); peeth (flip < 0) par roshni doosri taraf
		draw_set_transform(pos, p.rot, Vector2(1.0, maxf(absf(flip), 0.45)))
		var base: Color = p.col
		var lit := base.lightened(0.38)
		var dark := base.darkened(0.3)
		if flip < 0.0:
			var tmp := lit
			lit = dark
			dark = tmp
		lit.a = fade
		dark.a = fade
		base.a = fade
		match p.kind:
			"ribbon":
				_ribbon(p, base, lit, dark)
			"tri":
				var s: float = p.len
				draw_polygon(PackedVector2Array([Vector2(0, -s * 0.6), Vector2(s * 0.55, s * 0.4), Vector2(-s * 0.55, s * 0.4)]),
					PackedColorArray([lit, base, dark]))
			"chip":
				var s2: float = p.len * 0.5
				draw_polygon(PackedVector2Array([Vector2(-s2, -s2), Vector2(s2, -s2), Vector2(s2, s2), Vector2(-s2, s2)]),
					PackedColorArray([lit, base, dark, base]))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)


# Mudi + ainthi patti: lambai mein SEG hisse; har jagah chaudai ainthan ke hisaab se ghatti-badhti hai,
# upar wala kinaara roshan, neeche wala chhaaya mein. Ainthan palatne par roshni-chhaaya badal jaati hai.
func _ribbon(p: Dictionary, base: Color, lit: Color, dark: Color) -> void:
	var L: float = p.len
	var W: float = p.wid
	var prev_a := Vector2.ZERO
	var prev_b := Vector2.ZERO
	var prev_c := 1.0
	for i in SEG + 1:
		var u := float(i) / SEG                                 # 0..1 lambai par
		var x := (u - 0.5) * L
		var y: float = p.bend * L * (u - 0.5) * (u - 0.5) * 2.0  # mod (parabola)
		var c := cos(u * p.twist + t * 2.0 + p.ph)               # ainthan
		var half := W * 0.5 * maxf(absf(c), 0.4)
		var a := Vector2(x, y - half)
		var b := Vector2(x, y + half)
		if i > 0:
			var top := lit if c * prev_c > 0.0 and c > 0.0 else base
			var bot := dark if c > 0.0 else base.darkened(0.15)
			draw_polygon(PackedVector2Array([prev_a, a, b, prev_b]), PackedColorArray([top, top, bot, bot]))
		prev_a = a
		prev_b = b
		prev_c = c
