extends MiniGame
## Pexeso: otáčanie kartičiek a hľadanie dvojíc. pairs: počet dvojíc

var _cards: Array = []
var _open: Array = []
var _left := 0


func start() -> void:
	var pairs: int = params.get("pairs", 3)
	var objs := ClayObjects.all()
	objs.shuffle()
	var deck := []
	for i in pairs:
		deck.append(objs[i])
		deck.append(objs[i])
	deck.shuffle()
	var n := deck.size()
	var cols := n if n <= 4 else (3 if n == 6 else (4 if n in [8, 12] else 5))
	var rows := ceili(float(n) / cols)
	var cw := minf(area.size.x / cols * 0.86, 220.0)
	var ch := minf(area.size.y / rows * 0.84, 240.0)
	var sz := minf(cw, ch)
	for i in n:
		var c := make_tile(sz, sz, Color("#8fb7d9"))
		var col := i % cols
		var row := i / cols
		c.position = area.position + Vector2(
			area.size.x * (col + 0.5) / cols,
			area.size.y * 0.5 + (row - (rows - 1) / 2.0) * sz * 1.12)
		var back := ClayShape.new()
		back.kind = "star"
		back.radius = sz * 0.2
		back.color = Color("#f5c542")
		c.add_child(back)
		var face := Node2D.new()
		var fbg := ClayShape.new()
		fbg.kind = "rounded_rect"
		fbg.size = Vector2(sz, sz) / 2.0
		fbg.corner = sz * 0.22
		fbg.color = Palette.CREAM
		fbg.wobble = 0.4
		face.add_child(fbg)
		face.add_child(ClayObjects.make(deck[i], sz / 165.0))
		face.visible = false
		c.add_child(face)
		c.set_meta("face", face)
		c.set_meta("back", back)
		c.set_meta("obj", deck[i])
		add_child(c)
		pop_in(c, 0.04 * i)
		_cards.append(c)
	_left = pairs


func _flip(c: Node2D, show_face: bool) -> void:
	Sfx.play("flip")
	var t := c.create_tween()
	t.tween_property(c, "scale:x", 0.0, 0.12)
	t.tween_callback(func():
		c.get_meta("face").visible = show_face
		c.get_meta("back").visible = not show_face)
	t.tween_property(c, "scale:x", 1.0, 0.12)


func _on_press(pos: Vector2) -> void:
	for c in _cards:
		if c.has_meta("matched") or c in _open:
			continue
		if hit(c, pos):
			_open.append(c)
			_flip(c, true)
			if _open.size() == 2:
				_evaluate()
			return


func _evaluate() -> void:
	busy = true
	var a: Node2D = _open[0]
	var b: Node2D = _open[1]
	await wait(0.6)
	if not is_inside_tree():
		return
	if a.get_meta("obj") == b.get_meta("obj"):
		a.set_meta("matched", true)
		b.set_meta("matched", true)
		squish(a)
		squish(b)
		burst(a.position)
		burst(b.position)
		_left -= 1
		if _left <= 0:
			await wait(0.5)
			if is_inside_tree():
				finish()
			return
		correct.emit("")
	else:
		_flip(a, false)
		_flip(b, false)
		await wait(0.3)
	_open.clear()
	busy = false


func auto_solve() -> void:
	while not done and is_inside_tree():
		if not busy and _open.is_empty():
			var rest := _cards.filter(func(c): return not c.has_meta("matched"))
			if rest.is_empty():
				break
			var a: Node2D = rest[0]
			var b: Node2D = rest.filter(func(c): return c != a and c.get_meta("obj") == a.get_meta("obj"))[0]
			tap(a.position)
			tap(b.position)
		await wait(0.3)
