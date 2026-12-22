class_name MenuPrincipal
extends CanvasLayer

signal continue_requested
signal new_game_requested
signal day_requested(day: int)

var _has_save: bool = false
var _days_button: Button
var _days_list: VBoxContainer
var _days: Array[int] = []

@onready var _continue_button: Button = %Continuar
@onready var _new_game_button: Button = %NuevaPartida
@onready var _confirm: ConfirmationDialog = %ConfirmarNueva


func _ready() -> void:
	_continue_button.pressed.connect(continue_requested.emit)
	_new_game_button.pressed.connect(_on_new_game_pressed)
	_confirm.confirmed.connect(new_game_requested.emit)
	_days_button = Button.new()
	_days_button.text = "Elegir día"
	_days_button.custom_minimum_size = _new_game_button.custom_minimum_size
	_days_button.pressed.connect(_toggle_days)
	_new_game_button.add_sibling(_days_button)
	_days_list = VBoxContainer.new()
	_days_list.visible = false
	_days_button.add_sibling(_days_list)


## days: los días que ya empezaste, para volver a arrancar desde uno de ellos.
func open(has_save: bool, days: Array[int] = []) -> void:
	_has_save = has_save
	_days = days
	_continue_button.visible = has_save
	_days_button.visible = not days.is_empty()
	_days_list.visible = false
	show()
	(_continue_button if has_save else _new_game_button).grab_focus()


func close() -> void:
	hide()


func _on_new_game_pressed() -> void:
	if _has_save:
		_confirm.popup_centered()
	else:
		new_game_requested.emit()


func _toggle_days() -> void:
	_days_list.visible = not _days_list.visible
	for child: Node in _days_list.get_children():
		child.queue_free()
	if not _days_list.visible:
		return
	for day: int in _days:
		var button := Button.new()
		button.text = "Arrancar desde el día %d" % day
		button.pressed.connect(day_requested.emit.bind(day))
		_days_list.add_child(button)
	if _days_list.get_child_count() > 0:
		(_days_list.get_child(0) as Button).grab_focus.call_deferred()
