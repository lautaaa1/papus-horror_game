class_name NpcAnimator
extends Node
## Animación por código del maniquí: respiración, mirar al jugador y caminar.
## Los ángulos se dan en el espacio del modelo (mira hacia +Z) y se pasan al espacio de cada hueso.

const SPINE: StringName = &"Spine"
const CHEST: StringName = &"Chest"
const NECK: StringName = &"Neck"
const HEAD: StringName = &"Head"
const LEFT_UPPER_LEG: StringName = &"LeftUpperLeg"
const RIGHT_UPPER_LEG: StringName = &"RightUpperLeg"
const LEFT_LOWER_LEG: StringName = &"LeftLowerLeg"
const RIGHT_LOWER_LEG: StringName = &"RightLowerLeg"
const LEFT_UPPER_ARM: StringName = &"LeftUpperArm"
const RIGHT_UPPER_ARM: StringName = &"RightUpperArm"
const ANIMATED_BONES: Array[StringName] = [
	SPINE, CHEST, NECK, HEAD, LEFT_UPPER_LEG, RIGHT_UPPER_LEG,
	LEFT_LOWER_LEG, RIGHT_LOWER_LEG, LEFT_UPPER_ARM, RIGHT_UPPER_ARM,
]
const NECK_SHARE: float = 0.4
const WALK_BLEND_SPEED: float = 4.0

@export var skeleton: Skeleton3D
## Si tiene cuerpo, camina según su velocidad. Sin cuerpo (vista previa del avatar) solo respira.
@export var body: CharacterBody3D
@export var look_at_player: bool = true
## Sentado manejando: piernas dobladas y brazos al volante.
@export var sitting: bool = false
## 0 a 1: estira los brazos hacia adelante aunque esté parado (por ejemplo, para inflar un globo).
@export_range(0.0, 1.0, 0.01) var reach: float = 0.0
## Cuánto se inclina hacia adelante parado (por ejemplo, apoyado en la mesa de pool).
@export_range(0.0, 60.0, 1.0, "suffix:°") var lean: float = 0.0
## 0 a 1: corre (pasos y brazos más largos, inclinado hacia adelante).
@export_range(0.0, 1.0, 0.01) var run: float = 0.0
## 0 a 1: brazo derecho levantado arriba de la cabeza (por ejemplo, con un cuchillo).
@export_range(0.0, 1.0, 0.01) var knife_arm: float = 0.0
## 0 a 1: los dos brazos arriba (por ejemplo, saltando en el boliche).
@export_range(0.0, 1.0, 0.01) var arms_up: float = 0.0

@export_group("Respiración")
@export var breath_speed: float = 1.7
@export_range(0.0, 10.0, 0.1, "suffix:°") var breath_angle: float = 1.5
@export var sway_speed: float = 0.55
@export_range(0.0, 10.0, 0.1, "suffix:°") var sway_angle: float = 1.2

@export_group("Mirar")
@export_range(0.5, 10.0, 0.1, "suffix:m") var look_distance: float = 4.0
@export_range(0.0, 90.0, 1.0, "suffix:°") var max_yaw: float = 70.0
@export_range(0.0, 60.0, 1.0, "suffix:°") var max_pitch: float = 25.0
@export var look_speed: float = 5.0
## Hasta cuántos grados más allá de max_yaw se da cuenta de que lo estás mirando.
@export_range(0.0, 90.0, 1.0, "suffix:°") var look_margin: float = 30.0

@export_group("Caminar")
@export_range(0.05, 1.0, 0.01, "suffix:m/s") var min_walk_speed: float = 0.1
@export_range(0.3, 3.0, 0.05, "suffix:m") var stride_length: float = 1.1
@export_range(0.0, 60.0, 1.0, "suffix:°") var leg_angle: float = 26.0
@export_range(0.0, 80.0, 1.0, "suffix:°") var knee_angle: float = 38.0
@export_range(0.0, 60.0, 1.0, "suffix:°") var arm_angle: float = 20.0

@export_group("Sentado")
@export_range(0.0, 120.0, 1.0, "suffix:°") var sit_thigh_angle: float = 90.0
@export_range(0.0, 120.0, 1.0, "suffix:°") var sit_knee_angle: float = 80.0
@export_range(0.0, 120.0, 1.0, "suffix:°") var sit_arm_angle: float = 75.0
@export_range(0.0, 45.0, 1.0, "suffix:°") var sit_arm_inward: float = 8.0
@export_range(0.0, 30.0, 1.0, "suffix:°") var sit_lean_back: float = 10.0

var _bone: Dictionary[StringName, int] = {}
var _base: Dictionary[StringName, Quaternion] = {}
var _parent_rest: Dictionary[StringName, Quaternion] = {}
var _time: float = 0.0
## Velocidad a mano (m/s) para muñecos sin cuerpo físico (la gente del boliche). Menor que cero: usa el cuerpo.
var speed_override: float = -1.0
var _phase: float = 0.0
var _walk_blend: float = 0.0
var _yaw: float = 0.0
var _pitch: float = 0.0


func _ready() -> void:
	for bone_name: StringName in ANIMATED_BONES:
		var index := skeleton.find_bone(bone_name)
		if index < 0:
			push_warning("NpcAnimator: el esqueleto no tiene el hueso %s" % bone_name)
			continue
		_bone[bone_name] = index
		_base[bone_name] = skeleton.get_bone_pose_rotation(index)
		var parent := skeleton.get_bone_parent(index)
		_parent_rest[bone_name] = skeleton.get_bone_global_rest(parent).basis.get_rotation_quaternion() if parent >= 0 else Quaternion.IDENTITY
	_time = randf() * TAU


