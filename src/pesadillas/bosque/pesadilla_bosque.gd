class_name PesadillaBosque
extends Minijuego
## Pesadilla "El bosque de Pablo": de noche, con la linterna, hay que juntar 10 moñadas pegadas en el bosque.
## El Largo (Pablo altísimo de traje negro) aparece de la nada cada tanto: mirarlo o acercarte distorsiona la imagen
## y si te pasás, te agarra. Cuantas más moñadas, más seguido aparece.
## Desde la quinta moñada, cuando El Largo no está, sale la cabeza gigante a perseguirte: alumbrada se frena.
## Cada tanto pasa el Moya en la 110 hacia donde está la moñada más cercana: sirve de pista (no hace daño). Si te agarran o juntás todas, te despertás.

const NOTE_POOL: Array[String] = [
	"Pablo: los maté a sentones.",
	"Pablo: me senté arriba de tu macho.",
	"Pablo: me encanta el pinocho.",
	"Pablo: antes de dormir me gusta tomar leche en la cama.",
	"Pablo: estaba haciendo el licuado y me senté sobre una banana.",
	"Pablo: en año nuevo me explotan el ano.",
	"Pablo: y sí, sí, lo tengo re en el orto.",
	"Pablo: escupí un pedazo de huevo.",
	"Pablo: en Independiente ahí los re manosean.",
	"Pablo: me vas a tener que dar uno de esos palos negros.",
	"Pablo: cómo rebota esa pija.",
	"Drakuks: me voy a comer algo antes de dormir porque mañana me la sacan.",
	"Drakuks: miralo a Simeone, está re engomado, ¿no lo viste corriendo?",
	"Pablo: me pusiste peluca y me rompiste el culo.",
	"Pablo: yo no cierro el culo porque ya lo tengo...",
	"Pablo: comería semen de mujer.",
	"Pablo: Supra, sos el padre eterno de mis hijos.",
	"Pablo: ¿dónde está el puto que contraté?",
	"Drakuks: Mauri, haceme el orto.",
	"Drakuks: me enamoré de tu pitoo.",
	"Pablo: imaginate que yo sea tu novia, Fran.",
]
const NOTES_TO_WIN: int = 10
const AMBIENT_SOUND: AudioStream = preload("res://assets/audio/sfx/pesadillas/bosque_ambiente.ogg")
const HEAD_SOUND: AudioStream = preload("res://assets/audio/sfx/pesadillas/cabeza_persecucion.ogg")
const LARGO_SOUND: AudioStream = preload("res://assets/audio/sfx/pesadillas/largo.ogg")
const SCREAM_SOUND: AudioStream = preload("res://assets/audio/sfx/pesadillas/grito_screamer.ogg")
const STATIC_SOUND: AudioStream = preload("res://assets/audio/sfx/pesadillas/estatica_vhs.ogg")
## Después del grito: pantalla negra con estática VHS y te despertás (no se vuelve a ver el bosque).
const WAKE_STATIC_TIME: float = 0.9
const BREATH_SOUND: AudioStream = preload("res://assets/audio/sfx/pablo/respiracion.ogg")
const MOTO_SOUND: AudioStream = preload("res://assets/audio/sfx/auto_andando.ogg")
const MOTO_SCENE: PackedScene = preload("res://src/levels/plaza_racing/props/moto_110.tscn")
const MOYA_TEXTURE: Texture2D = preload("res://assets/textures/personajes/moya.png")
const STEP_SOUNDS: Array[AudioStream] = [
	preload("res://assets/audio/sfx/pasos/paso_1.ogg"),
	preload("res://assets/audio/sfx/pasos/paso_2.ogg"),
	preload("res://assets/audio/sfx/pasos/paso_3.ogg"),
]
const STATIC_SHADER: String = """
shader_type canvas_item;
uniform float amount = 0.0;
uniform sampler2D screen : hint_screen_texture, filter_linear;
float noise(vec2 at) { return fract(sin(dot(at, vec2(12.9898, 78.233))) * 43758.5453); }
void fragment() {
	float wobble = (noise(vec2(floor(UV.y * 90.0), floor(TIME * 24.0))) - 0.5) * amount * 0.04;
	vec3 picture = texture(screen, SCREEN_UV + vec2(wobble, 0.0)).rgb;
	float n = noise(floor(FRAGCOORD.xy / 3.0) + fract(TIME * 7.0) * 113.0);
	COLOR = vec4(mix(picture, vec3(n), amount * 0.75), 1.0);
}
"""
const HEAD_FROM: int = 3
const EYE_HEIGHT: float = 1.6
const WALK_SPEED: float = 3.4
const SPRINT_SPEED: float = 5.8
const STAMINA: float = 5.0
const STAMINA_REGEN: float = 0.6
const GRAVITY: float = 14.0
const MOUSE_SENSITIVITY: float = 0.0025
const PICK_RANGE: float = 2.4
const PICK_ANGLE_DEG: float = 30.0
const STEP_EVERY: Vector2 = Vector2(0.55, 0.36)
## De la primera a la última moñada: cuánto lo podés mirar, cada cuánto aparece, a qué distancia y cuánto se queda.
const LOOK_LIMIT: Vector2 = Vector2(2.0, 1.2)
const LARGO_EVERY: Vector2 = Vector2(14.0, 5.0)
const LARGO_DISTANCE: Vector2 = Vector2(26.0, 11.0)
## A veces aparece cerquita: la chance sube con las moñadas.
const LARGO_CLOSE: Vector2 = Vector2(6.0, 11.0)
const LARGO_CLOSE_CHANCE: Vector2 = Vector2(0.3, 0.6)
const LARGO_STAY: Vector2 = Vector2(7.0, 11.0)
const LARGO_NEAR: float = 20.0
const LARGO_TOUCH: float = 3.0
## Cuando no lo mirás, se te acerca de a poco.
const LARGO_CREEP: Vector2 = Vector2(0.8, 2.0)
const VIEW_ANGLE_DEG: float = 32.0
const SIGHT_RANGE: float = 50.0
const HEAD_SPEED: Vector2 = Vector2(7.5, 10.5)
## Alumbrada ya no se frena del todo: sigue a esta fracción de la velocidad.
const HEAD_LIT_SLOW: float = 0.2
const HEAD_CHASE: float = 18.0
const HEAD_REST: Vector2 = Vector2(16.0, 8.0)
const HEAD_START_DISTANCE: float = 26.0
const HEAD_CATCH: float = 2.4
const HEAD_HEIGHT: float = 1.9
const FLASH_RANGE: float = 16.0
const FLASH_ANGLE_DEG: float = 18.0
const MOYA_FIRST: Vector2 = Vector2(40.0, 60.0)
const MOYA_EVERY: Vector2 = Vector2(90.0, 160.0)
const MOYA_SIDE: float = 12.0
const MOYA_RIDE: float = 45.0
const MOYA_SPEED: float = 9.0
const SCARE_TIME: float = 1.6
const SCREAM_VOLUME_DB: float = 6.0
const HEAD_SCARE: Texture2D = preload("res://assets/textures/personajes/fotos/pablo_cabeza_gigante.png")
const LARGO_SCARE: Texture2D = preload("res://assets/textures/personajes/fotos/pablo_largo_cara.png")

