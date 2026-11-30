extends SceneTree
## DEV TEST (export mein nahi jaata). Characters.LIST ke HAR character ko check karta hai:
##  - .glb load hota hai, AnimationPlayer + 9 animations + blend shapes ("fat" zaroori) hain
##  - Player ban kar game wale saare moves chalte hain: khada, jump, flip, girna, smash,
##    mota hona, jeetna, haarna, paani mein girna (koi crash / error nahi)
##  - Characters.TEST_ALL_FREE chalu ho (debug): sab characters "owned", aur chuna hua character save/load ke baad bhi wahi
## Headless chalta hai (GPU nahi chahiye):
##   godot --headless --path . --script tools/test_characters.gd
## Sab theek = "ALL OK" aur exit code 0. Koi galti = "FAIL ..." lines aur exit code 1.

const ANIMS := ["idle", "jump", "tuck", "fall", "smash", "sit", "victory", "fail", "sad"]
const SHAPES := ["fat", "blink", "mouth_open", "brows_up"]

var fails: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String) -> void:
	if not ok:
		fails.append(what)
		print("  FAIL ", what)


func _run() -> void:
	print("Characters: %d" % Characters.LIST.size())
	var ids := {}
	for c in Characters.LIST:
		print("== %s (%s)" % [c.name, c.id])
		_check(not ids.has(c.id), "%s: id do baar hai" % c.id)
		ids[c.id] = true
		_check(Characters.info(c.id).id == c.id, "%s: Characters.info galat" % c.id)
		_check(ResourceLoader.exists(c.model), "%s: model nahi mila %s" % [c.id, c.model])
		_check(ResourceLoader.exists("res://ui/" + str(c.portrait)), "%s: photo nahi mili ui/%s" % [c.id, c.portrait])
		if Characters.test_all_free():
			_check(Characters.owned(c.id), "%s: debug test mode mein owned nahi" % c.id)
		if not ResourceLoader.exists(c.model):
			continue
		await _check_model(c)
		await _play_moves(c)

	# Debug test mode: chuna hua character save + load ke baad bhi wahi rahe
	if Characters.test_all_free() and Characters.LIST.size() > 1:
		var keep_char := GameData.character
		var last: String = Characters.LIST[-1].id
		GameData.character = last
		GameData.save_data()
		GameData.load_data()
		_check(GameData.character == last, "save/load ke baad character '%s' ki jagah '%s'" % [last, GameData.character])
		GameData.character = keep_char
		GameData.save_data()

	print("")
	if fails.is_empty():
		print("ALL OK: %d characters, sab moves chale" % Characters.LIST.size())
		quit(0)
	else:
		print("FAILED: %d galti" % fails.size())
		for f in fails:
			print(" - ", f)
		quit(1)


func _check_model(c: Dictionary) -> void:
	var m := SqueezyMan.new()
	m.model_path = c.model
	m.pivot_height = float(c.pivot)
	root.add_child(m)
	await process_frame
	_check(m.anim != null, "%s: AnimationPlayer nahi" % c.id)
	if m.anim:
		for a in ANIMS:
			_check(m.anim.has_animation(a), "%s: animation '%s' nahi" % [c.id, a])
	_check(m.mesh != null, "%s: mesh nahi" % c.id)
	if m.mesh:
		for s in SHAPES:
			_check(m.mesh.find_blend_shape_by_name(s) >= 0, "%s: blend shape '%s' nahi" % [c.id, s])
	m.queue_free()
	await process_frame


func _play_moves(c: Dictionary) -> void:
	var keep_char := GameData.character
	GameData.character = c.id
	var p := Player.new()
	root.add_child(p)
	await process_frame
	_check(p.char_id == c.id and p.man != null, "%s: Player par character nahi laga" % c.id)
	if p.man == null:
		p.queue_free()
		GameData.character = keep_char
		return
	var man := p.man
	var steps := [
		func(): p.set_pose("stand", 0.1),
		func(): man.jump(),
		func(): p.add_flip(),
		func(): p.update_spin(0.3),
		func(): p.finish_spin(),
		func(): man.start_falling(),
		func(): p.squish(),
		func(): man.smash(0.1),
		func(): p.grow(0.3),
		func(): p.cheer(),
		func(): man.win(),
		func(): man.lose(),
		func(): man.fall_off(),
		func(): p.reset(Vector3.ZERO),
	]
	for s in steps:
		s.call()
		for i in 6:
			await process_frame
	_check(is_instance_valid(man), "%s: moves ke baad model gayab" % c.id)
	print("  moves OK")
	p.queue_free()
	GameData.character = keep_char
	await process_frame
