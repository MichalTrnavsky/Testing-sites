class_name ClayShape
extends Node2D
## Plastelínový tvar vykreslený shaderom shaders/clay.gdshader.
## Nepravidelný okraj, vypuklý povrch, hrbolčeky, odtlačok prsta a mäkký tieň.

const SHADER := preload("res://shaders/clay.gdshader")
const KINDS := {
	"circle": 0, "ellipse": 0, "rounded_rect": 1, "square": 1, "triangle": 2,
	"star": 3, "heart": 4, "lock": 5, "house": 6, "arrow": 7, "note": 8,
}

## circle, ellipse, square, rounded_rect, triangle, star, heart, lock, house, arrow
@export var kind := "circle":
	set(v):
		kind = v
		_update()
@export var color := Color("#e8574a"):
	set(v):
		color = v
		_update()
## Polomer tvaru (pre kruh, štvorec, hviezdu...).
@export var radius := 70.0:
	set(v):
		radius = v
		_update()
## Polosi pre elipsu a zaoblený obdĺžnik. Nulová hodnota = použije sa radius.
@export var size := Vector2.ZERO:
	set(v):
		size = v
		_update()
## Polomer zaoblenia rohov obdĺžnika.
@export var corner := -1.0:
	set(v):
		corner = v
		_update()
## true = vtlačená jamka (cieľové miesto).
@export var hole := false:
	set(v):
		hole = v
		_update()
@export var shadow_strength := 1.0:
	set(v):
		shadow_strength = v
		_update()
@export var wobble := 1.0:
	set(v):
		wobble = v
		_update()

var _mat: ShaderMaterial
## Ak je nastavené, tvar sa sám prispôsobí veľkosti tohto ovládacieho prvku (podklad tlačidla/panelu).
var fit_control: Control:
	set(v):
		fit_control = v
		set_process(v != null)
var fit_center_only := false


func _init() -> void:
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.set_shader_parameter("seed", randf() * 100.0)
	material = _mat
	_update()


func _ready() -> void:
	set_process(fit_control != null)


func _process(_delta: float) -> void:
	var half := fit_control.size / 2.0
	if position != half:
		position = half
	if not fit_center_only and size != half:
		size = half


func half_size() -> Vector2:
	if size != Vector2.ZERO:
		return size
	return Vector2(radius, radius)


func _update() -> void:
	if _mat == null:
		return
	var hs := half_size()
	_mat.set_shader_parameter("kind", KINDS.get(kind, 0))
	_mat.set_shader_parameter("base_color", color)
	_mat.set_shader_parameter("half_size", hs)
	_mat.set_shader_parameter("corner", corner if corner >= 0.0 else min(hs.x, hs.y) * 0.35)
	_mat.set_shader_parameter("hole", hole)
	_mat.set_shader_parameter("shadow_strength", shadow_strength)
	_mat.set_shader_parameter("wobble", wobble)
	queue_redraw()


func _draw() -> void:
	# Plocha, na ktorú shader kreslí: tvar + rezerva na nerovný okraj a tieň.
	var hs := half_size()
	var m := minf(hs.x, hs.y)
	var ext := hs * 1.08 + Vector2(m, m) * 0.35 + Vector2(16, 20)
	draw_rect(Rect2(-ext, ext * 2.0), Color.WHITE)


## Približný test, či bod (v globálnych súradniciach) leží v tvare.
func contains_global(p: Vector2) -> bool:
	var l := to_local(p)
	var hs := half_size()
	match kind:
		"circle", "ellipse":
			return pow(l.x / hs.x, 2) + pow(l.y / hs.y, 2) <= 1.1
		"rounded_rect", "square":
			return absf(l.x) <= hs.x * 1.05 and absf(l.y) <= hs.y * 1.05
		_:
			return l.length() <= minf(hs.x, hs.y) * 1.0
