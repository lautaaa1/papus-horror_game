class_name LlegarA
extends TareaNivel
## Tarea de llegar a un lugar: se cumple apenas el jugador entra al área hija (Area3D).

## Si tiene diálogo, al llegar se muestra y la tarea se cumple al terminarlo.
@export var dialogue: DialogueLine

var _active: bool = false
var _player: Player = null

@onready var _area: Area3D = $Area


func _ready() -> void:
	_area.body_entered.connect(_on_body_entered)


func setup(active: bool, player: Player) -> void:
	_active = active
	_player = player
	if active and _area.overlaps_body(player):
		_finish.call_deferred()


func _on_body_entered(body: Node3D) -> void:
	if _active and body == _player:
		_finish()


func _finish() -> void:
	if not _active:
		return
	_active = false
	if dialogue != null:
		dialogue_requested.emit(dialogue, completed.emit.bind(task_id))
	else:
		completed.emit(task_id)
