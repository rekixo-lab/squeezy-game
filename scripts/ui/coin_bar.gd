class_name CoinBar
extends Control

# Coin wali patti: sikka + ginti, aur shop khuli ho to aakhir mein laal (+) button

signal plus_pressed

const BAR := Vector2(303, 90)
const PLUS := Vector2(86, 86)

var amount: Label


func _init(_home_style: bool = false, show_shop: bool = false) -> void:
	# "+" patti ke daayein sire ke upar (thoda andar, Rahul); uske liye control thoda chauda
	var w := BAR.x + (PLUS.x * 0.27 if show_shop else 0.0)
	custom_minimum_size = Vector2(w, BAR.y)
	size = custom_minimum_size
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	UIKit.image(self, "v2/coinbar.png", Vector2.ZERO, BAR)
	amount = UIKit.label("0", 40, Color.WHITE, UIKit.PURPLE_DARK, 10)
	amount.position = Vector2(104, 14)
	amount.size = Vector2(150 if not show_shop else 120, 60)
	add_child(amount)
	if show_shop:
		var plus := UIKit.tex_button("v2/btn_plus.png", "", Vector2(w - PLUS.x, (BAR.y - PLUS.y) / 2.0), PLUS)
		plus.pressed.connect(func(): plus_pressed.emit())
		add_child(plus)
	refresh()


func refresh() -> void:
	amount.text = str(GameData.coins)
