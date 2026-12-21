class_name BotDisparos
extends Combatiente
## Un amigo en el todos contra todos. Recorre el mapa; cuando ve a alguien se frena, tarda un poquito
## en reaccionar y tira. Dificultad media: a veces apunta a la cabeza, erra más de lejos y en ráfaga.

const RUN_SPEED: float = 4.0
const SIGHT_RANGE: float = 45.0
const SIGHT_COS: float = 0.26
const CLOSE_RANGE: float = 6.0
const LOOK_INTERVAL: float = 0.15
const REACTION: Vector2 = Vector2(0.3, 0.6)
const LOSE_TIME: float = 1.2
const TURN_SPEED: float = 9.0
const FIRE_CONE_DEG: float = 12.0
const HEAD_CHANCE: float = 0.3
const LEGS_CHANCE: float = 0.15
## Error de puntería en grados (de cerca); de lejos crece.
const AIM_ERROR: Dictionary = {&"glock": 1.6, &"ak47": 1.8, &"awp": 0.7}
const BURST: Vector2i = Vector2i(3, 7)
const BURST_PAUSE: Vector2 = Vector2(0.25, 0.5)
const ARM_ANGLE: float = 88.0
const ARM_INWARD: Dictionary = {&"glock": 32.0, &"ak47": 14.0, &"awp": 14.0}

var npc: Npc
var game: MinijuegoDisparos
var active: bool = false

var _path: PackedVector3Array = PackedVector3Array()
var _path_index: int = 0
var _target: Combatiente
var _last_seen: Vector3
var _lost: float = 0.0
var _react_left: float = 0.0
var _cooldown: float = 0.0
var _burst_shots: int = 0
var _look_left: float = 0.0
var _space: PhysicsDirectSpaceState3D


func setup(character: Npc, owner_game: MinijuegoDisparos) -> void:
	npc = character
	game = owner_game
	body = npc
	height = npc.height_m
	npc.walk_speed = RUN_SPEED
	npc.collision_mask = 1
	npc.arrived.connect(_on_arrived)
	var animator := npc.get_node("Animador") as NpcAnimator
	animator.look_at_player = false
	animator.reach = 1.0
	animator.sit_arm_angle = ARM_ANGLE
	add_hitboxes()
	add_sounds(true)


func equip(weapon: ArmaData) -> void:
	super.equip(weapon)
	if npc == null:
		return
	if weapon_model != null:
		weapon_model.queue_free()
	weapon_model = ModeloArma.build(weapon.id)
	weapon_model.rotation.y = PI
	weapon_model.position = Vector3(0.0 if weapon.id == &"glock" else -0.05, height * 0.72, height * 0.24)
	npc.add_child(weapon_model)
	(npc.get_node("Animador") as NpcAnimator).sit_arm_inward = ARM_INWARD[weapon.id]


func _process(delta: float) -> void:
	super._process(delta)
	if npc == null:
		return
	set_running(alive and active and npc.velocity.length() > 1.0)
	if not alive or not active:
		return
	_look_left -= delta
	if _look_left <= 0.0:
		_look_left = LOOK_INTERVAL
		_scan()
	if _target == null:
		if _path_index >= _path.size():
			_go_to(_last_seen if _lost > 0.0 else game.map.random_point())
			_lost = 0.0
		return
	var to_target := _target.body.global_position - npc.global_position
	npc.rotation.y = lerp_angle(npc.rotation.y, atan2(to_target.x, to_target.z), 1.0 - exp(-TURN_SPEED * delta))
	if municion <= 0:
		start_reload()
		return
	_react_left -= delta
	_cooldown -= delta
	if _react_left > 0.0 or _cooldown > 0.0 or not can_shoot():
		return
	var facing := Vector3(sin(npc.rotation.y), 0, cos(npc.rotation.y))
	if facing.angle_to(Vector3(to_target.x, 0, to_target.z)) > deg_to_rad(FIRE_CONE_DEG):
		return
	_shoot()


