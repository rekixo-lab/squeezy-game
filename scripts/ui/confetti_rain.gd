class_name ConfettiRain
extends Control

# Jeetne par poori screen par upar se girte rangeen kaagaz (Rahul ka example): patli pattiyaan,
# mude hue (curl) tukde, gol bindiyaan. Lehraate, ghoomte aur palatte hue girte hain, phir dheere se gaayab.
# Sirf drawing hai (koi texture nahi), touch ko rokta nahi.

const COLORS := [Color("e8202f"), Color("8b3fd1"), Color("1fa9e8"), Color("ffd21f"), Color("22c35a"),
	Color("ff7fb0"), Color("9be05a"), Color("ff3d9a")]
const DURATION := 4.0

var pieces: Array = []
var t := 0.0


static func play(parent: Control, amount: int = 140) -> ConfettiRain:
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
		var kind := rng.randi_range(0, 9)      # 0-5 patti, 6-7 curl, 8-9 bindi
		pieces.append({
			"x": rng.randf_range(-20.0, w + 20.0),
			"y": rng.randf_range(-700.0, -20.0),          # upar se, alag-alag der se
			"vy": rng.randf_range(260.0, 430.0),
			"sway": rng.randf_range(20.0, 60.0),
			"sway_f": rng.randf_range(1.5, 3.5),
			"ph": rng.randf_range(0.0, TAU),
			"rot": rng.randf_range(0.0, TAU),
			"spin": rng.randf_range(-4.0, 4.0),
			"flip_f": rng.randf_range(4.0, 9.0),           # palatna (3D jaisa) kitni tezi se
			"kind": "strip" if kind <= 5 else ("curl" if kind <= 7 else "dot"),
			"len": rng.randf_range(38.0, 62.0),
			"wid": rng.randf_range(15.0, 22.0),
			"col": COLORS[rng.randi_range(0, COLORS.size() - 1)],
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
		if p.y < -60.0 or p.y > size.y + 60.0:
			continue
		var pos := Vector2(p.x + sin(t * p.sway_f + p.ph) * p.sway, p.y)
		var flip := cos(t * p.flip_f + p.ph)                   # -1..1: patti ka palatna
		var col: Color = p.col
		col = col.darkened(0.25 * (1.0 - absf(flip)))         # palatte waqt peeth thodi gehri
		col.a = fade
		draw_set_transform(pos, p.rot, Vector2(1.0, maxf(absf(flip), 0.35)))
		match p.kind:
			"strip":
				draw_rect(Rect2(-p.len / 2.0, -p.wid / 2.0, p.len, p.wid), col)
			"curl":
				draw_arc(Vector2.ZERO, p.len * 0.45, -0.3, PI * 0.75, 10, col, p.wid * 0.9, true)
			"dot":
				draw_set_transform(pos, 0.0, Vector2.ONE)
				draw_circle(Vector2.ZERO, p.wid * 0.75, col)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
