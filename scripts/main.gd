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
	add_child(Audio.new())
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
