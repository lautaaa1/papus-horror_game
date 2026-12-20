extends Node3D

@export var start_zone: ZoneData
@export var zones: Array[ZoneData] = []
@export var uber_unlocked: bool = true

var _traveling: bool = false

@onready var _level_loader: LevelLoader = $LevelLoader
@onready var _player: Player = $Player
@onready var _hud: Hud = $HUD
@onready var _dialogue_runner: DialogueRunner = $DialogueRunner
@onready var _dialogue_box: DialogueBox = $DialogueBox
@onready var _pablo_meters: PabloMeters = $PabloMeters
@onready var _celular: Celular = $Celular
@onready var _transicion: Transicion = $Transicion


func _ready() -> void:
	_player.interaction_ray.prompt_shown.connect(_hud.show_prompt)
	_player.interaction_ray.prompt_hidden.connect(_hud.hide_prompt)
	_connect_dialogue()
	_connect_celular()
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


func _connect_celular() -> void:
	_celular.open_requested.connect(_on_celular_open_requested)
	_celular.closed.connect(_player.set_controls_enabled.bind(true))
	_celular.destination_chosen.connect(_travel)


func _on_celular_open_requested() -> void:
	if _traveling or _dialogue_runner.is_running():
		return
	_player.set_controls_enabled(false)
	_celular.open(_destinations(), uber_unlocked)


func _travel(zone: ZoneData) -> void:
	_traveling = true
	_player.set_controls_enabled(false)
	await _transicion.cover(zone.nombre)
	_level_loader.load_zone(zone, zone.spawn)
	await _transicion.reveal()
	_player.set_controls_enabled(true)
	_traveling = false


func _destinations() -> Array[ZoneData]:
	var result: Array[ZoneData] = []
	for zone: ZoneData in zones:
		if zone != null and zone != _level_loader.current_zone:
			result.append(zone)
	return result
