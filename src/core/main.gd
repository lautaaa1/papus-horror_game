extends Node3D

@export var start_zone: ZoneData
@export var zones: Array[ZoneData] = []
## Cinemática de la partida nueva: Tomi te trae en el auto.
@export var arrival_zone: ZoneData
## Amigos con barra de amistad (menú con F).
@export var amigos: Amigos
## Para probar zonas: arranca directo, sin menú ni creador de avatar, y no guarda.
@export var skip_menus_for_testing: bool = false

const TRAVEL_TAG_PREFIX: String = "viaje_"
const BED_SPAWN: StringName = &"Cama"
const BED_SLEEP_TAG: StringName = &"cama_dormir"
const BED_SAVE_TAG: StringName = &"cama_guardar"
const ARRIVAL_SPAWN: StringName = &"Parada"
const NAME_TOKEN: String = "{nombre}"
const TASKS_ACTION: StringName = &"tareas"
const FRIENDS_ACTION: StringName = &"amistad"
const FRIENDSHIP_FIRST_TALK: int = 5
const FRIENDSHIP_DAY_TALK: int = 5
const FRIENDSHIP_RANDOM_TALK: int = 1
const MINIGAME_YES_TAG: StringName = &"minijuego_si"
const CALL_TASK_TEXT: String = "Atender la llamada de Discord"
const SLEEP_TASK_TEXT: String = "Ir a dormir"
const SPEAKER_FOV: float = 30.0
const FACE_HEIGHT: float = 0.92
const WARN_TAG_PREFIX: String = "avisar:"
const MAX_WARNINGS: int = 2
const INVENTORY_ACTION: StringName = &"inventario"
const FLASHLIGHT_ACTION: StringName = &"linterna"
const ITEMS: Dictionary = {
	&"linterna": preload("res://src/systems/inventario/items/linterna.tres"),
	&"flipper": preload("res://src/systems/inventario/items/flipper.tres"),
	&"soga": preload("res://src/systems/inventario/items/soga.tres"),
}
const TOMI_FLASHLIGHT: DialogueLine = preload("res://assets/dialogos/tomi/linterna.tres")
const SOSA_FLIPPER: DialogueLine = preload("res://assets/dialogos/sosa/flipper.tres")
## El Sosa te da el Flipper el día 4 si le ganaste sus dos juegos en las primeras dos noches.
const FLIPPER_DAY: int = 4
const FLIPPER_LAST_WIN_DAY: int = 2
const FLIPPER_WINS: Array[StringName] = [&"minijuego_compu", &"minijuego_pingpong"]
## Antes de cada día te toca una pesadilla al azar (primero las que todavía no viste).
const NIGHTMARES: Array[PackedScene] = [
	preload("res://src/pesadillas/bosque/pesadilla_bosque.tscn"),
]
## Al dormir se va a negro de a poco (sin texto) antes y después de la pesadilla.
const NIGHTMARE_FADE_TEXT: String = " "
## Cómo te trata Pablo según lo que elegiste con sus moños (diferencia entre resentimiento y apego).
const PABLO_PATH_GAP: int = 15
const MENU_MUSIC_FADE: float = 2.0
const MUTED_DB: float = -40.0

var avatar: AvatarData = AvatarData.new()

var _traveling: bool = false
var _after_dialogue: Callable = Callable()
var _bed: Cama = null
var _level: Node3D = null
var _in_arrival: bool = false
## Cajas de la mudanza del día 1.
const BOXES: int = 3

var _cajas_entregadas: int = 0
var _pablo_ayudo: bool = false
var _llamada_hecha: bool = false
var _in_call: bool = false
var _conocidos: Array[StringName] = []
var _tareas_hechas: Array[StringName] = []
var _progreso: Dictionary[StringName, String] = {}
var _in_game: bool = false
var _charla: Dictionary[String, Npc] = {}
var _avisados: Array[StringName] = []
var _eventos_hechos: Array[StringName] = []
var _charlas_hoy: Array[StringName] = []
var _conteo: Dictionary = {}
var _amistad: Dictionary = {}
var _minijuegos_hoy: Array[StringName] = []
var _pending_minigame: PuntoMinijuego = null
var _minigame: Minijuego = null
var _inventario: Array[StringName] = []
var _victorias: Array[StringName] = []
var _pesadillas_vistas: Array[StringName] = []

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
@onready var _lista_tareas: ListaTareas = $ListaTareas
@onready var _menu_amistad: MenuAmistad = $MenuAmistad
@onready var _objeto_nuevo: ObjetoNuevo = $ObjetoNuevo
@onready var _inventario_ui: Inventario = $Inventario


