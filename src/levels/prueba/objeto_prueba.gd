extends CSGBox3D

@export var idle_color: Color = Color(0.8, 0.8, 0.8)
@export var active_color: Color = Color(0.8, 0.1, 0.1)

var _active: bool = false

@onready var _material: StandardMaterial3D = material as StandardMaterial3D


func _ready() -> void:
	_material.albedo_color = idle_color


func _on_interactable_interacted() -> void:
	_active = not _active
	_material.albedo_color = active_color if _active else idle_color
