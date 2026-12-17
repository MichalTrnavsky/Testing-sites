extends Node
## Automatický test: menu, výber hier, nákup, VŠETKY úrovne všetkých minihier a album
## (každú vyrieši automaticky a overí, že sa započíta ako dokončená).
## Spustenie: godot --path . res://tools/smoke_test.tscn -- [priečinok_na_snímky]

var _shots := ""
var _fails := 0
var _only := ""


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	_shots = args[0] if args.size() > 0 else ""
	_only = args[1] if args.size() > 1 else ""  # napr. "puzzle" = len úrovne tejto hry
	GameState.completed.clear()
	GameState.full_unlocked = false
	Lang.set_language("sk")
	_run.call_deferred()


func _run() -> void:
	get_tree().current_scene = null  # test nesmie byť current_scene, inak by ho zmena scény zmazala

	await _goto("res://scenes/main_menu.tscn", 1.5)
	await _shot("01_menu")

	await _goto("res://scenes/level_select.tscn", 1.0)
	await _shot("02_vyber_hry")
	var first_paid := -1
	for i in LevelCatalog.count():
		if not LevelCatalog.get_level(i)["free"]:
			first_paid = i
			break
	_check(not GameState.is_unlocked(first_paid), "platená úroveň má byť zamknutá")
	_check(GameState.is_unlocked(0), "prvá úroveň má byť odomknutá")
	var sel := get_tree().current_scene
	sel._open_category(0)
	await get_tree().create_timer(0.6).timeout
	await _shot("03_urovne_kategorie")

	var gate := ParentalGate.new()
	sel.add_child(gate)
	await get_tree().create_timer(0.4).timeout
	await _shot("04_rodicovska_brana")
	gate.queue_free()
	var shop := ShopPanel.new()
	sel.add_child(shop)
	await get_tree().create_timer(0.4).timeout
	await _shot("05_obchod")
	Store.buy_full_game()
	await get_tree().create_timer(1.5).timeout
	_check(GameState.full_unlocked, "po nákupe má byť hra odomknutá")
	_check(GameState.is_unlocked(first_paid), "po nákupe má byť platená úroveň odomknutá")

	# všetky úrovne
	Engine.time_scale = 3.0
	var shot_done := {}
	for i in LevelCatalog.count():
		var lvl := LevelCatalog.get_level(i)
		if _only != "" and not lvl["id"].begins_with(_only):
			continue
		GameState.current_level = i
		await _goto("res://scenes/level.tscn", 0.5)
		var scene := get_tree().current_scene
		var game: MiniGame = scene.game
		var key: String = lvl["game"] + str(lvl.get("mode", ""))
		if not shot_done.has(lvl["category"]) and lvl["number"] == 3:
			shot_done[lvl["category"]] = true
			Engine.time_scale = 1.0
			await get_tree().create_timer(1.0).timeout
			await _shot("10_%s" % lvl["id"])
			Engine.time_scale = 3.0
		game.auto_solve()
		var t := 0.0
		while not GameState.is_completed(i) and t < 90.0:
			await get_tree().create_timer(0.2).timeout
			t += 0.2  # herné sekundy (timer beží v hernom čase)
		_check(GameState.is_completed(i), "úroveň %s (%s) sa nepodarilo dokončiť" % [lvl["id"], key])
		print("  %s %s" % ["OK " if GameState.is_completed(i) else "ZLE", lvl["id"]])
	Engine.time_scale = 1.0

	await _goto("res://scenes/level_select.tscn", 1.0)
	await _shot("06_vyber_hry_hviezdy")
	await _goto("res://scenes/album.tscn", 1.5)
	await _shot("07_album")
	if _only == "":
		_check(GameState.sticker_count() == LevelCatalog.count(), "album má obsahovať všetky nálepky")

	# jazyky: výber hier a hra Písmenká (najviac závislá od jazyka) v každom jazyku
	if _only == "" or _only == "lang":
		var letters_ci := -1
		for ci in LevelCatalog.CATEGORIES.size():
			if LevelCatalog.CATEGORIES[ci]["id"] == "pismenka":
				letters_ci = ci
		await _goto("res://scenes/main_menu.tscn", 0.4)
		get_tree().current_scene._open_languages()
		await get_tree().create_timer(0.5).timeout
		await _shot("19_jazyky")
		for c in Lang.ORDER:
			Lang.set_language(c)
			await _goto("res://scenes/main_menu.tscn", 0.6)
			await _shot("20_menu_%s" % c)
			await _goto("res://scenes/level_select.tscn", 0.6)
			await _shot("21_vyber_%s" % c)
			Engine.time_scale = 3.0
			for li in LevelCatalog.in_category(letters_ci):
				GameState.completed.erase(LevelCatalog.get_level(li)["id"])
				GameState.current_level = li
				await _goto("res://scenes/level.tscn", 0.3)
				get_tree().current_scene.game.auto_solve()
				var tt := 0.0
				while not GameState.is_completed(li) and tt < 60.0:
					await get_tree().create_timer(0.2).timeout
					tt += 0.2
				_check(GameState.is_completed(li), "jazyk %s: %s nedokončené" % [c, LevelCatalog.get_level(li)["id"]])
			Engine.time_scale = 1.0
			print("  OK  jazyk ", c)
		Lang.set_language("sk")

	print("SMOKE TEST: ", "OK" if _fails == 0 else "%d CHÝB" % _fails)
	get_tree().quit(_fails)


func _goto(path: String, wait: float) -> void:
	get_tree().change_scene_to_file(path)
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().create_timer(wait).timeout


func _shot(name: String) -> void:
	if _shots == "" or DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png(_shots.path_join(name + ".png"))


func _check(cond: bool, msg: String) -> void:
	if not cond:
		_fails += 1
		printerr("ZLYHALO: ", msg)
