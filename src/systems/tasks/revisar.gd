class_name Revisar
extends TareaNivel
## Tarea de mirar algo (con E): muestra un diálogo y se cumple al terminarlo. Solo se puede usar mientras está activa.

@export var dialogue: DialogueLine

var _active: bool = false

@onready var _interactable: Interactable = $Interactable


func _ready() -> void:
	_interactable.interacted.connect(_on_used)


func setup(active: bool, _player: Player) -> void:
	_active = active
	_interactable.set_enabled(active)


func _on_used() -> void:
	if not _active:
		return
	_active = false
	_interactable.set_enabled(false)
	dialogue_requested.emit(dialogue, completed.emit.bind(task_id))
