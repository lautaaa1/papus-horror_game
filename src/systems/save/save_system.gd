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


## Una copia al empezar cada día, para poder volver a arrancar ese día desde el menú.
const DAY_PATH: String = "user://dia_%d.tres"


func save_day(data: SaveData) -> void:
	var error := ResourceSaver.save(data, DAY_PATH % data.dia)
	if error != OK:
		push_error("No se pudo guardar el día %d (error %d)." % [data.dia, error])


func saved_days() -> Array[int]:
	var days: Array[int] = []
	for day: int in range(1, 8):
		if FileAccess.file_exists(DAY_PATH % day):
			days.append(day)
	return days


func load_day(day: int) -> SaveData:
	if not FileAccess.file_exists(DAY_PATH % day):
		return null
	return ResourceLoader.load(DAY_PATH % day, "", ResourceLoader.CACHE_MODE_IGNORE) as SaveData


## Al empezar una partida nueva se borran los días de la anterior.
func clear_days() -> void:
	for day: int in range(1, 8):
		if FileAccess.file_exists(DAY_PATH % day):
			DirAccess.remove_absolute(DAY_PATH % day)
