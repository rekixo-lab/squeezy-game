class_name ObjectFactory
extends RefCounted

# Level ke hisaab se nayi cheezein khulti hain (ORDER ke kram mein, har 3 level pe ek nayi).
# Naya object add karna ho to: ORDER mein naam, info() mein type/colour/unchai, build() mein shape
# (ya Blender se models/<naam>.glb bana do, woh apne aap use hoga).

const ORDER := ["seb", "kela", "santra", "tarbooz", "aam", "angoor", "strawberry", "anaras",
	"flower_pot", "nimbu", "cherry", "monitor", "nariyal", "papita", "keyboard", "amrood", "anar",
	"mouse", "peach", "kiwi", "cpu", "dragon", "nashpati", "speaker", "blueberry", "lychee", "ups",
	"printer", "fridge", "washing_machine",
	"bottle", "chair", "drum", "cake", "tv", "barrel", "plastic_chair", "can", "gift", "sofa",
	"glass_bottle", "stool", "dhol", "table", "bucket", "balloons", "duck"]

# Final (sabse badi) cheez in mein se chuni jaati hai
const BOSS_OK := ["tarbooz", "nariyal", "anaras", "papita", "dragon", "flower_pot", "monitor", "cpu",
	"speaker", "printer", "fridge", "washing_machine", "drum", "cake", "sofa", "gift", "tv"]

# type: splat = pichak ke juice (fruit, cake), crush = dab ke chapta (bottle, drum),
#       break = toot ke tukde (kursi, table), pop = phat jaana (gift, balloon)
static func info(kind: String) -> Dictionary:
	if FruitFactory.SKIN.has(kind):
		var fh := {"kela": 0.8, "blueberry": 0.98, "lychee": 0.96, "kiwi": 0.84, "nimbu": 1.0}
		return {"type": "splat", "color": FruitFactory.SKIN[kind], "juice": FruitFactory.JUICE[kind], "h": fh.get(kind, 1.0)}
	match kind:
		"bottle": return {"type": "crush", "color": Color(0.6, 0.85, 1.0), "juice": Color(0.75, 0.92, 1.0), "h": 1.0}
		"glass_bottle": return {"type": "break", "color": Color(0.2, 0.6, 0.3), "juice": Color(0.4, 0.8, 0.45), "h": 1.02}
		"can": return {"type": "crush", "color": Color(0.85, 0.1, 0.12), "juice": Color(0.5, 0.28, 0.12), "h": 0.6}
		"bucket": return {"type": "splat", "color": Color(1.0, 0.8, 0.1), "juice": Color(0.2, 0.5, 1.0), "h": 0.6}
		"cake": return {"type": "splat", "color": Color(1.0, 0.6, 0.75), "juice": Color(1.0, 0.95, 0.9), "h": 0.85}
		"drum": return {"type": "crush", "color": Color(0.1, 0.35, 0.85), "juice": Color(0.12, 0.12, 0.15), "h": 1.0}
		"barrel": return {"type": "break", "color": Color(0.55, 0.33, 0.15), "juice": Color(0.4, 0.25, 0.1), "h": 1.0}
		"dhol": return {"type": "crush", "color": Color(0.85, 0.15, 0.15), "juice": Color(1.0, 0.85, 0.3), "h": 0.78}
		"chair": return {"type": "break", "color": Color(0.6, 0.38, 0.18), "juice": Color(0.45, 0.28, 0.12), "h": 1.06}
		"plastic_chair": return {"type": "crush", "color": Color(0.9, 0.2, 0.2), "juice": Color(1.0, 0.5, 0.5), "h": 1.0}
		"stool": return {"type": "break", "color": Color(0.65, 0.42, 0.2), "juice": Color(0.5, 0.32, 0.15), "h": 0.7}
		"table": return {"type": "break", "color": Color(0.5, 0.3, 0.15), "juice": Color(0.4, 0.25, 0.1), "h": 0.64}
		"sofa": return {"type": "crush", "color": Color(0.25, 0.45, 0.75), "juice": Color(1.0, 1.0, 1.0), "h": 0.97}
		"tv": return {"type": "break", "color": Color(0.15, 0.15, 0.18), "juice": Color(0.4, 0.85, 1.0), "h": 0.95}
		"fridge": return {"type": "crush", "color": Color(0.95, 0.55, 0.15), "juice": Color(0.85, 0.9, 1.0), "h": 1.25}
		"gift": return {"type": "pop", "color": Color(0.85, 0.2, 0.6), "juice": Color(1.0, 0.85, 0.2), "h": 0.8}
		"balloons": return {"type": "pop", "color": Color(1.0, 0.3, 0.4), "juice": Color(1.0, 0.5, 0.8), "h": 1.3}
		"duck": return {"type": "crush", "color": Color(1.0, 0.85, 0.1), "juice": Color(1.0, 0.95, 0.5), "h": 0.92}
		"monitor": return {"type": "break", "color": Color(0.12, 0.12, 0.14), "juice": Color(0.45, 0.85, 1.0), "h": 1.0}
		"keyboard": return {"type": "break", "color": Color(0.16, 0.16, 0.18), "juice": Color(0.85, 0.86, 0.9), "h": 0.2}
		"mouse": return {"type": "crush", "color": Color(0.92, 0.92, 0.94), "juice": Color(0.3, 0.3, 0.35), "h": 0.46}
		"cpu": return {"type": "crush", "color": Color(0.12, 0.12, 0.15), "juice": Color(0.3, 0.9, 1.0), "h": 1.1}
		"speaker": return {"type": "crush", "color": Color(0.3, 0.18, 0.1), "juice": Color(0.15, 0.15, 0.15), "h": 1.0}
		"ups": return {"type": "crush", "color": Color(0.1, 0.1, 0.12), "juice": Color(0.35, 1.0, 0.45), "h": 0.62}
		"printer": return {"type": "break", "color": Color(0.9, 0.9, 0.92), "juice": Color.WHITE, "h": 0.62}
		"washing_machine": return {"type": "crush", "color": Color(0.95, 0.95, 0.97), "juice": Color(0.45, 0.75, 1.0), "h": 1.15}
		"flower_pot": return {"type": "break", "color": Color(0.82, 0.42, 0.22), "juice": Color(0.36, 0.23, 0.12), "h": 1.2}
	return {"type": "crush", "color": Color.WHITE, "juice": Color.WHITE, "h": 1.0}


