class_name ParentalGate
extends Control
## Rodičovská brána. Apple pri detských aplikáciách (Kids Category) vyžaduje,
## aby nákup alebo odkaz mimo aplikácie predchádzala úloha, ktorú malé dieťa nezvládne.

signal passed
signal cancelled

var _a := 0
var _b := 0
var _entry := ""
var _display: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	_a = randi_range(3, 9)
	_b = randi_range(3, 9)

	var panel := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#fffaf0")
	sb.set_corner_radius_all(40)
	sb.set_content_margin_all(40)
	panel.add_theme_stylebox_override("panel", sb)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	var q := UI.title("Pre rodičov: koľko je %d × %d?" % [_a, _b], 44)
	box.add_child(q)
	_display = UI.title("_", 64)
	box.add_child(_display)

	var grid := GridContainer.new()
	grid.columns = 5
	grid.add_theme_constant_override("h_separation", 12)
	grid.add_theme_constant_override("v_separation", 12)
	for n in [1, 2, 3, 4, 5, 6, 7, 8, 9, 0]:
		var b := UI.clay_button(str(n), Color("#8fa3b8"), Vector2(110, 100), 44)
		b.pressed.connect(_on_digit.bind(n))
		grid.add_child(b)
	box.add_child(grid)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	var cancel := UI.clay_button("Zrušiť", Color("#c98a7a"), Vector2(220, 100), 40)
	cancel.pressed.connect(func(): cancelled.emit(); queue_free())
	var clear := UI.clay_button("Zmazať", Color("#b8a78f"), Vector2(220, 100), 40)
	clear.pressed.connect(func(): _entry = ""; _display.text = "_")
	row.add_child(cancel)
	row.add_child(clear)
	box.add_child(row)


func _on_digit(n: int) -> void:
	if _entry.length() >= 2:
		return
	_entry += str(n)
	_display.text = _entry
	if _entry.length() == str(_a * _b).length():
		if int(_entry) == _a * _b:
			passed.emit()
			queue_free()
		else:
			_entry = ""
			_display.text = "_"
			var t := create_tween()
			for x in [20, -20, 12, 0]:
				t.tween_property(_display, "position:x", _display.position.x + x, 0.05)
