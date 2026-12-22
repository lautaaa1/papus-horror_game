class_name EntidadesBosque
extends RefCounted
## Modelos de la pesadilla del bosque: la cabeza gigante de Pablo (esfera con la cara recortada pegada al frente,
## como las caras de los personajes) y El Largo (el mismo Pablo, altísimo y de traje negro).

const FACE: Texture2D = preload("res://assets/textures/personajes/fotos/pablo_cabeza_gigante.png")
const LARGO_TEXTURE: Texture2D = preload("res://assets/textures/personajes/pablo_largo.png")
const SKIN: Color = Color(0.6, 0.47, 0.43)
## La cara (recortada en círculo) cubre todo el frente de la esfera, como en los personajes; atrás queda la piel.
## Un poco de brillo propio para que se vea en la oscuridad del bosque.
const HEAD_SHADER: String = """
shader_type spatial;
uniform sampler2D face : source_color, filter_linear;
uniform vec3 skin : source_color;
uniform float coverage = 0.97;
varying vec3 local_normal;
void vertex() { local_normal = NORMAL; }
void fragment() {
	vec2 uv = vec2(local_normal.x, -local_normal.y) / coverage * 0.5 + 0.5;
	vec4 picture = texture(face, clamp(uv, 0.0, 1.0));
	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
	float amount = picture.a * inside * smoothstep(-0.05, 0.25, local_normal.z);
	ALBEDO = mix(skin, picture.rgb, amount);
	EMISSION = ALBEDO * 0.35;
	ROUGHNESS = 0.8;
}
"""
const LARGO_HEIGHT: float = 2.9
const LARGO_THIN: float = 0.72


## Cabeza redonda gigante: la foto de la cara va pegada sobre la esfera (al frente, +Z) y el resto es piel.
static func head(radius: float) -> Node3D:
	var root := Node3D.new()
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 48
	mesh.rings = 24
	var shader := Shader.new()
	shader.code = HEAD_SHADER
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("face", FACE)
	material.set_shader_parameter("skin", SKIN)
	mesh.material = material
	var node := MeshInstance3D.new()
	node.mesh = mesh
	root.add_child(node)
	return root


## El Largo: el modelo de Pablo de siempre, con traje negro, estirado a casi 3 metros y más flaco.
static func largo(npc_scene: PackedScene) -> Npc:
	var npc := npc_scene.instantiate() as Npc
	npc.name = "ElLargo"
	npc.character_texture = LARGO_TEXTURE
	npc.height_m = LARGO_HEIGHT
	return npc


## Termina de armar a El Largo cuando ya está en la escena: quieto, flaco y sin mirar a nadie.
static func setup_largo(npc: Npc) -> void:
	npc.set_physics_process(false)
	var model := npc.get_node_or_null("Modelo") as Node3D
	if model != null:
		model.scale = Vector3(model.scale.x * LARGO_THIN, model.scale.y, model.scale.z * LARGO_THIN)
	var animator := npc.get_node_or_null("Animador") as NpcAnimator
	if animator != null:
		animator.look_at_player = false
