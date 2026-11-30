class_name SqueezyMan
extends Node3D
## Squeezy Man character controller (visuals only).
## Physics / jumping stays in player.gd - call these functions from there:
##   jump()            -> crouch + launch, then tucks into a ball (rotate this node for the flip)
##   start_falling()   -> legs forward, arms flailing, mouth open (just before landing)
##   smash(grow := 0.1)-> butt-slam squash + belly jiggle, then sits; gets fatter by `grow`
##   win() / lose() / fall_off()
##   set_fat(0..1)     -> 0 = starting chubby, 1 = maximum fat

signal smash_finished

const MODEL_PATH := "res://models/squeezy_man.glb"
const PIVOT_HEIGHT := 0.62
## Shop ke doosre characters: add_child se PEHLE set karo (dekho Characters.LIST)
var model_path := MODEL_PATH
var pivot_height := PIVOT_HEIGHT
const LOOPING := ["idle", "tuck", "fall", "sit", "victory", "fail", "sad"]

@export_range(0.0, 1.0) var fat := 0.0:
	set(v):
		fat = clampf(v, 0.0, 1.0)
@export var blend_time := 0.08
@export var auto_blink := true

var model: Node3D
var pivot: Node3D           ## rotate THIS for the mid-air flip (it sits at belly height)
var anim: AnimationPlayer
var mesh: MeshInstance3D

var _fat_shown := 0.0
var _shape := {}            # blend shape name -> index
var _blink_timer := 2.0
var _blink := 0.0
var _mouth := 0.0
var _mouth_target := 0.0
var _brows := 0.0
var _brows_target := 0.0
var _jiggle := 0.0          # squash & stretch spring
var _jiggle_v := 0.0
var _calm := false          # jeet ke naach mein jiggle jaldi shaant (rubber jaisa lamba-chhota na ho)
var debug_no_mouth := false # sirf debug probe: munh wala blend shape band (phone par galti dhoondhne ke liye)
var debug_no_face := false  # sirf debug probe: chehre ke saare shapes (blink, munh, bhauein) band
var debug_no_fat := false   # sirf debug probe: "fat" shape band (mota nahi dikhega)
var mouth_max := 1.0        # munh kitna khul sakta hai (Characters.LIST "mouth_max")
static var debug_no_fix := false   # sirf debug probe: _fix_mesh (shorts ka rang) band
var _state := ""
var _detail_mats: Array = []   # normal map wale (Blender-bake) materials: mota hone par detail fade


func _ready() -> void:
	pivot = Node3D.new()
	pivot.name = "FlipPivot"
	pivot.position = Vector3(0, pivot_height, 0)
	add_child(pivot)
	model = load(model_path).instantiate()
	model.position = Vector3(0, -pivot_height, 0)
	pivot.add_child(model)
	anim = model.find_child("AnimationPlayer", true, false)
	for m in model.find_children("*", "MeshInstance3D", true, false):
		mesh = m
		break
	if not debug_no_fix:
		_fix_mesh()
	for n in ["fat", "blink", "mouth_open", "brows_up"]:
		_shape[n] = mesh.find_blend_shape_by_name(n)
	_setup_materials()
	if anim:
		for a in LOOPING:
			if anim.has_animation(a):
				anim.get_animation(a).loop_mode = Animation.LOOP_LINEAR
		anim.animation_finished.connect(_on_anim_finished)
	_fat_shown = fat
	play("idle")


# Load par mesh ke do ilaaj (mesh sirf ek baar banta hai):
# 1. PHONE KEEL (Mali GPU, Nov 2026): model ke CHHOTE tukde (munh, aankh, aankh ki chamak, Squeezy ke baal /
#    kapde) GPU par blend shapes + haddi-animation ke saath bigad jaate the: unke kuch kone pairon tak khinch
#    jaate the (munh se kaali keel, aankhon se patli safed lakeerein), jump / flip / jeet par. Shape us tukde
#    par ho ya na ho, GPU har tukde par shapes chalata hai. Laptop par nahi hota.
#    Ilaaj: GPU blend shapes sirf sabse bade tukde "Skin" par. Baaki har tukda alag MeshInstance3D, BINA
#    blend shapes (sirf haddiyon ke saath):
#      - jis par koi shape nahi (aankh, chamak): seedha, kabhi badalta nahi
#      - jis par shape hai (munh, baal, kapde): shapes CPU par jodte hain (_update_parts, sirf jab weight badle)
#    (Relative blend mode wala ilaaj phone par aankhein gehri kar deta tha, isliye wo nahi.)
# 2. Shorts ke neeche khaal par laga laal rang jo kinari se neeche dikhta tha (_fix_shorts_paint).
var _parts: Array = []      # [{mi, arrays, base, shapes {naam: kone}, mat, done {}}] alag kiye tukde


