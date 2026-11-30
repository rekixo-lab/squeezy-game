class_name StoreScreen
extends Control

# Shop: DIAMONDS packs (100/300/500/1000) game ke coins se (10k/30k/50k/100k), Billing.PRODUCTS.
# Bada pack = zyada bags (1, 2, 3, 4). Neeche FREE COINS: rewarded ad dekho (Billing.AD_OFFERS).

signal closed

const HEADER_H := 150.0
const HEADER_COL := Color(0.204, 0.345, 0.992)
const BODY_COL := Color(0.122, 0.157, 0.373)
const CARD := Vector2(318, 330)

var hdr: Control
var scroll: ScrollContainer
var coin_lbl: Label
var gem_lbl: Label
var offers: VBoxContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var base := ColorRect.new()
	base.color = BODY_COL
	base.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)

	# Neeche scroll hone wala hissa (header ke neeche se shuru, _layout set karta hai)
	scroll = ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 18)
	scroll.add_child(col)

	col.add_child(_spacer(10))
	col.add_child(_balances())
	col.add_child(_section("DIAMONDS", "diamonds"))
	offers = VBoxContainer.new()
	offers.add_theme_constant_override("separation", 18)
	col.add_child(offers)
	col.add_child(_spacer(40))
	if Ads.I:
		Ads.I.rewarded_ready_changed.connect(_build_offers)

	# Upar ki patti: "SHOP" + band karne ka button
	hdr = ColorRect.new()
	hdr.color = HEADER_COL
	hdr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hdr)
	var title := UIKit.label("SHOP", 72, Color.WHITE, Color(0.1, 0.15, 0.5), 14)
	title.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	title.offset_top = -HEADER_H
	hdr.add_child(title)
	var close := UIKit.tex_button("v2/btn_close.png", "", Vector2.ZERO, Vector2(98, 98))
	close.pressed.connect(func(): closed.emit())
	close.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	close.offset_left = -114
	close.offset_right = -16
	close.offset_top = -HEADER_H + 26
	close.offset_bottom = -HEADER_H + 124
	hdr.add_child(close)

	resized.connect(_layout)
	_layout()


func _layout() -> void:
	var sz := size
	if sz.x <= 0 or sz.y <= 0:
		return
	var safe := UIKit.safe_insets(self)
	hdr.position = Vector2.ZERO
	hdr.size = Vector2(sz.x, safe.top + HEADER_H)
	scroll.position = Vector2(0, safe.top + HEADER_H)
	scroll.size = Vector2(sz.x, sz.y - safe.top - HEADER_H - safe.bottom)


func refresh() -> void:
	coin_lbl.text = _fmt(GameData.coins)
	gem_lbl.text = _fmt(GameData.diamonds)
	scroll.scroll_vertical = 0
	_build_offers()


# ---------- FREE COINS: ad dekho, coins pao ----------
func _build_offers() -> void:
	for ch in offers.get_children():
		ch.queue_free()
	if Ads.I == null or not Ads.I.rewarded_available():
		return              # ID nahi / plugin nahi: section hi nahi (koi "coming soon" nahi)
	var t := UIKit.label("FREE COINS", 52, Color(1.0, 0.85, 0.15), UIKit.PURPLE_DARK, 14)
	t.custom_minimum_size = Vector2(0, 74)
	offers.add_child(t)
	var ready := Ads.I.rewarded_ready()
	for o in Billing.AD_OFFERS:
		offers.add_child(_offer_row(o, ready))


