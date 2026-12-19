@tool
class_name Gorra
extends MeshInstance3D

# Cabeza del maniquí relativa al hueso Head (mismas medidas que tools/pintado/comun.py)
const HEAD_CENTER: Vector3 = Vector3(0.0, 0.135, -0.005)
const HEAD_RADII: Vector3 = Vector3(0.135, 0.165, 0.14)
# Distribución de la UV (igual que tools/pintado/accesorios/gorra_gap.py)
const COPA_V: float = 0.6
const VISERA_V0: float = 0.65

@export var cap_texture: Texture2D:
	set(value):
		cap_texture = value
		_rebuild()
@export_range(1.0, 1.3, 0.01) var dome_scale: float = 1.03:
	set(value):
		dome_scale = value
		_rebuild()
@export_range(-0.1, 0.15, 0.005, "suffix:m") var rim_front: float = 0.05:
	set(value):
		rim_front = value
		_rebuild()
@export_range(-0.15, 0.1, 0.005, "suffix:m") var rim_back: float = -0.06:
	set(value):
		rim_back = value
		_rebuild()
@export_range(0.02, 0.15, 0.005, "suffix:m") var visor_length: float = 0.085:
	set(value):
		visor_length = value
		_rebuild()
@export_range(0.3, 1.5, 0.01, "suffix:rad") var visor_half_angle: float = 0.95:
	set(value):
		visor_half_angle = value
		_rebuild()
@export_range(-0.5, 0.5, 0.01, "suffix:rad") var visor_tilt: float = 0.15:
	set(value):
		visor_tilt = value
		_rebuild()
@export_range(0.0, 0.08, 0.001, "suffix:m") var visor_curve: float = 0.025:
	set(value):
		visor_curve = value
		_rebuild()
@export_range(8, 64, 1) var segments: int = 32:
	set(value):
		segments = value
		_rebuild()


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_node_ready():
		return
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	_add_dome(st)
	_add_visor(st)
	mesh = st.commit()
	var material := material_override as StandardMaterial3D
	if material:
		material.albedo_texture = cap_texture


func _add_dome(st: SurfaceTool) -> void:
	var rings := _rings()
	for i in segments:
		for j in rings:
			var quad := [
				_dome_point(i, j), _dome_point(i + 1, j),
				_dome_point(i + 1, j + 1), _dome_point(i, j + 1),
			]
			_add_quad(st, quad)


func _dome_point(i: int, j: int) -> Dictionary:
	var phi := TAU * float(i) / segments - PI
	var rim_y := lerpf(rim_back, rim_front, (cos(phi) + 1.0) / 2.0)
	var radii := HEAD_RADII * dome_scale
	var theta_rim := acos(clampf(rim_y / radii.y, -1.0, 1.0))
	var theta := theta_rim * float(j) / _rings()
	var dir := Vector3(sin(theta) * sin(phi), cos(theta), sin(theta) * cos(phi))
	return {
		"pos": HEAD_CENTER + dir * radii,
		"normal": (dir / radii).normalized(),
		"uv": Vector2(0.5 + phi / TAU, COPA_V * float(j) / _rings()),
	}


func _add_visor(st: SurfaceTool) -> void:
	var steps := _rings()
	for i in steps:
		var quad := [
			_visor_point(i, 0.0), _visor_point(i + 1, 0.0),
			_visor_point(i + 1, 1.0), _visor_point(i, 1.0),
		]
		_add_quad(st, quad)


func _visor_point(i: int, t: float) -> Dictionary:
	var a := lerpf(-visor_half_angle, visor_half_angle, float(i) / _rings())
	var radii := HEAD_RADII * dome_scale
	var theta_rim := acos(clampf(lerpf(rim_back, rim_front, (cos(a) + 1.0) / 2.0) / radii.y, -1.0, 1.0))
	var dir := Vector3(sin(theta_rim) * sin(a), cos(theta_rim), sin(theta_rim) * cos(a))
	var out := Vector3(sin(a), -sin(visor_tilt), cos(a)).normalized()
	var droop := Vector3.DOWN * visor_curve * pow(sin(a) / sin(visor_half_angle), 2.0) * t
	return {
		"pos": HEAD_CENTER + dir * radii + out * visor_length * t + droop,
		"normal": Vector3.UP,
		"uv": Vector2(0.5 + a / (2.0 * visor_half_angle) * 0.9, lerpf(VISERA_V0, 1.0, t)),
	}


func _rings() -> int:
	return floori(segments / 2.0)


func _add_quad(st: SurfaceTool, quad: Array) -> void:
	for k in [0, 2, 1, 0, 3, 2]:
		var v: Dictionary = quad[k]
		st.set_normal(v.normal)
		st.set_uv(v.uv)
		st.add_vertex(v.pos)
