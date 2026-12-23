class_name PabloAdentro
extends TareaNivel
## Día 6: volvés a tu depto y está revuelto. Al mirar lo que dejaron (con E) la cámara va mostrando cada cosa.
## Después se escuchan pasos atrás tuyo, te das vuelta y está Pablo. Se corta la luz, saca un cuchillo y corre:
## hay que salir del edificio. Si te agarra, el día vuelve a empezar.

signal caught
signal _said

const APPEAR_SOUND: AudioStream = preload("res://assets/audio/sfx/pablo/aparicion.ogg")
const CHASE_MUSIC: AudioStream = preload("res://assets/audio/sfx/pablo/persecucion_casa_pablo.ogg")
const JUMPSCARE_SOUND: AudioStream = preload("res://assets/audio/sfx/pablo/jumpscare_casa_pablo.ogg")
const STEP_SOUNDS: Array[AudioStream] = [
	preload("res://assets/audio/sfx/pasos/paso_1.ogg"),
	preload("res://assets/audio/sfx/pasos/paso_2.ogg"),
	preload("res://assets/audio/sfx/pasos/paso_3.ogg"),
]
const LOOK_TEXT: String = "Ver qué pasó en el living"
const RUN_TEXT: String = "¡SALÍ DEL EDIFICIO!"
const ZOOM_FOV: float = 28.0
const ZOOM_TIME: float = 0.6
const TURN_FOV: float = 45.0
const TURN_TIME: float = 0.12
const FACE_HEIGHT: float = 0.92
const STEPS: int = 5
const STEP_GAP: float = 0.55
const MUSIC_DB: float = 4.0
const JUMPSCARE_DB: float = 6.0
const SCARE_FACE: Texture2D = preload("res://assets/textures/personajes/fotos/pablo.png")
const SCARE_TIME: float = 1.6
## Capa de los obstáculos del día 6: frenan al jugador pero Pablo los atraviesa.
const OBSTACLE_LAYER: int = 32
## Si te alejás mucho, Pablo acelera para no quedar lejos.
const CATCH_UP_DISTANCE: float = 7.0
const CATCH_UP_SPEED: float = 5.0

@export var pablo: Npc
@export var spawn: Marker3D
## Las luces del depto (se cortan cuando arranca la persecución).
@export var luces: Node3D
## Cuando arranca la persecución el ascensor deja de andar.
@export var ascensor: Ascensor
## Obstáculos que aparecen recién cuando Pablo sale a buscarte (te frenan a vos, a él no).
@export var obstaculos: Node3D
## Lo que dice Pablo cuando te das vuelta, según el camino.
@export var intro: DialogueLine
@export var intro_burlon: DialogueLine
@export var intro_defensor: DialogueLine
@export var atrapado: DialogueLine
@export var escapaste: DialogueLine
@export_group("Lo que vas mirando")
## Puntos (en el nivel) a los que va la cámara, uno por texto.
@export var focos_neutral: PackedVector3Array
@export var textos_neutral: PackedStringArray
@export var focos_burlon: PackedVector3Array
@export var textos_burlon: PackedStringArray
@export var focos_defensor: PackedVector3Array
@export var textos_defensor: PackedStringArray
@export_group("Persecución")
@export var chase_speed: float = 3.7
## Lo que se queda quieto mirándote en la oscuridad antes de salir a buscarte.
@export var grace_time: float = 1.4
@export var catch_distance: float = 0.9
@export var trail_step: float = 0.6
## Si se traba (escalera, ascensor) más de esto, aparece en tu último paso. Da más miedo así.
@export var stuck_time: float = 1.4

## Lo pone main antes de activar la tarea.
var camino: StringName = &"neutral"
var _player: Player
var _armed: bool = false
var _chasing: bool = false
var _pablo_talking: bool = false
var _trail: Array[Vector3] = []
var _stuck: float = 0.0
var _last_pos: Vector3
var _music: AudioStreamPlayer = null
var _knife: Node3D = null

@onready var _exit: Area3D = $Salida
@onready var _looks: Array[Interactable] = [$MirarPared, $MirarMesa]


func _ready() -> void:
	_set_obstacles(false)
	_exit.body_entered.connect(_on_exit)
	for look: Interactable in _looks:
		look.interacted.connect(_on_look)
		look.set_enabled(false)


func setup(active: bool, player: Player) -> void:
	_player = player
	player.collision_mask |= OBSTACLE_LAYER
	_armed = active
	for look: Interactable in _looks:
		look.set_enabled(active)


func progress_text() -> String:
	return RUN_TEXT if _chasing else LOOK_TEXT


