class_name MinijuegoCronometro
extends Minijuego
## Cronómetro con Tomi: una mesa con un botón para cada uno y un reloj que corre arriba.
## Hay que apretar el botón (Espacio o click) lo más cerca del número objetivo. 3 rondas.

const SONG: AudioStream = preload("res://assets/audio/music/tomas_cronometro_song.mp3")
const BUTTON_SOUND: AudioStream = preload("res://assets/audio/sfx/minijuegos/boton_cronometro.ogg")
const ROUNDS: int = 3
const MIN_TARGET: float = 3.0
const MAX_TARGET: float = 9.0
const TOMI_ERROR: float = 0.3
const MAX_TIME: float = 12.0
const NEXT_WAIT: float = 2.5
const AMOUNT_WIN: int = 15
const AMOUNT_LOSE: int = 8
const TABLE_HEIGHT: float = 0.75
const HAND_UP: Vector3 = Vector3(0.12, -0.32, -0.42)
const HAND_DOWN: Vector3 = Vector3(0.05, -0.52, -0.52)
const PRESS_TIME: float = 0.08
const TOMI_ARM_REST: float = 75.0
const TOMI_ARM_PRESS: float = 98.0
## En la última ronda el reloj se ve solo hasta acá; después hay que adivinar.
const BLIND_AFTER: float = 2.0

var _round: int = 0
var _wins_player: int = 0
var _wins_tomi: int = 0
var _target: float = 0.0
var _time: float = 0.0
var _tomi_time: float = 0.0
var _running: bool = false
var _player_pressed: bool = false
var _tomi_pressed: bool = false
var _player_time: float = 0.0

var _clock: Label3D
var _hand: Node3D
var _tomi: Npc
var _tomi_animator: NpcAnimator
var _player_button: MeshInstance3D
var _tomi_button: MeshInstance3D


func _ready() -> void:
	build_stage(Color(0.2, 0.2, 0.22), Color(0.03, 0.03, 0.05))
	build_overlay("CRONÓMETRO CON TOMI", "Tomi")
	play_music(SONG)
	add_box(stage, Vector3(0, TABLE_HEIGHT / 2.0, 0), Vector3(1.2, TABLE_HEIGHT, 0.9), Color(0.4, 0.28, 0.18))
	_player_button = _button(Vector3(0.0, TABLE_HEIGHT, 0.25), Color(0.85, 0.1, 0.1))
	_tomi_button = _button(Vector3(0.0, TABLE_HEIGHT, -0.25), Color(0.1, 0.3, 0.85))
	add_box(stage, Vector3(0, TABLE_HEIGHT + 0.06, 0), Vector3(0.36, 0.12, 0.04), Color(0.05, 0.05, 0.06)).rotation.x = deg_to_rad(-30)
	_clock = Label3D.new()
	_clock.position = Vector3(0, TABLE_HEIGHT + 0.065, 0.025)
	_clock.rotation.x = deg_to_rad(-30)
	_clock.font_size = 64
	_clock.outline_size = 0
	_clock.modulate = Color(0.4, 1, 0.5)
	_clock.pixel_size = 0.0011
	stage.add_child(_clock)
	_tomi = spawn_friend(&"tomi", Vector3(0, -0.45, -0.75), 0.0)
	_tomi.set_physics_process(false)
	_tomi_animator = _tomi.get_node("Animador") as NpcAnimator
	_tomi_animator.sitting = true
	_tomi_animator.sit_arm_angle = TOMI_ARM_REST
	stage_camera.position = Vector3(0, 1.3, 0.85)
	stage_camera.rotation.x = deg_to_rad(-28)
	_hand = add_player_hand(HAND_UP)
	say("...Bueno. Apretá tu botón cuando el reloj llegue al número. El que queda más cerca gana. Tres rondas. (Espacio o click)")
	await get_tree().create_timer(2.5).timeout
	_next_round()


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	var click := event as InputEventMouseButton
	if (key != null and key.pressed and not key.echo and key.keycode == KEY_SPACE) or (click != null and click.pressed and click.button_index == MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		_on_player_press()


func _process(delta: float) -> void:
	if not _running:
		return
	_time += delta
	var shown := "??.??" if _round == ROUNDS and _time > BLIND_AFTER else "%.2f" % _time
	_clock.text = "%s\nFrenalo en %.2f" % [shown, _target]
	if not _tomi_pressed and _time >= _tomi_time:
		_tomi_pressed = true
		_press_tomi()
	if _time >= MAX_TIME and not _player_pressed:
		_on_player_press()
	if _player_pressed and _tomi_pressed:
		_end_round()


func _next_round() -> void:
	_round += 1
	set_clock("Ronda %d/%d" % [_round, ROUNDS])
	if _round == ROUNDS:
		say("...Última. Esta no vas a ver el reloj. Adiviná.")
	_target = snappedf(randf_range(MIN_TARGET, MAX_TARGET), 0.01)
	_tomi_time = _target + randf_range(-TOMI_ERROR, TOMI_ERROR)
	_time = 0.0
	_player_pressed = false
	_tomi_pressed = false
	_running = true


func _on_player_press() -> void:
	if not _running or _player_pressed:
		return
	_player_pressed = true
	_player_time = _time
	play_sound(BUTTON_SOUND)
	var tween := create_tween()
	tween.tween_property(_hand, "position", HAND_DOWN, PRESS_TIME)
	tween.tween_callback(_light.bind(_player_button))
	tween.tween_property(_hand, "position", HAND_UP, 0.2)


func _press_tomi() -> void:
	var tween := create_tween()
	tween.tween_property(_tomi_animator, "sit_arm_angle", TOMI_ARM_PRESS, PRESS_TIME)
	tween.tween_callback(_light.bind(_tomi_button))
	tween.tween_property(_tomi_animator, "sit_arm_angle", TOMI_ARM_REST, 0.25)


func _end_round() -> void:
	_running = false
	var mine := absf(_player_time - _target)
	var his := absf(_tomi_time - _target)
	if mine <= his:
		_wins_player += 1
		say(["...Bien.", "Uh. Me ganaste.", "...Estás practicando, vos."].pick_random() + "  (Vos %.2f — Tomi %.2f)" % [_player_time, _tomi_time])
	else:
		_wins_tomi += 1
		say(["...Gané.", "Uh. Casi.", "...Es que manejo, tengo reflejos."].pick_random() + "  (Vos %.2f — Tomi %.2f)" % [_player_time, _tomi_time])
	await get_tree().create_timer(NEXT_WAIT).timeout
	if _round < ROUNDS:
		_next_round()
	elif _wins_player > _wins_tomi:
		end_game(AMOUNT_WIN, "...Ganaste. No le digas a la Celia que perdí.")
	else:
		end_game(AMOUNT_LOSE, "...Gané yo. Otro día revancha, si querés.")


func _button(at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.07
	mesh.bottom_radius = 0.08
	mesh.height = 0.05
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material = material
	var button := MeshInstance3D.new()
	button.mesh = mesh
	button.position = at + Vector3(0, 0.025, 0)
	stage.add_child(button)
	return button


func _light(button: MeshInstance3D) -> void:
	var material := (button.mesh as CylinderMesh).material as StandardMaterial3D
	material.emission_enabled = true
	material.emission = material.albedo_color
	material.emission_energy_multiplier = 2.0
	var tween := create_tween()
	tween.tween_interval(0.4)
	tween.tween_callback(func() -> void: material.emission_enabled = false)
