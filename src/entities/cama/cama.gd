class_name Cama
extends Node3D

signal sleep_requested

const GROUP: StringName = &"camas"

@onready var _interactable: Interactable = %Interactable


func _ready() -> void:
	add_to_group(GROUP)
	_interactable.interacted.connect(sleep_requested.emit)