static func build(kind: String) -> Node3D:
	var path := "res://models/%s.glb" % kind
	if ResourceLoader.exists(path):
		return load(path).instantiate()
	if FruitFactory.SKIN.has(kind):
		return FruitFactory.build(kind)

	# v2 (Nov 2026): gol kinaron wale box (_rbox), ghuma kar bani body (_lathe), detail.
	# Saamne wala hissa (screen, buttons, darwaza) +Z ki taraf = camera ki taraf.
	var r := Node3D.new()
	var c: Color = info(kind)["color"]
	match kind:
		"bottle": _bottle(r)
		"glass_bottle": _glass_bottle(r)
		"can": _can(r, c)
		"bucket": _bucket(r, c)
		"cake": _cake(r, c)
		"drum": _drum(r, c)
		"barrel": _barrel(r, c)
		"dhol": _dhol(r, c)
		"chair": _chair(r, c)
		"plastic_chair": _plastic_chair(r, c)
		"stool": _stool(r, c)
		"table": _table(r, c)
		"sofa": _sofa(r, c)
		"tv": _tv(r)
		"fridge": _fridge(r, c)
		"gift": _gift(r, c)
		"balloons": _balloons(r)
		"duck": _duck(r, c)
		"monitor": _monitor(r)
		"keyboard": _keyboard(r)
		"mouse": _mouse(r, c)
		"cpu": _cpu(r, c)
		"speaker": _speaker(r, c)
		"ups": _ups(r, c)
		"printer": _printer(r, c)
		"washing_machine": _washing_machine(r, c)
		"flower_pot": _flower_pot(r, c)
		_:
			_rbox(r, Vector3(0.8, 1.0, 0.8), 0.08, _m(c), Vector3(0, 0.5, 0))
	return r


# =====================================================================
# Bottles, dabbe
# =====================================================================

static func _bottle(r: Node3D) -> void:
	# PET bottle: patli dhaariyon (ribs) wali body, beech mein label, neela dhakkan
	var prof := FruitFactory._cr([Vector2(0, 0.0), Vector2(0.17, 0.0), Vector2(0.21, 0.04), Vector2(0.22, 0.2),
		Vector2(0.22, 0.56), Vector2(0.2, 0.66), Vector2(0.12, 0.78), Vector2(0.085, 0.86), Vector2(0.085, 0.9),
		Vector2(0, 0.9)], 40)
	var plastic := _m(Color(0.62, 0.86, 1.0, 0.45), 0.0, 0.06)
	plastic.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	var body := FruitFactory._lathe(prof, func(_p, _a, _t): return Color.WHITE, 32,
		func(p: Vector3) -> Vector3:
			var k := 1.0 - 0.06 * maxf(0.0, sin(p.y * 70.0)) * smoothstep(0.05, 0.1, p.y) * (1.0 - smoothstep(0.55, 0.6, p.y))
			return Vector3(p.x * k, p.y, p.z * k))
	_mesh(r, body, plastic)
	# andar paani
	_cylv(r, 0.19, 0.19, 0.58, _m(Color(0.3, 0.62, 1.0, 0.5), 0.0, 0.05), Vector3(0, 0.31, 0), 24)
	_cylv(r, 0.228, 0.228, 0.2, _m(Color(0.95, 0.35, 0.3)), Vector3(0, 0.38, 0))     # label
	_cylv(r, 0.234, 0.234, 0.05, _m(Color(0.98, 0.97, 0.95)), Vector3(0, 0.38, 0))
	_cylv(r, 0.1, 0.1, 0.1, _m(Color(0.1, 0.42, 0.95), 0.0, 0.35), Vector3(0, 0.95, 0), 20)   # dhakkan
	_cylv(r, 0.105, 0.105, 0.02, _m(Color(0.1, 0.42, 0.95), 0.0, 0.35), Vector3(0, 0.905, 0), 20)


static func _glass_bottle(r: Node3D) -> void:
	var prof := FruitFactory._cr([Vector2(0, 0.0), Vector2(0.18, 0.0), Vector2(0.21, 0.03), Vector2(0.21, 0.52),
		Vector2(0.19, 0.62), Vector2(0.1, 0.72), Vector2(0.07, 0.8), Vector2(0.065, 0.96), Vector2(0.075, 0.98),
		Vector2(0, 0.98)], 36)
	var glass := _m(Color(0.16, 0.55, 0.28, 0.82), 0.0, 0.05)
	_mesh(r, FruitFactory._lathe(prof, func(_p, _a, _t): return Color.WHITE, 32), glass)
	_cylv(r, 0.218, 0.218, 0.22, _m(Color(0.96, 0.9, 0.74)), Vector3(0, 0.3, 0))
	_cylv(r, 0.225, 0.225, 0.04, _m(Color(0.75, 0.15, 0.15)), Vector3(0, 0.3, 0))
	_cylv(r, 0.08, 0.075, 0.1, _m(Color(0.9, 0.72, 0.2), 0.8, 0.25), Vector3(0, 0.97, 0), 20)   # sunehri panni


static func _can(r: Node3D, c: Color) -> void:
	var prof := FruitFactory._cr([Vector2(0, 0.0), Vector2(0.19, 0.0), Vector2(0.24, 0.04), Vector2(0.25, 0.1),
		Vector2(0.25, 0.5), Vector2(0.23, 0.56), Vector2(0.21, 0.59), Vector2(0, 0.59)], 24)
	var silver := Color(0.82, 0.83, 0.86)
	var m := FruitFactory._lathe(prof, func(p: Vector3, a: float, _t: float):
		if p.y < 0.09 or p.y > 0.53:
			return silver
		var wave := 0.33 + 0.05 * sin(a * 2.0 + 0.5)
		if absf(p.y - wave) < 0.035:
			return Color(0.98, 0.97, 0.95)
		return c, 40)
	_mesh(r, m, _vm(0.3, 0.5))
	# upar khulne wala tab
	_rbox(r, Vector3(0.09, 0.012, 0.14), 0.006, _m(silver, 0.8, 0.3), Vector3(0, 0.595, 0.04))


static func _bucket(r: Node3D, c: Color) -> void:
	var prof := PackedVector2Array([Vector2(0, 0.0), Vector2(0.26, 0.0), Vector2(0.275, 0.02), Vector2(0.33, 0.5),
		Vector2(0.36, 0.53), Vector2(0.36, 0.57), Vector2(0.32, 0.57), Vector2(0.31, 0.55), Vector2(0, 0.55)])
	var m := FruitFactory._lathe(prof, func(p: Vector3, _a: float, _t: float):
		return c.darkened(0.15) if absf(p.y - 0.2) < 0.02 or absf(p.y - 0.38) < 0.02 else c, 36)
	_mesh(r, m, _vm(0.35))
	_cylv(r, 0.31, 0.31, 0.01, _m(Color(0.2, 0.55, 1.0, 0.85), 0.0, 0.05), Vector3(0, 0.53, 0))   # paani
	# handle: aadha gol taar
	var arc := PackedVector3Array()
	var rad := PackedFloat32Array()
	for k in 13:
		var a := PI * k / 12.0
		arc.append(Vector3(cos(a) * 0.35, 0.5 + sin(a) * 0.32, 0))
		rad.append(0.018)
	_mesh(r, FruitFactory._tube(arc, rad, 8, func(_t, _th): return Color(0.75, 0.76, 0.8)), _vm(0.3, 0.7))


