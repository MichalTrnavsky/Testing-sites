class_name Owl
extends Node2D
## Sova – sprievodkyňa hrou. Hovorí cez bublinu a (ak existuje) zvukový súbor
## res://audio/voice/<voice_key>.ogg. Deti do 6 rokov väčšinou nečítajú,
## preto je nahovorený hlas dôležitejší ako text v bubline.

signal finished_speaking

const BODY := Color("#8a5a3b")
const BELLY := Color("#e9c79a")
const BEAK := Color("#f2a03d")

## Kde sa zobrazí bublina vzhľadom na Sovu.
@export var bubble_offset := Vector2(100, -300)

var _bubble: PanelContainer
var _label: Label
var _audio: AudioStreamPlayer
var _blinking := false
var _hide_timer: SceneTreeTimer
var _base_scale := Vector2.ONE


func _ready() -> void:
	_audio = AudioStreamPlayer.new()
	add_child(_audio)
	_audio.finished.connect(_on_done)

	_bubble = PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color.WHITE
	sb.set_corner_radius_all(36)
	sb.set_content_margin_all(24)
	sb.shadow_color = Color(0, 0, 0, 0.15)
	sb.shadow_size = 10
	sb.shadow_offset = Vector2(4, 6)
	_bubble.add_theme_stylebox_override("panel", sb)
	_bubble.position = bubble_offset
	_bubble.visible = false
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.custom_minimum_size = Vector2(440, 0)
	_label.add_theme_font_size_override("font_size", 40)
	_label.add_theme_color_override("font_color", Color("#4a3426"))
	_bubble.add_child(_label)
	add_child(_bubble)

	_base_scale = scale
	var base_y := position.y
	var bob := create_tween().set_loops()
	bob.tween_property(self, "position:y", base_y - 12.0, 1.2).set_trans(Tween.TRANS_SINE)
	bob.tween_property(self, "position:y", base_y, 1.2).set_trans(Tween.TRANS_SINE)
	_blink_loop()


func speak(text: String, voice_key := "") -> void:
	_label.text = text
	_bubble.visible = true
	_bubble.scale = Vector2(0.6, 0.6)
	create_tween().tween_property(_bubble, "scale", Vector2.ONE, 0.25) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var t := create_tween()
	t.tween_property(self, "scale", _base_scale * Vector2(1.08, 0.94), 0.12)
	t.tween_property(self, "scale", _base_scale, 0.2).set_trans(Tween.TRANS_BACK)

	_audio.stop()
	var path := "res://audio/voice/%s.ogg" % voice_key
	if voice_key != "" and ResourceLoader.exists(path):
		_audio.stream = load(path)
		_audio.play()
	else:
		# Bez nahrávky: bublina zmizne po čase podľa dĺžky textu.
		var timer := get_tree().create_timer(2.0 + text.length() * 0.06)
		_hide_timer = timer
		await timer.timeout
		if _hide_timer == timer:
			_on_done()


func _on_done() -> void:
	_bubble.visible = false
	finished_speaking.emit()


func _blink_loop() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(2.0, 5.0)).timeout
		_blinking = true
		queue_redraw()
		await get_tree().create_timer(0.15).timeout
		_blinking = false
		queue_redraw()


func _draw() -> void:
	# tieň
	draw_set_transform(Vector2(0, 150), 0, Vector2(1.0, 0.25))
	draw_circle(Vector2.ZERO, 95, Color(0, 0, 0, 0.15))
	# uši (pierka)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	for sx in [-1, 1]:
		draw_colored_polygon(PackedVector2Array([Vector2(sx * 40, -105), Vector2(sx * 85, -150),
			Vector2(sx * 80, -80)]), BODY.darkened(0.2))
	# telo
	draw_set_transform(Vector2.ZERO, 0, Vector2(1.0, 1.18))
	draw_circle(Vector2.ZERO, 100, BODY.darkened(0.25))
	draw_circle(Vector2(-3, -4), 93, BODY)
	# krídla
	for sx in [-1, 1]:
		draw_set_transform(Vector2(sx * 88, 25), sx * 0.25, Vector2(0.45, 1.0))
		draw_circle(Vector2.ZERO, 60, BODY.darkened(0.18))
	# brucho
	draw_set_transform(Vector2(0, 40), 0, Vector2(0.85, 1.0))
	draw_circle(Vector2.ZERO, 62, BELLY.darkened(0.1))
	draw_circle(Vector2(-2, -3), 57, BELLY)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	# oči
	for sx in [-1, 1]:
		var e := Vector2(sx * 40, -55)
		draw_circle(e, 36, Color("#d9cfc4"))
		draw_circle(e + Vector2(-2, -3), 33, Color.WHITE)
		if _blinking:
			draw_arc(e, 18, 0.2, PI - 0.2, 12, Color("#2b1d14"), 6)
		else:
			draw_circle(e + Vector2(sx * -3, 2), 15, Color("#2b1d14"))
			draw_circle(e + Vector2(sx * -3 - 5, -4), 5, Color.WHITE)
	# zobák
	draw_colored_polygon(PackedVector2Array([Vector2(0, -12), Vector2(-16, -34), Vector2(16, -34)]), BEAK.darkened(0.2))
	draw_colored_polygon(PackedVector2Array([Vector2(0, -16), Vector2(-12, -34), Vector2(12, -34)]), BEAK)
	# nohy
	for sx in [-1, 1]:
		for k in 3:
			draw_circle(Vector2(sx * 35 + (k - 1) * 12, 118), 9, BEAK)
