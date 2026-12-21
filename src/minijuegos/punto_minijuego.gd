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

@onready var _interactable: Interactable = $Interactable


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	_interactable.interacted.connect(requested.emit.bind(self))
