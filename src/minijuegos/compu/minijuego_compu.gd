class_name MinijuegoCompu
extends Minijuego
## Armar una compu con el Sosa: arrastrar cada pieza a su lugar en 60 segundos. El cooler va después del procesador.

const TIME_LIMIT: float = 60.0
const WRONG_PENALTY: float = 5.0
const TRIVIA_EVERY: float = 15.0
const END_WAIT: float = 2.5
const AMOUNT_PERFECT: int = 15
const AMOUNT_ERRORS: int = 10
const AMOUNT_FAILED: int = 5

const SLOTS: Array[Dictionary] = [
	{"id": &"cpu", "accepts": &"cpu", "label": "Procesador", "rect": Rect2(190, 50, 120, 90)},
	{"id": &"cooler", "accepts": &"cooler", "needs": &"cpu", "label": "Cooler\n(sobre el procesador)", "rect": Rect2(190, 150, 120, 60)},
	{"id": &"ram_a", "accepts": &"ram", "label": "RAM", "rect": Rect2(340, 40, 40, 150)},
	{"id": &"ram_b", "accepts": &"ram", "label": "RAM", "rect": Rect2(390, 40, 40, 150)},
	{"id": &"gpu", "accepts": &"gpu", "label": "Placa de video", "rect": Rect2(60, 240, 360, 50)},
	{"id": &"fuente", "accepts": &"fuente", "label": "Fuente", "rect": Rect2(40, 330, 190, 70)},
	{"id": &"disco", "accepts": &"disco", "label": "Disco", "rect": Rect2(330, 330, 130, 70)},
]
const PARTS: Array[Array] = [
	[&"cpu", "Procesador"], [&"ram", "Memoria RAM"], [&"ram", "Memoria RAM"], [&"gpu", "Placa de video"],
	[&"fuente", "Fuente"], [&"disco", "Disco"], [&"cooler", "Cooler"],
]
const GOOD_LINES: Array[String] = ["Bien ahí, boludin.", "Eso, wachin.", "Mirá vos, sabe.", "Joya."]
const TRIVIA_LINES: Array[String] = [
	"La pasta térmica se pone con los dedos, así se calienta parejo. Es así, no me discutas.",
	"Si la compu anda lenta, la ponés al lado de la heladera. El frío la acelera. Lo leí.",
	"Los cables azules son más rápidos que los negros, wachin.",
	"La RAM se limpia soplándola. Ya te lo dije.",
]

var _time_left: float = TIME_LIMIT
var _trivia_timer: float = TRIVIA_EVERY
var _errors: int = 0
var _done: bool = false
var _slots: Dictionary = {}

var _board: Panel
var _parts_box: VBoxContainer
var _time_label: Label
var _comment: Label
var _power: Button


func _ready() -> void:
	layer = 5
	_build_ui()
	_say("Wachin, dale. Arrastrá cada pieza a su lugar. Tenés un minuto.")


func _process(delta: float) -> void:
	if _done:
		return
	_time_left -= delta
	_trivia_timer -= delta
	if _trivia_timer <= 0.0:
		_trivia_timer = TRIVIA_EVERY
		_say(TRIVIA_LINES.pick_random())
	_time_label.text = "%d s" % ceili(maxf(_time_left, 0.0))
	if _time_left <= 0.0:
		_finish(false)


func try_place(slot: Ranura, part: Pieza) -> void:
	if _done or slot.filled:
		return
	var info: Dictionary = _slots[slot.slot_id]
	if part.part_id != info.accepts:
		_wrong("¡Ahí no, down! Eso es %s." % part.label_text.to_lower())
		return
	if info.has("needs") and not (_slots_by_id(info.needs) as Ranura).filled:
		_wrong("Primero el procesador, wachin. El cooler va arriba.")
		return
	slot.fill(part.label_text)
	part.queue_free()
	_say(GOOD_LINES.pick_random())
	_power.disabled = not _all_filled()


func _wrong(line: String) -> void:
	_errors += 1
	_time_left -= WRONG_PENALTY
	_say(line)


func _all_filled() -> bool:
	for slot: Ranura in _board.get_children().filter(func(n: Node) -> bool: return n is Ranura):
		if not slot.filled:
			return false
	return true


func _slots_by_id(id: StringName) -> Ranura:
	for slot: Ranura in _board.get_children().filter(func(n: Node) -> bool: return n is Ranura):
		if slot.slot_id == id:
			return slot
	return null


