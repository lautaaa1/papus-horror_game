class_name PuertaPablo
extends TareaNivel
## Evento del día 4: olor en la puerta de Pablo y, al darte vuelta, Pablo está atrás tuyo.

const APPEAR_SOUND: AudioStream = preload("res://assets/audio/sfx/pablo/aparicion.ogg")
const APPEAR_VOLUME_DB: float = 6.0
const BEHIND_DISTANCE: float = 1.3
const TURN_FOV: float = 45.0
const TURN_TIME: float = 0.12

@export var pablo: Npc
@export var smell_dialogue: DialogueLine
@export var pablo_dialogue: DialogueLine

var _active: bool = false
var _player: Player = null

@onready var _area: Area3D = $Area


func _init() -> void:
	task_id = &"olor_pablo"


func _ready() -> void:
	_area.body_entered.connect(_on_body_entered)


func setup(active: bool, player: Player) -> void:
	_active = active
	_player = player
	if active:
		_set_pablo_visible(false)


func speakers() -> Array[Npc]:
	return [pablo]


func _on_body_entered(body: Node3D) -> void:
	if not _active or body != _player:
		return
	_active = false
	dialogue_requested.emit(smell_dialogue, _scare)


func _scare() -> void:
	var forward := -_player.global_basis.z
	forward.y = 0.0
	var spot := _player.global_position - forward.normalized() * BEHIND_DISTANCE
	pablo.global_position = spot
	var to_player := _player.global_position - spot
	pablo.rotation.y = atan2(to_player.x, to_player.z)
	_set_pablo_visible(true)
	_player.set_controls_enabled(false)
	_play_appear()
	_player.focus_on(spot + Vector3.UP * pablo.height_m * 0.92, TURN_FOV, TURN_TIME)
	await get_tree().create_timer(TURN_TIME + 0.35).timeout
	dialogue_requested.emit(pablo_dialogue, _pablo_leaves)


func _pablo_leaves() -> void:
	_set_pablo_visible(false)
	completed.emit(task_id)


func _set_pablo_visible(value: bool) -> void:
	pablo.visible = value
	pablo.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED


## El golpe del susto suena justo cuando la cámara se da vuelta, fuerte.
func _play_appear() -> void:
	var player := AudioStreamPlayer.new()
	player.stream = APPEAR_SOUND
	player.volume_db = APPEAR_VOLUME_DB
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()
