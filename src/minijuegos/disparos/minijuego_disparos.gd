class_name MinijuegoDisparos
extends Minijuego
## Todos contra todos en el sitio A del Mirage, en primera persona: vos, Supra, Sosa, Tavo, Tomi, Mauri, Moya y Pablo.
## Un minuto para hacer la mayor cantidad de kills. A la cabeza mata de una; al pecho saca menos y a las piernas
## mucho menos. Cada vez que morís elegís arma: Glock, AK-47 o AWP (con mira en click derecho).

const SONG: AudioStream = preload("res://assets/audio/music/tema_disparos_supra.mp3")
const HEAD_IMPACT: AudioStream = preload("res://assets/audio/sfx/disparos/impacto_cabeza.ogg")
const HEADSHOT_VOICE: AudioStream = preload("res://assets/audio/sfx/disparos/headshot.ogg")
const WEAPONS: Array[ArmaData] = [
	preload("res://src/minijuegos/disparos/armas/glock.tres"),
	preload("res://src/minijuegos/disparos/armas/ak47.tres"),
	preload("res://src/minijuegos/disparos/armas/awp.tres"),
]
const BOT_WEAPON_WEIGHTS: Array[float] = [0.3, 0.45, 0.25]
const ROSTER: Array[Dictionary] = [
	{"id": &"supra", "foto": "res://assets/textures/personajes/fotos/supra.jpg"},
	{"id": &"sosa", "foto": "res://assets/textures/personajes/fotos/fran.png"},
	{"id": &"tavo", "foto": "res://assets/textures/personajes/fotos/tavo.png"},
	{"id": &"tomi", "foto": "res://assets/textures/personajes/fotos/tomi.png"},
	{"id": &"mauri", "foto": "res://assets/textures/personajes/fotos/mauri.png"},
	{"id": &"moya", "nombre": "Moya", "textura": "res://assets/textures/personajes/moya.png", "altura": 1.68, "foto": "res://assets/textures/personajes/fotos/moya.png"},
	{"id": &"pablo", "nombre": "Pablo", "textura": "res://assets/textures/personajes/pablo.png", "altura": 1.6, "foto": "res://assets/textures/personajes/fotos/pablo.png"},
]
const DURATION: float = 60.0
const BOT_RESPAWN: float = 3.0
const PLAYER_MENU_DELAY: float = 1.5
const BULLET_RANGE: float = 120.0
const BULLET_MASK: int = 1 | Combatiente.HITBOX_LAYER
const PLAYER_HEIGHT: float = 1.75
const EYE_HEIGHT: float = 1.62
const GRAVITY: float = 14.0
const JUMP_SPEED: float = 5.0
const ACCELERATION: float = 30.0
const MOUSE_SENSITIVITY: float = 0.0025
const FOV: float = 75.0
const SCOPE_FOV: float = 22.0
const SCOPE_SPEED: float = 0.5
const RECOIL_DEG: Dictionary = {&"glock": 1.4, &"ak47": 0.7, &"awp": 3.5}
const RECOIL_RECOVER: float = 6.0
const VIEW_POSITION: Dictionary = {&"glock": Vector3(0.13, -0.16, -0.32), &"ak47": Vector3(0.16, -0.17, -0.3), &"awp": Vector3(0.16, -0.18, -0.26)}
const MAX_HOLES: int = 40
const SCOREBOARD_TIME: float = 4.0
const AMOUNT_FIRST: int = 15
const AMOUNT_PODIUM: int = 10
const AMOUNT_REST: int = 6
const SKIN: Color = Color(0.85, 0.65, 0.5)
const SLEEVE: Color = Color(0.25, 0.3, 0.22)

var map: MapaMirage
var combatants: Array[Combatiente] = []

