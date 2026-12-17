extends CanvasLayer
## Plynulé prechody medzi obrazovkami. Transition.go("res://scenes/album.tscn"), Transition.reload().

const SHADER := preload("res://shaders/iris.gdshader")
const CLOSE_TIME := 0.32
const OPEN_TIME := 0.38

var _rect: ColorRect
var _mat: ShaderMaterial
var _busy := false


func _ready() -> void:
	layer = 100
	_rect = ColorRect.new()
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.set_shader_parameter("radius", 1.5)
	_rect.material = _mat
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_rect)
	_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func go(path: String) -> void:
	_run(func(): get_tree().change_scene_to_file(path))


func reload() -> void:
	_run(func(): get_tree().reload_current_scene())


func _run(change: Callable) -> void:
	if _busy:
		return
	_busy = true
	_rect.mouse_filter = Control.MOUSE_FILTER_STOP
	Sfx.play("flip", 0.1)
	var t := create_tween()
	t.tween_method(_set_radius, 1.5, 0.0, CLOSE_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await t.finished
	change.call()
	await get_tree().process_frame
	await get_tree().process_frame
	var o := create_tween()
	o.tween_method(_set_radius, 0.0, 1.5, OPEN_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await o.finished
	_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_busy = false


func _set_radius(r: float) -> void:
	_mat.set_shader_parameter("radius", r)