## Solo cuando habla Pablo la cámara lo enfoca; mientras mirás las cosas, la cámara la maneja esta tarea.
func speakers() -> Array[Npc]:
	return [pablo] if _pablo_talking else []


## Hasta que lo ves, Pablo no está en su lugar de siempre.
func ocultar_pablo() -> void:
	_set_pablo_visible(false)


func romper_ascensor() -> void:
	if ascensor != null:
		ascensor.set_broken(true)


func _on_look() -> void:
	if not _armed:
		return
	_armed = false
	for look: Interactable in _looks:
		look.set_enabled(false)
	await _show_clues()
	await _steps_behind()
	_turn_around()
	await get_tree().create_timer(TURN_TIME + 0.5).timeout
	_pablo_talking = true
	dialogue_requested.emit(_intro_line(), _blackout)


## La cámara va a cada cosa que dejó Pablo, una por una, con su texto.
func _show_clues() -> void:
	var focos := focos_neutral
	var textos := textos_neutral
	if camino == &"burlon":
		focos = focos_burlon
		textos = textos_burlon
	elif camino == &"defensor":
		focos = focos_defensor
		textos = textos_defensor
	for i: int in mini(focos.size(), textos.size()):
		_player.set_controls_enabled(false)
		_player.focus_on(focos[i], ZOOM_FOV, ZOOM_TIME)
		await get_tree().create_timer(ZOOM_TIME).timeout
		var line := DialogueLine.new()
		line.text = textos[i]
		await _say(line)
	_player.set_controls_enabled(false)
	_player.clear_focus(0.4)


func _say(line: DialogueLine) -> void:
	var done := [false]
	dialogue_requested.emit(line, func() -> void:
		done[0] = true
		_said.emit())
	if not done[0]:
		await _said


## Pasos que entran desde el balcón. Pablo aparece siempre ahí (lejos de la salida), nunca pegado a vos.
func _steps_behind() -> void:
	var spot := spawn.global_position
	var to_player := _player.global_position - spot
	to_player.y = 0.0
	pablo.global_position = spot
	pablo.rotation.y = atan2(to_player.x, to_player.z)
	var outside := spot - to_player.normalized() * 2.0
	for i: int in STEPS:
		var t := float(i) / float(STEPS - 1)
		var step := AudioStreamPlayer3D.new()
		step.stream = STEP_SOUNDS[i % STEP_SOUNDS.size()]
		step.volume_db = lerpf(-6.0, 4.0, t)
		add_child(step)
		step.global_position = outside.lerp(spot, t)
		step.finished.connect(step.queue_free)
		step.play()
		await get_tree().create_timer(STEP_GAP).timeout
	await get_tree().create_timer(0.4).timeout


## Te das vuelta de golpe y está ahí.
func _turn_around() -> void:
	_set_pablo_visible(true)
	_player.set_controls_enabled(false)
	_play(APPEAR_SOUND, 6.0)
	_player.focus_on(_face(), TURN_FOV, TURN_TIME)


func _intro_line() -> DialogueLine:
	if camino == &"burlon" and intro_burlon != null:
		return intro_burlon
	if camino == &"defensor" and intro_defensor != null:
		return intro_defensor
	return intro


func _blackout() -> void:
	_pablo_talking = false
	_player.set_controls_enabled.call_deferred(true)
	var tween := create_tween()
	for i: int in 3:
		tween.tween_callback(_set_lights.bind(false))
		tween.tween_interval(0.12)
		tween.tween_callback(_set_lights.bind(true))
		tween.tween_interval(0.18)
	tween.tween_callback(_set_lights.bind(false))
	tween.tween_callback(_raise_knife)
	tween.tween_callback(_start_music)
	tween.tween_callback(_set_obstacles.bind(true))
	tween.tween_callback(romper_ascensor)
	tween.tween_interval(grace_time)
	tween.tween_callback(_start_chase)


func _start_chase() -> void:
	pablo.walk_speed = chase_speed
	_set_animator(&"run", 1.0)
	_trail = [_player.global_position]
	_last_pos = pablo.global_position
	_stuck = 0.0
	_chasing = true
	progress_changed.emit(task_id, RUN_TEXT)


## La música de la persecución suena igual de fuerte todo el tiempo, esté cerca o lejos.
func _start_music() -> void:
	if _music != null:
		return
	_music = AudioStreamPlayer.new()
	_music.stream = CHASE_MUSIC
	_music.volume_db = MUSIC_DB
	(_music.stream as AudioStreamOggVorbis).loop = true
	add_child(_music)
	_music.play()