func _fix_mesh() -> void:
	var old := mesh.mesh as ArrayMesh
	if old == null or old.get_blend_shape_count() == 0:
		return
	var skin_s := -1
	var cloth_s := -1
	var biggest := -1
	var biggest_n := -1
	for s in old.get_surface_count():
		var mat := old.surface_get_material(s)
		var nm_s: String = mat.resource_name if mat else ""
		if nm_s == "Skin":
			skin_s = s
		elif nm_s == "Cloth":
			cloth_s = s
		var n: int = old.surface_get_array_len(s)
		if n > biggest_n:
			biggest_n = n
			biggest = s
	var keep_s := skin_s if skin_s >= 0 else biggest      # sirf ye GPU shapes ke saath rahega
	if old.get_surface_count() < 2 or old.blend_shape_mode != Mesh.BLEND_SHAPE_MODE_NORMALIZED:
		return
	# 2. shorts ka rang (Skin par)
	var skin_arr := old.surface_get_arrays(keep_s)
	if skin_s >= 0 and cloth_s >= 0 and skin_arr[Mesh.ARRAY_COLOR] != null:
		var cols: PackedColorArray = skin_arr[Mesh.ARRAY_COLOR]
		if _fix_shorts_paint(skin_arr[Mesh.ARRAY_VERTEX], cols, old.surface_get_arrays(cloth_s)[Mesh.ARRAY_VERTEX]) > 0:
			skin_arr[Mesh.ARRAY_COLOR] = cols
	# main mesh: sirf Skin, saare blend shapes ke saath
	var nm := ArrayMesh.new()
	nm.blend_shape_mode = old.blend_shape_mode
	for b in old.get_blend_shape_count():
		nm.add_blend_shape(old.get_blend_shape_name(b))
	nm.add_surface_from_arrays(old.surface_get_primitive_type(keep_s), skin_arr, old.surface_get_blend_shape_arrays(keep_s))
	nm.surface_set_material(0, old.surface_get_material(keep_s))
	nm.surface_set_name(0, old.surface_get_name(keep_s))
	# 1. baaki tukde alag
	for s in old.get_surface_count():
		if s == keep_s:
			continue
		var arrays := old.surface_get_arrays(s)
		var base: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var bsa := old.surface_get_blend_shape_arrays(s)
		var shapes := {}
		for b in old.get_blend_shape_count():
			var sv: PackedVector3Array = bsa[b][Mesh.ARRAY_VERTEX]
			for i in base.size():
				if base[i].distance_squared_to(sv[i]) > 1e-6:      # 1 mm se zyada
					shapes[String(old.get_blend_shape_name(b))] = sv
					break
		var mi := MeshInstance3D.new()
		mi.name = "Part_" + String(old.surface_get_name(s))
		mi.mesh = ArrayMesh.new()
		mesh.get_parent().add_child(mi)       # mesh ka bhai: skeleton ka raasta same rehta hai
		mi.transform = mesh.transform
		mi.skin = mesh.skin
		mi.skeleton = mesh.skeleton
		mi.cast_shadow = mesh.cast_shadow
		var part := {"mi": mi, "arrays": arrays, "base": base, "shapes": shapes,
			"mat": old.surface_get_material(s), "name": old.surface_get_name(s), "done": {}}
		_parts.append(part)
		_build_part(part, {})
	mesh.mesh = nm


# Alag kiye tukdon ko shape weights par banao (CPU par: base + har shape ka farak x weight). Sirf badalne par.
func _update_parts(w: Dictionary) -> void:
	for part in _parts:
		if part.shapes.is_empty():
			continue                  # aankh / chamak: kabhi nahi badalte
		var changed := false
		for n in part.shapes:
			if absf(float(w.get(n, 0.0)) - float(part.done.get(n, -1.0))) > 0.003:
				changed = true
		if changed:
			_build_part(part, w)


func _build_part(part: Dictionary, w: Dictionary) -> void:
	var base: PackedVector3Array = part.base
	var v := base.duplicate()
	for n in part.shapes:
		var f := float(w.get(n, 0.0))
		part.done[n] = f
		if f == 0.0:
			continue
		var t: PackedVector3Array = part.shapes[n]
		for i in v.size():
			v[i] += (t[i] - base[i]) * f
	var arrays: Array = part.arrays.duplicate()
	arrays[Mesh.ARRAY_VERTEX] = v
	var mi: MeshInstance3D = part.mi
	var am := mi.mesh as ArrayMesh
	am.clear_surfaces()
	am.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	am.surface_set_material(0, part.mat)
	am.surface_set_name(0, part.name)
	if mi.has_meta("mat"):         # surface naya bana: apna (taiyaar) material phir lagao
		mi.set_surface_override_material(0, mi.get_meta("mat"))


