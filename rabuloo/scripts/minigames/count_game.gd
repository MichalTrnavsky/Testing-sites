extends MiniGame
## Počítanie: koľko predmetov je na obrázku? Dieťa ťukne na číslo.
## min, max: rozsah počtu, rounds: počet kôl

var _answer := 0
var _objects: Array = []
var _tiles: Array = []


func start() -> void:
	_start_round()


func _start_round() -> void:
	_objects.clear()
	_tiles.clear()
	var lo: int = params.get("min", 1)
	var hi: int = params.get("max", 3)
	_answer = randi_range(lo, hi)
	var obj: String = ClayObjects.all().pick_random()
	var s := 1.0 if hi <= 5 else 0.8
	var field := Rect2(area.position + Vector2(70, 60), Vector2(area.size.x - 140, area.size.y * 0.5))
	var pts := scatter(_answer, field, 150.0 * s)
	for i in _answer:
		var o := ClayObjects.make(obj, s)
		o.position = pts[i]
		keep(o)
		pop_in(o, 0.06 * i)
		_objects.append(o)

	var choices := [_answer]
	var cands := range(maxi(1, lo - 1), hi + 2).filter(func(x): return x != _answer)
	cands.shuffle()
	choices.append_array(cands.slice(0, 2))
	choices.shuffle()
	var cols := ["#e8574a", "#4a8be8", "#6cc070"]
	var pos := row_positions(3, area.position.y + area.size.y * 0.84, 120.0)
	for i in 3:
		var t := make_tile(170, 150)
		t.position = pos[i]
		t.add_child(make_label(str(choices[i]), 110, Color(cols[i])))
		t.set_meta("value", choices[i])
		keep(t)
		pop_in(t, 0.3 + 0.08 * i)
		_tiles.append(t)


func _on_press(pos: Vector2) -> void:
	for t in _tiles:
		if hit(t, pos):
			if t.get_meta("value") == _answer:
				squish(t)
				burst(t.position)
				for i in _objects.size():
					bounce(_objects[i], 0.12 * i)
				correct.emit("num_%d" % _answer)
				next_round_or_finish(1.4 + 0.12 * _answer)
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
		await wait(0.3)


func hint_node() -> Node2D:
	for t in _tiles:
		if is_instance_valid(t) and t.get_meta("value") == _answer:
			return t
	return null
