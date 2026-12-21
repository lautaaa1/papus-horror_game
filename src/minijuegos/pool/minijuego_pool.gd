class_name MinijuegoPool
extends Minijuego
## Pool con el Supra, con lisas y rayadas. Cada turno es una cinemática: el que tira camina hasta la blanca.
## El Supra se apoya y tira solo. En tu turno la cámara pasa atrás del taco: apuntás con el mouse (o A/D),
## mantenés click para cargar y soltás. Después la cámara vuelve a la mesa para ver cómo ruedan las bolas.

const AVATAR_SCENE: PackedScene = preload("res://src/entities/avatar/avatar.tscn")
const SONG: AudioStream = preload("res://assets/audio/music/pool_song_supra.mp3")
const BREAK_SOUND: AudioStream = preload("res://assets/audio/sfx/pool/romper_mesa.ogg")
const SHOT_SOUND: AudioStream = preload("res://assets/audio/sfx/pool/tiro.ogg")
const SONG_VOLUME_DB: float = -8.0
const BREAK_VOLUME_DB: float = 6.0
const SHOT_VOLUME_DB: float = 0.0
const TABLE: Vector2 = Vector2(2.0, 1.0)
const TABLE_TOP: float = 0.8
const BALL_R: float = 0.035
const POCKET_R: float = 0.075
const FRICTION: float = 0.9
const CUSHION: float = 0.8
const RESTITUTION: float = 0.95
const MAX_SPEED: float = 3.8
const STOP_SPEED: float = 0.02
const SUBSTEPS: int = 4
const CHARGE_SPEED: float = 0.8
const AIM_SPEED: float = 1.4
const MOUSE_AIM: float = 0.004
const STRIKE_TIME: float = 0.12
const WALK_SPEED: float = 1.3
const WALK_RING: Vector2 = Vector2(1.45, 0.95)
const STICK_LENGTH: float = 1.45
const LEAN: float = 35.0
const SUPRA_THINK: float = 1.3
const SUPRA_ERROR_DEG: float = 3.5
const HEAD_SPOT: Vector2 = Vector2(-0.5, 0.0)
const FOOT_SPOT: Vector2 = Vector2(0.5, 0.0)
const WATCH_POS: Vector3 = Vector3(0, 2.4, 1.75)
const WATCH_LOOK: Vector3 = Vector3(0, 0.8, 0)
const AMOUNT_WIN: int = 15
const AMOUNT_LOSE: int = 8
const BALL_COLORS: Array[Color] = [
	Color(0.95, 0.8, 0.1), Color(0.1, 0.25, 0.8), Color(0.85, 0.1, 0.1), Color(0.45, 0.12, 0.6),
	Color(0.95, 0.45, 0.1), Color(0.1, 0.5, 0.2), Color(0.5, 0.1, 0.1),
]
const GROUP_NAMES: Array[String] = ["LISAS", "RAYADAS"]

enum Group { SOLID, STRIPE, EIGHT }

var _balls: Array[Dictionary] = []
var _pockets: Array[Vector2] = []
var _turn: int = 0
var _groups: Array[int] = [-1, -1]
var _aim: float = 0.0
var _power: float = 0.0
var _aiming: bool = false
var _charging: bool = false
var _moving: bool = false
var _shot_pocketed: Array[Dictionary] = []
var _shot_scratch: bool = false
var _broken: bool = false
var _music: AudioStreamPlayer
var _hit_sound: AudioStreamPlayer

var _cue_stick: Node3D
var _aim_line: MeshInstance3D
var _supra: Npc
var _player_body: Node3D
var _player_walk: CharacterBody3D
var _power_bar: ProgressBar
var _cam_pos: Vector3 = WATCH_POS
var _cam_look: Vector3 = WATCH_LOOK
var _follow: Node3D


