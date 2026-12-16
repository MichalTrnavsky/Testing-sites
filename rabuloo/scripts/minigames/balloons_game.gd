extends MiniGame
## Balóniky: praskni všetky balóniky zadanej farby.
## target: koľko treba prasknúť, speed: rýchlosť (px/s), colors: počet farieb, interval: s medzi balónikmi

var _color := ""
var _popped := 0
var _balloons: Array = []
var _spawn_t := 0.0
var _dots: Array = []


func intro_key() -> String:
	return "balloons_" + _color


func setup(p: Dictionary, a: Rect2) -> void:
	super.setup(p, a)
	_color = ["red", "blue", "yellow", "green", "purple"].pick_random()


func start() -> void:
	var target: int = params.get("target", 5)
	for i in target:  # ukazovateľ postupu hore vpravo
		var d := ClayShape.new()
		d.kind = "circle"
		d.radius = 16
		d.hole = true
		d.color = Palette.HOLE
		d.position = Vector2(area.end.x - 30 - (target - 1 - i) * 44, area.position.y - 90)
		add_child(d)
		_dots.append(d)
	_spawn_t = 0.3


func _process(delta: float) -> void:
	if done:
		return
	_spawn_t -= delta
	if _spawn_t <= 0.0:
		_spawn_t = params.get("interval", 1.1)
		_spawn()
	var speed: float = params.get("speed", 140.0)
	for b in _balloons.duplicate():
		b.position.y -= speed * delta * b.get_meta("speed_k")
		b.position.x += sin(Time.get_ticks_msec() / 600.0 + b.get_meta("phase")) * 0.6
		if b.position.y < area.position.y - 260:
			_balloons.erase(b)
			b.queue_free()


func _spawn() -> void:
	var n_cols: int = params.get("colors", 3)
	var others := ["red", "blue", "yellow", "green", "purple", "orange", "pink"].filter(func(c): return c != _color)
	others.shuffle()
	var col: String = _color if randf() < 0.5 else others[randi() % (n_cols - 1)]
	var b := ClayObjects.make("balloon", randf_range(1.05, 1.3), Palette.c(col))
	b.position = Vector2(randf_range(area.position.x + 70, area.end.x - 70), area.end.y + 120)
	b.set_meta("col", col)
	b.set_meta("speed_k", randf_range(0.8, 1.2))
	b.set_meta("phase", randf() * TAU)
	add_child(b)
	_balloons.append(b)


func _on_press(pos: Vector2) -> void:
	for i in range(_balloons.size() - 1, -1, -1):
		var b: Node2D = _balloons[i]
		if hit(b, pos + Vector2(0, 10), 1.1):
			if b.get_meta("col") == _color:
				_pop(b)
			else:
				shake(b)
				wrong.emit("not_this")
			return


func _pop(b: Node2D) -> void:
	Sfx.play("pop", 0.15)
	_balloons.erase(b)
	var col: Color = Palette.c(_color)
	for k in 8:  # plastelínové kúsky
		var bit := ClayShape.new()
		bit.kind = "circle"
		bit.radius = randf_range(7, 13)
		bit.color = col
		bit.position = b.position
		add_child(bit)
		var dir := Vector2.from_angle(k * TAU / 8 + randf() * 0.4) * randf_range(70, 130)
		var t := bit.create_tween().set_parallel()
		t.tween_property(bit, "position", b.position + dir, 0.4).set_ease(Tween.EASE_OUT)
		t.tween_property(bit, "scale", Vector2.ZERO, 0.4).set_delay(0.15)
		t.chain().tween_callback(bit.queue_free)
	b.queue_free()
	if _popped < _dots.size():
		var d: ClayShape = _dots[_popped]
		d.hole = false
		d.color = col
		squish(d)
	_popped += 1
	if _popped >= params.get("target", 5):
		for x in _balloons:
			x.create_tween().tween_property(x, "modulate:a", 0.0, 0.4)
		busy = true
		await wait(0.6)
		if is_inside_tree():
			finish()
	elif _popped % 3 == 0:
		correct.emit("")


func auto_solve() -> void:
	while not done and is_inside_tree():
		for b in _balloons:
			if b.get_meta("col") == _color and area.has_point(b.position):
				tap(b.position)
				break
		await wait(0.25)
