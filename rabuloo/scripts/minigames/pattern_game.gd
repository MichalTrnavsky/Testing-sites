extends MiniGame
## Vzory: čo príde ďalej? pattern: "AB" | "AAB" | "ABB" | "ABC", kind: "color" | "object"

var _answer := ""
var _tiles: Array = []
var _hole: Node2D


func start() -> void:
	_start_round()


func _make(key: String, s: float) -> Node2D:
	if params.get("kind", "color") == "color":
		var b := ClayShape.new()
		b.kind = "circle"
		b.radius = 52.0 * s
		b.color = Palette.c(key)
		b.set_meta("hit_r", 60.0 * s)
		return b
	return ClayObjects.make(key, s * 0.85)


func _start_round() -> void:
	_tiles.clear()
	var pat: String = params.get("pattern", "AB")
	var pool: Array = Palette.shuffled() if params.get("kind", "color") == "color" else ClayObjects.all()
	pool.shuffle()
	var sym := {"A": pool[0], "B": pool[1], "C": pool[2]}
	var seq := []
	while seq.size() < 7:
		for ch in pat:
			seq.append(sym[ch])
	seq = seq.slice(0, 7)
	_answer = seq[6]
	var n := seq.size()
	var pos := row_positions(n, area.position.y + area.size.y * 0.33)
	var s := minf(0.85, area.size.x / n / 150.0)
	for i in n - 1:
		var o := _make(seq[i], s)
		o.position = pos[i]
		keep(o)
		pop_in(o, 0.06 * i)
	_hole = ClayShape.new()
	_hole.kind = "circle"
	_hole.hole = true
	_hole.color = Palette.HOLE
	_hole.radius = 56.0 * s
	_hole.position = pos[n - 1]
	keep(_hole)
	pop_in(_hole, 0.45)

	var choices := [_answer]
	for k in ["A", "B", "C"]:
		if not sym[k] in choices and choices.size() < 3:
			choices.append(sym[k])
	if choices.size() < 3:
		choices.append(pool[3])
	choices.shuffle()
	var tpos := row_positions(3, area.position.y + area.size.y * 0.8, 140.0)
	for i in 3:
		var t := make_tile(190, 170)
		t.position = tpos[i]
		t.add_child(_make(choices[i], 0.8))
		t.set_meta("value", choices[i])
		keep(t)
		pop_in(t, 0.6 + 0.08 * i)
		_tiles.append(t)


func _on_press(pos: Vector2) -> void:
	for t in _tiles:
		if hit(t, pos):
			if t.get_meta("value") == _answer:
				var tw: Tween = t.create_tween()
				tw.tween_property(t, "position", _hole.position, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				burst(_hole.position)
				correct.emit("")
				next_round_or_finish(1.3)
			else:
				shake(t)
				wrong.emit("")
			return


func auto_solve() -> void:
	while not done and is_inside_tree():
		if not busy:
			for t in _tiles:
				if t.get_meta("value") == _answer:
					tap(t.position)
					break
		await wait(0.35)


func hint_node() -> Node2D:
	for t in _tiles:
		if is_instance_valid(t) and t.get_meta("value") == _answer:
			return t
	return null
