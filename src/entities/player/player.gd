class_name Player
extends CharacterBody3D

const MAX_PITCH_DEG: float = 89.0
const FLASHLIGHT_SOUND: AudioStream = preload("res://assets/audio/sfx/interruptor.wav")

@export var walk_speed: float = 3.0
@export var mouse_sensitivity: float = 0.002
@export var carry_speed: float = 1.8
## Correr con Shift: más rápido mientras dure la estamina (no con una caja en la mano).
@export var sprint_speed: float = 5.2
@export var stamina_max: float = 5.0
@export var stamina_regen: float = 0.6

signal stamina_changed(ratio: float)

var carrying: bool = false

var _default_fov: float = 75.0
var _focus_tween: Tween = null

var _gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _controls_enabled: bool = true
var _stamina: float = 5.0
## Si se vacía la estamina, no se puede volver a correr hasta recuperar una parte.
var _exhausted: bool = false
const STAMINA_RECOVER: float = 0.35
var _flashlight: SpotLight3D
var _flashlight_sound: AudioStreamPlayer

@onready var interaction_ray: InteractionRay = %InteractionRay
@onready var _head: Node3D = %Head
@onready var _camera: Camera3D = $Head/Camera3D
@onready var _carried_box: Node3D = %CajaEnMano


func _ready() -> void:
	_default_fov = _camera.fov
	_stamina = stamina_max
	_build_flashlight()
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
	if _stamina <= 0.0:
		_exhausted = true
	elif _exhausted and _stamina >= stamina_max * STAMINA_RECOVER:
		_exhausted = false
	var sprinting := _controls_enabled and not carrying and input_dir != Vector2.ZERO and Input.is_physical_key_pressed(KEY_SHIFT) and not _exhausted
	var stamina := clampf(_stamina + (-delta if sprinting else delta * stamina_regen), 0.0, stamina_max)
	if not is_equal_approx(stamina, _stamina):
		_stamina = stamina
		stamina_changed.emit(_stamina / stamina_max)
	var speed := carry_speed if carrying else (sprint_speed if sprinting else walk_speed)
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed

	move_and_slide()


func set_controls_enabled(enabled: bool) -> void:
	_controls_enabled = enabled
	interaction_ray.set_active(enabled)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if enabled else Input.MOUSE_MODE_VISIBLE



func set_carrying(value: bool) -> void:
	carrying = value
	_carried_box.visible = value


## Gira la vista hacia un punto y hace zoom (para charlas en grupo). fov <= 0 vuelve al normal.
func focus_on(point: Vector3, fov: float = 0.0, duration: float = 0.6) -> void:
	var direction := (point - _camera.global_position).normalized()
	var yaw := atan2(-direction.x, -direction.z)
	var pitch := clampf(asin(direction.y), -deg_to_rad(MAX_PITCH_DEG), deg_to_rad(MAX_PITCH_DEG))
	_tween_view(yaw, pitch, fov if fov > 0.0 else _default_fov, duration)


func clear_focus(duration: float = 0.5) -> void:
	_tween_view(rotation.y, _head.rotation.x, _default_fov, duration)


func _tween_view(yaw: float, pitch: float, fov: float, duration: float) -> void:
	if _focus_tween != null:
		_focus_tween.kill()
	var start_yaw := rotation.y
	_focus_tween = create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_focus_tween.tween_method(func(t: float) -> void: rotation.y = lerp_angle(start_yaw, yaw, t), 0.0, 1.0, duration)
	_focus_tween.tween_property(_head, "rotation:x", pitch, duration)
	_focus_tween.tween_property(_camera, "fov", fov, duration)


func make_camera_current() -> void:
	_camera.make_current()


func _look(relative: Vector2) -> void:
	rotate_y(-relative.x * mouse_sensitivity)
	_head.rotate_x(-relative.y * mouse_sensitivity)
	var max_pitch: float = deg_to_rad(MAX_PITCH_DEG)
	_head.rotation.x = clampf(_head.rotation.x, -max_pitch, max_pitch)


## Prende o apaga la linterna que te dio el Tomi (alumbra hacia donde mirás).
func toggle_flashlight() -> void:
	set_flashlight(not _flashlight.visible)


func set_flashlight(on: bool) -> void:
	if on == _flashlight.visible:
		return
	_flashlight.visible = on
	_flashlight_sound.play()


func _build_flashlight() -> void:
	_flashlight = SpotLight3D.new()
	_flashlight.position = Vector3(0.15, -0.12, 0.0)
	_flashlight.spot_range = 18.0
	_flashlight.spot_angle = 26.0
	_flashlight.spot_attenuation = 0.8
	_flashlight.light_energy = 2.8
	_flashlight.light_color = Color(1.0, 0.95, 0.82)
	_flashlight.shadow_enabled = true
	_flashlight.visible = false
	_camera.add_child(_flashlight)
	_flashlight_sound = AudioStreamPlayer.new()
	_flashlight_sound.stream = FLASHLIGHT_SOUND
	_flashlight_sound.volume_db = -6.0
	add_child(_flashlight_sound)
