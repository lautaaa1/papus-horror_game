extends Node3D

@export var start_zone: ZoneData
@export var zones: Array[ZoneData] = []
## Cinemática de la partida nueva: Tomi te trae en el auto.
@export var arrival_zone: ZoneData
## Para probar zonas: arranca directo, sin menú ni creador de avatar, y no guarda.
@export var skip_menus_for_testing: bool = false

const TRAVEL_TAG_PREFIX: String = "viaje_"
const BED_SPAWN: StringName = &"Cama"
const BED_SLEEP_TAG: StringName = &"cama_dormir"
const BED_SAVE_TAG: StringName = &"cama_guardar"
const ARRIVAL_SPAWN: StringName = &"Parada"
const NAME_TOKEN: String = "{nombre}"
const MUDANZA_DAY: int = 1
const MENU_MUSIC_FADE: float = 2.0
const MUTED_DB: float = -40.0

var avatar: AvatarData = AvatarData.new()

var _traveling: bool = false
var _after_dialogue: Callable = Callable()
var _bed: Cama = null
var _level: Node3D = null
var _in_arrival: bool = false
var _cajas_entregadas: int = 0
var _pablo_ayudo: bool = false
var _llamada_hecha: bool = false
var _in_call: bool = false
var _conocidos: Array[StringName] = []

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
@onready var _save_system: SaveSystem = $SaveSystem
@onready var _menu: MenuPrincipal = $MenuPrincipal
@onready var _llamada: LlamadaDiscord = $LlamadaDiscord
@onready var _menu_music: AudioStreamPlayer = $MusicaMenu
@onready var _ambiente: Ambiente = $Ambiente
@onready var _car_sound: AudioStreamPlayer = $AutoViaje


func _ready() -> void:
	_player.interaction_ray.prompt_shown.connect(_hud.show_prompt)
	_player.interaction_ray.prompt_hidden.connect(_hud.hide_prompt)
	_connect_dialogue()
	_menu.continue_requested.connect(_on_continue_requested)
	_menu.new_game_requested.connect(_on_new_game_requested)
	_creador_avatar.avatar_confirmed.connect(_on_avatar_confirmed)
	_level_loader.level_loaded.connect(_on_level_loaded)
	_level_loader.load_zone(start_zone)
	_start_game()


func _start_game() -> void:
	_player.set_controls_enabled(false)
	if skip_menus_for_testing:
		_play_day_card(false)
		return
	_play_menu_music()
	_menu.open(_save_system.has_save())


func _on_continue_requested() -> void:
	var data := _save_system.load_game()
	if data == null:
		push_error("No se pudo leer la partida guardada.")
		return
	avatar = data.avatar
	_day_cycle.set_day(data.dia)
	_pablo_meters.restore(data.resentimiento, data.apego)
	_cajas_entregadas = data.cajas_entregadas
	_pablo_ayudo = data.pablo_ayudo
	_llamada_hecha = data.llamada_hecha
	_conocidos = data.conocidos.duplicate()
	_menu.close()
	_stop_menu_music()
	_play_day_card(true)


func _on_new_game_requested() -> void:
	_menu.close()
	_creador_avatar.open()


func _on_avatar_confirmed(data: AvatarData) -> void:
	avatar = data
	_cajas_entregadas = 0
	_pablo_ayudo = false
	_llamada_hecha = false
	_conocidos.clear()
	_creador_avatar.close()
	_stop_menu_music()
	_play_arrival()


func _unhandled_input(event: InputEvent) -> void:
	if _in_arrival and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_dialogue_runner.stop()


func _play_menu_music() -> void:
	var mp3 := _menu_music.stream as AudioStreamMP3
	if mp3 != null:
		mp3.loop = true
	_menu_music.play()


func _stop_menu_music() -> void:
	if not _menu_music.playing:
		return
	var volume := _menu_music.volume_db
	var tween := create_tween()
	tween.tween_property(_menu_music, "volume_db", MUTED_DB, MENU_MUSIC_FADE)
	await tween.finished
	_menu_music.stop()
	_menu_music.volume_db = volume


func _play_loop(player: AudioStreamPlayer) -> void:
	var ogg := player.stream as AudioStreamOggVorbis
	if ogg != null:
		ogg.loop = true
	player.volume_db = 0.0
	player.play()


func _fade_out(player: AudioStreamPlayer, duration: float = 0.8) -> void:
	var tween := create_tween()
	tween.tween_property(player, "volume_db", MUTED_DB, duration)
	await tween.finished
	player.stop()


