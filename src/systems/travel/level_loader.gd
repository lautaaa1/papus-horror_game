class_name LevelLoader
extends Node3D

signal level_loaded(level: Node3D, spawn: Transform3D)

const SPAWNS_NODE: String = "Spawns"
const DEFAULT_SPAWN: NodePath = ^"%PlayerSpawn"

var current_zone: ZoneData = null

var _level: Node3D = null


func load_zone(zone: ZoneData, spawn_name: StringName = &"") -> void:
	if zone == null or zone.escena == null:
		push_error("LevelLoader: la zona no tiene escena.")
		return
	_unload_current()
	_level = zone.escena.instantiate() as Node3D
	add_child(_level)
	current_zone = zone
	var target := spawn_name if not spawn_name.is_empty() else zone.spawn
	level_loaded.emit(_level, _find_spawn(target))


func _unload_current() -> void:
	if _level == null:
		return
	# Sacarlo del árbol ya: así sus NPCs dejan el grupo antes de cargar el nuevo.
	remove_child(_level)
	_level.queue_free()
	_level = null


func _find_spawn(spawn_name: StringName) -> Transform3D:
	var marker := _level.get_node_or_null(NodePath("%s/%s" % [SPAWNS_NODE, spawn_name])) as Node3D
	if marker == null:
		marker = _level.get_node_or_null(DEFAULT_SPAWN) as Node3D
	if marker == null:
		push_warning("El nivel '%s' no tiene el spawn '%s' ni PlayerSpawn; el jugador aparece en el origen." % [_level.name, spawn_name])
		return global_transform
	return marker.global_transform
