class_name MinijuegoGlobo
extends Minijuego
## Globo con el Tavo: el globo está en el piso con un inflador. Por turnos, cada uno va al inflador,
## infla al menos una vez y se aleja. Al que le explota, pierde.

const SONG: AudioStream = preload("res://assets/audio/music/tavo_song.mp3")
const POP_SOUND: AudioStream = preload("res://assets/audio/sfx/minijuegos/explosion_globo.ogg")
const POP_VOLUME_DB: float = 4.0
const MIN_PUMPS: int = 8
const MAX_PUMPS: int = 22
const BASE_RADIUS: float = 0.14
const GROW: float = 0.025
const PUMP_TIME: float = 0.22
const TAVO_PAUSE: float = 0.35
const AMOUNT_WIN: int = 15
const AMOUNT_LOSE: int = 8
const BALLOON_AT: Vector3 = Vector3(0, 0, 0)
const PUMP_AT: Vector3 = Vector3(0.5, 0, 0.15)
const TAVO_PUMP_SPOT: Vector3 = Vector3(0.85, 0, 0.45)
const TAVO_WAIT_SPOT: Vector3 = Vector3(1.9, 0, 1.0)
const VIEW_OVERVIEW: Vector3 = Vector3(-0.6, 1.6, 2.8)
const VIEW_PLAYER: Vector3 = Vector3(0.55, 1.35, 0.95)
const HAND_UP: Vector3 = Vector3(0.0, -0.3, -0.45)
const HAND_DOWN: Vector3 = Vector3(0.0, -0.5, -0.5)
const TAVO_LINES: Array[String] = ["¡Amigooo, cuidado!", "Uh, está re grande, che.", "Dale, tonto, inflá una más.", "Yo no le tengo miedo a un globo. Bueno, un poco."]

var _pumps: int = 0
var _pop_at: int = 0
var _pumps_this_turn: int = 0
var _player_turn: bool = false
var _busy: bool = false

var _balloon: MeshInstance3D
var _handle: Node3D
var _hand: Node3D
var _tavo: Npc
var _tavo_animator: NpcAnimator
var _buttons: HBoxContainer
var _inflate: Button
var _pass: Button
var _flash: ColorRect


