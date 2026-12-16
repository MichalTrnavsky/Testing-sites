extends Control
## Univerzálna úroveň "potiahni na správne miesto". Obsah berie z LevelCatalog.

const SNAP_DISTANCE := 120.0
const PRAISE := [["Výborne!", "praise_1"], ["Paráda!", "praise_2"], ["Tak je to!", "praise_3"], ["Skvelá práca!", "praise_4"]]

var _level: Dictionary
var _area: Node2D
var _owl: Owl
var _items: Array[ClayShape] = []
var _targets: Array[ClayShape] = []
var _home_pos := {}
var _dragging: ClayShape = null
var _drag_index := -1
var _drag_offset := Vector2.ZERO
var _placed := 0


func _ready() -> void:
	_level = LevelCatalog.get_level(GameState.current_level)
	UI.background(self)
	var size := get_viewport_rect().size

	var home := UI.clay_button("⌂", Color("#c98a7a"), Vector2(120, 120), 64)
	home.position = Vector2(30, 30)
	home.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/level_select.tscn"))
	add_child(home)

	_area = Node2D.new()
	add_child(_area)

	_owl = Owl.new()
	_owl.scale = Vector2(0.85, 0.85)
	_owl.position = Vector2(160, size.y * 0.55)
	_owl.bubble_offset = Vector2(110, (40.0 - size.y * 0.55) / 0.85)
	add_child(_owl)

	var x0 := size.x * 0.4
	var x1 := size.x - 160.0
	var targets: Array = _level["targets"].duplicate()
	targets.shuffle()
	for i in targets.size():
		var t := _make_shape(targets[i], true)
		t.position = Vector2(lerpf(x0, x1, _spread(i, targets.size())), size.y * 0.42)
		_targets.append(t)
	var items: Array = _level["items"].duplicate()
	items.shuffle()
	for i in items.size():
		var it := _make_shape(items[i], false)
		it.position = Vector2(lerpf(x0, x1, _spread(i, items.size())), size.y * 0.8)
		_home_pos[it] = it.position
		_items.append(it)
		# malý "pozdrav" pri štarte
		it.scale = Vector2.ZERO
		create_tween().tween_property(it, "scale", Vector2.ONE, 0.4).set_delay(0.1 * i) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	_owl.speak(_level["intro"], _level["voice"])


func _spread(i: int, n: int) -> float:
	return 0.5 if n <= 1 else float(i) / float(n - 1)


func _make_shape(data: Dictionary, is_target: bool) -> ClayShape:
	var s := ClayShape.new()
	s.kind = data["kind"]
	s.color = Color(data["color"])
	s.radius = 85.0
	s.hole = is_target
	s.set_meta("match", data["match"])
	_area.add_child(s)
	return s


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var local := (_area.make_input_local(event) as InputEventScreenTouch).position
		if event.pressed and _dragging == null:
			_try_pick(local, event.index)
		elif not event.pressed and event.index == _drag_index:
			_drop()
	elif event is InputEventScreenDrag and event.index == _drag_index and _dragging:
		var local := (_area.make_input_local(event) as InputEventScreenDrag).position
		_dragging.position = local + _drag_offset


func _try_pick(pos: Vector2, index: int) -> void:
	for i in range(_items.size() - 1, -1, -1):
		var it := _items[i]
		if it.has_meta("done"):
			continue
		if it.position.distance_to(pos) <= it.radius * 1.1:
			_dragging = it
			_drag_index = index
			_drag_offset = it.position - pos
			_area.move_child(it, -1)  # navrch
			create_tween().tween_property(it, "scale", Vector2(1.15, 1.15), 0.12)
			return


func _drop() -> void:
	var it := _dragging
	_dragging = null
	_drag_index = -1
	var best: ClayShape = null
	for t in _targets:
		if t.has_meta("filled"):
			continue
		if t.position.distance_to(it.position) < SNAP_DISTANCE:
			best = t
			break
	if best and best.get_meta("match") == it.get_meta("match"):
		_on_correct(it, best)
	else:
		var tw := create_tween().set_parallel()
		tw.tween_property(it, "position", _home_pos[it], 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(it, "scale", Vector2.ONE, 0.2)
		if best:
			_owl.speak("Skús to ešte raz.", "try_again")


func _on_correct(it: ClayShape, target: ClayShape) -> void:
	it.set_meta("done", true)
	target.set_meta("filled", true)
	var tw := create_tween()
	tw.tween_property(it, "position", target.position, 0.15)
	tw.tween_property(it, "scale", Vector2(1.25, 0.8), 0.08)
	tw.tween_property(it, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	_placed += 1
	if _placed >= _items.size():
		_on_level_complete()
	else:
		var p: Array = PRAISE.pick_random()
		_owl.speak(p[0], p[1])


func _on_level_complete() -> void:
	GameState.complete_level(GameState.current_level)
	_owl.speak("Hurá! Zvládli sme to!", "level_done")
	for it in _items:
		var tw := create_tween().set_loops(3)
		tw.tween_property(it, "position:y", it.position.y - 40, 0.2)
		tw.tween_property(it, "position:y", it.position.y, 0.2)

	var size := get_viewport_rect().size
	var next_index := GameState.current_level + 1
	var has_next := next_index < LevelCatalog.count()
	var next := UI.clay_button("➜" if has_next else "⌂", Color("#6cc070"), Vector2(220, 180), 96)
	next.position = Vector2(size.x - 260, size.y - 220)
	next.scale = Vector2.ZERO
	next.pivot_offset = Vector2(110, 90)
	add_child(next)
	create_tween().tween_property(next, "scale", Vector2.ONE, 0.4).set_delay(0.8) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	next.pressed.connect(func():
		if has_next and GameState.is_unlocked(next_index):
			GameState.current_level = next_index
			get_tree().reload_current_scene()
		else:
			get_tree().change_scene_to_file("res://scenes/level_select.tscn"))