static func _cake(r: Node3D, c: Color) -> void:
	var icing := Color(0.99, 0.96, 0.92)
	# neeche wali parat: gulabi, upar se safed icing tapakti hui
	var t1 := FruitFactory._cr([Vector2(0, 0.0), Vector2(0.46, 0.0), Vector2(0.48, 0.03), Vector2(0.48, 0.33),
		Vector2(0.46, 0.36), Vector2(0, 0.36)], 14)
	_mesh(r, FruitFactory._lathe(t1, func(p: Vector3, a: float, _t: float):
		return icing if p.y > 0.25 + 0.06 * maxf(0.0, sin(a * 9.0)) + 0.03 * sin(a * 23.0) else c, 64), _vm(0.45))
	var t2 := FruitFactory._cr([Vector2(0, 0.36), Vector2(0.32, 0.36), Vector2(0.34, 0.39), Vector2(0.34, 0.62),
		Vector2(0.32, 0.65), Vector2(0, 0.65)], 14)
	var pink2 := c.lightened(0.25)
	_mesh(r, FruitFactory._lathe(t2, func(p: Vector3, a: float, _t: float):
		return pink2 if p.y > 0.55 + 0.04 * maxf(0.0, sin(a * 7.0 + 1.0)) else icing, 56), _vm(0.45))
	# cream ke gole + cherry
	for k in 8:
		var a := TAU * k / 8.0
		_sphv(r, 0.045, _m(icing), Vector3(cos(a) * 0.4, 0.38, sin(a) * 0.4))
	for k in 5:
		var a := TAU * k / 5.0 + 0.3
		_sphv(r, 0.05, _m(Color(0.85, 0.04, 0.1), 0.0, 0.15), Vector3(cos(a) * 0.24, 0.69, sin(a) * 0.24))
	# mombatti (dhaariyon wali) + lau
	var cnd := FruitFactory._lathe(PackedVector2Array([Vector2(0, 0.65), Vector2(0.03, 0.65), Vector2(0.03, 0.82),
		Vector2(0, 0.82)]), func(p: Vector3, a: float, _t: float):
			return Color(0.3, 0.6, 1.0) if fposmod(p.y * 25.0 + a / TAU, 1.0) < 0.5 else Color.WHITE, 12)
	_mesh(r, cnd, _vm(0.5))
	var flame := _m(Color(1.0, 0.8, 0.2))
	flame.emission_enabled = true
	flame.emission = Color(1.0, 0.55, 0.1)
	flame.emission_energy_multiplier = 1.5
	_sphv(r, 0.03, flame, Vector3(0, 0.865, 0)).scale = Vector3(1, 1.7, 1)


static func _drum(r: Node3D, c: Color) -> void:
	# tel ka drum: do ubhri dhaariyan (ribs), beech mein peeli patti, upar dhakkan
	var prof := PackedVector2Array()
	for k in 41:
		var y := k / 40.0
		var rr := 0.41 + 0.018 * (exp(-pow((y - 0.33) / 0.02, 2.0)) + exp(-pow((y - 0.66) / 0.02, 2.0)))
		if y < 0.02 or y > 0.98:
			rr = 0.42
		prof.append(Vector2(rr, y))
	prof.insert(0, Vector2(0, 0))
	prof.append(Vector2(0.39, 1.0))
	prof.append(Vector2(0.39, 0.985))
	prof.append(Vector2(0, 0.985))
	_mesh(r, FruitFactory._lathe(prof, func(p: Vector3, _a: float, _t: float):
		if p.y > 0.97 and p.x < 0.395:
			return c.darkened(0.12)
		return Color(1.0, 0.82, 0.1) if absf(p.y - 0.5) < 0.07 else c, 40), _vm(0.35, 0.35))
	_cylv(r, 0.055, 0.055, 0.03, _m(Color(0.8, 0.8, 0.84), 0.8, 0.3), Vector3(0.22, 0.995, 0.05), 16)


static func _barrel(r: Node3D, c: Color) -> void:
	# lakdi ka peepa: beech se phoola, khadi patte (planks), do kaale lohe ke ghere
	var prof := PackedVector2Array([Vector2(0, 0.0)])
	for k in 25:
		var y := k / 24.0
		prof.append(Vector2(0.35 + 0.08 * sin(y * PI), y))
	prof.append(Vector2(0.32, 1.0))
	prof.append(Vector2(0, 0.99))
	var iron := Color(0.2, 0.2, 0.22)
	_mesh(r, FruitFactory._lathe(prof, func(p: Vector3, a: float, _t: float):
		if p.y > 0.995 or p.y < 0.005:
			return c.darkened(0.15)
		for hy in [0.08, 0.3, 0.7, 0.92]:
			if absf(p.y - hy) < 0.03:
				return iron
		var plank := fposmod(a / TAU * 16.0, 1.0)
		var shade := FruitFactory._hash(floor(a / TAU * 16.0), 1.0) * 0.15
		return c.darkened(shade + (0.35 if plank < 0.06 else 0.0)), 64), _vm(0.75))


static func _dhol(r: Node3D, c: Color) -> void:
	# leta hua dhol: laal khol, sunehri ghere, rassi ka zig-zag, dono taraf chamda
	var prof := PackedVector2Array([Vector2(0, -0.4), Vector2(0.37, -0.4)])
	for k in 17:
		var x := lerpf(-0.4, 0.4, k / 16.0)
		prof.append(Vector2(0.37 + 0.03 * cos(x / 0.4 * PI * 0.5), x))
	prof.append(Vector2(0.37, 0.4))
	prof.append(Vector2(0, 0.4))
	var gold := Color(0.95, 0.75, 0.2)
	var skin := Color(0.98, 0.92, 0.78)
	var m := FruitFactory._lathe(prof, func(p: Vector3, a: float, _t: float):
		if absf(p.y) > 0.399:
			return skin
		if absf(p.y) > 0.36:
			return gold
		var zz := absf(fposmod(a / TAU * 10.0, 1.0) - 0.5) * 2.0 * 0.62 - 0.31
		return Color(1.0, 0.95, 0.85) if absf(p.y - zz) < 0.018 else c, 48,
		func(p: Vector3) -> Vector3:
			return Vector3(p.y, p.x + 0.39, p.z))
	_mesh(r, m, _vm(0.5))


