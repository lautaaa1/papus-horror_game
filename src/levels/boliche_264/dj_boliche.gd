class_name DJBoliche
extends Node
## Anima al DJ: manos en la mesa mezclando, cabeceo al ritmo y de vez en cuando levanta un brazo.

@export var dj: Avatar
@export var golpe: float = 0.451

var _time: float = 0.0
var _animator: Node


func _ready() -> void:
	var look := AvatarData.new()
	look.arriba = AvatarData.Arriba.BUZO
	look.arriba_color = Color(0.06, 0.06, 0.07)
	look.abajo_color = Color(0.08, 0.08, 0.09)
	look.pelo_estilo = AvatarData.PeloEstilo.GORRA
	dj.apply(look)
	_animator = dj.get_node(^"Animador")


func _process(delta: float) -> void:
	_time += delta
	var beat := fposmod(_time / golpe, 1.0)
	var phrase := fposmod(_time / (golpe * 32.0), 1.0)
	_animator.set(&"reach", 0.55 + 0.12 * sin(_time * 5.3) + 0.06 * sin(_time * 8.1))
	_animator.set(&"lean", 12.0 + 8.0 * sin(beat * PI))
	_animator.set(&"knife_arm", 0.9 if phrase > 0.9 else 0.0)
	dj.rotation.y = sin(_time * 0.9) * 0.2
