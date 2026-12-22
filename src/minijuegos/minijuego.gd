class_name Minijuego
extends CanvasLayer
## Base de los minijuegos: cuando termina avisa cuánta amistad suma.
## Trae un marco simple (fondo, título, reloj y comentario del amigo) para armar la UI por código.

signal finished(amount: int)

const END_WAIT: float = 2.5
const AMIGOS: Amigos = preload("res://src/systems/amistad/amigos.tres")
const NPC_SCENE: PackedScene = preload("res://src/entities/npc/npc.tscn")
const SKELETON_PATH: String = "Modelo/Esqueleto/Skeleton3D"

var _frame_comment: Label
var _frame_speaker: String = ""
var _frame_clock: Label
var _ended: bool = false
var stage: Node3D
## El avatar del jugador (lo pone main), para los minijuegos donde se ve tu personaje.
var player_avatar: AvatarData
## Si ganaste (lo marca cada minijuego antes de terminar); sirve para premios como el Flipper.
var won: bool = false
var music_player: AudioStreamPlayer
var stage_camera: Camera3D


## Devuelve el contenedor del medio, donde va el juego.
func build_frame(title: String, speaker: String, content_size: Vector2) -> VBoxContainer:
	layer = 5
	_frame_speaker = speaker
	var background := ColorRect.new()
	background.color = Color(0.03, 0.03, 0.04, 0.95)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var root := VBoxContainer.new()
	root.anchor_left = 0.5
	root.anchor_top = 0.5
	root.anchor_right = 0.5
	root.anchor_bottom = 0.5
	var half := (content_size + Vector2(0, 140)) / 2.0
	root.offset_left = -half.x
	root.offset_top = -half.y
	root.offset_right = half.x
	root.offset_bottom = half.y
	root.add_theme_constant_override("separation", 10)
	background.add_child(root)
	var header := HBoxContainer.new()
	root.add_child(header)
	var title_label := Label.new()
	title_label.text = title
	title_label.add_theme_font_size_override("font_size", 24)
	title_label.add_theme_color_override("font_color", Color(1, 0.8, 0.35))
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_label)
	_frame_clock = Label.new()
	_frame_clock.add_theme_font_size_override("font_size", 24)
	header.add_child(_frame_clock)
	var content := VBoxContainer.new()
	content.custom_minimum_size = content_size
	content.add_theme_constant_override("separation", 10)
	root.add_child(content)
	_frame_comment = Label.new()
	_frame_comment.autowrap_mode = TextServer.AUTOWRAP_WORD
	_frame_comment.custom_minimum_size = Vector2(content_size.x, 50)
	_frame_comment.add_theme_font_size_override("font_size", 18)
	root.add_child(_frame_comment)
	return content


func say(line: String) -> void:
	_frame_comment.text = "%s: %s" % [_frame_speaker, line]


func set_clock(text: String) -> void:
	_frame_clock.text = text


func end_game(amount: int, line: String) -> void:
	if _ended:
		return
	_ended = true
	say(line)
	if music_player != null:
		create_tween().tween_property(music_player, "volume_db", -40.0, END_WAIT)
	await get_tree().create_timer(END_WAIT).timeout
	finished.emit(amount)


## Escena 3D a pantalla completa (mundo propio) con piso, luz y cámara. Devuelve la raíz donde poner cosas.
func build_stage(floor_color: Color, sky_color: Color) -> Node3D:
	layer = 5
	var container := SubViewportContainer.new()
	container.stretch = true
	container.set_anchors_preset(Control.PRESET_FULL_RECT)
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(container)
	var viewport := SubViewport.new()
	viewport.own_world_3d = true
	viewport.audio_listener_enable_3d = true
	container.add_child(viewport)
	stage = Node3D.new()
	viewport.add_child(stage)
	var environment := WorldEnvironment.new()
	environment.environment = Environment.new()
	environment.environment.background_mode = Environment.BG_COLOR
	environment.environment.background_color = sky_color
	environment.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color = Color(0.55, 0.55, 0.6)
	stage.add_child(environment)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-50, 30, 0)
	light.shadow_enabled = true
	stage.add_child(light)
	var floor_body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(30, 1, 30)
	shape.shape = box
	shape.position.y = -0.5
	floor_body.add_child(shape)
	stage.add_child(floor_body)
	add_box(stage, Vector3(0, -0.05, 0), Vector3(30, 0.1, 30), floor_color)
	stage_camera = Camera3D.new()
	stage_camera.fov = 60.0
	stage.add_child(stage_camera)
	return stage


