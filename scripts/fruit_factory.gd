class_name FruitFactory
extends RefCounted

# Har fruit 1 unit lamba banta hai, origin neeche. Agar models/<naam>.glb mile to wahi use hota hai.
# 20 fruits: Apple, Mango, Banana, Orange, Grapes, Watermelon, Pineapple, Strawberry, Cherry, Coconut,
# Papaya, Guava, Pomegranate, Peach, Kiwi, Dragon Fruit, Pear, Lemon, Blueberry, Lychee
#
# v2 (Nov 2026): fruits ab asli shape mein bante hain. Body = profile (r, y) ko ghuma kar (lathe),
# rang vertex colors se (gradient, dhaariyan, chitte, beej), patte/dandi alag mesh. Sab code se,
# koi texture file nahi (mobile par halka).
const KINDS := ["seb", "aam", "kela", "santra", "angoor", "tarbooz", "anaras", "strawberry", "cherry", "nariyal",
	"papita", "amrood", "anar", "peach", "kiwi", "dragon", "nashpati", "nimbu", "blueberry", "lychee"]

const SKIN := {
	"seb": Color(0.85, 0.08, 0.1), "santra": Color(1.0, 0.55, 0.05), "kela": Color(1.0, 0.85, 0.15),
	"aam": Color(1.0, 0.7, 0.1), "baingan": Color(0.35, 0.12, 0.45), "tarbooz": Color(0.15, 0.5, 0.15),
	"anaras": Color(0.85, 0.6, 0.15), "angoor": Color(0.45, 0.15, 0.5), "strawberry": Color(0.9, 0.1, 0.15),
	"nimbu": Color(0.85, 0.95, 0.2), "kaddu": Color(1.0, 0.5, 0.05), "nariyal": Color(0.45, 0.28, 0.12),
	"papita": Color(0.9, 0.7, 0.2), "cherry": Color(0.75, 0.02, 0.12), "amrood": Color(0.62, 0.82, 0.3),
	"anar": Color(0.72, 0.08, 0.15), "peach": Color(1.0, 0.62, 0.42), "kiwi": Color(0.5, 0.36, 0.17),
	"dragon": Color(0.95, 0.2, 0.55), "nashpati": Color(0.78, 0.86, 0.28), "blueberry": Color(0.22, 0.27, 0.62),
	"lychee": Color(0.86, 0.2, 0.3),
}
const JUICE := {
	"seb": Color(0.95, 0.9, 0.7), "santra": Color(1.0, 0.6, 0.1), "kela": Color(1.0, 0.95, 0.7),
	"aam": Color(1.0, 0.75, 0.1), "baingan": Color(0.9, 0.9, 0.75), "tarbooz": Color(0.95, 0.2, 0.3),
	"anaras": Color(1.0, 0.9, 0.3), "angoor": Color(0.6, 0.2, 0.6), "strawberry": Color(0.95, 0.15, 0.25),
	"nimbu": Color(0.95, 1.0, 0.5), "kaddu": Color(1.0, 0.6, 0.15), "nariyal": Color(0.98, 0.98, 0.95),
	"papita": Color(1.0, 0.5, 0.2), "cherry": Color(0.7, 0.05, 0.15), "amrood": Color(0.98, 0.72, 0.72),
	"anar": Color(0.85, 0.05, 0.2), "peach": Color(1.0, 0.75, 0.4), "kiwi": Color(0.5, 0.8, 0.15),
	"dragon": Color(0.98, 0.97, 0.94), "nashpati": Color(0.96, 0.95, 0.8), "blueberry": Color(0.32, 0.12, 0.45),
	"lychee": Color(0.98, 0.97, 0.92),
}
const GREEN := Color(0.2, 0.6, 0.15)
const LEAF := Color(0.18, 0.62, 0.16)
const LEAF_TIP := Color(0.45, 0.85, 0.2)
const BROWN := Color(0.4, 0.25, 0.1)

static var _mats := {}


static func build(kind: String) -> Node3D:
	var path := "res://models/%s.glb" % kind
	if ResourceLoader.exists(path):
		return load(path).instantiate()

	var r := Node3D.new()
	match kind:
		"seb": _apple(r)
		"santra": _orange(r)
		"aam": _mango(r)
		"nimbu": _lemon(r)
		"tarbooz": _watermelon(r)
		"kela": _banana(r)
		"anaras": _pineapple(r)
		"angoor": _grapes(r)
		"strawberry": _strawberry(r)
		"cherry": _cherry(r)
		"nariyal": _coconut(r)
		"papita": _papaya(r)
		"amrood": _guava(r)
		"anar": _pomegranate(r)
		"peach": _peach(r)
		"kiwi": _kiwi(r)
		"dragon": _dragon(r)
		"nashpati": _pear(r)
		"blueberry": _blueberry(r)
		"lychee": _lychee(r)
		_:
			var c: Color = SKIN.get(kind, Color.WHITE)
			_add(r, _lathe(_ellipse_prof(0.5, 1.0), func(_p, _a, _t): return c), 0.4)
	return r


# =====================================================================
# Fruits
# =====================================================================

