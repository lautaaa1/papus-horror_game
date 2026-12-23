class_name VisiblePorDia
extends Node3D
## Algo que solo está ciertos días (y, si se elige, solo en un camino con Pablo: burlon, neutral o defensor).
## main lo prende o lo apaga al cargar el nivel.

const GROUP: StringName = &"por_dia"

@export_range(1, 7) var desde_dia: int = 1
@export_range(1, 7) var hasta_dia: int = 7
## Vacío: en todos los caminos.
@export var camino: StringName
## Si no está vacía, aparece recién cuando esa tarea del día ya está hecha.
@export var tras_tarea: StringName


func _enter_tree() -> void:
	add_to_group(GROUP)


func apply(day: int, path: StringName, done: Array[StringName]) -> void:
	var on := day >= desde_dia and day <= hasta_dia and (camino.is_empty() or camino == path)
	on = on and (tras_tarea.is_empty() or tras_tarea in done)
	visible = on
	process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED
	for body: CollisionObject3D in find_children("*", "CollisionObject3D", true, false):
		if not body.has_meta(&"layer"):
			body.set_meta(&"layer", body.collision_layer)
		body.set_deferred("collision_layer", int(body.get_meta(&"layer")) if on else 0)
