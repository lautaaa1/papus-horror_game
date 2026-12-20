class_name Avatar
extends Node3D

const SHAPE_BAGGY: StringName = &"Baggy"
const SHAPE_GORDITO: StringName = &"Gordito"

@export var body_mesh: MeshInstance3D
@export var gorra_color: Color = Color(0.08, 0.08, 0.09)

var _rulos_material: StandardMaterial3D = StandardMaterial3D.new()

@onready var _peluca: PelucaRulos = %PelucaRulos
@onready var _gorra: Gorra = %Gorra


func _ready() -> void:
	_rulos_material.roughness = 1.0
	_peluca.material_override = _rulos_material
	(_gorra.material_override as StandardMaterial3D).albedo_color = gorra_color


func apply(data: AvatarData) -> void:
	var material := body_mesh.get_active_material(0) as ShaderMaterial
	material.set_shader_parameter("piel", data.piel)
	material.set_shader_parameter("pelo", data.pelo)
	material.set_shader_parameter("ojos", data.ojos)
	material.set_shader_parameter("arriba", data.arriba_color)
	material.set_shader_parameter("abajo", data.abajo_color)
	material.set_shader_parameter("zapatillas", data.zapatillas)
	material.set_shader_parameter("pelo_estilo", data.pelo_estilo)
	material.set_shader_parameter("manga_larga", data.arriba == AvatarData.Arriba.BUZO)
	material.set_shader_parameter("pantalon_largo", data.abajo != AvatarData.Abajo.SHORT)
	material.set_shader_parameter("jean", data.abajo == AvatarData.Abajo.JEAN)
	_peluca.visible = data.pelo_estilo == AvatarData.PeloEstilo.RULOS
	_rulos_material.albedo_color = data.pelo
	_gorra.visible = data.pelo_estilo == AvatarData.PeloEstilo.GORRA
	_set_shape(SHAPE_BAGGY, data.abajo == AvatarData.Abajo.JEAN)
	_set_shape(SHAPE_GORDITO, data.contextura == AvatarData.Contextura.GORDITO)


func _set_shape(shape_name: StringName, active: bool) -> void:
	var index := body_mesh.find_blend_shape_by_name(shape_name)
	if index >= 0:
		body_mesh.set_blend_shape_value(index, 1.0 if active else 0.0)
