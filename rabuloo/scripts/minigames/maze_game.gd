extends MiniGame
## Bludisko: dieťa ťahá lienku chodbami ku kvietku. cols, rows: veľkosť bludiska.
## Bludisko sa pri každom hraní generuje nanovo.

var _cols := 4
var _rows := 3
var _cell := 100.0
var _origin := Vector2.ZERO
var _open := {}          # Vector2i -> Array[Vector2i] susedia bez steny
var _hero: Node2D
var _hero_cell := Vector2i.ZERO
var _goal_cell := Vector2i.ZERO
var _goal: Node2D
var _dragging := false
var _moving := false


func start() -> void:
	_cols = params.get("cols", 4)
	_rows = params.get("rows", 3)
	_cell = minf(area.size.x * 0.95 / _cols, area.size.y * 0.92 / _rows)
	var size := Vector2(_cols, _rows) * _cell
	_origin = area.get_center() - size / 2.0
	_generate()

	var board := ClayShape.new()
	board.kind = "rounded_rect"
	board.color = Color("#b9dba0")
	board.size = size / 2.0 + Vector2(18, 18)
	board.corner = 30
	board.wobble = 0.3
	board.position = area.get_center()
	add_child(board)
	_build_walls()

	_goal_cell = Vector2i(_cols - 1, _rows - 1)
	_goal = ClayObjects.make("flower", _cell / 150.0)
	_goal.position = _cell_pos(_goal_cell)
	add_child(_goal)
	_hero = ClayObjects.make("ladybug", _cell / 165.0)
	_hero.position = _cell_pos(_hero_cell)
	_hero.set_meta("hit_r", _cell * 0.5)
	add_child(_hero)
	pop_in(_hero, 0.3)


func _generate() -> void:
	for x in _cols:
		for y in _rows:
			_open[Vector2i(x, y)] = []
	var stack: Array = [Vector2i.ZERO]
	var seen := {Vector2i.ZERO: true}
	while not stack.is_empty():
		var c: Vector2i = stack[-1]
		var nb := []
		for d in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var n: Vector2i = c + d
			if n.x >= 0 and n.y >= 0 and n.x < _cols and n.y < _rows and not seen.has(n):
				nb.append(n)
		if nb.is_empty():
			stack.pop_back()
			continue
		var n: Vector2i = nb.pick_random()
		_open[c].append(n)
		_open[n].append(c)
		seen[n] = true
		stack.append(n)


func _build_walls() -> void:
	var th := maxf(10.0, _cell * 0.09)
	var wall_col := Color("#8a5a3b")
	for x in _cols:
		for y in _rows:
			var c := Vector2i(x, y)
			var p := _origin + Vector2(x, y) * _cell
			# pravá a spodná stena (ľavú a hornú kreslí sused alebo okraj)
			if x == _cols - 1 or not (c + Vector2i.RIGHT) in _open[c]:
				_wall(p + Vector2(_cell, _cell / 2.0), Vector2(th / 2.0, _cell / 2.0 + th / 2.0), wall_col)
			if y == _rows - 1 or not (c + Vector2i.DOWN) in _open[c]:
				_wall(p + Vector2(_cell / 2.0, _cell), Vector2(_cell / 2.0 + th / 2.0, th / 2.0), wall_col)
			if x == 0:
				_wall(p + Vector2(0, _cell / 2.0), Vector2(th / 2.0, _cell / 2.0 + th / 2.0), wall_col)
			if y == 0:
				_wall(p + Vector2(_cell / 2.0, 0), Vector2(_cell / 2.0 + th / 2.0, th / 2.0), wall_col)


func _wall(pos: Vector2, half: Vector2, col: Color) -> void:
	var w := ClayShape.new()
	w.kind = "rounded_rect"
	w.size = half
	w.corner = minf(half.x, half.y)
	w.color = col
	w.wobble = 0.25
	w.shadow_strength = 0.6
	w.position = pos
	add_child(w)


func _cell_pos(c: Vector2i) -> Vector2:
	return _origin + (Vector2(c) + Vector2(0.5, 0.5)) * _cell


func _cell_at(p: Vector2) -> Vector2i:
	var v := ((p - _origin) / _cell).floor()
	return Vector2i(int(v.x), int(v.y))


## Najkratšia cesta chodbami (BFS).
func _path(from: Vector2i, to: Vector2i) -> Array:
	if not _open.has(to):
		return []
	var prev := {from: from}
	var q := [from]
	while not q.is_empty():
		var c: Vector2i = q.pop_front()
		if c == to:
			break
		for n in _open[c]:
			if not prev.has(n):
				prev[n] = c
				q.append(n)
	if not prev.has(to):
		return []
	var path := [to]
	while path[0] != from:
		path.push_front(prev[path[0]])
	path.pop_front()
	return path


func _on_press(pos: Vector2) -> void:
	if hit(_hero, pos, 1.3):
		_dragging = true
		Sfx.play("pick")
	else:
		_try_move(pos)  # ťuknutie na blízke políčko


func _on_drag(pos: Vector2) -> void:
	if _dragging:
		_try_move(pos)


func _on_release(_pos: Vector2) -> void:
	_dragging = false


func _try_move(pos: Vector2) -> void:
	if _moving or done:
		return
	var target := _cell_at(pos)
	if target == _hero_cell:
		return
	var path := _path(_hero_cell, target)
	if path.is_empty() or path.size() > 3:  # odpustí aj rýchly pohyb prstom o pár políčok
		return
	_moving = true
	for c in path:
		_hero_cell = c
		var dir: Vector2 = _cell_pos(c) - _hero.position
		_hero.rotation = dir.angle() + PI / 2
		var t := _hero.create_tween()
		t.tween_property(_hero, "position", _cell_pos(c), 0.12)
		Sfx.play("step", 0.15)
		_footprint(_hero.position)
		await t.finished
		if not is_inside_tree():
			return
	_moving = false
	if _hero_cell == _goal_cell:
		_dragging = false
		_hero.rotation = 0
		squish(_goal)
		burst(_goal.position, Color("#f08bb4"), 14)
		bounce(_hero)
		busy = true
		await wait(0.7)
		if is_inside_tree():
			finish()


func _footprint(p: Vector2) -> void:
	var f := ClayShape.new()
	f.kind = "circle"
	f.radius = _cell * 0.07
	f.color = Color("#f5c542")
	f.shadow_strength = 0.3
	f.position = p
	add_child(f)
	move_child(f, _hero.get_index())


func auto_solve() -> void:
	var path := _path(_hero_cell, _goal_cell)
	for c in path:
		if done or not is_inside_tree():
			return
		while _moving:
			await wait(0.05)
		_try_move(_cell_pos(c))
		await wait(0.2)


func hint_node() -> Node2D:
	return _hero
