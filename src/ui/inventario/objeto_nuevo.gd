class_name ObjetoNuevo
extends CanvasLayer
## Cuando alguien te da algo: el objeto aparece en el medio dando vueltas con su nombre. Lo aceptás con E.

signal accepted

const ACCEPT_TEXT: String = "[E] Aceptar"

var _view: VistaObjeto
var _name_label: Label
var _description: Label
var _waiting: bool = false


func _ready() -> void:
	layer = 20
	visible = false
	var shade := ColorRect.new()
	shade.color = Color(0, 0, 0, 0.7)
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(shade)
	var column := VBoxContainer.new()
	column.set_anchors_preset(Control.PRESET_CENTER)
	column.grow_horizontal = Control.GROW_DIRECTION_BOTH
	column.grow_vertical = Control.GROW_DIRECTION_BOTH
	column.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(column)
	var title := _label(18, Color(1, 0.8, 0.35))
	title.text = "CONSEGUISTE"
	column.add_child(title)
	_view = VistaObjeto.new()
	_view.custom_minimum_size = Vector2(420, 320)
	column.add_child(_view)
	_name_label = _label(36, Color.WHITE)
	column.add_child(_name_label)
	_description = _label(18, Color(0.85, 0.85, 0.85))
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_description.custom_minimum_size.x = 420
	column.add_child(_description)
	var hint := _label(18, Color(0.6, 1, 0.6))
	hint.text = ACCEPT_TEXT
	column.add_child(hint)


func present(item: ItemData) -> void:
	_view.show_item(item)
	_name_label.text = item.nombre
	_description.text = item.descripcion
	visible = true
	_waiting = true
	await accepted
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if _waiting and event.is_action_pressed("interact"):
		get_viewport().set_input_as_handled()
		_waiting = false
		accepted.emit()


func _label(font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	label.add_theme_constant_override("outline_size", 6)
	return label