var _player: Combatiente
var _player_body: CharacterBody3D
var _head: Node3D
var _view: Node3D
var _view_weapon: Node3D
var _pitch: float = 0.0
var _recoil: float = 0.0
var _trigger: bool = false
var _fired_this_press: bool = false
var _cooldown: float = 0.0
var _burst: int = 0
var _scoped: bool = false
var _time_left: float = DURATION
var _running: bool = false
var _holes: Array[Node3D] = []
var _space: PhysicsDirectSpaceState3D

var _hud: Control
var _cards: Dictionary = {}
var _crosshair: Control
var _scope: Control
var _health_label: Label
var _ammo_label: Label
var _zone_label: Label
var _feed: VBoxContainer
var _menu: PanelContainer
var _hurt_flash: ColorRect
var _hit_marker: Label
var _scoreboard: PanelContainer
var _sfx: AudioStreamPlayer


func _ready() -> void:
	build_stage(Color(0.74, 0.66, 0.5), Color(0.55, 0.72, 0.92))
	var overlay := build_overlay("TODOS CONTRA TODOS — MIRAGE", "Supra")
	map = MapaMirage.new()
	stage.add_child(map)
	_spawn_player()
	for entry: Dictionary in ROSTER:
		_spawn_bot(entry)
	_build_hud(overlay)
	play_music(SONG, -10.0)
	_sfx = AudioStreamPlayer.new()
	_sfx.max_polyphony = 4
	add_child(_sfx)
	for combatant: Combatiente in combatants:
		combatant.body.global_position = _spawn_point(combatant)
		if combatant is BotDisparos:
			(combatant as BotDisparos).respawn(combatant.body.global_position, _bot_weapon())
	say("Un minuto, todos contra todos. A la cabeza mata de una, papu. Elegí arma :v")
	_open_menu()


func _unhandled_input(event: InputEvent) -> void:
	if _ended:
		return
	var key := event as InputEventKey
	if key != null and key.pressed and not key.echo:
		if _menu.visible:
			for weapon: ArmaData in WEAPONS:
				if key.keycode == KEY_0 + weapon.tecla:
					_pick_weapon(weapon)
		elif key.keycode == KEY_R and _player.alive:
			_unscope()
			_player.start_reload()
	if not _player.alive or _menu.visible:
		return
	var motion := event as InputEventMouseMotion
	if motion != null and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		var sensitivity := MOUSE_SENSITIVITY * (stage_camera.fov / FOV)
		_player_body.rotation.y -= motion.relative.x * sensitivity
		_pitch = clampf(_pitch - motion.relative.y * sensitivity, -1.5, 1.5)
	var click := event as InputEventMouseButton
	if click != null:
		if click.button_index == MOUSE_BUTTON_LEFT:
			_trigger = click.pressed
			if not click.pressed:
				_fired_this_press = false
				_burst = 0
		elif click.button_index == MOUSE_BUTTON_RIGHT and click.pressed and _player.arma.mira and _player.reload_left <= 0.0:
			_set_scope(not _scoped)


func _process(delta: float) -> void:
	if _ended:
		return
	if _running:
		_time_left = maxf(_time_left - delta, 0.0)
		set_clock("%d:%02d" % [int(ceil(_time_left)) / 60, int(ceil(_time_left)) % 60])
		if _time_left <= 0.0:
			_finish()
			return
	_recoil = move_toward(_recoil, 0.0, RECOIL_RECOVER * delta * maxf(_recoil, 0.5))
	_head.rotation.x = _pitch + deg_to_rad(_recoil)
	_update_hud()


func _physics_process(delta: float) -> void:
	if _ended or _player_body == null:
		return
	_move_player(delta)
	if not _running or not _player.alive or _menu.visible:
		return
	_cooldown -= delta
	if _player.municion <= 0 and _player.reload_left <= 0.0:
		_unscope()
		_player.start_reload()
	if _trigger and _cooldown <= 0.0 and _player.can_shoot() and (_player.arma.automatica or not _fired_this_press):
		_player_shoots()


