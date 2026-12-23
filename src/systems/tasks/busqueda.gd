class_name Busqueda
extends TareaNivel
## Día 7, después del apagón: los pibes se separan y hay que ir a buscarlos.
## Supra: atado en el baño del fondo, mientras se escuchan los pasos de Pablo cada vez más cerca. Apenas salís
## del baño con él, el Supra se escapa por otro lado y Pablo aparece pegado a vos: tenés que aguantar por el
## laberinto de muebles hasta que el Supra llegue al portón (las trampas lo frenan). Después le tirás un mueble en el camino.
## Si tardás en encontrarlo, Pablo se lo lleva. Si te agarra, el día vuelve a empezar.

signal caught
signal objeto_usado(item_id: StringName)

const VIBRA: AudioStream = preload("res://assets/audio/sfx/boliche/celular_vibrando.ogg")
const PASOS: Array[AudioStream] = [
	preload("res://assets/audio/sfx/pasos/paso_1.ogg"),
	preload("res://assets/audio/sfx/pasos/paso_2.ogg"),
	preload("res://assets/audio/sfx/pasos/paso_3.ogg"),
]
const APARICION: AudioStream = preload("res://assets/audio/sfx/pablo/aparicion.ogg")
const PERSECUCION: AudioStream = preload("res://assets/audio/sfx/pablo/persecucion_casa_pablo.ogg")
const GOLPE: AudioStream = preload("res://assets/audio/sfx/pool/romper_mesa.ogg")
const CHISPAS: AudioStream = preload("res://assets/audio/sfx/interruptor.wav")
const PORTON: AudioStream = preload("res://assets/audio/sfx/pablo/portazo.ogg")
const SCARE_FACE: Texture2D = preload("res://assets/textures/personajes/fotos/pablo.png")
const SCREAM: AudioStream = preload("res://assets/audio/sfx/pablo/jumpscare_casa_pablo.ogg")
const BIRRAS_TAG: StringName = &"busqueda_birras"
const TRAP_ACTION: StringName = &"usar_trampa"
## Trampas que sirven en la persecución, en el orden en que se tiran, con cuánto frenan a Pablo.
const TRAMPAS: Dictionary = {&"cables": 4.0, &"soga": 3.5, &"aceite": 2.5}
const NOMBRES_TRAMPA: Dictionary = {&"cables": "los cables", &"soga": "la soga", &"aceite": "el aceite"}
const TEXTO_BUSCAR: String = "Buscar al Supra"
const TEXTO_SALIR: String = "Salir del baño con el Supra"
const TEXTO_CORRER: String = "¡Distraé a Pablo! El Supra llega al portón en %d s"
const TEXTO_RETRATO: String = "Tiempo para que el Supra escape a salvo"
const TEXTO_DEMAS: String = "Buscar a los demás"
const TEXTO_MUEBLE: String = "Le tirás una estantería en el medio del camino. Del otro lado se escucha cómo Pablo la patea... y después, nada.\nEl Supra llegó al auto del Tomi."
enum Supra { ESPERANDO, ATADO, LIBRE, ESCAPANDO, SALVADO, PERDIDO }

@export var amigos: Array[Npc] = []
@export var supra: Npc
@export var pablo: Npc
@export var supra_atado: Marker3D
## El portón de atrás (ahí suena cuando el Supra sale).
@export var porton: Marker3D
## Dónde aparece Pablo cuando salís del baño, y la puerta del baño (si te encuentra adentro).
@export var aparece_pablo: Marker3D
@export var puerta_bano: Marker3D
## Adónde va Pablo cuando le tirás las birras.
@export var ruido_birras: Marker3D
@export var bano: Area3D
## Muebles del laberinto: aparecen cuando se separan (la gente tiró todo al huir).
@export var laberinto: Node3D
@export_group("Tiempos")
## Segundos para encontrar al Supra antes de que llegue Pablo.
@export var tiempo_supra: float = 60.0
## Segundos que tarda el Supra en cruzar el laberinto (lo que tenés que aguantar).
@export var tiempo_escape: float = 22.0
@export_group("Persecución")
@export var chase_speed: float = 4.2
@export var catch_up_speed: float = 5.6
@export var catch_up_distance: float = 6.0
@export var grace_time: float = 0.4
@export var catch_distance: float = 0.9
@export var trail_step: float = 0.6
@export var stuck_time: float = 1.2

## Lo pone main antes de activar la tarea.
var objetos: Array[StringName] = []
var _player: Player
var _started: bool = false
var _supra: Supra = Supra.ESPERANDO
var _clock: float = 0.0
var _next_step: float = 0.0
var _vibra: AudioStreamPlayer3D
var _talking: Array[Npc] = []
var _trail: Array[Vector3] = []
var _stuck: float = 0.0
var _last_pos: Vector3
var _stun: float = 0.0
var _trampas: Array[Dictionary] = []
var _escape_left: float = 0.0
var _shown_seconds: int = -1
var _music: AudioStreamPlayer
var _aviso: AvisoTecla
var _retrato: RetratoEscape


func _ready() -> void:
	supra.interacted.connect(_on_supra)
	bano.body_exited.connect(_on_left_bathroom)
	_set_maze(false)


func setup(active: bool, player: Player) -> void:
	_player = player
	set_physics_process(false)
	if active and not _started:
		_started = true
		_separate.call_deferred()


func progress_text() -> String:
	match _supra:
		Supra.LIBRE:
			return TEXTO_SALIR
		Supra.ESCAPANDO:
			return TEXTO_CORRER % ceili(_escape_left)
		Supra.SALVADO, Supra.PERDIDO:
			return TEXTO_DEMAS
	return TEXTO_BUSCAR


func speakers() -> Array[Npc]:
	return _talking


## Durante la búsqueda los pibes no tienen sus charlas de la fiesta: lo que dicen lo maneja esta tarea.
func handles_npc(npc: Npc) -> bool:
	return npc in amigos or npc == supra or npc == pablo


func choice(tag: StringName) -> void:
	if tag == BIRRAS_TAG:
		_throw_birras()


func _separate() -> void:
	_talking = amigos.duplicate()
	dialogue_requested.emit(_lines([
		["Sosa", "La térmica tiene que estar en el fondo. Voy a devolver la luz."],
		["Tavo", "Y yo voy a hablar con Pablo. Es Pablo, amigo. Seguro es un malentendido."],
		["Mauri", "No, no, no, boludo. Yo no me quedo acá parado. NO."],
		["Sosa", "{nombre}, buscá al Supra. Si lo encontrás, sáquenlo por el portón de atrás, que ahí está el Tomi."],
	]), cut_requested.emit.bind("Cada uno sale para un lado. Te quedás solo en la oscuridad.", _split, _listen))


func _split() -> void:
	for npc: Npc in amigos:
		_set_visible(npc, false)
	_set_maze(true)
	supra.global_transform = supra_atado.global_transform
	_set_visible(supra, true)
	_set_anim(supra, &"sitting", 1.0)
	_set_anim(supra, &"lean", 18.0)
	_supra = Supra.ATADO
	_vibra = AudioStreamPlayer3D.new()
	_vibra.stream = VIBRA
	(_vibra.stream as AudioStreamOggVorbis).loop = true
	_vibra.volume_db = 4.0
	_vibra.unit_size = 4.0
	supra.add_child(_vibra)
	_vibra.position = Vector3.UP * 0.9


func _listen() -> void:
	_talking = []
	_vibra.play()
	_clock = 0.0
	_next_step = 2.0
	set_physics_process(true)
	dialogue_requested.emit(_lines([["", "En el silencio se escucha un celular vibrando, para el lado de los baños. Y pasos. Alguien camina por el boliche."]]), Callable())
	progress_changed.emit(task_id, progress_text())


func _physics_process(delta: float) -> void:
	match _supra:
		Supra.ATADO:
			_approaching_steps(delta)
		Supra.ESCAPANDO:
			_escape(delta)