func _offer_row(o: Dictionary, ready: bool) -> Control:
	var wrap := CenterContainer.new()
	var c := Panel.new()
	c.custom_minimum_size = Vector2(658, 150)
	c.add_theme_stylebox_override("panel", _box(Color(0.17, 0.21, 0.52), Color(0.36, 0.42, 0.95), 34, 5))
	wrap.add_child(c)
	var bag_box := Control.new()
	bag_box.position = Vector2(16, 14)
	bag_box.size = Vector2(112, 122)
	bag_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(bag_box)
	var bag := UIKit.image(bag_box, "v2/bag_coins.png", Vector2.ZERO, bag_box.size)
	bag.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_add_shine(bag_box, [bag], false, 2)

	var amt := UIKit.label(_fmt(int(o.coins)) + " Coins", 44, Color.WHITE, UIKit.PURPLE_DARK, 12)
	amt.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	amt.position = Vector2(140, 10)
	amt.size = Vector2(300, 60)
	c.add_child(amt)
	var n := int(o.ads)
	var sub := UIKit.label("Watch %d Ad%s" % [n, "" if n == 1 else "s"], 32, Color(1.0, 0.85, 0.15), UIKit.PURPLE_DARK, 8)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	sub.position = Vector2(140, 66)
	sub.size = Vector2(300, 44)
	c.add_child(sub)

	# progress: har ad ka ek khana (dekha = hara)
	var done := Billing.ad_progress(o)
	var seg_w := (270.0 - (n - 1) * 8.0) / n
	for i in n:
		var r := Panel.new()
		r.add_theme_stylebox_override("panel", _flat(Color(0.3, 0.85, 0.25) if i < done else Color(0.1, 0.13, 0.33), 8))
		r.position = Vector2(142 + i * (seg_w + 8.0), 114)
		r.size = Vector2(seg_w, 16)
		r.mouse_filter = Control.MOUSE_FILTER_IGNORE
		c.add_child(r)

	var b: TextureButton
	if ready:
		b = UIKit.text_button("green", "WATCH", Vector2(200, 84), 38)
		b.pressed.connect(_watch.bind(o))
	else:
		b = UIKit.text_button("purple", "LOADING", Vector2(200, 84), 30)
		b.disabled = true
		b.modulate = Color(1, 1, 1, 0.6)
	b.position = Vector2(440, 33)
	c.add_child(b)
	return wrap


func _watch(o: Dictionary) -> void:
	Audio.play("click")
	Ads.I.show_rewarded(func(earned: bool) -> void:
		if not is_inside_tree():
			return
		if not earned:
			var f := ModalBox.open(self, "NO REWARD", "Watch the full ad to get the reward.")
			f.add_button("green", "OK", f.close)
			_build_offers()
			return
		var got := Billing.ad_watched(o)
		coin_lbl.text = _fmt(GameData.coins)
		_build_offers()
		if got > 0:
			Audio.play("coin")
			var m := ModalBox.open(self, "WELL DONE!", "+%s Coins" % _fmt(got))
			m.add_button("green", "OK", m.close)
		)


# ---------- upar: kitne coins / diamonds hain ----------
func _balances() -> Control:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	coin_lbl = _balance_pill(row, "v2/coin.png")
	gem_lbl = _balance_pill(row, "v2/gem.png")
	return row


func _balance_pill(parent: Control, icon: String) -> Label:
	var p := Control.new()
	p.custom_minimum_size = Vector2(300, 86)
	parent.add_child(p)
	var bg := Panel.new()
	bg.add_theme_stylebox_override("panel", _box(Color(0.42, 0.1, 0.78), Color.WHITE, 43, 4))
	bg.position = Vector2(30, 10)
	bg.size = Vector2(270, 66)
	p.add_child(bg)
	var ic := UIKit.image(p, icon, Vector2(0, 2), Vector2(82, 82))       # sikka / diamond
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	if icon == "v2/gem.png":
		ic.position.x = 12           # diamond thoda daayein (Rahul)
	var l := UIKit.label("0", 40, Color.WHITE, UIKit.PURPLE_DARK, 10)
	l.position = Vector2(90, 13)
	l.size = Vector2(200, 60)
	p.add_child(l)
	return l


# ---------- ek section: title + 2x2 packs ----------
func _section(title: String, kind: String) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	var t := UIKit.label(title, 52, Color(1.0, 0.85, 0.15), UIKit.PURPLE_DARK, 14)
	t.custom_minimum_size = Vector2(0, 74)
	v.add_child(t)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 22)
	grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(grid)
	for p in Billing.products(kind):
		grid.add_child(_card(p))
	return v


