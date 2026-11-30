extends SceneTree
## DEV TEST (export mein nahi jaata). Game ko lagatar bahut saare levels khilata hai (characters badal-badal kar)
## aur har level ke baad memory / objects / nodes / draw calls print karta hai.
## Agar ye numbers har level ke saath badhte hi jaayein = memory leak (phone par game band hone ki wajah).
## GPU chahiye (draw calls / video memory ke liye), headless nahi:
##   godot --path . --resolution 720x1280 --script tools/test_memory.gd -- [levels=20]
## Aakhir mein "LEAK?" check: pehle aur aakhri 5 levels ka average compare.

var main: Node
var game: Game
var rows: Array = []


func _initialize() -> void:
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_run.call_deferred()


func _wait(sec: float) -> void:
	await create_timer(sec).timeout


func _snap() -> Dictionary:
	return {
		"obj": int(Performance.get_monitor(Performance.OBJECT_COUNT)),
		"node": int(Performance.get_monitor(Performance.OBJECT_NODE_COUNT)),
		"orphan": int(Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT)),
		"res": int(Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)),
		"mem_mb": Performance.get_monitor(Performance.MEMORY_STATIC) / 1048576.0,
		"vram_mb": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0,
		"tex_mb": Performance.get_monitor(Performance.RENDER_TEXTURE_MEM_USED) / 1048576.0,
		"draws": int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		"objs3d": int(Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME)),
		"prims": int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)),
		"fps": int(Performance.get_monitor(Performance.TIME_FPS)),
	}


func _run() -> void:
	var n := 20
	var args := OS.get_cmdline_user_args()
	if args.size() > 0:
		n = int(args[0])
	await _wait(1.5)
	game = main.game
	var char_was: String = GameData.character
	var unlocked_was: int = GameData.unlocked
	var coins_was: int = GameData.coins
	var s0 := _snap()
	print("START  obj=%d node=%d res=%d mem=%.1fMB vram=%.1fMB" % [s0.obj, s0.node, s0.res, s0.mem_mb, s0.vram_mb])
	print("lvl char       result   obj   node orphan  res  mem_MB vram_MB tex_MB draws objs3d   prims  fps peak_draws")
	for i in n:
		var L := i + 1
		var c: Dictionary = Characters.LIST[i % Characters.LIST.size()]
		GameData.character = c.id
		main.start_level(L)
		game.player.set_character(c.id)
		var r: Array = await _play()
		var res: String = r[0]
		var peak: Dictionary = r[1]
		main.show_home()
		await _wait(0.5)
		var s := _snap()
		rows.append(s)
		print("%3d %-10s %-7s %5d %6d %5d %5d %7.1f %7.1f %6.1f %5d %6d %7d %4d %5d" % [L, c.id, res, s.obj, s.node, s.orphan,
			s.res, s.mem_mb, s.vram_mb, s.tex_mb, peak.draws, peak.objs3d, peak.prims, peak.fps, peak.draws])
	GameData.character = char_was
	GameData.unlocked = unlocked_was
	GameData.coins = coins_was
	GameData.save_data()
	if rows.size() >= 10:
		var a := _avg(rows.slice(0, 5))
		var b := _avg(rows.slice(rows.size() - 5))
		print("")
		print("LEAK? pehle 5 vs aakhri 5 levels (home screen par):")
		for k in ["obj", "node", "orphan", "res", "mem_mb", "vram_mb"]:
			var grow: float = b[k] - a[k]
			print("  %-8s %9.1f -> %9.1f  (%+.1f)%s" % [k, a[k], b[k], grow, "  <-- badh raha hai" if grow > maxf(absf(a[k]) * 0.05, 1.0) else ""])
	quit()


func _avg(rs: Array) -> Dictionary:
	var out := {}
	for k in ["obj", "node", "orphan", "res", "mem_mb", "vram_mb"]:
		var s := 0.0
		for r in rs:
			s += float(r[k])
		out[k] = s / rs.size()
	return out


## autoplay_capture.gd jaisa hi khelna (bina screenshots). Return [result, peak render stats]
func _play() -> Array:
	var t := 0.0
	var last_tap := -1.0
	var peak := {"draws": 0, "objs3d": 0, "prims": 0, "fps": 999}
	while t < 90.0:
		await physics_frame
		var dt := 1.0 / Engine.physics_ticks_per_second
		t += dt
		var s := _snap()
		peak.draws = maxi(peak.draws, s.draws)
		peak.objs3d = maxi(peak.objs3d, s.objs3d)
		peak.prims = maxi(peak.prims, s.prims)
		if t > 2.0:
			peak.fps = mini(peak.fps, s.fps)
		match game.state:
			Game.S.READY, Game.S.SITTING:
				if t - last_tap > 0.25:
					game._on_tap()
					last_tap = t
			Game.S.AIR:
				var tpos: Vector3 = game.stop_pos[game.target]
				var surface := tpos.y
				var obj: SmashObject = game.stop_obj[game.target]
				if obj and not obj.smashed:
					surface += obj.height()
				var p: Vector3 = game.player.position
				var bottom: float = p.y - game.player.sit_h()
				var dist := Vector2(tpos.x - p.x, tpos.z - p.z).length()
				var half: float = game.stop_half[game.target]
				var t_arrive := maxf(dist - half * 0.8, 0.0) / Game.H_SPEED
				var y_then := bottom + game.vel_y * t_arrive - 0.5 * Game.GRAVITY * t_arrive * t_arrive
				if dist > half * 0.8 and y_then < surface + 0.35 and t - last_tap > 0.12:
					game._on_tap()
					last_tap = t
			Game.S.WON:
				await _wait(1.5)
				return ["WON", peak]
			Game.S.LOST, Game.S.FALLING:
				await _wait(1.5)
				return ["LOST", peak]
	return ["TIMEOUT", peak]
