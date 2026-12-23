class_name MenuPrincipal
extends CanvasLayer

signal continue_requested
signal new_game_requested
signal load_requested

var _has_save: bool = false
var _load_button: Button

@onready var _continue_button: Button = %Continuar
@onready var _new_game_button: Button = %NuevaPartida
@onready var _confirm: ConfirmationDialog = %ConfirmarNueva


func _ready() -> void:
	_continue_button.pressed.connect(continue_requested.emit)
	_new_game_button.pressed.connect(_on_new_game_pressed)
	_confirm.confirmed.connect(new_game_requested.emit)
	_load_button = Button.new()
	_load_button.text = "Cargar partida"
	_load_button.custom_minimum_size = _new_game_button.custom_minimum_size
	_load_button.add_theme_font_size_override("font_size", 20)
	_load_button.pressed.connect(load_requested.emit)
	_continue_button.add_sibling(_load_button)


## has_slots: si hay alguna ranura guardada para cargar.
func open(has_save: bool, has_slots: bool = false) -> void:
	_has_save = has_save
	_continue_button.visible = has_save
	_load_button.visible = has_slots
	show()
	(_continue_button if has_save else _new_game_button).grab_focus()


func close() -> void:
	hide()


func _on_new_game_pressed() -> void:
	if _has_save:
		_confirm.popup_centered()
	else:
		new_game_requested.emit()

