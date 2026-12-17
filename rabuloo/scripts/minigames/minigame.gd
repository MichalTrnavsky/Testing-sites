class_name MiniGame
extends Node2D
## Základ všetkých minihier. Úroveň (scenes/level.gd) ju vytvorí, nastaví a počúva jej signály.

signal say(key: String)        ## Sova má povedať repliku (kľúč z Lines)
signal correct(key: String)    ## správna odpoveď ("" = náhodná pochvala)
signal wrong(key: String)      ## nesprávna odpoveď ("" = "Skús to ešte raz")
signal completed               ## minihra dokončená

var params: Dictionary = {}
var area := Rect2()            ## herná plocha (súradnice scény)
var busy := false              ## počas animácií sa ignoruje dotyk
var done := false

## Po koľkých sekundách nečinnosti Sova ukáže, čo robiť.
const HINT_AFTER := 9.0

var _touch_index := -1
var _hint_timer: Timer
var _round := 0
var _round_nodes: Array = []


func _ready() -> void:
	_hint_timer = Timer.new()
	_hint_timer.wait_time = HINT_AFTER
	_hint_timer.timeout.connect(_on_idle)
	add_child(_hint_timer)
	_hint_timer.start()


## Predmet, ktorý sa má pri nápovede zatriasť (správna odpoveď). null = hra nápovedu nemá.
func hint_node() -> Node2D:
	return null


func _on_idle() -> void:
	if done or busy:
		return
	var n := hint_node()
	if n and is_instance_valid(n):
		say.emit("hint")
		wiggle(n)


func wiggle(n: Node2D) -> void:
	var r := n.rotation
	var t := n.create_tween()
	for k in 3:
		t.tween_property(n, "rotation", r + 0.22, 0.08)
		t.tween_property(n, "rotation", r - 0.22, 0.08)
	t.tween_property(n, "rotation", r, 0.08)
	burst(n.global_position - global_position, Color("#fff3c4"), 6)


