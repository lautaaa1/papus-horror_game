class_name MinijuegoBaile
extends Minijuego
## Baile con el Mauri (como el del boliche del GTA San Andreas): las letras W A S D pasan hacia un círculo
## y hay que tocarlas justo cuando están adentro. El Mauri también baila y suma: gana el que hace más puntos.
## Las letras caen en los golpes reales del tema; a la mitad se pone más rápido.

const AVATAR_SCENE: PackedScene = preload("res://src/entities/avatar/avatar.tscn")
const SONG_PATH: String = "res://assets/audio/music/hollywood_swinging.mp3"
## La versión del boliche usa un pedazo del tema del 264 (tempo fijo, medido del tema).
const SONG_264: String = "res://assets/audio/music/boliche_baile.ogg"
const GOLPE_264: float = 0.4478
const FASE_264: float = 0.235
const BEAT: float = 0.54
const FIRST_BEAT: int = 6
const CALM_NOTES: int = 24
const FAST_BEATS: int = 72
const FAST_EXTRA: float = 0.4
const TRAVEL_CALM: float = 1.8
const TRAVEL_FAST: float = 1.25
const MAURI_HIT: Array[float] = [0.93, 0.85]
const MAURI_PERFECT: float = 0.7
const PERFECT: float = 0.08
const GOOD: float = 0.15
const TRACK_SIZE: Vector2 = Vector2(760, 90)
const HIT_X: float = 90.0
const MOVE_BEATS: float = 1.7
const FADE_TIME: float = 2.0
const AMOUNT_GREAT: int = 15
const AMOUNT_TIE: int = 10
const AMOUNT_BAD: int = 5
const KEYS: Dictionary = {KEY_W: &"W", KEY_A: &"A", KEY_S: &"S", KEY_D: &"D"}
const HIT_LINES: Array[String] = ["¡ESO, BOLUDO!", "Kanye estaría orgulloso.", "¡Así se baila!", "Uh, tenés ritmo, eh."]
const MAURI_MISS_LINES: Array[String] = ["Uh, me trabé, boludo.", "Esa no vale, me picaba la pierna.", "JAJAJA me re perdí."]
const MISS_LINES: Array[String] = ["JAJAJAJA bailás como el Luquitas.", "Down, era la otra.", "JAJAJA ¿qué fue eso?", "Pelotudo, seguí el ritmo."]

## Versión corta (la del boliche): menos letras y para la música del 264 mientras dura.
@export var corto: bool = false

var player_dancer: Node3D
var _mauri: Npc
var _notes: Array[Dictionary] = []
var _time: float = 0.0
var _points: int = 0
var _mauri_points: int = 0
var _fast_at: float = 0.0
var _fast_warned: bool = false
var _combo: int = 0
var _track: Control
var _judge_label: Label
var _music: AudioStreamPlayer
var _beat_list: PackedFloat32Array
var _rigs: Dictionary = {}
var _moves: Dictionary = {}


func _ready() -> void:
	if corto:
		_pause_boliche(true)
		tree_exiting.connect(_pause_boliche.bind(false))
	build_stage(Color(0.06, 0.04, 0.08), Color(0.02, 0.0, 0.04))
	var overlay := build_overlay("A BAILAR CON EL MAURI EN EL 264" if corto else "A BAILAR CON EL MAURI", "Mauri")
	_add_disco_lights()
	if corto:
		_build_boliche()
	_mauri = spawn_friend(&"mauri", Vector3(-0.65, 0, 0), 0.0)
	_mauri.set_physics_process(false)
	_freeze_animator(_mauri)
	_spawn_player()
	_build_track(overlay)
	_build_notes()
	_start_music()
	say("¡Eh! Cuando la letra entra al círculo, la tocás. W, A, S, D. Dale que arranca.")


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo or not KEYS.has(key.keycode) or _ended:
		return
	get_viewport().set_input_as_handled()
	_judge(KEYS[key.keycode])