## Te avisa quién le pegó, así se da vuelta aunque no lo estuviera mirando.
func hurt_by(attacker: Combatiente) -> void:
	if _target == null and attacker != null and attacker.alive and _visible(attacker):
		_set_target(attacker)


func die() -> void:
	_target = null
	_path = PackedVector3Array()
	_path_index = 0
	npc.set_physics_process(false)
	npc.velocity = Vector3.ZERO
	set_running(false)
	var tween := create_tween()
	tween.tween_property(npc, "rotation:x", -PI / 2.0, 0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)


func respawn(at: Vector3, weapon: ArmaData) -> void:
	npc.rotation = Vector3(0, randf() * TAU, 0)
	npc.global_position = at
	npc.visible = true
	npc.set_physics_process(true)
	equip(weapon)
	revive()
	if active:
		_go_to(game.map.random_point())


func _shoot() -> void:
	var zone := &"pecho"
	var roll := randf()
	if roll < HEAD_CHANCE:
		zone = &"cabeza"
	elif roll < HEAD_CHANCE + LEGS_CHANCE:
		zone = &"piernas"
	var eye := eye_position()
	var aim := _target.zone_point(zone) - eye
	var error := deg_to_rad(AIM_ERROR[arma.id] * (1.0 + aim.length() / 20.0))
	var direction := aim.normalized()
	var side := direction.cross(Vector3.UP).normalized()
	var up := side.cross(direction)
	direction = (direction + side * _gauss() * error + up * _gauss() * error).normalized()
	game.fire(self, eye, direction)
	if arma.automatica:
		_burst_shots -= 1
		_cooldown = arma.cadencia
		if _burst_shots <= 0:
			_burst_shots = randi_range(BURST.x, BURST.y)
			_cooldown = randf_range(BURST_PAUSE.x, BURST_PAUSE.y)
	else:
		_cooldown = arma.cadencia + randf_range(0.05, 0.35)


func _scan() -> void:
	if _target != null and _target.alive and _visible(_target):
		_last_seen = _target.body.global_position
		_lost = 0.0
		return
	if _target != null:
		_lost += LOOK_INTERVAL
		if _lost < LOSE_TIME and _target.alive:
			return
		_target = null
		_path_index = _path.size()
	var best: Combatiente = null
	var best_distance := SIGHT_RANGE
	var facing := Vector3(sin(npc.rotation.y), 0, cos(npc.rotation.y))
	for other: Combatiente in game.combatants:
		if other == self or not other.alive:
			continue
		var offset := other.body.global_position - npc.global_position
		var distance := offset.length()
		if distance > best_distance:
			continue
		if distance > CLOSE_RANGE and facing.dot(Vector3(offset.x, 0, offset.z).normalized()) < SIGHT_COS:
			continue
		if _visible(other):
			best = other
			best_distance = distance
	if best != null:
		_set_target(best)


func _set_target(other: Combatiente) -> void:
	_target = other
	_last_seen = other.body.global_position
	_lost = 0.0
	_react_left = randf_range(REACTION.x, REACTION.y)
	_burst_shots = randi_range(BURST.x, BURST.y)
	npc.walk_to(npc.global_position)


func _visible(other: Combatiente) -> bool:
	if _space == null:
		_space = npc.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(eye_position(), other.zone_point(&"pecho"), 1)
	return _space.intersect_ray(query).is_empty()


func _go_to(target: Vector3) -> void:
	_path = game.map.path(npc.global_position, target)
	_path_index = 1 if _path.size() > 1 else _path.size()
	if _path_index < _path.size():
		npc.walk_to(_path[_path_index])


func _on_arrived() -> void:
	if _target != null or not alive:
		return
	_path_index += 1
	if _path_index < _path.size():
		npc.walk_to(_path[_path_index])


func _gauss() -> float:
	return (randf() + randf() + randf() - 1.5) / 1.5
