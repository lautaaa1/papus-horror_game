class_name DialogueBox
extends CanvasLayer

signal advance_requested
signal choice_selected(index: int)

var _has_choices: bool = false

@onready var _panel: Control = %Panel
@onready var _speaker_label: Label = %SpeakerLabel
@onready var _text_label: Label = %TextLabel
@onready var _choices_box: VBoxContainer = %ChoicesBox


func _ready() -> void:
	close()


func _unhandled_input(event: InputEvent) -> void:
	if not _panel.visible or _has_choices:
		return
	if event.is_action_pressed("interact") or _is_left_click(event):
		get_viewport().set_input_as_handled()
		advance_requested.emit()


func show_line(line: DialogueLine) -> void:
	_speaker_label.text = line.speaker
	_speaker_label.visible = not line.speaker.is_empty()
	_text_label.text = line.text
	_clear_choices()
	_add_choices(line.choices)
	_panel.show()


func close() -> void:
	_clear_choices()
	_panel.hide()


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
