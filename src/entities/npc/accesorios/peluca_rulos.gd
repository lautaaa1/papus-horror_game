@tool
class_name PelucaRulos
extends MultiMeshInstance3D

# Cabeza del maniquí relativa al hueso Head (mismas medidas que tools/pintado/comun.py)
const HEAD_CENTER: Vector3 = Vector3(0.0, 0.135, -0.005)
const HEAD_RADII: Vector3 = Vector3(0.135, 0.165, 0.14)
const GOLDEN_ANGLE: float = 2.399963229728653

@export_range(50, 1000, 1) var sample_count: int = 260:
	set(value):
		sample_count = value
		_rebuild()
@export_range(0.005, 0.1, 0.001, "suffix:m") var curl_radius: float = 0.03:
	set(value):
		curl_radius = value
		_rebuild()
@export_range(0.0, 0.9, 0.01) var size_jitter: float = 0.25:
	set(value):
		size_jitter = value
		_rebuild()
@export_range(-1.0, 1.0, 0.01) var hairline_front: float = 0.3:
	set(value):
		hairline_front = value
		_rebuild()
@export_range(0.0, 2.0, 0.01) var hairline_drop: float = 0.95:
	set(value):
		hairline_drop = value
		_rebuild()
@export_range(0.0, 1.0, 0.01) var push_out: float = 0.5:
	set(value):
		push_out = value
		_rebuild()
@export var random_seed: int = 14:
	set(value):
		random_seed = value
		_rebuild()


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_node_ready():
		return
	var rng := RandomNumberGenerator.new()
	rng.seed = random_seed
	var transforms: Array[Transform3D] = []
	for i in sample_count:
		var dir := _fibonacci_point(i)
		if dir.y < _hairline(dir):
			continue
		var radius := curl_radius * (1.0 + size_jitter * rng.randf_range(-1.0, 1.0))
		var normal := (dir / HEAD_RADII).normalized()
		var origin := HEAD_CENTER + dir * HEAD_RADII + normal * radius * push_out
		transforms.append(Transform3D(Basis.from_scale(Vector3.ONE * radius), origin))
	multimesh.instance_count = transforms.size()
	for i in transforms.size():
		multimesh.set_instance_transform(i, transforms[i])


func _fibonacci_point(index: int) -> Vector3:
	var y := 1.0 - 2.0 * (index + 0.5) / sample_count
	var ring := sqrt(1.0 - y * y)
	var angle := GOLDEN_ANGLE * index
	return Vector3(cos(angle) * ring, y, sin(angle) * ring)


# Más alta en la frente y más baja en la nuca, como la línea del pelo pintada en la textura
func _hairline(dir: Vector3) -> float:
	var phi := atan2(dir.x, dir.z)
	return hairline_front - hairline_drop * (1.0 - cos(phi)) / 2.0
