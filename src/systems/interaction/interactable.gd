class_name Interactable
extends Area3D

signal interacted

@export var prompt_text: String = "Usar"
## Sonido al usarlo (por ejemplo, un botón).
@export var sound: AudioStream


func interact() -> void:
	if sound:
		_play_sound()
	interacted.emit()


func set_enabled(enabled: bool) -> void:
	for child: Node in get_children():
		if child is CollisionShape3D:
			child.set_deferred("disabled", not enabled)


func _play_sound() -> void:
	var player := AudioStreamPlayer3D.new()
	player.stream = sound
	player.volume_db = -4.0
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()
