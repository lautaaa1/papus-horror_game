class_name DialogueRunner
extends Node

signal dialogue_started
signal line_shown(line: DialogueLine)
signal choice_made(tag: StringName)
signal dialogue_finished

const PLAYER_TOKEN: String = "{nombre}"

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
	var said_to := _current.speaker
	if not choice.tag.is_empty():
		choice_made.emit(choice.tag)
	if said_to.is_empty() or choice.text.is_empty():
		_show(choice.next)
		return
	_show(_echo(choice))


## Lo que elegiste aparece en el chat como dicho por tu personaje ("{nombre}" lo reemplaza main).
func _echo(choice: DialogueChoice) -> DialogueLine:
	var line := DialogueLine.new()
	line.speaker = PLAYER_TOKEN
	var regex := RegEx.create_from_string("^\\([^)]*\\)\\s*")
	var text := regex.sub(choice.text, "").strip_edges()
	line.text = text if not text.is_empty() else choice.text
	line.next = choice.next
	return line


func stop() -> void:
	if _current != null:
		_show(null)


func _show(line: DialogueLine) -> void:
	_current = line
	if _current == null:
		dialogue_finished.emit()
		return
	line_shown.emit(_current)