func _ready() -> void:
	_player.interaction_ray.prompt_shown.connect(_hud.show_prompt)
	_player.interaction_ray.prompt_hidden.connect(_hud.hide_prompt)
	_player.stamina_changed.connect(_hud.set_stamina)
	_connect_dialogue()
	_add_tasks_action()
	_menu.continue_requested.connect(_on_continue_requested)
	_menu.new_game_requested.connect(_on_new_game_requested)
	_menu.day_requested.connect(_on_day_requested)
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
	_menu.open(_save_system.has_save(), _save_system.saved_days())


func _on_continue_requested() -> void:
	var data := _save_system.load_game()
	if data == null:
		push_error("No se pudo leer la partida guardada.")
		return
	_load_save(data)
	_menu.close()
	_stop_menu_music()
	_play_day_card(true)


## Vuelve a arrancar desde el principio de un día que ya jugaste.
func _on_day_requested(day: int) -> void:
	var data := _save_system.load_day(day)
	if data == null:
		push_error("No se pudo leer el día %d." % day)
		return
	_load_save(data)
	_menu.close()
	_stop_menu_music()
	if day == 1:
		_level_loader.load_zone(start_zone, ARRIVAL_SPAWN)
		_play_day_card(false)
	else:
		_play_day_card(true)


func _load_save(data: SaveData) -> void:
	avatar = data.avatar
	_day_cycle.set_day(data.dia)
	_pablo_meters.restore(data.resentimiento, data.apego)
	_cajas_entregadas = data.cajas_entregadas
	_pablo_ayudo = data.pablo_ayudo
	_llamada_hecha = data.llamada_hecha
	_conocidos = data.conocidos.duplicate()
	_tareas_hechas = data.tareas_hechas.duplicate()
	_avisados = data.avisados.duplicate()
	_eventos_hechos = data.eventos_hechos.duplicate()
	_charlas_hoy = data.charlas_hoy.duplicate()
	_conteo = data.conteo_tareas.duplicate()
	_amistad = data.amistad.duplicate()
	_minijuegos_hoy = data.minijuegos_hoy.duplicate()
	_inventario = data.inventario.duplicate()
	_victorias = data.victorias.duplicate()
	_pesadillas_vistas = data.pesadillas_vistas.duplicate()
	if _cajas_entregadas >= BOXES and not &"mudanza" in _tareas_hechas:
		_tareas_hechas.append(&"mudanza")


func _on_new_game_requested() -> void:
	_menu.close()
	_creador_avatar.open()


func _on_avatar_confirmed(data: AvatarData) -> void:
	avatar = data
	_cajas_entregadas = 0
	_pablo_ayudo = false
	_llamada_hecha = false
	_conocidos.clear()
	_tareas_hechas.clear()
	_avisados.clear()
	_eventos_hechos.clear()
	_charlas_hoy.clear()
	_conteo.clear()
	_amistad.clear()
	_minijuegos_hoy.clear()
	_inventario.clear()
	_victorias.clear()
	_pesadillas_vistas.clear()
	_save_system.clear_days()
	_creador_avatar.close()
	_stop_menu_music()
	_play_arrival()


func _process(_delta: float) -> void:
	var want := _in_game and not _traveling and not _dialogue_runner.is_running() and Input.is_action_pressed(TASKS_ACTION)
	if want and not _lista_tareas.visible:
		_open_task_list()
	elif not want and _lista_tareas.visible:
		_lista_tareas.close()


