class_name Caja
extends Node3D

signal picked(caja: Caja)

@onready var _interactable: Interactable = %Interactable


func _ready() -> void:
	_interactable.interacted.connect(picked.emit.bind(self))


func set_grabbable(grabbable: bool) -> void:
	_interactable.set_enabled(grabbable)
