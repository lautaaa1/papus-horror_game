class_name AparicionPablo
extends TareaNivel
## Día 7: llegás a un lugar del boliche y ahí está Pablo. La cámara se le acerca de golpe con un sonido de impacto,
## él desaparece y vuelve el juego. Se cumple al terminar.

const IMPACTO: AudioStream = preload("res://assets/audio/sfx/pablo/impacto_pablo.ogg")
const FACE_HEIGHT: float = 0.92

@export var pablo: Npc
@export var lugar: Marker3D
@export var zoom_fov: float = 22.0
@export var zoom_time: float = 0.25
@export var hold_time: float = 1.8

var _active: bool = false
var _player: Player

@onready var _area: Area3D = $Area


func _ready() -> void:
	_area.body_entered.connect(_on_body_entered)


func setup(active: bool, player: Player) -> void:
	_active = active
	_player = player
	if active and _area.overlaps_body(player):
		_reveal.call_deferred()


func _on_body_entered(body: Node3D) -> void:
	if _active and body == _player:
		_reveal()


func _reveal() -> void:
	if not _active:
		return
	_active = false
	pablo.global_transform = lugar.global_transform
	var to := _player.global_position - pablo.global_position
	pablo.rotation.y = atan2(to.x, to.z)
	_set_pablo_visible(true)
	_player.set_controls_enabled(false)
	var sound := AudioStreamPlayer.new()
	sound.stream = IMPACTO
	sound.volume_db = 9.0
	add_child(sound)
	var musica := get_tree().get_nodes_in_group(&"musica_boliche")
	for m: Node in musica:
		create_tween().tween_property(m, ^"volume_db", m.volume_db - 18.0, 0.1)
	sound.finished.connect(sound.queue_free)
	sound.play()
	_player.focus_on(pablo.global_position + Vector3.UP * pablo.height_m * FACE_HEIGHT, zoom_fov, zoom_time)
	await get_tree().create_timer(zoom_time + hold_time).timeout
	_set_pablo_visible(false)
	_player.clear_focus(0.4)
	for m: Node in musica:
		create_tween().tween_property(m, ^"volume_db", m.volume_db + 18.0, 0.8)
	await get_tree().create_timer(0.4).timeout
	_player.set_controls_enabled(true)
	completed.emit(task_id)


func _set_pablo_visible(value: bool) -> void:
	pablo.visible = value
	pablo.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED
