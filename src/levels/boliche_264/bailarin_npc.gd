class_name BailarinNpc
extends Node
## Hace bailar a amigos (Npc) en su lugar: brazos y cabeceo al ritmo. Si te acercás, se quedan quietos y te miran.

const NEAR: float = 2.6

@export var npcs: Array[Npc] = []
@export var golpe: float = 0.451

var _time: float = 0.0


## Dejan de bailar para siempre (el apagón).
func parar() -> void:
	set_process(false)
	for npc: Npc in npcs:
		var animator := npc.get_node_or_null(^"Animador") if is_instance_valid(npc) else null
		if animator != null:
			animator.set(&"arms_up", 0.0)
			animator.set(&"knife_arm", 0.0)
			animator.set(&"lean", 0.0)


func _process(delta: float) -> void:
	_time += delta
	var beat := fposmod(_time / golpe, 1.0)
	var hit := sin(beat * PI)
	var camera := get_viewport().get_camera_3d()
	for i: int in npcs.size():
		var npc := npcs[i]
		if not is_instance_valid(npc) or not npc.is_visible_in_tree():
			continue
		var animator := npc.get_node_or_null(^"Animador")
		if animator == null:
			continue
		if camera != null and npc.global_position.distance_to(camera.global_position) < NEAR:
			animator.set(&"arms_up", 0.0)
			animator.set(&"knife_arm", 0.0)
			animator.set(&"lean", 0.0)
			var to := camera.global_position - npc.global_position
			npc.rotation.y = lerp_angle(npc.rotation.y, atan2(to.x, to.z), minf(delta * 8.0, 1.0))
			continue
		var bar := fposmod(_time / (golpe * 4.0) + i * 0.3, 1.0)
		animator.set(&"arms_up", 0.55 + 0.45 * hit if bar < 0.5 else 0.15 * hit)
		animator.set(&"knife_arm", 0.0 if bar < 0.5 else 0.6 + 0.4 * hit)
		animator.set(&"lean", 4.0 + 10.0 * hit)
