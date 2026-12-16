extends Node
## Nákupy v aplikácii (In-App Purchase).
## Na iOS používa plugin "InAppStore" z godot-ios-plugins (treba ho pridať pri exporte).
## Mimo iOS v debug buildoch nákup len simuluje, aby sa dalo testovať v editore.

signal purchase_completed(product_id: String)
signal purchase_failed(product_id: String, reason: String)
signal restore_finished
signal price_updated(price_text: String)

## ID produktu z App Store Connect (typ: Non-Consumable). ZMEŇ na svoje.
const FULL_GAME_ID := "com.example.rabuloo.full"

var price_text := ""
var _ios: Object = null


func _ready() -> void:
	if Engine.has_singleton("InAppStore"):
		_ios = Engine.get_singleton("InAppStore")
		_ios.set_auto_finish_transaction(true)
		_ios.request_product_info({"product_ids": PackedStringArray([FULL_GAME_ID])})


func is_available() -> bool:
	return _ios != null or OS.is_debug_build()


func buy_full_game() -> void:
	if _ios != null:
		_ios.purchase({"product_id": FULL_GAME_ID})
	elif OS.is_debug_build():
		await get_tree().create_timer(0.8).timeout
		print("[Store] SIMULÁCIA: nákup úspešný")
		purchase_completed.emit(FULL_GAME_ID)
	else:
		purchase_failed.emit(FULL_GAME_ID, "unavailable")


func restore_purchases() -> void:
	if _ios != null:
		_ios.restore_purchases()
	elif OS.is_debug_build():
		await get_tree().create_timer(0.5).timeout
		print("[Store] SIMULÁCIA: obnovenie nákupov (nič na obnovenie)")
		restore_finished.emit()
	else:
		restore_finished.emit()


func _process(_delta: float) -> void:
	if _ios == null:
		return
	while _ios.get_pending_event_count() > 0:
		_handle_event(_ios.pop_pending_event())


func _handle_event(ev: Dictionary) -> void:
	var type: String = ev.get("type", "")
	var result: String = ev.get("result", "")
	match type:
		"product_info":
			var ids: Array = ev.get("ids", [])
			var prices: Array = ev.get("localized_prices", ev.get("prices", []))
			for i in ids.size():
				if ids[i] == FULL_GAME_ID and i < prices.size():
					price_text = str(prices[i])
					price_updated.emit(price_text)
		"purchase":
			if result == "ok":
				purchase_completed.emit(ev.get("product_id", ""))
			elif result != "progress":
				purchase_failed.emit(ev.get("product_id", ""), str(ev.get("error", result)))
		"restore":
			if result == "ok":
				purchase_completed.emit(ev.get("product_id", ""))
			else:
				restore_finished.emit()
