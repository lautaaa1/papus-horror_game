class_name Inventario
extends CanvasLayer
## Barra de arriba con lo que llevás (se abre con I): cada objeto girando, con su nombre y para qué sirve.

const CARD_SIZE: Vector2 = Vector2(150, 110)
const EMPTY_TEXT: String = "No llevás nada todavía."

var _row: HBoxContainer
var _empty: Label


func _ready() -> void:
	layer = 15
	visible = false
	var panel := PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.offset_top = 20
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.05, 0.06, 0.85)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(12)
	panel.add_theme_stylebox_override("panel", style)
	add_child(panel)
	var column := VBoxContainer.new()
	panel.add_child(column)
	var title := Label.new()
	title.text = "INVENTARIO"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color", Color(1, 0.8, 0.35))
	column.add_child(title)
	_row = HBoxContainer.new()
	_row.add_theme_constant_override("separation", 12)
	column.add_child(_row)
	_empty = Label.new()
	_empty.text = EMPTY_TEXT
	column.add_child(_empty)


func open(items: Array[ItemData]) -> void:
	for child: Node in _row.get_children():
		child.queue_free()
	for item: ItemData in items:
		_row.add_child(_card(item))
	_empty.visible = items.is_empty()
	visible = true


func close() -> void:
	visible = false


func _card(item: ItemData) -> Control:
	var column := VBoxContainer.new()
	column.custom_minimum_size.x = CARD_SIZE.x
	var view := VistaObjeto.new()
	view.custom_minimum_size = CARD_SIZE
	column.add_child(view)
	view.show_item(item)
	var name_label := Label.new()
	name_label.text = item.nombre
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_size_override("font_size", 18)
	column.add_child(name_label)
	var description := Label.new()
	description.text = item.descripcion
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	description.custom_minimum_size.x = CARD_SIZE.x
	description.add_theme_font_size_override("font_size", 13)
	description.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
	column.add_child(description)
	return column
