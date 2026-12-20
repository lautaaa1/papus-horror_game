class_name PabloMeters
extends Node

signal meters_changed(resentment: int, attachment: int)

@export var rules: MeterRules

var resentment: int = 0
var attachment: int = 0


func _ready() -> void:
	resentment = rules.start_resentment
	attachment = rules.start_attachment


func apply_choice(tag: StringName) -> void:
	var effect: ChoiceEffect = rules.find_effect(tag)
	if effect == null:
		return
	resentment = _clamp_to_range(resentment + effect.resentment_delta)
	attachment = _clamp_to_range(attachment + effect.attachment_delta)
	meters_changed.emit(resentment, attachment)


func restore(saved_resentment: int, saved_attachment: int) -> void:
	resentment = _clamp_to_range(saved_resentment)
	attachment = _clamp_to_range(saved_attachment)
	meters_changed.emit(resentment, attachment)


func _clamp_to_range(value: int) -> int:
	return clampi(value, rules.min_value, rules.max_value)
