class_name ListaTareas
extends CanvasLayer
## Lista de tareas del día: se ve mientras mantenés TAB.

const DONE_COLOR: Color = Color(0.55, 0.55, 0.55)
const PENDING_COLOR: Color = Color(0.95, 0.92, 0.85)

@onready var _title: Label = %Titulo
@onready var _items: VBoxContainer = %Items


func _ready() -> void:
	hide()


## items: [{"texto": String, "hecha": bool}]
func open(title: String, items: Array[Dictionary]) -> void:
	_title.text = title
	for child: Node in _items.get_children():
		child.queue_free()
	for item: Dictionary in items:
		var label := Label.new()
		var done: bool = item.hecha
		label.text = ("[x] " if done else "[  ] ") + String(item.texto)
		label.add_theme_color_override("font_color", DONE_COLOR if done else PENDING_COLOR)
		_items.add_child(label)
	show()


func close() -> void:
	hide()
