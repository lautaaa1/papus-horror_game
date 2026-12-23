class_name Previa
extends TareaNivel
## Día 7: la previa en la vereda del 264, sin Pablo. La charla cambia según lo que trajiste para la fiesta.
## El Tomi avisa que no entra (tiene novia) y se queda en el auto. Al terminar, entran todos al boliche.

const LINEAS_OBJETOS: Dictionary = {
	&"birras": ["Supra", "¡Trajiste las birras, papu! Arrancamos la previa acá en la vereda :v"],
	&"fernet": ["Sosa", "Fernet con coca. Así me gusta, wachin. Pasame un vaso."],
	&"luces": ["Mauri", "¡Mis luces, boludo! Las cuelgo arriba de la barra y esto es Ibiza JAJA."],
	&"hielo": ["Tavo", "¡El hielo! Vos sí que sabés, amigooo. Adentro siempre se quedan sin."],
}

@export var grupo: Node3D
@export var entrada: Marker3D
@export var texto_corte: String = "Entran al 264. La base te pega en el pecho apenas cruzás la puerta."
## Puertas que se cierran una vez adentro (la de la calle y el portón) y las hojas abiertas que se sacan.
@export var puertas_cerradas: Array[Node3D] = []
@export var puertas_abiertas: Array[Node3D] = []
## Los pibes adentro del boliche: aparecen recién cuando entrás.
@export var grupo_adentro: Node3D

## Lo pone main: lo que tenés en el inventario.
var objetos: Array[StringName] = []
var _active: bool = false
var _player: Player = null

@onready var _area: Area3D = $Acercarse


func _ready() -> void:
	_area.body_entered.connect(_on_body_entered)


func setup(active: bool, player: Player) -> void:
	_active = active
	_player = player
	_set_group_visible(active)
	_set_doors_closed(not active)
	_set_visible(grupo_adentro, not active)


func speakers() -> Array[Npc]:
	var result: Array[Npc] = []
	for npc: Npc in grupo.get_children():
		result.append(npc)
	return result


func _on_body_entered(body: Node3D) -> void:
	if not _active or body != _player:
		return
	_active = false
	for npc: Npc in speakers():
		var to := _player.global_position - npc.global_position
		npc.rotation.y = atan2(to.x, to.z)
	dialogue_requested.emit(_charla(), cut_requested.emit.bind(texto_corte, _enter, completed.emit.bind(task_id)))


func _charla() -> DialogueLine:
	var seq: Array = [
		["Tomi", "Llegamos, muchachos. El famoso 264."],
		["Mauri", "¡Se escucha desde acá, boludo! Esa base me está llamando."],
	]
	var trajo := false
	for item_id: StringName in LINEAS_OBJETOS:
		if item_id in objetos:
			seq.append(LINEAS_OBJETOS[item_id])
			trajo = true
	if not trajo:
		seq.append(["Sosa", "¿Y vos? ¿Viniste con las manos vacías? Típico, wachin."])
	seq.append_array([
		["Tomi", "Yo no entro, eh. Tengo novia, y si se entera que estuve en el 264 me mata."],
		["Tomi", "Me quedo acá en el auto, a la vuelta. Si pasa algo, salen por el portón de atrás y me chiflan."],
		["Tavo", "Pablo dijo que venía más tarde. Pórtense bien, ¿eh?"],
		["Sosa", "Si aparece Pablo, nadie se separa. Nadie."],
		["Supra", "Dale, papu, entremos que se llena :v"],
	])
	var first: DialogueLine = null
	var last: DialogueLine = null
	for entry: Array in seq:
		var line := DialogueLine.new()
		line.speaker = entry[0]
		line.text = entry[1]
		if last == null:
			first = line
		else:
			last.next = line
		last = line
	return first


func _enter() -> void:
	_set_group_visible(false)
	_set_doors_closed(true)
	_set_visible(grupo_adentro, true)
	_player.global_transform = entrada.global_transform


func _set_doors_closed(closed: bool) -> void:
	for door: Node3D in puertas_cerradas:
		door.visible = closed
		for body: StaticBody3D in door.find_children("*", "StaticBody3D", true, false) + ([door] if door is StaticBody3D else []):
			body.set_deferred("collision_layer", 1 if closed else 0)
	for door: Node3D in puertas_abiertas:
		door.visible = not closed


func _set_group_visible(value: bool) -> void:
	_set_visible(grupo, value)


func _set_visible(node: Node3D, value: bool) -> void:
	if node == null:
		return
	node.visible = value
	node.process_mode = Node.PROCESS_MODE_INHERIT if value else Node.PROCESS_MODE_DISABLED