func _process(delta: float) -> void:
	_advance_time(delta)
	_animate()
	_move_camera()
	if _ended:
		return
	set_clock("Vos %d  —  %d Mauri      Combo x%d" % [_points, _mauri_points, _combo])
	if not _fast_warned and _time >= _fast_at - BEAT * 3.0:
		_fast_warned = true
		_show_judge("¡MÁS RÁPIDO!", Color(1, 0.4, 0.9))
		say("¡Ahora se pone picante, boludo! Agarrate.")
	for note: Dictionary in _notes:
		var label: Label = note.label
		var until: float = note.time - _time
		var travel: float = note.travel
		if label == null and until < travel and not note.done:
			label = _note_label(note.key)
			note.label = label
		if label != null:
			label.position.x = HIT_X + (until / travel) * (TRACK_SIZE.x - HIT_X) - 20.0
			if not note.done and until < -GOOD:
				note.done = true
				label.modulate = Color(1, 0.3, 0.3, 0.5)
				_miss()
			if until < -0.6:
				label.queue_free()
				note.label = null
		if not note.get("mauri", false) and _time >= note.time:
			note.mauri = true
			_mauri_dances(note)
	if _time > _notes.back().time + 1.0:
		_finish()


func _advance_time(delta: float) -> void:
	if _music != null and _music.playing:
		_time = _music.get_playback_position() + AudioServer.get_time_since_last_mix() - AudioServer.get_output_latency()
	else:
		_time += delta


func _judge(pressed: StringName) -> void:
	var best: Dictionary = {}
	var best_gap := INF
	for note: Dictionary in _notes:
		if note.done:
			continue
		var gap := absf(note.time - _time)
		if gap < best_gap:
			best_gap = gap
			best = note
	if best.is_empty() or best_gap > GOOD or best.key != pressed:
		_miss()
		return
	best.done = true
	var perfect := best_gap <= PERFECT
	_points += 2 if perfect else 1
	_combo += 1
	_show_judge("¡PERFECTO!" if perfect else "BIEN", Color(1, 0.85, 0.3) if perfect else Color(0.5, 1, 0.6))
	if best.label != null:
		(best.label as Label).modulate = Color(0.4, 1, 0.5)
	_moves[player_dancer] = {"key": pressed, "start": _time}
	if randf() < 0.25:
		say(HIT_LINES.pick_random())


## El Mauri también juega: casi siempre la pega, pero en la parte rápida se equivoca más.
func _mauri_dances(note: Dictionary) -> void:
	var chance: float = MAURI_HIT[1] if note.time >= _fast_at else MAURI_HIT[0]
	if randf() < chance:
		_mauri_points += 2 if randf() < MAURI_PERFECT else 1
		_moves[_mauri] = {"key": note.key, "start": _time}
	else:
		_moves[_mauri] = {"key": &"miss", "start": _time}
		if randf() < 0.3:
			say(MAURI_MISS_LINES.pick_random())


## Primero una letra cada dos golpes; después una por golpe y a veces otra en el medio.
func _build_notes() -> void:
	var beats := _beats()
	var index := FIRST_BEAT
	var calm := 12 if corto else CALM_NOTES
	var fast := 28 if corto else FAST_BEATS
	for i: int in calm:
		_add_note(beats[index], TRAVEL_CALM)
		index += 2
	_fast_at = beats[index]
	for i: int in fast:
		_add_note(beats[index], TRAVEL_FAST)
		if randf() < FAST_EXTRA and index + 1 < beats.size():
			_add_note((beats[index] + beats[index + 1]) / 2.0, TRAVEL_FAST)
		index += 1


func _add_note(time: float, travel: float) -> void:
	_notes.append({"time": time, "travel": travel, "key": KEYS.values().pick_random(), "done": false, "label": null})


func _miss() -> void:
	_combo = 0
	_show_judge("MAL", Color(1, 0.35, 0.35))
	_moves[player_dancer] = {"key": &"miss", "start": _time}
	if randf() < 0.35:
		say(MISS_LINES.pick_random())


func _finish() -> void:
	if _music != null:
		create_tween().tween_property(_music, "volume_db", -40.0, FADE_TIME)
	if _points > _mauri_points:
		end_game(AMOUNT_GREAT, "¡BOLUDO! Me ganaste. Bailaste como Kanye en el 2007. JAJAJA te banco.")
	elif _points == _mauri_points:
		end_game(AMOUNT_TIE, "Empate, boludo. Somos los reyes del boliche.")
	else:
		end_game(AMOUNT_BAD, "JAJAJAJA te gané, retrasado. Sos peor que el Luquitas. Igual te quiero.")


