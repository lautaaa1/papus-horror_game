class_name AutoTomi
extends Node3D

signal ride_requested(frases: TomiFrases)

const GROUP: StringName = &"autos_tomi"

@export var frases: TomiFrases

@onready var _tomi: Npc = %Tomi


func _ready() -> void:
	add_to_group(GROUP)
	_tomi.interacted.connect(_on_tomi_interacted)


func _on_tomi_interacted() -> void:
	ride_requested.emit(frases)
