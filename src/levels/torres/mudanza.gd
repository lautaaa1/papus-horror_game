class_name Mudanza
extends TareaNivel
## Día 1: subir las cajas de la parada al depto. Pablo te encara en el palier de PB y te ayuda con una.

signal progressed(delivered: int, pablo_helped: bool)

const BOX_IN_CABIN: Vector3 = Vector3(0.3, 0.0, -0.3)

@export var pablo: Npc
@export var ascensor: Ascensor
@export var pablo_floor: int = 1
@export var palier_dialogue: DialogueLine
@export var elevator_dialogue: DialogueLine
@export var waiting_dialogue: DialogueLine
@export var elevator_line: String = "Suben en el ascensor..."
@export_multiline var done_line: String = "Listo, ya está todo arriba."

var _active: bool = false
var _delivered: int = 0
var _pablo_helped: bool = false
var _player: Player = null
var _boxes: Array[Caja] = []
var _stacked: Array[Node] = []

@onready var _entrega: Interactable = %Entrega
@onready var _palier: Area3D = %PalierPB
@onready var _mark: Node3D = %Marca


func _init() -> void:
	task_id = &"mudanza"


func _ready() -> void:
	for box: Caja in %Pila.get_children():
		_boxes.append(box)
		box.picked.connect(_on_box_picked)
	_stacked = %Apiladas.get_children()
	for stacked: Caja in _stacked:
		stacked.set_grabbable(false)
	_entrega.interacted.connect(_on_box_delivered)
	_palier.body_entered.connect(_on_palier_entered)


func restore(delivered: int, pablo_helped: bool) -> void:
	_delivered = delivered
	_pablo_helped = pablo_helped


func setup(active: bool, player: Player) -> void:
	_active = active
	if not active:
		_delivered = _boxes.size()
	_player = player
	for i: int in _boxes.size():
		_boxes[i].visible = active and i < _boxes.size() - _delivered
	if active:
		if _pablo_helped:
			_send_pablo_home()
		else:
			pablo.global_transform = %PabloPalier.global_transform
			pablo.dialogue = waiting_dialogue
	_refresh()


func speakers() -> Array[Npc]:
	return [pablo]


func progress_text() -> String:
	return "%d/%d" % [_delivered, _boxes.size()]


func _refresh() -> void:
	var carrying := _player != null and _player.carrying
	for box: Caja in _boxes:
		box.set_grabbable(_active and box.visible and not carrying)
	_entrega.set_enabled(_active and carrying)
	_mark.visible = _active and carrying
	for i: int in _stacked.size():
		_stacked[i].visible = i < _delivered


func _on_box_picked(box: Caja) -> void:
	if _player.carrying:
		return
	box.hide()
	_player.set_carrying(true)
	_refresh()


func _on_box_delivered() -> void:
	if not _player.carrying:
		return
	_player.set_carrying(false)
	_delivered += 1
	_refresh()
	progressed.emit(_delivered, _pablo_helped)
	progress_changed.emit(task_id, progress_text())
	if _delivered == _boxes.size():
		var line := DialogueLine.new()
		line.text = done_line
		dialogue_requested.emit(line, completed.emit.bind(task_id))


func _on_palier_entered(body: Node3D) -> void:
	if body != _player or not _active or _pablo_helped or not _player.carrying:
		return
	dialogue_requested.emit(palier_dialogue, cut_requested.emit.bind(elevator_line, _ride_with_pablo, _say_goodbye))


func _ride_with_pablo() -> void:
	ascensor.place_at(pablo_floor)
	_player.global_transform = %JugadorCabina.global_transform
	pablo.global_transform = %PabloCabina.global_transform
	var box := _last_box_in_pile()
	if box != null:
		box.reparent(ascensor.cabin(), false)
		box.position = BOX_IN_CABIN
		box.show()
	_pablo_helped = true
	progressed.emit(_delivered, _pablo_helped)
	_refresh()


func _say_goodbye() -> void:
	dialogue_requested.emit(elevator_dialogue, _pablo_leaves)


func _pablo_leaves() -> void:
	pablo.walk_to(%PabloSalida1.global_position)
	await pablo.arrived
	pablo.walk_to(%PabloSalida2.global_position)
	await pablo.arrived
	_send_pablo_home()


func _send_pablo_home() -> void:
	pablo.hide()
	pablo.process_mode = Node.PROCESS_MODE_DISABLED


func _last_box_in_pile() -> Caja:
	for i: int in range(_boxes.size() - 1, -1, -1):
		if _boxes[i].visible and _boxes[i].get_parent() == %Pila:
			return _boxes[i]
	return null