## Dispara de origen hacia dirección: pega en la primera pared o zona de alguien que haya en el camino.
func fire(shooter: Combatiente, origin: Vector3, direction: Vector3) -> void:
	shooter.municion -= 1
	shooter.play_shot()
	_flash_muzzle(shooter)
	if _space == null:
		_space = stage.get_world_3d().direct_space_state
	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * BULLET_RANGE, BULLET_MASK, shooter.hitbox_rids)
	query.collide_with_areas = true
	var hit := _space.intersect_ray(query)
	if hit.is_empty():
		return
	var collider: Object = hit.collider
	if collider is Area3D and collider.has_meta(&"combatiente"):
		_damage(collider.get_meta(&"combatiente") as Combatiente, shooter, collider.get_meta(&"zona"))
	else:
		_bullet_hole(hit.position, hit.normal)
	if not shooter.es_jugador and randf() < 0.5:
		_tracer(ModeloArma.muzzle(shooter.weapon_model).global_position, hit.position)


func _damage(victim: Combatiente, attacker: Combatiente, zone: StringName) -> void:
	if not victim.alive or victim.shield_left > 0.0:
		return
	var amount: int = attacker.arma.danio_pecho
	if zone == &"cabeza":
		amount = attacker.arma.danio_cabeza
		_play_at(HEAD_IMPACT, victim)
		if attacker.es_jugador:
			_sfx.stream = HEADSHOT_VOICE
			_sfx.play()
	elif zone == &"piernas":
		amount = attacker.arma.danio_piernas
	victim.health -= amount
	if attacker.es_jugador:
		_show_hit_marker()
	if victim.es_jugador:
		_hurt_flash.color.a = 0.45
	elif victim is BotDisparos:
		(victim as BotDisparos).hurt_by(attacker)
	if victim.health <= 0:
		_kill(victim, attacker, zone == &"cabeza")


func _kill(victim: Combatiente, attacker: Combatiente, headshot: bool) -> void:
	victim.alive = false
	victim.health = 0
	victim.deaths += 1
	if attacker != victim:
		attacker.kills += 1
	_add_feed(attacker, victim, headshot)
	victim.set_running(false)
	if victim.es_jugador:
		_player_died(attacker)
	else:
		var bot := victim as BotDisparos
		bot.die()
		_respawn_bot(bot)
		if attacker.es_jugador and headshot and randf() < 0.5:
			say(["¡Uh, qué tiro, culia! :v", "Headshot, papu. Te vi mucho Counter :v", "Eso es hack, denunciado :v"].pick_random())
		elif bot.nombre == "Supra" and attacker.es_jugador and randf() < 0.6:
			say(["¿Me mataste a mí? Pará, que tenía lag :v", "Se me trabó el mouse, culia :v"].pick_random())


func _respawn_bot(bot: BotDisparos) -> void:
	await get_tree().create_timer(BOT_RESPAWN * 0.7).timeout
	bot.npc.visible = false
	await get_tree().create_timer(BOT_RESPAWN * 0.3).timeout
	if _ended:
		return
	bot.respawn(_spawn_point(bot), _bot_weapon())


