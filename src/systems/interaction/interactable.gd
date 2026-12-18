class_name Interactable
extends Area3D

signal interacted

@export var prompt_text: String = "Usar"


func interact() -> void:
	interacted.emit()
