extends Node3D

@export var start_zone: ZoneData
@export var zones: Array[ZoneData] = []
@export var show_avatar_creator: bool = true

const TRAVEL_TAG_PREFIX: String = "viaje_"
const BED_SPAWN: StringName = &"Cama"

var avatar: AvatarData = AvatarData.new()

var _traveling: bool = false
var _chosen_zone: ZoneData = null

@onready var _level_loader: LevelLoader = $LevelLoader
@onready var _player: Player = $Player
@onready var _hud: Hud = $HUD
@onready var _dialogue_runner: DialogueRunner = $DialogueRunner
@onready var _dialogue_box: DialogueBox = $DialogueBox
@onready var _pablo_meters: PabloMeters = $PabloMeters
@onready var _transicion: Transicion = $Transicion
@onready var _creador_avatar: CreadorAvatar = $CreadorAvatar
@onready var _day_cycle: DayCycle = $DayCycle
@onready var _cartel_dia: CartelDia = $CartelDia


func _ready() -> void:
	_player.interaction_ray.prompt_shown.connect(_hud.show_prompt)
	_player.interaction_ray.prompt_hidden.connect(_hud.hide_prompt)
	_connect_dialogue()
	_level_loader.level_loaded.connect(_on_level_loaded)
	_level_loader.load_zone(start_zone)
	_start_game()


func _start_game() -> void:
	if not show_avatar_creator:
		_play_day_card(false)
		return
	_player.set_controls_enabled(false)
	_creador_avatar.avatar_confirmed.connect(_on_avatar_confirmed)
	_creador_avatar.open()


func _on_avatar_confirmed(data: AvatarData) -> void:
	avatar = data
	_creador_avatar.close()
	_play_day_card(false)


func _on_sleep_requested() -> void:
	if _traveling or not _day_cycle.has_next_day():
		return
	_day_cycle.advance()
	_play_day_card(true)


func _play_day_card(wake_up_in_bed: bool) -> void:
	_traveling = true
	_player.set_controls_enabled(false)
	var day := _day_cycle.current
	await _cartel_dia.cover(day.numero, day.titulo)
	if wake_up_in_bed:
		_level_loader.load_zone(_level_loader.current_zone, BED_SPAWN)
	await _cartel_dia.reveal()
	_player.set_controls_enabled(true)
	_traveling = false


func _on_level_loaded(level: Node3D, spawn: Transform3D) -> void:
	_player.global_transform = spawn
	_connect_npcs(level)
	_connect_autos(level)
	_connect_camas(level)


func _connect_npcs(level: Node3D) -> void:
	for npc: Npc in get_tree().get_nodes_in_group(Npc.GROUP):
		if level.is_ancestor_of(npc):
			npc.talk_requested.connect(_dialogue_runner.start)


func _connect_autos(level: Node3D) -> void:
	for auto: AutoTomi in get_tree().get_nodes_in_group(AutoTomi.GROUP):
		if level.is_ancestor_of(auto):
			auto.ride_requested.connect(_on_ride_requested)


func _connect_camas(level: Node3D) -> void:
	for cama: Cama in get_tree().get_nodes_in_group(Cama.GROUP):
		if level.is_ancestor_of(cama):
			cama.sleep_requested.connect(_on_sleep_requested)


func _connect_dialogue() -> void:
	_dialogue_runner.dialogue_started.connect(_player.set_controls_enabled.bind(false))
	_dialogue_runner.dialogue_finished.connect(_player.set_controls_enabled.bind(true))
	_dialogue_runner.line_shown.connect(_dialogue_box.show_line)
	_dialogue_runner.dialogue_finished.connect(_dialogue_box.close)
	_dialogue_box.advance_requested.connect(_dialogue_runner.advance)
	_dialogue_box.choice_selected.connect(_dialogue_runner.choose)
	_dialogue_runner.choice_made.connect(_pablo_meters.apply_choice)
	_dialogue_runner.choice_made.connect(_on_choice_made)
	_dialogue_runner.dialogue_finished.connect(_on_dialogue_finished)


func _on_ride_requested(frases: TomiFrases) -> void:
	if _traveling:
		return
	_dialogue_runner.start(_ride_dialogue(frases))


func _ride_dialogue(frases: TomiFrases) -> DialogueLine:
	var line := DialogueLine.new()
	line.speaker = frases.speaker
	if not _day_cycle.current.uber_habilitado:
		line.text = frases.no_disponible
		return line
	line.text = frases.saludo_al_azar()
	for zone: ZoneData in _destinations():
		var choice := DialogueChoice.new()
		choice.text = zone.nombre
		choice.tag = StringName(TRAVEL_TAG_PREFIX + zone.id)
		line.choices.append(choice)
	var stay := DialogueChoice.new()
	stay.text = frases.opcion_no_viajar
	line.choices.append(stay)
	return line


func _on_choice_made(tag: StringName) -> void:
	for zone: ZoneData in zones:
		if zone != null and tag == StringName(TRAVEL_TAG_PREFIX + zone.id):
			_chosen_zone = zone
			return


func _on_dialogue_finished() -> void:
	if _chosen_zone == null:
		return
	var zone := _chosen_zone
	_chosen_zone = null
	_travel(zone)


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
