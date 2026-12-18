extends Node3D

@onready var _level: Node3D = $TorresPiso
@onready var _player: Player = $Player
@onready var _hud: Hud = $HUD
@onready var _dialogue_runner: DialogueRunner = $DialogueRunner
@onready var _dialogue_box: DialogueBox = $DialogueBox
@onready var _pablo_meters: PabloMeters = $PabloMeters


func _ready() -> void:
	_place_player_at_spawn()
	_player.interaction_ray.prompt_shown.connect(_hud.show_prompt)
	_player.interaction_ray.prompt_hidden.connect(_hud.hide_prompt)
	_connect_dialogue()


func _place_player_at_spawn() -> void:
	var spawn: Marker3D = _level.get_node_or_null("%PlayerSpawn") as Marker3D
	if spawn == null:
		push_warning("El nivel '%s' no tiene PlayerSpawn; el jugador aparece en el origen." % _level.name)
		return
	_player.global_transform = spawn.global_transform


func _connect_dialogue() -> void:
	for npc: Npc in get_tree().get_nodes_in_group(Npc.GROUP):
		npc.talk_requested.connect(_dialogue_runner.start)
	_dialogue_runner.dialogue_started.connect(_player.set_controls_enabled.bind(false))
	_dialogue_runner.dialogue_finished.connect(_player.set_controls_enabled.bind(true))
	_dialogue_runner.line_shown.connect(_dialogue_box.show_line)
	_dialogue_runner.dialogue_finished.connect(_dialogue_box.close)
	_dialogue_box.advance_requested.connect(_dialogue_runner.advance)
	_dialogue_box.choice_selected.connect(_dialogue_runner.choose)
	_dialogue_runner.choice_made.connect(_pablo_meters.apply_choice)
