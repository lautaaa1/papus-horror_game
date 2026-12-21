class_name Amigos
extends Resource
## Lista de amigos con barra de amistad y niveles.

const MAX: int = 100

@export var amigos: Array[AmigoData] = []
@export var inicial: int = 10
@export var niveles: Array[String] = ["Conocido", "Compañero", "Amigo", "Mejor amigo"]


func nivel(valor: int) -> String:
	var index := clampi(valor * niveles.size() / (MAX + 1), 0, niveles.size() - 1)
	return niveles[index]


func has(id: StringName) -> bool:
	for amigo: AmigoData in amigos:
		if amigo.id == id:
			return true
	return false