static func _apple(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.09), Vector2(0.17, 0.02), Vector2(0.34, 0.03), Vector2(0.45, 0.13),
		Vector2(0.51, 0.32), Vector2(0.52, 0.52), Vector2(0.49, 0.7), Vector2(0.42, 0.82), Vector2(0.31, 0.88),
		Vector2(0.18, 0.86), Vector2(0.07, 0.8), Vector2(0, 0.77)], 26)
	var red := Color(0.86, 0.06, 0.1)
	var blush := Color(1.0, 0.55, 0.2)
	_add(r, _lathe(prof, func(p: Vector3, a: float, t: float):
		# ek taraf peela-naarangi jhalak, upar thoda halka, khadi halki dhaariyan
		var side := clampf(cos(a - 0.6) * 0.8, 0.0, 1.0) * smoothstep(0.25, 0.75, t) * 0.45
		var streak := 0.06 * sin(a * 23.0 + sin(p.y * 9.0) * 2.0)
		return red.lerp(blush, side).lightened(maxf(streak, 0.0)).darkened(maxf(-streak, 0.0) + (1.0 - t) * 0.15)), 0.28)
	_stem(r, [Vector3(0, 0.76, 0), Vector3(0.02, 0.9, 0), Vector3(0.07, 1.0, 0)], 0.028)
	_leaf(r, Vector3(0.06, 0.93, 0), Vector3(-20, 0, -70), 0.3, 0.14)


static func _orange(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.04), Vector2(0.22, 0.01), Vector2(0.41, 0.1), Vector2(0.5, 0.3),
		Vector2(0.51, 0.5), Vector2(0.49, 0.71), Vector2(0.41, 0.87), Vector2(0.23, 0.97), Vector2(0.07, 0.975),
		Vector2(0, 0.965)], 24)
	var c := Color(1.0, 0.52, 0.04)
	_add(r, _lathe(prof, func(p: Vector3, a: float, t: float):
		# chhilke ke chhote gaddhe (chitte) + neeche thoda gehra
		var n := _hash(floor(a * 30.0), floor(p.y * 40.0))
		return c.darkened(0.08 * n + (1.0 - t) * 0.12).lightened(t * 0.06), 48), 0.38)
	_star(r, Vector3(0, 0.965, 0), 5, 0.07, Color(0.3, 0.5, 0.12))
	_stem(r, [Vector3(0, 0.96, 0), Vector3(0, 1.0, 0)], 0.022, Color(0.35, 0.45, 0.15))


static func _mango(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.02), Vector2(0.2, 0.03), Vector2(0.36, 0.13), Vector2(0.44, 0.31),
		Vector2(0.45, 0.52), Vector2(0.41, 0.72), Vector2(0.31, 0.87), Vector2(0.16, 0.96), Vector2(0, 0.98)], 24)
	var green := Color(0.5, 0.72, 0.15)
	var yellow := Color(1.0, 0.76, 0.1)
	var red := Color(0.95, 0.32, 0.12)
	var m := _lathe(prof, func(p: Vector3, _a: float, t: float):
		var c := green.lerp(yellow, smoothstep(0.0, 0.55, t))
		return c.lerp(red, clampf(p.x * 2.2, 0.0, 1.0) * smoothstep(0.35, 0.9, t) * 0.8), 40,
		func(p: Vector3) -> Vector3:
			# kidney shape: thoda mudaa hua aur chapta
			return Vector3(p.x + 0.1 * sin(p.y * PI) - 0.05, p.y, p.z * 0.8))
	_add(r, m, 0.3)
	_stem(r, [Vector3(0.0, 0.96, 0), Vector3(0.02, 1.02, 0)], 0.025)
	_leaf(r, Vector3(0.0, 0.99, 0), Vector3(0, 30, -65), 0.32, 0.12)


static func _lemon(r: Node3D) -> void:
	# lamba axis seedha banao, phir leta do (x ki taraf)
	var prof := _cr([Vector2(0, 0), Vector2(0.06, 0.04), Vector2(0.22, 0.15), Vector2(0.38, 0.33),
		Vector2(0.47, 0.52), Vector2(0.5, 0.68), Vector2(0.47, 0.84), Vector2(0.38, 1.03), Vector2(0.22, 1.21),
		Vector2(0.06, 1.32), Vector2(0, 1.36)], 26)
	var c := Color(0.98, 0.9, 0.18)
	var m := _lathe(prof, func(p: Vector3, a: float, _t: float):
		return c.darkened(0.07 * _hash(floor(a * 28.0), floor(p.y * 30.0))), 40,
		func(p: Vector3) -> Vector3:
			return Vector3(p.y - 0.68, p.x + 0.5, p.z))
	_add(r, m, 0.32)


static func _watermelon(r: Node3D) -> void:
	var prof := _ellipse_prof(0.5, 1.45, 28)
	var dark := Color(0.08, 0.32, 0.1)
	var light := Color(0.42, 0.72, 0.28)
	var m := _lathe(prof, func(p: Vector3, a: float, _t: float):
		# lehraati gehri dhaariyan (lambe axis ke saath)
		var s := sin(a * 8.0 + sin(p.y * 10.0 + a * 2.0) * 0.55)
		return light.lerp(dark, smoothstep(-0.15, 0.25, s)), 72,
		func(p: Vector3) -> Vector3:
			return Vector3(p.y - 0.725, p.x + 0.5, p.z))
	_add(r, m, 0.35)
	_stem(r, [Vector3(-0.72, 0.52, 0), Vector3(-0.8, 0.56, 0)], 0.03, Color(0.45, 0.4, 0.15))