func _animate() -> void:
	var beat := _beat_position(_time)
	_dance(_mauri, beat)
	if player_dancer != null:
		_dance(player_dancer, beat)


## En qué golpe del tema estamos (con decimales), para que el vaivén vaya al ritmo real.
func _beat_position(time: float) -> float:
	var beats := _beats()
	var index := beats.bsearch(time) - 1
	if index < 0:
		return maxf(time, 0.0) / BEAT
	if index >= beats.size() - 1:
		return index + (time - beats[index]) / BEAT
	return index + (time - beats[index]) / (beats[index + 1] - beats[index])


## El vaivén de boliche (rodillas al golpe, cadera de lado a lado, brazos) y encima el paso de la última letra.
func _dance(dancer: Node3D, beat: float) -> void:
	var animator: NpcAnimator = _rigs.get(dancer)
	if animator == null:
		return
	var bounce := (1.0 - cos(beat * TAU)) / 2.0
	var hip := sin(beat * PI)
	var pose := {
		NpcAnimator.SPINE: _rz(5.0 * hip),
		NpcAnimator.CHEST: _rz(-4.0 * hip) * _rx(4.0 * bounce),
		NpcAnimator.NECK: _rx(8.0 * bounce),
		NpcAnimator.HEAD: Quaternion(Vector3.UP, deg_to_rad(8.0 * hip)),
		NpcAnimator.LEFT_UPPER_ARM: _rx(-25.0 - 25.0 * maxf(hip, 0.0)) * _rz(15.0),
		NpcAnimator.RIGHT_UPPER_ARM: _rx(-25.0 - 25.0 * maxf(-hip, 0.0)) * _rz(-15.0),
		NpcAnimator.LEFT_UPPER_LEG: _rx(-8.0 * bounce) * _rz(3.0),
		NpcAnimator.RIGHT_UPPER_LEG: _rx(-8.0 * bounce) * _rz(-3.0),
		NpcAnimator.LEFT_LOWER_LEG: _rx(16.0 * bounce),
		NpcAnimator.RIGHT_LOWER_LEG: _rx(16.0 * bounce),
	}
	var height := -0.03 * bounce
	var move: Dictionary = _moves.get(dancer, {})
	if not move.is_empty():
		var t: float = (_time - move.start) / (MOVE_BEATS * BEAT)
		if t >= 1.0:
			_moves.erase(dancer)
		else:
			var amount := minf(t * 6.0, 1.0) * minf((1.0 - t) * 4.0, 1.0)
			var target := _move_pose(move.key, t)
			for bone: StringName in target:
				if bone == &"height":
					continue
				pose[bone] = (pose.get(bone, Quaternion.IDENTITY) as Quaternion).slerp(target[bone], amount)
			height = lerpf(height, target.get(&"height", height) as float, amount)
	for bone: StringName in pose:
		animator._rotate(bone, pose[bone])
	dancer.position.y = height


