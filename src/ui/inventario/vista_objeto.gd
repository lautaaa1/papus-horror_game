class_name VistaObjeto
extends SubViewportContainer
## Un objeto 3D girando solo, en su propio mundo, para mostrarlo en la interfaz.

const SPIN_SPEED: float = 1.2

var _pivot: Node3D
var _camera: Camera3D


func _init() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	add_child(viewport)
	_pivot = Node3D.new()
	viewport.add_child(_pivot)
	_camera = Camera3D.new()
	_camera.fov = 35.0
	viewport.add_child(_camera)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35, 25, 0)
	key.light_energy = 1.4
	viewport.add_child(key)
	var fill := DirectionalLight3D.new()
	fill.rotation_degrees = Vector3(-10, 200, 0)
	fill.light_energy = 0.5
	viewport.add_child(fill)


func show_item(item: ItemData) -> void:
	for child: Node in _pivot.get_children():
		child.queue_free()
	if item.modelo != null:
		_pivot.add_child(item.modelo.instantiate())
	_pivot.rotation = Vector3(deg_to_rad(15), 0, 0)
	_camera.position = Vector3(0, 0.03, item.distancia)
	_camera.rotation = Vector3(-atan2(0.01, item.distancia), 0, 0)


func _process(delta: float) -> void:
	if is_visible_in_tree():
		_pivot.rotate_y(SPIN_SPEED * delta)
