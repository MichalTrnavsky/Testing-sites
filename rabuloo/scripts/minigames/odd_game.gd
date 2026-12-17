extends MiniGame
## Čo sem nepatrí? mode: "object" (iný predmet) | "color" (iná farba) | "mixed"
## n: počet predmetov, rounds

var _items: Array = []
var _odd: Node2D


func start() -> void:
	_start_round()


func _start_round() -> void:
	_items.clear()
	var n: int = params.get("n", 4)
	var mode: String = params.get("mode", "object")
	if mode == "mixed":
		mode = ["object", "color"].pick_random()
	var odd_i := randi() % n
	var pos := row_positions(n, area.position.y + area.size.y * 0.5)
	var s := 1.25 if n <= 3 else (1.1 if n == 4 else 0.95)
	var objs := ClayObjects.all()
	objs.shuffle()
	var base: String = objs[0]
	var other: String = objs[1]
	var cols := Palette.shuffled(2)
	if mode == "color":
		base = ClayObjects.TINTABLE.pick_random()
	for i in n:
		var o: Node2D
		if mode == "color":
			o = ClayObjects.make(base, s, Palette.c(cols[1] if i == odd_i else cols[0]))
		else:
			o = ClayObjects.make(other if i == odd_i else base, s)
		o.position = pos[i]
		keep(o)
		pop_in(o, 0.08 * i)
		_items.append(o)
	_odd = _items[odd_i]


func _on_press(pos: Vector2) -> void:
	for o in _items:
		if hit(o, pos):
			if o == _odd:
				burst(o.position)
				squish(o)
				bounce(o)
				correct.emit("")
				next_round_or_finish(1.2)
			else:
				shake(o)
				wrong.emit("not_this")
			return


func auto_solve() -> void:
	while not done and is_inside_tree():
		if not busy and is_instance_valid(_odd):
			tap(_odd.position)
		await wait(0.35)


func hint_node() -> Node2D:
	return _odd if is_instance_valid(_odd) else null
