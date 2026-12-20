class_name Ambiente
extends Node
## Sonido ambiente: "adentro" si hay techo sobre el jugador, "calle" si no. Cruza los dos de a poco.

const CHECK_EVERY: float = 0.25
const SILENT_DB: float = -60.0

@export var target: Node3D
@export_range(1.0, 20.0, 0.5, "suffix:m") var ceiling_distance: float = 8.0
@export var fade_speed: float = 1.5
@export var street_db: float = -12.0
@export var inside_db: float = -10.0

var _active: bool = false
var _inside: bool = false
var _timer: float = 0.0
var _weight_street: float = 0.0
var _weight_inside: float = 0.0

@onready var _street: AudioStreamPlayer = %Calle
@onready var _inside_player: AudioStreamPlayer = %Adentro


func _ready() -> void:
	for player: AudioStreamPlayer in [_street, _inside_player]:
		_set_loop(player.stream)
		player.volume_db = SILENT_DB


func set_active(active: bool) -> void:
	_active = active
	if active:
		_check()
		for player: AudioStreamPlayer in [_street, _inside_player]:
			if not player.playing:
				player.play()


func _process(delta: float) -> void:
	_timer -= delta
	if _active and _timer <= 0.0:
		_timer = CHECK_EVERY
		_check()
	_weight_street = move_toward(_weight_street, 1.0 if _active and not _inside else 0.0, fade_speed * delta)
	_weight_inside = move_toward(_weight_inside, 1.0 if _active and _inside else 0.0, fade_speed * delta)
	_apply(_street, _weight_street, street_db)
	_apply(_inside_player, _weight_inside, inside_db)


func _check() -> void:
	if target == null or not target.is_inside_tree():
		return
	var from := target.global_position + Vector3.UP * 1.8
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.UP * ceiling_distance, 1)
	_inside = not target.get_world_3d().direct_space_state.intersect_ray(query).is_empty()


func _apply(player: AudioStreamPlayer, weight: float, full_db: float) -> void:
	player.volume_db = lerpf(SILENT_DB, full_db, sqrt(weight))
	if weight <= 0.0 and not _active and player.playing:
		player.stop()


func _set_loop(stream: AudioStream) -> void:
	if stream is AudioStreamOggVorbis:
		(stream as AudioStreamOggVorbis).loop = true
