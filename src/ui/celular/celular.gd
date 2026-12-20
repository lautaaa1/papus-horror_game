class_name Celular
extends CanvasLayer

signal open_requested
signal closed
signal destination_chosen(zone: ZoneData)

const LOCKED_TEXT: String = "Tomi no te contesta"
const EMPTY_TEXT: String = "No hay destinos"

@onready var _phone: Control = %Phone
@onready var _status_label: Label = %StatusLabel
@onready var _destinations_box: VBoxContainer = %DestinationsBox


func _ready() -> void:
	_phone.hide()


# En _input y no en _unhandled_input: si un botón tiene el foco, la GUI se come el Tab para navegar.
func _input(event: InputEvent) -> void:
	if not event.is_action_pressed("abrir_celular"):
		return
	get_viewport().set_input_as_handled()
	if _phone.visible:
		close()
	else:
		open_requested.emit()


func open(destinations: Array[ZoneData], unlocked: bool) -> void:
	_clear_destinations()
	if unlocked:
		_add_destinations(destinations)
	_status_label.text = LOCKED_TEXT if not unlocked else EMPTY_TEXT
	_status_label.visible = not unlocked or destinations.is_empty()
	_phone.show()


func close() -> void:
	if not _phone.visible:
		return
	_phone.hide()
	_clear_destinations()
	closed.emit()


func _add_destinations(destinations: Array[ZoneData]) -> void:
	for zone: ZoneData in destinations:
		var button := Button.new()
		button.text = zone.nombre
		button.pressed.connect(_choose.bind(zone))
		_destinations_box.add_child(button)


func _clear_destinations() -> void:
	for child: Node in _destinations_box.get_children():
		child.queue_free()


func _choose(zone: ZoneData) -> void:
	close()
	destination_chosen.emit(zone)
