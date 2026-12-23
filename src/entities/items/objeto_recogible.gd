class_name ObjetoRecogible
extends Node3D
## Algo que se levanta con E y va al inventario (por ejemplo, cosas para las trampas del final).
## main lo esconde si ya lo tenés o si todavía no es el día.

signal picked(objeto: ObjetoRecogible)

const GROUP: StringName = &"recogibles"

@export var item: ItemData
@export_range(1, 7) var desde_dia: int = 1
## Si no está vacía, agarrarlo suma 1 a esa tarea del día.
@export var tarea: StringName
## De qué amigo es (sosa, supra, mauri, tavo): decide si aparece según cómo jugaste con él.
@export var amigo: StringName
## Siempre / solo si jugaste al menos un juego con el amigo / solo si le ganaste todos sus juegos.
@export_enum("Siempre", "Jugaste con el amigo", "Le ganaste todo") var requisito: int = 0
## -1: está siempre en este lugar. 0, 1, 2...: uno de los escondites posibles; main elige uno solo al azar.
@export var escondite: int = -1

@onready var _interactable: Interactable = $Interactable


func _enter_tree() -> void:
	add_to_group(GROUP)


func _ready() -> void:
	_interactable.prompt_text = "Agarrar %s" % item.nombre.to_lower()
	_interactable.interacted.connect(picked.emit.bind(self))


func set_available(available: bool) -> void:
	visible = available
	_interactable.set_enabled(available)
