class_name Juntada
extends TareaNivel
## Día 2: el grupo en ronda en Plaza Racing. Al acercarte arranca la charla con los moños y después se van.

@export var dialogue: DialogueLine
## El Moya de siempre de la plaza: se esconde mientras está la juntada.
@export var moya_original: Npc
@export var end_line: String = "Se hace de noche y cada uno se vuelve a su casa..."
## Si es false, el Moya de siempre no vuelve después de la juntada (se fue).
@export var moya_vuelve: bool = true
## Cosas que solo están durante la juntada (por ejemplo, la 110 del Moya).
@export var extras: Array[Node3D] = []
@export_group("Cinemática de salida")
## Primero: se va caminando hasta este punto y la cámara lo sigue.
@export var se_va_caminando: Npc
@export var hasta: Marker3D
## Charla entre una salida y la otra (por ejemplo, lo que dicen cuando ya se fue el primero).
@export var dialogo_entre: DialogueLine
## Después: camina hasta la moto, se sube y arranca. La cámara se queda quieta y lo ves irse.
@export var se_va_en_moto: Npc
@export var moto: Node3D
@export var moto_sound: AudioStream

signal _said

const MOTO_RIDE: float = 7.0
const MOTO_TIME: float = 2.0
const WALK_AWAY_TIME: float = 6.0
const CAMERA_OFFSET: Vector3 = Vector3(0, 1.9, 4.2)

var _active: bool = false
var _player: Player = null
var _camera: Camera3D = null
var _follow: Node3D = null

## Rutas relativas (no %): hay más de una juntada en el mismo nivel.
@onready var _group: Node3D = $Grupo
@onready var _trigger: Area3D = $Acercarse


func _init() -> void:
	task_id = &"juntada"


func _ready() -> void:
	_trigger.body_entered.connect(_on_body_entered)


func setup(active: bool, player: Player) -> void:
	_active = active
	_player = player
	if not active:
		_remove_group()
	elif moya_original:
		_set_npc_visible(moya_original, false)


func speakers() -> Array[Npc]:
	var result: Array[Npc] = []
	for npc: Npc in _group.get_children():
		result.append(npc)
	return result


func _on_body_entered(body: Node3D) -> void:
	if not _active or body != _player:
		return
	dialogue_requested.emit(dialogue, _after_talk)


func _after_talk() -> void:
	if se_va_en_moto != null or se_va_caminando != null:
		_player.set_controls_enabled(false)
		await _play_exits()
	cut_requested.emit(end_line, _disband, completed.emit.bind(task_id))


func _process(_delta: float) -> void:
	if _camera == null or not is_instance_valid(_follow):
		return
	var target := _follow.global_position + Vector3.UP * 1.2
	var back := _follow.global_transform.basis.z
	back.y = 0.0
	var wanted := target - back.normalized() * CAMERA_OFFSET.z + Vector3.UP * (CAMERA_OFFSET.y - 1.2)
	_camera.global_position = _camera.global_position.lerp(wanted, 0.06)
	_camera.look_at(target)


## Cámara que sigue a cada uno mientras se va.
func _play_exits() -> void:
	_camera = Camera3D.new()
	add_child(_camera)
	_camera.global_transform = get_viewport().get_camera_3d().global_transform
	_camera.make_current()
	if se_va_caminando != null and hasta != null:
		_follow = se_va_caminando
		se_va_caminando.walk_to(hasta.global_position)
		await get_tree().create_timer(WALK_AWAY_TIME).timeout
		se_va_caminando.visible = false
	if dialogo_entre != null:
		_follow = se_va_en_moto if se_va_en_moto != null else _group
		var done := [false]
		dialogue_requested.emit(dialogo_entre, func() -> void:
			done[0] = true
			_said.emit())
		if not done[0]:
			await _said
		_player.set_controls_enabled.call_deferred(false)
	if se_va_en_moto != null and moto != null:
		await _ride_away()
	_camera.queue_free()
	_camera = null
	_follow = null
	_player.make_camera_current()


func _ride_away() -> void:
	var npc := se_va_en_moto
	_follow = npc
	var seat := moto.global_position - moto.global_transform.basis.x * 0.7
	npc.walk_to(seat)
	await _arrive_or_timeout(npc, 7.0)
	npc.set_physics_process(false)
	npc.collision_layer = 0
	var animator := npc.get_node_or_null("Animador")
	if animator != null:
		animator.set(&"sitting", true)
		animator.set(&"look_at_player", false)
	npc.reparent(moto)
	npc.position = Vector3(0, 0.25, -0.3)
	npc.rotation = Vector3.ZERO
	_follow = null
	if moto_sound != null:
		var sound := AudioStreamPlayer3D.new()
		sound.stream = moto_sound
		moto.add_child(sound)
		sound.play()
	await get_tree().create_timer(0.8).timeout
	var tween := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(moto, "global_position", moto.global_position + moto.global_transform.basis.z * MOTO_RIDE, MOTO_TIME)
	await tween.finished
	await get_tree().create_timer(0.3).timeout


func _arrive_or_timeout(npc: Npc, seconds: float) -> void:
	var done := [false]
	var mark := func() -> void: done[0] = true
	npc.arrived.connect(mark, CONNECT_ONE_SHOT)
	var left := seconds
	while not done[0] and left > 0.0:
		await get_tree().process_frame
		left -= get_process_delta_time()
	if npc.arrived.is_connected(mark):
		npc.arrived.disconnect(mark)


func _disband() -> void:
	_active = false
	_remove_group()
	if moya_original and moya_vuelve:
		_set_npc_visible(moya_original, true)


func _remove_group() -> void:
	for extra: Node3D in extras:
		if is_instance_valid(extra):
			extra.queue_free()
	extras.clear()
	for npc: Node in _group.get_children():
		npc.queue_free()


func _set_npc_visible(npc: Npc, value: bool) -> void:
	npc.visible = value
	npc.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED
