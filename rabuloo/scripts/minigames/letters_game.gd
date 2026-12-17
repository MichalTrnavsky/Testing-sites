extends MiniGame
## Písmenká. mode:
##  "same"  – nájdi rovnaké písmenko
##  "case"  – nájdi malé písmenko k veľkému
##  "say"   – nájdi písmenko, ktoré povie Sova
##  "first" – na aké písmenko začína slovo (obrázok)
## choices: počet možností, rounds

## Písmenká, ktoré sa deťom pletú – pri ťažších úrovniach sa ponúkajú spolu.
const SIMILAR := {"E": ["F", "B"], "F": ["E", "P"], "O": ["C", "D"], "C": ["O", "D"], "M": ["N", "V"],
	"N": ["M", "H"], "P": ["R", "B"], "R": ["P", "B"], "B": ["P", "D"], "D": ["O", "B"], "U": ["V", "O"],
	"V": ["U", "N"], "I": ["J", "T"], "J": ["I", "U"], "T": ["I", "F"], "H": ["N", "K"], "K": ["H", "R"]}
const COLORS := ["#e8574a", "#4a8be8", "#6cc070", "#b07ae0", "#f59a42"]

var _answer := ""
var _tiles: Array = []


func intro_key() -> String:
	match params.get("mode", "same"):
		"same":
			return "letters_same"
		"case":
			return "letters_case"
	return ""  # "say" a "first" zadávajú úlohu v každom kole


func start() -> void:
	_start_round()


func _letter_label(text: String, size: int, col: Color) -> Label:
	var l := make_label(text, size, col)
	l.add_theme_constant_override("outline_size", 14)
	l.add_theme_color_override("font_shadow_color", Color(0.3, 0.15, 0.05, 0.3))
	l.add_theme_constant_override("shadow_offset_y", 6)
	return l


func _start_round() -> void:
	_tiles.clear()
	var mode: String = params.get("mode", "same")
	var n: int = params.get("choices", 3)
	var top_y := area.position.y + area.size.y * 0.3
	var col := Color(COLORS.pick_random())

	if mode == "first":
		# len slová, pre ktoré má jazyk repliku "first_<predmet>" (bez dvojhlások ako ch, sz...)
		var cands := (ClayObjects.all() + ["house"]).filter(func(k): return Lang.has("first_" + k))
		var obj: String = cands.pick_random()
		_answer = Lang.t("obj_" + obj)[0].to_upper()
		var o := ClayObjects.make(obj, 1.5)
		o.position = Vector2(area.get_center().x, top_y)
		keep(o)
		pop_in(o)
		say.emit("first_" + obj)
	else:
		_answer = Lang.letters().pick_random()
		if mode == "say":
			var hint := ClayShape.new()  # "ucho" – Sova hovorí; na obrazovke len otáznik
			hint.kind = "circle"
			hint.hole = true
			hint.color = Palette.HOLE
			hint.radius = 90
			hint.position = Vector2(area.get_center().x, top_y)
			keep(hint)
			var q := _letter_label("?", 120, Palette.BROWN)
			hint.add_child(q)
			say.emit("letter_" + _answer)
		else:
			var t := make_tile(220, 220)
			t.position = Vector2(area.get_center().x, top_y)
			t.add_child(_letter_label(_answer, 150, col))
			keep(t)
			pop_in(t)

	# možnosti
	var opts := [_answer]
	var similar: Array = SIMILAR.get(_answer, []).duplicate()
	similar.shuffle()
	for x in similar:
		if opts.size() < n and params.get("tricky", false) and not x in opts and x in Lang.letters():
			opts.append(x)
	var pool := Lang.letters().duplicate()
	pool.shuffle()
	for x in pool:
		if opts.size() >= n:
			break
		if not x in opts:
			opts.append(x)
	opts.shuffle()
	var pos := row_positions(n, area.position.y + area.size.y * 0.78, 60.0)
	for i in n:
		var t := make_tile(180, 180)
		t.position = pos[i]
		var txt: String = opts[i].to_lower() if mode == "case" else opts[i]
		t.add_child(_letter_label(txt, 120, Color(COLORS[i % COLORS.size()])))
		t.set_meta("value", opts[i])
		keep(t)
		pop_in(t, 0.3 + 0.07 * i)
		_tiles.append(t)


func _on_press(pos: Vector2) -> void:
	for t in _tiles:
		if hit(t, pos):
			if t.get_meta("value") == _answer:
				squish(t)
				bounce(t)
				burst(t.position)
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
