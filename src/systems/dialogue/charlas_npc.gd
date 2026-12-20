class_name CharlasNpc
extends Resource
## Charlas de un amigo: la primera vez una larga, después una corta al azar.

## Se guarda en la partida para saber si ya lo conociste.
@export var id: StringName
@export var primera: DialogueLine
@export var randoms: Array[DialogueLine] = []

var _last: int = -1


func random_line() -> DialogueLine:
	if randoms.is_empty():
		return primera
	var index := randi() % randoms.size()
	if randoms.size() > 1 and index == _last:
		index = (index + 1) % randoms.size()
	_last = index
	return randoms[index]