func _player_died(attacker: Combatiente) -> void:
	_trigger = false
	_unscope()
	_view.visible = false
	_player.set_running(false)
	var tween := create_tween()
	tween.tween_property(_head, "position:y", 0.3, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(_head, "rotation:z", 0.6, 0.4)
	if attacker.nombre == "Supra":
		say(["Mucho Counter, poca puntería, papu :v", "Fácil, down :v"].pick_random())
	elif attacker.nombre == "Pablo":
		say("Pablo te mató... medio raro cómo te miraba, eh :v")
	await get_tree().create_timer(PLAYER_MENU_DELAY).timeout
	if not _ended:
		_open_menu()


func _pick_weapon(weapon: ArmaData) -> void:
	_menu.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_player.equip(weapon)
	_build_view_weapon(weapon)
	if not _player.alive or not _running:
		_player_body.global_position = _spawn_point(_player)
		_player_body.velocity = Vector3.ZERO
		_player.revive()
		_head.position.y = EYE_HEIGHT
		_head.rotation.z = 0.0
		_pitch = 0.0
	_view.visible = true
	_hurt_flash.color.a = 0.0
	if not _running:
		_running = true
		for combatant: Combatiente in combatants:
			if combatant is BotDisparos:
				(combatant as BotDisparos).active = true


func _player_shoots() -> void:
	var weapon := _player.arma
	_cooldown = weapon.cadencia
	_fired_this_press = true
	var moving := Vector2(_player_body.velocity.x, _player_body.velocity.z).length() > 1.5 or not _player_body.is_on_floor()
	var spread := weapon.dispersion + _burst * weapon.dispersion_rafaga
	if weapon.mira and not _scoped:
		spread = weapon.dispersion_sin_mira
	if moving:
		spread += weapon.dispersion_movimiento
	_burst = mini(_burst + 1, 8)
	var forward := -stage_camera.global_basis.z
	var side := stage_camera.global_basis.x
	var up := stage_camera.global_basis.y
	var angle := randf() * TAU
	var amount := randf() * spread
	var direction := (forward + side * cos(angle) * amount + up * sin(angle) * amount).normalized()
	fire(_player, stage_camera.global_position, direction)
	_recoil += RECOIL_DEG[weapon.id]
	var kick := create_tween()
	kick.tween_property(_view_weapon, "position:z", VIEW_POSITION[weapon.id].z + 0.05, 0.04)
	kick.tween_property(_view_weapon, "position:z", VIEW_POSITION[weapon.id].z, 0.12)
	if weapon.mira:
		_unscope()


func _move_player(delta: float) -> void:
	var input := Vector2.ZERO
	if _running and _player.alive and not _menu.visible:
		input = Vector2(float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)), float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))).limit_length(1.0)
	var speed := _player.arma.velocidad * (SCOPE_SPEED if _scoped else 1.0) if _player.arma != null else 4.0
	var wish := (_player_body.global_basis * Vector3(input.x, 0, input.y)) * speed
	_player_body.velocity.x = move_toward(_player_body.velocity.x, wish.x, ACCELERATION * delta)
	_player_body.velocity.z = move_toward(_player_body.velocity.z, wish.z, ACCELERATION * delta)
	if _player_body.is_on_floor():
		if Input.is_key_pressed(KEY_SPACE) and _player.alive and _running and not _menu.visible:
			_player_body.velocity.y = JUMP_SPEED
	else:
		_player_body.velocity.y -= GRAVITY * delta
	_player_body.move_and_slide()
	_player.set_running(_player.alive and _player_body.is_on_floor() and Vector2(_player_body.velocity.x, _player_body.velocity.z).length() > 2.0)
	if _view_weapon != null and _player.alive:
		var bob := sin(Time.get_ticks_msec() / 110.0) * 0.006 * minf(Vector2(_player_body.velocity.x, _player_body.velocity.z).length() / 4.0, 1.0)
		var dip := -0.25 if _player.reload_left > 0.0 else 0.0
		_view.position = _view.position.lerp(Vector3(0, bob + dip, 0), 1.0 - exp(-12.0 * delta))


func _set_scope(on: bool) -> void:
	_scoped = on
	stage_camera.fov = SCOPE_FOV if on else FOV
	_scope.visible = on
	_scope.queue_redraw()
	_view.visible = not on and _player.alive


func _unscope() -> void:
	if _scoped:
		_set_scope(false)


func _finish() -> void:
	_running = false
	_trigger = false
	_unscope()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for combatant: Combatiente in combatants:
		combatant.set_running(false)
		if combatant is BotDisparos:
			(combatant as BotDisparos).active = false
	var ranking := combatants.duplicate()
	ranking.sort_custom(func(a: Combatiente, b: Combatiente) -> bool: return a.kills > b.kills or (a.kills == b.kills and a.deaths < b.deaths))
	_show_scoreboard(ranking)
	var place := ranking.find(_player) + 1
	await get_tree().create_timer(SCOREBOARD_TIME).timeout
	if place == 1:
		end_game(AMOUNT_FIRST, "Primero vos con %d kills... ¿estás usando hack, culia? Te banco igual :v" % _player.kills)
	elif place <= 3:
		end_game(AMOUNT_PODIUM, "Quedaste %d°, papu. Nada mal para un cordobés :v" % place)
	else:
		end_game(AMOUNT_REST, "Quedaste %d°... mucho Counter, poca puntería, down :v" % place)


