class_name Juntada
extends TareaNivel
## Día 2: el grupo en ronda en Plaza Racing. Al acercarte arranca la charla con los moños y después se van.

@export var dialogue: DialogueLine
## El Moya de siempre de la plaza: se esconde mientras está la juntada.
@export var moya_original: Npc
@export var end_line: String = "Se hace de noche y cada uno se vuelve a su casa..."

var _active: bool = false
var _player: Player = null

@onready var _group: Node3D = %Grupo
@onready var _trigger: Area3D = %Acercarse


func _init() -> void:
	task_id = &"juntada"


func _ready() -> void:
	_trigger.body_entered.connect(_on_body_entered)


func setup(active: bool, player: Player) -> void:
	_active = active
	_player = player
	_set_group_visible(active)
	if moya_original:
		_set_npc_visible(moya_original, not active)


func speakers() -> Array[Npc]:
	var result: Array[Npc] = []
	for npc: Npc in _group.get_children():
		result.append(npc)
	return result


func _on_body_entered(body: Node3D) -> void:
	if not _active or body != _player:
		return
	dialogue_requested.emit(dialogue, cut_requested.emit.bind(end_line, _disband, completed.emit.bind(task_id)))


func _disband() -> void:
	_active = false
	_set_group_visible(false)
	if moya_original:
		_set_npc_visible(moya_original, true)


func _set_group_visible(value: bool) -> void:
	for npc: Npc in _group.get_children():
		_set_npc_visible(npc, value)


func _set_npc_visible(npc: Npc, value: bool) -> void:
	npc.visible = value
	npc.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED
