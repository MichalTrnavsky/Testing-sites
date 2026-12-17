extends Control
## Úvodná obrazovka: názov hry, Sova a veľké tlačidlo Hrať.


func _ready() -> void:
	UI.background(self, Color("#fbecd2"), true)
	var size := get_viewport_rect().size

	var title := UI.clay_title("Rabuloo", 170)
	title.position = Vector2(0, 40)
	title.size = Vector2(size.x, 240)
	add_child(title)

	var owl := Owl.new()
	owl.position = Vector2(size.x * 0.28, size.y * 0.62)
	add_child(owl)

	var play := UI.clay_button(Lang.t("ui_play"), Color("#6cc070"), Vector2(380, 200), 80)
	play.position = Vector2(size.x * 0.7 - 190, size.y * 0.6 - 100)
	play.pressed.connect(func(): Transition.go("res://scenes/level_select.tscn"))
	add_child(play)

	var album := UI.clay_button(Lang.t("ui_stickers"), Color("#f5b342"), Vector2(300, 110), 40)
	album.position = Vector2(size.x * 0.7 - 150, size.y * 0.6 + 140)
	album.pressed.connect(func(): Transition.go("res://scenes/album.tscn"))
	add_child(album)
	var star := ClayShape.new()
	star.kind = "star"
	star.color = Color("#fff3c4")
	star.radius = 26
	star.position = Vector2(42, 55)
	album.add_child(star)

	var music := UI.clay_icon_button("note", Color("#8fa3b8"), Vector2(120, 120))
	music.position = Vector2(size.x - 150, 30)
	var paint := func():
		music.modulate = Color.WHITE if Sfx.music_on else Color(1, 1, 1, 0.45)
	paint.call()
	music.pressed.connect(func():
		Sfx.set_music(not Sfx.music_on)
		paint.call())
	add_child(music)

	var lang := UI.clay_button(Lang.code.to_upper(), Color("#6cb3a8"), Vector2(120, 120), 44)
	lang.position = Vector2(30, 30)
	lang.pressed.connect(_open_languages)
	add_child(lang)

	# tlačidlo Hrať jemne pulzuje
	play.pivot_offset = play.custom_minimum_size / 2.0
	var pulse := play.create_tween().set_loops()
	pulse.tween_property(play, "scale", Vector2(1.05, 1.05), 0.7).set_trans(Tween.TRANS_SINE)
	pulse.tween_property(play, "scale", Vector2.ONE, 0.7).set_trans(Tween.TRANS_SINE)
	_title_wave(title)

	await get_tree().create_timer(0.6).timeout
	owl.speak(Lines.text("welcome"), "welcome")
	owl.wave()


## Písmená nadpisu po jednom vyskočia (vlna), potom sa to po chvíli opakuje.
func _title_wave(title: HBoxContainer) -> void:
	await get_tree().process_frame
	var letters := title.get_children()
	for l in letters:
		l.pivot_offset = Vector2(l.size.x / 2.0, l.size.y * 0.8)
		l.scale = Vector2.ZERO
	for i in letters.size():
		var l: Control = letters[i]
		l.create_tween().tween_property(l, "scale", Vector2.ONE, 0.45).set_delay(0.07 * i) \
			.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	while is_inside_tree():
		await get_tree().create_timer(4.0).timeout
		if not is_inside_tree():
			return
		for i in letters.size():
			var l: Control = letters[i]
			var t := l.create_tween()
			t.tween_interval(0.08 * i)
			t.tween_property(l, "scale", Vector2(1.12, 1.18), 0.14).set_trans(Tween.TRANS_SINE)
			t.tween_property(l, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _open_languages() -> void:
	var panel := Control.new()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.45)
	panel.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	panel.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pc := PanelContainer.new()
	var sb := StyleBoxEmpty.new()
	sb.set_content_margin_all(50)
	pc.add_theme_stylebox_override("panel", sb)
	UI.add_clay_bg(pc, Color("#fff6e8"), 60.0)
	center.add_child(pc)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 20)
	pc.add_child(box)
	box.add_child(UI.title(Lang.t("ui_language"), 56))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 22)
	grid.add_theme_constant_override("v_separation", 16)
	box.add_child(grid)
	for c in Lang.ORDER:
		var col := Color("#6cc070") if c == Lang.code else Color("#8fa3b8")
		var b := UI.clay_button(Lang.name_of(c), col, Vector2(320, 96), 38)
		b.pressed.connect(func():
			Lang.set_language(c)
			Transition.reload())
		grid.add_child(b)