## Pasos como los del boliche del San Andreas. A va hacia la izquierda de la pantalla (la derecha del modelo).
func _move_pose(key: StringName, t: float) -> Dictionary:
	var wave := sin(t * TAU * 2.0)
	match key:
		&"W":
			var point := -150.0 + 25.0 * wave
			return {
				NpcAnimator.RIGHT_UPPER_ARM: _rz(point) * _rx(-15.0),
				NpcAnimator.LEFT_UPPER_ARM: _rz(35.0) * _rx(15.0),
				NpcAnimator.SPINE: _rz(-9.0),
				NpcAnimator.CHEST: _rz(-5.0),
				NpcAnimator.HEAD: _rx(-14.0) * Quaternion(Vector3.UP, deg_to_rad(-20.0)),
				NpcAnimator.LEFT_UPPER_LEG: _rz(10.0),
				NpcAnimator.RIGHT_UPPER_LEG: _rz(-2.0),
				NpcAnimator.LEFT_LOWER_LEG: _rx(10.0),
			}
		&"A", &"D":
			var side := -1.0 if key == &"A" else 1.0
			var roll := 25.0 * wave
			return {
				NpcAnimator.LEFT_UPPER_ARM: _rx(-70.0 + roll) * _rz(side * 35.0),
				NpcAnimator.RIGHT_UPPER_ARM: _rx(-70.0 - roll) * _rz(side * 35.0),
				NpcAnimator.SPINE: _rz(side * 11.0),
				NpcAnimator.CHEST: _rz(side * 6.0),
				NpcAnimator.HEAD: Quaternion(Vector3.UP, deg_to_rad(side * 30.0)),
				NpcAnimator.LEFT_UPPER_LEG: _rz(22.0 if side > 0.0 else 4.0),
				NpcAnimator.RIGHT_UPPER_LEG: _rz(-22.0 if side < 0.0 else -4.0),
				NpcAnimator.LEFT_LOWER_LEG: _rx(12.0 if side < 0.0 else 0.0),
				NpcAnimator.RIGHT_LOWER_LEG: _rx(12.0 if side > 0.0 else 0.0),
			}
		&"S":
			var pump := 25.0 * wave
			return {
				NpcAnimator.LEFT_UPPER_ARM: _rx(-55.0 + pump) * _rz(10.0),
				NpcAnimator.RIGHT_UPPER_ARM: _rx(-55.0 + pump) * _rz(-10.0),
				NpcAnimator.SPINE: _rx(22.0),
				NpcAnimator.NECK: _rx(10.0 + 10.0 * wave),
				NpcAnimator.LEFT_UPPER_LEG: _rx(-45.0) * _rz(10.0),
				NpcAnimator.RIGHT_UPPER_LEG: _rx(-45.0) * _rz(-10.0),
				NpcAnimator.LEFT_LOWER_LEG: _rx(75.0),
				NpcAnimator.RIGHT_LOWER_LEG: _rx(75.0),
				&"height": -0.17,
			}
		&"miss":
			return {
				NpcAnimator.SPINE: _rz(22.0) * _rx(-12.0),
				NpcAnimator.LEFT_UPPER_ARM: _rz(70.0),
				NpcAnimator.RIGHT_UPPER_ARM: _rz(-20.0),
				NpcAnimator.LEFT_UPPER_LEG: _rz(14.0),
				NpcAnimator.HEAD: _rz(-15.0),
			}
	return {}


func _rz(degrees: float) -> Quaternion:
	return Quaternion(Vector3.BACK, deg_to_rad(degrees))


func _rx(degrees: float) -> Quaternion:
	return Quaternion(Vector3.RIGHT, deg_to_rad(degrees))


## La cámara gira despacio alrededor de los dos, como en el boliche del San Andreas.
func _move_camera() -> void:
	var orbit := maxf(_time, 0.0) * 0.18
	stage_camera.position = Vector3(sin(orbit) * 1.4, 1.3 + 0.12 * sin(orbit * 1.7), 2.9 + 0.3 * cos(orbit))
	stage_camera.look_at(Vector3(0, 0.95, 0))


func _start_music() -> void:
	var path := SONG_264 if corto else SONG_PATH
	if not ResourceLoader.exists(path):
		push_warning("MinijuegoBaile: falta la canción en %s" % path)
		return
	_music = AudioStreamPlayer.new()
	_music.stream = load(path)
	add_child(_music)
	_music.volume_db = -4.0
	_music.play()


func _spawn_player() -> void:
	player_dancer = AVATAR_SCENE.instantiate() as Node3D
	stage.add_child(player_dancer)
	player_dancer.position = Vector3(0.65, 0, 0)
	if player_avatar != null and player_dancer.has_method("apply"):
		player_dancer.call("apply", player_avatar)
	_freeze_animator(player_dancer)


## El animador de siempre queda quieto (no pisa el baile), pero usamos su forma de rotar huesos.
func _freeze_animator(dancer: Node3D) -> void:
	var animator := dancer.get_node_or_null("Animador") as NpcAnimator
	if animator == null:
		return
	animator.process_mode = Node.PROCESS_MODE_DISABLED
	_rigs[dancer] = animator


func _show_judge(text: String, color: Color) -> void:
	_judge_label.text = text
	_judge_label.modulate = color
	_judge_label.scale = Vector2.ONE * 1.3
	var tween := create_tween()
	tween.tween_property(_judge_label, "scale", Vector2.ONE, 0.15)
	tween.tween_interval(0.35)
	tween.tween_property(_judge_label, "modulate:a", 0.0, 0.25)


