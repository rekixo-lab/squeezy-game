class_name GameData
extends RefCounted

# Saari save hone wali cheezein: coins, diamonds, kaunsa level khula hai, settings

const MAX_LEVEL := 200
const PATH := "user://save.cfg"

static var coins := 0
static var diamonds := 0      # Store se (characters kharidne ke liye)
static var character := "squeezy"            # chuna hua character (Characters.LIST id)
static var owned_chars: Array = ["squeezy"]   # khareede hue characters
static var ad_offers: Dictionary = {}   # Shop ke "ad dekho" offers: id -> kitne ad dekh liye
static var unlocked := 1        # sabse bada khula level
static var music := true
static var sound := true
static var effects := true


static func load_data() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(PATH) != OK:
		return
	coins = int(cfg.get_value("game", "coins", 0))
	diamonds = int(cfg.get_value("game", "diamonds", 0))
	owned_chars = Array(cfg.get_value("game", "owned_chars", ["squeezy"]))
	if not owned_chars.has("squeezy"):
		owned_chars.append("squeezy")
	character = str(cfg.get_value("game", "character", "squeezy"))
	# Characters.owned(): debug test mode mein sab apne (restart par chuna hua character na hate)
	if not Characters.owned(character) or Characters.info(character).id != character:
		character = "squeezy"       # khareeda nahi / character game se hat gaya (jaise Strongman)
	unlocked = clampi(int(cfg.get_value("game", "unlocked", cfg.get_value("game", "level", 1))), 1, MAX_LEVEL)
	ad_offers = Dictionary(cfg.get_value("game", "ad_offers", {}))
	music = bool(cfg.get_value("settings", "music", true))
	sound = bool(cfg.get_value("settings", "sound", true))
	effects = bool(cfg.get_value("settings", "effects", true))


static func save_data() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("game", "coins", coins)
	cfg.set_value("game", "diamonds", diamonds)
	cfg.set_value("game", "owned_chars", owned_chars)
	cfg.set_value("game", "character", character)
	cfg.set_value("game", "unlocked", unlocked)
	cfg.set_value("game", "ad_offers", ad_offers)
	cfg.set_value("settings", "music", music)
	cfg.set_value("settings", "sound", sound)
	cfg.set_value("settings", "effects", effects)
	cfg.save(PATH)


static func complete_level(level: int) -> void:
	if level >= unlocked and level < MAX_LEVEL:
		unlocked = level + 1
	save_data()
