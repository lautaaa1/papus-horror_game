class_name CreadorAvatar
extends CanvasLayer

signal avatar_confirmed(data: AvatarData)

const ROTATION_SPEED: float = 0.6
const ESTILOS_PELO: PackedStringArray = ["Rapado", "Corto", "Largo", "Rulos", "Gorra"]
const ARRIBA: PackedStringArray = ["Remera", "Buzo"]
const ABAJO: PackedStringArray = ["Jogging", "Jean baggy", "Short"]
const CONTEXTURA: PackedStringArray = ["Flaco", "Gordito"]

@export var opciones: AvatarOpciones
@export var selector_scene: PackedScene

var _data: AvatarData = AvatarData.new()
var _selectors: Array[SelectorOpcion] = []

@onready var _avatar: Avatar = %Avatar
@onready var _pivot: Node3D = %Pivot
@onready var _name_edit: LineEdit = %Nombre
@onready var _options_box: VBoxContainer = %Opciones
@onready var _start_button: Button = %Empezar


func _ready() -> void:
	_add_selector("Piel", [], opciones.pieles, _on_piel)
	_add_selector("Pelo", ESTILOS_PELO, [], _on_pelo_estilo)
	_add_selector("Color de pelo", [], opciones.pelos, _on_pelo)
	_add_selector("Ojos", [], opciones.ojos, _on_ojos)
	_add_selector("Arriba", ARRIBA, [], _on_arriba)
	_add_selector("Color de arriba", [], opciones.ropa, _on_arriba_color)
	_add_selector("Abajo", ABAJO, [], _on_abajo)
	_add_selector("Color de abajo", [], opciones.ropa, _on_abajo_color)
	_add_selector("Zapatillas", [], opciones.zapatillas, _on_zapatillas)
	_add_selector("Contextura", CONTEXTURA, [], _on_contextura)
	_name_edit.text_changed.connect(_on_name_changed)
	%AlAzar.pressed.connect(_randomize)
	_start_button.pressed.connect(_on_start_pressed)
	_randomize()
	_on_name_changed(_name_edit.text)
	set_process(false)


func _process(delta: float) -> void:
	_pivot.rotate_y(ROTATION_SPEED * delta)


func open() -> void:
	show()
	set_process(true)
	_name_edit.grab_focus()


func close() -> void:
	hide()
	set_process(false)


func _add_selector(title: String, names: PackedStringArray, colors: PackedColorArray, on_change: Callable) -> void:
	var selector := selector_scene.instantiate() as SelectorOpcion
	_options_box.add_child(selector)
	selector.setup(title, names, colors)
	selector.index_changed.connect(on_change)
	selector.index_changed.connect(_refresh.unbind(1))
	_selectors.append(selector)


func _randomize() -> void:
	for selector: SelectorOpcion in _selectors:
		selector.pick_random()


func _refresh() -> void:
	_avatar.apply(_data)


func _on_name_changed(text: String) -> void:
	_start_button.disabled = text.strip_edges().is_empty()


func _on_start_pressed() -> void:
	_data.nombre = _name_edit.text.strip_edges()
	avatar_confirmed.emit(_data)


func _on_piel(index: int) -> void:
	_data.piel = opciones.pieles[index]


func _on_pelo_estilo(index: int) -> void:
	_data.pelo_estilo = index as AvatarData.PeloEstilo


func _on_pelo(index: int) -> void:
	_data.pelo = opciones.pelos[index]


func _on_ojos(index: int) -> void:
	_data.ojos = opciones.ojos[index]


func _on_arriba(index: int) -> void:
	_data.arriba = index as AvatarData.Arriba


func _on_arriba_color(index: int) -> void:
	_data.arriba_color = opciones.ropa[index]


func _on_abajo(index: int) -> void:
	_data.abajo = index as AvatarData.Abajo


func _on_abajo_color(index: int) -> void:
	_data.abajo_color = opciones.ropa[index]


func _on_zapatillas(index: int) -> void:
	_data.zapatillas = opciones.zapatillas[index]


func _on_contextura(index: int) -> void:
	_data.contextura = index as AvatarData.Contextura
