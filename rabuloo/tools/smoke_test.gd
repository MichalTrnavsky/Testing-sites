extends Node
## Automatický test: prejde menu, výber úrovní, úroveň 1 ťahaním, simulovaný nákup.
## Spustenie: godot --path . res://tools/smoke_test.tscn -- <priečinok_na_snímky>

var _shots := ""
var _fails := 0


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_shots = args[0] if args.size() > 0 else ""
	GameState.completed.clear()
	GameState.full_unlocked = false
	_run.call_deferred()


func _run() -> void:
	# Test nesmie byť "current_scene", inak by ho zmena scény zmazala.
	get_tree().current_scene = null
	await _goto("res://scenes/main_menu.tscn", 1.5)
	await _shot("1_menu")

	await _goto("res://scenes/level_select.tscn", 1.0)
	_check(not GameState.is_unlocked(3), "úroveň 4 má byť zamknutá")
	_check(GameState.is_unlocked(0), "úroveň 1 má byť odomknutá")
	await _shot("2_vyber_urovni")

	GameState.current_level = 0
	await _goto("res://scenes/level.tscn", 1.2)
	var lvl := get_tree().current_scene
	await _shot("3_uroven")
	var items: Array = lvl._items
	var targets: Array = lvl._targets
	# zlé položenie -> návrat na miesto
	var first: ClayShape = items[0]
	var wrong: ClayShape = targets.filter(func(t): return t.get_meta("match") != first.get_meta("match"))[0]
	var home: Vector2 = first.position
	await _drag(first.position, wrong.position)
	await get_tree().create_timer(0.6).timeout
	_check(first.position.distance_to(home) < 2.0, "zlý tvar sa má vrátiť späť")
	# správne položenie všetkých
	for it in items:
		var t: ClayShape = targets.filter(func(x): return x.get_meta("match") == it.get_meta("match"))[0]
		await _drag(it.position, t.position)
		await get_tree().create_timer(0.5).timeout
	_check(GameState.is_completed(0), "úroveň 1 má byť dokončená")
	await get_tree().create_timer(1.5).timeout
	await _shot("4_uroven_hotova")

	await _goto("res://scenes/level_select.tscn", 0.5)
	var sel := get_tree().current_scene
	var gate := ParentalGate.new()
	sel.add_child(gate)
	await get_tree().create_timer(0.5).timeout
	await _shot("5_rodicovska_brana")
	gate.passed.emit()  # simulácia správnej odpovede
	gate.queue_free()
	var shop := ShopPanel.new()
	sel.add_child(shop)
	await get_tree().create_timer(0.5).timeout
	await _shot("6_obchod")
	Store.buy_full_game()
	await get_tree().create_timer(1.5).timeout
	_check(GameState.full_unlocked, "po nákupe má byť hra odomknutá")
	_check(GameState.is_unlocked(5), "po nákupe má byť úroveň 6 odomknutá")
	await get_tree().create_timer(1.0).timeout
	await _shot("7_odomknute")

	print("SMOKE TEST: ", "OK" if _fails == 0 else "%d CHÝB" % _fails)
	get_tree().quit(_fails)


func _goto(path: String, wait: float) -> void:
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(wait).timeout


func _drag(from_canvas: Vector2, to_canvas: Vector2) -> void:
	# súradnice hry -> súradnice obrazovky (zohľadní škálovanie okna)
	var xf := get_tree().root.get_final_transform()
	var from := xf * from_canvas
	var to := xf * to_canvas
	var press := InputEventScreenTouch.new()
	press.pressed = true
	press.position = from
	Input.parse_input_event(press)
	await get_tree().process_frame
	for s in 6:
		var d := InputEventScreenDrag.new()
		d.position = from.lerp(to, (s + 1) / 6.0)
		Input.parse_input_event(d)
		await get_tree().process_frame
	var rel := InputEventScreenTouch.new()
	rel.pressed = false
	rel.position = to
	Input.parse_input_event(rel)
	await get_tree().process_frame


func _shot(name: String) -> void:
	if _shots == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_shots.path_join(name + ".png"))


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fails += 1
		printerr("ZLYHALO: ", msg)
