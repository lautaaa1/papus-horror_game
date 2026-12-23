class_name Ranuras
extends CanvasLayer
## Pantalla de ranuras de guardado: para guardar (desde la cama) o para cargar (desde el menú).

signal slot_chosen(slot: int)
signal closed

enum Modo { GUARDAR, CARGAR }

var _modo: Modo = Modo.GUARDAR
var _pending_slot: int = -1
var _title: Label
var _list: VBoxContainer
var _confirm: ConfirmationDialog


func _ready() -> void:
	layer = 18
	visible = false
	var screen := Control.new()
	screen.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(screen)
	var shade := ColorRect.new()
	shade.color = Color(0.02, 0.018, 0.022, 0.94)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	screen.add_child(shade)
	var center := VBoxContainer.new()
	center.set_anchors_preset(Control.PRESET_CENTER)
	center.custom_minimum_size = Vector2(560, 0)
	center.position = Vector2(-280, -260)
	center.add_theme_constant_override("separation", 10)
	screen.add_child(center)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 34)
	_title.add_theme_color_override("font_color", Color(0.7, 0.12, 0.1))
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(_title)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 8)
	center.add_child(_list)
	var back := Button.new()
	back.text = "Volver"
	back.custom_minimum_size = Vector2(0, 44)
	back.pressed.connect(close)
	center.add_child(back)
	_confirm = ConfirmationDialog.new()
	_confirm.title = "Sobrescribir"
	_confirm.dialog_text = "Esta ranura ya tiene una partida. ¿La reemplazás?"
	_confirm.ok_button_text = "Sí, guardar acá"
	_confirm.cancel_button_text = "Cancelar"
	_confirm.confirmed.connect(func() -> void: _choose(_pending_slot))
	add_child(_confirm)


## infos: una SaveData (o null si está vacía) por ranura.
func open(modo: Modo, infos: Array) -> void:
	_modo = modo
	_title.text = "GUARDAR PARTIDA" if modo == Modo.GUARDAR else "CARGAR PARTIDA"
	for child: Node in _list.get_children():
		child.queue_free()
	for slot: int in infos.size():
		var data: SaveData = infos[slot]
		var button := Button.new()
		button.custom_minimum_size = Vector2(0, 58)
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", 18)
		button.text = "  Ranura %d   —   %s" % [slot + 1, _describe(data)]
		button.disabled = modo == Modo.CARGAR and data == null
		button.pressed.connect(_on_slot_pressed.bind(slot, data != null))
		_list.add_child(button)
	show()
	if _list.get_child_count() > 0:
		(_list.get_child(0) as Button).grab_focus.call_deferred()


func close() -> void:
	hide()
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		close()


func _describe(data: SaveData) -> String:
	if data == null:
		return "vacía"
	var title := ("Día %d" % data.dia) if data.titulo_dia.is_empty() else ("Día %d: %s" % [data.dia, data.titulo_dia])
	return "%s   ·   %s" % [title, data.guardado_el] if not data.guardado_el.is_empty() else title


func _on_slot_pressed(slot: int, used: bool) -> void:
	if _modo == Modo.GUARDAR and used:
		_pending_slot = slot
		_confirm.popup_centered()
		return
	_choose(slot)


func _choose(slot: int) -> void:
	hide()
	slot_chosen.emit(slot)
