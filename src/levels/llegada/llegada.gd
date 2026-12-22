class_name Llegada
extends Node3D
## Cinemática de llegada: el auto de la Celia avanza por la avenida mientras Tomi y el jugador charlan.

const BUMP_FAST: float = 17.0
const BUMP_SLOW: float = 7.3
## Tema que suena bajito en el auto del Tomi (arranca en el segundo 2,55 del original y sigue hasta el final).
const MUSIC: AudioStream = preload("res://assets/audio/music/auto_tomi.ogg")
const MUSIC_VOLUME_DB: float = -16.0

@export var dialogue: DialogueLine
@export_range(1.0, 20.0, 0.5, "suffix:m/s") var speed: float = 9.0
@export_range(0.0, 0.05, 0.001, "suffix:m") var bump: float = 0.006

@export_group("Cámara")
## Hacia dónde gira la cámara: mirando la calle o mirando a Tomi cuando habla.
@export_range(-30.0, 30.0, 1.0, "suffix:°") var road_yaw: float = 8.0
@export_range(0.0, 90.0, 1.0, "suffix:°") var driver_yaw: float = 62.0
@export var turn_speed: float = 2.5

@export_group("Tomi")
## Cada cuánto Tomi te mira de reojo y cuánto dura.
@export var glance_every: float = 5.0
@export var glance_time: float = 1.2
@export_range(0.0, 90.0, 1.0, "suffix:°") var glance_angle: float = 35.0

var _time: float = 0.0
var _camera_base: Vector3 = Vector3.ZERO
var _yaw_target: float = 0.0
var _yaw: float = 0.0

@onready var _car: Node3D = %Auto
@onready var _camera: Camera3D = %Camara
@onready var _tomi: Npc = %Tomi
@onready var _tomi_animator: NpcAnimator = %Tomi.get_node("Animador")
@onready var _motor: AudioStreamPlayer = %Motor


func _ready() -> void:
	_tomi.set_physics_process(false)
	_tomi_animator.sitting = true
	_tomi_animator.max_yaw = glance_angle
	_tomi_animator.look_margin = 90.0
	_tomi_animator.look_at_player = false
	_camera_base = _camera.position
	_yaw = deg_to_rad(road_yaw)
	_yaw_target = _yaw
	set_process(false)


func start() -> void:
	_camera.make_current()
	set_process(true)
	(_motor.stream as AudioStreamOggVorbis).loop = true
	_motor.play()
	var music := AudioStreamPlayer.new()
	music.stream = MUSIC
	music.volume_db = MUSIC_VOLUME_DB
	add_child(music)
	music.play()


func look_at_driver(enabled: bool) -> void:
	_yaw_target = deg_to_rad(driver_yaw if enabled else road_yaw)


func _process(delta: float) -> void:
	_time += delta
	_car.position.z -= speed * delta
	_yaw = lerp_angle(_yaw, _yaw_target, 1.0 - exp(-turn_speed * delta))
	_camera.rotation.y = _yaw
	_camera.position = _camera_base + Vector3(0.0, sin(_time * BUMP_FAST) * bump * 0.6 + sin(_time * BUMP_SLOW) * bump, 0.0)
	_tomi_animator.look_at_player = fmod(_time, glance_every) < glance_time
