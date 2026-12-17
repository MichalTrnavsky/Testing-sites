class_name ShopPanel
extends Control
## Panel na odomknutie celej hry. Zobrazuje sa až po rodičovskej bráne.

var _status: Label
var _buy: Button


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, 0.55)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(dim)

	var panel := PanelContainer.new()
	var sb := StyleBoxEmpty.new()
	sb.set_content_margin_all(58)
	panel.add_theme_stylebox_override("panel", sb)
	UI.add_clay_bg(panel, Color("#fff6e8"), 60.0)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.add_child(panel)
	add_child(center)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 24)
	panel.add_child(box)
	box.add_child(UI.title(Lang.t("ui_unlock_title"), 64))
	var desc := Label.new()
	desc.text = Lang.t("ui_unlock_desc") % LevelCatalog.paid_count()
	desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc.add_theme_font_size_override("font_size", 36)
	desc.add_theme_color_override("font_color", Color("#4a3426"))
	box.add_child(desc)

	_buy = UI.clay_button(_buy_text(), Color("#6cc070"), Vector2(520, 130), 44)
	_buy.pressed.connect(_on_buy)
	box.add_child(_buy)

	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 20)
	var restore := UI.clay_button(Lang.t("ui_restore"), Color("#8fa3b8"), Vector2(320, 100), 34)
	restore.pressed.connect(_on_restore)
	var close := UI.clay_button(Lang.t("ui_close"), Color("#c98a7a"), Vector2(220, 100), 34)
	close.pressed.connect(queue_free)
	row.add_child(restore)
	row.add_child(close)
	box.add_child(row)

	_status = Label.new()
	_status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status.add_theme_font_size_override("font_size", 30)
	_status.add_theme_color_override("font_color", Color("#7a5a46"))
	box.add_child(_status)

	Store.price_updated.connect(func(_p): _buy.text = _buy_text())
	Store.purchase_completed.connect(_on_completed)
	Store.purchase_failed.connect(_on_failed)
	Store.restore_finished.connect(_on_restore_finished)
	if not Store.is_available():
		_buy.disabled = true
		_status.text = Lang.t("ui_unavailable")


func _buy_text() -> String:
	return Lang.t("ui_buy") if Store.price_text == "" else Lang.t("ui_buy_price") % Store.price_text


func _on_buy() -> void:
	_buy.disabled = true
	_status.text = Lang.t("ui_processing")
	Store.buy_full_game()


func _on_restore() -> void:
	_status.text = Lang.t("ui_restoring")
	Store.restore_purchases()


func _on_completed(_id: String) -> void:
	_status.text = Lang.t("ui_thanks")
	await get_tree().create_timer(1.2).timeout
	queue_free()


func _on_failed(_id: String, reason: String) -> void:
	_buy.disabled = false
	_status.text = Lang.t("ui_failed") % reason


func _on_restore_finished() -> void:
	if not GameState.full_unlocked:
		_status.text = Lang.t("ui_no_restore")
