extends Node
## Zvukové efekty a hudba. Sfx.play("correct"), Sfx.set_music(false)...
## Zvuky generuje tools/make_audio.py.

const SOUNDS := {
	"click": preload("res://audio/sfx/click.ogg"),
	"pick": preload("res://audio/sfx/pick.ogg"),
	"snap": preload("res://audio/sfx/snap.ogg"),
	"correct": preload("res://audio/sfx/correct.ogg"),
	"wrong": preload("res://audio/sfx/wrong.ogg"),
	"pop": preload("res://audio/sfx/pop.ogg"),
	"flip": preload("res://audio/sfx/flip.ogg"),
	"splat": preload("res://audio/sfx/splat.ogg"),
	"step": preload("res://audio/sfx/step.ogg"),
	"fanfare": preload("res://audio/sfx/fanfare.ogg"),
	"sparkle": preload("res://audio/sfx/sparkle.ogg"),
}
const MUSIC := preload("res://audio/music/theme.ogg")
const SETTINGS := "user://rabuloo_settings.cfg"
const MUSIC_DB := -14.0
const MUSIC_DUCKED_DB := -24.0

var music_on := true
var _players: Array[AudioStreamPlayer] = []
var _next := 0
var _music: AudioStreamPlayer
var _duck_tween: Tween


func _ready() -> void:
	for i in 8:
		var p := AudioStreamPlayer.new()
		add_child(p)
		_players.append(p)
	_music = AudioStreamPlayer.new()
	var m: AudioStreamOggVorbis = MUSIC.duplicate()
	m.loop = true
	_music.stream = m
	_music.volume_db = MUSIC_DB
	add_child(_music)
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS) == OK:
		music_on = cfg.get_value("audio", "music", true)
	if music_on:
		_music.play()


func play(sound: String, pitch_variation := 0.06, volume_db := -4.0) -> void:
	if not SOUNDS.has(sound):
		return
	var p := _players[_next]
	_next = (_next + 1) % _players.size()
	p.stream = SOUNDS[sound]
	p.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	p.volume_db = volume_db
	p.play()


func set_music(on: bool) -> void:
	music_on = on
	if on and not _music.playing:
		_music.play()
	elif not on:
		_music.stop()
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("audio", "music", on)
	cfg.save(SETTINGS)


## Stíšenie hudby, keď Sova hovorí nahrávkou.
func duck(on: bool) -> void:
	if _duck_tween:
		_duck_tween.kill()
	_duck_tween = create_tween()
	_duck_tween.tween_property(_music, "volume_db", MUSIC_DUCKED_DB if on else MUSIC_DB, 0.3)