## Título y reloj arriba, comentario del amigo abajo, sobre la escena 3D.
func build_overlay(title: String, speaker: String) -> Control:
	_frame_speaker = speaker
	var overlay := Control.new()
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)
	var top := HBoxContainer.new()
	top.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top.offset_left = 24
	top.offset_right = -24
	top.offset_top = 16
	overlay.add_child(top)
	var title_label := Label.new()
	title_label.text = title
	title_label.add_theme_font_size_override("font_size", 24)
	title_label.add_theme_color_override("font_color", Color(1, 0.8, 0.35))
	title_label.add_theme_constant_override("outline_size", 6)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(title_label)
	_frame_clock = Label.new()
	_frame_clock.add_theme_font_size_override("font_size", 24)
	_frame_clock.add_theme_constant_override("outline_size", 6)
	top.add_child(_frame_clock)
	var bottom := PanelContainer.new()
	bottom.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bottom.offset_left = 24
	bottom.offset_right = -24
	bottom.offset_top = -90
	bottom.offset_bottom = -16
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0.6)
	style.set_content_margin_all(12)
	bottom.add_theme_stylebox_override("panel", style)
	bottom.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(bottom)
	_frame_comment = Label.new()
	_frame_comment.autowrap_mode = TextServer.AUTOWRAP_WORD
	_frame_comment.add_theme_font_size_override("font_size", 18)
	bottom.add_child(_frame_comment)
	return overlay


func add_box(parent: Node3D, center: Vector3, box_size: Vector3, color: Color) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = box_size
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	mesh.material = material
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = center
	parent.add_child(instance)
	return instance


## Un amigo de amigos.tres dentro de la escena (con su textura, altura, formas y accesorio).
func spawn_friend(id: StringName, position: Vector3, yaw: float) -> Npc:
	var data: AmigoData = null
	for amigo: AmigoData in AMIGOS.amigos:
		if amigo.id == id:
			data = amigo
	var npc := NPC_SCENE.instantiate() as Npc
	npc.character_texture = data.textura
	npc.height_m = data.altura
	npc.body_shapes = data.formas
	npc.name = data.nombre
	stage.add_child(npc)
	npc.global_position = position
	npc.rotation.y = yaw
	if data.accesorio != null:
		var attachment := BoneAttachment3D.new()
		attachment.bone_name = "Head"
		(npc.get_node(SKELETON_PATH) as Skeleton3D).add_child(attachment)
		var accessory := data.accesorio.instantiate()
		for key: Variant in data.accesorio_props:
			accessory.set(key, data.accesorio_props[key])
		attachment.add_child(accessory)
	return npc


## Mano del jugador (primera persona), colgada de la cámara.
func add_player_hand(local_position: Vector3) -> Node3D:
	var hand := Node3D.new()
	stage_camera.add_child(hand)
	hand.position = local_position
	add_box(hand, Vector3(0, 0, 0.25), Vector3(0.11, 0.11, 0.5), Color(0.2, 0.22, 0.3))
	add_box(hand, Vector3(0, 0, -0.04), Vector3(0.09, 0.05, 0.12), Color(0.85, 0.65, 0.5))
	return hand


## Tema de fondo del minijuego, en loop. Al terminar el juego baja solo.
func play_music(stream: AudioStream, volume_db: float = -8.0) -> void:
	music_player = AudioStreamPlayer.new()
	music_player.stream = stream
	music_player.volume_db = volume_db
	music_player.finished.connect(music_player.play)
	add_child(music_player)
	music_player.play()


## Sonido suelto (un golpe, un botón); se borra solo cuando termina.
func play_sound(stream: AudioStream, volume_db: float = 0.0) -> void:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = volume_db
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()
