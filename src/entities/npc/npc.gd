class_name Npc
extends CharacterBody3D

@export var face_texture: Texture2D

@onready var _head: MeshInstance3D = %Cabeza


func _ready() -> void:
	_apply_face()


func _apply_face() -> void:
	var material := _head.get_active_material(0) as StandardMaterial3D
	material.albedo_texture = face_texture