func _play_arrival() -> void:
	_traveling = true
	_player.set_controls_enabled(false)
	var day := _day_cycle.current
	await _cartel_dia.cover(day.numero, day.titulo)
	_level_loader.load_zone(arrival_zone)
	var llegada := _level as Llegada
	llegada.start()
	await _cartel_dia.reveal()
	_in_arrival = true
	_after_dialogue = _finish_arrival
	_dialogue_runner.start(llegada.dialogue)


func _finish_arrival() -> void:
	_in_arrival = false
	_player.set_controls_enabled(false)
	await _transicion.cover(start_zone.nombre)
	_level_loader.load_zone(start_zone, ARRIVAL_SPAWN)
	_player.make_camera_current()
	_ambiente.set_active(true)
	_save_game()
	await _transicion.reveal()
	_player.set_controls_enabled(true)
	_traveling = false


func _play_day_card(wake_up_in_bed: bool) -> void:
	_traveling = true
	_player.set_controls_enabled(false)
	var day := _day_cycle.current
	await _cartel_dia.cover(day.numero, day.titulo)
	if wake_up_in_bed:
		_level_loader.load_zone(_level_loader.current_zone, BED_SPAWN)
	_save_game()
	await _cartel_dia.reveal()
	_player.set_controls_enabled(true)
	_ambiente.set_active(true)
	_traveling = false


func _save_game() -> void:
	if skip_menus_for_testing:
		return
	var data := SaveData.new()
	data.avatar = avatar
	data.dia = _day_cycle.current.numero
	data.resentimiento = _pablo_meters.resentment
	data.apego = _pablo_meters.attachment
	data.cajas_entregadas = _cajas_entregadas
	data.pablo_ayudo = _pablo_ayudo
	data.llamada_hecha = _llamada_hecha
	data.conocidos = _conocidos.duplicate()
	_save_system.save_game(data)


func _on_level_loaded(level: Node3D, spawn: Transform3D) -> void:
	_level = level
	_player.global_transform = spawn
	_player.set_carrying(false)
	_player.scan_surfaces(level)
	_connect_npcs(level)
	_connect_autos(level)
	_connect_camas(level)
	_connect_tareas(level)


func _connect_npcs(level: Node3D) -> void:
	for npc: Npc in get_tree().get_nodes_in_group(Npc.GROUP):
		if level.is_ancestor_of(npc):
			npc.talk_requested.connect(_dialogue_runner.start)
			npc.chat_requested.connect(_on_npc_chat)


func _on_npc_chat(charlas: CharlasNpc) -> void:
	if _dialogue_runner.is_running():
		return
	if charlas.id in _conocidos:
		_dialogue_runner.start(charlas.random_line())
		return
	_conocidos.append(charlas.id)
	_dialogue_runner.start(charlas.primera)


func _connect_autos(level: Node3D) -> void:
	for auto: AutoTomi in get_tree().get_nodes_in_group(AutoTomi.GROUP):
		if level.is_ancestor_of(auto):
			auto.ride_requested.connect(_on_ride_requested)


func _connect_camas(level: Node3D) -> void:
	for cama: Cama in get_tree().get_nodes_in_group(Cama.GROUP):
		if level.is_ancestor_of(cama):
			cama.used.connect(_on_bed_used)


func _connect_tareas(level: Node3D) -> void:
	for mudanza: Mudanza in get_tree().get_nodes_in_group(Mudanza.GROUP):
		if level.is_ancestor_of(mudanza):
			mudanza.dialogue_requested.connect(_on_task_dialogue)
			mudanza.cut_requested.connect(_cut)
			mudanza.progressed.connect(_on_mudanza_progressed)
			mudanza.finished.connect(_start_call)
			mudanza.setup(_day_cycle.current.numero == MUDANZA_DAY, _cajas_entregadas, _pablo_ayudo, _player)


func _on_task_dialogue(line: DialogueLine, after: Callable) -> void:
	if _dialogue_runner.is_running():
		return
	_after_dialogue = after
	_dialogue_runner.start(line)


func _on_mudanza_progressed(delivered: int, pablo_helped: bool) -> void:
	_cajas_entregadas = delivered
	_pablo_ayudo = pablo_helped


func _cut(line: String, action: Callable, after: Callable) -> void:
	_traveling = true
	_player.set_controls_enabled(false)
	await _transicion.cover("", line)
	action.call()
	await _transicion.reveal()
	_traveling = false
	_player.set_controls_enabled(true)
	after.call()


func _pending_task_text() -> String:
	for tarea: Mudanza in get_tree().get_nodes_in_group(Mudanza.GROUP):
		var text := tarea.pending_text()
		if not text.is_empty():
			return text
	return ""


## Devuelve true si arrancó la llamada de la noche.
func _start_call() -> bool:
	var data := _day_cycle.current.llamada
	if data == null or _llamada_hecha or _dialogue_runner.is_running():
		return false
	var ring := DialogueLine.new()
	ring.text = data.aviso
	ring.choices.append(_choice(data.opcion_atender))
	_llamada.start_ringing()
	_after_dialogue = _open_call.bind(data)
	_dialogue_runner.start(ring)
	return true


