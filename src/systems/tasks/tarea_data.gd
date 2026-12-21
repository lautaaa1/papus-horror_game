class_name TareaData
extends Resource
## Una tarea del día: se ve en la lista (TAB) y no deja dormir hasta hacerla.

@export var id: StringName
@export var texto: String = ""
@export_multiline var aviso_cama: String = "Todavía tengo cosas que hacer hoy."
## NPCs (por nombre del nodo) que dejan de estar en los niveles cuando se termina esta tarea.
@export var ausentes_al_terminar: Array[String] = []