func _spawn_point(who: Combatiente) -> Vector3:
	var best := map.spawns[0]
	var best_distance := -1.0
	for i: int in 14:
		var candidate: Vector3 = map.spawns.pick_random()
		var nearest := INF
		for other: Combatiente in combatants:
			if other != who and other.alive and other.body != null:
				nearest = minf(nearest, other.body.global_position.distance_to(candidate))
		if nearest > best_distance:
			best_distance = nearest
			best = candidate
	return best


func _bot_weapon() -> ArmaData:
	var roll := randf()
	for i: int in WEAPONS.size():
		roll -= BOT_WEAPON_WEIGHTS[i]
		if roll <= 0.0:
			return WEAPONS[i]
	return WEAPONS[0]


func _spawn_player() -> void:
	_player_body = CharacterBody3D.new()
	_player_body.collision_layer = 2
	_player_body.collision_mask = 1
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = PLAYER_HEIGHT
	shape.shape = capsule
	shape.position.y = PLAYER_HEIGHT / 2.0
	_player_body.add_child(shape)
	stage.add_child(_player_body)
	_head = Node3D.new()
	_head.position.y = EYE_HEIGHT
	_player_body.add_child(_head)
	stage_camera.get_parent().remove_child(stage_camera)
	_head.add_child(stage_camera)
	stage_camera.position = Vector3.ZERO
	stage_camera.rotation = Vector3.ZERO
	stage_camera.fov = FOV
	stage_camera.near = 0.02
	_view = Node3D.new()
	stage_camera.add_child(_view)
	_player = Combatiente.new()
	_player.nombre = player_avatar.nombre if player_avatar != null else "Vos"
	_player.es_jugador = true
	_player.body = _player_body
	_player.height = PLAYER_HEIGHT
	add_child(_player)
	_player.add_hitboxes()
	_player.add_sounds(false)
	_player.equip(WEAPONS[0])
	combatants.append(_player)


func _spawn_bot(entry: Dictionary) -> void:
	var npc: Npc
	if entry.has("textura"):
		npc = NPC_SCENE.instantiate() as Npc
		npc.character_texture = load(entry.textura)
		npc.height_m = entry.altura
		npc.name = entry.nombre
		stage.add_child(npc)
	else:
		npc = spawn_friend(entry.id, Vector3.ZERO, 0.0)
	var bot := BotDisparos.new()
	bot.nombre = npc.name
	bot.foto = load(entry.foto)
	add_child(bot)
	bot.setup(npc, self)
	bot.equip(_bot_weapon())
	combatants.append(bot)


## Las manos y el arma en primera persona, como en el 1.6.
func _build_view_weapon(weapon: ArmaData) -> void:
	if _view_weapon != null:
		_view_weapon.queue_free()
	_view_weapon = ModeloArma.build(weapon.id)
	_view_weapon.position = VIEW_POSITION[weapon.id]
	_view.add_child(_view_weapon)
	_arm(Vector3(0.02, -0.02, 0.12), Vector3(-25, 0, 0))
	if weapon.id == &"glock":
		_arm(Vector3(-0.06, -0.03, 0.14), Vector3(-25, -25, 0))
	else:
		_arm(Vector3(-0.07, 0.0, -0.3), Vector3(-15, -12, 0))
	for flash: Node in _view_weapon.find_children("Fogonazo", "MeshInstance3D", true, false):
		(flash as MeshInstance3D).scale = Vector3.ONE * 0.6


