class_name BosqueMapa
extends Node3D
## El bosque de la pesadilla: oscuro, enorme, lleno de árboles, con lugares del grupo donde aparecen las moñadas.

const SIZE: float = 360.0
const TREES: int = 5200
const TREE_GAP: float = 2.2
const LANDMARK_CLEAR: float = 7.0
const SPAWN_CLEAR: float = 6.0
const GROUND: Color = Color(0.09, 0.1, 0.07)
const BARK: Color = Color(0.16, 0.12, 0.09)
const LEAVES: Color = Color(0.06, 0.1, 0.06)

## Lugares fijos del bosque: nombre, posición y qué se arma ahí.
const LANDMARKS: Array[Dictionary] = [
	{"name": "La 110 del Moya", "at": Vector2(-95, -80), "kind": &"moto"},
	{"name": "El auto de la Celia", "at": Vector2(90, -100), "kind": &"auto"},
	{"name": "El Golem", "at": Vector2(-120, 45), "kind": &"golem"},
	{"name": "El banco de Racing", "at": Vector2(25, -30), "kind": &"banco"},
	{"name": "El tanque", "at": Vector2(130, 20), "kind": &"tanque"},
	{"name": "El contenedor", "at": Vector2(-35, 120), "kind": &"contenedor"},
	{"name": "La carpa", "at": Vector2(60, 110), "kind": &"carpa"},
	{"name": "El fogón", "at": Vector2(-70, -10), "kind": &"fogon"},
	{"name": "La autobomba vieja", "at": Vector2(145, -145), "kind": &"autobomba"},
	{"name": "El cartel de la FaMAF", "at": Vector2(-145, -145), "kind": &"cartel"},
	{"name": "La casilla", "at": Vector2(0, 150), "kind": &"casilla"},
	{"name": "La pared de PABLO", "at": Vector2(110, 75), "kind": &"pared"},
	{"name": "La otra carpa", "at": Vector2(-150, 130), "kind": &"carpa"},
	{"name": "El contenedor del fondo", "at": Vector2(150, 150), "kind": &"contenedor"},
	{"name": "La casilla vieja", "at": Vector2(-20, -150), "kind": &"casilla"},
	{"name": "El fogón apagado", "at": Vector2(70, 30), "kind": &"fogon"},
]

var spawn: Vector3 = Vector3(0, 0, 8)
var note_spots: Array[Transform3D] = []


func _ready() -> void:
	_build_ground()
	for landmark: Dictionary in LANDMARKS:
		_build_landmark(landmark)
	_build_trees()
	_build_fence()


func _build_ground() -> void:
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(SIZE + 20, 1, SIZE + 20)
	shape.shape = box
	shape.position.y = -0.5
	body.add_child(shape)
	add_child(body)
	_mesh(self, Vector3(0, -0.05, 0), Vector3(SIZE + 20, 0.1, SIZE + 20), GROUND)


## Árboles con MultiMesh (rápido) y un cilindro de choque por árbol.
func _build_trees() -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.18
	trunk.bottom_radius = 0.28
	trunk.height = 7.0
	trunk.radial_segments = 6
	trunk.material = _material(BARK)
	var crown := CylinderMesh.new()
	crown.top_radius = 0.0
	crown.bottom_radius = 1.9
	crown.height = 5.0
	crown.radial_segments = 7
	crown.material = _material(LEAVES)
	var trunks := _multimesh(trunk)
	var crowns := _multimesh(crown)
	var placed: Array[Vector2] = []
	var tries := 0
	while placed.size() < TREES and tries < TREES * 6:
		tries += 1
		var at := Vector2(randf_range(-SIZE / 2.0, SIZE / 2.0), randf_range(-SIZE / 2.0, SIZE / 2.0))
		if at.distance_to(Vector2(spawn.x, spawn.z)) < SPAWN_CLEAR or _near_landmark(at) or _near_tree(at, placed):
			continue
		placed.append(at)
	trunks.multimesh.instance_count = placed.size()
	crowns.multimesh.instance_count = placed.size()
	var body := StaticBody3D.new()
	add_child(body)
	var shape := CylinderShape3D.new()
	shape.radius = 0.3
	shape.height = 4.0
	for i: int in placed.size():
		var scale := randf_range(0.8, 1.4)
		var yaw := Basis(Vector3.UP, randf() * TAU).scaled(Vector3.ONE * scale)
		trunks.multimesh.set_instance_transform(i, Transform3D(yaw, Vector3(placed[i].x, 3.5 * scale, placed[i].y)))
		crowns.multimesh.set_instance_transform(i, Transform3D(yaw, Vector3(placed[i].x, 7.5 * scale, placed[i].y)))
		var collider := CollisionShape3D.new()
		collider.shape = shape
		collider.position = Vector3(placed[i].x, 2.0, placed[i].y)
		body.add_child(collider)


