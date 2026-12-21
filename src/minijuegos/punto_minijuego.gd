class_name PuntoMinijuego
extends Node3D
## Lugar del nivel donde se arranca un minijuego con un amigo (con E). main decide si se puede.

signal requested(punto: PuntoMinijuego)

const GROUP: StringName = &"minijuegos"

@export var minijuego: PackedScene
## Id del amigo al que le sube la amistad (tavo, sosa...).
@export var amigo_id: StringName
## Invitación; la opción de aceptar tiene el tag "minijuego_si".
@export var intro: DialogueLine
@export var no_es_de_noche: DialogueLine
@export var ya_jugaste: DialogueLine
## Amigo que juega: la cámara lo enfoca cuando habla y, si hay recorrido, camina (o corre) hasta acá antes de hablar.
@export var amigo: Npc
## Puntos (globales) por los que pasa el amigo antes de invitarte; el último es donde se queda.
@export var recorrido: PackedVector3Array = PackedVector3Array()
@export var corre: bool = false
@export_range(1.0, 6.0, 0.1, "suffix:m/s") var velocidad_corriendo: float = 3.4

@onready var _interactable: Interactable = $Interactable


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	_interactable.interacted.connect(requested.emit.bind(self))


## Trae al amigo hasta el punto (si tiene recorrido) y lo deja mirando al jugador.
func approach(player: Node3D) -> void:
	if amigo == null or recorrido.is_empty():
		return
	var speed := amigo.walk_speed
	if corre:
		amigo.walk_speed = velocidad_corriendo
	for point: Vector3 in recorrido:
		amigo.walk_to(point)
		await amigo.arrived
	amigo.walk_speed = speed
	var to_player := player.global_position - amigo.global_position
	amigo.rotation.y = atan2(to_player.x, to_player.z)
