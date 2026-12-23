class_name LlamadaDiscord
extends CanvasLayer
## Pantalla de llamada estilo Discord: un cuadro por participante, el que habla se ilumina.

const TILE_SIZE: Vector2 = Vector2(220, 165)
const TILE_COLOR: Color = Color(0.17, 0.18, 0.19)
const SPEAKING_COLOR: Color = Color(0.14, 0.65, 0.35)
const AVATAR_COLOR: Color = Color(0.35, 0.4, 0.95)
const BORDER: int = 3

var _tiles: Dictionary[String, StyleBoxFlat] = {}
var _tile_nodes: Dictionary[String, Control] = {}
var _fotos: Dictionary[String, Texture2D] = {}
var _ghost: String = ""
var _ghost_time: float = 0.0

@onready var _grid: GridContainer = %Grilla
@onready var _canal: Label = %Canal
@onready var _ring: AudioStreamPlayer = %Ring
@onready var _join: AudioStreamPlayer = %Unirse
@onready var _breath: AudioStreamPlayer = %Respiracion
@onready var _scream: AudioStreamPlayer = %Grito
@onready var _screamer: Control = %Screamer
@onready var _screamer_photo: TextureRect = %FotoScreamer


func _ready() -> void:
	hide()
	_screamer.hide()
	(_ring.stream as AudioStreamOggVorbis).loop = true


func start_ringing() -> void:
	_ring.play()


func stop_ringing() -> void:
	_ring.stop()


func open(data: LlamadaData, player_name: String) -> void:
	for child: Node in _grid.get_children():
		child.queue_free()
	_tiles.clear()
	_tile_nodes.clear()
	_fotos.clear()
	_canal.text = data.canal
	_ghost = data.fantasma
	for participante: ParticipanteLlamada in data.participantes:
		_add_tile(participante.nombre, participante.foto)
	_add_tile(player_name, null)
	show()
	_join.play()


func close() -> void:
	hide()
	_ghost = ""
	_breath.stop()
	_screamer.hide()


## Alguien entra a la llamada en el medio (suena el "unirse").
func add_participant(tile_name: String, foto: Texture2D) -> void:
	if _tile_nodes.has(tile_name):
		return
	_add_tile(tile_name, foto)
	_join.play()


func remove_participant(tile_name: String) -> void:
	if _tile_nodes.has(tile_name):
		_tile_nodes[tile_name].queue_free()
		_tile_nodes.erase(tile_name)
		_tiles.erase(tile_name)


## Respiración en loop (si hay audio cargado en el nodo Respiracion).
func play_breathing() -> void:
	if _breath.stream != null:
		_breath.play()


## Grito: la cara del fantasma de golpe a pantalla completa, temblando.
func screamer() -> void:
	_breath.stop()
	if _scream.stream != null:
		_scream.play()
	_screamer_photo.texture = _fotos.get(_ghost)
	_screamer.modulate = Color(1, 0.6, 0.6, 1)
	_screamer_photo.position = Vector2.ZERO
	_screamer_photo.scale = Vector2.ONE
	_screamer.show()
	var tween := create_tween()
	tween.tween_property(_screamer_photo, "scale", Vector2(1.25, 1.25), 0.56)
	var shake := create_tween()
	for i: int in 14:
		shake.tween_property(_screamer_photo, "position", Vector2(randf_range(-30, 30), randf_range(-30, 30)), 0.04)
	tween.tween_property(_screamer, "modulate:a", 0.0, 0.5)
	tween.tween_callback(_screamer.hide)


func _process(delta: float) -> void:
	if _ghost.is_empty() or not _tiles.has(_ghost):
		return
	_ghost_time += delta
	var talking := fmod(_ghost_time, 0.7) < 0.35 or fmod(_ghost_time * 1.7, 1.0) < 0.15
	_tiles[_ghost].border_color = SPEAKING_COLOR if talking else TILE_COLOR


func set_speaker(speaker: String) -> void:
	for tile_name: String in _tiles:
		if tile_name == _ghost:
			continue
		_tiles[tile_name].border_color = SPEAKING_COLOR if tile_name == speaker else TILE_COLOR


func _anchor(control: Control, anchor_min: Vector2, anchor_max: Vector2, offsets: Rect2) -> void:
	control.anchor_left = anchor_min.x
	control.anchor_top = anchor_min.y
	control.anchor_right = anchor_max.x
	control.anchor_bottom = anchor_max.y
	control.offset_left = offsets.position.x
	control.offset_top = offsets.position.y
	control.offset_right = offsets.position.x + offsets.size.x
	control.offset_bottom = offsets.position.y + offsets.size.y


func _add_tile(tile_name: String, foto: Texture2D) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = TILE_COLOR
	style.border_color = TILE_COLOR
	style.set_border_width_all(BORDER)
	style.set_corner_radius_all(8)
	style.set_content_margin_all(BORDER)
	var tile := PanelContainer.new()
	tile.custom_minimum_size = TILE_SIZE
	tile.add_theme_stylebox_override("panel", style)
	var content := Control.new()
	tile.add_child(content)
	if foto != null:
		var picture := TextureRect.new()
		picture.texture = foto
		picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		picture.set_anchors_preset(Control.PRESET_FULL_RECT)
		picture.clip_contents = true
		content.add_child(picture)
	else:
		var circle := Label.new()
		circle.text = tile_name.left(1).to_upper()
		circle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		circle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		circle.add_theme_font_size_override("font_size", 56)
		var circle_style := StyleBoxFlat.new()
		circle_style.bg_color = AVATAR_COLOR
		circle_style.set_corner_radius_all(48)
		circle.add_theme_stylebox_override("normal", circle_style)
		_anchor(circle, Vector2(0.5, 0.5), Vector2(0.5, 0.5), Rect2(-48, -48, 96, 96))
		content.add_child(circle)
	var name_label := Label.new()
	name_label.text = " %s " % tile_name
	var name_style := StyleBoxFlat.new()
	name_style.bg_color = Color(0, 0, 0, 0.6)
	name_style.set_corner_radius_all(4)
	name_label.add_theme_stylebox_override("normal", name_style)
	_anchor(name_label, Vector2(0, 1), Vector2(0, 1), Rect2(6, -32, 0, 26))
	content.add_child(name_label)
	_grid.add_child(tile)
	_tiles[tile_name] = style
	_tile_nodes[tile_name] = tile
	if foto != null:
		_fotos[tile_name] = foto