var _map: BosqueMapa
var _body: CharacterBody3D
var _head_pivot: Node3D
var _flashlight: SpotLight3D
var _pitch: float = 0.0
var _stamina: float = STAMINA
var _step_left: float = 0.0
var _notes: Array[Node3D] = []
var _pages: int = 0
var _dead: bool = false
var _largo: Npc
var _largo_left: float = 0.0
var _largo_stay: float = 0.0
var _look: float = 0.0
var _big_head: Node3D
var _head_chasing: bool = false
var _head_left: float = 0.0
var _moya_left: float = 0.0
var _space: PhysicsDirectSpaceState3D

var _static: ColorRect
var _black: ColorRect
var _note_label: Label
var _prompt: Label
var _stamina_bar: ProgressBar
var _scare: TextureRect
var _steps: AudioStreamPlayer
var _breath: AudioStreamPlayer
var _head_sound: AudioStreamPlayer
var _largo_sound: AudioStreamPlayer3D


func _ready() -> void:
	build_stage(BosqueMapa.GROUND, Color.BLACK)
	var overlay := build_overlay("PESADILLA — EL BOSQUE DE PABLO", "")
	_darken()
	_map = BosqueMapa.new()
	stage.add_child(_map)
	_spawn_player()
	_place_notes()
	_largo = EntidadesBosque.largo(NPC_SCENE)
	stage.add_child(_largo)
	EntidadesBosque.setup_largo(_largo)
	_largo.visible = false
	_big_head = EntidadesBosque.head(1.1)
	_big_head.visible = false
	stage.add_child(_big_head)
	_build_hud(overlay)
	_build_audio()
	_moya_left = randf_range(MOYA_FIRST.x, MOYA_FIRST.y)
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	say("Juntá las 10 moñadas. No te quedes mirando al Largo. Si la cabeza te sigue, alumbrala.")


