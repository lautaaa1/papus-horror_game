class_name MapaMirage
extends Node3D
## El sitio A del Mirage (versión chica): CT Spawn, CT, Jungla, Connector con la Ventana, Escalera, Sitio A,
## Tetris, Rampa, Palace y T Spawn. Se arma desde una grilla de celdas de 2 m.
## # pared, . piso, C/T piso de los spawns, b caja baja, B cajas apiladas, w pared con ventana.

const CELL: float = 2.0
const WALL_HEIGHT: float = 4.5
const LOW_BOX: float = 1.1
const WINDOW_BOTTOM: float = 1.1
const WINDOW_TOP: float = 2.4
const GRID: Array[String] = [
	"#################################",
	"######............###############",
	"######............#######TTTTTTT#",
	"######...ww###..#########TTTTTTT#",
	"######......##..#########TTTTTTT#",
	"######......##..#####....TTTBTTT#",
	"#####..b....##..#####....TTTTTTT#",
	"#####.......##.b#####B...TTTTTbT#",
	"#CCCC.......##..#####....TTTTTTT#",
	"#CCCC#####...............TTTTTTT#",
	"#CCbC....................###....#",
	"#CCCC.......Bb.......#######....#",
	"#CCCC...........B...............#",
	"#CCCC...........................#",
	"#CCCC...B............##..b..#####",
	"#CCCC..............B.##.....#####",
	"#####............b...############",
	"#################################",
	"#################################",
]
const ZONES: Array[Dictionary] = [
	{"name": "CT Spawn", "rect": Rect2i(1, 8, 4, 8)},
	{"name": "Connector", "rect": Rect2i(6, 1, 12, 2)},
	{"name": "Ventana", "rect": Rect2i(6, 3, 6, 1)},
	{"name": "Escalera", "rect": Rect2i(14, 3, 2, 6)},
	{"name": "Jungla", "rect": Rect2i(5, 4, 7, 5)},
	{"name": "CT", "rect": Rect2i(5, 10, 5, 7)},
	{"name": "Tetris", "rect": Rect2i(21, 5, 2, 4)},
	{"name": "Rampa", "rect": Rect2i(21, 5, 4, 6)},
	{"name": "Palace", "rect": Rect2i(21, 12, 11, 4)},
	{"name": "T Spawn", "rect": Rect2i(25, 2, 7, 9)},
	{"name": "Sitio A", "rect": Rect2i(10, 9, 11, 8)},
]
const SAND: Color = Color(0.82, 0.71, 0.53)
const FLOOR: Color = Color(0.74, 0.66, 0.5)
const WOOD: Color = Color(0.52, 0.36, 0.19)

var spawns: Array[Vector3] = []
var _astar: AStar3D = AStar3D.new()
var _width: int = 0
var _height: int = 0


func _ready() -> void:
	_height = GRID.size()
	_width = GRID[0].length()
	_build_floor()
	_build_walls()
	_build_navigation()


func cell_center(column: int, row: int) -> Vector3:
	return Vector3((column - _width / 2.0 + 0.5) * CELL, 0, (row - _height / 2.0 + 0.5) * CELL)


func cell_of(at: Vector3) -> Vector2i:
	return Vector2i(floori(at.x / CELL + _width / 2.0), floori(at.z / CELL + _height / 2.0))


func is_walkable(cell: Vector2i) -> bool:
	if cell.x < 0 or cell.y < 0 or cell.x >= _width or cell.y >= _height:
		return false
	return GRID[cell.y][cell.x] in [".", "C", "T"]


## Camino por el piso (centros de celdas) entre dos puntos.
func path(from: Vector3, to: Vector3) -> PackedVector3Array:
	var start := _astar.get_closest_point(from)
	var goal := _astar.get_closest_point(to)
	if start < 0 or goal < 0:
		return PackedVector3Array()
	return _astar.get_point_path(start, goal)


func random_point() -> Vector3:
	var ids := _astar.get_point_ids()
	return _astar.get_point_position(ids[randi() % ids.size()])