static func _banana(r: Node3D) -> void:
	var yellow := Color(1.0, 0.84, 0.18)
	var tipc := Color(0.35, 0.25, 0.1)
	# 3 kele, ek taraf (dandi wala sira) mil jaate hain, doosri taraf phail jaate hain
	var R := 0.7
	var top := Vector3(0, 0.17 + R * (1.0 - cos(1.05)), R * sin(1.05))
	for i in 3:
		var bx := -0.27 + i * 0.27
		var pts := PackedVector3Array()
		var rad := PackedFloat32Array()
		var n := 18
		for k in n:
			var t := k / float(n - 1)
			var a := lerpf(-1.05, 1.05, t)
			var pos := Vector3(bx * (1.0 - t * 0.85), 0.17 + R * (1.0 - cos(a)) + absf(bx) * 0.15 * (1.0 - t), R * sin(a))
			pts.append(pos)
			rad.append(0.17 * pow(sin(PI * clampf(t * 0.9 + 0.05, 0.0, 1.0)), 0.4))
		var m := _tube(pts, rad, 10, func(t: float, th: float):
			var c := yellow.darkened(0.08 * absf(sin(th * 2.5)))   # halki dhaar (5 kone)
			if t < 0.06 or t > 0.95:
				return tipc
			return c.lerp(Color(0.6, 0.75, 0.2), smoothstep(0.85, 0.95, t) * 0.6))
		_add(r, m, 0.38)
	# milne wali jagah se mota danthal upar-aage
	_stem(r, [top - Vector3(0, 0.04, 0.04), top + Vector3(0, 0.1, 0.06), top + Vector3(0, 0.17, 0.05)], 0.06, Color(0.5, 0.45, 0.18))


static func _pineapple(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.0), Vector2(0.28, 0.01), Vector2(0.39, 0.1), Vector2(0.42, 0.3),
		Vector2(0.41, 0.48), Vector2(0.35, 0.63), Vector2(0.2, 0.71), Vector2(0, 0.72)], 30)
	var gold := Color(0.95, 0.66, 0.12)
	var edge := Color(0.42, 0.24, 0.06)
	var greenish := Color(0.6, 0.62, 0.15)
	_add(r, _lathe(prof, func(p: Vector3, a: float, t: float):
		# heere jaisa jaal (aankhein)
		var u := a / TAU * 11.0
		var v := p.y * 13.0
		var d1 := absf(fposmod(u + v * 0.5, 1.0) - 0.5)
		var d2 := absf(fposmod(u - v * 0.5, 1.0) - 0.5)
		var line := 1.0 - smoothstep(0.03, 0.09, minf(d1, d2))
		var base := gold.lerp(greenish, (1.0 - t) * 0.5).lightened((d1 + d2) * 0.25)
		return base.lerp(edge, line * 0.85), 64), 0.5)
	# taaj (crown): patte do parat mein
	for k in 9:
		var ang := TAU * k / 9.0
		_blade(r, Vector3(cos(ang) * 0.06, 0.68, sin(ang) * 0.06), ang, 0.8, 0.42, 0.09, 0.14, LEAF, LEAF_TIP)
	for k in 6:
		var ang := TAU * (k + 0.5) / 6.0
		_blade(r, Vector3(0, 0.7, 0), ang, 0.35, 0.5, 0.08, 0.06, LEAF.darkened(0.1), LEAF_TIP)


static func _grapes(r: Node3D) -> void:
	var c1 := Color(0.42, 0.12, 0.48)
	var c2 := Color(0.55, 0.2, 0.6)
	var berry := _lathe(_ellipse_prof(0.13, 0.3, 12), func(_p, a: float, t: float):
		return Color.WHITE.darkened((1.0 - t) * 0.35).lightened(clampf(cos(a) * t, 0.0, 1.0) * 0.1), 18)
	var layers := [[0.82, 0.27, 7], [0.64, 0.23, 6], [0.47, 0.17, 5], [0.31, 0.1, 3], [0.15, 0.0, 1]]
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	for L in layers:
		for k in int(L[2]):
			var ang: float = TAU * k / float(L[2]) + L[0] * 2.0
			var mi := _add(r, berry, 0.22, Vector3(cos(ang) * L[1], L[0] - 0.15, sin(ang) * L[1]))
			mi.material_override = _tint_mat(c1.lerp(c2, rng.randf()), 0.22)
			mi.rotation = Vector3(rng.randf_range(-0.3, 0.3), 0, rng.randf_range(-0.3, 0.3))
	_stem(r, [Vector3(0, 0.88, 0), Vector3(0.02, 0.97, 0), Vector3(0.1, 1.02, 0.02)], 0.03)
	_leaf(r, Vector3(0.05, 0.96, 0), Vector3(10, -40, 60), 0.34, 0.2)


