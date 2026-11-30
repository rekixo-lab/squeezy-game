class_name AutoplayProbe
extends Node
## SIRF DEBUG PROBE (main.gd, flag "autoplay"): game khud khelta hai, taaki phone par adb screenshots se
## gameplay ki galtiyan (jaise character ki keel) dekhi ja sakein, bina phone par tap kiye.
## Level jeete / haare to agla / wahi level dobara. Progress / coins save NAHI hote (shuru ki value wapas).

var game: Game
var main_node: Node
var level := 1
var t := 0.0
var last_tap := -1.0
var _done_t := -1.0
var _coins := 0
var _unlocked := 1


func _ready() -> void:
	_coins = GameData.coins
	_unlocked = GameData.unlocked


func _physics_process(delta: float) -> void:
	if game == null:
		return
	t += delta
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
			var ta: float = maxf(dist - half * 0.8, 0.0) / Game.H_SPEED
			var y_then: float = bottom + float(game.vel_y) * ta - 0.5 * Game.GRAVITY * ta * ta
			# kabhi-kabhi zyada taps (flip) bhi, jaise asli khiladi
			var extra := fmod(t, 5.0) < 1.0
			if (dist > half * 0.8 and y_then < surface + 0.35 and t - last_tap > 0.12) or (extra and t - last_tap > 0.3):
				game._on_tap()
				last_tap = t
		Game.S.WON, Game.S.LOST, Game.S.FALLING:
			if _done_t < 0.0:
				_done_t = t
			elif t - _done_t > 3.0:
				_done_t = -1.0
				if game.state == Game.S.WON:
					level = level + 1 if level < GameData.MAX_LEVEL else 1
				GameData.coins = _coins
				GameData.unlocked = _unlocked
				GameData.save_data()
				main_node.start_level(level)
				game.set_process(true)