func _card(p: Dictionary) -> Control:
	var c := Panel.new()
	c.custom_minimum_size = CARD
	c.add_theme_stylebox_override("panel", _box(Color(0.17, 0.21, 0.52), Color(0.36, 0.42, 0.95), 34, 5))

	# Bags: 1 / 2 / 3 / 4, chhota pack = ek bag, bada pack = zyada bags
	var icon: String = "v2/bag_coins.png" if p.kind == "coins" else "v2/bag_gems.png"
	var art := Control.new()
	art.position = Vector2(0, 14)
	art.size = Vector2(CARD.x, 170)
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.add_child(art)
	var bags: Array = []
	for r in _bag_rects(int(p.bags), art.size):
		bags.append(UIKit.image(art, icon, r.position, r.size))
	_add_shine(art, bags, p.kind == "diamonds", 3 + int(p.bags))

	var amt := UIKit.label(_fmt(int(p.amount)), 46, Color.WHITE, UIKit.PURPLE_DARK, 12)
	amt.position = Vector2(0, 186)
	amt.size = Vector2(CARD.x, 54)
	c.add_child(amt)

	# button par sikka + coins ka daam
	var b := UIKit.text_button("purple", "      " + _fmt(Billing.diamond_cost(p)), Vector2(250, 72), 34)
	var ic := UIKit.image(b, "v2/coin.png", Vector2(14, 9), Vector2(54, 54))
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	b.pressed.connect(_buy_gems.bind(p))
	b.position = Vector2((CARD.x - 250) / 2.0, 246)
	c.add_child(b)
	return c


# Bags ke coins / diamonds par chamakte taare (scripts/ui/shine_fx.gd); bags sthir
func _add_shine(box: Control, bags: Array, gems: bool, n: int) -> void:
	var fx := ShineFX.new()
	fx.tint = Color(0.6, 0.95, 1.0) if gems else Color(1.0, 0.85, 0.3)
	fx.count = n
	fx.targets = bags
	fx.size = box.size
	box.add_child(fx)


# Bags ki jagah (art box ke andar). Peeche wale pehle (upar), aage wale baad mein (neeche, bade).
func _bag_rects(n: int, box: Vector2) -> Array:
	var cx := box.x / 2.0
	var out: Array = []
	match n:
		1:
			out = [[cx, 85, 150]]
		2:
			out = [[cx - 52, 80, 128], [cx + 52, 92, 128]]
		3:
			out = [[cx - 70, 72, 112], [cx + 70, 72, 112], [cx, 100, 124]]
		_:
			out = [[cx - 58, 60, 100], [cx + 58, 60, 100], [cx - 88, 108, 108], [cx + 88, 108, 108]]
	var rects: Array = []
	for o in out:
		var w: float = o[2]
		var h := w * 1.08
		rects.append(Rect2(Vector2(o[0] - w / 2.0, o[1] - h / 2.0), Vector2(w, h)))
	return rects


# Diamonds coins se: pehle pakka karo; coins kam hon to batao ki levels khelo
func _buy_gems(p: Dictionary) -> void:
	var cost := Billing.diamond_cost(p)
	if GameData.coins < cost:
		var m := ModalBox.open(self, "NOT ENOUGH\nCOINS", "You need %s more coins.\nPlay levels to earn more coins!" % _fmt(cost - GameData.coins))
		m.add_button("green", "OK", m.close)
		return
	var m := ModalBox.open(self, "BUY %s DIAMONDS?" % _fmt(int(p.amount)), "%s coins" % _fmt(cost))
	m.add_button("green", "BUY", func():
		m.close()
		if Billing.buy_diamonds_with_coins(p):
			Audio.play("coin")
			coin_lbl.text = _fmt(GameData.coins)       # sirf ginti badlo (scroll wahin rahe)
			gem_lbl.text = _fmt(GameData.diamonds)
			var t := ModalBox.open(self, "THANK YOU!", "+%s Diamonds" % _fmt(int(p.amount)))
			t.add_button("green", "OK", func():
				t.close()
				# kharidari poori hone ke baad ad (niyam Ads.after_purchase mein; na ho to kuch nahi)
				if Ads.I:
					Ads.I.after_purchase(func(): pass)))
	m.add_button("purple", "CANCEL", m.close)


# ---------- chhote helpers ----------
func _box(bg: Color, border: Color, radius: int, border_w: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(border_w)
	sb.set_corner_radius_all(radius)
	sb.shadow_color = Color(0, 0, 0, 0.3)
	sb.shadow_size = 8
	sb.shadow_offset = Vector2(0, 6)
	return sb


func _flat(col: Color, radius: int) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = col
	sb.set_corner_radius_all(radius)
	return sb


func _spacer(h: float) -> Control:
	var s := Control.new()
	s.custom_minimum_size = Vector2(0, h)
	return s


# 20000 -> "20,000"
static func _fmt(n: int) -> String:
	var s := str(n)
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3) + out
		s = s.substr(0, s.length() - 3)
	return s + out
