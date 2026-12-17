extends Node
## Jazyky hry. Lang.t("ui_play"), Lang.set_language("en")...
## Texty sú v res://lang/<kód>.gd. Pri prvom spustení sa vyberie jazyk zariadenia.

signal changed

const ORDER := ["en", "es", "fr", "de", "it", "pt", "pl", "cs", "sk", "hu"]
const DATA := {
	"sk": preload("res://lang/sk.gd"),
	"cs": preload("res://lang/cs.gd"),
	"en": preload("res://lang/en.gd"),
	"de": preload("res://lang/de.gd"),
	"pl": preload("res://lang/pl.gd"),
	"hu": preload("res://lang/hu.gd"),
	"fr": preload("res://lang/fr.gd"),
	"es": preload("res://lang/es.gd"),
	"it": preload("res://lang/it.gd"),
	"pt": preload("res://lang/pt.gd"),
}
const FALLBACK := "en"
const SETTINGS := "user://rabuloo_settings.cfg"

var code := "sk"


func _ready() -> void:
	var cfg := ConfigFile.new()
	var saved := ""
	if cfg.load(SETTINGS) == OK:
		saved = cfg.get_value("lang", "code", "")
	if saved in DATA:
		code = saved
	else:
		var os_lang := OS.get_locale_language()
		code = os_lang if os_lang in DATA else FALLBACK


func t(key: String) -> String:
	var d: Dictionary = DATA[code].TEXT
	if d.has(key):
		return d[key]
	return DATA[FALLBACK].TEXT.get(key, key)


func has(key: String) -> bool:
	return DATA[code].TEXT.has(key)


func letters() -> Array:
	return DATA[code].LETTERS


func name_of(c: String) -> String:
	return DATA[c].NAME


func set_language(c: String) -> void:
	if not c in DATA:
		return
	code = c
	var cfg := ConfigFile.new()
	cfg.load(SETTINGS)
	cfg.set_value("lang", "code", c)
	cfg.save(SETTINGS)
	changed.emit()
