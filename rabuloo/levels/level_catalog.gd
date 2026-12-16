class_name LevelCatalog
extends RefCounted
## Kategórie (minihry) a ich úrovne. Každá kategória má 5 úrovní so stúpajúcou obtiažnosťou.
## Prvé FREE_PER_CATEGORY úrovne v každej kategórii sú zadarmo, ostatné odomkne nákup.
## Obsah úrovní sa pri každom hraní náhodne obmieňa (farby, predmety, počty).

const FREE_PER_CATEGORY := 2

const CATEGORIES := [
	{"id": "farby", "title": "Farby", "icon": "ball", "game": "match", "color": "#e8574a",
		"levels": [
			{"mode": "color", "n": 3, "intro": "match_color"},
			{"mode": "color", "n": 4, "intro": "match_color"},
			{"mode": "color", "n": 5, "intro": "match_color"},
			{"mode": "color", "n": 6, "intro": "match_color"},
			{"mode": "colorshape", "n": 4, "intro": "match_colorshape"},
		]},
	{"id": "tvary", "title": "Tvary", "icon": "star", "game": "match", "color": "#4a8be8",
		"levels": [
			{"mode": "shape", "n": 3, "intro": "match_shape"},
			{"mode": "shape", "n": 4, "intro": "match_shape"},
			{"mode": "shape", "n": 5, "intro": "match_shape"},
			{"mode": "shape", "n": 5, "multicolor": true, "intro": "match_shape"},
			{"mode": "colorshape", "n": 6, "intro": "match_colorshape"},
		]},
	{"id": "tiene", "title": "Tiene", "icon": "fish", "game": "match", "color": "#8a7a6a",
		"levels": [
			{"mode": "shadow", "n": 2, "intro": "match_shadow"},
			{"mode": "shadow", "n": 3, "intro": "match_shadow"},
			{"mode": "shadow", "n": 4, "intro": "match_shadow"},
			{"mode": "shadow", "n": 5, "intro": "match_shadow"},
			{"mode": "shadow", "n": 6, "intro": "match_shadow"},
		]},
	{"id": "triedenie", "title": "Triedenie", "icon": "apple", "game": "match", "color": "#6cc070",
		"levels": [
			{"mode": "sort_color", "n": 2, "per_group": 2, "intro": "sort_color"},
			{"mode": "sort_category", "groups": ["food", "animals"], "per_group": 2, "intro": "sort_category"},
			{"mode": "sort_color", "n": 3, "per_group": 2, "intro": "sort_color"},
			{"mode": "sort_category", "groups": ["food", "toys"], "per_group": 3, "intro": "sort_category"},
			{"mode": "sort_category", "groups": ["food", "animals", "toys"], "per_group": 2, "intro": "sort_category"},
		]},
	{"id": "pocitanie", "title": "Počítanie", "icon": "cherry", "game": "count", "color": "#f59a42",
		"levels": [
			{"min": 1, "max": 3, "rounds": 3, "intro": "count"},
			{"min": 1, "max": 4, "rounds": 3, "intro": "count"},
			{"min": 2, "max": 5, "rounds": 3, "intro": "count"},
			{"min": 3, "max": 7, "rounds": 3, "intro": "count"},
			{"min": 5, "max": 10, "rounds": 3, "intro": "count"},
		]},
	{"id": "pexeso", "title": "Pexeso", "icon": "frog", "game": "memory", "color": "#b07ae0",
		"levels": [
			{"pairs": 2, "intro": "memory"},
			{"pairs": 3, "intro": "memory"},
			{"pairs": 4, "intro": "memory"},
			{"pairs": 5, "intro": "memory"},
			{"pairs": 6, "intro": "memory"},
		]},
	{"id": "velkosti", "title": "Veľké a malé", "icon": "mushroom", "game": "size", "color": "#d98b6f",
		"levels": [
			{"mode": "big", "n": 3, "rounds": 3},
			{"mode": "small", "n": 3, "rounds": 3},
			{"mode": "big", "n": 4, "rounds": 3},
			{"mode": "order", "n": 3, "rounds": 2},
			{"mode": "order", "n": 4, "rounds": 2},
		]},
	{"id": "nepatri", "title": "Čo nepatrí?", "icon": "snail", "game": "odd", "color": "#5aa8a0",
		"levels": [
			{"mode": "object", "n": 3, "rounds": 3, "intro": "odd"},
			{"mode": "object", "n": 4, "rounds": 3, "intro": "odd"},
			{"mode": "color", "n": 3, "rounds": 3, "intro": "odd"},
			{"mode": "color", "n": 4, "rounds": 3, "intro": "odd"},
			{"mode": "mixed", "n": 5, "rounds": 4, "intro": "odd"},
		]},
	{"id": "vzory", "title": "Vzory", "icon": "butterfly", "game": "pattern", "color": "#f08bb4",
		"levels": [
			{"pattern": "AB", "kind": "color", "rounds": 3, "intro": "pattern"},
			{"pattern": "AB", "kind": "object", "rounds": 3, "intro": "pattern"},
			{"pattern": "AAB", "kind": "color", "rounds": 3, "intro": "pattern"},
			{"pattern": "ABB", "kind": "object", "rounds": 3, "intro": "pattern"},
			{"pattern": "ABC", "kind": "object", "rounds": 3, "intro": "pattern"},
		]},
	{"id": "bludisko", "title": "Bludisko", "icon": "ladybug", "game": "maze", "color": "#7fb069",
		"levels": [
			{"cols": 3, "rows": 2, "intro": "maze"},
			{"cols": 4, "rows": 3, "intro": "maze"},
			{"cols": 5, "rows": 3, "intro": "maze"},
			{"cols": 6, "rows": 4, "intro": "maze"},
			{"cols": 7, "rows": 5, "intro": "maze"},
		]},
	{"id": "puzzle", "title": "Puzzle", "icon": "pig", "game": "puzzle", "color": "#e8a03a",
		"levels": [
			{"cols": 2, "rows": 1, "intro": "puzzle"},
			{"cols": 3, "rows": 1, "intro": "puzzle"},
			{"cols": 2, "rows": 2, "intro": "puzzle"},
			{"cols": 3, "rows": 2, "intro": "puzzle"},
			{"cols": 3, "rows": 3, "intro": "puzzle"},
		]},
	{"id": "pismenka", "title": "Písmenká", "icon": "letter_A", "game": "letters", "color": "#5b8bd9",
		"levels": [
			{"mode": "same", "choices": 3, "rounds": 4},
			{"mode": "same", "choices": 4, "tricky": true, "rounds": 4},
			{"mode": "case", "choices": 3, "rounds": 4},
			{"mode": "say", "choices": 3, "rounds": 4},
			{"mode": "first", "choices": 3, "rounds": 4},
		]},
	{"id": "baloniky", "title": "Balóniky", "icon": "balloon", "game": "balloons", "color": "#4a8be8",
		"levels": [
			{"target": 3, "speed": 110.0, "colors": 2, "interval": 1.3},
			{"target": 5, "speed": 130.0, "colors": 3, "interval": 1.1},
			{"target": 6, "speed": 160.0, "colors": 3, "interval": 1.0},
			{"target": 8, "speed": 190.0, "colors": 4, "interval": 0.9},
			{"target": 10, "speed": 220.0, "colors": 5, "interval": 0.8},
		]},
	{"id": "omalovanky", "title": "Omaľovánky", "icon": "flower", "game": "coloring", "color": "#f5c542",
		"levels": [
			{"picture": "flower"},
			{"picture": "fish"},
			{"picture": "ladybug"},
			{"picture": "car"},
			{"picture": "butterfly"},
		]},
	{"id": "zvieratka", "title": "Zvieratká", "icon": "bear", "game": "coloring", "color": "#c98a5a",
		"levels": [
			{"picture": "cat"},
			{"picture": "bear"},
			{"picture": "pig"},
			{"picture": "frog"},
			{"picture": "rabbit"},
		]},
]