func _ready() -> void:
	build_stage(Color(0.15, 0.1, 0.08), Color(0.03, 0.03, 0.05))
	var overlay := build_overlay("POOL CON EL SUPRA", "Supra")
	_build_table()
	_rack()
	_supra = spawn_friend(&"supra", Vector3(0.5, 0, -WALK_RING.y), 0.0)
	_supra.set_physics_process(false)
	_spawn_player()
	_build_cue()
	_build_audio()
	_power_bar = ProgressBar.new()
	_power_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_power_bar.offset_left = -150
	_power_bar.offset_right = 150
	_power_bar.offset_top = -130
	_power_bar.offset_bottom = -106
	_power_bar.max_value = 1.0
	_power_bar.show_percentage = false
	_power_bar.visible = false
	overlay.add_child(_power_bar)
	say("Dale, papu. Rompés vos. Lo primero que metas son tus bolas, lisas o rayadas :v")
	await get_tree().create_timer(1.5).timeout
	_play_turn()


func _unhandled_input(event: InputEvent) -> void:
	if not _aiming or _ended:
		return
	var motion := event as InputEventMouseMotion
	if motion != null and not _charging:
		_aim -= motion.relative.x * MOUSE_AIM
	var click := event as InputEventMouseButton
	if click != null and click.button_index == MOUSE_BUTTON_LEFT:
		if click.pressed:
			_charging = true
			_power = 0.0
		elif _charging:
			_charging = false
			_player_shoots()


func _process(delta: float) -> void:
	if _moving:
		for i: int in SUBSTEPS:
			_step(delta / SUBSTEPS)
		_sync_balls()
		if _all_stopped():
			_moving = false
			_after_shot()
	if _aiming:
		if not _charging:
			if Input.is_key_pressed(KEY_A):
				_aim += AIM_SPEED * delta
			if Input.is_key_pressed(KEY_D):
				_aim -= AIM_SPEED * delta
		else:
			_power = minf(_power + CHARGE_SPEED * delta, 1.0)
		_power_bar.value = _power
		_place_cue(_aim, _power)
		var cue := _ball3d(_cue_ball().pos)
		var forward := _dir3(_aim)
		_cam_pos = cue - forward * 0.85 + Vector3.UP * 0.42
		_cam_look = cue + forward * 0.7
	elif _follow != null:
		var at := _follow.position
		var outward := Vector3(at.x, 0, at.z).normalized()
		var goal := at + outward * 1.3 + Vector3.UP * 1.5
		_cam_pos = _cam_pos.lerp(goal, 1.0 - exp(-3.0 * delta))
		_cam_look = _cam_look.lerp(at.lerp(WATCH_LOOK, 0.4) + Vector3.UP * 0.6, 1.0 - exp(-4.0 * delta))
	stage_camera.position = _cam_pos
	stage_camera.look_at(_cam_look)
	set_clock(_score_text())


## Un turno entero: el otro se corre, el que tira camina hasta la blanca y tira.
func _play_turn() -> void:
	var supra_turn := _turn == 1
	var shooter: Node3D = _supra if supra_turn else _player_body
	var other: Node3D = _player_body if supra_turn else _supra
	var angle := _supra_angle() if supra_turn else _default_aim()
	var spot := _shooter_spot(angle)
	_walk(other, _proxy(other), _ring_path(Vector2(other.position.x, other.position.z), _ring_point(_ring_s(spot) + _ring_length() / 2.0)))
	shooter.visible = true
	_follow = shooter
	await _walk(shooter, _proxy(shooter), _ring_path(Vector2(shooter.position.x, shooter.position.z), spot))
	_face(shooter, angle)
	_follow = null
	if supra_turn:
		await _supra_shoots(angle)
	else:
		_aim = angle
		_cue_stick.visible = true
		_place_cue(_aim, 0.0)
		_cam_to(_ball3d(_cue_ball().pos) - _dir3(_aim) * 0.85 + Vector3.UP * 0.42, _ball3d(_cue_ball().pos) + _dir3(_aim) * 0.7, 0.7)
		await get_tree().create_timer(0.7).timeout
		_player_body.visible = false
		_aim_line.visible = true
		_power_bar.visible = true
		_power = 0.0
		_aiming = true
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _supra_shoots(angle: float) -> void:
	_set_lean(_supra, 1.0)
	_cue_stick.visible = true
	_place_cue(angle, 0.0)
	var cue := _ball3d(_cue_ball().pos)
	var side := Vector3(-sin(angle), 0, cos(angle))
	_cam_to(cue + side * 0.9 - _dir3(angle) * 0.35 + Vector3.UP * 0.35, cue.lerp(_supra.position + Vector3.UP * 0.9, 0.5), 0.6)
	say(["A ver... :v", "Esta la meto, papu :v", "Mirá y aprendé, culia :v", "Calculando el ángulo, como en Análisis :v"].pick_random())
	await get_tree().create_timer(SUPRA_THINK).timeout
	var power := randf_range(0.45, 0.85)
	var pull := create_tween()
	pull.tween_method(func(p: float) -> void: _place_cue(angle, p), 0.0, power, 0.8)
	await pull.finished
	await _strike(angle, power)


