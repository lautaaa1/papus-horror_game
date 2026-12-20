class_name SelectorOpcion
extends HBoxContainer

signal index_changed(index: int)

var _names: PackedStringArray = []
var _colors: PackedColorArray = []
var _index: int = 0

@onready var _title: Label = %Titulo
@onready var _swatch: ColorRect = %Muestra
@onready var _value: Label = %Valor


func _ready() -> void:
	%Anterior.pressed.connect(_step.bind(-1))
	%Siguiente.pressed.connect(_step.bind(1))


func setup(title: String, names: PackedStringArray, colors: PackedColorArray) -> void:
	_title.text = title
	_names = names
	_colors = colors
	_swatch.visible = not colors.is_empty()
	_value.visible = colors.is_empty()
	set_index(0)


func set_index(index: int) -> void:
	_index = wrapi(index, 0, _count())
	if _swatch.visible:
		_swatch.color = _colors[_index]
	else:
		_value.text = _names[_index]


func pick_random() -> void:
	set_index(randi() % _count())
	index_changed.emit(_index)


func _count() -> int:
	return _colors.size() if not _colors.is_empty() else _names.size()


func _step(direction: int) -> void:
	set_index(_index + direction)
	index_changed.emit(_index)
