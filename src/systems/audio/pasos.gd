class_name Pasos
extends Node
## Pasos del jugador: suena un paso cada tantos metros caminados, de pasto o de piso según dónde pisa.
## Pasto = cualquier CSGBox3D del nivel con material verde cuya cara de arriba esté bajo los pies.

const GROUND_RAY: float = 0.6
const TOP_TOLERANCE: float = 0.15

@export var body: CharacterBody3D
@export var floor_steps: Array[AudioStream] = []
@export var grass_steps: Array[AudioStream] = []
@export_range(0.3, 2.0, 0.05, "suffix:m") var stride: float = 0.85
@export var pitch_variation: float = 0.08

var _distance: float = 0.0
var _grass_boxes: Array[AABB] = []
var _last_index: int = -1

@onready var _player: AudioStreamPlayer = %Reproductor


func scan(level: Node) -> void:
	_grass_boxes.clear()
	_distance = 0.0
	for node: Node in level.find_children("*", "CSGBox3D", true, false):
		var box := node as CSGBox3D
		if box.operation == CSGShape3D.OPERATION_UNION and _is_green(box.material):
			_grass_boxes.append(box.global_transform * AABB(-box.size / 2.0, box.size))


func _physics_process(delta: float) -> void:
	if not body.is_on_floor():
		return
	var speed := Vector2(body.velocity.x, body.velocity.z).length()
	if speed < 0.1:
		_distance = stride * 0.5
		return
	_distance += speed * delta
	if _distance >= stride:
		_distance = 0.0
		_play_step()


func _play_step() -> void:
	var pool := grass_steps if _on_grass() else floor_steps
	if pool.is_empty():
		return
	var index := randi() % pool.size()
	if pool.size() > 1 and index == _last_index:
		index = (index + 1) % pool.size()
	_last_index = index
	_player.stream = pool[index]
	_player.pitch_scale = 1.0 + randf_range(-pitch_variation, pitch_variation)
	_player.play()


func _on_grass() -> bool:
	var from := body.global_position + Vector3.UP * 0.2
	var query := PhysicsRayQueryParameters3D.create(from, from + Vector3.DOWN * GROUND_RAY, 1)
	var hit := body.get_world_3d().direct_space_state.intersect_ray(query)
	if hit.is_empty():
		return false
	var point: Vector3 = hit.position
	for box: AABB in _grass_boxes:
		var top := box.end.y
		if absf(point.y - top) < TOP_TOLERANCE and point.x >= box.position.x and point.x <= box.end.x and point.z >= box.position.z and point.z <= box.end.z:
			return true
	return false


func _is_green(material: Material) -> bool:
	var standard := material as StandardMaterial3D
	if standard == null:
		return false
	var c := standard.albedo_color
	return c.g > c.r * 1.15 and c.g > c.b * 1.15
