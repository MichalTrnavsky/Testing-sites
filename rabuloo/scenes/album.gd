extends Control
## Album nálepiek. Každá dokončená úroveň = jedna nálepka. Na strane sú 3 hry po 5 nálepiek.

const PER_PAGE := 3

var _page := 0
var _content: Node2D
var _dots: Array = []
var _owl: Owl


func _ready() -> void:
	UI.background(self, Color("#f6e6cc"))
	var size := get_viewport_rect().size

	var home := UI.clay_icon_button("house", Color("#d98b6f"))
	home.position = Vector2(30, 30)
	home.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	add_child(home)

	var title := UI.clay_title(Lang.t("ui_stickers"), 110)
	title.position = Vector2(0, 20)
	title.size = Vector2(size.x, 160)
	add_child(title)

	var count := Label.new()
	count.text = "%d / %d" % [GameState.sticker_count(), LevelCatalog.count()]
	count.add_theme_font_size_override("font_size", 44)
	count.add_theme_color_override("font_color", Palette.BROWN)
	count.position = Vector2(size.x - 250, 60)
	add_child(count)
	var star := ClayShape.new()
	star.kind = "star"
	star.color = Color("#f5c542")
	star.radius = 30
	star.position = Vector2(size.x - 285, 92)
	add_child(star)

	_content = Node2D.new()
	add_child(_content)

	var pages := ceili(float(LevelCatalog.CATEGORIES.size()) / PER_PAGE)
	var prev := UI.clay_icon_button("arrow", Color("#8fa3b8"), Vector2(120, 140))
	prev.get_child(prev.get_child_count() - 1).scale = Vector2(-1, 1)
	prev.position = Vector2(size.x / 2 - 700, size.y / 2 - 50)
	prev.pressed.connect(func(): _show((_page - 1 + pages) % pages))
	add_child(prev)
	var next := UI.clay_icon_button("arrow", Color("#8fa3b8"), Vector2(120, 140))
	next.position = Vector2(size.x / 2 + 580, size.y / 2 - 50)
	next.pressed.connect(func(): _show((_page + 1) % pages))
	add_child(next)
	for i in pages:
		var d := ClayShape.new()
		d.kind = "circle"
		d.radius = 14
		d.position = Vector2(size.x / 2 - (pages - 1) * 22 + i * 44, size.y - 90)
		add_child(d)
		_dots.append(d)

	_owl = Owl.new()
	_owl.scale = Vector2(0.6, 0.6)
	_owl.bubble_offset = Vector2(-620, -40)
	_owl.position = Vector2(size.x - 110, size.y - 140)
	add_child(_owl)
	_owl.speak(Lines.text("album"), "album")
	_show(0)


func _show(page: int) -> void:
	_page = page
	for c in _content.get_children():
		c.queue_free()
	for i in _dots.size():
		_dots[i].color = Color("#f59a42") if i == page else Color("#d8cbb8")
	var size := get_viewport_rect().size
	var cats := LevelCatalog.CATEGORIES
	var x0 := size.x / 2 - 500
	for row in PER_PAGE:
		var ci := page * PER_PAGE + row
		if ci >= cats.size():
			break
		var y := 290 + row * 230
		var tile := ClayShape.new()
		tile.kind = "rounded_rect"
		tile.size = Vector2(80, 80)
		tile.corner = 26
		tile.color = Color(cats[ci]["color"])
		tile.position = Vector2(x0, y)
		_content.add_child(tile)
		var icon := preload("res://scenes/level_select.gd").make_icon(cats[ci]["icon"], 0.85)
		icon.position = Vector2(x0, y)
		_content.add_child(icon)
		var levels := LevelCatalog.in_category(ci)
		for k in levels.size():
			var li: int = levels[k]
			var pos := Vector2(x0 + 185 + k * 182, y)
			if GameState.is_completed(li):
				var st := LevelCatalog.make_sticker(li, 82)
				st.position = pos
				st.rotation = randf_range(-0.12, 0.12)
				_content.add_child(st)
				st.scale = Vector2.ZERO
				st.create_tween().tween_property(st, "scale", Vector2.ONE, 0.3).set_delay(0.04 * (row * 5 + k)) \
					.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			else:
				var hole := ClayShape.new()
				hole.kind = "circle"
				hole.hole = true
				hole.color = Palette.HOLE
				hole.radius = 74
				hole.position = pos
				_content.add_child(hole)