func _player_shoots() -> void:
	_aiming = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_aim_line.visible = false
	_power_bar.visible = false
	var spot := _shooter_spot(_aim)
	_player_body.position = Vector3(spot.x, 0, spot.y)
	_face(_player_body, _aim)
	_set_lean(_player_body, 1.0)
	await _strike(_aim, _power)


func _strike(angle: float, power: float) -> void:
	var tween := create_tween()
	tween.tween_method(func(p: float) -> void: _place_cue(angle, p), power, -0.05, STRIKE_TIME)
	await tween.finished
	_player_body.visible = true
	_shot_pocketed.clear()
	_shot_scratch = false
	_cue_ball().vel = Vector2.from_angle(angle) * MAX_SPEED * maxf(power, 0.08)
	_hit_sound.stream = SHOT_SOUND if _broken else BREAK_SOUND
	_hit_sound.volume_db = SHOT_VOLUME_DB if _broken else BREAK_VOLUME_DB
	_hit_sound.play()
	_broken = true
	_moving = true
	_cam_to(WATCH_POS, WATCH_LOOK, 0.5)


func _after_shot() -> void:
	_cue_stick.visible = false
	_set_lean(_supra, 0.0)
	_set_lean(_player_body, 0.0)
	var me := _turn
	var eight := _shot_pocketed.any(func(b: Dictionary) -> bool: return b.group == Group.EIGHT)
	if eight:
		var cleared := _groups[me] != -1 and _left(_groups[me]) == 0
		_finish(me if cleared and not _shot_scratch else 1 - me)
		return
	if _shot_scratch:
		_respawn_cue()
	if _groups[me] == -1 and not _shot_pocketed.is_empty():
		_groups[me] = _shot_pocketed[0].group
		_groups[1 - me] = 1 - _groups[me]
		say("Vos vas con las %s, papu :v" % GROUP_NAMES[_groups[0]].to_lower())
	var scored := _shot_pocketed.any(func(b: Dictionary) -> bool: return b.group == _groups[me])
	if scored and not _shot_scratch:
		if me == 0:
			say(["Uh, suerte de principiante, culia :v", "Bueno, bueno, una más y nada más :v"].pick_random())
		else:
			say("Fácil, papu :v")
	else:
		if _shot_scratch:
			say("¡Metiste la blanca, down! :v" if me == 0 else "Se me fue la blanca... fue el taco, culia :v")
		elif me == 1:
			say(["Uh, la erré :v", "Se me resbaló el taco :v", "Estaba pensando en el parcial :v"].pick_random())
		_turn = 1 - me
	await get_tree().create_timer(0.8).timeout
	_play_turn()


func _finish(winner: int) -> void:
	_cue_stick.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	create_tween().tween_property(_music, "volume_db", -40.0, 2.0)
	if winner == 0:
		end_game(AMOUNT_WIN, "Me ganaste, papu. Banco una banda. Revancha cuando apruebe :v")
	else:
		end_game(AMOUNT_LOSE, "Te gané, down. Mucho Counter, poca puntería :v")


func _score_text() -> String:
	if _groups[0] == -1:
		return "Mesa abierta"
	return "Vos: %s (%d)   —   Supra: %s (%d)" % [GROUP_NAMES[_groups[0]], _left(_groups[0]), GROUP_NAMES[_groups[1]], _left(_groups[1])]


func _left(group: int) -> int:
	return _balls.filter(func(b: Dictionary) -> bool: return b.alive and b.group == group).size()


