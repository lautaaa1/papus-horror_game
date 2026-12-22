class_name Puerta
extends Node3D
## Puerta con bisagra: con E se abre o se cierra. Si un NPC llega caminando, se abre sola para dejarlo pasar.

const NPC_LAYER: int = 8

@export var open_text: String = "Abrir puerta"
@export var close_text: String = "Cerrar puerta"
## Hacia dónde gira al abrir (positivo o negativo según para qué lado abre).
@export_range(-150.0, 150.0, 1.0, "suffix:°") var open_angle: float = 95.0
@export var open_time: float = 0.45
@export var starts_open: bool = false

var is_open: bool = false

@onready var _hinge: Node3D = $Bisagra
@onready var _interactable: Interactable = $Bisagra/Hoja/Interactable
@onready var _sensor: Area3D = $SensorNpc
@onready var _shape: CollisionShape3D = $Bisagra/Hoja/Choque


func _ready() -> void:
	_interactable.interacted.connect(toggle)
	_sensor.collision_mask = NPC_LAYER
	_sensor.body_entered.connect(_on_npc_near)
	if starts_open:
		is_open = true
		_hinge.rotation.y = deg_to_rad(open_angle)
		_shape.disabled = true
	_update_prompt()


func toggle() -> void:
	set_open(not is_open)


func set_open(value: bool) -> void:
	if value == is_open:
		return
	is_open = value
	_update_prompt()
	## Abierta no choca: así nunca tapa el paso aunque la hoja quede pegada al marco.
	_shape.set_deferred("disabled", value)
	var tween := create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(_hinge, "rotation:y", deg_to_rad(open_angle) if is_open else 0.0, open_time)


func _update_prompt() -> void:
	_interactable.prompt_text = close_text if is_open else open_text


func _on_npc_near(body: Node3D) -> void:
	if body is Npc:
		set_open(true)
