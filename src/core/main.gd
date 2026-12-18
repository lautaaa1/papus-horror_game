extends Node3D

@onready var _level: Node3D = $TorresPiso
@onready var _player: Player = $Player
@onready var _hud: Hud = $HUD


func _ready() -> void:
	_place_player_at_spawn()
	_player.interaction_ray.prompt_shown.connect(_hud.show_prompt)
	_player.interaction_ray.prompt_hidden.connect(_hud.hide_prompt)


func _place_player_at_spawn() -> void:
	var spawn: Marker3D = _level.get_node_or_null("%PlayerSpawn") as Marker3D
	if spawn == null:
		push_warning("El nivel '%s' no tiene PlayerSpawn; el jugador aparece en el origen." % _level.name)
		return
	_player.global_transform = spawn.global_transform