## Los pasos de Pablo se escuchan cada vez más fuertes y seguidos: cuando se termina el tiempo, llega al baño.
func _approaching_steps(delta: float) -> void:
	_clock += delta
	var t := clampf(_clock / tiempo_supra, 0.0, 1.0)
	_next_step -= delta
	if _next_step <= 0.0:
		_next_step = lerpf(1.3, 0.45, t)
		_play(PASOS[randi() % PASOS.size()], lerpf(-22.0, 2.0, t))
	if _clock < tiempo_supra:
		return
	set_physics_process(false)
	if bano.overlaps_body(_player):
		pablo.global_transform = puerta_bano.global_transform
		_set_visible(pablo, true)
		_set_anim(pablo, &"knife_arm", 1.0)
		_cornered()
		return
	_supra = Supra.PERDIDO
	_vibra.stop()
	_set_visible(supra, false)
	dialogue_requested.emit(_lines([["", "Los pasos se meten en el baño del fondo. Un golpe. El celular del Supra dejó de vibrar."]]), Callable())
	progress_changed.emit(task_id, progress_text())


func _on_supra() -> void:
	if _supra != Supra.ATADO:
		return
	set_physics_process(false)
	_vibra.stop()
	_talking = [supra]
	dialogue_requested.emit(_lines([
		["", "El Supra está atado al inodoro, con la boca tapada. Le sacás la cinta y lo desatás como podés."],
		["Supra", "Papu... papu. Fue Pablo. Me ató PABLO :v"],
		["Supra", "Está acá cerca, lo escuché. Rajemos por el portón, ya."],
	]), _supra_free)


func _supra_free() -> void:
	_talking = []
	_supra = Supra.LIBRE
	_set_anim(supra, &"sitting", 0.0)
	_set_anim(supra, &"lean", 0.0)
	progress_changed.emit(task_id, progress_text())
	if not bano.overlaps_body(_player):
		_start_escape()


func _on_left_bathroom(body: Node3D) -> void:
	if body == _player and _supra == Supra.LIBRE:
		_start_escape()


## Apenas salís del baño, el Supra se va por otro lado y aparece Pablo, pegado a vos.
func _start_escape() -> void:
	_supra = Supra.ESCAPANDO
	_escape_left = tiempo_escape
	_retrato = RetratoEscape.new()
	add_child(_retrato)
	_retrato.mostrar(supra, TEXTO_RETRATO)
	_retrato.set_tiempo(_escape_left)
	_set_visible(supra, false)
	pablo.global_transform = aparece_pablo.global_transform
	var to := _player.global_position - pablo.global_position
	pablo.rotation.y = atan2(to.x, to.z)
	_set_visible(pablo, true)
	_set_anim(pablo, &"knife_arm", 1.0)
	_play(APARICION, 8.0)
	_start_music()
	_trail = [_player.global_position]
	_last_pos = pablo.global_position
	_stuck = 0.0
	_stun = grace_time
	_aviso = AvisoTecla.new()
	add_child(_aviso)
	_update_aviso()
	set_physics_process(true)
	progress_changed.emit(task_id, progress_text())


func _escape(delta: float) -> void:
	_escape_left -= delta
	_retrato.set_tiempo(_escape_left)
	if ceili(_escape_left) != _shown_seconds:
		_shown_seconds = ceili(_escape_left)
		progress_changed.emit(task_id, progress_text())
	if _escape_left <= 0.0:
		_block_path()
		return
	var here := _player.global_position
	if _trail.is_empty() or _trail.back().distance_to(here) > trail_step:
		_trail.append(here)
	if _stun > 0.0:
		_stun -= delta
		pablo.walk_to(pablo.global_position)
		_last_pos = pablo.global_position
		return
	_check_traps()
	if _stun > 0.0:
		return
	var gap := pablo.global_position - here
	pablo.walk_speed = catch_up_speed if gap.length() > catch_up_distance else chase_speed
	_follow_trail(delta)
	gap = pablo.global_position - here
	if Vector2(gap.x, gap.z).length() < catch_distance:
		_on_caught()


