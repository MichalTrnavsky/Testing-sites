class_name Palette
extends RefCounted
## Spoločné farby hry.

const COLORS := {
	"red": "#e8574a",
	"blue": "#4a8be8",
	"yellow": "#f5c542",
	"green": "#6cc070",
	"purple": "#b07ae0",
	"orange": "#f59a42",
	"pink": "#f08bb4",
}
const HOLE := Color("#b8ab9a")
const CREAM := Color("#fff3df")
const BROWN := Color("#7a4a2e")


static func c(name: String) -> Color:
	return Color(COLORS[name])


static func names() -> Array:
	return COLORS.keys()


static func shuffled(count := -1) -> Array:
	var n := names()
	n.shuffle()
	return n if count < 0 else n.slice(0, count)