## Qué bolas le sirven al que tira: las suyas, la negra si ya terminó, o cualquiera si la mesa está abierta.
func _targets(who: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for ball: Dictionary in _balls:
		if not ball.alive or ball.cue:
			continue
		var group: int = ball.group
		if _groups[who] == -1:
			if group != Group.EIGHT:
				result.append(ball)
		elif _left(_groups[who]) == 0:
			if group == Group.EIGHT:
				result.append(ball)
		elif group == _groups[who]:
			result.append(ball)
	return result


func _default_aim() -> float:
	var cue: Vector2 = _cue_ball().pos
	var nearest := INF
	var angle := 0.0
	for ball: Dictionary in _targets(0):
		var distance := cue.distance_to(ball.pos)
		if distance < nearest:
			nearest = distance
			angle = (ball.pos - cue).angle()
	return angle


func _supra_angle() -> float:
	var cue: Vector2 = _cue_ball().pos
	var targets := _targets(1)
	if targets.is_empty():
		return randf() * TAU
	var best_angle: float = (targets[0].pos - cue).angle()
	var best_cost := INF
	for ball: Dictionary in targets:
		for pocket: Vector2 in _pockets:
			var to_pocket: Vector2 = (pocket - ball.pos).normalized()
			var ghost: Vector2 = ball.pos - to_pocket * BALL_R * 2.0
			var shot: Vector2 = ghost - cue
			var cut := absf(shot.normalized().angle_to(to_pocket))
			var cost: float = cut * 2.0 + shot.length() + (ball.pos as Vector2).distance_to(pocket)
			if cut < 1.2 and cost < best_cost:
				best_cost = cost
				best_angle = shot.angle()
	return best_angle + deg_to_rad(randf_range(-SUPRA_ERROR_DEG, SUPRA_ERROR_DEG))


func _step(dt: float) -> void:
	for ball: Dictionary in _balls:
		if not ball.alive:
			continue
		var velocity: Vector2 = ball.vel
		ball.pos += velocity * dt
		var speed := velocity.length()
		if speed > 0.0:
			ball.vel = velocity * maxf(speed - FRICTION * dt, 0.0) / speed
			var axis := Vector3.UP.cross(Vector3(velocity.x, 0, velocity.y)).normalized()
			var node := ball.node as Node3D
			node.basis = Basis(axis, speed * dt / BALL_R) * node.basis
		var half := TABLE / 2.0 - Vector2(BALL_R, BALL_R)
		if absf(ball.pos.x) > half.x:
			ball.pos.x = signf(ball.pos.x) * half.x
			ball.vel.x = -ball.vel.x * CUSHION
		if absf(ball.pos.y) > half.y:
			ball.pos.y = signf(ball.pos.y) * half.y
			ball.vel.y = -ball.vel.y * CUSHION
		for pocket: Vector2 in _pockets:
			if ball.pos.distance_to(pocket) < POCKET_R:
				_pocket(ball)
				break
	for i: int in _balls.size():
		for j: int in range(i + 1, _balls.size()):
			_collide(_balls[i], _balls[j])


func _collide(a: Dictionary, b: Dictionary) -> void:
	if not a.alive or not b.alive:
		return
	var delta: Vector2 = b.pos - a.pos
	var distance := delta.length()
	if distance >= BALL_R * 2.0 or distance == 0.0:
		return
	var normal := delta / distance
	var overlap := BALL_R * 2.0 - distance
	a.pos -= normal * overlap / 2.0
	b.pos += normal * overlap / 2.0
	var relative: float = (a.vel - b.vel).dot(normal)
	if relative > 0.0:
		a.vel -= normal * relative * RESTITUTION
		b.vel += normal * relative * RESTITUTION


func _pocket(ball: Dictionary) -> void:
	ball.alive = false
	ball.vel = Vector2.ZERO
	(ball.node as Node3D).visible = false
	if ball.cue:
		_shot_scratch = true
	else:
		_shot_pocketed.append(ball)


func _respawn_cue() -> void:
	var cue := _cue_ball()
	var spot := HEAD_SPOT
	while _balls.any(func(b: Dictionary) -> bool: return b.alive and not b.cue and (b.pos as Vector2).distance_to(spot) < BALL_R * 2.2):
		spot.y += BALL_R * 2.5
	cue.alive = true
	cue.pos = spot
	cue.vel = Vector2.ZERO
	(cue.node as Node3D).visible = true
	_sync_balls()


func _all_stopped() -> bool:
	for ball: Dictionary in _balls:
		if ball.alive and (ball.vel as Vector2).length() > STOP_SPEED:
			return false
	for ball: Dictionary in _balls:
		ball.vel = Vector2.ZERO
	return true


func _sync_balls() -> void:
	for ball: Dictionary in _balls:
		(ball.node as Node3D).position = _ball3d(ball.pos)


func _cue_ball() -> Dictionary:
	return _balls[0]


func _ball3d(at: Vector2) -> Vector3:
	return Vector3(at.x, TABLE_TOP + BALL_R, at.y)


func _dir3(angle: float) -> Vector3:
	return Vector3(cos(angle), 0, sin(angle))


## Dónde se para el que tira: atrás de la blanca, en la vuelta alrededor de la mesa, un poco de costado.
func _shooter_spot(angle: float) -> Vector2:
	var cue: Vector2 = _cue_ball().pos
	var back := -Vector2.from_angle(angle)
	var t := INF
	if absf(back.x) > 0.001:
		t = minf(t, (WALK_RING.x * signf(back.x) - cue.x) / back.x)
	if absf(back.y) > 0.001:
		t = minf(t, (WALK_RING.y * signf(back.y) - cue.y) / back.y)
	return cue + back * t + Vector2(-back.y, back.x) * 0.15


func _face(body: Node3D, angle: float) -> void:
	body.rotation.y = atan2(cos(angle), sin(angle))


## Camina por la vuelta de la mesa (sin atravesarla) pasando por las esquinas que hagan falta.
func _walk(body: Node3D, proxy: CharacterBody3D, points: Array[Vector2]) -> void:
	for point: Vector2 in points:
		var target := Vector3(point.x, 0, point.y)
		var distance := body.position.distance_to(target)
		if distance < 0.02:
			continue
		var direction := (target - body.position) / distance
		var turn := create_tween()
		turn.tween_method(func(t: float) -> void: body.rotation.y = lerp_angle(body.rotation.y, atan2(direction.x, direction.z), t), 0.0, 1.0, 0.15)
		if proxy != null:
			proxy.velocity = direction * WALK_SPEED
		var move := create_tween()
		move.tween_property(body, "position", target, distance / WALK_SPEED)
		await move.finished
	if proxy != null:
		proxy.velocity = Vector3.ZERO


func _proxy(body: Node3D) -> CharacterBody3D:
	return _supra if body == _supra else _player_walk


func _ring_length() -> float:
	return 4.0 * (WALK_RING.x + WALK_RING.y)


## Posición en la vuelta, medida desde la esquina (+x, +y) yendo hacia -x.
func _ring_s(at: Vector2) -> float:
	var r := WALK_RING
	var p := Vector2(clampf(at.x, -r.x, r.x), clampf(at.y, -r.y, r.y))
	var gaps := [r.y - p.y, p.x + r.x, p.y + r.y, r.x - p.x]
	var edge := 0
	for i: int in 4:
		if gaps[i] < gaps[edge]:
			edge = i
	match edge:
		0:
			return r.x - p.x
		1:
			return 2.0 * r.x + (r.y - p.y)
		2:
			return 2.0 * r.x + 2.0 * r.y + (p.x + r.x)
	return 4.0 * r.x + 2.0 * r.y + (p.y + r.y)


func _ring_point(s: float) -> Vector2:
	var r := WALK_RING
	s = fposmod(s, _ring_length())
	if s < 2.0 * r.x:
		return Vector2(r.x - s, r.y)
	s -= 2.0 * r.x
	if s < 2.0 * r.y:
		return Vector2(-r.x, r.y - s)
	s -= 2.0 * r.y
	if s < 2.0 * r.x:
		return Vector2(-r.x + s, -r.y)
	s -= 2.0 * r.x
	return Vector2(r.x, -r.y + s)


func _ring_path(from: Vector2, to: Vector2) -> Array[Vector2]:
	var r := WALK_RING
	var total := _ring_length()
	var start := _ring_s(from)
	var forward := fposmod(_ring_s(to) - start, total)
	var step := 1.0
	var travel := forward
	if forward > total / 2.0:
		step = -1.0
		travel = total - forward
	var corners: Array[float] = [0.0, 2.0 * r.x, 2.0 * r.x + 2.0 * r.y, 4.0 * r.x + 2.0 * r.y]
	var passed: Array[float] = []
	for corner: float in corners:
		var along := fposmod((corner - start) * step, total)
		if along > 0.001 and along < travel:
			passed.append(along)
	passed.sort()
	var path: Array[Vector2] = [_ring_point(start)]
	for along: float in passed:
		path.append(_ring_point(start + along * step))
	path.append(to)
	return path


func _set_lean(body: Node3D, amount: float) -> void:
	var animator := body.get_node_or_null("Animador") as NpcAnimator
	if animator == null:
		return
	var tween := create_tween().set_parallel()
	tween.tween_property(animator, "lean", LEAN * amount, 0.35)
	tween.tween_property(animator, "reach", amount, 0.35)


func _cam_to(position: Vector3, look: Vector3, duration: float) -> void:
	var tween := create_tween().set_parallel().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "_cam_pos", position, duration)
	tween.tween_property(self, "_cam_look", look, duration)


