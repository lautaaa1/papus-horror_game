class_name DayData
extends Resource

@export_range(1, 7) var numero: int = 1
@export var titulo: String = ""
@export var uber_habilitado: bool = true
## Llamada de Discord de esa noche (opcional). Arranca al terminar las tareas del día.
@export var llamada: LlamadaData
