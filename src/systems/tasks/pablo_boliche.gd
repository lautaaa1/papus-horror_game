class_name PabloBoliche
extends TareaNivel
## Día 7: Pablo aparece de a poco en el boliche. Lo ves a lo lejos y, si te acercás o lo mirás un rato, desaparece
## y aparece en otro lado (la pista, la barra, la puerta del baño). Al final se queda con el Tavo y te habla
## según cómo lo trataste. Después se pierde entre la gente, para el lado de los baños.

const RESPIRACION: AudioStream = preload("res://assets/audio/sfx/pablo/respiracion.ogg")
const NEAR_DISTANCE: float = 5.0
const LOOK_TIME: float = 1.4
const LOOK_ANGLE_DEG: float = 12.0

@export var pablo: Npc
## Lugares donde se aparece, en orden. El último es al lado del Tavo, donde se queda.
@export var apariciones: Array[Marker3D] = []
@export var charla: DialogueLine
@export var charla_burlon: DialogueLine
@export var charla_defensor: DialogueLine
@export var se_va: Marker3D
@export var texto_se_va: String = "Pablo se pierde entre la gente, para el lado de los baños."

## Lo pone main antes de activar la tarea.
var camino: StringName = &"neutral"
var _player: Player
var _active: bool = false
var _index: int = -1
var _look: float = 0.0
var _talked: bool = false

@onready var _area: Area3D = $HablarConPablo


func _ready() -> void:
	_area.body_entered.connect(_on_area)


func setup(active: bool, player: Player) -> void:
	_player = player
	_active = active
	_set_pablo_visible(false)
	if active:
		_appear(0)


func speakers() -> Array[Npc]:
	var result: Array[Npc] = [pablo]
	var tavo := get_parent().get_node_or_null(^"Noche/Tavo") as Npc
	if tavo != null:
		result.append(tavo)
	return result


func _process(delta: float) -> void:
	if not _active or _index < 0 or _index >= apariciones.size() - 1 or _player == null:
		return
	var to_pablo := pablo.global_position - _player.global_position
	_face_player()
	var camera := get_viewport().get_camera_3d()
	var looking := camera != null and rad_to_deg((-camera.global_basis.z).angle_to((pablo.global_position + Vector3.UP * 1.5) - camera.global_position)) < LOOK_ANGLE_DEG
	_look = _look + delta if looking else maxf(_look - delta, 0.0)
	if to_pablo.length() < NEAR_DISTANCE or _look > LOOK_TIME:
		_appear(_index + 1)


func _appear(index: int) -> void:
	_index = index
	_look = 0.0
	pablo.global_transform = apariciones[index].global_transform
	_set_pablo_visible(true)
	_face_player()
	if index > 0:
		_breath()


func _face_player() -> void:
	var to := _player.global_position - pablo.global_position
	pablo.rotation.y = atan2(to.x, to.z)


func _on_area(body: Node3D) -> void:
	if not _active or _talked or body != _player or _index != apariciones.size() - 1:
		return
	_talked = true
	_face_player()
	var line := charla
	if camino == &"burlon" and charla_burlon != null:
		line = charla_burlon
	elif camino == &"defensor" and charla_defensor != null:
		line = charla_defensor
	dialogue_requested.emit(line, cut_requested.emit.bind(texto_se_va, _leave, completed.emit.bind(task_id)))


func _leave() -> void:
	_active = false
	if se_va != null:
		pablo.global_transform = se_va.global_transform
	_set_pablo_visible(false)


func _breath() -> void:
	var sound := AudioStreamPlayer3D.new()
	sound.stream = RESPIRACION
	sound.volume_db = -4.0
	pablo.add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()


func _set_pablo_visible(value: bool) -> void:
	pablo.visible = value
	pablo.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED
