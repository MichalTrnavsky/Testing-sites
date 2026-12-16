class_name ClayShape
extends Node2D
## Dočasná "plastelínová" grafika kreslená kódom (tieň, okraj, telo, lesk).
## Neskôr nahradiť Sprite2D s fotkami/rendermi skutočných plastelínových modelov.

@export var kind := "circle"  # circle, square, triangle, star, heart, lock
@export var color := Color("#e8574a")
@export var radius := 70.0
@export var hole := false  # true = cieľová jamka (vtlačený tvar)


func _draw() -> void:
	if hole:
		_draw_kind(Vector2.ZERO, radius + 8.0, Color(color.darkened(0.5), 0.35))
		_draw_kind(Vector2(0, 5), radius, Color(color.darkened(0.3), 0.55))
		_draw_kind(Vector2(0, 10), radius * 0.86, Color(color.darkened(0.15), 0.35))
		return
	_draw_kind(Vector2(8, 12), radius, Color(0, 0, 0, 0.18))  # tieň
	_draw_kind(Vector2.ZERO, radius, color.darkened(0.28))  # okraj
	_draw_kind(Vector2(-3, -5), radius * 0.9, color)  # telo
	draw_circle(Vector2(-radius * 0.32, -radius * 0.38), radius * 0.16, Color(color.lightened(0.55), 0.85))
	draw_circle(Vector2(-radius * 0.12, -radius * 0.5), radius * 0.07, Color(1, 1, 1, 0.6))


func _draw_kind(o: Vector2, r: float, c: Color) -> void:
	match kind:
		"circle":
			draw_circle(o, r, c)
		"square":
			draw_colored_polygon(_rounded_square(o, r * 0.82, r * 0.25), c)
		"triangle":
			draw_colored_polygon(_rounded_polygon(o, r, 3, -PI / 2, r * 0.18), c)
		"star":
			draw_colored_polygon(_star(o, r, r * 0.5), c)
		"heart":
			draw_colored_polygon(_heart(o, r), c)
		"lock":
			draw_arc(o + Vector2(0, -r * 0.25), r * 0.42, PI, TAU, 20, c, r * 0.18)
			draw_colored_polygon(_rounded_square(o + Vector2(0, r * 0.25), r * 0.6, r * 0.15), c)
		_:
			draw_circle(o, r, c)


func _rounded_square(o: Vector2, half: float, cr: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	var centers := [Vector2(half - cr, half - cr), Vector2(-half + cr, half - cr),
		Vector2(-half + cr, -half + cr), Vector2(half - cr, -half + cr)]
	for i in 4:
		for s in 7:
			var a := i * PI / 2 + s * (PI / 2) / 6
			pts.append(o + centers[i] + Vector2(cos(a), sin(a)) * cr)
	return pts


func _rounded_polygon(o: Vector2, r: float, sides: int, start: float, cr: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in sides:
		var a := start + i * TAU / sides
		var corner := Vector2(cos(a), sin(a)) * (r - cr * 2.0)
		for s in 7:
			var b := a - PI / sides + s * (TAU / sides) / 6
			pts.append(o + corner + Vector2(cos(b), sin(b)) * cr)
	return pts


func _star(o: Vector2, r_out: float, r_in: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 10:
		var a := -PI / 2 + i * PI / 5
		pts.append(o + Vector2(cos(a), sin(a)) * (r_out if i % 2 == 0 else r_in))
	return pts


func _heart(o: Vector2, r: float) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in 48:
		var t := i * TAU / 48
		var x := 16.0 * pow(sin(t), 3)
		var y := -(13.0 * cos(t) - 5.0 * cos(2 * t) - 2.0 * cos(3 * t) - cos(4 * t))
		pts.append(o + Vector2(x, y + 2.0) * (r / 17.0))
	return pts
