class_name DialogueRunner
extends Node

signal dialogue_started
signal line_shown(line: DialogueLine)
signal choice_made(tag: StringName)
signal dialogue_finished

var _current: DialogueLine = null


func is_running() -> bool:
	return _current != null


func start(line: DialogueLine) -> void:
	if line == null or is_running():
		return
	dialogue_started.emit()
	_show(line)


func advance() -> void:
	if _current == null or _current.has_choices():
		return
	_show(_current.next)


func choose(index: int) -> void:
	if _current == null or index < 0 or index >= _current.choices.size():
		return
	var choice: DialogueChoice = _current.choices[index]
	if not choice.tag.is_empty():
		choice_made.emit(choice.tag)
	_show(choice.next)


func stop() -> void:
	if _current != null:
		_show(null)


func _show(line: DialogueLine) -> void:
	_current = line
	if _current == null:
		dialogue_finished.emit()
		return
	line_shown.emit(_current)
