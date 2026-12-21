class_name Juntada
extends TareaNivel
## Día 2: el grupo en ronda en Plaza Racing. Al acercarte arranca la charla con los moños y después se van.

@export var dialogue: DialogueLine
## El Moya de siempre de la plaza: se esconde mientras está la juntada.
@export var moya_original: Npc
@export var end_line: String = "Se hace de noche y cada uno se vuelve a su casa..."
## Si es false, el Moya de siempre no vuelve después de la juntada (se fue).
@export var moya_vuelve: bool = true
## Cosas que solo están durante la juntada (por ejemplo, la 110 del Moya).
@export var extras: Array[Node3D] = []

var _active: bool = false
var _player: Player = null

## Rutas relativas (no %): hay más de una juntada en el mismo nivel.
@onready var _group: Node3D = $Grupo
@onready var _trigger: Area3D = $Acercarse


func _init() -> void:
	task_id = &"juntada"


func _ready() -> void:
	_trigger.body_entered.connect(_on_body_entered)


func setup(active: bool, player: Player) -> void:
	_active = active
	_player = player
	if not active:
		_remove_group()
	elif moya_original:
		_set_npc_visible(moya_original, false)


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
	_remove_group()
	if moya_original and moya_vuelve:
		_set_npc_visible(moya_original, true)


func _remove_group() -> void:
	for extra: Node3D in extras:
		if is_instance_valid(extra):
			extra.queue_free()
	extras.clear()
	for npc: Node in _group.get_children():
		npc.queue_free()


func _set_npc_visible(npc: Npc, value: bool) -> void:
	npc.visible = value
	npc.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED
