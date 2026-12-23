class_name TareaNivel
extends Node3D
## Tarea que vive en un nivel (la mudanza, la juntada...). main la conecta y le avisa si está pendiente hoy.

signal dialogue_requested(line: DialogueLine, after: Callable)
signal cut_requested(line: String, action: Callable, after: Callable)
signal progress_changed(task_id: StringName, text: String)
signal completed(task_id: StringName)

const GROUP: StringName = &"tareas_dia"

@export var task_id: StringName


func _enter_tree() -> void:
	add_to_group(GROUP)


func setup(_active: bool, _player: Player) -> void:
	pass


func progress_text() -> String:
	return ""


## NPCs que hablan en las charlas de esta tarea: la cámara enfoca al que habla.
func speakers() -> Array[Npc]:
	return []


## Si devuelve true, main no le da a este NPC su charla de siempre (la tarea maneja lo que pasa con él).
func handles_npc(_npc: Npc) -> bool:
	return false


## Opción elegida en una charla (por si la tarea la necesita).
func choice(_tag: StringName) -> void:
	pass