static func _strawberry(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.0), Vector2(0.08, 0.03), Vector2(0.2, 0.13), Vector2(0.32, 0.3),
		Vector2(0.41, 0.5), Vector2(0.43, 0.66), Vector2(0.38, 0.78), Vector2(0.24, 0.84), Vector2(0.08, 0.86),
		Vector2(0, 0.86)], 24)
	var deep := Color(0.78, 0.04, 0.1)
	var bright := Color(1.0, 0.18, 0.2)
	_add(r, _lathe(prof, func(_p, _a, t: float):
		return deep.lerp(bright, smoothstep(0.1, 0.8, t)).lerp(Color(1.0, 0.6, 0.5), smoothstep(0.88, 1.0, t) * 0.5), 32), 0.25)
	# beej: chhote peele daane, surface par baraabar bikhre
	var seeds := PackedVector3Array()
	for i in range(3, prof.size() - 4):
		var p2 := prof[i]
		var cnt := int(p2.x * 38.0)
		for k in cnt:
			var ang := TAU * (k + (i % 2) * 0.5) / float(cnt)
			seeds.append(Vector3(cos(ang) * p2.x * 0.985, p2.y, sin(ang) * p2.x * 0.985))
	_dots(r, seeds, 0.018, Color(1.0, 0.86, 0.3))
	# hare patte ka taaj
	for k in 7:
		var ang := TAU * k / 7.0
		_blade(r, Vector3(cos(ang) * 0.05, 0.85, sin(ang) * 0.05), ang, 1.35, 0.26, 0.09, -0.08, LEAF, LEAF_TIP)
	_stem(r, [Vector3(0, 0.85, 0), Vector3(0.01, 0.94, 0), Vector3(0.05, 1.0, 0)], 0.03)


static func _cherry(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.03), Vector2(0.16, 0.0), Vector2(0.25, 0.08), Vector2(0.28, 0.24),
		Vector2(0.25, 0.4), Vector2(0.15, 0.48), Vector2(0.05, 0.45), Vector2(0, 0.42)], 18)
	var c := Color(0.72, 0.02, 0.1)
	var berry := _lathe(prof, func(_p, a: float, t: float):
		return c.darkened((1.0 - t) * 0.3).lightened(clampf(cos(a + 0.8), 0.0, 1.0) * t * 0.15), 28)
	var tip := Vector3(0.03, 0.98, 0)
	for p in [Vector3(-0.2, 0.0, 0.02), Vector3(0.2, 0.0, -0.04)]:
		_add(r, berry, 0.15, p)
		var top: Vector3 = p + Vector3(0, 0.43, 0)
		_stem(r, [top, top.lerp(tip, 0.5) + Vector3(0, 0.05, 0), tip], 0.018, Color(0.35, 0.5, 0.15))
	_leaf(r, tip, Vector3(0, 20, -55), 0.32, 0.14)


static func _coconut(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.03), Vector2(0.26, 0.0), Vector2(0.44, 0.13), Vector2(0.5, 0.36),
		Vector2(0.48, 0.6), Vector2(0.38, 0.8), Vector2(0.2, 0.93), Vector2(0, 0.97)], 22)
	var c := Color(0.48, 0.3, 0.13)
	_add(r, _lathe(prof, func(p: Vector3, a: float, t: float):
		# reshe (fibres): khadi dhaariyan
		var f := _hash(floor(a * 90.0 / TAU), floor(p.y * 6.0))
		return c.darkened(0.25 * f).lightened(t * 0.08), 48,
		func(p: Vector3) -> Vector3:
			# teen halki dhaar (ridges)
			var a := atan2(p.z, p.x)
			var k := 1.0 + 0.035 * cos(a * 3.0) * sin(clampf(p.y, 0.0, 1.0) * PI)
			return Vector3(p.x * k, p.y, p.z * k)), 0.75)
	for k in 3:
		var ang := TAU * k / 3.0 + 0.5
		var e := _add(r, _lathe(_ellipse_prof(0.05, 0.05, 6), func(_p, _a, _t): return Color(0.15, 0.08, 0.03), 10), 0.6,
			Vector3(cos(ang) * 0.09, 0.93, sin(ang) * 0.09))
		e.scale = Vector3(1, 0.6, 1)


static func _papaya(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.0), Vector2(0.2, 0.02), Vector2(0.34, 0.12), Vector2(0.39, 0.32),
		Vector2(0.37, 0.55), Vector2(0.3, 0.75), Vector2(0.2, 0.9), Vector2(0.09, 0.97), Vector2(0, 0.98)], 24)
	var orange := Color(1.0, 0.6, 0.12)
	var green := Color(0.4, 0.62, 0.15)
	_add(r, _lathe(prof, func(p: Vector3, a: float, t: float):
		# neeche paka (naarangi), upar hara, beech mein hari lakeerein
		var streak := smoothstep(0.75, 1.0, sin(a * 7.0)) * smoothstep(0.3, 0.7, t)
		return orange.lerp(green, smoothstep(0.35, 0.95, t)).lerp(green.darkened(0.1), streak * 0.7), 40), 0.32)
	_stem(r, [Vector3(0, 0.97, 0), Vector3(0, 1.02, 0)], 0.035, Color(0.4, 0.45, 0.15))


