class_name Pasos
extends Node
## Pasos del jugador: suena un paso cada tantos metros caminados (el mismo sonido en todo el juego).

const STEPS: Array[AudioStream] = [
	preload("res://assets/audio/sfx/pasos/paso_1.ogg"),
	preload("res://assets/audio/sfx/pasos/paso_2.ogg"),
	preload("res://assets/audio/sfx/pasos/paso_3.ogg"),
]

@export var body: CharacterBody3D
@export_range(0.3, 2.0, 0.05, "suffix:m") var stride: float = 0.85
@export var pitch_variation: float = 0.08

var _distance: float = 0.0
var _last_index: int = -1

@onready var _player: AudioStreamPlayer = %Reproductor


func _physics_process(delta: float) -> void:
	if not body.is_on_floor():
		return
	var speed := Vector2(body.velocity.x, body.velocity.z).length()
	if speed < 0.1:
		_distance = stride * 0.5
		return
	_distance += speed * delta
	if _distance >= stride:
		_distance = 0.0
		_play_step()


func _play_step() -> void:
	var index := randi() % STEPS.size()
	if index == _last_index:
		index = (index + 1) % STEPS.size()
	_last_index = index
	_player.stream = STEPS[index]
	_player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	_player.play()