## Pablo sigue tus pasos (así rodea los muebles por donde pasaste vos).
func _follow_trail(delta: float) -> void:
	var target: Vector3 = _trail[0]
	var to := target - pablo.global_position
	if Vector2(to.x, to.z).length() < 0.5 and _trail.size() > 1:
		_trail.pop_front()
		target = _trail[0]
	pablo.walk_to(target)
	_stuck = _stuck + delta if pablo.global_position.distance_to(_last_pos) < chase_speed * delta * 0.3 else 0.0
	_last_pos = pablo.global_position
	if _stuck > stuck_time:
		_stuck = 0.0
		pablo.global_position = target
		_trail.pop_front()
		if _trail.is_empty():
			_trail.append(_player.global_position)


func _unhandled_input(event: InputEvent) -> void:
	if _supra != Supra.ESCAPANDO or not event.is_action_pressed(TRAP_ACTION):
		return
	for kind: StringName in TRAMPAS:
		if kind in objetos:
			_drop_trap(kind)
			return


## Tirás una trampa a tus pies: cuando Pablo la pisa, lo frena un rato.
func _drop_trap(kind: StringName) -> void:
	objetos.erase(kind)
	objeto_usado.emit(kind)
	var node := _trap_model(kind)
	add_child(node)
	node.global_position = Vector3(_player.global_position.x, 0.02, _player.global_position.z)
	node.rotation.y = _player.rotation.y
	_trampas.append({"kind": kind, "node": node})
	_update_aviso()


func _check_traps() -> void:
	for trap: Dictionary in _trampas:
		var node: Node3D = trap.node
		var gap := pablo.global_position - node.global_position
		if Vector2(gap.x, gap.z).length() > 0.75:
			continue
		_trampas.erase(trap)
		_spring(trap.kind, node)
		return


func _spring(kind: StringName, node: Node3D) -> void:
	_stun = TRAMPAS[kind]
	pablo.walk_to(pablo.global_position)
	var modelo := pablo.get_node_or_null(^"Modelo") as Node3D
	var tween := create_tween()
	match kind:
		&"soga":
			_play_at(GOLPE, node.global_position, 2.0)
			if modelo != null:
				tween.tween_property(modelo, ^"rotation:x", deg_to_rad(80.0), 0.25)
				tween.tween_interval(_stun - 0.9)
				tween.tween_property(modelo, ^"rotation:x", 0.0, 0.5)
		&"aceite":
			tween.tween_property(pablo, ^"rotation:y", pablo.rotation.y + TAU * 1.5, 1.0).set_ease(Tween.EASE_OUT)
			if modelo != null:
				tween.parallel().tween_property(modelo, ^"rotation:z", deg_to_rad(25.0), 0.3)
				tween.tween_property(modelo, ^"rotation:z", 0.0, 0.4)
		&"cables":
			_play_at(CHISPAS, node.global_position, 10.0)
			var spark := OmniLight3D.new()
			spark.light_color = Color(0.5, 0.75, 1.0)
			spark.omni_range = 4.0
			node.add_child(spark)
			spark.position.y = 0.5
			var base_x := modelo.position.x if modelo != null else 0.0
			for i: int in int(_stun / 0.08):
				tween.tween_callback(func() -> void:
					spark.light_energy = randf_range(0.0, 4.0)
					if modelo != null:
						modelo.position.x = base_x + randf_range(-0.04, 0.04))
				tween.tween_interval(0.08)
			tween.tween_callback(spark.queue_free)
			if modelo != null:
				tween.tween_property(modelo, ^"position:x", base_x, 0.05)
	tween.tween_callback(node.queue_free)