static func _guava(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.05), Vector2(0.2, 0.0), Vector2(0.38, 0.08), Vector2(0.48, 0.28),
		Vector2(0.49, 0.48), Vector2(0.43, 0.67), Vector2(0.32, 0.82), Vector2(0.18, 0.92), Vector2(0, 0.95)], 22)
	var green := Color(0.55, 0.8, 0.25)
	var yellow := Color(0.88, 0.9, 0.35)
	_add(r, _lathe(prof, func(p: Vector3, a: float, t: float):
		var c := green.lerp(yellow, clampf(cos(a - 2.0), 0.0, 1.0) * 0.7)
		return c.darkened(0.12 * _hash(floor(a * 26.0), floor(p.y * 26.0)) + (1.0 - t) * 0.1), 40), 0.45)
	_star(r, Vector3(0, 0.03, 0), 5, 0.06, Color(0.3, 0.25, 0.1), true)
	_stem(r, [Vector3(0, 0.94, 0), Vector3(0.02, 1.0, 0)], 0.025)
	_leaf(r, Vector3(0.02, 0.97, 0), Vector3(0, -30, 65), 0.3, 0.13)


static func _pomegranate(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.04), Vector2(0.22, 0.0), Vector2(0.4, 0.1), Vector2(0.48, 0.3),
		Vector2(0.48, 0.5), Vector2(0.4, 0.7), Vector2(0.24, 0.82), Vector2(0.1, 0.85), Vector2(0, 0.85)], 22)
	var red := Color(0.74, 0.06, 0.12)
	var pink := Color(0.95, 0.45, 0.35)
	_add(r, _lathe(prof, func(p: Vector3, a: float, t: float):
		var blot := 0.5 + 0.5 * sin(a * 3.0 + p.y * 7.0) * sin(a * 5.0 - p.y * 4.0)
		return red.lerp(pink, blot * 0.35 * t).darkened((1.0 - t) * 0.2), 40), 0.3)
	# taaj: chhoti nali + nukeele kone
	var crown := Color(0.62, 0.12, 0.14)
	_add(r, _lathe(_cr([Vector2(0.09, 0.0), Vector2(0.07, 0.06), Vector2(0.08, 0.1), Vector2(0.0, 0.1)], 8),
		func(_p, _a, _t): return crown, 16), 0.4, Vector3(0, 0.82, 0))
	for k in 6:
		var ang := TAU * k / 6.0
		_blade(r, Vector3(cos(ang) * 0.07, 0.9, sin(ang) * 0.07), ang, 0.6, 0.12, 0.05, 0.0, crown, crown.darkened(0.3))


static func _peach(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.04), Vector2(0.22, 0.0), Vector2(0.4, 0.09), Vector2(0.49, 0.28),
		Vector2(0.5, 0.48), Vector2(0.45, 0.68), Vector2(0.33, 0.85), Vector2(0.15, 0.95), Vector2(0, 0.97)], 22)
	var base := Color(1.0, 0.72, 0.38)
	var blush := Color(0.95, 0.3, 0.25)
	var m := _lathe(prof, func(_p, a: float, t: float):
		return base.lerp(blush, clampf(cos(a - 0.4) * 0.9 + 0.1, 0.0, 1.0) * smoothstep(0.1, 0.7, t) * 0.85), 40,
		func(p: Vector3) -> Vector3:
			# aage ki taraf beech ki lakeer (crease)
			var a := atan2(p.z, p.x) - PI * 0.5
			var k := 1.0 - 0.06 * exp(-a * a / 0.015) * smoothstep(0.1, 0.6, p.y)
			return Vector3(p.x * k, p.y, p.z * k))
	_add(r, m, 0.7)
	_stem(r, [Vector3(0, 0.95, 0), Vector3(0.02, 1.0, 0)], 0.025)
	_leaf(r, Vector3(0.02, 0.97, 0), Vector3(0, 40, -60), 0.32, 0.13)


static func _kiwi(r: Node3D) -> void:
	# Poora kiwi (Rahul: na koi tukda, na kata hua). Lamba bhura, halki rooedaar dhaariyan.
	var fuzz := Color(0.52, 0.37, 0.18)
	var m := _lathe(_ellipse_prof(0.42, 1.0, 20), func(p: Vector3, a: float, _t: float):
		return fuzz.darkened(0.15 * _hash(floor(a * 40.0), floor(p.y * 40.0))), 32,
		func(p: Vector3) -> Vector3:
			return Vector3(p.y - 0.5, p.x * 0.95 + 0.4, p.z))
	_add(r, m, 0.9)


static func _dragon(r: Node3D) -> void:
	var pink := Color(0.95, 0.18, 0.52)
	var m := _lathe(_ellipse_prof(0.42, 0.95, 22), func(_p, a: float, t: float):
		return pink.lightened(clampf(cos(a - 0.5), 0.0, 1.0) * 0.12).darkened((1.0 - t) * 0.12), 40)
	_add(r, m, 0.3)
	# patton jaise flaps: pink base, hare sire
	var rows := [[0.2, 0.36, 7], [0.45, 0.42, 7], [0.7, 0.36, 6]]
	for i in rows.size():
		var R: Array = rows[i]
		for k in int(R[2]):
			var ang := TAU * (k + i * 0.5) / float(R[2])
			_blade(r, Vector3(cos(ang) * R[1] * 0.9, R[0], sin(ang) * R[1] * 0.9), ang, 0.75, 0.26, 0.16, 0.08, pink, Color(0.55, 0.85, 0.2))
	for k in 5:
		var ang := TAU * k / 5.0
		_blade(r, Vector3(0, 0.92, 0), ang, 0.25, 0.18, 0.07, 0.04, pink, Color(0.55, 0.85, 0.2))


