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


## Ranuras que elige el jugador (desde la cama), aparte del guardado automático.
const SLOTS: int = 6
const SLOT_PATH: String = "user://ranura_%d.tres"


func save_slot(slot: int, data: SaveData) -> void:
	var error := ResourceSaver.save(data, SLOT_PATH % slot)
	if error != OK:
		push_error("No se pudo guardar en la ranura %d (error %d)." % [slot + 1, error])


func load_slot(slot: int) -> SaveData:
	if not FileAccess.file_exists(SLOT_PATH % slot):
		return null
	return ResourceLoader.load(SLOT_PATH % slot, "", ResourceLoader.CACHE_MODE_IGNORE) as SaveData


## Una SaveData (o null si está vacía) por ranura.
func slots() -> Array:
	var result: Array = []
	for slot: int in SLOTS:
		result.append(load_slot(slot))
	return result


func has_slots() -> bool:
	for slot: int in SLOTS:
		if FileAccess.file_exists(SLOT_PATH % slot):
			return true
	return false


## Al empezar una partida nueva se borran los días de la anterior.
func clear_days() -> void:
	for day: int in range(1, 8):
		if FileAccess.file_exists(DAY_PATH % day):
			DirAccess.remove_absolute(DAY_PATH % day)
