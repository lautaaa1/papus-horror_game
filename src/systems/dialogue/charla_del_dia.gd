class_name CharlaDelDia
extends Resource
## Charla que un NPC dice una sola vez en un día puntual (antes que sus charlas de siempre).

@export var dia: int = 1
@export var charla: DialogueLine
## Si no está vacía, hablar con este NPC suma 1 a esa tarea del día (por ejemplo, "preguntar_moya").
@export var tarea: StringName
## Versiones según cómo trataste a Pablo (si están vacías, se usa charla).
@export var charla_burlon: DialogueLine
@export var charla_defensor: DialogueLine
