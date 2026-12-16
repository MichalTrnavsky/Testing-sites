extends Control
## Úvodná obrazovka: názov hry, Sova a veľké tlačidlo Hrať.


func _ready() -> void:
	UI.background(self)
	var size := get_viewport_rect().size

	var title := UI.clay_title("Rabuloo", 170)
	title.position = Vector2(0, 40)
	title.size = Vector2(size.x, 240)
	add_child(title)

	var owl := Owl.new()
	owl.position = Vector2(size.x * 0.28, size.y * 0.62)
	add_child(owl)

	var play := UI.clay_button("Hrať", Color("#6cc070"), Vector2(380, 200), 80)
	play.position = Vector2(size.x * 0.7 - 190, size.y * 0.6 - 100)
	play.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/level_select.tscn"))
	add_child(play)

	await get_tree().create_timer(0.6).timeout
	owl.speak("Ahoj! Ja som Sova. Poď sa so mnou hrať!", "welcome")
