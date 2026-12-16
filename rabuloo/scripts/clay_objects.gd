class_name ClayObjects
extends RefCounted
## Knižnica plastelínových predmetov poskladaných z ClayShape kúskov.
## Predmet má veľkosť cca 120 × 120 px pri s = 1.0.
## Kúsky s meta "main" majú hlavnú farbu (dá sa zmeniť cez tint),
## kúsky s meta "fixed" sa pri vyfarbovaní nemenia (oči a pod.).

const FOOD := ["apple", "pear", "cherry", "carrot", "mushroom", "strawberry", "icecream"]
const ANIMALS := ["fish", "ladybug", "butterfly", "snail", "cat", "bear", "pig", "frog", "duck", "rabbit"]
const TOYS := ["ball", "balloon", "car", "rocket", "boat"]
const NATURE := ["sun", "tree", "flower", "cloud"]
const GROUPS := {"food": FOOD, "animals": ANIMALS, "toys": TOYS, "nature": NATURE}
## Predmety, ktorým sa dá zmeniť hlavná farba.
const TINTABLE := ["ball", "balloon", "car", "flower", "fish"]

## Slovenské názvy predmetov (pre hru s písmenkami).
const NAMES := {
	"apple": "jablko", "pear": "hruška", "cherry": "čerešne", "carrot": "mrkva", "mushroom": "hríb",
	"strawberry": "jahoda", "icecream": "zmrzlina", "fish": "rybka", "ladybug": "lienka",
	"butterfly": "motýľ", "snail": "slimák", "cat": "mačka", "bear": "medveď", "pig": "prasiatko",
	"frog": "žaba", "duck": "kačka", "rabbit": "zajac", "ball": "lopta", "balloon": "balónik",
	"car": "auto", "rocket": "raketa", "boat": "loďka", "sun": "slniečko", "tree": "strom",
	"flower": "kvet", "cloud": "obláčik", "house": "dom",
}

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
		"cat":
			var c := Color("#f59a42")
			_p(r, "triangle", c, Vector2(-30, -38), 22, Vector2.ZERO, -0.35, "main")
			_p(r, "triangle", c, Vector2(30, -38), 22, Vector2.ZERO, 0.35, "main")
			_p(r, "circle", c, Vector2(0, 2), 48, Vector2.ZERO, 0, "main")
			_p(r, "ellipse", WHITE, Vector2(-10, 20), 0, Vector2(13, 10))
			_p(r, "ellipse", WHITE, Vector2(10, 20), 0, Vector2(13, 10))
			_p(r, "ellipse", DARK, Vector2(-17, -6), 0, Vector2(6, 9), 0, "fixed")
			_p(r, "ellipse", DARK, Vector2(17, -6), 0, Vector2(6, 9), 0, "fixed")
			_p(r, "triangle", Color("#f08bb4"), Vector2(0, 11), 6, Vector2.ZERO, PI, "fixed")
			for sx in [-1, 1]:
				for k in 2:
					_p(r, "rounded_rect", DARK, Vector2(sx * 36, 15 + k * 9), 0, Vector2(13, 1.4), sx * (0.12 - k * 0.24), "fixed")
		"bear":
			var b := Color("#9a6440")
			_p(r, "circle", b, Vector2(-34, -34), 16)
			_p(r, "circle", b, Vector2(34, -34), 16)
			_p(r, "circle", Color("#c99a6e"), Vector2(-34, -34), 8)
			_p(r, "circle", Color("#c99a6e"), Vector2(34, -34), 8)
			_p(r, "circle", b, Vector2(0, 2), 47, Vector2.ZERO, 0, "main")
			_p(r, "ellipse", Color("#e2c49a"), Vector2(0, 18), 0, Vector2(22, 17))
			_p(r, "ellipse", DARK, Vector2(0, 10), 0, Vector2(9, 6), 0, "fixed")
			_p(r, "circle", DARK, Vector2(-17, -8), 6, Vector2.ZERO, 0, "fixed")
			_p(r, "circle", DARK, Vector2(17, -8), 6, Vector2.ZERO, 0, "fixed")
		"pig":
			var pk := Color("#f5a3b5")
			_p(r, "triangle", pk.darkened(0.1), Vector2(-30, -36), 17, Vector2.ZERO, -0.45)
			_p(r, "triangle", pk.darkened(0.1), Vector2(30, -36), 17, Vector2.ZERO, 0.45)
			_p(r, "circle", pk, Vector2(0, 2), 47, Vector2.ZERO, 0, "main")
			_p(r, "ellipse", Color("#e8869c"), Vector2(0, 14), 0, Vector2(19, 13))
			_p(r, "ellipse", DARK, Vector2(-6, 14), 0, Vector2(3, 5), 0, "fixed")
			_p(r, "ellipse", DARK, Vector2(6, 14), 0, Vector2(3, 5), 0, "fixed")
			_p(r, "circle", DARK, Vector2(-18, -10), 5.5, Vector2.ZERO, 0, "fixed")
			_p(r, "circle", DARK, Vector2(18, -10), 5.5, Vector2.ZERO, 0, "fixed")
		"frog":
			var g := Color("#6cc070")
			_p(r, "circle", g, Vector2(-24, -30), 17, Vector2.ZERO, 0, "main")
			_p(r, "circle", g, Vector2(24, -30), 17, Vector2.ZERO, 0, "main")
			_p(r, "ellipse", g, Vector2(0, 8), 0, Vector2(52, 38), 0, "main")
			for sx in [-1, 1]:
				_p(r, "circle", WHITE, Vector2(sx * 24, -32), 10, Vector2.ZERO, 0, "fixed")
				_p(r, "circle", DARK, Vector2(sx * 24, -31), 5, Vector2.ZERO, 0, "fixed")
				_p(r, "circle", Color("#f08b9b"), Vector2(sx * 32, 14), 6, Vector2.ZERO, 0, "fixed")
			_p(r, "ellipse", DARK, Vector2(0, 20), 0, Vector2(24, 2.5), 0, "fixed")
		"duck":
			var y := Color("#f5c542")
			_p(r, "triangle", y.darkened(0.1), Vector2(44, 8), 13, Vector2.ZERO, 1.1, "main")
			_p(r, "ellipse", y, Vector2(8, 22), 0, Vector2(42, 28), 0, "main")
			_p(r, "circle", y, Vector2(-20, -18), 25, Vector2.ZERO, 0, "main")
			_p(r, "ellipse", Color("#f28a2e"), Vector2(-44, -13), 0, Vector2(14, 7))
			_p(r, "circle", DARK, Vector2(-24, -23), 4.5, Vector2.ZERO, 0, "fixed")
			_p(r, "ellipse", y.darkened(0.12), Vector2(14, 20), 0, Vector2(20, 12), -0.2)
		"rabbit":
			var w := Color("#ece4da")
			_p(r, "ellipse", w, Vector2(-16, -50), 0, Vector2(11, 30), -0.15, "main")
			_p(r, "ellipse", w, Vector2(16, -50), 0, Vector2(11, 30), 0.15, "main")
			_p(r, "ellipse", Color("#f3b3c3"), Vector2(-16, -48), 0, Vector2(5, 20), -0.15)
			_p(r, "ellipse", Color("#f3b3c3"), Vector2(16, -48), 0, Vector2(5, 20), 0.15)
			_p(r, "circle", w, Vector2(0, 8), 40, Vector2.ZERO, 0, "main")
			_p(r, "circle", DARK, Vector2(-14, 0), 5, Vector2.ZERO, 0, "fixed")
			_p(r, "circle", DARK, Vector2(14, 0), 5, Vector2.ZERO, 0, "fixed")
			_p(r, "triangle", Color("#f08bb4"), Vector2(0, 14), 6, Vector2.ZERO, PI, "fixed")
			_p(r, "rounded_rect", WHITE, Vector2(0, 28), 0, Vector2(5, 6), 0, "fixed")
		"icecream":
			_p(r, "triangle", Color("#e3b26a"), Vector2(0, 28), 40, Vector2.ZERO, PI)
			_p(r, "circle", Color("#f08bb4"), Vector2(-17, -12), 26, Vector2.ZERO, 0, "main")
			_p(r, "circle", Color("#8a5a3b"), Vector2(17, -12), 26)
			_p(r, "circle", Color("#bfe8c8"), Vector2(0, -34), 25)
			_p(r, "circle", Color("#d9344a"), Vector2(0, -60), 8)
		"strawberry":
			_p(r, "heart", Color("#e8473a"), Vector2(0, 12), 46, Vector2.ZERO, PI, "main")
			for d in [Vector2(-18, -2), Vector2(16, 0), Vector2(0, 14), Vector2(-14, 26), Vector2(14, 28), Vector2(0, 42)]:
				_p(r, "ellipse", Color("#f5dc7a"), d, 0, Vector2(2.5, 3.5), 0, "fixed")
			for a in [-0.9, 0.0, 0.9]:
				_p(r, "ellipse", LEAF, Vector2(sin(a) * 16, -36 + absf(a) * 4), 0, Vector2(7, 15), a)
		"rocket":
			_p(r, "triangle", Color("#f5a742"), Vector2(0, 62), 16, Vector2.ZERO, PI, "fixed")
			_p(r, "triangle", Color("#e8574a"), Vector2(-26, 32), 17, Vector2.ZERO, -0.35)
			_p(r, "triangle", Color("#e8574a"), Vector2(26, 32), 17, Vector2.ZERO, 0.35)
			_p(r, "ellipse", Color("#e6e9ee"), Vector2(0, 2), 0, Vector2(25, 52), 0, "main")
			_p(r, "triangle", Color("#e8574a"), Vector2(0, -38), 17)
			_p(r, "circle", Color("#9aa6b2"), Vector2(0, -2), 13)
			_p(r, "circle", Color("#bfe3f5"), Vector2(0, -2), 9)
		"boat":
			_p(r, "ellipse", Color("#7fb6e8"), Vector2(0, 48), 0, Vector2(62, 9), 0, "fixed")
			_p(r, "rounded_rect", WOOD, Vector2(0, -10), 0, Vector2(3, 40))
			_p(r, "triangle", WHITE, Vector2(18, -12), 32, Vector2.ZERO, PI / 2)
			_p(r, "triangle", Color("#e8574a"), Vector2(8, -50), 9, Vector2.ZERO, PI / 2)
			_p(r, "rounded_rect", Color("#d9634e"), Vector2(0, 32), 0, Vector2(50, 13), 0, "main")
		_:
			_p(r, "circle", Color("#e8574a"), Vector2.ZERO, 50, Vector2.ZERO, 0, "main")