func _process(delta: float) -> void:
	_time += delta
	_update_walk(delta)
	_update_look(delta)
	_apply_pose()


func _update_walk(delta: float) -> void:
	var speed := 0.0
	if speed_override >= 0.0:
		speed = speed_override
	elif body != null:
		speed = Vector2(body.velocity.x, body.velocity.z).length()
	var target := 1.0 if speed > min_walk_speed else 0.0
	_walk_blend = move_toward(_walk_blend, target, WALK_BLEND_SPEED * delta)
	_phase = fmod(_phase + speed / stride_length * TAU * delta, TAU)


func _update_look(delta: float) -> void:
	var target_yaw := 0.0
	var target_pitch := 0.0
	var camera := get_viewport().get_camera_3d()
	if look_at_player and camera != null:
		var head := skeleton.global_transform * skeleton.get_bone_global_pose(_bone[HEAD]).origin
		var to_camera := camera.global_position - head
		if to_camera.length() < look_distance:
			var local := skeleton.global_basis.inverse() * to_camera
			var yaw := atan2(local.x, local.z)
			if absf(yaw) < deg_to_rad(max_yaw + look_margin):
				target_yaw = clampf(yaw, -deg_to_rad(max_yaw), deg_to_rad(max_yaw))
				target_pitch = clampf(atan2(local.y, Vector2(local.x, local.z).length()), -deg_to_rad(max_pitch), deg_to_rad(max_pitch))
	var weight := 1.0 - exp(-look_speed * delta)
	_yaw = lerp_angle(_yaw, target_yaw, weight)
	_pitch = lerpf(_pitch, target_pitch, weight)


func _apply_pose() -> void:
	var breath := sin(_time * breath_speed) * deg_to_rad(breath_angle)
	var sway := sin(_time * sway_speed) * deg_to_rad(sway_angle)
	var step := sin(_phase) * _walk_blend
	var knee_left := maxf(0.0, -cos(_phase)) * _walk_blend
	var knee_right := maxf(0.0, cos(_phase)) * _walk_blend
	var sit := 1.0 if sitting else 0.0
	var thigh := -deg_to_rad(sit_thigh_angle) * sit
	var knee := deg_to_rad(sit_knee_angle) * sit
	var arms := maxf(sit, reach)
	var arm := Quaternion(Vector3.RIGHT, -deg_to_rad(sit_arm_angle) * arms)
	var inward := deg_to_rad(sit_arm_inward) * arms
	var legs := deg_to_rad(leg_angle) * (1.0 + 0.9 * run)
	var knees := deg_to_rad(knee_angle) * (1.0 + 0.8 * run)
	var swing := deg_to_rad(arm_angle) * (1.0 + 1.6 * run)
	_rotate(SPINE, Quaternion(Vector3.RIGHT, deg_to_rad(lean + 14.0 * run) - deg_to_rad(sit_lean_back) * sit) * Quaternion(Vector3.FORWARD, sway))
	_rotate(CHEST, Quaternion(Vector3.RIGHT, breath))
	_rotate(NECK, _look_rotation(NECK_SHARE))
	_rotate(HEAD, _look_rotation(1.0 - NECK_SHARE) * Quaternion(Vector3.RIGHT, -breath * 0.5))
	_rotate(LEFT_UPPER_LEG, Quaternion(Vector3.RIGHT, thigh - step * legs))
	_rotate(RIGHT_UPPER_LEG, Quaternion(Vector3.RIGHT, thigh + step * legs))
	_rotate(LEFT_LOWER_LEG, Quaternion(Vector3.RIGHT, knee + knee_left * knees))
	_rotate(RIGHT_LOWER_LEG, Quaternion(Vector3.RIGHT, knee + knee_right * knees))
	var left_arm := Quaternion(Vector3.UP, -inward) * arm * Quaternion(Vector3.RIGHT, step * swing)
	var both_up := Quaternion(Vector3.RIGHT, -deg_to_rad(160.0))
	_rotate(LEFT_UPPER_ARM, left_arm.slerp(both_up, arms_up))
	var right_arm := Quaternion(Vector3.UP, inward) * arm * Quaternion(Vector3.RIGHT, -step * swing)
	var raised := Quaternion(Vector3.RIGHT, -deg_to_rad(165.0)) * Quaternion(Vector3.RIGHT, sin(_time * 9.0) * 0.12 * run)
	_rotate(RIGHT_UPPER_ARM, right_arm.slerp(both_up, arms_up).slerp(raised, knife_arm))


func _look_rotation(share: float) -> Quaternion:
	return Quaternion(Vector3.UP, _yaw * share) * Quaternion(Vector3.RIGHT, -_pitch * share)


## Aplica una rotación dada en el espacio del modelo sobre la pose base del hueso.
func _rotate(bone_name: StringName, model_rotation: Quaternion) -> void:
	if not _bone.has(bone_name):
		return
	var parent := _parent_rest[bone_name]
	var local := parent.inverse() * model_rotation * parent
	skeleton.set_bone_pose_rotation(_bone[bone_name], local * _base[bone_name])
