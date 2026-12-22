class_name Hud
extends CanvasLayer

const PROMPT_FORMAT: String = "[E] %s"

@onready var _prompt_label: Label = %PromptLabel

var _stamina_bar: ProgressBar


func _ready() -> void:
	_stamina_bar = ProgressBar.new()
	_stamina_bar.max_value = 1.0
	_stamina_bar.show_percentage = false
	_stamina_bar.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	_stamina_bar.offset_left = 30
	_stamina_bar.offset_right = 230
	_stamina_bar.offset_top = -40
	_stamina_bar.offset_bottom = -26
	_stamina_bar.modulate = Color(1, 1, 1, 0.6)
	_stamina_bar.visible = false
	add_child(_stamina_bar)


## La barra de estamina solo se ve mientras no está llena.
func set_stamina(ratio: float) -> void:
	_stamina_bar.value = ratio
	_stamina_bar.visible = ratio < 0.999


func show_prompt(text: String) -> void:
	_prompt_label.text = PROMPT_FORMAT % text
	_prompt_label.show()


func hide_prompt() -> void:
	_prompt_label.hide()
