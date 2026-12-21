class_name Npc
extends CharacterBody3D

## main decide qué dice: charla del día, charlas o dialogue.
signal spoken_to(npc: Npc)
signal interacted
signal arrived

const GROUP: StringName = &"npcs"
const BASE_HEIGHT: float = 1.8
const BASE_RADIUS: float = 0.25
const ARRIVE_DISTANCE: float = 0.15
const TURN_SPEED: float = 8.0

@export var character_texture: Texture2D
@export var body_mesh: MeshInstance3D
@export_range(1.4, 2.0, 0.01, "suffix:m") var height_m: float = BASE_HEIGHT
@export var dialogue: DialogueLine
## Si tiene charlas, se usan en vez de [member dialogue].
@export var charlas: CharlasNpc
## Charlas de días puntuales (se dicen una vez ese día, antes que las demás).
@export var del_dia: Array[CharlaDelDia] = []
## Formas del maniquí (blend shapes de tools/maniqui/formas.py): nombre → 0 a 1.
@export var body_shapes: Dictionary[StringName, float] = {}
@export_range(0.5, 4.0, 0.1, "suffix:m/s") var walk_speed: float = 1.3

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _walk_target: Vector3 = Vector3.ZERO
var _walking: bool = false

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


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta
	var horizontal := _walk_velocity(delta)
	velocity.x = horizontal.x
	velocity.z = horizontal.z
	move_and_slide()


func walk_to(target: Vector3) -> void:
	_walk_target = target
	_walking = true


func _walk_velocity(delta: float) -> Vector3:
	if not _walking:
		return Vector3.ZERO
	var to_target := _walk_target - global_position
	to_target.y = 0.0
	if to_target.length() < ARRIVE_DISTANCE:
		_walking = false
		arrived.emit()
		return Vector3.ZERO
	var direction := to_target.normalized()
	rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), 1.0 - exp(-TURN_SPEED * delta))
	return direction * walk_speed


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
	spoken_to.emit(self)