# Shorts ke neeche khaal par laal rang (model banate waqt darar chhupane ke liye) kinari ke neeche
# jaangh par beh gaya tha. Kinari se PAINT_ABOVE_HEM upar tak ke laal kone aas-paas ki saadi khaal ke rang
# mein badal do (us unchai par khaal kinari ke neeche / bilkul paas hai, dikhti hai). Usse upar laal hi rehne
# do, taaki chalte / baithte waqt shorts ke beech se khaal na jhaanke. Return = kitne kone badle.
const PAINT_CELL := 0.03         # 3D grid ka khaana (game units)
const PAINT_MAX_Y := 0.75        # sirf pairon / kamar tak (munh ke laal hisse ko mat chhuo)
const PAINT_ABOVE_HEM := 0.10    # kinari se kitna upar tak rang badlo (game units)


static func _is_red(c: Color) -> bool:
	return c.r > 0.3 and c.g < c.r * 0.44      # saadi khaal ka g/r ~0.47, shorts ka laal ~0.09


static func _cell(p: Vector3) -> Vector3i:
	return Vector3i(floori(p.x / PAINT_CELL), floori(p.y / PAINT_CELL), floori(p.z / PAINT_CELL))


static func _fix_shorts_paint(sv: PackedVector3Array, sc: PackedColorArray, cv: PackedVector3Array) -> int:
	var hem := 99.0                  # shorts ki kinari: chappal (y < 0.2) chhod kar kapde ka sabse neecha kona
	for p in cv:
		if p.y > 0.2:
			hem = minf(hem, p.y)
	if hem > 90.0:
		return 0
	var plain := {}                  # saadi khaal ke rang, 3D grid mein
	for i in sv.size():
		if sv[i].y < PAINT_MAX_Y and not _is_red(sc[i]):
			var k := _cell(sv[i])
			if not plain.has(k):
				plain[k] = []
			plain[k].append(sc[i])
	var n := 0
	for i in sv.size():
		var p := sv[i]
		if p.y > PAINT_MAX_Y or not _is_red(sc[i]):
			continue
		if p.y > hem + PAINT_ABOVE_HEM:
			continue                 # shorts ke andar chhupa: laal hi rehne do (darar na dikhe)
		var acc := Color(0, 0, 0, 0)
		var cnt := 0
		var c := _cell(p)
		for r in range(1, 5):
			for dx in range(-r, r + 1):
				for dy in range(-r, r + 1):
					for dz in range(-r, r + 1):
						for col in plain.get(c + Vector3i(dx, dy, dz), []):
							acc += col
							cnt += 1
			if cnt >= 4:
				break
		if cnt > 0:
			sc[i] = Color(acc.r / cnt, acc.g / cnt, acc.b / cnt, sc[i].a)
			n += 1
	return n


func _setup_materials() -> void:
	# Colours (incl. baked AO + blush) live in vertex colours.
	for part in _parts:
		if part.mat is StandardMaterial3D:
			var pm := _prep_material(part.mat)
			part.mi.set_meta("mat", pm)
			part.mi.set_surface_override_material(0, pm)
			if pm.normal_enabled and pm.normal_texture:
				_detail_mats.append(pm)
	for i in mesh.get_surface_override_material_count():
		var src = mesh.mesh.surface_get_material(i)
		if src is StandardMaterial3D:
			var mat := _prep_material(src)
			mesh.set_surface_override_material(i, mat)
			if mat.normal_enabled and mat.normal_texture:
				_detail_mats.append(mat)


func _prep_material(src: StandardMaterial3D) -> StandardMaterial3D:
	var mat: StandardMaterial3D = src.duplicate()
	# Blender-bake wale model (dekho tools/char/blender_bake.py): rang texture mein hai,
	# vertex colour bhi lagaye to rang do baar (gehra) ho jaata. Baaki: rang vertex colour mein.
	mat.vertex_color_use_as_albedo = mat.albedo_texture == null
	mat.vertex_color_is_srgb = false
	# Body par kaale dhabbe nahi (Rahul): apni hi parchhai (haath ki body par) band -
	# zameen/pillar par parchhai pehle jaisi padti hai. Aur "wrap" roshni: andhere wali side
	# bhi narm roshni le, kaali na dikhe.
	mat.disable_receive_shadows = true
	if mat.resource_name in ["Skin", "Cloth", "Hair"]:
		mat.diffuse_mode = BaseMaterial3D.DIFFUSE_LAMBERT_WRAP
	if mat.resource_name == "Glint":
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	elif mat.resource_name in ["Skin", "Cloth"]:
		mat.rim_enabled = true
		mat.rim = 0.15
		mat.rim_tint = 0.3
	return mat


