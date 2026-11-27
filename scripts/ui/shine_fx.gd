class_name ShineFX
extends Control

# Shop ke bags mein bhare coins / diamonds par chamak: chhote taare jhilmilate hain
# (jagah badalte rehte hain). Bags apni jagah sthir rehte hain (Rahul). Sirf dikhne par chalta hai.

var tint := Color(0.75, 0.95, 1.0)     # taare ka rang (diamond = neela-safed, coin = sunehra)
var count := 4                          # ek saath kitne taare
var targets: Array = []                 # bags (TextureRect): taare inke upar wale hisse (coins/diamonds) mein

var _t := 0.0
var _stars: Array = []                  # [pos, age, life, size]


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_t = randf() * 10.0
	for i in count:
		_stars.append(_new_star(randf()))       # shuru mein alag-alag umar


func _new_star(age_frac := 0.0) -> Array:
	var life := randf_range(0.9, 1.6)
	var p := Vector2(randf_range(0.18, 0.82) * size.x, randf_range(0.12, 0.7) * size.y)
	if not targets.is_empty():
		# kisi ek bag ka munh (jahan coins / diamonds dikhte hain): upar ka ~40%, beech ki taraf
		var b: Control = targets.pick_random()
		p = b.position + Vector2(randf_range(0.28, 0.72) * b.size.x, randf_range(0.08, 0.38) * b.size.y)
	return [p, life * age_frac, life, randf_range(14.0, 24.0)]


func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_t += delta
	for s in _stars:
		s[1] += delta
		if s[1] >= s[2]:
			var n := _new_star()
			s[0] = n[0]; s[1] = 0.0; s[2] = n[2]; s[3] = n[3]
	queue_redraw()


func _draw() -> void:
	for s in _stars:
		var f: float = s[1] / s[2]
		var k := sin(f * PI)                  # 0 -> 1 -> 0
		var c: Vector2 = s[0]
		var r: float = s[3] * (0.4 + 0.6 * k)
		var pts := PackedVector2Array()
		for j in 8:
			var a := j * PI / 4.0 + f * 0.6     # dheere ghoomta
			var rr := r if j % 2 == 0 else r * 0.2
			pts.append(c + Vector2(cos(a), sin(a)) * rr)
		draw_circle(c, r * 0.55, Color(tint.r, tint.g, tint.b, 0.25 * k))   # halki roshni
		draw_colored_polygon(pts, Color(1, 1, 1, k))
		draw_circle(c, 2.0 + 1.5 * k, Color(1, 1, 1, k))
