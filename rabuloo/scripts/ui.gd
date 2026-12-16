class_name UI
extends RefCounted
## Pomocné funkcie na tvorbu "plastelínových" tlačidiel a pozadia.


static func clay_button(text: String, color: Color, min_size := Vector2(220, 140), font_size := 48) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = min_size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", font_size)
	b.add_theme_color_override("font_color", Color.WHITE)
	b.add_theme_color_override("font_pressed_color", Color.WHITE)
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(1, 1, 1, 0.7))
	b.add_theme_stylebox_override("normal", _clay_box(color))
	b.add_theme_stylebox_override("hover", _clay_box(color.lightened(0.08)))
	b.add_theme_stylebox_override("pressed", _clay_box(color.darkened(0.1), true))
	b.add_theme_stylebox_override("disabled", _clay_box(color.darkened(0.1).lerp(Color.GRAY, 0.5)))
	b.button_down.connect(func(): b.pivot_offset = b.size / 2; b.scale = Vector2(0.94, 0.94))
	b.button_up.connect(func(): b.create_tween().tween_property(b, "scale", Vector2.ONE, 0.2) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT))
	return b


static func _clay_box(color: Color, pressed := false) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = color
	sb.set_corner_radius_all(48)
	sb.border_color = color.darkened(0.25)
	sb.border_width_bottom = 4 if pressed else 12
	sb.border_width_left = 4
	sb.border_width_right = 4
	sb.border_width_top = 4
	sb.set_content_margin_all(16)
	sb.shadow_color = Color(0, 0, 0, 0.15)
	sb.shadow_size = 4 if pressed else 10
	sb.shadow_offset = Vector2(0, 4 if pressed else 8)
	return sb


static func background(parent: Control, color := Color("#fcefd6")) -> void:
	var bg := ColorRect.new()
	bg.color = color
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	parent.add_child(bg)
	# jemné "plastelínové" kopčeky v pozadí
	var hills := ClayShape.new()
	hills.kind = "circle"
	hills.color = Color("#cfe6b8")
	hills.radius = 700
	hills.position = Vector2(300, 1500)
	parent.add_child(hills)
	var hills2 := ClayShape.new()
	hills2.kind = "circle"
	hills2.color = Color("#b9dba0")
	hills2.radius = 800
	hills2.position = Vector2(1400, 1650)
	parent.add_child(hills2)


static func title(text: String, size := 96) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", Color("#6b3f2a"))
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.15))
	l.add_theme_constant_override("shadow_offset_y", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l
