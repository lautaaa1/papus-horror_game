class_name Hud
extends CanvasLayer

const PROMPT_FORMAT: String = "[E] %s"

@onready var _prompt_label: Label = %PromptLabel


func show_prompt(text: String) -> void:
	_prompt_label.text = PROMPT_FORMAT % text
	_prompt_label.show()


func hide_prompt() -> void:
	_prompt_label.hide()
