class_name AvisoTecla
extends CanvasLayer
## Un aviso chico abajo en el medio (por ejemplo, qué tecla tira una trampa). Vacío = no se ve.

var _label: Label


func _ready() -> void:
	layer = 12
	_label = Label.new()
	_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_label.offset_top = -130.0
	_label.offset_bottom = -90.0
	_label.offset_left = -400.0
	_label.offset_right = 400.0
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.add_theme_font_size_override(&"font_size", 22)
	_label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	_label.add_theme_constant_override(&"outline_size", 6)
	add_child(_label)
	mostrar("")


func mostrar(texto: String) -> void:
	_label.text = texto
	visible = not texto.is_empty()
