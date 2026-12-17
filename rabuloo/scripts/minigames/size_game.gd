extends MiniGame
## Veľké a malé. mode: "big" (ťukni na najväčší) | "small" | "order" (od najmenšieho)
## n: počet predmetov, rounds: počet kôl

var _items: Array = []
var _order: Array = []   # predmety zoradené od najmenšieho
var _next := 0


func intro_key() -> String:
	return "size_" + str(params.get("mode", "big"))


func start() -> void:
	_start_round()


func _start_round() -> void:
	_items.clear()
	_next = 0
	var n: int = params.get("n", 3)
	var obj: String = ClayObjects.all().pick_random()
	var scales := []
	for i in n:
		scales.append(lerpf(0.55, 1.45, float(i) / (n - 1)))
	var pos := row_positions(n, area.position.y + area.size.y * 0.42)
	var idx := range(n)
	idx.shuffle()
	for i in n:
		var o := ClayObjects.make(obj, scales[idx[i]])
		o.position = pos[i] + Vector2(0, 60.0 * (1.45 - scales[idx[i]]))  # spodky v jednej línii
		o.set_meta("rank", idx[i])
		keep(o)
		pop_in(o, 0.08 * i)
		_items.append(o)
	_order = _items.duplicate()
	_order.sort_custom(func(a, b): return a.get_meta("rank") < b.get_meta("rank"))


func _target() -> Node2D:
	match params.get("mode", "big"):
		"big":
			return _order[-1]
		"small":
			return _order[0]
		_:
			return _order[_next]


func _on_press(pos: Vector2) -> void:
	var picked: Node2D = null
	for o in _items:  # pri prekryve vyhráva menší (je navrchu v strede)
		if o.has_meta("done"):
			continue
		if hit(o, pos) and (picked == null or o.get_meta("rank") < picked.get_meta("rank")):
			picked = o
	if picked == null:
		return
	if picked == _target():
		burst(picked.position)
		var mode: String = params.get("mode", "big")
		if mode == "order":
			picked.set_meta("done", true)
			var slots := row_positions(_items.size(), area.position.y + area.size.y * 0.85)
			var dest: Vector2 = slots[_next] + Vector2(0, -40.0 * picked.get_meta("s"))
			var t := picked.create_tween()
			t.tween_property(picked, "position", dest, 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			_next += 1
			if _next >= _items.size():
				correct.emit("")
				next_round_or_finish(1.3)
		else:
			squish(picked)
			bounce(picked)
			correct.emit("")
			next_round_or_finish(1.2)
	else:
		shake(picked)
		wrong.emit("")


func auto_solve() -> void:
	while not done and is_inside_tree():
		if not busy and not _items.is_empty():
			var t := _target()
			if is_instance_valid(t) and not t.has_meta("done"):
				# ťukneme do stredu cieľa; menší predmet má prednosť, preto berieme jeho polohu
				tap(t.position)
		await wait(0.35)


func hint_node() -> Node2D:
	if _items.is_empty():
		return null
	var t := _target()
	return t if is_instance_valid(t) and not t.has_meta("done") else null
