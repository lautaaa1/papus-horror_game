class_name DayCycle
extends Node

@export var days: Array[DayData] = []
@export_range(1, 7) var start_day: int = 1

var current: DayData:
	get:
		return days[_index]

var _index: int = 0


func _ready() -> void:
	_index = clampi(start_day - 1, 0, days.size() - 1)


func has_next_day() -> bool:
	return _index < days.size() - 1


func set_day(number: int) -> void:
	_index = clampi(number - 1, 0, days.size() - 1)


func advance() -> void:
	if has_next_day():
		_index += 1
