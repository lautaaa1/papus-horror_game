class_name ZoneData
extends Resource

@export var id: StringName
@export var nombre: String
@export var escena: PackedScene
@export var spawn: StringName = &"Parada"
## Desde qué día aparece como destino en el auto del Tomi.
@export_range(1, 7) var desde_dia: int = 1
