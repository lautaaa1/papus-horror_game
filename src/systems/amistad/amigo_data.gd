class_name AmigoData
extends Resource
## Un amigo del menú de amistad: cómo armar su modelo para el circulito.

## Mismo id que su nombre de nodo en minúscula (tavo, sosa...).
@export var id: StringName
@export var nombre: String = ""
@export var textura: Texture2D
@export_range(1.4, 2.0, 0.01, "suffix:m") var altura: float = 1.8
@export var formas: Dictionary[StringName, float] = {}
@export var accesorio: PackedScene
## Propiedades que se le ponen al accesorio (por ejemplo cap_texture de la gorra).
@export var accesorio_props: Dictionary = {}