func _arm(at: Vector3, degrees: Vector3) -> void:
	var arm := Node3D.new()
	arm.position = at
	arm.rotation_degrees = degrees
	_view_weapon.add_child(arm)
	var sleeve := MeshInstance3D.new()
	var sleeve_mesh := BoxMesh.new()
	sleeve_mesh.size = Vector3(0.07, 0.07, 0.3)
	sleeve_mesh.material = _flat(player_avatar.arriba_color if player_avatar != null else SLEEVE)
	sleeve.mesh = sleeve_mesh
	sleeve.position.z = 0.2
	arm.add_child(sleeve)
	var hand := MeshInstance3D.new()
	var hand_mesh := BoxMesh.new()
	hand_mesh.size = Vector3(0.06, 0.06, 0.09)
	hand_mesh.material = _flat(player_avatar.piel if player_avatar != null else SKIN)
	hand.mesh = hand_mesh
	arm.add_child(hand)


func _flat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	return material


func _flash_muzzle(shooter: Combatiente) -> void:
	var model := _view_weapon if shooter.es_jugador else shooter.weapon_model
	if model == null:
		return
	var flash := ModeloArma.muzzle(model).get_node("Fogonazo") as Node3D
	flash.visible = true
	flash.rotation.z = randf() * TAU
	get_tree().create_timer(0.05).timeout.connect(_hide_flash.bind(flash))


func _hide_flash(flash: Node3D) -> void:
	if is_instance_valid(flash):
		flash.visible = false


func _bullet_hole(at: Vector3, normal: Vector3) -> void:
	var hole := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.06, 0.06, 0.004)
	mesh.material = _flat(Color(0.1, 0.09, 0.08))
	hole.mesh = mesh
	stage.add_child(hole)
	hole.global_position = at + normal * 0.003
	if absf(normal.dot(Vector3.UP)) < 0.99:
		hole.look_at(at + normal, Vector3.UP)
	else:
		hole.rotation.x = PI / 2.0
	_holes.append(hole)
	if _holes.size() > MAX_HOLES:
		_holes.pop_front().queue_free()


func _tracer(from: Vector3, to: Vector3) -> void:
	var line := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.012, 0.012, from.distance_to(to))
	var material := _flat(Color(1, 0.9, 0.5))
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = material
	line.mesh = mesh
	stage.add_child(line)
	line.global_position = (from + to) / 2.0
	line.look_at(to, Vector3.UP if absf((to - from).normalized().dot(Vector3.UP)) < 0.99 else Vector3.FORWARD)
	get_tree().create_timer(0.05).timeout.connect(line.queue_free)


func _play_at(stream: AudioStream, who: Combatiente) -> void:
	var player := AudioStreamPlayer3D.new()
	player.stream = stream
	player.unit_size = 8.0
	player.finished.connect(player.queue_free)
	stage.add_child(player)
	player.global_position = who.eye_position()
	player.play()


func _open_menu() -> void:
	_trigger = false
	_menu.visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _build_hud(overlay: Control) -> void:
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(_hud)
	_hurt_flash = ColorRect.new()
	_hurt_flash.color = Color(0.8, 0, 0, 0)
	_hurt_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hurt_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_hurt_flash)
	_scope = Control.new()
	_scope.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scope.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scope.visible = false
	_scope.draw.connect(_draw_scope)
	_hud.add_child(_scope)
	_crosshair = Control.new()
	_crosshair.set_anchors_preset(Control.PRESET_CENTER)
	_crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_crosshair.draw.connect(_draw_crosshair)
	_hud.add_child(_crosshair)
	_hit_marker = _label(22, Control.PRESET_CENTER)
	_hit_marker.text = "✕"
	_hit_marker.offset_left = -9
	_hit_marker.offset_top = -16
	_hit_marker.modulate.a = 0.0
	var cards := HBoxContainer.new()
	cards.set_anchors_preset(Control.PRESET_CENTER_TOP)
	cards.offset_top = 52
	cards.grow_horizontal = Control.GROW_DIRECTION_BOTH
	cards.add_theme_constant_override("separation", 8)
	_hud.add_child(cards)
	for combatant: Combatiente in combatants:
		cards.add_child(_card(combatant))
	_health_label = _label(34, Control.PRESET_BOTTOM_LEFT)
	_health_label.offset_left = 30
	_health_label.offset_top = -160
	_zone_label = _label(18, Control.PRESET_BOTTOM_LEFT)
	_zone_label.offset_left = 32
	_zone_label.offset_top = -190
	_ammo_label = _label(34, Control.PRESET_BOTTOM_RIGHT)
	_ammo_label.offset_left = -300
	_ammo_label.offset_top = -160
	_ammo_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_ammo_label.offset_right = -30
	_feed = VBoxContainer.new()
	_feed.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_feed.offset_left = -360
	_feed.offset_right = -24
	_feed.offset_top = 150
	_feed.alignment = BoxContainer.ALIGNMENT_BEGIN
	_feed.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_feed)
	_build_menu()