# =====================================================================
# Furniture
# =====================================================================

static func _chair(r: Node3D, c: Color) -> void:
	var wood := _m(c, 0.0, 0.65)
	var dark := _m(c.darkened(0.2), 0.0, 0.65)
	_rbox(r, Vector3(0.74, 0.08, 0.7), 0.03, wood, Vector3(0, 0.45, 0))
	for x in [-0.31, 0.31]:
		for z in [-0.29, 0.29]:
			_cylv(r, 0.035, 0.04, 0.42, dark, Vector3(x, 0.21, z), 10)
		_rbox(r, Vector3(0.07, 0.66, 0.07), 0.025, dark, Vector3(x, 0.78, -0.31))   # peeche ke khambe
	for y in [0.72, 0.88, 1.03]:
		_rbox(r, Vector3(0.62, 0.08, 0.04), 0.02, wood, Vector3(0, y, -0.31))
	_rbox(r, Vector3(0.6, 0.035, 0.035), 0.012, dark, Vector3(0, 0.12, 0.29))    # neeche ki patti


static func _plastic_chair(r: Node3D, c: Color) -> void:
	var pl := _m(c, 0.0, 0.3)
	_rbox(r, Vector3(0.76, 0.06, 0.7), 0.03, pl, Vector3(0, 0.45, 0))
	for x in [-0.32, 0.32]:
		for z in [-0.29, 0.29]:
			var leg := _cylv(r, 0.035, 0.05, 0.47, pl, Vector3(x * 1.05, 0.22, z * 1.05), 12)
			leg.rotation = Vector3(z * 0.25, 0, -x * 0.25)
	var back := _rbox(r, Vector3(0.74, 0.5, 0.05), 0.04, pl, Vector3(0, 0.74, -0.34))
	back.rotation_degrees = Vector3(-10, 0, 0)
	# peeth par khaali khaane (design)
	for x in [-0.18, 0.0, 0.18]:
		var slot := _rbox(r, Vector3(0.08, 0.26, 0.056), 0.03, _m(c.darkened(0.35), 0.0, 0.3), Vector3(x, 0.78, -0.335))
		slot.rotation_degrees = Vector3(-10, 0, 0)


static func _stool(r: Node3D, c: Color) -> void:
	var wood := _m(c, 0.0, 0.65)
	var seat := FruitFactory._cr([Vector2(0, 0.62), Vector2(0.32, 0.62), Vector2(0.34, 0.65), Vector2(0.33, 0.69),
		Vector2(0.28, 0.705), Vector2(0, 0.705)], 12)
	_mesh(r, FruitFactory._lathe(seat, func(_p, _a, _t): return Color.WHITE, 32), wood)
	for k in 3:
		var a := TAU * k / 3.0
		var leg := _cylv(r, 0.032, 0.04, 0.64, _m(c.darkened(0.2), 0.0, 0.65), Vector3(cos(a) * 0.23, 0.31, sin(a) * 0.23), 10)
		leg.rotation = Vector3(sin(a) * 0.12, 0, -cos(a) * 0.12)
	var ring := _torus(r, 0.18, 0.21, _m(c.darkened(0.2), 0.0, 0.65), Vector3(0, 0.25, 0))
	ring.scale = Vector3(1.05, 1, 1.05)


static func _table(r: Node3D, c: Color) -> void:
	var wood := _m(c, 0.0, 0.55)
	_rbox(r, Vector3(1.12, 0.08, 0.82), 0.035, wood, Vector3(0, 0.6, 0))
	_rbox(r, Vector3(1.0, 0.08, 0.7), 0.02, _m(c.darkened(0.15), 0.0, 0.6), Vector3(0, 0.53, 0))   # apron
	for x in [-0.48, 0.48]:
		for z in [-0.33, 0.33]:
			_cylv(r, 0.04, 0.03, 0.56, _m(c.darkened(0.2), 0.0, 0.6), Vector3(x, 0.28, z), 12)


static func _sofa(r: Node3D, c: Color) -> void:
	var cloth := _m(c, 0.0, 0.9)
	var light := _m(c.lightened(0.18), 0.0, 0.9)
	_rbox(r, Vector3(1.0, 0.3, 0.82), 0.08, cloth, Vector3(0, 0.22, 0))
	for x in [-0.2, 0.2]:
		_rbox(r, Vector3(0.4, 0.14, 0.6), 0.06, light, Vector3(x, 0.43, 0.08))    # gaddi
		_rbox(r, Vector3(0.4, 0.4, 0.16), 0.07, light, Vector3(x, 0.66, -0.25))   # peeth ka takiya
	_rbox(r, Vector3(1.0, 0.62, 0.18), 0.08, cloth, Vector3(0, 0.66, -0.34))
	for x in [-0.44, 0.44]:
		_rbox(r, Vector3(0.16, 0.48, 0.82), 0.07, cloth, Vector3(x, 0.38, 0))
		var roll := _cylv(r, 0.09, 0.09, 0.82, cloth, Vector3(x, 0.6, 0), 18)
		roll.rotation_degrees = Vector3(90, 0, 0)
		for z in [-0.33, 0.33]:
			_cylv(r, 0.03, 0.025, 0.08, _m(Color(0.25, 0.16, 0.1)), Vector3(x, 0.04, z), 8)


# =====================================================================
# Electronics (screen / buttons +Z taraf)
# =====================================================================

static func _tv(r: Node3D) -> void:
	var body := _m(Color(0.12, 0.12, 0.14), 0.2, 0.35)
	_rbox(r, Vector3(1.04, 0.66, 0.1), 0.04, body, Vector3(0, 0.6, 0))
	_screen(r, Vector2(0.94, 0.56), Vector3(0, 0.6, 0.052), BLACK_SCREEN)   # band screen: kaala sheesha
	_rbox(r, Vector3(0.08, 0.26, 0.06), 0.02, body, Vector3(0, 0.15, -0.02))
	_rbox(r, Vector3(0.5, 0.04, 0.28), 0.02, body, Vector3(0, 0.02, 0))
	_sphv(r, 0.012, _glow(Color(1.0, 0.2, 0.2)), Vector3(0.46, 0.3, 0.05))   # standby LED