func _trap_model(kind: StringName) -> Node3D:
	var root := Node3D.new()
	match kind:
		&"soga":
			root.add_child(_box(Vector3(1.6, 0.04, 0.04), Vector3(0, 0.25, 0), Color(0.55, 0.42, 0.25)))
			root.add_child(_box(Vector3(0.06, 0.3, 0.06), Vector3(-0.8, 0.15, 0), Color(0.3, 0.2, 0.1)))
			root.add_child(_box(Vector3(0.06, 0.3, 0.06), Vector3(0.8, 0.15, 0), Color(0.3, 0.2, 0.1)))
		&"aceite":
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.65
			mesh.bottom_radius = 0.65
			mesh.height = 0.01
			var material := StandardMaterial3D.new()
			material.albedo_color = Color(0.12, 0.1, 0.03, 0.85)
			material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			material.metallic = 0.8
			material.roughness = 0.05
			mesh.material = material
			var puddle := MeshInstance3D.new()
			puddle.mesh = mesh
			root.add_child(puddle)
		&"cables":
			for i: int in 4:
				var cable := _box(Vector3(1.3, 0.03, 0.03), Vector3(0, 0.02, -0.3 + i * 0.2), Color(0.05, 0.05, 0.05))
				cable.rotation.y = randf_range(-0.5, 0.5)
				root.add_child(cable)
	return root


