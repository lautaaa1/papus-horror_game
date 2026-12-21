class_name ModeloArma
extends RefCounted
## Modelos de las armas hechos con cajas y cilindros, cuadrados como en el CS 1.6.
## El caño apunta a -Z y el origen está en la empuñadura (donde va la mano).

const BLACK: Color = Color(0.08, 0.08, 0.09)
const DARK: Color = Color(0.18, 0.18, 0.2)
const WOOD: Color = Color(0.5, 0.28, 0.13)
const OLIVE: Color = Color(0.36, 0.4, 0.24)
const MUZZLE_NAME: String = "Boca"


static func build(id: StringName) -> Node3D:
	var root := Node3D.new()
	match id:
		&"glock":
			_glock(root)
		&"ak47":
			_ak(root)
		&"awp":
			_awp(root)
	return root


## Punto de donde sale el fogonazo.
static func muzzle(model: Node3D) -> Node3D:
	return model.get_node(MUZZLE_NAME) as Node3D


static func _glock(root: Node3D) -> void:
	_box(root, Vector3(0, 0.075, -0.06), Vector3(0.03, 0.035, 0.19), BLACK)
	_box(root, Vector3(0, 0.045, -0.055), Vector3(0.028, 0.025, 0.17), DARK)
	_box(root, Vector3(0, 0.0, 0.0), Vector3(0.028, 0.1, 0.045), DARK, Vector3(-15, 0, 0))
	_box(root, Vector3(0, 0.025, -0.05), Vector3(0.006, 0.03, 0.04), BLACK)
	_box(root, Vector3(0, 0.097, 0.03), Vector3(0.008, 0.008, 0.01), BLACK)
	_muzzle(root, Vector3(0, 0.075, -0.16))


static func _ak(root: Node3D) -> void:
	_box(root, Vector3(0, 0.06, -0.12), Vector3(0.05, 0.065, 0.3), DARK)
	_box(root, Vector3(0, 0.1, -0.12), Vector3(0.042, 0.02, 0.28), BLACK)
	_box(root, Vector3(0, 0.035, 0.2), Vector3(0.045, 0.075, 0.26), WOOD, Vector3(-6, 0, 0))
	_box(root, Vector3(0, 0.0, 0.0), Vector3(0.035, 0.09, 0.04), WOOD, Vector3(-18, 0, 0))
	_box(root, Vector3(0, 0.06, -0.37), Vector3(0.05, 0.05, 0.2), WOOD)
	_box(root, Vector3(0, 0.1, -0.37), Vector3(0.04, 0.025, 0.18), BLACK)
	_cylinder(root, Vector3(0, 0.07, -0.6), 0.011, 0.3, BLACK)
	_cylinder(root, Vector3(0, 0.1, -0.55), 0.008, 0.2, BLACK)
	_box(root, Vector3(0, 0.1, -0.72), Vector3(0.012, 0.04, 0.012), BLACK)
	for i: int in 3:
		_box(root, Vector3(0, -0.01 - i * 0.055, -0.19 + i * 0.02), Vector3(0.035, 0.065, 0.05), BLACK, Vector3(-12.0 * i, 0, 0))
	_muzzle(root, Vector3(0, 0.07, -0.76))


static func _awp(root: Node3D) -> void:
	_box(root, Vector3(0, 0.05, 0.22), Vector3(0.05, 0.11, 0.3), OLIVE)
	_box(root, Vector3(0, 0.0, 0.0), Vector3(0.04, 0.1, 0.05), OLIVE, Vector3(-15, 0, 0))
	_box(root, Vector3(0, 0.06, -0.12), Vector3(0.055, 0.07, 0.34), OLIVE)
	_box(root, Vector3(0, 0.09, -0.08), Vector3(0.045, 0.03, 0.22), DARK)
	_box(root, Vector3(0, 0.0, -0.13), Vector3(0.03, 0.06, 0.07), DARK)
	_box(root, Vector3(0, 0.05, -0.38), Vector3(0.045, 0.04, 0.2), OLIVE)
	_cylinder(root, Vector3(0, 0.07, -0.72), 0.013, 0.6, DARK)
	_cylinder(root, Vector3(0, 0.07, -1.03), 0.018, 0.06, BLACK)
	_cylinder(root, Vector3(0, 0.155, -0.08), 0.024, 0.32, BLACK)
	_cylinder(root, Vector3(0, 0.155, -0.23), 0.032, 0.05, BLACK)
	_cylinder(root, Vector3(0, 0.155, 0.07), 0.028, 0.05, BLACK)
	_box(root, Vector3(0, 0.125, -0.08), Vector3(0.02, 0.02, 0.06), BLACK)
	_muzzle(root, Vector3(0, 0.07, -1.07))


static func _muzzle(root: Node3D, at: Vector3) -> void:
	var muzzle := Node3D.new()
	muzzle.name = MUZZLE_NAME
	muzzle.position = at
	root.add_child(muzzle)
	var flash := MeshInstance3D.new()
	flash.name = "Fogonazo"
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.07, 0.07, 0.1)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1, 0.8, 0.3)
	material.emission_enabled = true
	material.emission = Color(1, 0.7, 0.2)
	material.emission_energy_multiplier = 4.0
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = material
	flash.mesh = mesh
	flash.rotation.z = PI / 4.0
	flash.visible = false
	muzzle.add_child(flash)


static func _box(root: Node3D, at: Vector3, box_size: Vector3, color: Color, degrees: Vector3 = Vector3.ZERO) -> void:
	var mesh := BoxMesh.new()
	mesh.size = box_size
	mesh.material = _material(color)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.rotation_degrees = degrees
	root.add_child(node)


static func _cylinder(root: Node3D, at: Vector3, radius: float, length: float, color: Color) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	mesh.radial_segments = 8
	mesh.material = _material(color)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = at
	node.rotation.x = PI / 2.0
	root.add_child(node)


static func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.6
	return material
