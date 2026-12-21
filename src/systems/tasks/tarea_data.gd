class_name TareaData
extends Resource
## Una tarea del día: se ve en la lista (TAB) y no deja dormir hasta hacerla.

@export var id: StringName
@export var texto: String = ""
@export_multiline var aviso_cama: String = "Todavía tengo cosas que hacer hoy."
