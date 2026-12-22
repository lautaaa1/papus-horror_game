class_name MinijuegoPingPong
extends Minijuego
## Ping pong con el Sosa: 60 segundos de partido, hay que hacerle más puntos. Tu paleta sigue al mouse (o W/S).

const FIELD: Vector2 = Vector2(640, 360)
const PADDLE: Vector2 = Vector2(12, 70)
const BALL_SIZE: float = 12.0
const TIME_LIMIT: float = 60.0
const BALL_SPEED: float = 300.0
const SPEED_UP: float = 1.06
const KEY_SPEED: float = 380.0
const AI_SPEED: float = 250.0
const AMOUNT_WIN: int = 15
const AMOUNT_TIE: int = 10
const AMOUNT_LOSE: int = 5
const PLAYER_POINT_LINES: Array[String] = ["Suerte, wachin.", "Eso fue lag.", "Me cegó la bombita.", "La pelota está floja, no vale."]
const SOSA_POINT_LINES: Array[String] = ["Ja. Down.", "Lo leí en un libro de ping pong.", "Así se juega, boludin.", "Ni la viste."]

var _time_left: float = TIME_LIMIT
var _ball_velocity: Vector2 = Vector2.ZERO
var _score_player: int = 0
var _score_sosa: int = 0

var _field: Panel
var _player: ColorRect
var _sosa: ColorRect
var _ball: ColorRect
var _score: Label


func _ready() -> void:
	var content := build_frame("PING PONG CON EL SOSA", "Sosa", FIELD + Vector2(0, 40))
	_score = Label.new()
	_score.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score.add_theme_font_size_override("font_size", 26)
	content.add_child(_score)
	_field = Panel.new()
	_field.custom_minimum_size = FIELD
	_field.clip_contents = true
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.05, 0.25, 0.4)
	style.set_border_width_all(3)
	style.border_color = Color.WHITE
	_field.add_theme_stylebox_override("panel", style)
	content.add_child(_field)
	var net := ColorRect.new()
	net.color = Color(1, 1, 1, 0.5)
	net.position = Vector2(FIELD.x / 2.0 - 1.0, 0)
	net.size = Vector2(2, FIELD.y)
	_field.add_child(net)
	_player = _rect(PADDLE, Color(1, 0.85, 0.4))
	_player.position = Vector2(20, (FIELD.y - PADDLE.y) / 2.0)
	_sosa = _rect(PADDLE, Color(0.2, 0.3, 0.9))
	_sosa.position = Vector2(FIELD.x - 20 - PADDLE.x, (FIELD.y - PADDLE.y) / 2.0)
	_ball = _rect(Vector2(BALL_SIZE, BALL_SIZE), Color.WHITE)
	_serve(1)
	_update_score()
	say("Dale, wachin. Un minuto. Si me ganás te respeto. Un poco.")


func _process(delta: float) -> void:
	if _ended:
		return
	_time_left -= delta
	set_clock("%d s" % ceili(maxf(_time_left, 0.0)))
	if _time_left <= 0.0:
		_finish()
		return
	_move_player(delta)
	_move_sosa(delta)
	_move_ball(delta)


func _move_player(delta: float) -> void:
	var y := _player.position.y
	var mouse_y := _field.get_local_mouse_position().y - PADDLE.y / 2.0
	if Input.is_key_pressed(KEY_W):
		y -= KEY_SPEED * delta
	elif Input.is_key_pressed(KEY_S):
		y += KEY_SPEED * delta
	else:
		y = mouse_y
	_player.position.y = clampf(y, 0.0, FIELD.y - PADDLE.y)


func _move_sosa(delta: float) -> void:
	var target := _ball.position.y + BALL_SIZE / 2.0 - PADDLE.y / 2.0
	if _ball_velocity.x < 0.0:
		target = (FIELD.y - PADDLE.y) / 2.0
	_sosa.position.y = clampf(move_toward(_sosa.position.y, target, AI_SPEED * delta), 0.0, FIELD.y - PADDLE.y)


func _move_ball(delta: float) -> void:
	_ball.position += _ball_velocity * delta
	if _ball.position.y <= 0.0 or _ball.position.y >= FIELD.y - BALL_SIZE:
		_ball.position.y = clampf(_ball.position.y, 0.0, FIELD.y - BALL_SIZE)
		_ball_velocity.y = -_ball_velocity.y
	var ball_rect := Rect2(_ball.position, Vector2(BALL_SIZE, BALL_SIZE))
	if _ball_velocity.x < 0.0 and ball_rect.intersects(Rect2(_player.position, PADDLE)):
		_bounce(_player, 1.0)
	elif _ball_velocity.x > 0.0 and ball_rect.intersects(Rect2(_sosa.position, PADDLE)):
		_bounce(_sosa, -1.0)
	if _ball.position.x < -BALL_SIZE:
		_score_sosa += 1
		say(SOSA_POINT_LINES.pick_random())
		_serve(1)
	elif _ball.position.x > FIELD.x:
		_score_player += 1
		say(PLAYER_POINT_LINES.pick_random())
		_serve(-1)
	_update_score()


func _bounce(paddle: ColorRect, direction: float) -> void:
	var offset := (_ball.position.y + BALL_SIZE / 2.0 - paddle.position.y - PADDLE.y / 2.0) / (PADDLE.y / 2.0)
	var speed := _ball_velocity.length() * SPEED_UP
	_ball_velocity = Vector2(direction, clampf(offset, -1.0, 1.0) * 0.8).normalized() * speed


func _serve(direction: int) -> void:
	_ball.position = (FIELD - Vector2(BALL_SIZE, BALL_SIZE)) / 2.0
	_ball_velocity = Vector2(direction, randf_range(-0.5, 0.5)).normalized() * BALL_SPEED


func _update_score() -> void:
	_score.text = "Vos %d  —  %d Sosa" % [_score_player, _score_sosa]


func _finish() -> void:
	if _score_player > _score_sosa:
		won = true
		end_game(AMOUNT_WIN, "Bueno... ganaste. Seguro la paleta tuya era mejor. Pero bien, wachin.")
	elif _score_player == _score_sosa:
		end_game(AMOUNT_TIE, "Empate. Técnicamente gané yo, pero te lo dejo.")
	else:
		end_game(AMOUNT_LOSE, "Te gané, down. Lo sabía. Lo leí.")


func _rect(rect_size: Vector2, color: Color) -> ColorRect:
	var rect := ColorRect.new()
	rect.size = rect_size
	rect.color = color
	_field.add_child(rect)
	return rect