func _on_power_pressed() -> void:
	_finish(true)


func _finish(success: bool) -> void:
	_done = true
	_power.disabled = true
	var amount := AMOUNT_FAILED
	if success:
		amount = AMOUNT_PERFECT if _errors == 0 else AMOUNT_ERRORS
		_say("¡Prendió! A este lo banco...giendo. JAJA mentira, quedó joya.")
	else:
		_say("Se acabó el tiempo. Bueno, wachin, otra noche le seguimos.")
	await get_tree().create_timer(END_WAIT).timeout
	finished.emit(amount)


func _say(line: String) -> void:
	_comment.text = "Sosa: " + line


func _build_ui() -> void:
	var background := ColorRect.new()
	background.color = Color(0.03, 0.03, 0.04, 0.95)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(background)
	var root := VBoxContainer.new()
	root.anchor_left = 0.5
	root.anchor_top = 0.5
	root.anchor_right = 0.5
	root.anchor_bottom = 0.5
	root.offset_left = -380
	root.offset_top = -300
	root.offset_right = 380
	root.offset_bottom = 300
	root.add_theme_constant_override("separation", 12)
	background.add_child(root)
	_time_label = Label.new()
	_time_label.add_theme_font_size_override("font_size", 28)
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	root.add_child(_time_label)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 24)
	root.add_child(row)
	_board = Panel.new()
	_board.custom_minimum_size = Vector2(500, 430)
	var board_style := StyleBoxFlat.new()
	board_style.bg_color = Color(0.1, 0.25, 0.15)
	board_style.set_border_width_all(6)
	board_style.border_color = Color(0.35, 0.35, 0.38)
	_board.add_theme_stylebox_override("panel", board_style)
	row.add_child(_board)
	for info: Dictionary in SLOTS:
		var slot := Ranura.new(self, info.id, info.label)
		slot.position = info.rect.position
		slot.size = info.rect.size
		_board.add_child(slot)
		_slots[info.id] = info
	_parts_box = VBoxContainer.new()
	_parts_box.add_theme_constant_override("separation", 8)
	row.add_child(_parts_box)
	var parts := PARTS.duplicate()
	parts.shuffle()
	for part: Array in parts:
		_parts_box.add_child(Pieza.new(part[0], part[1]))
	_power = Button.new()
	_power.text = "Encender"
	_power.disabled = true
	_power.pressed.connect(_on_power_pressed)
	root.add_child(_power)
	_comment = Label.new()
	_comment.autowrap_mode = TextServer.AUTOWRAP_WORD
	_comment.custom_minimum_size = Vector2(760, 50)
	_comment.add_theme_font_size_override("font_size", 18)
	root.add_child(_comment)


class Pieza extends PanelContainer:
	var part_id: StringName
	var label_text: String

	func _init(id: StringName, text: String) -> void:
		part_id = id
		label_text = text
		custom_minimum_size = Vector2(200, 40)
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.25, 0.25, 0.3)
		style.set_corner_radius_all(4)
		add_theme_stylebox_override("panel", style)
		var label := Label.new()
		label.text = text
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(label)

	func _get_drag_data(_at_position: Vector2) -> Variant:
		var preview := Label.new()
		preview.text = label_text
		set_drag_preview(preview)
		return self


class Ranura extends Panel:
	var slot_id: StringName
	var filled: bool = false
	var _game: MinijuegoCompu
	var _label: Label
	var _style: StyleBoxFlat

	func _init(game: MinijuegoCompu, id: StringName, text: String) -> void:
		_game = game
		slot_id = id
		_style = StyleBoxFlat.new()
		_style.bg_color = Color(0, 0, 0, 0.35)
		_style.set_border_width_all(2)
		_style.border_color = Color(0.8, 0.8, 0.8, 0.6)
		add_theme_stylebox_override("panel", _style)
		_label = Label.new()
		_label.text = text
		_label.add_theme_font_size_override("font_size", 12)
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_label.autowrap_mode = TextServer.AUTOWRAP_WORD
		_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(_label)

	func fill(text: String) -> void:
		filled = true
		_label.text = text
		_style.bg_color = Color(0.2, 0.45, 0.25)
		_style.border_color = Color(0.5, 1, 0.6)

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		return data is MinijuegoCompu.Pieza and not filled

	func _drop_data(_at_position: Vector2, data: Variant) -> void:
		_game.try_place(self, data)