func _unhandled_input(event: InputEvent) -> void:
	if _dead or _ended:
		return
	var motion := event as InputEventMouseMotion
	if motion != null and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_body.rotation.y -= motion.relative.x * MOUSE_SENSITIVITY
		_pitch = clampf(_pitch - motion.relative.y * MOUSE_SENSITIVITY, -1.4, 1.4)
		_head_pivot.rotation.x = _pitch
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo:
		if key.keycode == KEY_E:
			_try_pick()
		elif key.keycode == KEY_L:
			_flashlight.visible = not _flashlight.visible


func _physics_process(delta: float) -> void:
	if _dead or _ended:
		return
	var input := Vector2(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))).limit_length(1.0)
	var sprinting := Input.is_key_pressed(KEY_SHIFT) and input != Vector2.ZERO and _stamina > 0.0
	_stamina = clampf(_stamina + (-delta if sprinting else delta * STAMINA_REGEN), 0.0, STAMINA)
	var speed := SPRINT_SPEED if sprinting else WALK_SPEED
	var wish := _body.global_basis * Vector3(input.x, 0, input.y) * speed
	_body.velocity.x = wish.x
	_body.velocity.z = wish.z
	_body.velocity.y = 0.0 if _body.is_on_floor() else _body.velocity.y - GRAVITY * delta
	_body.move_and_slide()
	if input != Vector2.ZERO:
		_step_left -= delta
		if _step_left <= 0.0:
			_step_left = STEP_EVERY.y if sprinting else STEP_EVERY.x
			_steps.stream = STEP_SOUNDS.pick_random()
			_steps.play()


func _process(delta: float) -> void:
	if _dead or _ended:
		return
	var progress := clampf((_pages - 1) / float(NOTES_TO_WIN - 1), 0.0, 1.0)
	var danger := 0.0
	if _pages >= 1 and not _head_chasing:
		danger = _update_largo(delta, progress)
	if _pages >= HEAD_FROM and not _largo.visible:
		_update_head(delta, progress)
	_update_moya(delta)
	set_clock("Moñadas: %d/%d" % [_pages, NOTES_TO_WIN])
	_stamina_bar.value = _stamina
	_prompt.visible = _note_in_reach() != null
	_set_static(danger)
	_breath.volume_db = lerpf(-30.0, 2.0, clampf(danger * 1.5, 0.0, 1.0))