static func _monitor(r: Node3D) -> void:
	var body := _m(Color(0.14, 0.14, 0.17), 0.2, 0.35)
	_rbox(r, Vector3(1.2, 0.74, 0.07), 0.03, body, Vector3(0, 0.62, 0))
	_screen(r, Vector2(1.12, 0.66), Vector3(0, 0.62, 0.037), BLACK_SCREEN)   # band screen: kaala sheesha
	_rbox(r, Vector3(0.1, 0.28, 0.06), 0.03, body, Vector3(0, 0.16, -0.06))
	_rbox(r, Vector3(0.5, 0.035, 0.3), 0.015, body, Vector3(0, 0.018, -0.02))
	_sphv(r, 0.01, _glow(Color(0.3, 0.7, 1.0)), Vector3(0.52, 0.27, 0.036))   # power LED


static func _keyboard(r: Node3D) -> void:
	_rbox(r, Vector3(1.5, 0.09, 0.56), 0.03, _m(Color(0.16, 0.16, 0.19), 0.1, 0.4), Vector3(0, 0.045, 0))
	# chaabiyaan: ek hi gol-kinare mesh, MultiMesh mein (halka)
	var key := _rbox_mesh(Vector3(0.095, 0.06, 0.095), 0.02, 2)
	var pos := PackedVector3Array()
	for row in 4:
		for col in 12:
			pos.append(Vector3(-0.63 + col * 0.115, 0.12, -0.2 + row * 0.115))
	_multi(r, key, pos, _m(Color(0.9, 0.9, 0.93), 0.0, 0.45))
	# space, enter (hara), esc (laal)
	_rbox(r, Vector3(0.6, 0.06, 0.095), 0.02, _m(Color(0.9, 0.9, 0.93), 0.0, 0.45), Vector3(0, 0.12, 0.26))
	_rbox(r, Vector3(0.21, 0.065, 0.095), 0.02, _m(Color(0.3, 0.8, 0.3), 0.0, 0.4), Vector3(0.63, 0.122, 0.26))
	_rbox(r, Vector3(0.095, 0.065, 0.095), 0.02, _m(Color(0.95, 0.3, 0.3), 0.0, 0.4), Vector3(-0.63, 0.122, 0.26))


static func _mouse(r: Node3D, c: Color) -> void:
	var prof := FruitFactory._cr([Vector2(0, 0.0), Vector2(0.4, 0.0), Vector2(0.46, 0.08), Vector2(0.45, 0.24),
		Vector2(0.36, 0.38), Vector2(0.2, 0.44), Vector2(0, 0.46)], 16)
	var shell := FruitFactory._lathe(prof, func(p: Vector3, a: float, _t: float):
		# beech ki lakeer (do buttons) aage ki taraf
		if p.y > 0.3 and absf(cos(a)) < 0.04 and sin(a) > 0.0:
			return Color(0.25, 0.25, 0.28)
		return c, 40,
		func(p: Vector3) -> Vector3:
			return Vector3(p.x * 0.62, p.y, p.z))
	_mesh(r, shell, _vm(0.3))
	var wheel := _cylv(r, 0.06, 0.06, 0.045, _m(Color(0.2, 0.2, 0.24)), Vector3(0, 0.43, 0.12), 16)
	wheel.rotation_degrees = Vector3(0, 0, 90)
	# taar
	var cable := PackedVector3Array()
	var rad := PackedFloat32Array()
	for k in 10:
		var t := k / 9.0
		cable.append(Vector3(sin(t * 4.0) * 0.08, 0.05, 0.42 + t * 0.4))
		rad.append(0.02)
	_mesh(r, FruitFactory._tube(cable, rad, 8, func(_t, _th): return Color(0.25, 0.25, 0.28)), _vm(0.4))


static func _cpu(r: Node3D, c: Color) -> void:
	var body := _m(c, 0.3, 0.35)
	_rbox(r, Vector3(0.5, 1.1, 0.9), 0.04, body, Vector3(0, 0.55, 0))
	_rbox(r, Vector3(0.44, 1.0, 0.02), 0.01, _m(Color(0.22, 0.22, 0.28), 0.4, 0.3), Vector3(0, 0.55, 0.45))
	for y in [0.95, 0.86]:
		_rbox(r, Vector3(0.34, 0.06, 0.01), 0.008, _m(Color(0.08, 0.08, 0.1)), Vector3(0, y, 0.462))
	_cylv(r, 0.04, 0.04, 0.02, _glow(Color(0.3, 0.8, 1.0)), Vector3(0, 0.72, 0.465), 16).rotation_degrees = Vector3(90, 0, 0)
	# side ka sheesha + andar RGB pankhe
	_rbox(r, Vector3(0.012, 0.92, 0.74), 0.006, _m(Color(0.35, 0.45, 0.9, 0.45), 0.0, 0.05), Vector3(0.255, 0.55, 0))
	for k in 2:
		var fan := _torus(r, 0.11, 0.14, _glow([Color(1.0, 0.2, 0.8), Color(0.2, 0.9, 1.0)][k]), Vector3(0.2, 0.78 - k * 0.32, -0.1))
		fan.rotation_degrees = Vector3(0, 0, 90)


static func _speaker(r: Node3D, c: Color) -> void:
	_rbox(r, Vector3(0.65, 1.0, 0.6), 0.05, _m(c, 0.0, 0.6), Vector3(0, 0.5, 0))
	_rbox(r, Vector3(0.58, 0.94, 0.02), 0.03, _m(Color(0.12, 0.12, 0.14), 0.0, 0.7), Vector3(0, 0.5, 0.3))
	for p in [[0.22, 0.34], [0.09, 0.78]]:
		var rr: float = p[0]
		var cone := FruitFactory._cr([Vector2(rr, 0.0), Vector2(rr * 0.92, 0.02), Vector2(rr * 0.5, -0.05),
			Vector2(rr * 0.25, -0.04), Vector2(rr * 0.22, -0.02), Vector2(0, -0.015)], 10)
		var m := FruitFactory._lathe(cone, func(q: Vector3, _a: float, _t: float):
			var d := Vector2(q.x, q.z).length()
			return Color(0.75, 0.75, 0.78) if d > rr * 0.88 else (Color(0.3, 0.3, 0.34) if d < rr * 0.3 else Color(0.18, 0.18, 0.2)), 32,
			func(q: Vector3) -> Vector3:
				return Vector3(q.x, q.z, -q.y))
		_mesh(r, m, _vm(0.4, 0.3), Vector3(0, p[1], 0.31))


