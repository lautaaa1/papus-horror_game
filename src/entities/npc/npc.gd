class_name Npc
extends CharacterBody3D

signal talk_requested(dialogue: DialogueLine)
signal interacted

const GROUP: StringName = &"npcs"
const BASE_HEIGHT: float = 1.8
const BASE_RADIUS: float = 0.25

@export var character_texture: Texture2D
@export var body_mesh: MeshInstance3D
@export_range(1.4, 2.0, 0.01, "suffix:m") var height_m: float = BASE_HEIGHT
@export var dialogue: DialogueLine
## Formas del maniquí (blend shapes de tools/maniqui/formas.py): nombre → 0 a 1.
@export var body_shapes: Dictionary[StringName, float] = {}

@onready var _model: Node3D = %Modelo
@onready var _collision: CollisionShape3D = %Colision
@onready var _interactable: Interactable = %Interactable
@onready var _interact_shape: CollisionShape3D = %ZonaHablar


func _ready() -> void:
	_apply_texture()
	_apply_height()
	_apply_body_shapes()
	add_to_group(GROUP)
	_interactable.interacted.connect(_on_interacted)


func _apply_texture() -> void:
	var material := body_mesh.get_active_material(0) as StandardMaterial3D
	material.albedo_texture = character_texture


func _apply_height() -> void:
	var factor := height_m / BASE_HEIGHT
	_model.scale = Vector3.ONE * factor
	var shape := _collision.shape as CapsuleShape3D
	shape.radius = BASE_RADIUS * factor
	shape.height = height_m
	_collision.position.y = height_m / 2.0
	_interact_shape.position.y = _collision.position.y


func _apply_body_shapes() -> void:
	for shape_name: StringName in body_shapes:
		var index := body_mesh.find_blend_shape_by_name(shape_name)
		if index < 0:
			push_warning("%s: el modelo no tiene la forma %s" % [name, shape_name])
			continue
		body_mesh.set_blend_shape_value(index, body_shapes[shape_name])


func _on_interacted() -> void:
	interacted.emit()
	if dialogue:
		talk_requested.emit(dialogue)