## El Largo aparece de la nada alrededor tuyo (casi siempre atrás o de costado) y se queda un rato.
## Mirarlo o estar cerca distorsiona la imagen; si se llena, te agarra. Devuelve cuánta distorsión hay (0 a 1).
func _update_largo(delta: float, progress: float) -> float:
	if not _largo.visible:
		_look = maxf(_look - delta, 0.0)
		_largo_left -= delta
		if _largo_left > 0.0:
			return 0.0
		var angle := _body.rotation.y + randf_range(-2.2, 2.2)
		var distance := lerpf(LARGO_DISTANCE.x, LARGO_DISTANCE.y, progress) * randf_range(0.8, 1.3)
		if randf() < lerpf(LARGO_CLOSE_CHANCE.x, LARGO_CLOSE_CHANCE.y, progress):
			distance = randf_range(LARGO_CLOSE.x, LARGO_CLOSE.y)
		_largo.global_position = _body.global_position + Vector3(sin(angle), 0, cos(angle)) * distance
		_largo.visible = true
		_largo_stay = lerpf(LARGO_STAY.x, LARGO_STAY.y, progress)
		_largo_sound.play()
	_largo_stay -= delta
	if _largo_stay <= 0.0:
		_hide_largo(progress)
		return 0.0
	var to_player := _body.global_position - _largo.global_position
	_largo.rotation.y = atan2(to_player.x, to_player.z)
	if _sees(_largo.global_position + Vector3.UP * EntidadesBosque.LARGO_HEIGHT * 0.85):
		_look += delta
	else:
		_look = maxf(_look - delta * 0.5, 0.0)
		var flat := Vector3(to_player.x, 0, to_player.z)
		_largo.global_position += flat.normalized() * minf(lerpf(LARGO_CREEP.x, LARGO_CREEP.y, progress) * delta, flat.length())
	var limit := lerpf(LOOK_LIMIT.x, LOOK_LIMIT.y, progress)
	var distance := Vector2(to_player.x, to_player.z).length()
	var danger := maxf(_look / limit, clampf(1.0 - distance / LARGO_NEAR, 0.0, 1.0) * 0.8)
	_largo_sound.stream_paused = danger > 0.7 and randf() < danger * 0.5
	if _look >= limit or distance < LARGO_TOUCH:
		_die(&"largo")
	return danger


func _hide_largo(progress: float) -> void:
	_largo.visible = false
	_largo_sound.stop()
	_largo_left = lerpf(LARGO_EVERY.x, LARGO_EVERY.y, progress) * randf_range(0.8, 1.2)


## La cabeza sale a buscarte un rato (solo cuando El Largo no está) y después se va. Alumbrada se queda quieta.
func _update_head(delta: float, progress: float) -> void:
	_head_left -= delta
	if _head_left <= 0.0:
		_head_chasing = not _head_chasing
		_head_left = HEAD_CHASE if _head_chasing else lerpf(HEAD_REST.x, HEAD_REST.y, progress)
		_big_head.visible = _head_chasing
		if _head_chasing:
			var angle := _body.rotation.y + randf_range(-0.8, 0.8)
			_big_head.global_position = _body.global_position + Vector3(sin(angle) * HEAD_START_DISTANCE, HEAD_HEIGHT, cos(angle) * HEAD_START_DISTANCE)
			_head_sound.play()
		else:
			_head_sound.stop()
			_largo_left = maxf(_largo_left, 4.0)
	if not _head_chasing:
		return
	var target := _body.global_position + Vector3.UP * HEAD_HEIGHT
	var to_player := target - _big_head.global_position
	_big_head.rotation.y = atan2(to_player.x, to_player.z)
	_head_sound.volume_db = lerpf(-24.0, 4.0, clampf(1.0 - to_player.length() / (HEAD_START_DISTANCE * 1.2), 0.0, 1.0))
	var step := lerpf(HEAD_SPEED.x, HEAD_SPEED.y, progress) * delta
	if _lit(_big_head.global_position):
		_big_head.position += Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * 0.02
		step *= HEAD_LIT_SLOW
	_big_head.global_position += to_player.normalized() * minf(step, to_player.length())
	if to_player.length() < HEAD_CATCH:
		_die(&"cabeza")


