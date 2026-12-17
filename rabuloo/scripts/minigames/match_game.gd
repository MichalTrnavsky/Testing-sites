extends MiniGame
## Ťahanie na správne miesto.
## mode: "color" | "shape" | "colorshape" | "shadow" | "sort_color" | "sort_category"
## n: počet dvojíc (pri triedení počet košíkov), per_group: predmetov na košík

const SHAPES := ["circle", "square", "triangle", "star", "heart"]

var _items: Array = []
var _targets: Array = []
var _drag: Node2D = null
var _drag_off := Vector2.ZERO
var _left := 0


func start() -> void:
	var mode: String = params.get("mode", "color")
	if mode.begins_with("sort"):
		_start_sort(mode)
	else:
		_start_match(mode)


func _start_match(mode: String) -> void:
	var n: int = params.get("n", 3)
	var r := minf(85.0, area.size.x / n * 0.34)
	var pairs := []  # [key, item, target]
	match mode:
		"color":
			for c in Palette.shuffled(n):
				pairs.append([c, _blob("circle", Palette.c(c), r), _hole("circle", Palette.c(c), r)])
		"shape":
			var shapes := SHAPES.duplicate()
			shapes.shuffle()
			var multi: bool = params.get("multicolor", false)
			var cols := Palette.shuffled()
			for i in n:
				var col := Palette.c(cols[i % cols.size()] if multi else cols[0])
				pairs.append([shapes[i], _blob(shapes[i], col, r), _hole(shapes[i], Palette.HOLE, r)])
		"colorshape":
			var shapes := SHAPES.duplicate()
			shapes.shuffle()
			var combos := []
			for c in Palette.shuffled(2):
				for s in shapes.slice(0, ceili(n / 2.0)):
					combos.append([s, c])
			combos.shuffle()
			for cs in combos.slice(0, n):
				var col := Palette.c(cs[1])
				pairs.append([cs[0] + cs[1], _blob(cs[0], col, r), _hole(cs[0], col, r)])
		"shadow":
			var objs := ClayObjects.all()
			objs.shuffle()
			var s := r / 62.0 * 1.05
			for i in n:
				pairs.append([objs[i], ClayObjects.make(objs[i], s), ClayObjects.silhouette(objs[i], s)])

	var tpos := row_positions(n, area.position.y + area.size.y * 0.3)
	var ipos := row_positions(n, area.position.y + area.size.y * 0.8)
	tpos.shuffle()
	ipos.shuffle()
	for i in pairs.size():
		var t: Node2D = pairs[i][2]
		t.set_meta("key", pairs[i][0])
		t.set_meta("cap", 1)
		t.set_meta("slots", [Vector2.ZERO])
		t.position = tpos[i]
		add_child(t)
		_targets.append(t)
	for i in pairs.size():
		var it: Node2D = pairs[i][1]
		it.set_meta("key", pairs[i][0])
		it.position = ipos[i]
		it.set_meta("home", ipos[i])
		add_child(it)
		_items.append(it)
		pop_in(it, 0.08 * i)
	_left = _items.size()


