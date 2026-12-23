class_name Ascensor
extends Node3D

const PARADA_SCENE: PackedScene = preload("res://src/entities/ascensor/parada.tscn")
const BUTTON_SCENE: PackedScene = preload("res://src/entities/ascensor/boton_ascensor.tscn")
const BUTTON_SPACING: float = 0.15

@export var floor_heights: Array[float] = [0.0, 3.0]
@export var start_floor: int = 0
@export var travel_speed: float = 3.0

var _current_floor: int = 0
var _moving: bool = false
var _paradas: Array[ParadaAscensor] = []
var _broken: bool = false
var _cabin_buttons: Array[Interactable] = []

@onready var _cabin: AnimatableBody3D = %Cabina
@onready var _interior: Area3D = %Interior
@onready var _botonera: Node3D = %Botonera


func _ready() -> void:
	_current_floor = start_floor
	_cabin.position.y = floor_heights[_current_floor]
	for i: int in floor_heights.size():
		_add_parada(i)
		_add_cabin_button(i)
	_update_doors()


## Ascensor roto (por ejemplo, el día 6): los botones no hacen nada.
func set_broken(broken: bool) -> void:
	_broken = broken
	for i: int in _cabin_buttons.size():
		_cabin_buttons[i].prompt_text = "No anda" if broken else _button_prompt(i)
	for parada: ParadaAscensor in _paradas:
		var call_button := parada.get_node_or_null(^"BotonLlamada") as Interactable
		if call_button != null:
			call_button.prompt_text = "No anda" if broken else "Llamar ascensor"


func go_to(index: int) -> void:
	if _broken or _moving or index == _current_floor:
		return
	var distance: float = absf(floor_heights[index] - _cabin.position.y)
	_moving = true
	_current_floor = index
	_update_doors()
	var tween: Tween = create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_cabin, "position:y", floor_heights[index], distance / travel_speed)
	await tween.finished
	_moving = false
	_update_doors()


## Deja la cabina en un piso sin animación (para cortes de escena).
func place_at(index: int) -> void:
	_moving = false
	_current_floor = index
	_cabin.position.y = floor_heights[index]
	_update_doors()


func cabin() -> AnimatableBody3D:
	return _cabin


func _add_parada(index: int) -> void:
	var parada: ParadaAscensor = PARADA_SCENE.instantiate() as ParadaAscensor
	parada.position.y = floor_heights[index]
	add_child(parada)
	parada.called.connect(go_to.bind(index))
	_paradas.append(parada)


func _add_cabin_button(index: int) -> void:
	var button: Interactable = BUTTON_SCENE.instantiate() as Interactable
	button.position.y = index * BUTTON_SPACING
	button.prompt_text = _button_prompt(index)
	_botonera.add_child(button)
	_cabin_buttons.append(button)
	button.interacted.connect(_on_cabin_button_interacted.bind(index))


func _on_cabin_button_interacted(index: int) -> void:
	# Exigir al jugador adentro evita mandar la cabina desde el pasillo con la botonera interna.
	if not _interior.has_overlapping_bodies():
		return
	go_to(index)


func _update_doors() -> void:
	for i: int in _paradas.size():
		_paradas[i].set_open(not _moving and i == _current_floor)


func _button_prompt(index: int) -> String:
	return "Ir a PB" if index == 0 else "Ir al %d°" % index
