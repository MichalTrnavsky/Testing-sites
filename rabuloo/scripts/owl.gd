class_name Owl
extends Node2D
## Sova – sprievodkyňa hrou, poskladaná z plastelínových kúskov.
## Hovorí cez bublinu a (ak existuje) nahrávku res://audio/voice/<jazyk>/<voice_key>.mp3/.ogg/.wav.
## Deti do 6 rokov väčšinou nečítajú, preto je hlas dôležitejší ako text.

signal finished_speaking

const BODY := Color("#9a6440")
const DARK := Color("#7a4a2e")
const BELLY := Color("#efd2a4")
const BEAK := Color("#f2a03d")
const VOICE_EXT := ["mp3", "ogg", "wav"]

## Kde sa zobrazí bublina vzhľadom na Sovu.
@export var bubble_offset := Vector2(100, -300)

var _bubble: PanelContainer
var _label: Label
var _audio: AudioStreamPlayer
var _hide_timer: SceneTreeTimer
var _base_scale := Vector2.ONE
var _lids: Array[ClayShape] = []
var _body_parts: Node2D


func _ready() -> void:
	_build_body()

	_audio = AudioStreamPlayer.new()
	add_child(_audio)
	_audio.finished.connect(_on_done)

	_bubble = PanelContainer.new()
	var empty := StyleBoxEmpty.new()
	empty.set_content_margin_all(34)
	_bubble.add_theme_stylebox_override("panel", empty)
	UI.add_clay_bg(_bubble, Color("#fffaf2"), 40.0)
	_bubble.position = bubble_offset
	_bubble.visible = false
	_label = Label.new()
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.custom_minimum_size = Vector2(440, 0)
	_label.add_theme_font_size_override("font_size", 42)
	_label.add_theme_constant_override("line_spacing", -14)
	_label.add_theme_color_override("font_color", Color("#5a3a26"))
	_bubble.add_child(_label)
	add_child(_bubble)

	_base_scale = scale
	var base_y := position.y
	var bob := create_tween().set_loops()
	bob.tween_property(self, "position:y", base_y - 12.0, 1.2).set_trans(Tween.TRANS_SINE)
	bob.tween_property(self, "position:y", base_y, 1.2).set_trans(Tween.TRANS_SINE)
	_blink_loop()


func _part(kind: String, color: Color, pos: Vector2, r: float, sz := Vector2.ZERO, rot := 0.0) -> ClayShape:
	var s := ClayShape.new()
	s.kind = kind
	s.color = color
	s.radius = r
	s.size = sz
	s.position = pos
	s.rotation = rot
	_body_parts.add_child(s)
	return s


func _build_body() -> void:
	_body_parts = Node2D.new()
	add_child(_body_parts)
	# uši (pierka)
	_part("triangle", DARK, Vector2(-62, -112), 34, Vector2.ZERO, -0.45)
	_part("triangle", DARK, Vector2(62, -112), 34, Vector2.ZERO, 0.45)
	# telo
	_part("ellipse", BODY, Vector2(0, 0), 0, Vector2(100, 120))
	# krídla
	_part("ellipse", DARK, Vector2(-88, 28), 0, Vector2(30, 62), 0.3)
	_part("ellipse", DARK, Vector2(88, 28), 0, Vector2(30, 62), -0.3)
	# brucho
	_part("ellipse", BELLY, Vector2(0, 42), 0, Vector2(58, 64))
	# oči
	for sx in [-1, 1]:
		var e := Vector2(sx * 40, -52)
		_part("circle", Color("#fbf7f0"), e, 33)
		_part("circle", Color("#2b1d14"), e + Vector2(sx * -3, 3), 15).shadow_strength = 0.3
		var hl := _part("circle", Color.WHITE, e + Vector2(sx * -3 - 6, -4), 5)
		hl.shadow_strength = 0.0
		hl.wobble = 0.3
		var lid := _part("circle", BODY, e, 35)
		lid.visible = false
		_lids.append(lid)
	# zobák
	_part("triangle", BEAK, Vector2(0, -16), 17, Vector2.ZERO, PI)
	# nohy
	for sx in [-1, 1]:
		for k in 3:
			_part("circle", BEAK, Vector2(sx * 36 + (k - 1) * 13, 120), 9)


func speak(text: String, voice_key := "") -> void:
	_label.text = text
	_bubble.reset_size()
	_bubble.visible = true
	_bubble.scale = Vector2(0.6, 0.6)
	create_tween().tween_property(_bubble, "scale", Vector2.ONE, 0.25) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var t := create_tween()
	t.tween_property(self, "scale", _base_scale * Vector2(1.08, 0.94), 0.12)
	t.tween_property(self, "scale", _base_scale, 0.2).set_trans(Tween.TRANS_BACK)

	_audio.stop()
	var stream := _find_voice(voice_key)
	if stream:
		_audio.stream = stream
		_audio.play()
		Sfx.duck(true)
	else:
		# Bez nahrávky: bublina zmizne po čase podľa dĺžky textu.
		var timer := get_tree().create_timer(2.0 + text.length() * 0.06)
		_hide_timer = timer
		await timer.timeout
		if _hide_timer == timer:
			_on_done()


func _find_voice(key: String) -> AudioStream:
	if key == "":
		return null
	for ext in VOICE_EXT:
		var path := "res://audio/voice/%s/%s.%s" % [Lang.code, key, ext]
		if ResourceLoader.exists(path):
			return load(path)
	return null


func _on_done() -> void:
	if _audio.stream != null:
		Sfx.duck(false)
	_bubble.visible = false
	finished_speaking.emit()


func _blink_loop() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(2.0, 5.0)).timeout
		for l in _lids:
			l.visible = true
		await get_tree().create_timer(0.15).timeout
		for l in _lids:
			l.visible = false