static func _pear(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.04), Vector2(0.22, 0.0), Vector2(0.37, 0.08), Vector2(0.42, 0.23),
		Vector2(0.38, 0.4), Vector2(0.27, 0.56), Vector2(0.2, 0.7), Vector2(0.17, 0.82), Vector2(0.1, 0.9),
		Vector2(0, 0.91)], 26)
	var green := Color(0.7, 0.84, 0.22)
	var yellow := Color(0.95, 0.88, 0.3)
	var blush := Color(0.92, 0.5, 0.2)
	_add(r, _lathe(prof, func(p: Vector3, a: float, t: float):
		var c := green.lerp(yellow, smoothstep(0.0, 0.6, 1.0 - t) * 0.6)
		c = c.lerp(blush, clampf(cos(a - 0.7), 0.0, 1.0) * smoothstep(0.1, 0.5, t) * 0.4)
		return c.darkened(0.1 * _hash(floor(a * 30.0), floor(p.y * 30.0))), 40), 0.4)
	_stem(r, [Vector3(0, 0.89, 0), Vector3(0.02, 0.97, 0), Vector3(0.07, 1.03, 0)], 0.026)


static func _blueberry(r: Node3D) -> void:
	var prof := _cr([Vector2(0, 0.02), Vector2(0.17, 0.0), Vector2(0.27, 0.1), Vector2(0.3, 0.28),
		Vector2(0.26, 0.44), Vector2(0.16, 0.52), Vector2(0.08, 0.5), Vector2(0, 0.48)], 18)
	var blue := Color(0.22, 0.28, 0.62)
	var dust := Color(0.55, 0.6, 0.85)
	var berry := _lathe(prof, func(p: Vector3, a: float, t: float):
		return blue.lerp(dust, 0.25 + 0.2 * _hash(floor(a * 12.0), floor(p.y * 12.0))).darkened((1.0 - t) * 0.25), 28)
	for p in [Vector3(-0.22, 0.0, 0.12), Vector3(0.22, 0.0, 0.12), Vector3(0, 0.0, -0.24), Vector3(0, 0.44, 0)]:
		_add(r, berry, 0.75, p)
		_star(r, p + Vector3(0, 0.5, 0), 5, 0.06, Color(0.15, 0.13, 0.3))


static func _lychee(r: Node3D) -> void:
	var red := Color(0.85, 0.16, 0.25)
	var berry := _lathe(_ellipse_prof(0.3, 0.6, 16), func(p: Vector3, a: float, t: float):
		var b := smoothstep(0.3, 1.0, sin(a * 9.0) * sin(p.y * 32.0))
		return red.darkened(b * 0.35).lightened((1.0 - b) * t * 0.1), 36,
		func(p: Vector3) -> Vector3:
			# chhote ubhaar (bumps)
			var a := atan2(p.z, p.x)
			var k := 1.0 + 0.05 * maxf(0.0, sin(a * 9.0) * sin(p.y * 32.0))
			return Vector3(p.x * k, p.y, p.z * k))
	for p in [Vector3(-0.22, 0.0, 0.1), Vector3(0.22, 0.0, 0.1), Vector3(0, 0.0, -0.22), Vector3(0, 0.36, 0)]:
		_add(r, berry, 0.55, p)
	_stem(r, [Vector3(0, 0.94, 0), Vector3(0.03, 1.0, 0), Vector3(0.12, 1.02, 0)], 0.025)
	_leaf(r, Vector3(0.1, 1.0, 0), Vector3(0, 0, -40), 0.32, 0.14)


# =====================================================================
# Mesh banane ke helpers
# =====================================================================

