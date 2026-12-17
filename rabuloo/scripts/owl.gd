class_name Owl
extends Node2D
## Sova – sprievodkyňa hrou, poskladaná z plastelínových kúskov.
## Hovorí cez bublinu a (ak existuje) nahrávku res://audio/voice/<jazyk>/<voice_key>.mp3/.ogg/.wav.
## Deti do 6 rokov väčšinou nečítajú, preto je hlas dôležitejší ako text.
##
## Animácie: dýchanie, žmurkanie, rozhliadanie, sledovanie prsta očami, pohyb zobáka pri reči,
## nálady happy() / sad() / celebrate() / wave().

signal finished_speaking

const BODY := Color("#9a6440")
const DARK := Color("#7a4a2e")
const BELLY := Color("#efd2a4")
const BEAK := Color("#f2a03d")
const VOICE_EXT := ["mp3", "ogg", "wav"]
const WING_ROT := 0.3

## Kde sa zobrazí bublina vzhľadom na Sovu.
@export var bubble_offset := Vector2(100, -300)

var _bubble: PanelContainer
var _label: Label
var _audio: AudioStreamPlayer
var _hide_timer: SceneTreeTimer
var _base_scale := Vector2.ONE
var _lids: Array[ClayShape] = []
var _body: Node2D            # celé telo (poskoky, nakláňanie)
var _wings: Array[ClayShape] = []
var _pupils: Array[Node2D] = []
var _jaw: ClayShape          # spodná časť zobáka
var _talk_tween: Tween
var _mood_tween: Tween
var _look := Vector2.ZERO    # smer pohľadu (-1..1)
var _look_hold := 0.0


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
	# dýchanie
	var breath := _body.create_tween().set_loops()
	breath.tween_property(_body, "scale", Vector2(1.02, 0.985), 1.6).set_trans(Tween.TRANS_SINE)
	breath.tween_property(_body, "scale", Vector2.ONE, 1.6).set_trans(Tween.TRANS_SINE)
	_blink_loop()
	_look_around_loop()


func _part(parent: Node2D, kind: String, color: Color, pos: Vector2, r: float, sz := Vector2.ZERO, rot := 0.0) -> ClayShape:
	var s := ClayShape.new()
	s.kind = kind
	s.color = color
	s.radius = r
	s.size = sz
	s.position = pos
	s.rotation = rot
	parent.add_child(s)
	return s


func _build_body() -> void:
	_body = Node2D.new()
	add_child(_body)
	# nohy (za telom, aby sa pri poskoku nehýbali s telom)
	for sx in [-1, 1]:
		for k in 3:
			_part(self, "circle", BEAK, Vector2(sx * 36 + (k - 1) * 13, 120), 9)
	move_child(_body, -1)
	# uši (pierka)
	_part(_body, "triangle", DARK, Vector2(-62, -112), 34, Vector2.ZERO, -0.45)
	_part(_body, "triangle", DARK, Vector2(62, -112), 34, Vector2.ZERO, 0.45)
	# telo
	_part(_body, "ellipse", BODY, Vector2(0, 0), 0, Vector2(100, 120))
	# krídla
	_wings.append(_part(_body, "ellipse", DARK, Vector2(-88, 28), 0, Vector2(30, 62), WING_ROT))
	_wings.append(_part(_body, "ellipse", DARK, Vector2(88, 28), 0, Vector2(30, 62), -WING_ROT))
	# brucho
	_part(_body, "ellipse", BELLY, Vector2(0, 42), 0, Vector2(58, 64))
	# oči: bielko, zrenička so zábleskom (pohyblivá), viečko
	for sx in [-1, 1]:
		var e := Vector2(sx * 40, -52)
		_part(_body, "circle", Color("#fbf7f0"), e, 33)
		var pupil := Node2D.new()
		pupil.position = e + Vector2(sx * -3, 3)
		_body.add_child(pupil)
		_part(pupil, "circle", Color("#2b1d14"), Vector2.ZERO, 15).shadow_strength = 0.3
		var hl := _part(pupil, "circle", Color.WHITE, Vector2(-6, -7), 5)
		hl.shadow_strength = 0.0
		hl.wobble = 0.3
		pupil.set_meta("home", pupil.position)
		_pupils.append(pupil)
		var lid := _part(_body, "circle", BODY, e, 35)
		lid.visible = false
		_lids.append(lid)
	# zobák: spodná čeľusť (otvára sa pri reči) a horná časť
	_jaw = _part(_body, "triangle", BEAK.darkened(0.2), Vector2(0, -10), 10, Vector2.ZERO, PI)
	_jaw.set_meta("home", _jaw.position)
	_part(_body, "triangle", BEAK, Vector2(0, -16), 17, Vector2.ZERO, PI)


# --- reč ---------------------------------------------------------------------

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
		_talk(stream.get_length())
	else:
		# Bez nahrávky: zobák sa hýbe primerane dĺžke textu, bublina zmizne neskôr.
		_talk(minf(0.6 + text.length() * 0.05, 3.5))
		var timer := get_tree().create_timer(2.0 + text.length() * 0.06)
		_hide_timer = timer
		await timer.timeout
		if _hide_timer == timer:
			_on_done()


func _talk(duration: float) -> void:
	if _talk_tween:
		_talk_tween.kill()
	var home: Vector2 = _jaw.get_meta("home")
	var steps := maxi(1, int(duration / 0.2))
	_talk_tween = _jaw.create_tween()
	for i in steps:
		_talk_tween.tween_property(_jaw, "position", home + Vector2(0, randf_range(5, 9)), 0.09)
		_talk_tween.tween_property(_jaw, "position", home, 0.11)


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


