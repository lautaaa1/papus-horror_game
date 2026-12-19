@tool
class_name Anteojos
extends CSGCombiner3D

# Cabeza del maniquí relativa al hueso Head (mismas medidas que tools/pintado/comun.py)
const HEAD_CENTER: Vector3 = Vector3(0.0, 0.135, -0.005)
const HEAD_RADII: Vector3 = Vector3(0.135, 0.165, 0.14)
# Con la cara estilo PES (campo "recorte" del JSON) los ojos quedan a 1,67 m del maniquí base;
# la lente va un poco más abajo para que el marco quede bajo las cejas y apoye en la nariz
const PES_EYE_HEIGHT: float = 0.155

@export_range(0.0, 0.3, 0.001, "suffix:m") var eye_height: float = PES_EYE_HEIGHT:
	set(value):
		eye_height = value
		_rebuild()
## Distancia del centro de la cara al centro de cada lente (sale de la foto: medio espacio entre ojos / escala).
@export_range(0.02, 0.12, 0.001, "suffix:m") var lens_offset: float = 0.06:
	set(value):
		lens_offset = value
		_rebuild()
@export var lens_size: Vector2 = Vector2(0.065, 0.045):
	set(value):
		lens_size = value
		_rebuild()
@export_range(0.002, 0.02, 0.001, "suffix:m") var frame_width: float = 0.005:
	set(value):
		frame_width = value
		_rebuild()
@export_range(0.0, 0.05, 0.001, "suffix:m") var face_gap: float = 0.012:
	set(value):
		face_gap = value
		_rebuild()
@export_range(0.05, 0.25, 0.005, "suffix:m") var temple_length: float = 0.14:
	set(value):
		temple_length = value
		_rebuild()


func _ready() -> void:
	_rebuild()


func _rebuild() -> void:
	if not is_node_ready():
		return
	for child in get_children():
		child.queue_free()
	var k := sqrt(maxf(0.0, 1.0 - pow((eye_height - HEAD_CENTER.y) / HEAD_RADII.y, 2.0)))
	var radii := Vector2(HEAD_RADII.x, HEAD_RADII.z) * k
	for side: float in [-1.0, 1.0]:
		var lens := _surface_point(side * lens_offset, radii)
		var yaw := atan2(lens.x / (radii.x * radii.x), (lens.z - HEAD_CENTER.z) / (radii.y * radii.y))
		var rot := Basis(Vector3.UP, yaw)
		_add_box(lens, rot, Vector3(lens_size.x, lens_size.y, frame_width), CSGShape3D.OPERATION_UNION)
		var hole := Vector3(lens_size.x - 2.0 * frame_width, lens_size.y - 2.0 * frame_width, frame_width * 4.0)
		_add_box(lens, rot, hole, CSGShape3D.OPERATION_SUBTRACTION)
		var outer := lens + rot.x * side * lens_size.x / 2.0
		var temple_x := side * (radii.x + face_gap)
		var hinge := Vector3(temple_x, eye_height, outer.z)
		_add_bar(outer, hinge)
		_add_bar(hinge, hinge - Vector3(0.0, 0.0, temple_length))
	var inner_l := _surface_point(-lens_offset, radii) + Vector3(lens_size.x / 2.0, 0.0, 0.0)
	var inner_r := _surface_point(lens_offset, radii) - Vector3(lens_size.x / 2.0, 0.0, 0.0)
	_add_bar(inner_l, inner_r)


func _surface_point(x: float, radii: Vector2) -> Vector3:
	var z := HEAD_CENTER.z + radii.y * sqrt(maxf(0.0, 1.0 - pow(x / radii.x, 2.0)))
	return Vector3(x, eye_height, z + face_gap)


func _add_box(pos: Vector3, rot: Basis, size: Vector3, operation: CSGShape3D.Operation) -> void:
	var box := CSGBox3D.new()
	box.size = size
	box.transform = Transform3D(rot, pos)
	box.operation = operation
	add_child(box)


func _add_bar(from: Vector3, to: Vector3) -> void:
	var length := from.distance_to(to)
	if length < 0.001:
		return
	var forward := (to - from) / length
	var rot := Basis.looking_at(forward, Vector3.UP)
	_add_box((from + to) / 2.0, rot, Vector3(frame_width, frame_width, length), CSGShape3D.OPERATION_UNION)