func _box(size: Vector3, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	return instance


func _update_aviso() -> void:
	if _aviso == null:
		return
	for kind: StringName in TRAMPAS:
		if kind in objetos:
			_aviso.mostrar("Q: tirar %s" % NOMBRES_TRAMPA[kind])
			return
	_aviso.mostrar("")


## El Supra llegó al portón: le tirás una estantería en el medio del camino a Pablo (cinemática).
func _block_path() -> void:
	set_physics_process(false)
	_supra = Supra.SALVADO
	_close_hud()
	_play_at(PORTON, porton.global_position, -2.0)
	pablo.walk_to(pablo.global_position)
	_player.set_controls_enabled(false)
	var dir := pablo.global_position - _player.global_position
	dir.y = 0.0
	if dir.length() < 0.1:
		dir = -_player.global_basis.z
	dir = dir.normalized()
	var spot := _player.global_position + dir * 1.4
	spot.y = 0.0
	var shelf := _shelf()
	add_child(shelf)
	shelf.global_position = spot
	shelf.rotation.y = atan2(dir.x, dir.z)
	_player.focus_on(spot + Vector3.UP * 0.8, 50.0, 0.3)
	var tween := create_tween()
	tween.tween_property(shelf, ^"rotation:x", deg_to_rad(90.0), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_callback(_play_at.bind(GOLPE, spot, 10.0))
	tween.tween_interval(1.0)
	tween.tween_callback(func() -> void:
		_stop_music()
		cut_requested.emit(TEXTO_MUEBLE, _hide_pablo, _after_block))


func _shelf() -> StaticBody3D:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(1.8, 2.2, 0.45)
	shape.shape = box
	shape.position.y = 1.1
	body.add_child(shape)
	body.add_child(_box(Vector3(1.8, 2.2, 0.45), Vector3(0, 1.1, 0), Color(0.22, 0.13, 0.07)))
	for i: int in 4:
		body.add_child(_box(Vector3(1.7, 0.04, 0.5), Vector3(0, 0.3 + i * 0.55, 0.02), Color(0.3, 0.19, 0.1)))
	return body


func _hide_pablo() -> void:
	_set_visible(pablo, false)
	_player.clear_focus(0.1)


func _after_block() -> void:
	progress_changed.emit(task_id, progress_text())


## Pablo llega a la puerta del baño con vos adentro.
func _cornered() -> void:
	_player.set_controls_enabled(false)
	_play(APARICION, 6.0)
	_player.focus_on(pablo.global_position + Vector3.UP * pablo.height_m * 0.92, 30.0, 0.15)
	await get_tree().create_timer(0.8).timeout
	if &"birras" in objetos:
		var line := _lines([["", "Pablo está en la puerta del baño. No te vio todavía."]])
		var tirar := DialogueChoice.new()
		tirar.text = "Tirar las birras para el lado de la barra"
		tirar.tag = BIRRAS_TAG
		var nada := DialogueChoice.new()
		nada.text = "Quedarte quieto"
		line.choices = [tirar, nada]
		dialogue_requested.emit(line, _after_choice)
		return
	_on_caught()


## Si no tiraste las birras, te ve.
func _after_choice() -> void:
	if &"birras" in objetos:
		_on_caught()


## Pablo va al ruido de las botellas: el Supra sigue atado y vos tenés que volver a empezar a desatarlo rápido.
func _throw_birras() -> void:
	objetos.erase(&"birras")
	objeto_usado.emit(&"birras")
	_player.clear_focus(0.3)
	_play_at(GOLPE, ruido_birras.global_position, 8.0)
	_player.set_controls_enabled.call_deferred(true)
	pablo.walk_speed = 2.6
	pablo.walk_to(ruido_birras.global_position)
	await get_tree().create_timer(4.0).timeout
	_set_visible(pablo, false)
	_clock = tiempo_supra * 0.6
	set_physics_process(true)


func _start_music() -> void:
	_music = AudioStreamPlayer.new()
	_music.stream = PERSECUCION
	_music.volume_db = 2.0
	add_child(_music)
	_music.play()


func _stop_music() -> void:
	if _music == null:
		return
	var music := _music
	_music = null
	var tween := create_tween()
	tween.tween_property(music, ^"volume_db", -40.0, 1.5)
	tween.tween_callback(music.queue_free)


## Te agarra: su cara a pantalla completa con el grito, y el día vuelve a empezar.
func _on_caught() -> void:
	set_physics_process(false)
	_stop_music()
	_close_hud()
	pablo.walk_to(pablo.global_position)
	_player.set_controls_enabled(false)
	_play(SCREAM, 6.0)
	var layer := CanvasLayer.new()
	layer.layer = 30
	add_child(layer)
	var black := ColorRect.new()
	black.color = Color.BLACK
	black.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(black)
	var face := TextureRect.new()
	face.texture = SCARE_FACE
	face.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	face.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	face.set_anchors_preset(Control.PRESET_FULL_RECT)
	layer.add_child(face)
	face.pivot_offset = get_viewport().get_visible_rect().size / 2.0
	var elapsed := 0.0
	while elapsed < 1.6:
		face.scale = Vector2.ONE * randf_range(1.1, 1.35)
		face.position = Vector2(randf_range(-40.0, 40.0), randf_range(-40.0, 40.0))
		face.modulate = Color(1.0, randf_range(0.5, 1.0), randf_range(0.5, 1.0))
		var wait := randf_range(0.03, 0.06)
		await get_tree().create_timer(wait).timeout
		elapsed += wait
	face.visible = false
	await get_tree().create_timer(0.4).timeout
	caught.emit()


func _close_hud() -> void:
	for node: CanvasLayer in [_aviso, _retrato]:
		if node != null:
			node.queue_free()
	_aviso = null
	_retrato = null


func _set_maze(on: bool) -> void:
	if laberinto == null:
		return
	laberinto.visible = on
	laberinto.process_mode = Node.PROCESS_MODE_INHERIT if on else Node.PROCESS_MODE_DISABLED


func _set_anim(npc: Npc, property: StringName, value: float) -> void:
	var animator := npc.get_node_or_null(^"Animador")
	if animator != null:
		animator.set(property, value)


func _set_visible(npc: Npc, value: bool) -> void:
	npc.visible = value
	npc.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED


func _play(stream: AudioStream, volume: float) -> void:
	var sound := AudioStreamPlayer.new()
	sound.stream = stream
	sound.volume_db = volume
	add_child(sound)
	sound.finished.connect(sound.queue_free)
	sound.play()


func _play_at(stream: AudioStream, at: Vector3, volume: float) -> void:
	var sound := AudioStreamPlayer3D.new()
	sound.stream = stream
	sound.volume_db = volume
	sound.unit_size = 8.0
	add_child(sound)
	sound.global_position = at
	sound.finished.connect(sound.queue_free)
	sound.play()


func _lines(seq: Array) -> DialogueLine:
	var first: DialogueLine = null
	var last: DialogueLine = null
	for entry: Array in seq:
		var line := DialogueLine.new()
		line.speaker = entry[0]
		line.text = entry[1]
		if last == null:
			first = line
		else:
			last.next = line
		last = line
	return first