static func _ups(r: Node3D, c: Color) -> void:
	_rbox(r, Vector3(0.45, 0.6, 0.8), 0.04, _m(c, 0.2, 0.4), Vector3(0, 0.3, 0))
	_rbox(r, Vector3(0.36, 0.5, 0.02), 0.02, _m(Color(0.2, 0.2, 0.24), 0.3, 0.35), Vector3(0, 0.3, 0.4))
	_rbox(r, Vector3(0.24, 0.09, 0.01), 0.01, _glow(Color(0.3, 1.0, 0.45)), Vector3(0, 0.45, 0.412))
	_cylv(r, 0.04, 0.04, 0.02, _m(Color(0.85, 0.85, 0.9), 0.5, 0.3), Vector3(-0.08, 0.28, 0.414), 16).rotation_degrees = Vector3(90, 0, 0)
	_cylv(r, 0.015, 0.015, 0.02, _glow(Color(1.0, 0.6, 0.1)), Vector3(0.08, 0.28, 0.414), 10).rotation_degrees = Vector3(90, 0, 0)
	for y in [0.12, 0.16, 0.2]:
		_rbox(r, Vector3(0.26, 0.015, 0.005), 0.004, _m(Color(0.1, 0.1, 0.12)), Vector3(0, y, 0.412))


static func _printer(r: Node3D, c: Color) -> void:
	_rbox(r, Vector3(1.0, 0.4, 0.75), 0.06, _m(c, 0.0, 0.45), Vector3(0, 0.2, 0))
	_rbox(r, Vector3(0.96, 0.05, 0.55), 0.02, _m(Color(0.5, 0.52, 0.58)), Vector3(0, 0.42, -0.05))
	var paper := _rbox(r, Vector3(0.58, 0.34, 0.012), 0.004, _m(Color(0.98, 0.98, 0.97)), Vector3(0, 0.56, -0.34))
	paper.rotation_degrees = Vector3(18, 0, 0)
	# aage se nikalta kaagaz (us par chhapi lakeerein)
	_rbox(r, Vector3(0.55, 0.012, 0.32), 0.004, _m(Color(0.98, 0.98, 0.97)), Vector3(0, 0.16, 0.48))
	for k in 3:
		_rbox(r, Vector3(0.36 - k * 0.08, 0.004, 0.03), 0.002, _m(Color(0.3, 0.3, 0.35)), Vector3(-0.05, 0.168, 0.4 + k * 0.07))
	_rbox(r, Vector3(0.6, 0.06, 0.02), 0.01, _m(Color(0.2, 0.2, 0.24)), Vector3(0, 0.22, 0.376))   # kaagaz ka munh
	_rbox(r, Vector3(0.2, 0.08, 0.01), 0.01, _glow(Color(0.3, 0.6, 1.0)), Vector3(0.3, 0.32, 0.378))
	_cylv(r, 0.025, 0.025, 0.02, _glow(Color(0.3, 1.0, 0.4)), Vector3(0.44, 0.32, 0.378), 10).rotation_degrees = Vector3(90, 0, 0)


static func _washing_machine(r: Node3D, c: Color) -> void:
	_rbox(r, Vector3(0.85, 1.0, 0.8), 0.06, _m(c, 0.1, 0.3), Vector3(0, 0.5, 0))
	_rbox(r, Vector3(0.85, 0.15, 0.8), 0.05, _m(Color(0.78, 0.84, 0.93), 0.1, 0.3), Vector3(0, 1.075, 0))
	_rbox(r, Vector3(0.22, 0.07, 0.01), 0.01, _glow(Color(0.3, 0.8, 1.0)), Vector3(-0.15, 1.075, 0.405))
	_cylv(r, 0.05, 0.05, 0.04, _m(Color(0.3, 0.3, 0.34), 0.4, 0.3), Vector3(0.24, 1.075, 0.41), 16).rotation_degrees = Vector3(90, 0, 0)
	# darwaza: chrome ghera + sheesha + andar neela paani aur kapde
	var ring := _torus(r, 0.24, 0.31, _m(Color(0.85, 0.86, 0.9), 0.8, 0.2), Vector3(0, 0.48, 0.41))
	ring.rotation_degrees = Vector3(90, 0, 0)
	var inside := _cylv(r, 0.245, 0.245, 0.02, _m(Color(0.2, 0.5, 0.95)), Vector3(0, 0.48, 0.395), 28)
	inside.rotation_degrees = Vector3(90, 0, 0)
	var clothes := [[Vector3(-0.08, 0.42, 0.41), Color(1.0, 0.4, 0.5)], [Vector3(0.09, 0.52, 0.41), Color(1.0, 0.85, 0.3)],
		[Vector3(0.05, 0.38, 0.41), Color(0.5, 0.9, 0.5)]]
	for cl in clothes:
		_sphv(r, 0.07, _m(cl[1]), cl[0]).scale = Vector3(1, 0.7, 0.3)
	var dome := FruitFactory._lathe(FruitFactory._ellipse_prof(0.25, 0.12, 10).slice(0, 6), func(_p, _a, _t): return Color.WHITE, 28,
		func(q: Vector3) -> Vector3:
			return Vector3(q.x, q.z, q.y))
	_mesh(r, dome, _m(Color(0.75, 0.88, 1.0, 0.35), 0.0, 0.05), Vector3(0, 0.48, 0.405))


static func _fridge(r: Node3D, c: Color) -> void:
	var body := _m(c, 0.1, 0.35)
	_rbox(r, Vector3(0.75, 1.25, 0.7), 0.07, body, Vector3(0, 0.625, 0))
	# do darwaze (upar freezer chhota) aage, beech mein patli lakeer
	_rbox(r, Vector3(0.72, 0.4, 0.04), 0.04, _m(c.lightened(0.08), 0.1, 0.35), Vector3(0, 1.0, 0.345))
	_rbox(r, Vector3(0.72, 0.76, 0.04), 0.04, _m(c.lightened(0.08), 0.1, 0.35), Vector3(0, 0.4, 0.345))
	var metal := _m(Color(0.82, 0.83, 0.87), 0.8, 0.25)
	_rbox(r, Vector3(0.04, 0.2, 0.05), 0.018, metal, Vector3(0.28, 0.98, 0.38))
	_rbox(r, Vector3(0.04, 0.34, 0.05), 0.018, metal, Vector3(0.28, 0.6, 0.38))
	# magnet: hara pattha, gulabi dil, peela sitara jaisa gola
	_rbox(r, Vector3(0.12, 0.1, 0.02), 0.02, _m(Color(0.3, 0.8, 0.4)), Vector3(-0.15, 1.06, 0.37))
	_sphv(r, 0.05, _m(Color(1.0, 0.4, 0.6)), Vector3(0.02, 0.5, 0.37)).scale = Vector3(1, 1, 0.35)
	_sphv(r, 0.045, _m(Color(1.0, 0.85, 0.2)), Vector3(-0.18, 0.7, 0.37)).scale = Vector3(1, 1, 0.35)
	for x in [-0.3, 0.3]:
		_cylv(r, 0.03, 0.03, 0.03, _m(Color(0.2, 0.2, 0.22)), Vector3(x, 0.015, 0.28), 10)


