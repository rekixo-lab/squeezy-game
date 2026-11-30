extends Node

# Screens ko sambhalta hai: Home -> Level map / Settings / Store / Characters -> Game

var game: Game
var root: Control
var home: HomeScreen
var map: LevelMap
var settings: SettingsScreen
var store: StoreScreen
var chars: CharacterScreen
var store_back: Control = null     # Shop band hone par kahan lautna hai


func _ready() -> void:
	GameData.load_data()
	# DEBUG PROBE (memory leak dhoondhne ke liye, sirf debug build): user://probe.txt mein flags.
	# adb se: adb shell run-as com.rekixo.squeezygame sh -c 'echo no_ads > files/probe.txt'
	#   blank    = kuch nahi, sirf khaali screen (engine/driver khud leak karta hai?)
	#   no_ads   = AdMob band      no_audio = awaaz band      no_msaa = 3D MSAA band
	var probe := ""
	if OS.is_debug_build() and FileAccess.file_exists("user://probe.txt"):
		probe = FileAccess.get_file_as_string("user://probe.txt")
		print("[PROBE] flags: ", probe.strip_edges())
	if OS.is_debug_build():
		add_child(PerfLog.new())    # lag naapne ke liye logcat mein [PERF] lines (release mein nahi)
	if probe.contains("blank"):
		var cr := ColorRect.new()
		cr.color = Color(0.2, 0.3, 0.6)
		cr.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var cl := CanvasLayer.new()
		cl.add_child(cr)
		add_child(cl)
		return
	if probe.contains("no_msaa"):
		get_viewport().msaa_3d = Viewport.MSAA_DISABLED
	if not probe.contains("no_audio"):
		add_child(Audio.new())
	if not probe.contains("no_ads"):
		add_child(Ads.new())        # AdMob + consent (desktop par kuch nahi karta)

	game = Game.new()
	add_child(game)
	game.home_requested.connect(show_home)

	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.theme = UIKit.theme()
	layer.add_child(root)

	home = HomeScreen.new()
	root.add_child(home)
	home.play.connect(func(): start_level(GameData.unlocked))
	home.open_levels.connect(show_map)
	home.open_settings.connect(show_settings)
	home.open_shop.connect(show_characters)
	home.open_store.connect(show_store)

	map = LevelMap.new()
	root.add_child(map)
	map.back.connect(show_home)
	map.chosen.connect(start_level)

	settings = SettingsScreen.new()
	root.add_child(settings)
	settings.closed.connect(show_home)

	store = StoreScreen.new()
	root.add_child(store)
	store.closed.connect(func():
		if store_back == chars:
			show_characters()
		else:
			show_home())

	chars = CharacterScreen.new()
	root.add_child(chars)
	chars.closed.connect(show_home)
	chars.open_store.connect(func():
		store_back = chars
		_only(store)
		store.refresh())
	chars.changed.connect(func(id: String): game.player.set_character(id))

	show_home()
	if probe.contains("pose"):
		_probe_pose.call_deferred(probe)
	elif probe.contains("autoplay"):
		_probe_autoplay.call_deferred(probe)
	elif probe.contains("store"):
		show_store.call_deferred()       # DEBUG PROBE: seedha Shop (scroll naapne ke liye)


## DEBUG PROBE "autoplay": game khud khelta hai (AutoplayProbe), char=... se character, level=55 se shuru level.
## no_fix (purana tareeka: tukde alag nahi) / no_face / no_fat /
## no_mouth flags character par lagte hain. Phone par adb screenshots se galtiyan dekhne ke liye.
func _probe_autoplay(probe: String) -> void:
	var ch := "squeezy"
	for f in probe.strip_edges().split(","):
		if f.begins_with("char="):
			ch = f.substr(5)
	SqueezyMan.debug_no_fix = probe.contains("no_fix")
	var start := 1
	for f in probe.strip_edges().split(","):
		if f.begins_with("level="):
			start = int(f.substr(6))
	start_level(start)
	await get_tree().process_frame
	game.player.set_character("squeezy" if ch != "squeezy" else "panda")   # naya man banane ke liye
	await get_tree().process_frame
	game.player.set_character(ch)
	await get_tree().process_frame
	var man := game.player.man
	man.debug_no_mouth = probe.contains("no_mouth")
	man.debug_no_face = probe.contains("no_face")
	man.debug_no_fat = probe.contains("no_fat")
	var ap := AutoplayProbe.new()
	ap.level = start
	ap.game = game
	ap.main_node = self
	add_child(ap)
	print("[PROBE] autoplay char=%s flags=%s" % [ch, probe.strip_edges()])


## DEBUG PROBE "pose": character ko jeet wale pose mein, munh khula, saamne se dikhata hai (koi tap nahi).
## Flags: char=panda (kaunsa character), fat=1 (mota), no_lod (LOD band), no_mouth (munh wala shape band),
## no_face (chehre ke saare shapes band), no_fix (munh wala phone-fix band).
## Progress / coins save nahi hote (level jeeta nahi jaata, sirf dikhaya jaata hai).
func _probe_pose(probe: String) -> void:
	var ch := "squeezy"
	for f in probe.strip_edges().split(","):
		if f.begins_with("char="):
			ch = f.substr(5)
	start_level(1)
	await get_tree().create_timer(0.5).timeout
	game.set_process(false)            # camera ab hum chalayenge
	game.player.set_character("squeezy" if ch != "squeezy" else "panda")   # pehle doosra, taaki naya bane
	await get_tree().process_frame
	SqueezyMan.debug_no_fix = probe.contains("no_fix")
	game.player.set_character(ch)
	await get_tree().process_frame
	var man := game.player.man
	man.debug_no_mouth = probe.contains("no_mouth")
	man.debug_no_face = probe.contains("no_face")
	for f in probe.strip_edges().split(","):
		if f.begins_with("fat="):
			man.set_fat(float(f.substr(4)), true)
	if probe.contains("no_lod"):
		for gi in game.player.find_children("*", "GeometryInstance3D", true, false):
			gi.lod_bias = 128.0
	game.player.set_pose("win", 0.1)
	man._mouth_target = 1.0
	var cam := game.camera
	cam.position = game.player.position + Game.WIN_CAM * 0.8
	cam.look_at(game.player.position + Game.WIN_LOOK)
	print("[PROBE] pose ready char=%s no_lod=%s no_mouth=%s" % [ch, probe.contains("no_lod"), probe.contains("no_mouth")])


func _only(screen: Control) -> void:
	for s in [home, map, settings, store, chars]:
		s.visible = s == screen


func show_home() -> void:
	game.set_active(false)
	_only(home)
	home.refresh()


func show_map() -> void:
	_only(map)
	map.refresh()


func show_settings() -> void:
	_only(settings)


func show_store() -> void:
	store_back = null
	_only(store)
	store.refresh()


func show_characters() -> void:
	_only(chars)
	chars.tab = ""          # khulte hi abhi wale character ka tab
	chars.refresh()


func start_level(n: int) -> void:
	_only(null)
	game.set_active(true)
	game.start_level(n)


func _notification(what: int) -> void:
	# Android back button
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if home.visible:
			get_tree().quit()
		else:
			show_home()