## Nálepky: každá úroveň má svoju nálepku do albumu.
const STICKER_BG := ["#fff3df", "#e2f0fb", "#fde8ef", "#e6f4dc"]

static var _levels: Array = []


static func _ensure() -> void:
	if not _levels.is_empty():
		return
	for ci in CATEGORIES.size():
		var cat: Dictionary = CATEGORIES[ci]
		var lv: Array = cat["levels"]
		for i in lv.size():
			var d: Dictionary = lv[i].duplicate()
			d["id"] = "%s_%d" % [cat["id"], i + 1]
			d["category"] = ci
			d["number"] = i + 1
			d["game"] = cat["game"]
			d["free"] = i < FREE_PER_CATEGORY
			_levels.append(d)


static func count() -> int:
	_ensure()
	return _levels.size()


static func get_level(index: int) -> Dictionary:
	_ensure()
	return _levels[clampi(index, 0, _levels.size() - 1)]


## Indexy úrovní v kategórii.
static func in_category(ci: int) -> Array:
	_ensure()
	var out := []
	for i in _levels.size():
		if _levels[i]["category"] == ci:
			out.append(i)
	return out


static func sticker(index: int) -> Dictionary:
	var objs: Array = ClayObjects.all() + ["house"]
	var n := objs.size()
	var obj: String = objs[(index * 7) % n]
	var round_i := index / n
	var tint: Variant = null
	if round_i > 0 and obj in ClayObjects.TINTABLE:
		tint = Palette.c(Palette.names()[(index + round_i) % Palette.names().size()])
	return {"obj": obj, "tint": tint, "bg": STICKER_BG[round_i % STICKER_BG.size()]}


## Plastelínová nálepka: biely okraj, farebný podklad, predmet.
static func make_sticker(index: int, r := 80.0) -> Node2D:
	var d := sticker(index)
	var root := Node2D.new()
	var rim := ClayShape.new()
	rim.kind = "circle"
	rim.radius = r
	rim.color = Color("#fffdf8")
	rim.wobble = 0.3
	root.add_child(rim)
	var inner := ClayShape.new()
	inner.kind = "circle"
	inner.radius = r * 0.84
	inner.color = Color(d["bg"])
	inner.wobble = 0.3
	inner.shadow_strength = 0.0
	root.add_child(inner)
	root.add_child(ClayObjects.make(d["obj"], r / 85.0, d["tint"]))
	return root


static func paid_count() -> int:
	_ensure()
	return _levels.filter(func(l): return not l["free"]).size()