## Cada tanto el Moya sale de un costado en la 110 y se va para el lado de la moñada más cercana. No hace nada.
func _update_moya(delta: float) -> void:
	_moya_left -= delta
	if _moya_left > 0.0 or _notes.is_empty():
		return
	_moya_left = randf_range(MOYA_EVERY.x, MOYA_EVERY.y)
	var nearest := _notes[0]
	for note: Node3D in _notes:
		if note.global_position.distance_to(_body.global_position) < nearest.global_position.distance_to(_body.global_position):
			nearest = note
	var toward := nearest.global_position - _body.global_position
	toward.y = 0.0
	toward = toward.normalized()
	var side := Vector3(toward.z, 0, -toward.x)
	var start := _body.global_position + side * MOYA_SIDE
	var finish := start + toward * MOYA_RIDE
	var ride := Node3D.new()
	stage.add_child(ride)
	ride.global_position = start
	ride.look_at(finish + Vector3.UP * 0.0001, Vector3.UP)
	ride.rotate_y(PI)
	var moto := MOTO_SCENE.instantiate() as Node3D
	if moto is CSGShape3D:
		(moto as CSGShape3D).use_collision = false
	ride.add_child(moto)
	var moya := NPC_SCENE.instantiate() as Npc
	moya.name = "Moya"
	moya.character_texture = MOYA_TEXTURE
	moya.height_m = 1.68
	moya.position = Vector3(0, 0.32, -0.42)
	ride.add_child(moya)
	moya.set_physics_process(false)
	var animator := moya.get_node_or_null("Animador") as NpcAnimator
	if animator != null:
		animator.sitting = true
		animator.look_at_player = false
	var engine := AudioStreamPlayer3D.new()
	var loop := MOTO_SOUND.duplicate() as AudioStream
	loop.set("loop", true)
	engine.stream = loop
	engine.pitch_scale = 1.4
	engine.unit_size = 8.0
	ride.add_child(engine)
	engine.play()
	var tween := create_tween()
	tween.tween_property(ride, "global_position", finish, start.distance_to(finish) / MOYA_SPEED)
	tween.tween_callback(ride.queue_free)


func _try_pick() -> void:
	var note := _note_in_reach()
	if note == null:
		return
	_notes.erase(note)
	note.queue_free()
	_pages += 1
	_note_label.text = "\"%s\"" % note.get_meta(&"texto")
	_note_label.modulate.a = 1.0
	var tween := create_tween()
	tween.tween_interval(2.5)
	tween.tween_property(_note_label, "modulate:a", 0.0, 0.6)
	if _pages == 1:
		_largo_left = 5.0
	elif _pages == HEAD_FROM:
		_head_left = 6.0
		_head_chasing = false
	if _pages >= NOTES_TO_WIN:
		_largo.visible = false
		_big_head.visible = false
		_largo_sound.stop()
		_head_sound.stop()
		end_game(0, "Juntaste todas las moñadas. Escuchás la voz de Pablo: \"¿Dormiste bien?\"... y te despertás.")


func _note_in_reach() -> Node3D:
	var forward := -stage_camera.global_basis.z
	for note: Node3D in _notes:
		var offset := note.global_position - stage_camera.global_position
		if offset.length() < PICK_RANGE and rad_to_deg(forward.angle_to(offset)) < PICK_ANGLE_DEG:
			return note
	return null


func _sees(point: Vector3) -> bool:
	var offset := point - stage_camera.global_position
	if offset.length() > SIGHT_RANGE or rad_to_deg((-stage_camera.global_basis.z).angle_to(offset)) > VIEW_ANGLE_DEG:
		return false
	return _clear(point)


func _lit(point: Vector3) -> bool:
	if not _flashlight.visible:
		return false
	var offset := point - _flashlight.global_position
	if offset.length() > FLASH_RANGE or rad_to_deg((-_flashlight.global_basis.z).angle_to(offset)) > FLASH_ANGLE_DEG:
		return false
	return _clear(point)


