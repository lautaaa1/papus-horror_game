class_name Multitud
extends Node3D
## Gente del boliche: aparecen al azar en un área, cada uno con su ropa y su forma de bailar, al ritmo de la música.
## huir() los hace correr por la ruta hasta afuera, donde desaparecen (el apagón).

signal se_fueron

enum Baile { SALTO, BALANCEO, PUNO, GIRO, CABECEO }

const AVATAR_SCENE: PackedScene = preload("res://src/entities/avatar/avatar.tscn")
const OPCIONES: AvatarOpciones = preload("res://src/entities/avatar/avatar_opciones.tres")
## Peinados que se usan en la gente (los rulos quedan raros de lejos y en grupo).
const PEINADOS: Array[int] = [AvatarData.PeloEstilo.RAPADO, AvatarData.PeloEstilo.CORTO, AvatarData.PeloEstilo.LARGO, AvatarData.PeloEstilo.GORRA]

@export var cantidad: int = 40
## Tamaño del área (x, z) alrededor del nodo.
@export var area: Vector2 = Vector2(10, 12)
## Lugares (locales) donde no se para nadie, con su radio en w (por ejemplo, la mesa del DJ).
@export var huecos: Array[Vector4] = []
## Hacia dónde miran casi todos (punto local). Si es cero, miran para cualquier lado.
@export var mirar_a: Vector3 = Vector3.ZERO
## Segundos entre golpe y golpe de la música.
@export var golpe: float = 0.451
## Qué tan movidos están (1 = la pista, menos = la barra).
@export_range(0.0, 1.0) var energia: float = 1.0
@export var semilla: int = 264
## Camino por el que se van cuando huyen. En el primer punto se abren un poco; en el último desaparecen.
@export var ruta: Array[Marker3D] = []

var bailando: bool = true
var _gente: Array[Dictionary] = []
var _time: float = 0.0
var _huyendo: bool = false


func _ready() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla
	var placed: Array[Vector3] = []
	var tries := 0
	while placed.size() < cantidad and tries < cantidad * 40:
		tries += 1
		var at := Vector3(rng.randf_range(-area.x, area.x) / 2.0, 0, rng.randf_range(-area.y, area.y) / 2.0)
		if _too_close(at, placed):
			continue
		placed.append(at)
		_spawn(at, rng)


func _too_close(at: Vector3, placed: Array[Vector3]) -> bool:
	for hole: Vector4 in huecos:
		if Vector2(at.x - hole.x, at.z - hole.z).length() < hole.w:
			return true
	for other: Vector3 in placed:
		if other.distance_to(at) < 0.62:
			return true
	return false


func _spawn(at: Vector3, rng: RandomNumberGenerator) -> void:
	var avatar: Avatar = AVATAR_SCENE.instantiate()
	add_child(avatar)
	avatar.position = at
	var facing := rng.randf_range(0, TAU)
	if mirar_a != Vector3.ZERO:
		var to := mirar_a - at
		facing = atan2(to.x, to.z) + rng.randf_range(-0.6, 0.6)
	avatar.rotation.y = facing
	avatar.scale = Vector3.ONE * rng.randf_range(0.9, 1.06)
	avatar.apply(_random_look(rng))
	var baile: int = rng.randi() % Baile.size()
	if energia < 0.5 and baile == Baile.SALTO:
		baile = Baile.BALANCEO
	_gente.append({
		"avatar": avatar,
		"animator": avatar.get_node(^"Animador"),
		"fase": rng.randf_range(0.0, 0.2),
		"baile": baile,
		"base": at,
		"mira": facing,
		"brazos": rng.randf() < 0.5,
	})