func _card(combatant: Combatiente) -> Control:
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.55)
	style.set_border_width_all(2)
	style.border_color = Color(1, 1, 1, 0.15)
	style.set_corner_radius_all(6)
	style.set_content_margin_all(4)
	card.add_theme_stylebox_override("panel", style)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 0)
	card.add_child(column)
	if combatant.foto != null:
		var photo := TextureRect.new()
		photo.texture = combatant.foto
		photo.custom_minimum_size = Vector2(52, 52)
		photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		column.add_child(photo)
	else:
		var you := Label.new()
		you.text = "VOS"
		you.custom_minimum_size = Vector2(52, 52)
		you.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		you.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		you.add_theme_font_size_override("font_size", 18)
		you.add_theme_color_override("font_color", Color(0.4, 0.9, 1))
		column.add_child(you)
	var kills := Label.new()
	kills.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kills.add_theme_font_size_override("font_size", 18)
	column.add_child(kills)
	_cards[combatant] = {"panel": card, "style": style, "kills": kills}
	return card


func _build_menu() -> void:
	_menu = PanelContainer.new()
	_menu.set_anchors_preset(Control.PRESET_CENTER)
	_menu.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_menu.grow_vertical = Control.GROW_DIRECTION_BOTH
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.05, 0.85)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(18)
	_menu.add_theme_stylebox_override("panel", style)
	_hud.add_child(_menu)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_menu.add_child(column)
	var title := Label.new()
	title.text = "ELEGÍ TU ARMA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(1, 0.8, 0.35))
	column.add_child(title)
	for weapon: ArmaData in WEAPONS:
		var button := Button.new()
		button.text = "%d   %s   (%d balas)" % [weapon.tecla, weapon.nombre, weapon.cargador]
		button.custom_minimum_size = Vector2(320, 46)
		button.add_theme_font_size_override("font_size", 20)
		button.pressed.connect(_pick_weapon.bind(weapon))
		column.add_child(button)


func _label(font_size: int, preset: Control.LayoutPreset) -> Label:
	var label := Label.new()
	label.set_anchors_preset(preset)
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_constant_override("outline_size", 6)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(label)
	return label


func _update_hud() -> void:
	_hurt_flash.color.a = move_toward(_hurt_flash.color.a, 0.0, get_process_delta_time() * 1.2)
	_health_label.text = "+ %d" % _player.health
	_health_label.modulate = Color(1, 0.35, 0.3) if _player.health <= 30 else Color(1, 0.9, 0.6)
	if _player.arma != null:
		var reloading := "  RECARGANDO" if _player.reload_left > 0.0 else ""
		_ammo_label.text = "%s   %d | %d%s" % [_player.arma.nombre, _player.municion, _player.reserva, reloading]
	_zone_label.text = map.zone_name(_player_body.global_position)
	var leader := 0
	for combatant: Combatiente in combatants:
		leader = maxi(leader, combatant.kills)
	for combatant: Combatiente in combatants:
		var card: Dictionary = _cards[combatant]
		(card.kills as Label).text = str(combatant.kills)
		var style := card.style as StyleBoxFlat
		style.border_color = Color(1, 0.8, 0.2) if combatant.kills == leader and leader > 0 else (Color(0.4, 0.9, 1) if combatant.es_jugador else Color(1, 1, 1, 0.15))
		(card.panel as Control).modulate.a = 1.0 if combatant.alive else 0.45
	_crosshair.visible = _player.alive and not _menu.visible and not _scoped and not _player.arma.mira
	_crosshair.queue_redraw()