func _add_tasks_action() -> void:
	_add_key_action(TASKS_ACTION, KEY_TAB)
	_add_key_action(FRIENDS_ACTION, KEY_F)
	_add_key_action(INVENTORY_ACTION, KEY_I)
	_add_key_action(FLASHLIGHT_ACTION, KEY_L)


func _add_key_action(action: StringName, keycode: Key) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	var key := InputEventKey.new()
	key.physical_keycode = keycode
	InputMap.action_add_event(action, key)


func _toggle_friends_menu() -> void:
	if _menu_amistad.visible:
		_menu_amistad.close()
		_player.set_controls_enabled(true)
	elif _in_game and not _traveling and _minigame == null and not _dialogue_runner.is_running() and amigos != null:
		_player.set_controls_enabled(false)
		_menu_amistad.open(amigos, _amistad)


func _add_friendship(npc: Npc, amount: int) -> void:
	_add_friendship_id(StringName(String(npc.name).to_lower()), amount)


func _add_friendship_id(id: StringName, amount: int) -> void:
	if amigos == null or not amigos.has(id):
		return
	var value: int = int(_amistad.get(id, amigos.inicial))
	_amistad[id] = clampi(value + amount, 0, Amigos.MAX)


func _open_task_list() -> void:
	var day := _day_cycle.current
	var items: Array[Dictionary] = []
	for tarea: TareaData in day.tareas:
		var text := tarea.texto
		var progress: String = _progreso.get(tarea.id, "")
		if tarea.requeridos > 0:
			progress = "%d/%d" % [mini(int(_conteo.get(tarea.id, 0)), tarea.requeridos), tarea.requeridos]
		if not progress.is_empty():
			text += " (%s)" % progress
		items.append({"texto": text, "hecha": tarea.id in _tareas_hechas})
	var tasks_done := _pending_task_text().is_empty()
	if day.llamada != null:
		items.append({"texto": CALL_TASK_TEXT, "hecha": _llamada_hecha})
	if tasks_done and (day.llamada == null or _llamada_hecha):
		items.append({"texto": SLEEP_TASK_TEXT, "hecha": false})
	_lista_tareas.open("DÍA %d — %s" % [day.numero, day.titulo], items)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(FRIENDS_ACTION) or (_menu_amistad.visible and event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		_toggle_friends_menu()
		return
	if event.is_action_pressed(INVENTORY_ACTION) or (_inventario_ui.visible and event.is_action_pressed("ui_cancel")):
		get_viewport().set_input_as_handled()
		_toggle_inventory()
		return
	if event.is_action_pressed(FLASHLIGHT_ACTION) and _can_use_items() and &"linterna" in _inventario:
		get_viewport().set_input_as_handled()
		_player.toggle_flashlight()
		return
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
	if not &"linterna" in _inventario:
		_after_dialogue = _arrival_gift
		_dialogue_runner.start(TOMI_FLASHLIGHT)
		return
	_in_arrival = false
	_player.set_controls_enabled(false)
	await _transicion.cover(start_zone.nombre)
	_level_loader.load_zone(start_zone, ARRIVAL_SPAWN)
	_player.make_camera_current()
	_ambiente.set_active(true)
	_save_game(true)
	await _transicion.reveal()
	_player.set_controls_enabled(true)
	_traveling = false
	_in_game = true


func _play_day_card(wake_up_in_bed: bool) -> void:
	_traveling = true
	_player.set_controls_enabled(false)
	var day := _day_cycle.current
	await _cartel_dia.cover(day.numero, day.titulo)
	if wake_up_in_bed:
		_level_loader.load_zone(_level_loader.current_zone, BED_SPAWN)
	_save_game(true)
	await _cartel_dia.reveal()
	_player.set_controls_enabled(true)
	_ambiente.set_active(true)
	_traveling = false
	_in_game = true
	if day.mensaje_inicio != null and not _pending_task_text().is_empty():
		_dialogue_runner.start(day.mensaje_inicio)


## day_start: además guarda la copia de este día, para poder volver a arrancarlo desde el menú.
func _save_game(day_start: bool = false) -> void:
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
	data.tareas_hechas = _tareas_hechas.duplicate()
	data.avisados = _avisados.duplicate()
	data.eventos_hechos = _eventos_hechos.duplicate()
	data.charlas_hoy = _charlas_hoy.duplicate()
	data.conteo_tareas = _conteo.duplicate()
	data.amistad = _amistad.duplicate()
	data.minijuegos_hoy = _minijuegos_hoy.duplicate()
	data.inventario = _inventario.duplicate()
	data.victorias = _victorias.duplicate()
	data.pesadillas_vistas = _pesadillas_vistas.duplicate()
	_save_system.save_game(data)
	if day_start:
		_save_system.save_day(data)


func _on_level_loaded(level: Node3D, spawn: Transform3D) -> void:
	_level = level
	_player.global_transform = spawn
	_player.set_carrying(false)
	_hide_absent(level)
	_connect_npcs(level)
	_connect_autos(level)
	_connect_camas(level)
	_connect_tareas(level)
	_connect_minijuegos(level)
	_connect_recogibles(level)


func _connect_npcs(level: Node3D) -> void:
	for npc: Npc in get_tree().get_nodes_in_group(Npc.GROUP):
		if level.is_ancestor_of(npc):
			npc.spoken_to.connect(_on_npc_spoken)


func _on_npc_spoken(npc: Npc) -> void:
	if _dialogue_runner.is_running():
		return
	var line := _line_for(npc)
	if line == null:
		return
	_charla.clear()
	_charla[String(npc.name)] = npc
	_dialogue_runner.start(line)


func _line_for(npc: Npc) -> DialogueLine:
	var key := StringName(npc.name)
	for del_dia: CharlaDelDia in npc.del_dia:
		if del_dia.dia == _day_cycle.current.numero and not key in _charlas_hoy:
			_charlas_hoy.append(key)
			_add_friendship(npc, FRIENDSHIP_DAY_TALK)
			var line := _charla_for_path(del_dia)
			var after := Callable()
			if not del_dia.tarea.is_empty():
				after = _count_task.bind(del_dia.tarea)
			if _flipper_ready(npc):
				after = _offer_flipper.bind(npc, after)
			if after.is_valid():
				_after_dialogue = after
			return line
	if _flipper_ready(npc):
		_after_dialogue = _give_item_now.bind(&"flipper")
		return SOSA_FLIPPER
	var charlas := npc.charlas
	if charlas != null:
		if charlas.id in _conocidos:
			_add_friendship(npc, FRIENDSHIP_RANDOM_TALK)
			return charlas.random_line()
		_conocidos.append(charlas.id)
		_add_friendship(npc, FRIENDSHIP_FIRST_TALK)
		return charlas.primera
	return npc.dialogue


func _count_task(task_id: StringName) -> void:
	if not _is_task_pending(task_id):
		return
	var count: int = int(_conteo.get(task_id, 0)) + 1
	_conteo[task_id] = count
	for tarea: TareaData in _day_cycle.current.tareas:
		if tarea.id == task_id and count >= tarea.requeridos:
			_complete_task(task_id)


func _connect_autos(level: Node3D) -> void:
	for auto: AutoTomi in get_tree().get_nodes_in_group(AutoTomi.GROUP):
		if level.is_ancestor_of(auto):
			auto.ride_requested.connect(_on_ride_requested)


func _connect_camas(level: Node3D) -> void:
	for cama: Cama in get_tree().get_nodes_in_group(Cama.GROUP):
		if level.is_ancestor_of(cama):
			cama.used.connect(_on_bed_used)


func _connect_tareas(level: Node3D) -> void:
	for tarea: TareaNivel in get_tree().get_nodes_in_group(TareaNivel.GROUP):
		if not level.is_ancestor_of(tarea):
			continue
		tarea.dialogue_requested.connect(_on_task_dialogue.bind(tarea))
		tarea.cut_requested.connect(_cut)
		tarea.progress_changed.connect(_on_task_progress)
		tarea.completed.connect(_complete_task)
		var mudanza := tarea as Mudanza
		if mudanza != null:
			mudanza.progressed.connect(_on_mudanza_progressed)
			mudanza.restore(_cajas_entregadas, _pablo_ayudo)
		var pending := _is_task_pending(tarea.task_id) or _is_event_pending(tarea.task_id)
		tarea.setup(pending, _player)
		if pending:
			_progreso[tarea.task_id] = tarea.progress_text()


## Las tareas van en orden: solo está activa la primera que falta.
func _is_task_pending(task_id: StringName) -> bool:
	for tarea: TareaData in _day_cycle.current.tareas:
		if not tarea.id in _tareas_hechas:
			return tarea.id == task_id
	return false


func _is_event_pending(event_id: StringName) -> bool:
	return event_id in _day_cycle.current.eventos and not event_id in _eventos_hechos


func _on_task_progress(task_id: StringName, text: String) -> void:
	_progreso[task_id] = text


func _complete_task(task_id: StringName) -> void:
	if task_id in _day_cycle.current.eventos:
		if not task_id in _eventos_hechos:
			_eventos_hechos.append(task_id)
		return
	if not task_id in _tareas_hechas:
		_tareas_hechas.append(task_id)
	_progreso.erase(task_id)
	_activate_next_task()
	if _pending_task_text().is_empty():
		_start_call()


## Si la próxima tarea está en el mismo nivel (por ejemplo, el celular al lado de la moto), se activa al toque.
func _activate_next_task() -> void:
	if _level == null:
		return
	for tarea: TareaNivel in get_tree().get_nodes_in_group(TareaNivel.GROUP):
		if _level.is_ancestor_of(tarea) and _is_task_pending(tarea.task_id):
			tarea.setup(true, _player)
			_progreso[tarea.task_id] = tarea.progress_text()


func _on_task_dialogue(line: DialogueLine, after: Callable, tarea: TareaNivel) -> void:
	if _dialogue_runner.is_running():
		return
	_charla.clear()
	for npc: Npc in tarea.speakers():
		_charla[String(npc.name)] = npc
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
	for tarea: TareaData in _day_cycle.current.tareas:
		if not tarea.id in _tareas_hechas:
			return tarea.aviso_cama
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
	var dialogue := data.dialogue
	if not _avisados.is_empty() and data.dialogo_si_avisaste != null:
		dialogue = data.dialogo_si_avisaste
	_dialogue_runner.start(dialogue)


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
	if not _charla.is_empty():
		_focus_speaker(line.speaker)
	if not line.evento.is_empty():
		_handle_line_event(String(line.evento))
	var shown := line.duplicate() as DialogueLine
	shown.speaker = line.speaker.replace(NAME_TOKEN, avatar.nombre)
	shown.text = line.text.replace(NAME_TOKEN, avatar.nombre)
	shown.choices = _available_choices(line.choices)
	_dialogue_box.show_line(shown)


## La opción de avisar va última en cada elección: si ya no quedan avisos se saca y los índices no cambian.
func _available_choices(choices: Array[DialogueChoice]) -> Array[DialogueChoice]:
	var result: Array[DialogueChoice] = []
	for choice: DialogueChoice in choices:
		var tag := String(choice.tag)
		if tag.begins_with(WARN_TAG_PREFIX):
			var friend := StringName(tag.trim_prefix(WARN_TAG_PREFIX))
			if friend in _avisados or _avisados.size() >= MAX_WARNINGS:
				continue
		result.append(choice)
	return result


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


func _connect_minijuegos(level: Node3D) -> void:
	for punto: PuntoMinijuego in get_tree().get_nodes_in_group(PuntoMinijuego.GROUP):
		if level.is_ancestor_of(punto):
			punto.requested.connect(_on_minigame_requested)


## Los minijuegos se juegan cuando quieras, uno por amigo por día.
func _on_minigame_requested(punto: PuntoMinijuego) -> void:
	if _dialogue_runner.is_running() or _minigame != null:
		return
	if punto.amigo_id in _minijuegos_hoy:
		_dialogue_runner.start(punto.ya_jugaste)
	else:
		_pending_minigame = punto
		_traveling = true
		_player.set_controls_enabled(false)
		if punto.amigo != null:
			_player.focus_on(_face_of(punto.amigo))
		await punto.approach(_player)
		_traveling = false
		_player.set_controls_enabled(true)
		_charla.clear()
		if punto.amigo != null:
			_charla[String(punto.amigo.name)] = punto.amigo
		_dialogue_runner.start(punto.intro)


func _start_minigame(punto: PuntoMinijuego) -> void:
	_traveling = true
	_player.set_controls_enabled(false)
	_minigame = punto.minijuego.instantiate() as Minijuego
	_minigame.finished.connect(_end_minigame.bind(punto.amigo_id))
	_minigame.player_avatar = avatar
	add_child(_minigame)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _end_minigame(amount: int, amigo_id: StringName) -> void:
	if _minigame.won:
		_victorias.append(StringName("%s@%d" % [_minigame.scene_file_path.get_file().get_basename(), _day_cycle.current.numero]))
	_minigame.queue_free()
	_minigame = null
	_minijuegos_hoy.append(amigo_id)
	_add_friendship_id(amigo_id, amount)
	_player.set_controls_enabled(true)
	_traveling = false


func _on_choice_made(tag: StringName) -> void:
	if tag == MINIGAME_YES_TAG and _pending_minigame != null:
		_after_dialogue = _start_minigame.bind(_pending_minigame)
		_pending_minigame = null
		return
	if String(tag).begins_with(WARN_TAG_PREFIX):
		var friend := StringName(String(tag).trim_prefix(WARN_TAG_PREFIX))
		if not friend in _avisados and _avisados.size() < MAX_WARNINGS:
			_avisados.append(friend)
		return
	if tag == BED_SLEEP_TAG:
		_after_dialogue = _sleep
	elif tag == BED_SAVE_TAG:
		_after_dialogue = _save_from_bed
	else:
		for zone: ZoneData in zones:
			if zone != null and tag == StringName(TRAVEL_TAG_PREFIX + zone.id):
				_after_dialogue = _travel.bind(zone)
				return


func _handle_line_event(evento: String) -> void:
	if evento.begins_with("sale:"):
		_llamada.remove_participant(evento.trim_prefix("sale:"))
	elif evento.begins_with("entra:"):
		var who := evento.trim_prefix("entra:")
		var call := _day_cycle.current.llamada
		for participante: ParticipanteLlamada in call.se_unen if call != null else []:
			if participante.nombre == who:
				_llamada.add_participant(who, participante.foto)
	elif evento == "respiracion":
		_llamada.play_breathing()
	elif evento == "screamer":
		_llamada.screamer()


func _hide_absent(level: Node3D) -> void:
	var absent: Array[String] = _day_cycle.current.ausentes.duplicate()
	for tarea: TareaData in _day_cycle.current.tareas:
		if tarea.id in _tareas_hechas:
			absent.append_array(tarea.ausentes_al_terminar)
	for npc: Npc in get_tree().get_nodes_in_group(Npc.GROUP):
		if npc.get_parent() == level and String(npc.name) in absent:
			npc.queue_free()


func _focus_speaker(speaker: String) -> void:
	var npc: Npc = _charla.get(speaker)
	if npc != null:
		_player.focus_on(_face_of(npc), SPEAKER_FOV)
		return
	var center := Vector3.ZERO
	for other: Npc in _charla.values():
		center += _face_of(other)
	_player.focus_on(center / _charla.size())


func _face_of(npc: Npc) -> Vector3:
	return npc.global_position + Vector3.UP * npc.height_m * FACE_HEIGHT


func _on_dialogue_finished() -> void:
	if not _charla.is_empty():
		_charla.clear()
		_player.clear_focus()
	if not _after_dialogue.is_valid():
		return
	var action := _after_dialogue
	_after_dialogue = Callable()
	action.call()


func _sleep() -> void:
	_day_cycle.advance()
	_llamada_hecha = false
	_progreso.clear()
	_tareas_hechas.clear()
	_charlas_hoy.clear()
	_conteo.clear()
	_minijuegos_hoy.clear()
	await _play_nightmare()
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
		if zone != null and zone != _level_loader.current_zone and zone.desde_dia <= _day_cycle.current.numero:
			result.append(zone)
	return result


func _can_use_items() -> bool:
	return _in_game and not _traveling and _minigame == null


func _toggle_inventory() -> void:
	if _inventario_ui.visible:
		_inventario_ui.close()
	elif _can_use_items() and not _dialogue_runner.is_running():
		var items: Array[ItemData] = []
		for id: StringName in _inventario:
			if ITEMS.has(id):
				items.append(ITEMS[id])
		_inventario_ui.open(items)


## Muestra el objeto dando vueltas en el medio; cuando lo aceptás queda en el inventario.
func _give_item(id: StringName) -> void:
	_inventario_ui.close()
	await _objeto_nuevo.present(ITEMS[id])
	if not id in _inventario:
		_inventario.append(id)


func _give_item_now(id: StringName) -> void:
	_player.set_controls_enabled(false)
	await _give_item(id)
	_player.set_controls_enabled(true)


func _arrival_gift() -> void:
	await _give_item(&"linterna")
	_finish_arrival()


func _flipper_ready(npc: Npc) -> bool:
	if npc.name != &"Sosa" or _day_cycle.current.numero != FLIPPER_DAY or &"flipper" in _inventario:
		return false
	for game: StringName in FLIPPER_WINS:
		var won := false
		for day: int in range(1, FLIPPER_LAST_WIN_DAY + 1):
			won = won or StringName("%s@%d" % [game, day]) in _victorias
		if not won:
			return false
	return true


func _offer_flipper(npc: Npc, after: Callable) -> void:
	if after.is_valid():
		after.call()
	_charla[String(npc.name)] = npc
	_after_dialogue = _give_item_now.bind(&"flipper")
	_dialogue_runner.start(SOSA_FLIPPER)


func _play_nightmare() -> void:
	if NIGHTMARES.is_empty():
		return
	var pending := NIGHTMARES.filter(func(scene: PackedScene) -> bool: return not StringName(scene.resource_path) in _pesadillas_vistas)
	if pending.is_empty():
		_pesadillas_vistas.clear()
		pending = NIGHTMARES.duplicate()
	var scene: PackedScene = pending.pick_random()
	_pesadillas_vistas.append(StringName(scene.resource_path))
	_traveling = true
	_player.set_controls_enabled(false)
	_player.set_flashlight(false)
	await _transicion.cover("", NIGHTMARE_FADE_TEXT)
	_ambiente.set_active(false)
	_minigame = scene.instantiate() as Minijuego
	_minigame.player_avatar = avatar
	add_child(_minigame)
	await _transicion.reveal()
	await _minigame.finished
	await _transicion.cover("", NIGHTMARE_FADE_TEXT)
	_minigame.queue_free()
	_minigame = null
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_transicion.reveal()


## burlon: te reíste de sus moños; defensor: lo defendiste; neutral: ni una cosa ni la otra.
func _pablo_path() -> StringName:
	var gap := _pablo_meters.resentment - _pablo_meters.attachment
	if gap >= PABLO_PATH_GAP:
		return &"burlon"
	if gap <= -PABLO_PATH_GAP:
		return &"defensor"
	return &"neutral"


func _charla_for_path(del_dia: CharlaDelDia) -> DialogueLine:
	match _pablo_path():
		&"burlon":
			if del_dia.charla_burlon != null:
				return del_dia.charla_burlon
		&"defensor":
			if del_dia.charla_defensor != null:
				return del_dia.charla_defensor
	return del_dia.charla


func _connect_recogibles(level: Node3D) -> void:
	for objeto: ObjetoRecogible in get_tree().get_nodes_in_group(ObjetoRecogible.GROUP):
		if not level.is_ancestor_of(objeto):
			continue
		objeto.set_available(objeto.desde_dia <= _day_cycle.current.numero and not objeto.item.id in _inventario)
		objeto.picked.connect(_on_recogible_picked)


func _on_recogible_picked(objeto: ObjetoRecogible) -> void:
	if _dialogue_runner.is_running() or objeto.item.id in _inventario:
		return
	objeto.set_available(false)
	_give_item_now(objeto.item.id)
