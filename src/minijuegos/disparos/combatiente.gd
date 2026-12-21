class_name Combatiente
extends Node
## Alguien que juega en el todos contra todos (vos o un amigo): vida, arma, balas, kills y zonas de impacto.

const HITBOX_LAYER: int = 32
const MAX_HEALTH: int = 100
const SPAWN_SHIELD: float = 1.0
## Zonas de impacto, en proporción de la altura: desde, hasta, ancho.
const ZONES: Dictionary = {
	&"piernas": Vector3(0.0, 0.47, 0.34),
	&"pecho": Vector3(0.47, 0.8, 0.42),
	&"cabeza": Vector3(0.8, 1.05, 0.34),
}
const RUN_SOUND: AudioStream = preload("res://assets/audio/sfx/disparos/correr.ogg")
const RELOAD_SOUND: AudioStream = preload("res://assets/audio/sfx/disparos/recarga.ogg")

var nombre: String = ""
var foto: Texture2D
var es_jugador: bool = false
var body: Node3D
var height: float = 1.75
var kills: int = 0
var deaths: int = 0
var health: int = MAX_HEALTH
var alive: bool = true
var arma: ArmaData
var municion: int = 0
var reserva: int = 0
var reload_left: float = 0.0
var shield_left: float = 0.0
var weapon_model: Node3D
var hitbox_rids: Array[RID] = []

var _shot_player
var _run_player
var _reload_player
var _burst_left: float = 0.0


func _process(delta: float) -> void:
	shield_left = maxf(shield_left - delta, 0.0)
	if reload_left > 0.0:
		reload_left -= delta
		if reload_left <= 0.0:
			var loaded := mini(arma.cargador - municion, reserva)
			municion += loaded
			reserva -= loaded
	if _burst_left > 0.0:
		_burst_left -= delta
		if _burst_left <= 0.0:
			_shot_player.stop()


func equip(weapon: ArmaData) -> void:
	arma = weapon
	municion = weapon.cargador
	reserva = weapon.reserva
	reload_left = 0.0
	_burst_left = 0.0
	if _shot_player != null:
		_shot_player.stop()
		var stream := weapon.sonido
		if weapon.sonido_rafaga:
			stream = stream.duplicate() as AudioStream
			stream.set("loop", true)
		_shot_player.stream = stream


func revive() -> void:
	health = MAX_HEALTH
	alive = true
	shield_left = SPAWN_SHIELD


func eye_position() -> Vector3:
	return body.global_position + Vector3.UP * height * 0.92


func zone_point(zone: StringName) -> Vector3:
	var range_: Vector3 = ZONES[zone]
	return body.global_position + Vector3.UP * height * (range_.x + range_.y) / 2.0


func can_shoot() -> bool:
	return alive and reload_left <= 0.0 and municion > 0


func start_reload() -> void:
	if reload_left > 0.0 or reserva <= 0 or municion >= arma.cargador:
		return
	reload_left = arma.recarga
	_burst_left = 0.0
	_shot_player.stop()
	_reload_player.play()


func play_shot() -> void:
	if arma.sonido_rafaga:
		if not _shot_player.playing:
			_shot_player.play()
		_burst_left = arma.cadencia * 1.8
	else:
		_shot_player.play()


func set_running(running: bool) -> void:
	if running and not _run_player.playing:
		_run_player.play(randf() * 6.0)
	elif not running and _run_player.playing:
		_run_player.stop()


## Cabeza, pecho y piernas como áreas separadas, así el disparo sabe dónde pegó.
func add_hitboxes() -> void:
	for zone: StringName in ZONES:
		var range_: Vector3 = ZONES[zone]
		var area := Area3D.new()
		area.collision_layer = HITBOX_LAYER
		area.collision_mask = 0
		area.monitoring = false
		area.set_meta(&"combatiente", self)
		area.set_meta(&"zona", zone)
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = Vector3(range_.z, height * (range_.y - range_.x), range_.z * 0.75)
		shape.shape = box
		shape.position.y = height * (range_.x + range_.y) / 2.0
		area.add_child(shape)
		body.add_child(area)
		hitbox_rids.append(area.get_rid())


## Los sonidos salen del cuerpo (3D) para los amigos y en 2D para vos.
func add_sounds(positional: bool) -> void:
	_shot_player = _new_player(positional, 0.0)
	_shot_player.max_polyphony = 4
	_run_player = _new_player(positional, -6.0)
	var run := RUN_SOUND.duplicate()
	run.set("loop", true)
	_run_player.stream = run
	_reload_player = _new_player(positional, 0.0)
	_reload_player.stream = RELOAD_SOUND
	if arma != null:
		equip(arma)


func _new_player(positional: bool, volume_db: float) -> Node:
	var player: Node
	if positional:
		var player_3d := AudioStreamPlayer3D.new()
		player_3d.unit_size = 6.0
		player_3d.max_distance = 60.0
		player_3d.volume_db = volume_db
		player_3d.position.y = height * 0.8
		player = player_3d
		body.add_child(player)
	else:
		var player_2d := AudioStreamPlayer.new()
		player_2d.volume_db = volume_db
		player = player_2d
		add_child(player)
	return player