func _ready() -> void:
	_pop_at = randi_range(MIN_PUMPS, MAX_PUMPS)
	build_stage(Color(0.35, 0.33, 0.3), Color(0.08, 0.08, 0.1))
	var overlay := build_overlay("EL GLOBO CON EL TAVO", "Tavo")
	_build_balloon()
	_build_pump()
	_tavo = spawn_friend(&"tavo", TAVO_WAIT_SPOT, -PI * 0.75)
	_tavo_animator = _tavo.get_node("Animador") as NpcAnimator
	_hand = add_player_hand(HAND_UP)
	_hand.visible = false
	_build_buttons(overlay)
	_flash = ColorRect.new()
	_flash.color = Color(1, 1, 1, 0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(_flash)
	_set_view(VIEW_OVERVIEW, BALLOON_AT + Vector3(0, 0.3, 0), 0.0)
	_update()
	play_music(SONG)
	say("¡Amigooo! Inflamos de a turnos. Al que le explota, pierde. Arranco yo.")
	await get_tree().create_timer(1.5).timeout
	_tavo_turn()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	if key.keycode == KEY_E:
		_on_inflate()
	elif key.keycode == KEY_Q:
		_on_pass()


func _tavo_turn() -> void:
	_player_turn = false
	_update()
	_tavo.walk_to(TAVO_PUMP_SPOT)
	await _tavo.arrived
	_tavo.rotation.y = atan2(PUMP_AT.x - TAVO_PUMP_SPOT.x, PUMP_AT.z - TAVO_PUMP_SPOT.z)
	var times := randi_range(1, 3)
	for i: int in times:
		await get_tree().create_timer(TAVO_PAUSE).timeout
		await _pump_motion(true)
		if _grow():
			_pop(AMOUNT_WIN, "¡PUM! ¡AAAH! ...Me explotó a mí. Bueno, ganaste, tonto. Revancha otro día.")
			_tavo_flies()
			return
		if randf() < 0.5:
			say(TAVO_LINES.pick_random())
	_tavo.walk_to(TAVO_WAIT_SPOT)
	await _tavo.arrived
	_player_turn_start()


func _player_turn_start() -> void:
	_player_turn = true
	_pumps_this_turn = 0
	_set_view(VIEW_PLAYER, BALLOON_AT + Vector3(0, 0.15, 0), 0.8)
	_hand.visible = true
	say("Tu turno, amigooo. Inflá (E) las veces que quieras y pasá (Q).")
	_update()


func _on_inflate() -> void:
	if not _player_turn or _busy or _ended:
		return
	_busy = true
	_pumps_this_turn += 1
	await _pump_motion(false)
	_busy = false
	if _grow():
		_pop(AMOUNT_LOSE, "¡PUM! JAJAJA te explotó en la cara, amigooo. Igual estuvo bueno.")
		return
	_update()


func _on_pass() -> void:
	if not _player_turn or _busy or _pumps_this_turn == 0 or _ended:
		return
	_player_turn = false
	_hand.visible = false
	_set_view(VIEW_OVERVIEW, BALLOON_AT + Vector3(0, 0.3, 0), 0.8)
	_update()
	_tavo_turn()


## Baja y sube la manija del inflador (y la mano o el Tavo con ella).
func _pump_motion(tavo: bool) -> void:
	var tween := create_tween().set_parallel()
	tween.tween_property(_handle, "position:y", 0.45, PUMP_TIME)
	if tavo:
		tween.tween_property(_tavo_animator, "reach", 1.0, PUMP_TIME)
	else:
		tween.tween_property(_hand, "position", HAND_DOWN, PUMP_TIME)
	await tween.finished
	tween = create_tween().set_parallel()
	tween.tween_property(_handle, "position:y", 0.65, PUMP_TIME)
	if tavo:
		tween.tween_property(_tavo_animator, "reach", 0.3, PUMP_TIME)
	else:
		tween.tween_property(_hand, "position", HAND_UP, PUMP_TIME)
	await tween.finished


## Devuelve true si explotó.
func _grow() -> bool:
	_pumps += 1
	var radius := BASE_RADIUS + _pumps * GROW
	var tween := create_tween()
	tween.tween_property(_balloon, "scale", Vector3.ONE * radius / BASE_RADIUS, 0.15)
	tween.parallel().tween_property(_balloon, "position:y", radius, 0.15)
	set_clock("Infladas: %d" % _pumps)
	return _pumps >= _pop_at


func _pop(amount: int, line: String) -> void:
	_balloon.visible = false
	_player_turn = false
	music_player.stop()
	play_sound(POP_SOUND, POP_VOLUME_DB)
	_update()
	_flash.color = Color(1, 1, 1, 0.9)
	var tween := create_tween()
	tween.tween_property(_flash, "color:a", 0.0, 0.5)
	var start := stage_camera.position
	var shake := create_tween()
	for i: int in 10:
		shake.tween_property(stage_camera, "position", start + Vector3(randf_range(-0.06, 0.06), randf_range(-0.06, 0.06), 0), 0.03)
	shake.tween_property(stage_camera, "position", start, 0.03)
	end_game(amount, line)


## El Tavo sale volando para atrás y cae de espalda.
func _tavo_flies() -> void:
	_tavo.set_physics_process(false)
	_tavo_animator.reach = 1.0
	var start := _tavo.global_position
	var away := (start - BALLOON_AT)
	away.y = 0.0
	var land := start + away.normalized() * 2.2
	var flight := create_tween()
	flight.tween_method(_fly_step.bind(start, land), 0.0, 1.0, 0.7)
	flight.parallel().tween_property(_tavo, "rotation:x", -PI / 2.0, 0.7)
	flight.tween_property(_tavo, "global_position:y", 0.12, 0.05)


func _fly_step(t: float, start: Vector3, land: Vector3) -> void:
	var flat := start.lerp(land, t)
	_tavo.global_position = Vector3(flat.x, 1.4 * 4.0 * t * (1.0 - t), flat.z)


func _set_view(from: Vector3, look: Vector3, duration: float) -> void:
	var target := Transform3D(Basis.looking_at(look - from), from)
	if duration <= 0.0:
		stage_camera.transform = target
		return
	create_tween().tween_property(stage_camera, "transform", target, duration).set_trans(Tween.TRANS_SINE)


func _update() -> void:
	_buttons.visible = _player_turn
	_pass.disabled = _pumps_this_turn == 0
	set_clock("Infladas: %d" % _pumps)


func _build_balloon() -> void:
	var mesh := SphereMesh.new()
	mesh.radius = BASE_RADIUS
	mesh.height = BASE_RADIUS * 2.3
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.85, 0.12, 0.12)
	material.roughness = 0.25
	mesh.material = material
	_balloon = MeshInstance3D.new()
	_balloon.mesh = mesh
	_balloon.position = BALLOON_AT + Vector3(0, BASE_RADIUS, 0)
	stage.add_child(_balloon)


func _build_pump() -> void:
	var pump := Node3D.new()
	pump.position = PUMP_AT
	stage.add_child(pump)
	add_box(pump, Vector3(0, 0.02, 0), Vector3(0.25, 0.04, 0.12), Color(0.15, 0.15, 0.6))
	add_box(pump, Vector3(0, 0.25, 0), Vector3(0.07, 0.45, 0.07), Color(0.2, 0.2, 0.7))
	_handle = Node3D.new()
	_handle.position.y = 0.65
	pump.add_child(_handle)
	add_box(_handle, Vector3.ZERO, Vector3(0.3, 0.04, 0.05), Color(0.1, 0.1, 0.1))
	add_box(_handle, Vector3(0, -0.12, 0), Vector3(0.02, 0.22, 0.02), Color(0.7, 0.7, 0.7))
	add_box(pump, Vector3(-0.25, 0.03, 0), Vector3(0.5, 0.02, 0.02), Color(0.1, 0.1, 0.1))


func _build_buttons(overlay: Control) -> void:
	_buttons = HBoxContainer.new()
	_buttons.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_buttons.offset_top = -150
	_buttons.offset_left = -140
	_buttons.offset_right = 140
	_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	_buttons.add_theme_constant_override("separation", 20)
	overlay.add_child(_buttons)
	_inflate = Button.new()
	_inflate.text = "Inflar (E)"
	_inflate.pressed.connect(_on_inflate)
	_buttons.add_child(_inflate)
	_pass = Button.new()
	_pass.text = "Pasar (Q)"
	_pass.pressed.connect(_on_pass)
	_buttons.add_child(_pass)
