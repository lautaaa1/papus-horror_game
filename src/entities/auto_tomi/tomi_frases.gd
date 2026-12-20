class_name TomiFrases
extends Resource

@export var speaker: String = "Tomi"
@export var saludos: Array[String] = []
@export var opcion_no_viajar: String = ""
@export var no_disponible: String = ""


func saludo_al_azar() -> String:
	return saludos.pick_random() if not saludos.is_empty() else ""