func _multimesh(mesh: Mesh) -> MultiMeshInstance3D:
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = MultiMesh.new()
	instance.multimesh.transform_format = MultiMesh.TRANSFORM_3D
	instance.multimesh.mesh = mesh
	add_child(instance)
	return instance


func _near_landmark(at: Vector2) -> bool:
	for landmark: Dictionary in LANDMARKS:
		if at.distance_to(landmark.at) < LANDMARK_CLEAR:
			return true
	return false


func _near_tree(at: Vector2, placed: Array[Vector2]) -> bool:
	for other: Vector2 in placed:
		if at.distance_squared_to(other) < TREE_GAP * TREE_GAP:
			return true
	return false


## Alambrado alrededor: no se puede salir del bosque.
func _build_fence() -> void:
	var half := SIZE / 2.0 + 4.0
	for side: Vector3 in [Vector3(half, 0, 0), Vector3(-half, 0, 0), Vector3(0, 0, half), Vector3(0, 0, -half)]:
		var along_x := is_zero_approx(side.x)
		var size := Vector3(SIZE + 10, 3.0, 0.3) if along_x else Vector3(0.3, 3.0, SIZE + 10)
		_solid(side + Vector3(0, 1.5, 0), size, Color(0.2, 0.2, 0.2))


## Cada lugar tiene su forma y un lugar donde queda pegada la moñada (mirando hacia afuera).
func _build_landmark(landmark: Dictionary) -> void:
	var root := Node3D.new()
	root.position = Vector3(landmark.at.x, 0, landmark.at.y)
	root.rotation.y = randf() * TAU
	add_child(root)
	var note_at := Vector3(0, 1.2, 1.0)
	match landmark.kind:
		&"moto":
			_solid_in(root, Vector3(0, 0.45, 0), Vector3(0.3, 0.5, 1.6), Color(0.05, 0.05, 0.05), Vector3(0, 0, 70))
			_solid_in(root, Vector3(0.5, 0.35, 0.7), Vector3(0.12, 0.7, 0.7), Color(0.1, 0.1, 0.1))
			note_at = Vector3(0, 0.8, 1.2)
		&"auto", &"golem":
			var color := Color(0.5, 0.48, 0.42) if landmark.kind == &"auto" else Color(0.35, 0.3, 0.25)
			_solid_in(root, Vector3(0, 0.7, 0), Vector3(1.8, 0.9, 4.0), color)
			_solid_in(root, Vector3(0, 1.45, -0.2), Vector3(1.6, 0.6, 2.0), color.darkened(0.2))
			if landmark.kind == &"golem":
				_label(root, "EL GOLEM", Vector3(0, 1.0, 2.02), 0.006)
			note_at = Vector3(0, 1.0, 2.05)
		&"banco":
			_solid_in(root, Vector3(0, 0.45, 0), Vector3(2.0, 0.08, 0.5), Color(0.35, 0.5, 0.75))
			_solid_in(root, Vector3(0, 0.8, -0.25), Vector3(2.0, 0.5, 0.08), Color(0.9, 0.9, 0.9))
			note_at = Vector3(0, 0.85, -0.2)
		&"tanque":
			_cylinder_in(root, Vector3(0, 2.0, 0), 1.6, 4.0, Color(0.4, 0.42, 0.45))
			note_at = Vector3(0, 1.3, 1.62)
		&"contenedor":
			_solid_in(root, Vector3(0, 1.3, 0), Vector3(2.4, 2.6, 6.0), Color(0.5, 0.15, 0.1))
			note_at = Vector3(0, 1.3, 3.02)
		&"carpa":
			_solid_in(root, Vector3(0, 0.8, 0), Vector3(2.4, 1.6, 2.4), Color(0.2, 0.35, 0.2), Vector3(0, 45, 0))
			note_at = Vector3(0, 0.7, 1.75)
		&"fogon":
			for i: int in 6:
				var angle := TAU * i / 6.0
				_solid_in(root, Vector3(cos(angle), 0.15, sin(angle)), Vector3(0.4, 0.3, 0.4), Color(0.3, 0.3, 0.3))
			_solid_in(root, Vector3(1.8, 0.25, 0), Vector3(0.5, 0.5, 1.6), BARK)
			note_at = Vector3(1.8, 0.52, 0)
		&"autobomba":
			_solid_in(root, Vector3(0, 1.4, 0), Vector3(2.4, 2.8, 7.0), Color(0.55, 0.08, 0.06))
			note_at = Vector3(0, 1.2, 3.52)
		&"cartel":
			_solid_in(root, Vector3(-1.2, 1.2, 0), Vector3(0.12, 2.4, 0.12), Color(0.3, 0.3, 0.3))
			_solid_in(root, Vector3(1.2, 1.2, 0), Vector3(0.12, 2.4, 0.12), Color(0.3, 0.3, 0.3))
			_solid_in(root, Vector3(0, 2.2, 0), Vector3(3.0, 1.0, 0.08), Color(0.15, 0.25, 0.5))
			_label(root, "FaMAF", Vector3(0, 2.25, 0.05), 0.012)
			note_at = Vector3(1.2, 1.3, 0.08)
		&"casilla":
			_solid_in(root, Vector3(0, 1.3, 0), Vector3(3.0, 2.6, 3.0), Color(0.45, 0.38, 0.3))
			note_at = Vector3(0, 1.4, 1.52)
		&"pared":
			_solid_in(root, Vector3(0, 1.5, 0), Vector3(5.0, 3.0, 0.4), Color(0.4, 0.38, 0.35))
			_label(root, "PABLO PABLO PABLO", Vector3(0, 2.2, 0.21), 0.01, Color(0.5, 0.05, 0.05))
			note_at = Vector3(0, 1.3, 0.22)
	note_spots.append(root.transform * Transform3D(Basis.IDENTITY, note_at))


func _label(parent: Node3D, text: String, at: Vector3, pixel: float, color: Color = Color(0.85, 0.85, 0.85)) -> void:
	var label := Label3D.new()
	label.text = text
	label.position = at
	label.pixel_size = pixel
	label.font_size = 48
	label.modulate = color
	label.outline_size = 0
	parent.add_child(label)


func _solid(center: Vector3, size: Vector3, color: Color) -> void:
	var root := Node3D.new()
	add_child(root)
	_solid_in(root, center, size, color)


func _solid_in(parent: Node3D, center: Vector3, size: Vector3, color: Color, degrees: Vector3 = Vector3.ZERO) -> void:
	var body := StaticBody3D.new()
	body.position = center
	body.rotation_degrees = degrees
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	parent.add_child(body)
	_mesh(body, Vector3.ZERO, size, color)


func _cylinder_in(parent: Node3D, center: Vector3, radius: float, height: float, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = center
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = radius
	cylinder.height = height
	shape.shape = cylinder
	body.add_child(shape)
	parent.add_child(body)
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	mesh.material = _material(color)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	body.add_child(node)


func _mesh(parent: Node3D, center: Vector3, size: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh.material = _material(color)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = center
	parent.add_child(node)


func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material
