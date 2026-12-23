class_name Cama
extends Node3D

signal used(cama: Cama)

const GROUP: StringName = &"camas"

@export var pregunta: String = "Tu cama. ¿Qué hacés?"
@export var opcion_dormir: String = "Dormir"
@export var opcion_guardar: String = "Guardar partida"
@export var opcion_nada: String = "Nada"
@export var aviso_guardado: String = "Partida guardada."

@onready var _interactable: Interactable = %Interactable


func _ready() -> void:
	add_to_group(GROUP)
	_interactable.interacted.connect(used.emit.bind(self))
