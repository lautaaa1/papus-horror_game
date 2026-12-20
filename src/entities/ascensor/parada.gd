class_name ParadaAscensor
extends Node3D

signal called

@onready var _door_mesh: MeshInstance3D = %PuertaMesh
@onready var _door_shape: CollisionShape3D = %PuertaColision


func set_open(open: bool) -> void:
	_door_mesh.visible = not open
	_door_shape.set_deferred("disabled", open)


func _on_boton_llamada_interacted() -> void:
	called.emit()
