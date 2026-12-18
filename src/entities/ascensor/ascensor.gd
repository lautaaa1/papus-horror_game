extends Node3D

@export var top_height: float = 0.0
@export var bottom_height: float = -3.0
@export var travel_duration: float = 3.0

var _at_top: bool = true
var _moving: bool = false

@onready var _cabin: AnimatableBody3D = %Cabina
@onready var _interior: Area3D = %Interior


func _ready() -> void:
	_cabin.position.y = top_height


func _on_boton_interacted() -> void:
	# Exigir al jugador adentro evita mandar la cabina desde el pasillo y dejar el hueco abierto.
	if _moving or not _interior.has_overlapping_bodies():
		return
	_travel(bottom_height if _at_top else top_height)


func _travel(target_height: float) -> void:
	_moving = true
	var tween: Tween = create_tween()
	tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_cabin, "position:y", target_height, travel_duration)
	await tween.finished
	_at_top = not _at_top
	_moving = false