func _open_call(data: LlamadaData) -> void:
	_llamada.stop_ringing()
	_in_call = true
	_llamada.open(data, avatar.nombre)
	_after_dialogue = _end_call.bind(data)
	_dialogue_runner.start(data.dialogue)


func _end_call(data: LlamadaData) -> void:
	_in_call = false
	_llamada.close()
	_llamada_hecha = true
	var line := DialogueLine.new()
	line.speaker = NAME_TOKEN
	line.text = data.cierre
	_dialogue_runner.start(line)


func _connect_dialogue() -> void:
	_dialogue_runner.dialogue_started.connect(_player.set_controls_enabled.bind(false))
	_dialogue_runner.dialogue_finished.connect(_player.set_controls_enabled.bind(true))
	_dialogue_runner.line_shown.connect(_show_line)
	_dialogue_runner.dialogue_finished.connect(_dialogue_box.close)
	_dialogue_box.advance_requested.connect(_dialogue_runner.advance)
	_dialogue_box.choice_selected.connect(_dialogue_runner.choose)
	_dialogue_runner.choice_made.connect(_pablo_meters.apply_choice)
	_dialogue_runner.choice_made.connect(_on_choice_made)
	_dialogue_runner.dialogue_finished.connect(_on_dialogue_finished)


func _show_line(line: DialogueLine) -> void:
	if _in_arrival:
		(_level as Llegada).look_at_driver(line.speaker == "Tomi")
	if _in_call:
		_llamada.set_speaker(line.speaker.replace(NAME_TOKEN, avatar.nombre))
	if not (NAME_TOKEN in line.speaker or NAME_TOKEN in line.text):
		_dialogue_box.show_line(line)
		return
	var shown := line.duplicate() as DialogueLine
	shown.speaker = line.speaker.replace(NAME_TOKEN, avatar.nombre)
	shown.text = line.text.replace(NAME_TOKEN, avatar.nombre)
	_dialogue_box.show_line(shown)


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
		line.choices.append(_choice(zone.nombre, StringName(TRAVEL_TAG_PREFIX + zone.id)))
	line.choices.append(_choice(frases.opcion_no_viajar))
	return line


func _on_bed_used(cama: Cama) -> void:
	if _traveling:
		return
	_bed = cama
	var line := DialogueLine.new()
	var pending := _pending_task_text()
	if pending.is_empty() and _start_call():
		return
	line.text = cama.pregunta if pending.is_empty() else pending
	if pending.is_empty() and _day_cycle.has_next_day():
		line.choices.append(_choice(cama.opcion_dormir, BED_SLEEP_TAG))
	line.choices.append(_choice(cama.opcion_guardar, BED_SAVE_TAG))
	line.choices.append(_choice(cama.opcion_nada))
	_dialogue_runner.start(line)


func _choice(text: String, tag: StringName = &"") -> DialogueChoice:
	var choice := DialogueChoice.new()
	choice.text = text
	choice.tag = tag
	return choice


func _on_choice_made(tag: StringName) -> void:
	if tag == BED_SLEEP_TAG:
		_after_dialogue = _sleep
	elif tag == BED_SAVE_TAG:
		_after_dialogue = _save_from_bed
	else:
		for zone: ZoneData in zones:
			if zone != null and tag == StringName(TRAVEL_TAG_PREFIX + zone.id):
				_after_dialogue = _travel.bind(zone)
				return


func _on_dialogue_finished() -> void:
	if not _after_dialogue.is_valid():
		return
	var action := _after_dialogue
	_after_dialogue = Callable()
	action.call()


func _sleep() -> void:
	_day_cycle.advance()
	_llamada_hecha = false
	_play_day_card(true)


func _save_from_bed() -> void:
	_save_game()
	var line := DialogueLine.new()
	line.text = _bed.aviso_guardado
	_dialogue_runner.start(line)


func _travel(zone: ZoneData) -> void:
	_traveling = true
	_player.set_controls_enabled(false)
	_ambiente.set_active(false)
	_play_loop(_car_sound)
	await _transicion.cover(zone.nombre)
	_level_loader.load_zone(zone, zone.spawn)
	await _transicion.reveal()
	_ambiente.set_active(true)
	_fade_out(_car_sound)
	_player.set_controls_enabled(true)
	_traveling = false


func _destinations() -> Array[ZoneData]:
	var result: Array[ZoneData] = []
	for zone: ZoneData in zones:
		if zone != null and zone != _level_loader.current_zone:
			result.append(zone)
	return result
