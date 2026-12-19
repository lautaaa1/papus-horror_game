extends Node3D

@export var start_zone: ZoneData

@onready var _level_loader: LevelLoader = $LevelLoader
@onready var _player: Player = $Player
@onready var _hud: Hud = $HUD
@onready var _dialogue_runner: DialogueRunner = $DialogueRunner
@onready var _dialogue_box: DialogueBox = $DialogueBox
@onready var _pablo_meters: PabloMeters = $PabloMeters


func _ready() -> void:
	_player.interaction_ray.prompt_shown.connect(_hud.show_prompt)
	_player.interaction_ray.prompt_hidden.connect(_hud.hide_prompt)
	_connect_dialogue()
	_level_loader.level_loaded.connect(_on_level_loaded)
	_level_loader.load_zone(start_zone)


func _on_level_loaded(level: Node3D, spawn: Transform3D) -> void:
	_player.global_transform = spawn
	_connect_npcs(level)


func _connect_npcs(level: Node3D) -> void:
	for npc: Npc in get_tree().get_nodes_in_group(Npc.GROUP):
		if level.is_ancestor_of(npc):
			npc.talk_requested.connect(_dialogue_runner.start)


func _connect_dialogue() -> void:
	_dialogue_runner.dialogue_started.connect(_player.set_controls_enabled.bind(false))
	_dialogue_runner.dialogue_finished.connect(_player.set_controls_enabled.bind(true))
	_dialogue_runner.line_shown.connect(_dialogue_box.show_line)
	_dialogue_runner.dialogue_finished.connect(_dialogue_box.close)
	_dialogue_box.advance_requested.connect(_dialogue_runner.advance)
	_dialogue_box.choice_selected.connect(_dialogue_runner.choose)
	_dialogue_runner.choice_made.connect(_pablo_meters.apply_choice)