func _place_cue(angle: float, pull: float) -> void:
	var cue: Vector2 = _cue_ball().pos
	var direction := Vector2.from_angle(angle)
	var tip := cue - direction * (BALL_R + 0.02 + maxf(pull, -0.05) * 0.3)
	_cue_stick.position = Vector3(tip.x, TABLE_TOP + BALL_R + 0.02, tip.y)
	_cue_stick.rotation.y = atan2(-direction.x, -direction.y)
	_aim_line.position = Vector3(cue.x + direction.x * 0.35, TABLE_TOP + 0.005, cue.y + direction.y * 0.35)
	_aim_line.rotation.y = atan2(-direction.x, -direction.y)


func _spawn_player() -> void:
	_player_body = AVATAR_SCENE.instantiate() as Node3D
	stage.add_child(_player_body)
	_player_body.position = Vector3(-0.5, 0, WALK_RING.y)
	if player_avatar != null and _player_body.has_method("apply"):
		_player_body.call("apply", player_avatar)
	_player_walk = CharacterBody3D.new()
	stage.add_child(_player_walk)
	var animator := _player_body.get_node_or_null("Animador") as NpcAnimator
	if animator != null:
		animator.body = _player_walk


## 1 al 7 lisas, 8 la negra, 9 al 15 rayadas. La 1 adelante, la 8 en el medio y una de cada en las esquinas de atrás.
func _rack() -> void:
	_balls.append(_new_ball(0, HEAD_SPOT))
	var solids: Array[int] = [2, 3, 4, 5, 6, 7]
	var stripes: Array[int] = [9, 10, 11, 12, 13, 14, 15]
	solids.shuffle()
	stripes.shuffle()
	var corner_solid: int = solids.pop_back()
	var corner_stripe: int = stripes.pop_back()
	var rest: Array[int] = []
	rest.append_array(solids)
	rest.append_array(stripes)
	rest.shuffle()
	for row: int in 5:
		for k: int in row + 1:
			var number: int
			if row == 0:
				number = 1
			elif row == 2 and k == 1:
				number = 8
			elif row == 4 and k == 0:
				number = corner_solid
			elif row == 4 and k == 4:
				number = corner_stripe
			else:
				number = rest.pop_back()
			var at := FOOT_SPOT + Vector2(row * BALL_R * 1.75, (k - row / 2.0) * BALL_R * 2.02)
			_balls.append(_new_ball(number, at))
	_sync_balls()
	for x: float in [-TABLE.x / 2.0, 0.0, TABLE.x / 2.0]:
		for y: float in [-TABLE.y / 2.0, TABLE.y / 2.0]:
			_pockets.append(Vector2(x, y))