# --- pohľad ------------------------------------------------------------------

## Sova sleduje prst dieťaťa.
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch or event is InputEventScreenDrag:
		var local: Vector2 = (make_input_local(event) as InputEventScreenTouch).position if event is InputEventScreenTouch \
			else (make_input_local(event) as InputEventScreenDrag).position
		look_at_point(local + Vector2(0, 50))
		_look_hold = 2.5


func look_at_point(local: Vector2) -> void:
	var d := local.normalized() if local.length() > 1.0 else Vector2.ZERO
	_set_look(d)


func _set_look(d: Vector2) -> void:
	_look = d
	for p in _pupils:
		var home: Vector2 = p.get_meta("home")
		p.create_tween().tween_property(p, "position", home + d * Vector2(10, 8), 0.15).set_trans(Tween.TRANS_SINE)


func _look_around_loop() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(2.5, 4.5)).timeout
		if not is_inside_tree():
			return
		if _look_hold > 0.0:
			_look_hold = maxf(0.0, _look_hold - 3.0)
			continue
		var dirs := [Vector2.ZERO, Vector2.ZERO, Vector2(-1, 0), Vector2(1, 0), Vector2(0.6, 0.6), Vector2(-0.6, 0.6)]
		_set_look(dirs.pick_random())


func _blink_loop() -> void:
	while is_inside_tree():
		await get_tree().create_timer(randf_range(2.0, 5.0)).timeout
		if not is_inside_tree():
			return
		for l in _lids:
			l.visible = true
		await get_tree().create_timer(0.15).timeout
		if not is_inside_tree():
			return
		for l in _lids:
			l.visible = false


# --- nálady ------------------------------------------------------------------

func _new_mood() -> Tween:
	if _mood_tween:
		_mood_tween.kill()
	_body.position = Vector2.ZERO
	_body.rotation = 0.0
	_wings[0].rotation = WING_ROT
	_wings[1].rotation = -WING_ROT
	_wings[0].position = Vector2(-88, 28)
	_wings[1].position = Vector2(88, 28)
	_body.scale.x = absf(_body.scale.x)
	_mood_tween = create_tween()
	return _mood_tween


func _flap(t: Tween, times: int, speed := 0.09) -> void:
	for i in times:
		t.tween_property(_wings[0], "rotation", WING_ROT + 1.1, speed)
		t.parallel().tween_property(_wings[1], "rotation", -WING_ROT - 1.1, speed)
		t.tween_property(_wings[0], "rotation", WING_ROT, speed)
		t.parallel().tween_property(_wings[1], "rotation", -WING_ROT, speed)


## Radosť: poskok a mávnutie krídlami.
func happy() -> void:
	var t := _new_mood()
	t.tween_property(_body, "position:y", -34.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(_wings[0], "rotation", WING_ROT + 1.1, 0.16)
	t.parallel().tween_property(_wings[1], "rotation", -WING_ROT - 1.1, 0.16)
	t.tween_property(_body, "position:y", 0.0, 0.22).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(_wings[0], "rotation", WING_ROT, 0.22)
	t.parallel().tween_property(_wings[1], "rotation", -WING_ROT, 0.22)
	_flap(t, 2)


## Zamyslenie pri chybe: nakloní hlavu a pozrie nabok.
func sad() -> void:
	var t := _new_mood()
	_set_look(Vector2(-0.7, 0.5))
	_look_hold = 2.0
	t.tween_property(_body, "rotation", -0.14, 0.25).set_trans(Tween.TRANS_SINE)
	t.parallel().tween_property(_wings[0], "rotation", WING_ROT - 0.2, 0.25)
	t.parallel().tween_property(_wings[1], "rotation", -WING_ROT + 0.2, 0.25)
	t.tween_interval(0.6)
	t.tween_property(_body, "rotation", 0.0, 0.35).set_trans(Tween.TRANS_BACK)
	t.parallel().tween_property(_wings[0], "rotation", WING_ROT, 0.35)
	t.parallel().tween_property(_wings[1], "rotation", -WING_ROT, 0.35)


## Oslava: dva poskoky, piruetka a veľa mávania.
func celebrate() -> void:
	var t := _new_mood()
	for i in 2:
		t.tween_property(_body, "position:y", -50.0, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(_wings[0], "rotation", WING_ROT + 1.3, 0.2)
		t.parallel().tween_property(_wings[1], "rotation", -WING_ROT - 1.3, 0.2)
		t.tween_property(_body, "position:y", 0.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
		t.parallel().tween_property(_wings[0], "rotation", WING_ROT, 0.25)
		t.parallel().tween_property(_wings[1], "rotation", -WING_ROT, 0.25)
	t.tween_property(_body, "scale:x", -1.0, 0.18)
	t.tween_property(_body, "scale:x", 1.0, 0.18)
	_flap(t, 4, 0.07)


## Privítanie: zamáva jedným krídlom.
func wave() -> void:
	var t := _new_mood()
	var w := _wings[1]
	t.tween_property(w, "position", Vector2(100, -10), 0.2)
	for i in 3:
		t.tween_property(w, "rotation", -WING_ROT - 1.6, 0.14)
		t.tween_property(w, "rotation", -WING_ROT - 0.9, 0.14)
	t.tween_property(w, "rotation", -WING_ROT, 0.2)
	t.parallel().tween_property(w, "position", Vector2(88, 28), 0.2)