func _start_sort(mode: String) -> void:
	var groups: Array = []
	var icons: Array = []
	var per: int = params.get("per_group", 3)
	var item_defs := []  # [group, node]
	var s := 0.85
	if mode == "sort_color":
		var cols := Palette.shuffled(params.get("n", 2))
		for c in cols:
			groups.append(c)
			icons.append(_blob("circle", Palette.c(c), 26))
			for i in per:
				var obj: String = ClayObjects.TINTABLE.pick_random()
				item_defs.append([c, ClayObjects.make(obj, s, Palette.c(c))])
	else:
		groups = params.get("groups", ["food", "animals"])
		for g in groups:
			var pool: Array = ClayObjects.GROUPS[g].duplicate()
			pool.shuffle()
			var icon := ClayObjects.make(pool[0], 0.42)
			icon.modulate = Color(1, 1, 1, 0.75)
			icons.append(icon)
			for i in per:
				item_defs.append([g, ClayObjects.make(pool[(i + 1) % pool.size()], s)])

	var gn := groups.size()
	var bw := area.size.x / gn * 0.88
	var bh := 270.0
	var bpos := row_positions(gn, area.position.y + area.size.y * 0.28)
	for i in gn:
		var basket := ClayShape.new()
		basket.kind = "rounded_rect"
		basket.hole = true
		basket.color = Palette.c(groups[i]) if mode == "sort_color" else Palette.HOLE
		basket.size = Vector2(bw, bh) / 2.0
		basket.corner = 40
		basket.position = bpos[i]
		basket.set_meta("key", groups[i])
		basket.set_meta("cap", per)
		basket.set_meta("hit_r", maxf(bw, bh) * 0.5)
		var slots := []
		for k in per:
			var cols := mini(per, 3)
			var rows := ceili(per / 3.0)
			var cx := (k % cols - (cols - 1) / 2.0) * minf(bw / cols, 130.0)
			var cy := (floori(k / 3.0) - (rows - 1) / 2.0) * 95.0 + 25.0
			slots.append(Vector2(cx, cy))
		basket.set_meta("slots", slots)
		add_child(basket)
		var icon: Node2D = icons[i]
		icon.position = bpos[i] + Vector2(0, -bh / 2.0 - 10)
		add_child(icon)
		_targets.append(basket)

	item_defs.shuffle()
	var total := item_defs.size()
	var per_row := ceili(total / 2.0) if total > 6 else total
	var rows := ceili(float(total) / per_row)
	for i in total:
		var row := i / per_row
		var in_row := mini(per_row, total - row * per_row)
		var y := area.position.y + area.size.y * (0.7 if rows > 1 else 0.8) + row * 150.0
		var pos: Vector2 = row_positions(in_row, y)[i % per_row]
		var it: Node2D = item_defs[i][1]
		it.set_meta("key", item_defs[i][0])
		it.position = pos
		it.set_meta("home", pos)
		add_child(it)
		_items.append(it)
		pop_in(it, 0.05 * i)
	_left = total


func _blob(kind: String, col: Color, r: float) -> ClayShape:
	var b := ClayShape.new()
	b.kind = kind
	b.color = col
	b.radius = r
	b.set_meta("hit_r", r * 1.1)
	return b


func _hole(kind: String, col: Color, r: float) -> ClayShape:
	var h := _blob(kind, col, r)
	h.hole = true
	return h


func _on_press(pos: Vector2) -> void:
	for i in range(_items.size() - 1, -1, -1):
		var it: Node2D = _items[i]
		if it.has_meta("done"):
			continue
		if hit(it, pos, 1.15):
			_drag = it
			_drag_off = it.position - pos
			move_child(it, -1)
			it.create_tween().tween_property(it, "scale", Vector2(1.15, 1.15), 0.12)
			Sfx.play("pick")
			return


func _on_drag(pos: Vector2) -> void:
	if _drag:
		_drag.position = pos + _drag_off


func _on_release(_pos: Vector2) -> void:
	if _drag == null:
		return
	var it := _drag
	_drag = null
	var best: Node2D = null
	var best_d := INF
	for t in _targets:
		var d: float = t.position.distance_to(it.position)
		if d < t.get_meta("hit_r", 80.0) * 1.3 and d < best_d:
			best = t
			best_d = d
	if best and best.get_meta("key") == it.get_meta("key") and best.get_meta("cap") > 0:
		_place(it, best)
	else:
		var tw := it.create_tween().set_parallel()
		tw.tween_property(it, "position", it.get_meta("home"), 0.35).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(it, "scale", Vector2.ONE, 0.2)
		if best:
			wrong.emit("")


func _place(it: Node2D, target: Node2D) -> void:
	it.set_meta("done", true)
	var slots: Array = target.get_meta("slots")
	var idx: int = slots.size() - int(target.get_meta("cap"))
	target.set_meta("cap", target.get_meta("cap") - 1)
	var dest: Vector2 = target.position + slots[idx]
	var tw := it.create_tween()
	tw.tween_property(it, "position", dest, 0.15)
	tw.tween_property(it, "scale", Vector2(1.2, 0.8), 0.08)
	tw.tween_property(it, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	Sfx.play("snap")
	burst(dest)
	_left -= 1
	if _left <= 0:
		busy = true
		await wait(0.6)
		if is_inside_tree():
			finish()
	else:
		correct.emit("")


func auto_solve() -> void:
	for it in _items.duplicate():
		if not is_inside_tree() or done:
			return
		if it.has_meta("done"):
			continue
		for t in _targets:
			if t.get_meta("key") == it.get_meta("key") and t.get_meta("cap") > 0:
				_on_press(it.position)
				if _drag:
					_on_drag(t.position - _drag_off)
					_on_release(t.position)
				break
		await wait(0.3)


func hint_node() -> Node2D:
	for it in _items:
		if not it.has_meta("done"):
			return it
	return null