func _draw_crosshair() -> void:
	var moving := Vector2(_player_body.velocity.x, _player_body.velocity.z).length() > 1.5
	var gap := 5.0 + _burst * 2.0 + (8.0 if moving else 0.0)
	var color := Color(0.3, 1, 0.3)
	for direction: Vector2 in [Vector2.RIGHT, Vector2.LEFT, Vector2.UP, Vector2.DOWN]:
		_crosshair.draw_line(direction * gap, direction * (gap + 9.0), color, 2.0)


func _draw_scope() -> void:
	var size := _scope.size
	var center := size / 2.0
	var radius := size.y * 0.46
	var black := Color.BLACK
	_scope.draw_rect(Rect2(0, 0, center.x - radius, size.y), black)
	_scope.draw_rect(Rect2(center.x + radius, 0, size.x - center.x - radius, size.y), black)
	_scope.draw_arc(center, radius + size.y * 0.15, 0, TAU, 96, black, size.y * 0.3)
	_scope.draw_line(Vector2(center.x - radius, center.y), Vector2(center.x + radius, center.y), black, 1.5)
	_scope.draw_line(Vector2(center.x, center.y - radius), Vector2(center.x, center.y + radius), black, 1.5)


func _show_hit_marker() -> void:
	_hit_marker.modulate.a = 1.0
	create_tween().tween_property(_hit_marker, "modulate:a", 0.0, 0.25)


func _add_feed(attacker: Combatiente, victim: Combatiente, headshot: bool) -> void:
	var line := Label.new()
	var weapon := attacker.arma.nombre if attacker != victim else ""
	line.text = "%s  [%s%s]  %s" % [attacker.nombre, weapon, " ◎" if headshot else "", victim.nombre]
	line.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	line.add_theme_font_size_override("font_size", 16)
	line.add_theme_constant_override("outline_size", 5)
	if attacker.es_jugador or victim.es_jugador:
		line.add_theme_color_override("font_color", Color(1, 0.85, 0.4))
	_feed.add_child(line)
	if _feed.get_child_count() > 5:
		_feed.get_child(0).queue_free()
	var tween := create_tween()
	tween.tween_interval(5.0)
	tween.tween_property(line, "modulate:a", 0.0, 0.5)
	tween.tween_callback(line.queue_free)


func _show_scoreboard(ranking: Array) -> void:
	_menu.visible = false
	_scoreboard = PanelContainer.new()
	_scoreboard.set_anchors_preset(Control.PRESET_CENTER)
	_scoreboard.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_scoreboard.grow_vertical = Control.GROW_DIRECTION_BOTH
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.05, 0.88)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(18)
	_scoreboard.add_theme_stylebox_override("panel", style)
	_hud.add_child(_scoreboard)
	var column := VBoxContainer.new()
	_scoreboard.add_child(column)
	var title := Label.new()
	title.text = "TABLA FINAL"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 26)
	title.add_theme_color_override("font_color", Color(1, 0.8, 0.35))
	column.add_child(title)
	for i: int in ranking.size():
		var combatant: Combatiente = ranking[i]
		var row := Label.new()
		row.text = "%d.  %-10s   %2d kills   %2d muertes" % [i + 1, combatant.nombre, combatant.kills, combatant.deaths]
		row.add_theme_font_size_override("font_size", 20)
		if combatant.es_jugador:
			row.add_theme_color_override("font_color", Color(0.4, 0.9, 1))
		column.add_child(row)