# =====================================================================
# Baaki
# =====================================================================

static func _gift(r: Node3D, c: Color) -> void:
	_rbox(r, Vector3(0.76, 0.56, 0.76), 0.04, _m(c, 0.0, 0.45), Vector3(0, 0.28, 0))
	_rbox(r, Vector3(0.82, 0.14, 0.82), 0.04, _m(c.lightened(0.1), 0.0, 0.45), Vector3(0, 0.6, 0))   # dhakkan
	var ribbon := _m(Color(1.0, 0.85, 0.2), 0.3, 0.3)
	_rbox(r, Vector3(0.84, 0.70, 0.12), 0.02, ribbon, Vector3(0, 0.34, 0))
	_rbox(r, Vector3(0.12, 0.70, 0.84), 0.02, ribbon, Vector3(0, 0.34, 0))
	# bow: do loop + beech ki gaanth
	for s in [-1.0, 1.0]:
		var loop := _torus(r, 0.06, 0.12, ribbon, Vector3(s * 0.11, 0.74, 0))
		loop.rotation = Vector3(PI * 0.5, 0, s * 0.5)
		loop.scale = Vector3(1, 1, 0.6)
	_sphv(r, 0.05, ribbon, Vector3(0, 0.71, 0))


static func _balloons(r: Node3D) -> void:
	var cols := [Color(1, 0.25, 0.35), Color(0.3, 0.6, 1.0), Color(1.0, 0.8, 0.2)]
	var spots := [Vector3(0, 0.88, 0), Vector3(-0.27, 0.74, 0.1), Vector3(0.27, 0.76, -0.1)]
	var shape := FruitFactory._cr([Vector2(0, 0.0), Vector2(0.06, 0.03), Vector2(0.18, 0.12), Vector2(0.24, 0.28),
		Vector2(0.22, 0.44), Vector2(0.12, 0.54), Vector2(0, 0.56)], 18)
	var base := Vector3(0, 0.1, 0)
	for k in 3:
		var p: Vector3 = spots[k]
		var mi := _mesh(r, FruitFactory._lathe(shape, func(_p, _a, _t): return Color.WHITE, 28), _m(cols[k], 0.0, 0.15), p)
		mi.rotation.z = (k - 1) * -0.25
		_cylv(r, 0.025, 0.012, 0.04, _m(cols[k], 0.0, 0.3), p + Vector3(0, -0.01, 0), 8)   # gaanth
		# lehraati dori
		var path := PackedVector3Array()
		var rad := PackedFloat32Array()
		for j in 10:
			var t := j / 9.0
			path.append(p.lerp(base, t) + Vector3(sin(t * 9.0 + k) * 0.03, 0, 0))
			rad.append(0.006)
		_mesh(r, FruitFactory._tube(path, rad, 5, func(_t, _th): return Color(0.95, 0.95, 0.95)), _vm(0.5))
	# neeche chhota gift-wazan
	_rbox(r, Vector3(0.18, 0.12, 0.18), 0.02, _m(Color(0.6, 0.3, 0.85)), Vector3(0, 0.06, 0))


static func _duck(r: Node3D, c: Color) -> void:
	# rubber duck: chapta-lamba sharir, upar uthi poonch, gol sir, chapti narangi chonch (+Z taraf)
	var body := FruitFactory._lathe(FruitFactory._ellipse_prof(0.42, 0.62, 18), func(_p, _a, _t): return Color.WHITE, 32,
		func(p: Vector3) -> Vector3:
			var q := Vector3(p.x * 1.05, p.y, p.z * 1.25)
			if q.z < -0.2:
				q.y += (-q.z - 0.2) * 0.9 * smoothstep(0.2, 0.55, p.y)   # poonch upar
			return q)
	var yellow := _m(c, 0.0, 0.25)
	_mesh(r, body, yellow)
	_sphv(r, 0.24, yellow, Vector3(0, 0.72, 0.2))
	var beak := _sphv(r, 0.11, _m(Color(1.0, 0.5, 0.1), 0.0, 0.3), Vector3(0, 0.68, 0.44))
	beak.scale = Vector3(1.25, 0.45, 1.1)
	for x in [-0.1, 0.1]:
		_sphv(r, 0.045, _m(Color(0.98, 0.98, 0.98)), Vector3(x, 0.79, 0.39))
		_sphv(r, 0.028, _m(Color(0.05, 0.05, 0.08), 0.0, 0.2), Vector3(x, 0.79, 0.425))
	for x in [-0.36, 0.36]:
		var wing := _sphv(r, 0.18, yellow, Vector3(x * 1.05, 0.35, -0.05))
		wing.scale = Vector3(0.35, 0.65, 1.0)


static func _flower_pot(r: Node3D, c: Color) -> void:
	var pot := PackedVector2Array([Vector2(0, 0.0), Vector2(0.24, 0.0), Vector2(0.33, 0.44), Vector2(0.39, 0.45),
		Vector2(0.4, 0.55), Vector2(0.35, 0.56), Vector2(0.34, 0.53), Vector2(0, 0.53)])
	var m := FruitFactory._lathe(pot, func(p: Vector3, _a: float, _t: float):
		if p.y > 0.52 and Vector2(p.x, p.z).length() < 0.345:
			return Color(0.3, 0.19, 0.1)        # mitti
		return c.darkened(0.12) if absf(p.y - 0.3) < 0.025 else c, 40)
	_mesh(r, m, _vm(0.8))
	# teen phool: dandi, patte, pankhudiyaan
	var flowers := [[Vector3(0, 0.53, 0), 0.52, Color(1.0, 0.4, 0.65)], [Vector3(-0.15, 0.53, 0.05), 0.36, Color(1.0, 0.85, 0.2)],
		[Vector3(0.16, 0.53, -0.04), 0.4, Color(0.6, 0.45, 1.0)]]
	for f in flowers:
		var b: Vector3 = f[0]
		var hgt: float = f[1]
		var top := b + Vector3(b.x * 0.4, hgt, 0.05)
		var stem := PackedVector3Array([b, b.lerp(top, 0.5) + Vector3(0.02, 0, 0), top])
		_mesh(r, FruitFactory._tube(stem, PackedFloat32Array([0.022, 0.02, 0.016]), 6, func(_t, _th): return Color(0.25, 0.62, 0.2)), _vm(0.5))
		var pc: Color = f[2]
		for k in 6:
			var a := TAU * k / 6.0
			var pet := _sphv(r, 0.06, _m(pc, 0.0, 0.5), top + Vector3(cos(a) * 0.07, sin(a) * 0.07, 0.02))
			pet.scale = Vector3(1, 1, 0.4)
		_sphv(r, 0.045, _m(Color(1.0, 0.85, 0.15) if pc.g < 0.8 else Color(0.9, 0.45, 0.1)), top + Vector3(0, 0, 0.04))
	FruitFactory._leaf(r, Vector3(0.02, 0.62, 0), Vector3(0, 0, -60), 0.26, 0.12)
	FruitFactory._leaf(r, Vector3(-0.02, 0.66, 0), Vector3(0, 0, 55), 0.24, 0.11)


