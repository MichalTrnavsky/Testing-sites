extends Node
## Postup hráča a stav odomknutia. Ukladá sa lokálne do user://.

signal unlock_changed

const SAVE_PATH := "user://rabuloo_save.cfg"

var current_level := 0
var current_category := -1
var reopen_category := false  # po návrate z úrovne znova otvoriť jej kategóriu
var completed: Dictionary = {}  # id úrovne -> true
var full_unlocked := false


func _ready() -> void:
	load_state()
	Store.purchase_completed.connect(_on_purchase_completed)


func is_unlocked(index: int) -> bool:
	return full_unlocked or LevelCatalog.get_level(index)["free"]


func is_completed(index: int) -> bool:
	return completed.has(LevelCatalog.get_level(index)["id"])


## Vráti true, ak je úroveň dokončená prvý raz (= nová nálepka).
func complete_level(index: int) -> bool:
	var id: String = LevelCatalog.get_level(index)["id"]
	var first := not completed.has(id)
	completed[id] = true
	save_state()
	return first


func sticker_count() -> int:
	var n := 0
	for i in LevelCatalog.count():
		if is_completed(i):
			n += 1
	return n


func _on_purchase_completed(product_id: String) -> void:
	if product_id == Store.FULL_GAME_ID and not full_unlocked:
		full_unlocked = true
		save_state()
		unlock_changed.emit()


func save_state() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("progress", "completed", completed.keys())
	cfg.set_value("store", "full_unlocked", full_unlocked)
	cfg.save(SAVE_PATH)


func load_state() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return
	completed.clear()
	for id in cfg.get_value("progress", "completed", []):
		completed[id] = true
	full_unlocked = cfg.get_value("store", "full_unlocked", false)
