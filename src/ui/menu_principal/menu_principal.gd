class_name MenuPrincipal
extends CanvasLayer

signal continue_requested
signal new_game_requested

var _has_save: bool = false

@onready var _continue_button: Button = %Continuar
@onready var _new_game_button: Button = %NuevaPartida
@onready var _confirm: ConfirmationDialog = %ConfirmarNueva


func _ready() -> void:
	_continue_button.pressed.connect(continue_requested.emit)
	_new_game_button.pressed.connect(_on_new_game_pressed)
	_confirm.confirmed.connect(new_game_requested.emit)


func open(has_save: bool) -> void:
	_has_save = has_save
	_continue_button.visible = has_save
	show()
	(_continue_button if has_save else _new_game_button).grab_focus()


func close() -> void:
	hide()


func _on_new_game_pressed() -> void:
	if _has_save:
		_confirm.popup_centered()
	else:
		new_game_requested.emit()
