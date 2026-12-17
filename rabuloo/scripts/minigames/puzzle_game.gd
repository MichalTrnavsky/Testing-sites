extends MiniGame
## Puzzle: plastelínový obrázok rozrezaný na dieliky. cols × rows = počet dielikov.
## Obrázok (zvieratko alebo vec na farebnom pozadí) sa vyrenderuje do SubViewport
## a dieliky sú jeho výrezy.

const PICTURES := ["cat", "bear", "pig", "frog", "rabbit", "duck", "fish", "ladybug", "rocket", "boat", "car", "house"]
const BACKDROPS := ["#bfe3f5", "#cfe6b8", "#fde2b8", "#f5d0dc", "#e2d4f3"]

var _pieces: Array = []
var _drag: Node2D = null
var _drag_off := Vector2.ZERO
var _left := 0
var _board_pos := Vector2.ZERO
var _pw := 0.0
var _ph := 0.0
var _base_index := 0


func start() -> void:
	var cols: int = params.get("cols", 2)
	var rows: int = params.get("rows", 2)
	var w := minf(area.size.x * 0.46, 560.0)
	var h := w * 0.8
	_pw = w / cols
	_ph = h / rows
	_board_pos = Vector2(area.position.x + w / 2.0 + 10.0, area.get_center().y)

	# vyrenderovanie obrázka
	var vp := SubViewport.new()
	vp.size = Vector2i(int(w), int(h))
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	var back := ClayShape.new()
	back.kind = "rounded_rect"
	back.color = Color(BACKDROPS.pick_random())
	back.size = Vector2(w, h) / 2.0 - Vector2(6, 6)
	back.corner = 26
	back.wobble = 0.2
	back.shadow_strength = 0.0
	back.position = Vector2(w, h) / 2.0
	vp.add_child(back)
	var pic := ClayObjects.make(PICTURES.pick_random(), h / 150.0)
	pic.position = Vector2(w, h) / 2.0
	vp.add_child(pic)
	add_child(vp)
	var tex := vp.get_texture()

	# doska s jamkou a slabým náhľadom
	var hole := ClayShape.new()
	hole.kind = "rounded_rect"
	hole.hole = true
	hole.color = Palette.HOLE
	hole.size = Vector2(w, h) / 2.0 + Vector2(8, 8)
	hole.corner = 30
	hole.position = _board_pos
	add_child(hole)
	var ghost := Sprite2D.new()
	ghost.texture = tex
	ghost.position = _board_pos
	ghost.modulate = Color(1, 1, 1, 0.22)
	add_child(ghost)

	# dieliky
	_base_index = get_child_count()
	var left := _board_pos.x + w / 2.0 + 50.0 + _pw / 2.0
	var spots := scatter(cols * rows, Rect2(Vector2(left, area.position.y + _ph / 2.0),
		Vector2(maxf(area.end.x - _pw / 2.0 - left, 10.0), area.size.y - _ph)), minf(_pw, _ph) * 0.7)
	var k := 0
	for r in rows:
		for c in cols:
			var piece := Node2D.new()
			var shadow := Sprite2D.new()
			shadow.texture = tex
			shadow.region_enabled = true
			shadow.region_rect = Rect2(c * _pw, r * _ph, _pw, _ph)
			shadow.modulate = Color(0.3, 0.18, 0.1, 0.25)
			shadow.position = Vector2(5, 8)
			piece.add_child(shadow)
			var sp := Sprite2D.new()
			sp.texture = tex
			sp.region_enabled = true
			sp.region_rect = Rect2(c * _pw, r * _ph, _pw, _ph)
			piece.add_child(sp)
			piece.set_meta("home", _board_pos - Vector2(w, h) / 2.0 + Vector2(c + 0.5, r + 0.5) * Vector2(_pw, _ph))
			piece.set_meta("hit_r", minf(_pw, _ph) * 0.55)
			piece.position = spots[k]
			piece.rotation = randf_range(-0.15, 0.15)
			add_child(piece)
			pop_in(piece, 0.3 + 0.05 * k)
			_pieces.append(piece)
			k += 1
	_left = _pieces.size()


func _on_press(pos: Vector2) -> void:
	for i in range(_pieces.size() - 1, -1, -1):
		var p: Node2D = _pieces[i]
		if p.has_meta("done"):
			continue
		var local := (pos - p.position).rotated(-p.rotation)
		if absf(local.x) <= _pw / 2.0 and absf(local.y) <= _ph / 2.0:
			_drag = p
			_drag_off = p.position - pos
			move_child(p, -1)
			p.create_tween().tween_property(p, "scale", Vector2(1.06, 1.06), 0.1)
			Sfx.play("pick")
			return


func _on_drag(pos: Vector2) -> void:
	if _drag:
		_drag.position = pos + _drag_off


func _on_release(_pos: Vector2) -> void:
	if _drag == null:
		return
	var p := _drag
	_drag = null
	var home: Vector2 = p.get_meta("home")
	if p.position.distance_to(home) < minf(_pw, _ph) * 0.45:
		p.set_meta("done", true)
		move_child(p, _base_index)  # pod voľné dieliky
		var t := p.create_tween().set_parallel()
		t.tween_property(p, "position", home, 0.12)
		t.tween_property(p, "rotation", 0.0, 0.12)
		t.tween_property(p, "scale", Vector2.ONE, 0.12)
		p.get_child(0).visible = false  # tieň netreba
		Sfx.play("snap")
		burst(home)
		_left -= 1
		if _left <= 0:
			busy = true
			await wait(0.6)
			if is_inside_tree():
				finish()
	else:
		p.create_tween().tween_property(p, "scale", Vector2.ONE, 0.15)


func auto_solve() -> void:
	for p in _pieces.duplicate():
		if done or not is_inside_tree():
			return
		if p.has_meta("done"):
			continue
		_on_press(p.position)
		_drag = p  # pri prekryve mohol byť chytený iný dielik
		_drag_off = Vector2.ZERO
		_on_drag(p.get_meta("home"))
		_on_release(p.get_meta("home"))
		await wait(0.25)


func hint_node() -> Node2D:
	for p in _pieces:
		if not p.has_meta("done"):
			return p
	return null
