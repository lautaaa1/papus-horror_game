class_name MenuAmistad
extends CanvasLayer
## Menú de amistad: cada amigo en un circulito con su modelo 3D (mini cámara), su barra y su nivel.

const NPC_SCENE: PackedScene = preload("res://src/entities/npc/npc.tscn")
const CIRCLE_SHADER: Shader = preload("res://src/ui/amistad/circulo.gdshader")
const PORTRAIT_SIZE: int = 96
const SKELETON_PATH: String = "Modelo/Esqueleto/Skeleton3D"
const FACE_HEIGHT: float = 0.9

@onready var _rows: VBoxContainer = %Filas


func _ready() -> void:
	hide()


func open(amigos: Amigos, valores: Dictionary) -> void:
	for child: Node in _rows.get_children():
		child.queue_free()
	for amigo: AmigoData in amigos.amigos:
		var valor: int = int(valores.get(amigo.id, amigos.inicial))
		_rows.add_child(_make_row(amigo, valor, amigos.nivel(valor)))
	show()


func close() -> void:
	hide()
	for child: Node in _rows.get_children():
		child.queue_free()


func _make_row(amigo: AmigoData, valor: int, nivel: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	row.add_child(_make_portrait(amigo))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	var title := Label.new()
	title.text = "%s — %s" % [amigo.nombre, nivel]
	title.add_theme_font_size_override("font_size", 20)
	info.add_child(title)
	var bar := ProgressBar.new()
	bar.max_value = Amigos.MAX
	bar.value = valor
	bar.custom_minimum_size = Vector2(320, 18)
	info.add_child(bar)
	row.add_child(info)
	return row


func _make_portrait(amigo: AmigoData) -> Control:
	var container := SubViewportContainer.new()
	container.stretch = true
	container.custom_minimum_size = Vector2(PORTRAIT_SIZE, PORTRAIT_SIZE)
	var material := ShaderMaterial.new()
	material.shader = CIRCLE_SHADER
	container.material = material
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.size = Vector2i(PORTRAIT_SIZE * 2, PORTRAIT_SIZE * 2)
	container.add_child(viewport)
	var npc := NPC_SCENE.instantiate() as Npc
	npc.character_texture = amigo.textura
	npc.height_m = amigo.altura
	npc.body_shapes = amigo.formas
	# Quieto: sin física (si no, la gravedad lo tira para abajo), pero respirando y mirando a la cámara.
	npc.process_mode = Node.PROCESS_MODE_DISABLED
	viewport.add_child(npc)
	npc.get_node("Animador").process_mode = Node.PROCESS_MODE_ALWAYS
	_add_accessory(npc, amigo)
	var face := Vector3(0, amigo.altura * FACE_HEIGHT, 0)
	var camera := Camera3D.new()
	camera.fov = 28.0
	camera.position = face + Vector3(0, 0.02, 0.9)
	camera.rotation.x = atan2(-0.02, 0.9)
	viewport.add_child(camera)
	var light := DirectionalLight3D.new()
	viewport.add_child(light)
	light.rotation_degrees = Vector3(-30, 20, 0)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = Color(0.12, 0.12, 0.14)
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color(0.6, 0.6, 0.65)
	viewport.add_child(environment)
	return container


func _add_accessory(npc: Npc, amigo: AmigoData) -> void:
	if amigo.accesorio == null:
		return
	var skeleton := npc.get_node(SKELETON_PATH) as Skeleton3D
	var attachment := BoneAttachment3D.new()
	attachment.bone_name = "Head"
	skeleton.add_child(attachment)
	var accessory := amigo.accesorio.instantiate()
	for key: Variant in amigo.accesorio_props:
		accessory.set(key, amigo.accesorio_props[key])
	attachment.add_child(accessory)