## Hviezdičky, ktoré vyletia z miesta (pri správnej odpovedi).
func burst(pos: Vector2, color := Color("#f5c542"), n := 10) -> void:
	for k in n:
		var s := ClayShape.new()
		s.kind = "star" if k % 2 == 0 else "circle"
		s.radius = randf_range(9, 16) if s.kind == "star" else randf_range(5, 8)
		s.color = color if k % 3 else Color.WHITE.lerp(color, 0.4)
		s.shadow_strength = 0.4
		s.position = pos
		add_child(s)
		var dir := Vector2.from_angle(k * TAU / n + randf_range(-0.3, 0.3)) * randf_range(70, 140)
		var t := s.create_tween().set_parallel()
		t.tween_property(s, "position", pos + dir, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		t.tween_property(s, "rotation", randf_range(-3, 3), 0.45)
		t.tween_property(s, "scale", Vector2.ZERO, 0.3).set_delay(0.25)
		t.chain().tween_callback(s.queue_free)


func setup(p: Dictionary, a: Rect2) -> void:
	params = p
	area = a


## Kľúč úvodnej repliky. Niektoré hry ho určujú až pri štarte (napr. farba balónikov).
func intro_key() -> String:
	return params.get("intro", "")


func start() -> void:
	pass


## Automatické vyriešenie hry – používa ho len automatický test.
func auto_solve() -> void:
	pass


# --- dotyk -----------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if done:
		return
	if event is InputEventScreenTouch:
		if _hint_timer:
			_hint_timer.start()  # dieťa niečo robí – nápoveda počká
		var pos: Vector2 = (make_input_local(event) as InputEventScreenTouch).position
		if event.pressed and _touch_index == -1:
			_touch_index = event.index
			if not busy:
				_on_press(pos)
		elif not event.pressed and event.index == _touch_index:
			_touch_index = -1
			_on_release(pos)
	elif event is InputEventScreenDrag and event.index == _touch_index:
		_on_drag((make_input_local(event) as InputEventScreenDrag).position)


func _on_press(_pos: Vector2) -> void:
	pass


func _on_drag(_pos: Vector2) -> void:
	pass


func _on_release(_pos: Vector2) -> void:
	pass


## Simulácia ťuknutia (pre auto_solve).
func tap(pos: Vector2) -> void:
	if not busy:
		_on_press(pos)
	_on_release(pos)


# --- kolá ------------------------------------------------------------------

func rounds() -> int:
	return params.get("rounds", 1)


func clear_round() -> void:
	for n in _round_nodes:
		if is_instance_valid(n):
			var t: Tween = n.create_tween()
			t.tween_property(n, "scale", Vector2.ZERO, 0.2)
			t.tween_callback(n.queue_free)
	_round_nodes.clear()


func keep(n: Node) -> Node:
	_round_nodes.append(n)
	add_child(n)
	return n


## Po správnej odpovedi: ďalšie kolo alebo koniec hry.
func next_round_or_finish(delay := 1.2) -> void:
	busy = true
	await get_tree().create_timer(delay).timeout
	if not is_inside_tree():
		return
	_round += 1
	if _round >= rounds():
		finish()
	else:
		clear_round()
		await get_tree().create_timer(0.25).timeout
		if not is_inside_tree():
			return
		busy = false
		_start_round()


func _start_round() -> void:
	pass


func finish() -> void:
	if done:
		return
	done = true
	busy = true
	completed.emit()


# --- pomocné funkcie -------------------------------------------------------

func hit(n: Node2D, pos: Vector2, scale_factor := 1.0) -> bool:
	return n.position.distance_to(pos) <= n.get_meta("hit_r", 60.0) * n.scale.x * scale_factor


func row_positions(n: int, y: float, margin := 0.0) -> Array:
	var out := []
	var w := area.size.x - margin * 2.0
	for i in n:
		out.append(Vector2(area.position.x + margin + w * (i + 0.5) / n, y))
	return out


## Náhodné rozmiestnenie bez prekrývania v obdĺžniku.
func scatter(n: int, rect: Rect2, min_dist: float) -> Array:
	var pts := []
	var tries := 0
	while pts.size() < n and tries < 3000:
		tries += 1
		var p := Vector2(randf_range(rect.position.x, rect.end.x), randf_range(rect.position.y, rect.end.y))
		var ok := true
		for q in pts:
			if q.distance_to(p) < min_dist:
				ok = false
				break
		if ok:
			pts.append(p)
	while pts.size() < n:  # núdzovo, ak sa nezmestia
		pts.append(rect.get_center() + Vector2(randf_range(-40, 40), randf_range(-40, 40)))
	return pts


func pop_in(n: Node2D, delay := 0.0) -> void:
	var target := n.scale
	n.scale = Vector2.ZERO
	n.create_tween().tween_property(n, "scale", target, 0.4).set_delay(delay) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func bounce(n: Node2D, delay := 0.0) -> void:
	var y := n.position.y
	var t := n.create_tween()
	t.tween_interval(delay)
	t.tween_property(n, "position:y", y - 40.0, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	t.tween_property(n, "position:y", y, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)


func shake(n: Node2D) -> void:
	var x := n.position.x
	var t := n.create_tween()
	for d in [18.0, -18.0, 12.0, -8.0, 0.0]:
		t.tween_property(n, "position:x", x + d, 0.05)


func squish(n: Node2D) -> void:
	var s := n.scale
	var t := n.create_tween()
	t.tween_property(n, "scale", s * Vector2(1.2, 0.8), 0.08)
	t.tween_property(n, "scale", s, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


## Plastelínová "kartička" s obsahom (číslo, predmet...).
func make_tile(w: float, h: float, color := Palette.CREAM) -> Node2D:
	var t := Node2D.new()
	var bg := ClayShape.new()
	bg.kind = "rounded_rect"
	bg.size = Vector2(w, h) / 2.0
	bg.corner = minf(w, h) * 0.22
	bg.color = color
	bg.wobble = 0.4
	t.add_child(bg)
	t.set_meta("bg", bg)
	t.set_meta("hit_r", minf(w, h) * 0.55)
	return t


func make_label(text: String, font_size: int, color := Palette.BROWN) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_outline_color", color.darkened(0.35))
	l.add_theme_constant_override("outline_size", 6)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.size = Vector2(font_size * 2.0, font_size * 1.4)
	l.position = -l.size / 2.0 + Vector2(0, font_size * 0.06)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func wait(sec: float) -> void:
	await get_tree().create_timer(sec).timeout
