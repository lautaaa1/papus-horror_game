class_name LucesBoliche
extends Node3D
## Luces del boliche: láseres verdes que barren la pista, focos azules que se mueven, luces que laten con la música
## y cada tanto un estrobo: todo se apaga y prende al ritmo. set_on(false) las apaga todas de golpe (el apagón).

@export var golpe: float = 0.451
## Cada cuántos golpes hay estrobo, y cuántos golpes dura.
@export var estrobo_cada: int = 32
@export var estrobo_dura: int = 8

var _on: bool = true
var _time: float = 0.0

@onready var _lasers: Array[Node] = $Laseres.get_children()
@onready var _focos: Array[Node] = $Focos.get_children()
@onready var _latidos: Array[Node] = $Latidos.get_children()
@onready var _estrobo: OmniLight3D = $Estrobo


func set_on(on: bool) -> void:
	_on = on
	visible = on


func _process(delta: float) -> void:
	if not _on:
		return
	_time += delta
	var beat_count := int(_time / golpe)
	var beat := fposmod(_time / golpe, 1.0)
	var strobing := beat_count % estrobo_cada >= estrobo_cada - estrobo_dura
	_estrobo.visible = strobing and fposmod(_time / (golpe * 0.5), 1.0) < 0.35
	for i: int in _lasers.size():
		var laser := _lasers[i] as Node3D
		laser.visible = not strobing
		laser.rotation.y = sin(_time * 0.8 + i * 1.7) * 0.9
		laser.rotation.x = 0.35 + sin(_time * 1.3 + i) * 0.2
	for i: int in _focos.size():
		var foco := _focos[i] as Node3D
		foco.visible = not strobing
		foco.rotation.x = -PI / 2.0 + sin(_time * 0.6 + i * 2.1) * 0.5
		foco.rotation.z = cos(_time * 0.5 + i * 1.3) * 0.5
	for i: int in _latidos.size():
		var light := _latidos[i] as Light3D
		if light != null:
			light.visible = not strobing
			light.light_energy = 0.3 + 2.4 * pow(1.0 - beat, 3.0) * (1.0 if (beat_count + i) % 2 == 0 else 0.35)
