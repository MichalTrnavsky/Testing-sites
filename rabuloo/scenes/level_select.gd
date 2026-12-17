extends Control
## Výber hry (kategórie) a v nej úrovne. Zamknuté úrovne vedú cez rodičovskú bránu do obchodu.

const SHAPE_ICONS := ["circle", "square", "triangle", "star", "heart"]

var _owl: Owl
var _grid: GridContainer
var _panel: Control


func _ready() -> void:
	UI.background(self, Color("#fbecd2"), true)
	var size := get_viewport_rect().size

	var home := UI.clay_icon_button("house", Color("#d98b6f"))
	home.position = Vector2(30, 30)
	home.pressed.connect(func(): Transition.go("res://scenes/main_menu.tscn"))
	add_child(home)

	var parents := UI.clay_button(Lang.t("ui_parents"), Color("#8fa3b8"), Vector2(260, 90), 30)
	parents.position = Vector2(size.x - 290, 30)
	parents.pressed.connect(_open_shop)
	add_child(parents)

	_grid = GridContainer.new()
	_grid.columns = 5
	_grid.add_theme_constant_override("h_separation", 22)
	_grid.add_theme_constant_override("v_separation", 22)
	add_child(_grid)
	_build_grid()
	var gw := 5 * 236 + 4 * 22
	_grid.position = Vector2(maxf(40.0, (size.x - gw) / 2.0), 150)

	var album := UI.clay_button(Lang.t("ui_stickers"), Color("#f5b342"), Vector2(250, 90), 30)
	album.position = Vector2(size.x - 290 - 270, 30)
	album.pressed.connect(func(): Transition.go("res://scenes/album.tscn"))
	add_child(album)

	_owl = Owl.new()
	_owl.scale = Vector2(0.75, 0.75)
	_owl.bubble_offset = Vector2(130, -40)
	_owl.position = Vector2(150, size.y - 165)
	add_child(_owl)
	GameState.unlock_changed.connect(_on_unlock_changed)

	_owl.speak(Lines.text("choose_game"), "choose_game")
	_owl.wave()
	var last: int = GameState.current_category
	if GameState.reopen_category and last >= 0:
		GameState.reopen_category = false
		_open_category(last)


static func make_icon(name: String, s: float) -> Node2D:
	if name.begins_with("letter_"):
		var n := Node2D.new()
		var l := Label.new()
		l.text = name.substr(7)
		l.add_theme_font_size_override("font_size", int(110 * s))
		l.add_theme_color_override("font_color", Color("#f5c542"))
		l.add_theme_color_override("font_outline_color", Color("#b8862a"))
		l.add_theme_constant_override("outline_size", int(16 * s))
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		l.size = Vector2(200, 160) * s
		l.position = -l.size / 2.0 + Vector2(0, 6 * s)
		n.add_child(l)
		return n
	if name in SHAPE_ICONS:
		var c := ClayShape.new()
		c.kind = name
		c.color = Color("#f5c542")
		c.radius = 55.0 * s
		return c
	return ClayObjects.make(name, s)


func _build_grid() -> void:
	for c in _grid.get_children():
		c.queue_free()
	for ci in LevelCatalog.CATEGORIES.size():
		var cat: Dictionary = LevelCatalog.CATEGORIES[ci]
		var b := UI.clay_button("", Color(cat["color"]), Vector2(236, 200), 34)
		b.pressed.connect(_open_category.bind(ci))
		var icon := make_icon(cat["icon"], 0.68)
		icon.position = Vector2(118, 84)
		b.add_child(icon)
		var l := Label.new()
		l.text = Lang.t("cat_" + cat["id"])
		l.add_theme_font_size_override("font_size", 30)
		l.add_theme_color_override("font_color", Color.WHITE)
		l.add_theme_color_override("font_outline_color", Color(cat["color"]).darkened(0.45))
		l.add_theme_constant_override("outline_size", 10)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(0, 136)
		l.size = Vector2(236, 50)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		UI.fit_label(l, 214)
		b.add_child(l)
		# postup: hviezdičky za dokončené úrovne
		var done := LevelCatalog.in_category(ci).filter(func(i): return GameState.is_completed(i)).size()
		for k in done:
			var st := ClayShape.new()
			st.kind = "star"
			st.color = Color("#f5c542")
			st.radius = 13
			st.shadow_strength = 0.5
			st.position = Vector2(28 + k * 26, 26)
			b.add_child(st)
		_grid.add_child(b)
		b.pivot_offset = b.custom_minimum_size / 2.0
		b.scale = Vector2.ZERO
		b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.35).set_delay(0.03 * ci) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _open_category(ci: int) -> void:
	GameState.current_category = ci
	if _panel:
		_panel.queue_free()
	var cat: Dictionary = LevelCatalog.CATEGORIES[ci]
	_panel = Control.new()
	_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	_panel.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	_panel.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	var sb := StyleBoxEmpty.new()
	sb.set_content_margin_all(50)
	pc.add_theme_stylebox_override("panel", sb)
	UI.add_clay_bg(pc, Color("#fff6e8"), 60.0)
	center.add_child(pc)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 30)
	pc.add_child(box)
	box.add_child(UI.title(Lang.t("cat_" + cat["id"]), 72))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(row)
	for li in LevelCatalog.in_category(ci):
		var lvl := LevelCatalog.get_level(li)
		var unlocked := GameState.is_unlocked(li)
		var col := Color(cat["color"])
		if not unlocked:
			col = col.lerp(Color("#b5aca2"), 0.7)
		var b := UI.clay_button(str(lvl["number"]), col, Vector2(170, 170), 90)
		b.pressed.connect(_on_level_pressed.bind(li))
		if not unlocked:
			var lock := ClayShape.new()
			lock.kind = "lock"
			lock.color = Color("#7a6a5c")
			lock.radius = 30
			lock.position = Vector2(140, 34)
			b.add_child(lock)
		elif GameState.is_completed(li):
			var star := ClayShape.new()
			star.kind = "star"
			star.color = Color("#f5c542")
			star.radius = 28
			star.position = Vector2(140, 32)
			b.add_child(star)
		row.add_child(b)
	var close := UI.clay_button(Lang.t("ui_back"), Color("#d98b6f"), Vector2(220, 100), 40)
	close.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close.pressed.connect(func(): _panel.queue_free(); _panel = null)
	box.add_child(close)
	add_child(_panel)
	move_child(_owl, -1)
	_owl.speak(Lines.text("choose_level"), "choose_level")


func _on_level_pressed(index: int) -> void:
	if GameState.is_unlocked(index):
		GameState.current_level = index
		GameState.reopen_category = true
		Transition.go("res://scenes/level.tscn")
	else:
		_owl.speak(Lines.text("locked_level"), "locked_level")
		_open_shop()


func _open_shop() -> void:
	var gate := ParentalGate.new()
	gate.passed.connect(func(): add_child(ShopPanel.new()))
	add_child(gate)


func _on_unlock_changed() -> void:
	_build_grid()
	if _panel:
		_open_category(GameState.current_category)
	_owl.speak(Lines.text("unlocked"), "unlocked")
