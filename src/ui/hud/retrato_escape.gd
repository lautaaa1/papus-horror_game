class_name RetratoEscape
extends CanvasLayer
## Arriba en el medio: un círculo con el personaje en 3D (una copia que respira) y al lado un texto con un timer.

const SIZE: int = 112
const CIRCLE_SHADER: String = """
shader_type canvas_item;
uniform vec4 borde : source_color = vec4(0.85, 0.15, 0.15, 1.0);
void fragment() {
	float d = distance(UV, vec2(0.5));
	if (d > 0.5) discard;
	COLOR = d > 0.46 ? borde : texture(TEXTURE, UV);
}
"""

var _viewport: SubViewport
var _tiempo: Label


func mostrar(personaje: Npc, texto: String) -> void:
	layer = 12
	var box := HBoxContainer.new()
	box.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	box.offset_top = 18.0
	box.offset_left = -260.0
	box.offset_right = 260.0
	box.add_theme_constant_override(&"separation", 16)
	add_child(box)
	_viewport = SubViewport.new()
	_viewport.size = Vector2i(SIZE * 2, SIZE * 2)
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	add_child(_viewport)
	_build_stage(personaje)
	var circle := TextureRect.new()
	circle.texture = _viewport.get_texture()
	circle.custom_minimum_size = Vector2(SIZE, SIZE)
	circle.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	var material := ShaderMaterial.new()
	material.shader = Shader.new()
	material.shader.code = CIRCLE_SHADER
	circle.material = material
	box.add_child(circle)
	var texts := VBoxContainer.new()
	texts.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(texts)
	var label := _label(texto, 22)
	texts.add_child(label)
	_tiempo = _label("", 40)
	_tiempo.add_theme_color_override(&"font_color", Color(1.0, 0.35, 0.3))
	texts.add_child(_tiempo)


func set_tiempo(segundos: float) -> void:
	var s := maxi(ceili(segundos), 0)
	_tiempo.text = "%d:%02d" % [s / 60, s % 60]


func _build_stage(personaje: Npc) -> void:
	var copy := load(personaje.scene_file_path).instantiate() as Npc
	copy.character_texture = personaje.character_texture
	copy.height_m = personaje.height_m
	copy.body_shapes = personaje.body_shapes
	for child: Node in personaje.get_children():
		if child.owner != null and child.owner != personaje:
			copy.add_child(child.duplicate())
	_viewport.add_child(copy)
	copy.remove_from_group(Npc.GROUP)
	copy.set_physics_process(false)
	copy.position = Vector3.ZERO
	copy.rotation = Vector3.ZERO
	var animator := copy.get_node_or_null(^"Animador")
	if animator != null:
		for property: StringName in [&"sitting", &"run", &"lean", &"knife_arm", &"arms_up", &"reach"]:
			animator.set(property, 0.0)
		animator.set(&"look_at_player", false)
	var face := copy.height_m * 0.9
	var camera := Camera3D.new()
	camera.fov = 30.0
	_viewport.add_child(camera)
	camera.position = Vector3(0.0, face, 1.1)
	camera.look_at(Vector3(0.0, face - 0.05, 0.0))
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-25.0, 25.0, 0.0)
	light.light_energy = 1.3
	_viewport.add_child(light)
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.12, 0.02, 0.02)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.6, 0.55, 0.55)
	var world := WorldEnvironment.new()
	world.environment = environment
	_viewport.add_child(world)


func _label(texto: String, size: int) -> Label:
	var label := Label.new()
	label.text = texto
	label.add_theme_font_size_override(&"font_size", size)
	label.add_theme_color_override(&"font_outline_color", Color.BLACK)
	label.add_theme_constant_override(&"outline_size", 6)
	return label
