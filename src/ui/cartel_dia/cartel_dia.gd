class_name CartelDia
extends CanvasLayer

const NUMBER_FORMAT: String = "DÍA %d"

@export var fade_duration: float = 1.0
@export var hold_duration: float = 2.0

@onready var _screen: Control = %Screen
@onready var _number_label: Label = %Numero
@onready var _title_label: Label = %Titulo


func _ready() -> void:
	_screen.modulate.a = 0.0
	_screen.hide()


func cover(number: int, title: String) -> void:
	_number_label.text = NUMBER_FORMAT % number
	_title_label.text = title
	_screen.show()
	await _fade_to(1.0)
	await get_tree().create_timer(hold_duration).timeout


func reveal() -> void:
	await _fade_to(0.0)
	_screen.hide()


func _fade_to(alpha: float) -> void:
	var tween: Tween = create_tween()
	tween.tween_property(_screen, "modulate:a", alpha, fade_duration)
	await tween.finished
