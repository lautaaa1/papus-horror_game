class_name Apagon
extends TareaNivel
## Día 7: Pablo baja la térmica. Se corta la música, se apagan las luces y solo quedan los carteles verdes de SALIDA.
## La gente huye por la puerta de la calle y alguien la traba con un portazo. Vuelve una luz de emergencia
## y los pibes se juntan: el Supra no está.

const INTERRUPTOR: AudioStream = preload("res://assets/audio/sfx/interruptor.wav")
const CORRIENDO: AudioStream = preload("res://assets/audio/sfx/boliche/multitud_corriendo.ogg")
const GRITOS: AudioStream = preload("res://assets/audio/sfx/boliche/multitud_gritando.ogg")
const PORTAZO: AudioStream = preload("res://assets/audio/sfx/pablo/portazo.ogg")

## Segundos de fiesta normal antes del corte.
@export var espera: float = 3.0
@export var entorno: WorldEnvironment
@export var luces_boliche: LucesBoliche
## Luces y lámparas que se apagan (la barra, el baño, las bombitas, los leds del techo).
@export var apagar: Array[Node3D] = []
## Luces verdes de SALIDA: quedan prendidas y se notan más en la oscuridad.
@export var salidas: Array[Light3D] = []
@export var gente: Array[Multitud] = []
@export var bailarines: BailarinNpc
## Lo que deja de estar (el DJ, el Supra) o de andar (el baile con el Mauri).
@export var ocultar: Array[Node3D] = []
@export var desactivar: Array[Node] = []
## La puerta de la calle: se abre para que salga la gente y después se traba.
@export var puerta_cerrada: Node3D
@export var puerta_abierta: Node3D
@export var emergencia: Node3D
## Dónde quedan los pibes y vos cuando vuelve la luz de emergencia.
@export var amigos: Array[Npc] = []
@export var lugares_amigos: Array[Marker3D] = []
@export var lugar_jugador: Marker3D
@export var texto_portazo: String = "Un portazo. Del otro lado se escucha una cadena. Alguien trabó la puerta de la calle."

var _player: Player
var _started: bool = false
var _time: float = 0.0


func setup(active: bool, player: Player) -> void:
	_player = player
	set_process(false)
	if emergencia != null:
		emergencia.visible = false
	if active and not _started:
		_started = true
		_run.call_deferred()


func speakers() -> Array[Npc]:
	return amigos


func _process(delta: float) -> void:
	_time += delta
	var flicker := 0.75 + 0.25 * sin(_time * 23.0) * sin(_time * 3.1)
	for light: Light3D in emergencia.find_children("*", "Light3D", true, false):
		light.light_energy = light.get_meta(&"base", light.light_energy) * flicker


func _run() -> void:
	await get_tree().create_timer(espera).timeout
	_player.set_controls_enabled(false)
	_play(INTERRUPTOR, 8.0)
	_blackout()
	await get_tree().create_timer(1.8).timeout
	for light: Light3D in salidas:
		light.light_energy *= 2.2
		light.omni_range = 6.0
	dialogue_requested.emit(_lines([
		["Mauri", "¿Eh? ¿Qué pasó con la música?"],
		["Sosa", "Se cortó todo. No se muevan, wachin."],
		["Sosa", "Esto no es un corte de luz. Alguien bajó la térmica."],
	]), _flee)


func _blackout() -> void:
	for player: Node in get_tree().get_nodes_in_group(&"musica_boliche"):
		player.stop()
	if luces_boliche != null:
		luces_boliche.set_on(false)
	for node: Node3D in apagar:
		node.visible = false
	for node: Node3D in ocultar:
		node.visible = false
		node.process_mode = Node.PROCESS_MODE_DISABLED
	for node: Node in desactivar:
		node.process_mode = Node.PROCESS_MODE_DISABLED
	if bailarines != null:
		bailarines.parar()
	for crowd: Multitud in gente:
		crowd.bailando = false
	if entorno != null:
		entorno.environment = entorno.environment.duplicate()
		create_tween().tween_property(entorno.environment, ^"ambient_light_energy", 0.08, 0.15)


func _flee() -> void:
	_player.set_controls_enabled.call_deferred(false)
	if puerta_cerrada != null:
		puerta_cerrada.visible = false
	if puerta_abierta != null:
		puerta_abierta.visible = true
	_play(CORRIENDO, 6.0)
	_play(GRITOS, 3.0)
	var pending := [gente.size()]
	for crowd: Multitud in gente:
		crowd.se_fueron.connect(func() -> void: pending[0] -= 1, CONNECT_ONE_SHOT)
		crowd.huir()
	while pending[0] > 0:
		await get_tree().process_frame
	_play(PORTAZO, 6.0)
	cut_requested.emit(texto_portazo, _gather, _final_talk)


func _gather() -> void:
	if puerta_cerrada != null:
		puerta_cerrada.visible = true
	if puerta_abierta != null:
		puerta_abierta.visible = false
	if entorno != null:
		entorno.environment.ambient_light_energy = 0.18
	for light: Light3D in emergencia.find_children("*", "Light3D", true, false):
		light.set_meta(&"base", light.light_energy)
	emergencia.visible = true
	set_process(true)
	for i: int in mini(amigos.size(), lugares_amigos.size()):
		amigos[i].global_transform = lugares_amigos[i].global_transform
	if lugar_jugador != null:
		_player.global_transform = lugar_jugador.global_transform
	var center := Vector3.ZERO
	for npc: Npc in amigos:
		var to := _player.global_position - npc.global_position
		npc.rotation.y = atan2(to.x, to.z)
		center += npc.global_position / amigos.size()
	var dir := center - _player.global_position
	_player.rotation.y = atan2(-dir.x, -dir.z)


func _final_talk() -> void:
	dialogue_requested.emit(_lines([
		["Mauri", "¿Y el Supra? ¿Alguien vio al Supra?"],
		["Tavo", "Estaba en la barra recién, amigo. Seguro salió con la gente."],
		["Sosa", "No salió. Lo vi quedarse. Y la puerta está trabada con una cadena."],
		["Mauri", "Le estoy escribiendo y no le llega nada, boludo. NO LE LLEGA NADA."],
		["Sosa", "Pablo está acá adentro. Con nosotros."],
		["Tavo", "No digas boludeces, Fran... Pablo no haría algo así. ¿No, {nombre}?"],
		["Sosa", "Nadie se separa. Vamos a buscar al Supra."],
	]), completed.emit.bind(task_id))


func _play(stream: AudioStream, volume: float) -> void:
	var sound := AudioStreamPlayer.new()
	sound.stream = stream
	sound.volume_db = volume
	add_child(sound)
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
