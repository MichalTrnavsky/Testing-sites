class_name ClayObjects
extends RefCounted
## Knižnica plastelínových predmetov poskladaných z ClayShape kúskov.
## Predmet má veľkosť cca 120 × 120 px pri s = 1.0.
## Kúsky s meta "main" majú hlavnú farbu (dá sa zmeniť cez tint),
## kúsky s meta "fixed" sa pri vyfarbovaní nemenia (oči a pod.).

const FOOD := ["apple", "pear", "cherry", "carrot", "mushroom"]
const ANIMALS := ["fish", "ladybug", "butterfly", "snail"]
const TOYS := ["ball", "balloon", "car"]
const NATURE := ["sun", "tree", "flower", "cloud"]
const GROUPS := {"food": FOOD, "animals": ANIMALS, "toys": TOYS, "nature": NATURE}
## Predmety, ktorým sa dá zmeniť hlavná farba.
const TINTABLE := ["ball", "balloon", "car", "flower", "fish"]

const DARK := Color("#3a2a22")
const WHITE := Color("#fbf7f0")
const LEAF := Color("#5aa84f")
const WOOD := Color("#8a5a3b")


static func all() -> Array:
	return FOOD + ANIMALS + TOYS + NATURE


static func make(name: String, s := 1.0, tint: Variant = null) -> Node2D:
	var root := Node2D.new()
	root.name = name.capitalize()
	root.set_meta("obj", name)
	root.set_meta("s", s)
	root.set_meta("hit_r", 62.0 * s)
	_build(name, root)
	if tint != null:
		for p in root.get_children():
			if p.has_meta("main"):
				p.color = tint
	return root


## Tmavý obrys predmetu (tieň) – cieľové miesto v hre "Tiene".
static func silhouette(name: String, s := 1.0) -> CanvasGroup:
	var cg := CanvasGroup.new()
	var obj := make(name, s)
	for p in obj.get_children():
		p.color = Color("#5a4636")
		p.shadow_strength = 0.0
	cg.add_child(obj)
	cg.self_modulate = Color(1, 1, 1, 0.38)
	cg.set_meta("obj", name)
	cg.set_meta("hit_r", 62.0 * s)
	return cg


static func group_of(name: String) -> String:
	for g in GROUPS:
		if name in GROUPS[g]:
			return g
	return ""


## Farebné kúsky predmetu (na vyfarbovanie).
static func paintable_parts(obj: Node2D) -> Array:
	return obj.get_children().filter(func(p): return not p.has_meta("fixed"))


static func _p(root: Node2D, kind: String, color: Color, pos: Vector2, r: float,
		sz := Vector2.ZERO, rot := 0.0, flags := "") -> ClayShape:
	var s: float = root.get_meta("s")
	var c := ClayShape.new()
	c.kind = kind
	c.color = color
	c.radius = r * s
	c.size = sz * s
	c.position = pos * s
	c.rotation = rot
	if "main" in flags:
		c.set_meta("main", true)
	if "fixed" in flags:
		c.set_meta("fixed", true)
	if r * s < 12.0 and sz == Vector2.ZERO:
		c.wobble = 0.4
	root.add_child(c)
	return c


