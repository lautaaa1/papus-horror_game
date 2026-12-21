class_name DialogueLine
extends Resource

@export var speaker: String = ""
@export_multiline var text: String = ""
@export var voice: AudioStream
@export var choices: Array[DialogueChoice] = []
@export var next: DialogueLine
## Algo que pasa al mostrar la línea (lo maneja main), por ejemplo "sale:Tavo" o "screamer".
@export var evento: StringName


func has_choices() -> bool:
	return not choices.is_empty()
