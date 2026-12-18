class_name InteractionRay
extends RayCast3D

signal prompt_shown(text: String)
signal prompt_hidden

var _current: Interactable = null
var _active: bool = true


func _physics_process(_delta: float) -> void:
	var target: Interactable = get_collider() as Interactable if _active else null
	if target == _current:
		return
	_current = target
	if _current:
		prompt_shown.emit(_current.prompt_text)
	else:
		prompt_hidden.emit()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("interact") and _current:
		get_viewport().set_input_as_handled()
		_current.interact()


func set_active(active: bool) -> void:
	_active = active
	if not _active and _current:
		_current = null
		prompt_hidden.emit()