func _physics_process(delta: float) -> void:
	if not _chasing:
		return
	var gap := pablo.global_position - _player.global_position
	pablo.walk_speed = CATCH_UP_SPEED if gap.length() > CATCH_UP_DISTANCE else chase_speed
	_follow_trail(delta)
	gap = pablo.global_position - _player.global_position
	if Vector2(gap.x, gap.z).length() < catch_distance and absf(gap.y) < 1.5:
		_on_caught()


## Pablo sigue tus pasos (así baja las mismas escaleras que vos).
func _follow_trail(delta: float) -> void:
	var here := _player.global_position
	if _trail.is_empty() or _trail.back().distance_to(here) > trail_step:
		_trail.append(here)
	var target: Vector3 = _trail[0]
	var to := target - pablo.global_position
	if Vector2(to.x, to.z).length() < 0.5 and absf(to.y) < 1.2 and _trail.size() > 1:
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
			_trail.append(here)


## Te agarra: sin charla, su cara a pantalla completa temblando con el grito, y el día vuelve a empezar.
func _on_caught() -> void:
	_stop()
	_stop_music(0.05)
	_player.set_controls_enabled(false)
	_play(JUMPSCARE_SOUND, JUMPSCARE_DB)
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
	while elapsed < SCARE_TIME:
		face.scale = Vector2.ONE * randf_range(1.1, 1.35)
		face.position = Vector2(randf_range(-40.0, 40.0), randf_range(-40.0, 40.0))
		face.rotation = randf_range(-0.06, 0.06)
		face.modulate = Color(1.0, randf_range(0.5, 1.0), randf_range(0.5, 1.0))
		var wait := randf_range(0.03, 0.06)
		await get_tree().create_timer(wait).timeout
		elapsed += wait
	face.visible = false
	await get_tree().create_timer(0.4).timeout
	caught.emit()


func _on_exit(body: Node3D) -> void:
	if not _chasing or body != _player:
		return
	_stop()
	_stop_music(2.0)
	_set_pablo_visible(false)
	_set_lights(true)
	dialogue_requested.emit(escapaste, completed.emit.bind(task_id))


func _stop() -> void:
	_chasing = false
	pablo.walk_to(pablo.global_position)
	_set_animator(&"run", 0.0)


func _stop_music(fade: float) -> void:
	if _music == null:
		return
	var music := _music
	_music = null
	var tween := create_tween()
	tween.tween_property(music, "volume_db", -40.0, fade)
	tween.tween_callback(music.queue_free)


## Cuchillo en la mano derecha y el brazo arriba.
func _raise_knife() -> void:
	_set_animator(&"knife_arm", 1.0)
	if _knife != null:
		return
	var skeletons := pablo.find_children("*", "Skeleton3D", true, false)
	if skeletons.is_empty():
		return
	var skeleton := skeletons[0] as Skeleton3D
	var attachment := BoneAttachment3D.new()
	var offset := 0.06
	if skeleton.find_bone(&"RightHand") >= 0:
		attachment.bone_name = &"RightHand"
	else:
		attachment.bone_name = &"RightLowerArm"
		offset = 0.27
	skeleton.add_child(attachment)
	_knife = Node3D.new()
	_knife.position = Vector3(0, offset, 0)
	attachment.add_child(_knife)
	_knife.add_child(_box(Vector3(0.03, 0.1, 0.03), Vector3(0, 0.0, 0), Color(0.08, 0.06, 0.05), 0.0))
	_knife.add_child(_box(Vector3(0.012, 0.2, 0.035), Vector3(0, 0.15, 0), Color(0.78, 0.8, 0.82), 0.9))


func _box(size: Vector3, at: Vector3, color: Color, metal: float) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = metal
	material.roughness = 0.3 if metal > 0.0 else 0.9
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = at
	return instance


func _set_animator(property: StringName, value: float) -> void:
	var animator := pablo.get_node_or_null(^"Animador")
	if animator != null:
		animator.set(property, value)


func _face() -> Vector3:
	return pablo.global_position + Vector3.UP * pablo.height_m * FACE_HEIGHT


func _set_pablo_visible(value: bool) -> void:
	pablo.visible = value
	pablo.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED


func _play(stream: AudioStream, volume: float) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()


func _set_obstacles(on: bool) -> void:
	if obstaculos == null:
		return
	obstaculos.visible = on
	for body: StaticBody3D in obstaculos.find_children("*", "StaticBody3D", true, false):
		body.set_deferred("collision_layer", OBSTACLE_LAYER if on else 0)


func _set_lights(on: bool) -> void:
	for light: Light3D in luces.find_children("*", "Light3D", true, false):
		light.visible = on