func _new_ball(number: int, at: Vector2) -> Dictionary:
	var mesh := SphereMesh.new()
	mesh.radius = BALL_R
	mesh.height = BALL_R * 2.0
	var material := StandardMaterial3D.new()
	material.roughness = 0.15
	var group := Group.SOLID
	if number == 0:
		material.albedo_color = Color(0.95, 0.95, 0.9)
	elif number == 8:
		material.albedo_color = Color(0.03, 0.03, 0.03)
		group = Group.EIGHT
	elif number < 8:
		material.albedo_color = BALL_COLORS[number - 1]
	else:
		material.albedo_texture = _stripe_texture(BALL_COLORS[number - 9])
		group = Group.STRIPE
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.rotation = Vector3(randf() * TAU, randf() * TAU, 0)
	stage.add_child(node)
	return {"pos": at, "vel": Vector2.ZERO, "node": node, "alive": true, "cue": number == 0, "group": group}


## Bola rayada: blanca con una franja de color en el medio.
func _stripe_texture(color: Color) -> ImageTexture:
	var image := Image.create(8, 32, false, Image.FORMAT_RGB8)
	image.fill(Color(0.95, 0.95, 0.9))
	image.fill_rect(Rect2i(0, 10, 8, 12), color)
	return ImageTexture.create_from_image(image)


