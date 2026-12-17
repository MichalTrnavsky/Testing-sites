class_name UI
extends RefCounted
## Pomocné funkcie na plastelínové tlačidlá, panely a pozadie.

const BG_SHADER := preload("res://shaders/clay_background.gdshader")


## Pridá pod ovládací prvok plastelínovú "placku", ktorá sa prispôsobuje jeho veľkosti.
static func add_clay_bg(c: Control, color: Color, corner := 44.0) -> ClayShape:
	var s := ClayShape.new()
	s.kind = "rounded_rect"
	s.color = color
	s.corner = corner
	s.wobble = 0.35
	s.show_behind_parent = true
	s.size = Vector2(40, 40)
	s.fit_control = c
	c.add_child(s)
	return s


static func clay_button(text: String, color: Color, min_size := Vector2(220, 140), font_size := 48) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", font_size)
	for st in ["font_color", "font_pressed_color", "font_hover_color", "font_hover_pressed_color"]:
		b.add_theme_color_override(st, Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.75))
	b.add_theme_color_override("font_outline_color", Color(color.darkened(0.45), 0.55))
	b.add_theme_constant_override("outline_size", 10)
	var empty := StyleBoxEmpty.new()
	empty.set_content_margin_all(18)
	for st in ["normal", "hover", "pressed", "disabled", "focus", "hover_pressed"]:
		b.add_theme_stylebox_override(st, empty)
	var bg := add_clay_bg(b, color)
	b.set_meta("clay_bg", bg)
	b.set_meta("clay_color", color)
	b.pressed.connect(func(): Sfx.play("click"))
	b.button_down.connect(func():
		b.pivot_offset = b.size / 2
		b.scale = Vector2(0.93, 0.93)
		bg.color = color.darkened(0.08))
	b.button_up.connect(func():
		bg.color = color
		b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.25) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	return b


## Tlačidlo s plastelínovou ikonou (house, arrow, ...) namiesto textu.
static func clay_icon_button(icon: String, color: Color, min_size := Vector2(130, 130)) -> Button:
	var b := clay_button("", color, min_size)
	var ic := ClayShape.new()
	ic.kind = icon
	ic.color = Color("#fffaf2")
	ic.radius = minf(min_size.x, min_size.y) * 0.3
	ic.shadow_strength = 0.6
	ic.fit_control = b
	ic.fit_center_only = true
	b.add_child(ic)
	return b


static func set_button_color(b: Button, color: Color) -> void:
	var bg: ClayShape = b.get_meta("clay_bg")
	bg.color = color


static func background(parent: Control, color := Color("#fbecd2")) -> void:
	var bg := ColorRect.new()
	bg.color = color
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := ShaderMaterial.new()
	mat.shader = BG_SHADER
	bg.material = mat
	parent.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# plastelínové kopčeky
	var vp := parent.get_viewport_rect().size
	for h in [[Vector2(vp.x * 0.2, vp.y + 520), Vector2(820, 640), Color("#a9d68c")],
			[Vector2(vp.x * 0.95, vp.y + 600), Vector2(900, 720), Color("#8fca78")]]:
		var hill := ClayShape.new()
		hill.kind = "ellipse"
		hill.position = h[0]
		hill.size = h[1]
		hill.color = h[2]
		hill.wobble = 0.5
		parent.add_child(hill)


static func title(text: String, size := 96) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color("#7a4a2e"))
	l.add_theme_color_override("font_shadow_color", Color(0.3, 0.15, 0.05, 0.25))
	l.add_theme_constant_override("shadow_offset_x", 3)
	l.add_theme_constant_override("shadow_offset_y", 7)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


## Nadpis z farebných plastelínových písmen (každé písmeno iná farba a mierne pootočené).
static func clay_title(text: String, size := 150) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 0)
	var colors := ["#e8574a", "#f59a42", "#f5c542", "#6cc070", "#4a8be8", "#b07ae0", "#f08bb4"]
	for i in text.length():
		var l := Label.new()
		l.text = text[i]
		l.add_theme_font_size_override("font_size", size)
		var c := Color(colors[i % colors.size()])
		l.add_theme_color_override("font_color", c)
		l.add_theme_color_override("font_outline_color", c.darkened(0.3))
		l.add_theme_constant_override("outline_size", 18)
		l.add_theme_color_override("font_shadow_color", Color(0.3, 0.15, 0.05, 0.3))
		l.add_theme_constant_override("shadow_offset_x", 4)
		l.add_theme_constant_override("shadow_offset_y", 9)
		l.add_theme_constant_override("shadow_outline_size", 18)
		l.rotation = randf_range(-0.08, 0.08)
		row.add_child(l)
	return row


## Zmenší písmo nápisu, aby sa zmestil do šírky (dlhé slová v iných jazykoch).
static func fit_label(l: Label, max_width: float, min_size := 18) -> void:
	var font := l.get_theme_font("font")
	var fs := l.get_theme_font_size("font_size")
	while fs > min_size and font.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > max_width:
		fs -= 1
	l.add_theme_font_size_override("font_size", fs)