func _clear(point: Vector3) -> bool:
	if _space == null:
		_space = stage.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(stage_camera.global_position, point, 1, [_body.get_rid()])
	return _space.intersect_ray(query).is_empty()


## Screamers: la cara del que te agarró de frente en toda la pantalla, temblando y "gritando" con el grito fuerte.
## El de El Largo además titila con la imagen rota; el de la cabeza, no.
func _die(cause: StringName) -> void:
	_dead = true
	_head_sound.stop()
	_largo_sound.stop()
	_largo.visible = false
	_big_head.visible = false
	play_sound(SCREAM_SOUND, SCREAM_VOLUME_DB)
	var largo := cause == &"largo"
	_scare.texture = LARGO_SCARE if largo else HEAD_SCARE
	_scare.pivot_offset = _scare.size / 2.0
	_scare.visible = true
	var elapsed := 0.0
	while elapsed < SCARE_TIME:
		_scare.scale = Vector2(randf_range(1.05, 1.2), randf_range(1.15, 1.4))
		_scare.position = Vector2(randf_range(-30.0, 30.0), randf_range(-30.0, 30.0))
		_scare.modulate = Color(1.0, randf_range(0.55, 1.0), randf_range(0.55, 1.0))
		if largo:
			_scare.visible = randf() < 0.8
			_set_static(randf_range(0.5, 0.95))
		var wait := randf_range(0.03, 0.07)
		await get_tree().create_timer(wait).timeout
		elapsed += wait
	_scare.visible = false
	_black.visible = true
	_set_static(1.0)
	play_sound(STATIC_SOUND, 0.0)
	await get_tree().create_timer(WAKE_STATIC_TIME).timeout
	_set_static(0.0)
	_ended = true
	finished.emit(0)


func _set_static(amount: float) -> void:
	_static.visible = amount > 0.01
	(_static.material as ShaderMaterial).set_shader_parameter("amount", amount)


func _darken() -> void:
	for child: Node in stage.get_children():
		if child is WorldEnvironment:
			var environment := (child as WorldEnvironment).environment
			environment.ambient_light_color = Color(0.035, 0.035, 0.045)
			environment.fog_enabled = true
			environment.fog_light_color = Color(0.015, 0.015, 0.02)
			environment.fog_density = 0.06
		elif child is DirectionalLight3D:
			var moon := child as DirectionalLight3D
			moon.light_energy = 0.06
			moon.light_color = Color(0.6, 0.7, 1.0)
			moon.shadow_enabled = false


func _spawn_player() -> void:
	_body = CharacterBody3D.new()
	_body.collision_layer = 2
	_body.collision_mask = 1
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.75
	shape.shape = capsule
	shape.position.y = 0.875
	_body.add_child(shape)
	stage.add_child(_body)
	_body.global_position = _map.spawn
	_head_pivot = Node3D.new()
	_head_pivot.position.y = EYE_HEIGHT
	_body.add_child(_head_pivot)
	stage_camera.get_parent().remove_child(stage_camera)
	_head_pivot.add_child(stage_camera)
	stage_camera.position = Vector3.ZERO
	stage_camera.rotation = Vector3.ZERO
	stage_camera.fov = 75.0
	_flashlight = SpotLight3D.new()
	_flashlight.position = Vector3(0.15, -0.12, 0)
	_flashlight.spot_range = FLASH_RANGE
	_flashlight.spot_angle = FLASH_ANGLE_DEG + 4.0
	_flashlight.spot_attenuation = 0.8
	_flashlight.light_energy = 3.0
	_flashlight.light_color = Color(1.0, 0.95, 0.82)
	_flashlight.shadow_enabled = true
	stage_camera.add_child(_flashlight)