func _random_look(rng: RandomNumberGenerator) -> AvatarData:
	var data := AvatarData.new()
	data.piel = OPCIONES.pieles[rng.randi() % OPCIONES.pieles.size()]
	data.pelo = OPCIONES.pelos[rng.randi() % OPCIONES.pelos.size()]
	data.ojos = OPCIONES.ojos[rng.randi() % OPCIONES.ojos.size()]
	data.arriba_color = OPCIONES.ropa[rng.randi() % OPCIONES.ropa.size()]
	data.abajo_color = OPCIONES.ropa[rng.randi() % OPCIONES.ropa.size()]
	data.zapatillas = OPCIONES.zapatillas[rng.randi() % OPCIONES.zapatillas.size()]
	data.pelo_estilo = PEINADOS[rng.randi() % PEINADOS.size()] as AvatarData.PeloEstilo
	data.arriba = (rng.randi() % 2) as AvatarData.Arriba
	data.abajo = (rng.randi() % 3) as AvatarData.Abajo
	data.contextura = (1 if rng.randf() < 0.25 else 0) as AvatarData.Contextura
	return data


func huir() -> void:
	bailando = false
	if ruta.is_empty():
		se_fueron.emit()
		return
	_huyendo = true
	var rng := RandomNumberGenerator.new()
	rng.seed = semilla + 1
	for person: Dictionary in _gente:
		person.paso = 0
		person.espera = rng.randf_range(0.0, 2.2)
		person.vel = rng.randf_range(3.0, 4.6)
		person.desvio = Vector3(rng.randf_range(-1.6, 1.6), 0, rng.randf_range(-1.6, 1.6))
		person.fuera = false


func _process(delta: float) -> void:
	if _huyendo:
		_process_huida(delta)
		return
	_time += delta
	for person: Dictionary in _gente:
		var avatar: Avatar = person.avatar
		var animator: Node = person.animator
		var beat := fposmod(_time / golpe + person.fase, 1.0)
		var bar := fposmod(_time / (golpe * 4.0) + person.fase, 1.0)
		var base: Vector3 = person.base
		var y := 0.0
		var side := 0.0
		var up := 0.0
		var fist := 0.0
		var lean := 0.0
		var turn := 0.0
		if bailando:
			var hit := sin(beat * PI)
			match person.baile:
				Baile.SALTO:
					y = hit * 0.24 * energia
					up = (0.6 + 0.4 * hit) if person.brazos else 0.25 * hit
				Baile.BALANCEO:
					side = sin(bar * TAU) * 0.12
					y = hit * 0.04
					lean = 4.0 + 4.0 * sin(bar * TAU * 2.0)
					turn = sin(bar * TAU) * 0.25
				Baile.PUNO:
					y = hit * 0.08 * energia
					fist = 0.55 + 0.45 * hit
				Baile.GIRO:
					y = hit * 0.1 * energia
					turn = bar * TAU * 0.5
					up = 0.35 * hit
				Baile.CABECEO:
					lean = 6.0 + 14.0 * hit * energia
					y = hit * 0.03
		var right := Vector3(cos(person.mira), 0, -sin(person.mira))
		avatar.position = base + right * side + Vector3.UP * y
		avatar.rotation.y = person.mira + turn
		if animator != null:
			animator.set(&"arms_up", up)
			animator.set(&"knife_arm", fist)
			animator.set(&"lean", lean)


func _process_huida(delta: float) -> void:
	var quedan := 0
	for person: Dictionary in _gente:
		if person.fuera:
			continue
		quedan += 1
		var avatar: Avatar = person.avatar
		var animator: Node = person.animator
		animator.set(&"arms_up", 0.0)
		animator.set(&"knife_arm", 0.0)
		animator.set(&"lean", 0.0)
		person.espera -= delta
		if person.espera > 0.0:
			animator.set(&"speed_override", 0.0)
			continue
		var target := to_local(ruta[person.paso].global_position)
		if person.paso == 0:
			target += person.desvio
		var to := target - avatar.position
		to.y = 0.0
		if to.length() < 0.4:
			person.paso += 1
			if person.paso >= ruta.size():
				person.fuera = true
				avatar.visible = false
				avatar.process_mode = Node.PROCESS_MODE_DISABLED
			continue
		avatar.position += to.normalized() * minf(person.vel * delta, to.length())
		avatar.position.y = 0.0
		avatar.rotation.y = lerp_angle(avatar.rotation.y, atan2(to.x, to.z), minf(delta * 10.0, 1.0))
		animator.set(&"speed_override", person.vel)
		animator.set(&"run", 1.0)
	if quedan == 0:
		_huyendo = false
		se_fueron.emit()
