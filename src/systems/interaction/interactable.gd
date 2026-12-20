class_name Interactable
extends Area3D

signal interacted

@export var prompt_text: String = "Usar"


func interact() -> void:
	interacted.emit()


func set_enabled(enabled: bool) -> void:
	for child: Node in get_children():
		if child is CollisionShape3D:
			child.set_deferred("disabled", not enabled)