## 10 lugares al azar del bosque, cada uno con una moñada distinta sacada de la lista.
func _place_notes() -> void:
	var spots := _map.note_spots.duplicate()
	spots.shuffle()
	var texts := NOTE_POOL.duplicate()
	texts.shuffle()
	for i: int in mini(NOTES_TO_WIN, spots.size()):
		var note := Node3D.new()
		note.set_meta(&"texto", texts[i])
		var paper := MeshInstance3D.new()
		var quad := QuadMesh.new()
		quad.size = Vector2(0.22, 0.3)
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(0.92, 0.9, 0.82)
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		quad.material = material
		paper.mesh = quad
		note.add_child(paper)
		var scribble := Label3D.new()
		scribble.text = "PABLO"
		scribble.pixel_size = 0.0016
		scribble.position.z = 0.002
		scribble.modulate = Color(0.15, 0.05, 0.05)
		note.add_child(scribble)
		_map.add_child(note)
		note.transform = spots[i]
		_notes.append(note)


func _build_hud(overlay: Control) -> void:
	_static = ColorRect.new()
	_static.set_anchors_preset(Control.PRESET_FULL_RECT)
	_static.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shader := Shader.new()
	shader.code = STATIC_SHADER
	var material := ShaderMaterial.new()
	material.shader = shader
	_static.material = material
	_static.visible = false
	overlay.add_child(_static)
	overlay.move_child(_static, 0)
	_black = ColorRect.new()
	_black.color = Color.BLACK
	_black.set_anchors_preset(Control.PRESET_FULL_RECT)
	_black.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_black.visible = false
	overlay.add_child(_black)
	overlay.move_child(_black, 0)
	_note_label = Label.new()
	_note_label.set_anchors_preset(Control.PRESET_CENTER)
	_note_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_note_label.offset_top = -160
	_note_label.add_theme_font_size_override("font_size", 26)
	_note_label.add_theme_constant_override("outline_size", 8)
	_note_label.add_theme_color_override("font_color", Color(1, 0.9, 0.75))
	_note_label.modulate.a = 0.0
	overlay.add_child(_note_label)
	_prompt = Label.new()
	_prompt.text = "[E] Agarrar la moñada"
	_prompt.set_anchors_preset(Control.PRESET_CENTER)
	_prompt.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_prompt.offset_top = 40
	_prompt.add_theme_constant_override("outline_size", 6)
	overlay.add_child(_prompt)
	_stamina_bar = ProgressBar.new()
	_stamina_bar.max_value = STAMINA
	_stamina_bar.show_percentage = false
	_stamina_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_stamina_bar.offset_left = 30
	_stamina_bar.offset_right = 230
	_stamina_bar.offset_top = -140
	_stamina_bar.offset_bottom = -126
	_stamina_bar.modulate = Color(1, 1, 1, 0.6)
	overlay.add_child(_stamina_bar)
	_scare = TextureRect.new()
	_scare.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scare.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_scare.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_scare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scare.visible = false
	overlay.add_child(_scare)


func _build_audio() -> void:
	var ambient := AudioStreamPlayer.new()
	var ambient_loop := AMBIENT_SOUND.duplicate() as AudioStream
	ambient_loop.set("loop", true)
	ambient.stream = ambient_loop
	ambient.volume_db = -4.0
	add_child(ambient)
	ambient.play()
	_steps = AudioStreamPlayer.new()
	_steps.volume_db = -8.0
	add_child(_steps)
	_breath = _loop_player(BREATH_SOUND)
	_breath.volume_db = -30.0
	_breath.play()
	_head_sound = _loop_player(HEAD_SOUND)
	_largo_sound = AudioStreamPlayer3D.new()
	_largo_sound.stream = LARGO_SOUND
	_largo_sound.unit_size = 10.0
	_largo_sound.max_distance = 80.0
	_largo_sound.position.y = 2.4
	_largo.add_child(_largo_sound)


func _loop_player(stream: AudioStream) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	var looped := stream.duplicate() as AudioStream
	looped.set("loop", true)
	player.stream = looped
	add_child(player)
	return player
