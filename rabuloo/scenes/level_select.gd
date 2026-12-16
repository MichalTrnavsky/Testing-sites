extends Control
## Výber úrovní. Zamknuté úrovne vedú cez rodičovskú bránu do obchodu.

var _owl: Owl
var _grid: GridContainer


func _ready() -> void:
	UI.background(self)
	var size := get_viewport_rect().size

	var home := UI.clay_button("⌂", Color("#c98a7a"), Vector2(120, 120), 64)
	home.position = Vector2(30, 30)
	home.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/main_menu.tscn"))
	add_child(home)

	var parents := UI.clay_button("Pre rodičov", Color("#8fa3b8"), Vector2(260, 90), 30)
	parents.position = Vector2(size.x - 290, 30)
	parents.pressed.connect(_open_shop)
	add_child(parents)

	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.add_theme_constant_override("h_separation", 40)
	_grid.add_theme_constant_override("v_separation", 40)
	_grid.position = Vector2(size.x - 860 - 80, 170)
	add_child(_grid)
	_build_grid()

	_owl = Owl.new()
	_owl.scale = Vector2(0.8, 0.8)
	_owl.bubble_offset = Vector2(130, -40)
	_owl.position = Vector2(170, size.y - 200)
	add_child(_owl)
	GameState.unlock_changed.connect(_on_unlock_changed)

	_owl.speak("Vyber si hru!", "choose_level")


func _build_grid() -> void:
	for c in _grid.get_children():
		c.queue_free()
	var colors := ["#e8574a", "#4a8be8", "#f5c542", "#6cc070", "#b07ae0", "#f59a42"]
	for i in LevelCatalog.count():
		var lvl := LevelCatalog.get_level(i)
		var unlocked := GameState.is_unlocked(i)
		var color := Color(colors[i % colors.size()])
		if not unlocked:
			color = color.lerp(Color("#b5aca2"), 0.7)
		var b := UI.clay_button(str(i + 1), color, Vector2(260, 220), 96)
		b.tooltip_text = lvl["title"]
		b.pressed.connect(_on_level_pressed.bind(i))
		if not unlocked:
			var lock := ClayShape.new()
			lock.kind = "lock"
			lock.color = Color("#7a6a5c")
			lock.radius = 40
			lock.position = Vector2(215, 50)
			b.add_child(lock)
		elif GameState.is_completed(i):
			var star := ClayShape.new()
			star.kind = "star"
			star.color = Color("#f5c542")
			star.radius = 36
			star.position = Vector2(215, 45)
			b.add_child(star)
		_grid.add_child(b)


func _on_level_pressed(index: int) -> void:
	if GameState.is_unlocked(index):
		GameState.current_level = index
		get_tree().change_scene_to_file("res://scenes/level.tscn")
	else:
		_owl.speak("Túto hru si môžeš odomknúť s mamkou alebo ockom.", "locked_level")
		_open_shop()


func _open_shop() -> void:
	var gate := ParentalGate.new()
	gate.passed.connect(func(): add_child(ShopPanel.new()))
	add_child(gate)


func _on_unlock_changed() -> void:
	_build_grid()
	_owl.speak("Hurá! Máme nové hry!", "unlocked")