func _build_table() -> void:
	add_box(stage, Vector3(0, TABLE_TOP - 0.05, 0), Vector3(TABLE.x, 0.1, TABLE.y), Color(0.05, 0.4, 0.15))
	var rail := Color(0.3, 0.15, 0.07)
	add_box(stage, Vector3(0, TABLE_TOP, -TABLE.y / 2.0 - 0.06), Vector3(TABLE.x + 0.24, 0.08, 0.12), rail)
	add_box(stage, Vector3(0, TABLE_TOP, TABLE.y / 2.0 + 0.06), Vector3(TABLE.x + 0.24, 0.08, 0.12), rail)
	add_box(stage, Vector3(-TABLE.x / 2.0 - 0.06, TABLE_TOP, 0), Vector3(0.12, 0.08, TABLE.y), rail)
	add_box(stage, Vector3(TABLE.x / 2.0 + 0.06, TABLE_TOP, 0), Vector3(0.12, 0.08, TABLE.y), rail)
	add_box(stage, Vector3(0, (TABLE_TOP - 0.1) / 2.0, 0), Vector3(TABLE.x - 0.3, TABLE_TOP - 0.1, TABLE.y - 0.3), rail)
	for x: float in [-TABLE.x / 2.0, 0.0, TABLE.x / 2.0]:
		for y: float in [-TABLE.y / 2.0, TABLE.y / 2.0]:
			add_box(stage, Vector3(x, TABLE_TOP + 0.001, y), Vector3(0.11, 0.01, 0.11), Color(0.02, 0.02, 0.02))
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(0, TABLE_TOP + 1.3, 0)
	lamp.light_energy = 2.0
	lamp.omni_range = 3.5
	stage.add_child(lamp)


func _build_cue() -> void:
	_cue_stick = Node3D.new()
	_cue_stick.visible = false
	stage.add_child(_cue_stick)
	var tilt := Node3D.new()
	tilt.rotation.x = deg_to_rad(-6)
	_cue_stick.add_child(tilt)
	add_box(tilt, Vector3(0, 0, STICK_LENGTH / 2.0), Vector3(0.02, 0.02, STICK_LENGTH), Color(0.75, 0.55, 0.3))
	add_box(tilt, Vector3(0, 0, 0.01), Vector3(0.021, 0.021, 0.02), Color(0.2, 0.4, 0.9))
	_aim_line = add_box(stage, Vector3.ZERO, Vector3(0.006, 0.002, 0.7), Color(1, 1, 1, 0.6))
	_aim_line.visible = false


## El tema de fondo en loop; el golpe del taco usa "romper la mesa" en el primer tiro y "tiro simple" después.
func _build_audio() -> void:
	_music = AudioStreamPlayer.new()
	_music.stream = SONG
	_music.volume_db = SONG_VOLUME_DB
	_music.finished.connect(_music.play)
	add_child(_music)
	_music.play()
	_hit_sound = AudioStreamPlayer.new()
	add_child(_hit_sound)
