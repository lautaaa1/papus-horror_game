class_name InteractionRay
extends RayCast3D

signal prompt_shown(text: String)
signal prompt_hidden

var _current: Interactable = null


func _physics_process(_delta: float) -> void:
	var target: Interactable = get_collider() as Interactable
	if target == _current:
		return
	_current = target
	if _current:
		prompt_shown.emit(_current.prompt_text)
	else:
		prompt_hidden.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _current:
		_current.interact()
