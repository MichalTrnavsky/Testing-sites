extends Control
## Obrazovka úrovne: Sova, tlačidlo domov a minihra podľa typu úrovne.

const GAMES := {
	"match": preload("res://scripts/minigames/match_game.gd"),
	"count": preload("res://scripts/minigames/count_game.gd"),
	"memory": preload("res://scripts/minigames/memory_game.gd"),
	"size": preload("res://scripts/minigames/size_game.gd"),
	"odd": preload("res://scripts/minigames/odd_game.gd"),
	"pattern": preload("res://scripts/minigames/pattern_game.gd"),
	"balloons": preload("res://scripts/minigames/balloons_game.gd"),
	"coloring": preload("res://scripts/minigames/coloring_game.gd"),
	"maze": preload("res://scripts/minigames/maze_game.gd"),
	"puzzle": preload("res://scripts/minigames/puzzle_game.gd"),
	"letters": preload("res://scripts/minigames/letters_game.gd"),
}
const PRAISE := ["praise_1", "praise_2", "praise_3", "praise_4", "praise_5"]

var game: MiniGame
var _level: Dictionary
var _owl: Owl
var _last_praise := ""


func _ready() -> void:
	_level = LevelCatalog.get_level(GameState.current_level)
	UI.background(self)
	var size := get_viewport_rect().size

	var home := UI.clay_icon_button("house", Color("#d98b6f"))
	home.position = Vector2(30, 30)
	home.pressed.connect(func(): Transition.go("res://scenes/level_select.tscn"))
	add_child(home)

	_owl = Owl.new()
	_owl.scale = Vector2(0.85, 0.85)
	_owl.position = Vector2(160, size.y * 0.55)
	_owl.bubble_offset = Vector2(110, (40.0 - size.y * 0.55) / 0.85)
	add_child(_owl)

	var area := Rect2(Vector2(330, 200), Vector2(size.x - 370, size.y - 240))
	game = GAMES[_level["game"]].new()
	game.setup(_level, area)
	add_child(game)
	move_child(_owl, -1)
	game.say.connect(_say)
	game.correct.connect(_on_correct)
	game.wrong.connect(func(key):
		Sfx.play("wrong")
		_owl.sad()
		_say(key if key != "" else "try_again"))
	game.completed.connect(_on_completed)
	_say(game.intro_key())
	game.start()


func _say(key: String) -> void:
	if key != "":
		_owl.speak(Lines.text(key), key)


func _on_correct(key: String) -> void:
	Sfx.play("correct")
	_owl.happy()
	if key == "":
		var options := PRAISE.filter(func(p): return p != _last_praise)
		key = options.pick_random()
		_last_praise = key
	_say(key)


func _on_completed() -> void:
	var new_sticker := GameState.complete_level(GameState.current_level)
	if _level["game"] != "coloring":
		_say("level_done")
	Sfx.play("fanfare", 0.0)
	_owl.celebrate()
	_confetti()
	if new_sticker:
		await get_tree().create_timer(1.0).timeout
		if not is_inside_tree():
			return
		_show_sticker()

	var size := get_viewport_rect().size
	var next_index := _next_level()
	var has_next := next_index >= 0
	var next := UI.clay_icon_button("arrow" if has_next else "house", Color("#6cc070"), Vector2(220, 180))
	next.position = Vector2(size.x - 260, size.y - 220)
	next.scale = Vector2.ZERO
	next.pivot_offset = Vector2(110, 90)
	add_child(next)
	create_tween().tween_property(next, "scale", Vector2.ONE, 0.4).set_delay(0.8) \
		.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	next.pressed.connect(func():
		if has_next:
			GameState.current_level = next_index
			Transition.reload()
		else:
			Transition.go("res://scenes/level_select.tscn"))


## Ďalšia odomknutá úroveň v tej istej kategórii, inak -1.
func _next_level() -> int:
	var same := LevelCatalog.in_category(_level["category"])
	var i := same.find(GameState.current_level)
	if i >= 0 and i + 1 < same.size() and GameState.is_unlocked(same[i + 1]):
		return same[i + 1]
	return -1


## Odmena: nová nálepka sa zatočí na stred obrazovky a potom odletí do albumu (hore vpravo).
func _show_sticker() -> void:
	var size := get_viewport_rect().size
	var st := LevelCatalog.make_sticker(GameState.current_level, 150)
	st.position = size / 2.0
	st.scale = Vector2.ZERO
	st.rotation = -PI
	# otáčajúce sa lúče za nálepkou
	var rays := ClayShape.new()
	rays.kind = "star"
	rays.radius = 290
	rays.color = Color("#fff3c4")
	rays.shadow_strength = 0.0
	rays.wobble = 0.2
	rays.modulate = Color(1, 1, 1, 0.0)
	rays.position = size / 2.0
	add_child(rays)
	var rt := rays.create_tween().set_parallel()
	rt.tween_property(rays, "modulate:a", 0.7, 0.4)
	rt.tween_property(rays, "rotation", PI, 2.3)
	rt.chain().tween_property(rays, "modulate:a", 0.0, 0.3)
	rt.chain().tween_callback(rays.queue_free)
	add_child(st)
	Sfx.play("sparkle", 0.0)
	_say("sticker_new")
	var t := st.create_tween()
	t.tween_property(st, "scale", Vector2.ONE, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.parallel().tween_property(st, "rotation", 0.1, 0.5)
	t.tween_interval(1.3)
	t.tween_property(st, "position", Vector2(size.x - 90, 90), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	t.parallel().tween_property(st, "scale", Vector2(0.25, 0.25), 0.5)
	t.tween_callback(st.queue_free)


func _confetti() -> void:
	var size := get_viewport_rect().size
	var kinds := ["circle", "star", "heart", "square"]
	var cols := Palette.names()
	for i in 40:
		var c := ClayShape.new()
		c.kind = kinds.pick_random()
		c.color = Palette.c(cols.pick_random())
		c.radius = randf_range(12, 24)
		c.position = Vector2(randf_range(0, size.x), randf_range(-300, -40))
		c.rotation = randf() * TAU
		add_child(c)
		var t := c.create_tween().set_parallel()
		var dur := randf_range(1.6, 2.6)
		t.tween_property(c, "position:y", size.y + 60, dur).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		t.tween_property(c, "position:x", c.position.x + randf_range(-120, 120), dur)
		t.tween_property(c, "rotation", c.rotation + randf_range(-6, 6), dur)
		t.chain().tween_callback(c.queue_free)