# =====================================================================
# helpers
# =====================================================================

static func _m(c: Color, metallic: float = 0.0, rough: float = 0.5) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Look.tame(c)
	m.metallic = metallic
	m.roughness = rough
	m.rim_enabled = true
	m.rim = 0.2
	m.rim_tint = 0.6
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


# Chamakti cheez (LED, screen ki light)
static func _glow(c: Color) -> StandardMaterial3D:
	var m := _m(c)
	m.emission_enabled = true
	m.emission = c
	m.emission_energy_multiplier = 1.2
	return m


# Vertex color wala material (lathe body ke rang ke liye)
static func _vm(rough: float, metallic: float = 0.0) -> StandardMaterial3D:
	var m := FruitFactory._vmat(rough).duplicate() as StandardMaterial3D
	m.metallic = metallic
	return m


static func _mesh(p: Node3D, mesh: Mesh, mat: Material, pos: Vector3 = Vector3.ZERO) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.position = pos
	p.add_child(mi)
	return mi


# Screen: char kono ke rang se gradient (upar-baayein, upar-daayein, neeche-daayein, neeche-baayein), bina roshni
static func _screen(p: Node3D, sz: Vector2, pos: Vector3, cols: Array) -> void:
	var h := sz / 2.0
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = PackedVector3Array([Vector3(-h.x, h.y, 0), Vector3(h.x, h.y, 0), Vector3(h.x, -h.y, 0), Vector3(-h.x, -h.y, 0)])
	arr[Mesh.ARRAY_NORMAL] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK])
	arr[Mesh.ARRAY_COLOR] = PackedColorArray(cols)
	arr[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var mat := StandardMaterial3D.new()
	mat.vertex_color_use_as_albedo = true
	mat.vertex_color_is_srgb = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mesh(p, m, mat, pos)


# Band screen: kaala sheesha, upar-baayein kone par halki roshni ki jhalak
const BLACK_SCREEN := [Color(0.17, 0.19, 0.24), Color(0.05, 0.05, 0.07), Color(0.015, 0.015, 0.02), Color(0.05, 0.05, 0.07)]

static var _rb_cache := {}


# Gol kinaron wala box mesh (cache hota hai). steps = kone ki golai kitni smooth
static func _rbox_mesh(size: Vector3, rad: float, steps: int = 3) -> ArrayMesh:
	var key := "%s_%.3f_%d" % [size, rad, steps]
	if _rb_cache.has(key):
		return _rb_cache[key]
	var h := size / 2.0
	rad = clampf(rad, 0.001, minf(h.x, minf(h.y, h.z)) - 0.0005)
	var inner := h - Vector3.ONE * rad
	# har axis par coordinates: kone mein kai, beech mein sirf do
	var lists := []
	for ax in 3:
		var L := PackedFloat32Array()
		for k in steps + 1:
			L.append(-inner[ax] - rad * tan(PI * 0.25 * (steps - k) / steps))
		for k in steps + 1:
			L.append(inner[ax] + rad * tan(PI * 0.25 * k / steps))
		lists.append(L)
	var verts := PackedVector3Array()
	var nrms := PackedVector3Array()
	for n_ax in 3:
		var u_ax := (n_ax + 1) % 3
		var v_ax := (n_ax + 2) % 3
		var Lu: PackedFloat32Array = lists[u_ax]
		var Lv: PackedFloat32Array = lists[v_ax]
		for sgn in [-1.0, 1.0]:
			for i in Lu.size() - 1:
				for j in Lv.size() - 1:
					var quad := []
					for ij in [[i, j], [i + 1, j], [i + 1, j + 1], [i, j + 1]]:
						var v := Vector3.ZERO
						v[n_ax] = sgn * h[n_ax]
						v[u_ax] = Lu[ij[0]]
						v[v_ax] = Lv[ij[1]]
						var q := v.clamp(-inner, inner)
						var d := (v - q).normalized()
						quad.append([q + d * rad, d])
					for tri in [[0, 1, 2], [0, 2, 3]]:
						var a: Array = quad[tri[0]]
						var b: Array = quad[tri[1]]
						var cc: Array = quad[tri[2]]
						var fn: Vector3 = (b[0] - a[0]).cross(cc[0] - a[0])
						var nsum: Vector3 = a[1] + b[1] + cc[1]
						if fn.dot(nsum) > 0.0:      # Godot: clockwise = saamne
							var t := b
							b = cc
							cc = t
						for vv in [a, b, cc]:
							verts.append(vv[0])
							nrms.append(vv[1])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = nrms
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	_rb_cache[key] = m
	return m


static func _rbox(p: Node3D, size: Vector3, rad: float, m: Material, pos: Vector3) -> MeshInstance3D:
	return _mesh(p, _rbox_mesh(size, rad), m, pos)


static func _multi(p: Node3D, mesh: Mesh, pts: PackedVector3Array, m: Material) -> void:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = mesh
	mm.instance_count = pts.size()
	for i in pts.size():
		mm.set_instance_transform(i, Transform3D(Basis(), pts[i]))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	mmi.material_override = m
	p.add_child(mmi)


static func _sphv(p: Node3D, rad: float, m: Material, pos: Vector3) -> MeshInstance3D:
	var s := SphereMesh.new()
	s.radius = rad
	s.height = rad * 2.0
	s.radial_segments = 20
	s.rings = 10
	return _mesh(p, s, m, pos)


static func _cylv(p: Node3D, top: float, bottom: float, h: float, m: Material, pos: Vector3, segs: int = 24) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = top
	cm.bottom_radius = bottom
	cm.height = h
	cm.radial_segments = segs
	cm.rings = 1
	return _mesh(p, cm, m, pos)


static func _torus(p: Node3D, inner: float, outer: float, m: Material, pos: Vector3) -> MeshInstance3D:
	var t := TorusMesh.new()
	t.inner_radius = inner
	t.outer_radius = outer
	t.rings = 24
	t.ring_segments = 10
	return _mesh(p, t, m, pos)
