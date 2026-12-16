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

	var album := UI.clay_button("Nálepky", Color("#f5b342"), Vector2(300, 110), 40)
	album.position = Vector2(size.x * 0.7 - 150, size.y * 0.6 + 140)
	album.pressed.connect(func(): get_tree().change_scene_to_file("res://scenes/album.tscn"))
	add_child(album)
	var star := ClayShape.new()
	star.kind = "star"
	star.color = Color("#fff3c4")
	star.radius = 26
	star.position = Vector2(42, 55)
	album.add_child(star)

	var music := UI.clay_icon_button("note", Color("#8fa3b8"), Vector2(120, 120))
	music.position = Vector2(size.x - 150, 30)
	var paint := func():
		music.modulate = Color.WHITE if Sfx.music_on else Color(1, 1, 1, 0.45)
	paint.call()
	music.pressed.connect(func():
		Sfx.set_music(not Sfx.music_on)
		paint.call())
	add_child(music)

	await get_tree().create_timer(0.6).timeout
	owl.speak(Lines.text("welcome"), "welcome")