func zone_name(at: Vector3) -> String:
	var cell := cell_of(at)
	for zone: Dictionary in ZONES:
		if (zone.rect as Rect2i).has_point(cell):
			return zone.name
	return ""


func _build_floor() -> void:
	var size := Vector3(_width * CELL, 0.2, _height * CELL)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	shape.position.y = -0.1
	body.add_child(shape)
	add_child(body)
	_mesh(self, Vector3(0, -0.099, 0), size, FLOOR)


## Junta las paredes seguidas de cada fila en una sola caja; las celdas encerradas no hacen falta.
func _build_walls() -> void:
	for row: int in _height:
		var start := -1
		for column: int in _width + 1:
			var solid := column < _width and GRID[row][column] == "#" and _touches_floor(column, row)
			if solid and start < 0:
				start = column
			elif not solid and start >= 0:
				_wall_run(start, column - 1, row)
				start = -1
		for column: int in _width:
			var center := cell_center(column, row)
			match GRID[row][column]:
				"b":
					_solid(center + Vector3(0, LOW_BOX / 2.0, 0), Vector3(CELL * 0.8, LOW_BOX, CELL * 0.8), WOOD)
				"B":
					_solid(center + Vector3(0, LOW_BOX / 2.0, 0), Vector3(CELL * 0.85, LOW_BOX, CELL * 0.85), WOOD)
					_solid(center + Vector3(0.1, LOW_BOX * 1.5, -0.1), Vector3(CELL * 0.65, LOW_BOX, CELL * 0.65), WOOD.darkened(0.15))
				"w":
					_solid(center + Vector3(0, WINDOW_BOTTOM / 2.0, 0), Vector3(CELL, WINDOW_BOTTOM, CELL), SAND)
					_solid(center + Vector3(0, (WINDOW_TOP + WALL_HEIGHT) / 2.0, 0), Vector3(CELL, WALL_HEIGHT - WINDOW_TOP, CELL), SAND)
					_mesh(self, center + Vector3(0, WINDOW_BOTTOM + 0.04, 0), Vector3(CELL, 0.08, CELL * 1.05), WOOD)


func _touches_floor(column: int, row: int) -> bool:
	for offset: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(-1, -1), Vector2i(1, -1), Vector2i(-1, 1)]:
		var other := Vector2i(column, row) + offset
		if other.x >= 0 and other.y >= 0 and other.x < _width and other.y < _height and GRID[other.y][other.x] != "#":
			return true
	return false


func _wall_run(first: int, last: int, row: int) -> void:
	var a := cell_center(first, row)
	var b := cell_center(last, row)
	var tint := randf_range(-0.05, 0.05)
	var color := Color(SAND.r + tint, SAND.g + tint, SAND.b + tint)
	_solid((a + b) / 2.0 + Vector3(0, WALL_HEIGHT / 2.0, 0), Vector3((last - first + 1) * CELL, WALL_HEIGHT, CELL), color)


func _build_navigation() -> void:
	for row: int in _height:
		for column: int in _width:
			if not is_walkable(Vector2i(column, row)):
				continue
			_astar.add_point(row * _width + column, cell_center(column, row))
			if GRID[row][column] != "." or (column + row) % 3 == 0:
				spawns.append(cell_center(column, row))
	for row: int in _height:
		for column: int in _width:
			if not is_walkable(Vector2i(column, row)):
				continue
			for offset: Vector2i in [Vector2i(1, 0), Vector2i(0, 1), Vector2i(1, 1), Vector2i(-1, 1)]:
				var other := Vector2i(column, row) + offset
				if not is_walkable(other):
					continue
				if offset.x != 0 and offset.y != 0 and not (is_walkable(Vector2i(column + offset.x, row)) and is_walkable(Vector2i(column, row + offset.y))):
					continue
				_astar.connect_points(row * _width + column, other.y * _width + other.x)


func _solid(center: Vector3, size: Vector3, color: Color) -> void:
	var body := StaticBody3D.new()
	body.position = center
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)
	_mesh(body, Vector3.ZERO, size, color)


func _mesh(parent: Node3D, center: Vector3, size: Vector3, color: Color) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.position = center
	parent.add_child(node)
