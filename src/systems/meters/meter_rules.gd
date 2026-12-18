class_name MeterRules
extends Resource

@export var effects: Array[ChoiceEffect] = []
@export var min_value: int = 0
@export var max_value: int = 100
@export var start_resentment: int = 0
@export var start_attachment: int = 0


func find_effect(tag: StringName) -> ChoiceEffect:
	for effect: ChoiceEffect in effects:
		if effect.tag == tag:
			return effect
	return null
