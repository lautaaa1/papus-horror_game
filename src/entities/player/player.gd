class_name Player
extends CharacterBody3D

const MAX_PITCH_DEG: float = 89.0

@export var walk_speed: float = 3.0
@export var mouse_sensitivity: float = 0.002
@export var carry_speed: float = 1.8

var carrying: bool = false

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _controls_enabled: bool = true

@onready var interaction_ray: InteractionRay = %InteractionRay
@onready var _head: Node3D = %Head
@onready var _camera: Camera3D = $Head/Camera3D
@onready var _carried_box: Node3D = %CajaEnMano
@onready var _pasos: Pasos = %Pasos


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _unhandled_input(event: InputEvent) -> void:
	if not _controls_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_look(event.relative)
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= _gravity * delta

	var input_dir: Vector2 = Vector2.ZERO
	if _controls_enabled:
		input_dir = Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0.0, input_dir.y)).normalized()
	var speed := carry_speed if carrying else walk_speed
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	move_and_slide()


func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	interaction_ray.set_active(enabled)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if enabled else Input.MOUSE_MODE_VISIBLE



func scan_surfaces(level: Node) -> void:
	_pasos.scan(level)


func set_carrying(value: bool) -> void:
	carrying = value
	_carried_box.visible = value


func make_camera_current() -> void:
	_camera.make_current()


func _look(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity)
	_head.rotate_x(-relative.y * mouse_sensitivity)
	var max_pitch: float = deg_to_rad(MAX_PITCH_DEG)
	_head.rotation.x = clampf(_head.rotation.x, -max_pitch, max_pitch)
