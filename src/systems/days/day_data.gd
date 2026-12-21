class_name DayData
extends Resource

@export_range(1, 7) var numero: int = 1
@export var titulo: String = ""
@export var uber_habilitado: bool = true
## Llamada de Discord de esa noche (opcional). Arranca al terminar las tareas del día.
@export var llamada: LlamadaData
## Lo que hay que hacer ese día (lista con TAB; no se duerme hasta terminarlas).
@export var tareas: Array[TareaData] = []
## Diálogo al empezar el día (por ejemplo, un mensaje de Pablo).
@export var mensaje_inicio: DialogueLine
## NPCs (por nombre del nodo) que no están en ningún nivel ese día.
@export var ausentes: Array[String] = []
## Eventos opcionales del día (no hace falta hacerlos para dormir), por ejemplo "olor_pablo".
@export var eventos: Array[StringName] = []
