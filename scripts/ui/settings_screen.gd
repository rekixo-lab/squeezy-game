class_name SettingsScreen
extends Control

# Settings: Music / Sound / Effect ON-OFF, Help, Quit, Privacy Policy (hamesha), Privacy options (sirf UMP REQUIRED)

signal closed


const PRIVACY_URL := "https://squeezy-game.rekixo.com/privacy-policy.html"
const HEADER_H := 150.0                # upar ki "Settings" patti (design units)
const HEADER_COL := Color(0.204, 0.345, 0.992)
const BODY_COL := Color(0.122, 0.157, 0.373)

var hdr: Control
var body: Control
var top_fill: ColorRect
var privacy: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# Lambe phone: header upar (notch ke neeche) chipka, baaki panel neeche ki jagah ke beech mein
	var base := ColorRect.new()
	base.color = BODY_COL
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)
	top_fill = ColorRect.new()
	top_fill.color = HEADER_COL
	top_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(top_fill)

	# Pehle settings_bg.jpg (button chhapi image) thi: naye button ke peeche purane jhaankte the
	# (Help ke charon taraf safed, OFF ke peeche hara). Ab sab code se, koi chhapi image nahi.
	hdr = Control.new()
	hdr.size = Vector2(UIKit.W, HEADER_H)
	hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hdr)
	var title := UIKit.label("Settings", 72, Color.WHITE, Color(0.1, 0.15, 0.5), 14)
	title.position = Vector2(0, 30)
	title.size = Vector2(UIKit.W, 100)
	hdr.add_child(title)
	var close := UIKit.tex_button("v2/btn_close.png", "", Vector2(603, 26), Vector2(98, 98))
	close.pressed.connect(func(): closed.emit())
	hdr.add_child(close)

	body = Control.new()
	body.size = Vector2(UIKit.W, UIKit.H - HEADER_H)
	body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(body)
	# gol kinaron wala panel: Music / Sound / Effect
	var panel := Panel.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.1, 0.13, 0.33)
	sb.border_color = Color(0.36, 0.42, 0.95)
	sb.set_border_width_all(4)
	sb.set_corner_radius_all(34)
	panel.add_theme_stylebox_override("panel", sb)
	panel.position = Vector2(36, 50)
	panel.size = Vector2(648, 330)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	body.add_child(panel)
	var rows := [["music", "Music", "v2/icon_music.png"], ["sound", "Sound", "v2/icon_sound.png"], ["effects", "Effect", "v2/icon_effect.png"]]
	for i in 3:
		var y := 50.0 + 15.0 + i * 100.0
		var ic := UIKit.image(body, rows[i][2], Vector2(78, y + 14), Vector2(72, 72))
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var nl := UIKit.label(rows[i][1], 48, Color.WHITE, Color(0.06, 0.08, 0.25), 10)
		nl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		nl.position = Vector2(172, y)
		nl.size = Vector2(260, 100)
		body.add_child(nl)
		var p := Pill.new()
		p.key = rows[i][0]
		p.position = Vector2(452, y + 15)
		p.size = Vector2(196, 72)
		body.add_child(p)
		if i < 2:
			var sep := ColorRect.new()
			sep.color = Color(0.25, 0.3, 0.62)
			sep.position = Vector2(72, y + 98)
			sep.size = Vector2(576, 3)
			sep.mouse_filter = Control.MOUSE_FILTER_IGNORE
			body.add_child(sep)

	var help := UIKit.tex_button("v2/btn_help.png", "", Vector2(76, 450), Vector2(568, 136))
	help.pressed.connect(_show_help)
	body.add_child(help)
	var quit := UIKit.tex_button("v2/btn_quit.png", "", Vector2(76, 620), Vector2(568, 138))
	quit.pressed.connect(func(): get_tree().quit())
	body.add_child(quit)

	# Privacy Policy: HAR desh mein hamesha dikhe (Play policy: app ke andar policy ka link zaroori)
	var policy := _link_button("Privacy Policy", 945)
	policy.pressed.connect(func():
		Audio.play("click")
		var err := OS.shell_open(PRIVACY_URL)
		if err != OK:
			push_warning("Privacy policy link nahi khula: %s" % error_string(err)))
	body.add_child(policy)

	# Privacy options (ads consent dobara chunna): sirf jab UMP kahe REQUIRED (EU/UK GDPR ya US states)
	privacy = _link_button("Privacy options", 1015)
	privacy.pressed.connect(func():
		Audio.play("click")
		Ads.I.show_privacy_options())
	body.add_child(privacy)
	privacy.visible = false
	visibility_changed.connect(_update_privacy)
	if Ads.I:
		Ads.I.consent_changed.connect(_update_privacy)

	resized.connect(_layout)
	_layout()


# Quit ke neeche chhota text-link (design y = 720x1280 frame mein)
func _link_button(text: String, design_y: float) -> Button:
	var b := Button.new()
	b.text = text
	b.flat = true
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 34)
	b.add_theme_color_override("font_color", Color(0.75, 0.82, 1.0))
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color(0.75, 0.82, 1.0))
	b.position = Vector2(160, design_y - HEADER_H)
	b.size = Vector2(400, 64)
	return b


func _update_privacy() -> void:
	privacy.visible = Ads.I != null and Ads.I.privacy_options_required()


func _layout() -> void:
	var sz := size
	if sz.x <= 0 or sz.y <= 0:
		return
	var safe := UIKit.safe_insets(self)
	var x := (sz.x - UIKit.W) / 2.0
	hdr.position = Vector2(x, safe.top)
	top_fill.position = Vector2.ZERO
	top_fill.size = Vector2(sz.x, safe.top + HEADER_H)
	var free_top: float = safe.top + HEADER_H
	var free_h: float = sz.y - safe.bottom - free_top
	body.position = Vector2(x, free_top + maxf(0.0, (free_h - body.size.y) / 2.0))


func _show_help() -> void:
	var m := ModalBox.open(self, "HOW TO PLAY",
		"Tap to jump.\nTap again in the air to fly higher.\nLand on the object to squeeze it!\n\nTall platforms need more taps.\nDon't fall into the water!")
	m.add_button("green", "OK", m.close)


# ON / OFF wala button
class Pill extends TextureButton:
	var key := "music"
	var txt: Label
	var bg: UIKit.Pill3       # hari / laal patti, gol sire bina khinche

	func _ready() -> void:
		ignore_texture_size = true
		stretch_mode = TextureButton.STRETCH_SCALE
		focus_mode = Control.FOCUS_NONE
		bg = UIKit.Pill3.new()
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(bg)
		txt = UIKit.label("", 40, Color.WHITE, Color.BLACK, 10)
		txt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		txt.offset_bottom = -6
		add_child(txt)
		pressed.connect(_toggle)
		button_down.connect(func(): modulate = Color(0.85, 0.85, 0.85))
		button_up.connect(func(): modulate = Color.WHITE)
		_show()

	func _value() -> bool:
		match key:
			"music":
				return GameData.music
			"sound":
				return GameData.sound
		return GameData.effects

	func _toggle() -> void:
		var v := not _value()
		match key:
			"music":
				GameData.music = v
				Audio.update_music()
			"sound":
				GameData.sound = v
			_:
				GameData.effects = v
		GameData.save_data()
		Audio.play("click")
		_show()

	func _show() -> void:
		var on := _value()
		bg.texture = UIKit.tex("v2/btn_green.png" if on else "v2/btn_red.png")
		txt.text = "ON" if on else "OFF"
		txt.add_theme_color_override("font_outline_color", Color(0.1, 0.4, 0.03) if on else Color(0.45, 0.02, 0.08))
