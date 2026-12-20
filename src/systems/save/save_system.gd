class_name SaveSystem
extends Node

const SAVE_PATH: String = "user://partida.tres"


func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


func save_game(data: SaveData) -> void:
	var error := ResourceSaver.save(data, SAVE_PATH)
	if error != OK:
		push_error("No se pudo guardar la partida (error %d)." % error)


func load_game() -> SaveData:
	if not has_save():
		return null
	return ResourceLoader.load(SAVE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE) as SaveData
