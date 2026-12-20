class_name Transicion
extends CanvasLayer

const LINE_FORMAT: String = "Tomi te lleva a %s..."

@export var fade_duration: float = 0.8
@export var hold_duration: float = 1.5

@onready var _screen: Control = %Screen
@onready var _line_label: Label = %LineLabel


func _ready() -> void:
	_screen.modulate.a = 0.0
	_screen.hide()


## Sin [param custom_line] muestra "Tomi te lleva a <zona>...".
func cover(zone_name: String, custom_line: String = "") -> void:
	_line_label.text = custom_line if not custom_line.is_empty() else LINE_FORMAT % zone_name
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
