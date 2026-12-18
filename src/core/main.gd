extends Node3D

@onready var _player: Player = $Player
@onready var _hud: Hud = $HUD


func _ready() -> void:
	_player.interaction_ray.prompt_shown.connect(_hud.show_prompt)
	_player.interaction_ray.prompt_hidden.connect(_hud.hide_prompt)