# ------------------------------------------------------------------ public API
func play(state: String, blend := -1.0) -> void:
	if anim == null or not anim.has_animation(state):
		return
	_state = state
	anim.play(state, blend_time if blend < 0.0 else blend)
	match state:
		"fall", "fail":
			_mouth_target = 1.0
			_brows_target = 1.0
		"victory":
			_mouth_target = 0.6
			_brows_target = 0.6
		"sad":
			_mouth_target = 0.0
			_brows_target = 0.0
		_:
			_mouth_target = 0.0
			_brows_target = 0.0


func jump() -> void:
	_calm = false
	play("jump", 0.05)
	anim.queue("tuck")


func start_falling() -> void:
	play("fall", 0.12)


func smash(grow := 0.1) -> void:
	play("smash", 0.03)
	anim.queue("sit")
	fat = fat + grow
	_jiggle_v -= 9.0            # big squash, the spring bounces it back
	_mouth = 1.0
	_brows = 1.0


func win() -> void:
	_calm = true
	_jiggle_v *= 0.4            # aakhri smash ka bada squash aadha (naach saaf dikhe)
	play("victory", 0.15)


func lose() -> void:
	play("sad", 0.2)


func fall_off() -> void:
	play("fail", 0.1)


func set_flip_angle(radians: float) -> void:
	pivot.rotation.x = radians


func set_fat(v: float, instant := false) -> void:
	fat = v
	if instant:
		_fat_shown = fat


# ------------------------------------------------------------------ per-frame
func _process(delta: float) -> void:
	if mesh == null:
		return
	# fat grows with a little overshoot wobble
	_fat_shown = lerpf(_fat_shown, fat, 1.0 - exp(-8.0 * delta))
	# squash/stretch spring (belly jiggle)
	var k := 180.0
	var damp := 28.0 if _calm else 9.0     # 28 ~ critical damping (k=180): bina uchhle ruk jaata hai
	_jiggle_v += (-k * _jiggle - damp * _jiggle_v) * delta
	_jiggle += _jiggle_v * delta
	var j := clampf(_jiggle, -0.35, 0.35)
	pivot.scale = Vector3(1.0 - j * 0.6, 1.0 + j, 1.0 - j * 0.6)
	pivot.position.y = pivot_height * pivot.scale.y
	# face
	_mouth = lerpf(_mouth, _mouth_target, 1.0 - exp(-10.0 * delta))
	_brows = lerpf(_brows, _brows_target, 1.0 - exp(-10.0 * delta))
	if auto_blink:
		_blink_timer -= delta
		if _blink_timer <= 0.0:
			_blink_timer = randf_range(1.8, 4.5)
			_blink = 1.0
	_blink = maxf(0.0, _blink - delta * 7.0)
	_update_parts({"fat": 0.0 if debug_no_fat else _fat_shown,
		"mouth_open": 0.0 if (debug_no_mouth or debug_no_face) else minf(_mouth, mouth_max),
		"brows_up": 0.0 if debug_no_face else _brows,
		"blink": 0.0 if debug_no_face else _blink_curve()})
	_set_shape("fat", 0.0 if debug_no_fat else _fat_shown)
	# Muscles/abs ki baked detail patle shape ki hai; pet phoolne par wahi lakeer ban jaati.
	# Isliye mota hone ke saath normal map dheere band (1 -> 0.1).
	for m in _detail_mats:
		m.normal_scale = lerpf(1.0, 0.1, clampf(_fat_shown * 1.6, 0.0, 1.0))
	_set_shape("blink", 0.0 if debug_no_face else _blink_curve())
	_set_shape("mouth_open", 0.0 if (debug_no_mouth or debug_no_face) else minf(_mouth, mouth_max))
	_set_shape("brows_up", 0.0 if debug_no_face else _brows)


func _blink_curve() -> float:
	if _state == "sad":
		return 0.45
	# 0 -> 1 -> 0 over the blink
	return sin(clampf(_blink, 0.0, 1.0) * PI)


func _set_shape(n: String, v: float) -> void:
	var i: int = _shape.get(n, -1)
	if i >= 0:
		mesh.set_blend_shape_value(i, v)


func _on_anim_finished(a: StringName) -> void:
	if a == &"smash":
		smash_finished.emit()