# Catmull-Rom: kuch points se smooth profile (n points)
static func _cr(pts: Array, n: int) -> PackedVector2Array:
	var out := PackedVector2Array()
	var segs := pts.size() - 1
	for k in n:
		var f := k / float(n - 1) * segs
		var i := mini(int(f), segs - 1)
		var u := f - i
		var p0: Vector2 = pts[maxi(i - 1, 0)]
		var p1: Vector2 = pts[i]
		var p2: Vector2 = pts[i + 1]
		var p3: Vector2 = pts[mini(i + 2, segs)]
		var u2 := u * u
		var u3 := u2 * u
		var p := 0.5 * ((2.0 * p1) + (-p0 + p2) * u + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * u2 + (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * u3)
		p.x = maxf(p.x, 0.0)
		out.append(p)
	out[0].x = pts[0].x
	out[n - 1].x = pts[pts.size() - 1].x
	return out


# Ellipsoid ka profile: chaudai 2*rad, unchai h
static func _ellipse_prof(rad: float, h: float, n: int = 20) -> PackedVector2Array:
	var out := PackedVector2Array()
	for k in n:
		var a := PI * k / float(n - 1)
		out.append(Vector2(sin(a) * rad, (1.0 - cos(a)) * 0.5 * h))
	return out


# Lathe: profile (r, y) ko y-axis ke charon taraf ghumao.
# col(p, angle, t) -> Color ; t = 0 (neeche) .. 1 (upar). deform(p) -> Vector3 (optional)
static func _lathe(prof: PackedVector2Array, col: Callable, segs: int = 36, deform: Callable = Callable()) -> ArrayMesh:
	var rows: Array = []
	var cols: Array = []
	var n := prof.size()
	var y0 := prof[0].y
	var y1 := prof[n - 1].y
	for i in n:
		var ring := PackedVector3Array()
		var rc := PackedColorArray()
		var t := (prof[i].y - y0) / maxf(y1 - y0, 0.0001)
		for j in segs:
			var a := TAU * j / float(segs)
			var p := Vector3(cos(a) * prof[i].x, prof[i].y, sin(a) * prof[i].x)
			rc.append(Look.tame(col.call(p, a, t)))
			ring.append(deform.call(p) if deform.is_valid() else p)
		rows.append(ring)
		cols.append(rc)
	var c := Vector3.ZERO
	for p in rows[n >> 1]:
		c += p
	return _grid(rows, cols, true, c / segs)


# Tube: path ke saath gol nali (kela, dandi). col(t, theta) -> Color
static func _tube(path: PackedVector3Array, rad: PackedFloat32Array, sides: int, col: Callable) -> ArrayMesh:
	var rows: Array = []
	var cols: Array = []
	var n := path.size()
	var ref := Vector3.UP
	for i in n:
		var tan := (path[mini(i + 1, n - 1)] - path[maxi(i - 1, 0)]).normalized()
		if absf(tan.dot(ref)) > 0.95:
			ref = Vector3.RIGHT
		var nn := tan.cross(ref).normalized()
		var bb := tan.cross(nn).normalized()
		var ring := PackedVector3Array()
		var rc := PackedColorArray()
		for j in sides:
			var th := TAU * j / float(sides)
			ring.append(path[i] + (nn * cos(th) + bb * sin(th)) * rad[i])
			rc.append(Look.tame(col.call(i / float(n - 1), th)))
		rows.append(ring)
		cols.append(rc)
	return _grid(rows, cols, true, path[n >> 1])


# Gol plate (kiwi ka tukda): col(r, angle)
static func _disc(rad: float, segs: int, rings: int, col: Callable) -> ArrayMesh:
	var rows: Array = []
	var cols: Array = []
	for i in rings + 1:
		var rr := rad * i / float(rings)
		var ring := PackedVector3Array()
		var rc := PackedColorArray()
		for j in segs:
			var a := TAU * j / float(segs)
			ring.append(Vector3(cos(a) * rr, 0, sin(a) * rr))
			rc.append(Look.tame(col.call(rr, a)))
		rows.append(ring)
		cols.append(rc)
	return _grid(rows, cols, true, Vector3(0, -1, 0))


# Rows (har row barabar vertices) ko triangles mein jodo. inside = shape ke andar ka ek point
# (us se pata chalta hai ki faces bahar ki taraf hon).
static func _grid(rows: Array, cols: Array, wrap: bool, inside: Vector3) -> ArrayMesh:
	var nr := rows.size()
	var nc: int = rows[0].size()
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	for i in nr:
		verts.append_array(rows[i])
		colors.append_array(cols[i])
	var idx := PackedInt32Array()
	var cm := nc if wrap else nc - 1
	for i in nr - 1:
		for j in cm:
			var j2 := (j + 1) % nc
			idx.append_array([i * nc + j, (i + 1) * nc + j, i * nc + j2, i * nc + j2, (i + 1) * nc + j, (i + 1) * nc + j2])
	# Godot: front face clockwise -> (b-a)x(c-a) andar ki taraf hona chahiye. Ulta ho to palat do.
	var mid := (nr >> 1) * cm * 6
	var a0 := verts[idx[mid]]
	var fn := (verts[idx[mid + 1]] - a0).cross(verts[idx[mid + 2]] - a0)
	if fn.dot(a0 - inside) > 0.0:
		for t in range(0, idx.size(), 3):
			var tmp := idx[t + 1]
			idx[t + 1] = idx[t + 2]
			idx[t + 2] = tmp
	var nrm := PackedVector3Array()
	nrm.resize(verts.size())
	for t in range(0, idx.size(), 3):
		var a := verts[idx[t]]
		var f := -(verts[idx[t + 1]] - a).cross(verts[idx[t + 2]] - a)
		for k in 3:
			nrm[idx[t + k]] += f
	# pole (sab vertex ek jagah): sab ka normal ek kar do, warna beech mein daag dikhta hai
	for i in nr:
		var row: PackedVector3Array = rows[i]
		if row[0].distance_to(row[nc >> 1]) < 0.001:
			var s := Vector3.ZERO
			for j in nc:
				s += nrm[i * nc + j]
			for j in nc:
				nrm[i * nc + j] = s
	for k in nrm.size():
		nrm[k] = nrm[k].normalized() if nrm[k].length_squared() > 0.0 else Vector3.UP
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = nrm
	arr[Mesh.ARRAY_COLOR] = colors
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


# Patti / flap: base se tip tak patli hoti jaati, halki mudi hui. Dono taraf dikhti hai.
# yaw = kis disha mein bahar, tilt = khade se kitna jhuka (radian; bada = zyada leta), bend = tip kitna mude
static func _blade(r: Node3D, pos: Vector3, yaw: float, tilt: float, length: float, width: float,
		bend: float, base_c: Color, tip_c: Color) -> MeshInstance3D:
	var rows: Array = []
	var cols: Array = []
	var n := 7
	for i in n:
		var t := i / float(n - 1)
		var w := width * pow(sin(PI * (0.15 + t * 0.85)), 0.8) * (1.0 - t * 0.3)
		var y := t * length
		var z := bend * t * t
		var c := Look.tame(base_c.lerp(tip_c, t))
		rows.append(PackedVector3Array([Vector3(-w, y, z), Vector3(0, y, z - w * 0.25), Vector3(w, y, z)]))
		cols.append(PackedColorArray([c.darkened(0.1), c, c.darkened(0.1)]))
	var mi := MeshInstance3D.new()
	mi.mesh = _grid(rows, cols, false, Vector3(0, length * 0.5, 1.0))
	mi.material_override = _vmat(0.5, true)
	mi.position = pos
	# local +Y patti ki lambai; pehle bahar jhukao (x par), phir disha mein ghumao
	mi.basis = Basis(Vector3.UP, -yaw + PI * 0.5) * Basis(Vector3.RIGHT, tilt)
	r.add_child(mi)
	return mi


static func _leaf(r: Node3D, pos: Vector3, rot_deg: Vector3, length: float, width: float) -> void:
	var rows: Array = []
	var cols: Array = []
	var n := 9
	for i in n:
		var t := i / float(n - 1)
		var w := width * 0.5 * pow(sin(PI * t), 0.9)
		var c := Look.tame(LEAF.darkened(0.1).lerp(LEAF_TIP, t * 0.7))
		var lift := 0.08 * sin(PI * t)
		rows.append(PackedVector3Array([Vector3(-w, t * length, lift - w * 0.3), Vector3(0, t * length, lift),
			Vector3(w, t * length, lift - w * 0.3)]))
		cols.append(PackedColorArray([c, c.darkened(0.2), c]))
	var mi := MeshInstance3D.new()
	mi.mesh = _grid(rows, cols, false, Vector3(0, length * 0.5, -1.0))
	mi.material_override = _vmat(0.45, true)
	mi.position = pos
	mi.rotation_degrees = rot_deg
	r.add_child(mi)


static func _stem(r: Node3D, pts: Array, rad: float, c: Color = BROWN) -> void:
	var path := PackedVector3Array()
	var rads := PackedFloat32Array()
	var n := 8
	for k in n:
		var t := k / float(n - 1)
		var f := t * (pts.size() - 1)
		var i := mini(int(f), pts.size() - 2)
		var p: Vector3 = (pts[i] as Vector3).lerp(pts[i + 1], f - i)
		path.append(p)
		rads.append(rad * (1.0 - t * 0.25) if k < n - 1 else rad * 0.6)
	_add(r, _tube(path, rads, 8, func(_t, _th): return c), 0.6)


# Upar/neeche ka chhota sitara (santre ka danthal, blueberry ka taaj)
static func _star(r: Node3D, pos: Vector3, pts: int, rad: float, c: Color, down: bool = false) -> void:
	for k in pts:
		var ang := TAU * k / float(pts)
		var b := _blade(r, pos, ang, 1.4 if not down else 1.75, rad, rad * 0.45, 0.0, c, c.darkened(0.2))
		b.material_override = _vmat(0.7, true)


# Bahut saare chhote daane (strawberry ke beej) ek hi MultiMesh mein
static func _dots(r: Node3D, pts: PackedVector3Array, rad: float, c: Color) -> void:
	var s := SphereMesh.new()
	s.radius = rad
	s.height = rad * 2.6
	s.radial_segments = 6
	s.rings = 3
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Look.tame(c)
	mat.roughness = 0.4
	s.material = mat
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = s
	mm.instance_count = pts.size()
	for i in pts.size():
		var out := Vector3(pts[i].x, 0, pts[i].z).normalized()
		var up := (out + Vector3(0, 0.4, 0)).normalized()
		var side := up.cross(Vector3.UP).normalized()
		if side.length_squared() < 0.01:
			side = Vector3.RIGHT
		mm.set_instance_transform(i, Transform3D(Basis(side, up, side.cross(up)), pts[i]))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	r.add_child(mmi)


static func _add(r: Node3D, m: Mesh, rough: float, pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = m
	mi.material_override = _vmat(rough)
	mi.position = pos
	r.add_child(mi)
	return mi


# Vertex color wala chamakdaar material (roughness ke hisaab se cache)
static func _vmat(rough: float, two_side: bool = false) -> StandardMaterial3D:
	var key := "%.2f_%s" % [rough, two_side]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.vertex_color_use_as_albedo = true
	m.vertex_color_is_srgb = true
	m.roughness = rough
	m.rim_enabled = true
	m.rim = 0.25
	m.rim_tint = 0.6
	if two_side:
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mats[key] = m
	return m


# Vertex color ko ek rang se guna karne wala material (angoor ke alag-alag daane)
static func _tint_mat(c: Color, rough: float) -> StandardMaterial3D:
	var m := _vmat(rough).duplicate() as StandardMaterial3D
	m.albedo_color = Look.tame(c)
	return m


# 0..1 ka pseudo-random (har baar same), chitte/dhabbe ke liye
static func _hash(x: float, y: float) -> float:
	var h := sin(x * 127.1 + y * 311.7) * 43758.5453
	return h - floor(h)
