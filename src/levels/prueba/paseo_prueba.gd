extends Node
## Solo para el nivel de prueba: hace caminar a un NPC entre puntos para ver la animación.

@export var npc: Npc
@export var points: Array[Vector3] = []
@export var pause_seconds: float = 1.0

var _next_index: int = 0


func _ready() -> void:
	npc.arrived.connect(_on_arrived)
	_walk_to_next()


func _on_arrived() -> void:
	await get_tree().create_timer(pause_seconds).timeout
	_walk_to_next()


func _walk_to_next() -> void:
	npc.walk_to(points[_next_index])
	_next_index = (_next_index + 1) % points.size()