func _build_track(overlay: Control) -> void:
	_track = Panel.new()
	_track.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_track.offset_left = -TRACK_SIZE.x / 2.0
	_track.offset_right = TRACK_SIZE.x / 2.0
	_track.offset_top = -110 - TRACK_SIZE.y
	_track.offset_bottom = -110
	_track.clip_contents = true
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.6)
	style.set_corner_radius_all(8)
	_track.add_theme_stylebox_override("panel", style)
	overlay.add_child(_track)
	var circle := Panel.new()
	var circle_style := StyleBoxFlat.new()
	circle_style.bg_color = Color(1, 1, 1, 0.08)
	circle_style.set_border_width_all(4)
	circle_style.border_color = Color(1, 0.8, 0.35)
	circle_style.set_corner_radius_all(40)
	circle.add_theme_stylebox_override("panel", circle_style)
	circle.position = Vector2(HIT_X - 40, TRACK_SIZE.y / 2.0 - 40)
	circle.size = Vector2(80, 80)
	_track.add_child(circle)
	_judge_label = Label.new()
	_judge_label.add_theme_font_size_override("font_size", 34)
	_judge_label.add_theme_constant_override("outline_size", 8)
	_judge_label.modulate.a = 0.0
	_judge_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_judge_label.offset_left = -TRACK_SIZE.x / 2.0 + HIT_X - 60
	_judge_label.offset_top = -110 - TRACK_SIZE.y - 50
	overlay.add_child(_judge_label)


func _note_label(key: StringName) -> Label:
	var label := Label.new()
	label.text = String(key)
	label.add_theme_font_size_override("font_size", 44)
	label.add_theme_constant_override("outline_size", 8)
	label.position = Vector2(TRACK_SIZE.x, TRACK_SIZE.y / 2.0 - 30)
	_track.add_child(label)
	return label


func _add_disco_lights() -> void:
	for i: int in 3:
		var light := OmniLight3D.new()
		light.light_color = [Color(1, 0.2, 0.6), Color(0.2, 0.6, 1), Color(0.6, 1, 0.3)][i]
		light.light_energy = 2.5
		light.omni_range = 5.0
		light.position = Vector3(-1.5 + i * 1.5, 2.5, 1.0)
		stage.add_child(light)
		var tween := create_tween().set_loops()
		tween.tween_property(light, "light_energy", 0.4, BEAT * (i + 1) / 2.0)
		tween.tween_property(light, "light_energy", 2.5, BEAT * (i + 1) / 2.0)


func _pause_boliche(paused: bool) -> void:
	for player: Node in get_tree().get_nodes_in_group(&"musica_boliche"):
		(player as AudioStreamPlayer3D).stream_paused = paused


## Golpes del tema: los medidos de Hollywood Swinging, o los del pedazo del 264 (tempo fijo).
func _beats() -> PackedFloat32Array:
	if not corto:
		return GolpesHollywood.BEATS
	if _beat_list.is_empty():
		for n: int in 120:
			_beat_list.append(FASE_264 + n * GOLPE_264)
	return _beat_list


## El 264 alrededor: gente bailando en ronda, luces rojas y verdes y el cartel.
func _build_boliche() -> void:
	var gente := Multitud.new()
	gente.cantidad = 42
	gente.area = Vector2(13, 13)
	gente.huecos = [Vector4(0, 0, 0, 2.3), Vector4(0, 0, 3.5, 3.4), Vector4(1.8, 0, 2.4, 1.8), Vector4(-1.8, 0, 2.4, 1.8)] as Array[Vector4]
	gente.mirar_a = Vector3(0, 0, 0.01)
	gente.golpe = GOLPE_264
	gente.semilla = 2640
	stage.add_child(gente)
	for i: int in 4:
		var light := OmniLight3D.new()
		light.light_color = [Color(1, 0.1, 0.15), Color(0.2, 1, 0.35), Color(0.9, 0.2, 1), Color(1, 0.55, 0.2)][i]
		light.light_energy = 2.0
		light.omni_range = 9.0
		light.position = Vector3(cos(i * TAU / 4.0) * 4.0, 3.2, sin(i * TAU / 4.0) * 4.0)
		stage.add_child(light)
	var cartel := Label3D.new()
	cartel.text = "264"
	cartel.font_size = 160
	cartel.pixel_size = 0.01
	cartel.modulate = Color(0.95, 0.95, 0.92)
	cartel.position = Vector3(0, 3.2, -6.2)
	stage.add_child(cartel)