static func _build(name: String, r: Node2D) -> void:
	match name:
		"apple":
			_p(r, "rounded_rect", WOOD, Vector2(0, -50), 0, Vector2(5, 13), 0.15)
			_p(r, "circle", Color("#e8574a"), Vector2(0, 6), 52, Vector2.ZERO, 0, "main")
			_p(r, "ellipse", LEAF, Vector2(18, -50), 0, Vector2(17, 8), -0.5)
		"pear":
			_p(r, "rounded_rect", WOOD, Vector2(0, -54), 0, Vector2(4, 12), 0.2)
			_p(r, "ellipse", Color("#c9d45a"), Vector2(0, -22), 0, Vector2(27, 30), 0, "main")
			_p(r, "ellipse", Color("#c9d45a"), Vector2(0, 18), 0, Vector2(42, 42), 0, "main")
			_p(r, "ellipse", LEAF, Vector2(15, -54), 0, Vector2(14, 7), -0.5)
		"cherry":
			_p(r, "rounded_rect", Color("#4f8a3c"), Vector2(-12, -12), 0, Vector2(3, 30), 0.45)
			_p(r, "rounded_rect", Color("#4f8a3c"), Vector2(12, -12), 0, Vector2(3, 30), -0.45)
			_p(r, "ellipse", LEAF, Vector2(12, -44), 0, Vector2(15, 7), -0.3)
			_p(r, "circle", Color("#d9344a"), Vector2(-22, 26), 24, Vector2.ZERO, 0, "main")
			_p(r, "circle", Color("#d9344a"), Vector2(22, 28), 24, Vector2.ZERO, 0, "main")
		"carrot":
			_p(r, "ellipse", LEAF, Vector2(-11, -44), 0, Vector2(7, 20), -0.45)
			_p(r, "ellipse", LEAF, Vector2(11, -44), 0, Vector2(7, 20), 0.45)
			_p(r, "ellipse", LEAF, Vector2(0, -48), 0, Vector2(7, 20))
			_p(r, "triangle", Color("#f28a2e"), Vector2(0, 10), 50, Vector2.ZERO, PI, "main")
		"mushroom":
			_p(r, "rounded_rect", Color("#f3e3c3"), Vector2(0, 26), 0, Vector2(18, 26))
			_p(r, "ellipse", Color("#e8574a"), Vector2(0, -10), 0, Vector2(58, 34), 0, "main")
			for d in [Vector2(-28, -16), Vector2(4, -28), Vector2(30, -10)]:
				_p(r, "circle", WHITE, d, 7)
		"fish":
			_p(r, "triangle", Color("#e8803a"), Vector2(-44, 0), 26, Vector2.ZERO, PI / 2)
			_p(r, "ellipse", Color("#f59a42"), Vector2(8, 0), 0, Vector2(46, 32), 0, "main")
			_p(r, "ellipse", Color("#e8803a"), Vector2(2, -28), 0, Vector2(15, 8), -0.25)
			_p(r, "circle", WHITE, Vector2(30, -8), 9, Vector2.ZERO, 0, "fixed")
			_p(r, "circle", DARK, Vector2(32, -8), 4.5, Vector2.ZERO, 0, "fixed")
		"ladybug":
			_p(r, "circle", DARK, Vector2(0, -40), 20)
			_p(r, "circle", Color("#e8473a"), Vector2(0, 8), 46, Vector2.ZERO, 0, "main")
			_p(r, "rounded_rect", DARK, Vector2(0, 10), 0, Vector2(2.5, 42))
			for d in [Vector2(-21, -6), Vector2(21, -6), Vector2(-21, 26), Vector2(21, 26)]:
				_p(r, "circle", DARK, d, 8)
			_p(r, "circle", WHITE, Vector2(-8, -46), 5, Vector2.ZERO, 0, "fixed")
			_p(r, "circle", WHITE, Vector2(8, -46), 5, Vector2.ZERO, 0, "fixed")
		"butterfly":
			_p(r, "rounded_rect", DARK, Vector2(-9, -42), 0, Vector2(2, 15), -0.45, "fixed")
			_p(r, "rounded_rect", DARK, Vector2(9, -42), 0, Vector2(2, 15), 0.45, "fixed")
			_p(r, "ellipse", Color("#b07ae0"), Vector2(-28, -14), 0, Vector2(30, 23), -0.5, "main")
			_p(r, "ellipse", Color("#b07ae0"), Vector2(28, -14), 0, Vector2(30, 23), 0.5, "main")
			_p(r, "ellipse", Color("#f08bb4"), Vector2(-22, 22), 0, Vector2(21, 17), 0.5)
			_p(r, "ellipse", Color("#f08bb4"), Vector2(22, 22), 0, Vector2(21, 17), -0.5)
			_p(r, "ellipse", DARK, Vector2(0, 0), 0, Vector2(8, 36))
		"snail":
			_p(r, "rounded_rect", Color("#d9c27a"), Vector2(-4, 38), 0, Vector2(54, 12))
			_p(r, "circle", Color("#d9c27a"), Vector2(-46, 24), 15)
			_p(r, "circle", DARK, Vector2(-50, 20), 4, Vector2.ZERO, 0, "fixed")
			_p(r, "circle", Color("#c9844a"), Vector2(8, 0), 37, Vector2.ZERO, 0, "main")
			_p(r, "circle", Color("#a96a38"), Vector2(12, 3), 22)
			_p(r, "circle", Color("#c9844a"), Vector2(14, 5), 9)
		"ball":
			_p(r, "circle", Color("#4a8be8"), Vector2.ZERO, 50, Vector2.ZERO, 0, "main")
			_p(r, "ellipse", WHITE, Vector2(0, 0), 0, Vector2(48, 10))
		"balloon":
			_p(r, "rounded_rect", Color("#9a8f80"), Vector2(0, 66), 0, Vector2(1.6, 20), 0, "fixed")
			_p(r, "triangle", Color("#e8574a"), Vector2(0, 45), 9, Vector2.ZERO, 0, "main")
			_p(r, "ellipse", Color("#e8574a"), Vector2(0, -6), 0, Vector2(40, 50), 0, "main")
		"car":
			_p(r, "rounded_rect", Color("#e8574a"), Vector2(-6, -16), 0, Vector2(32, 20), 0, "main")
			_p(r, "rounded_rect", Color("#e8574a"), Vector2(0, 10), 0, Vector2(58, 20), 0, "main")
			_p(r, "rounded_rect", Color("#bfe3f5"), Vector2(-6, -17), 0, Vector2(22, 11))
			for x in [-32, 32]:
				_p(r, "circle", DARK, Vector2(x, 32), 14)
				_p(r, "circle", Color("#b8b0a6"), Vector2(x, 32), 5, Vector2.ZERO, 0, "fixed")
		"sun":
			for i in 8:
				var a := i * TAU / 8
				_p(r, "triangle", Color("#f5a742"), Vector2(cos(a), sin(a)) * 50, 13, Vector2.ZERO, a + PI / 2)
			_p(r, "circle", Color("#f5c542"), Vector2.ZERO, 38, Vector2.ZERO, 0, "main")
			_p(r, "circle", DARK, Vector2(-12, -6), 4, Vector2.ZERO, 0, "fixed")
			_p(r, "circle", DARK, Vector2(12, -6), 4, Vector2.ZERO, 0, "fixed")
			_p(r, "ellipse", Color("#f08b6b"), Vector2(0, 12), 0, Vector2(10, 5), 0, "fixed")
		"tree":
			_p(r, "rounded_rect", WOOD, Vector2(0, 32), 0, Vector2(12, 26))
			_p(r, "circle", Color("#5fb35a"), Vector2(-22, -2), 28, Vector2.ZERO, 0, "main")
			_p(r, "circle", Color("#5fb35a"), Vector2(22, -2), 28, Vector2.ZERO, 0, "main")
			_p(r, "circle", Color("#6cc070"), Vector2(0, -26), 32, Vector2.ZERO, 0, "main")
		"flower":
			_p(r, "rounded_rect", LEAF, Vector2(0, 30), 0, Vector2(4, 30))
			_p(r, "ellipse", LEAF, Vector2(13, 36), 0, Vector2(14, 7), -0.5)
			for i in 5:
				var a := -PI / 2 + i * TAU / 5
				_p(r, "ellipse", Color("#f08bb4"), Vector2(0, -14) + Vector2(cos(a), sin(a)) * 22, 0,
					Vector2(13, 19), a + PI / 2, "main")
			_p(r, "circle", Color("#f5c542"), Vector2(0, -14), 13)
		"cloud":
			var c := Color("#eef4fb")
			_p(r, "rounded_rect", c, Vector2(2, 16), 0, Vector2(50, 16), 0, "main")
			_p(r, "circle", c, Vector2(-26, 6), 24, Vector2.ZERO, 0, "main")
			_p(r, "circle", c, Vector2(4, -6), 32, Vector2.ZERO, 0, "main")
			_p(r, "circle", c, Vector2(30, 8), 22, Vector2.ZERO, 0, "main")
		"house":
			_p(r, "rounded_rect", Color("#f3e3c3"), Vector2(0, 18), 0, Vector2(42, 34), 0, "main")
			_p(r, "triangle", Color("#d9634e"), Vector2(0, -28), 50)
			_p(r, "rounded_rect", WOOD, Vector2(14, 36), 0, Vector2(10, 16))
			_p(r, "rounded_rect", Color("#bfe3f5"), Vector2(-16, 14), 0, Vector2(10, 10))
		_:
			_p(r, "circle", Color("#e8574a"), Vector2.ZERO, 50, Vector2.ZERO, 0, "main")
