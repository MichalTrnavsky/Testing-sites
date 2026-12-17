extends MiniGame
## Omaľovánka: vyber farbu z palety a ťukaj na časti obrázka. picture: názov predmetu

const BLANK := Color("#e9e1d4")
const PALETTE := ["red", "orange", "yellow", "green", "blue", "purple", "pink"]

var _parts: Array = []
var _painted := {}
var _swatches: Array = []
var _current := "red"


func intro_key() -> String:
	return "coloring"


func start() -> void:
	var pic := ClayObjects.make(params.get("picture", "flower"), minf(area.size.y / 140.0 * 0.62, 3.6))
	pic.position = Vector2(area.position.x + area.size.x * 0.42, area.position.y + area.size.y * 0.47)
	add_child(pic)
	pop_in(pic)
	_parts = ClayObjects.paintable_parts(pic)
	for p in _parts:
		p.color = BLANK
	var x := area.end.x - 70
	for i in PALETTE.size():
		var sw := ClayShape.new()
		sw.kind = "circle"
		sw.radius = 44
		sw.color = Palette.c(PALETTE[i])
		sw.position = Vector2(x, area.position.y + 40 + i * (area.size.y - 150) / (PALETTE.size() - 1))
		sw.set_meta("name", PALETTE[i])
		sw.set_meta("hit_r", 52.0)
		add_child(sw)
		_swatches.append(sw)
	_select("red")


func _select(c: String) -> void:
	if c != _current:
		Sfx.play("pick")
	_current = c
	for sw in _swatches:
		var on: bool = sw.get_meta("name") == c
		sw.create_tween().tween_property(sw, "scale", Vector2(1.3, 1.3) if on else Vector2.ONE, 0.15)
		sw.position.x = area.end.x - (95 if on else 70)


func _on_press(pos: Vector2) -> void:
	for sw in _swatches:
		if hit(sw, pos):
			_select(sw.get_meta("name"))
			return
	var p := _topmost(to_global(pos))
	if p == null:
		return
	p.color = Palette.c(_current)
	Sfx.play("splat")
	burst(pos, Palette.c(_current), 6)
	squish(p)
	_painted[p] = true
	if _painted.size() >= _parts.size() and not done:
		busy = true
		say.emit("coloring_done")
		await wait(1.2)
		if is_inside_tree():
			finish()


func _topmost(gp: Vector2) -> ClayShape:
	for i in range(_parts.size() - 1, -1, -1):
		if _parts[i].contains_global(gp):
			return _parts[i]
	return null


func auto_solve() -> void:
	var i := 0
	for p in _parts.duplicate():
		if done or not is_inside_tree():
			return
		# nájdi bod, kde je táto časť navrchu
		var hs: Vector2 = p.half_size() * p.global_scale
		var spot: Vector2 = p.global_position
		for k in 40:
			var cand: Vector2 = p.global_position + Vector2(randf_range(-1, 1) * hs.x, randf_range(-1, 1) * hs.y) * 0.8
			if _topmost(cand) == p:
				spot = cand
				break
		tap(_swatches[i % _swatches.size()].position)
		tap(to_local(spot))
		i += 1
		await wait(0.12)
