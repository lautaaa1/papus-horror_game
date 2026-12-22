class_name ItemData
extends Resource
## Un objeto que podés llevar en el inventario (linterna, Flipper, cosas para las trampas del final...).

@export var id: StringName
@export var nombre: String = ""
@export_multiline var descripcion: String = ""
## Modelo 3D que se ve dando vueltas cuando te lo dan y en el inventario.
@export var modelo: PackedScene
## Qué tan lejos se pone la cámara para mostrarlo entero.
@export var distancia: float = 0.6
