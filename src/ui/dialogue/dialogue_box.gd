class_name DialogueBox
extends CanvasLayer

signal advance_requested
signal choice_selected(index: int)

const CHARS_PER_SECOND: float = 45.0

var _has_choices: bool = false
var _typing: Tween = null
var _pending_choices: Array[DialogueChoice] = []
var _choices_added: bool = false

@onready var _panel: Control = %Panel
@onready var _speaker_label: Label = %SpeakerLabel
@onready var _text_label: Label = %TextLabel
@onready var _choices_box: VBoxContainer = %ChoicesBox


func _ready() -> void:
	close()


func _unhandled_input(event: InputEvent) -> void:
	if not _panel.visible:
		return
	if not (event.is_action_pressed("interact") or _is_left_click(event)):
		return
	if _is_typing():
		get_viewport().set_input_as_handled()
		_finish_typing()
		return
	if _has_choices:
		return
	get_viewport().set_input_as_handled()
	advance_requested.emit()


func show_line(line: DialogueLine) -> void:
	_speaker_label.text = line.speaker
	_speaker_label.visible = not line.speaker.is_empty()
	_text_label.text = line.text
	_clear_choices()
	_pending_choices = line.choices
	_choices_added = false
	_has_choices = not line.choices.is_empty()
	_panel.show()
	_start_typing()


func close() -> void:
	if _typing != null:
		_typing.kill()
	_clear_choices()
	_panel.hide()


## El texto aparece de a poco, como si se estuviera escribiendo. Apretar E o clic lo completa.
func _start_typing() -> void:
	if _typing != null:
		_typing.kill()
	var length := _text_label.text.length()
	_text_label.visible_characters = 0
	_typing = create_tween()
	_typing.tween_property(_text_label, "visible_characters", length, length / CHARS_PER_SECOND)
	_typing.tween_callback(_finish_typing)


func _is_typing() -> bool:
	return _typing != null and _typing.is_running()


func _finish_typing() -> void:
	if _typing != null:
		_typing.kill()
		_typing = null
	_text_label.visible_characters = -1
	if not _choices_added and not _pending_choices.is_empty():
		_choices_added = true
		_add_choices(_pending_choices)


func _clear_choices() -> void:
	for child: Node in _choices_box.get_children():
		child.queue_free()
	_has_choices = false


func _add_choices(choices: Array[DialogueChoice]) -> void:
	_has_choices = not choices.is_empty()
	for i: int in choices.size():
		var button := Button.new()
		button.text = choices[i].text
		button.pressed.connect(choice_selected.emit.bind(i))
		_choices_box.add_child(button)


func _is_left_click(event: InputEvent) -> bool:
	var mouse_event := event as InputEventMouseButton
	return mouse_event != null and mouse_event.pressed and mouse_event.button_index == MOUSE_BUTTON_LEFT
