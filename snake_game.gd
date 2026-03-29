extends Node2D

const GRID_W := 16
const GRID_H := 16
const CELL := 20.0
const MOVE_SEC := 0.18

var _snake: Array[Vector2i] = []
var _dir: Vector2i = Vector2i.RIGHT
var _next_dir: Vector2i = Vector2i.RIGHT
var _food: Vector2i = Vector2i.ZERO
var _acc: float = 0.0
var _game_over: bool = false


func _ready() -> void:
	_reset()


func _process(delta: float) -> void:
	if _game_over:
		queue_redraw()
		return
	_acc += delta
	if _acc >= MOVE_SEC:
		_acc = 0.0
		_dir = _next_dir
		_step()
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey and event.pressed and not event.echo):
		return
	var e := event as InputEventKey
	if _game_over:
		if e.keycode == KEY_SPACE:
			_reset()
		return
	if e.keycode == KEY_UP or e.keycode == KEY_W:
		if _dir != Vector2i.DOWN:
			_next_dir = Vector2i.UP
	elif e.keycode == KEY_DOWN or e.keycode == KEY_S:
		if _dir != Vector2i.UP:
			_next_dir = Vector2i.DOWN
	elif e.keycode == KEY_LEFT or e.keycode == KEY_A:
		if _dir != Vector2i.RIGHT:
			_next_dir = Vector2i.LEFT
	elif e.keycode == KEY_RIGHT or e.keycode == KEY_D:
		if _dir != Vector2i.LEFT:
			_next_dir = Vector2i.RIGHT


func _step() -> void:
	var head: Vector2i = _snake[0]
	var new_head: Vector2i = head + _dir
	if new_head.x < 0 or new_head.x >= GRID_W or new_head.y < 0 or new_head.y >= GRID_H:
		_game_over = true
		print("Game Over — 空格重开")
		return
	for i in range(_snake.size() - 1):
		if _snake[i] == new_head:
			_game_over = true
			print("Game Over — 空格重开")
			return
	var eat := new_head == _food
	_snake.insert(0, new_head)
	if eat:
		_spawn_food()
	else:
		_snake.pop_back()


func _spawn_food() -> void:
	var used := {}
	for c in _snake:
		used[c] = true
	var free: Array[Vector2i] = []
	for x in range(GRID_W):
		for y in range(GRID_H):
			var p := Vector2i(x, y)
			if not used.has(p):
				free.append(p)
	if free.is_empty():
		print("胜利：吃满整屏！")
		_game_over = true
		return
	_food = free[randi() % free.size()]


func _reset() -> void:
	_snake.clear()
	var cx := GRID_W / 2
	var cy := GRID_H / 2
	_snake.append(Vector2i(cx, cy))
	_snake.append(Vector2i(cx - 1, cy))
	_snake.append(Vector2i(cx - 2, cy))
	_dir = Vector2i.RIGHT
	_next_dir = Vector2i.RIGHT
	_acc = 0.0
	_game_over = false
	_spawn_food()


func _draw() -> void:
	var bg := Color(0.06, 0.08, 0.1)
	draw_rect(Rect2(0, 0, GRID_W * CELL, GRID_H * CELL), bg)
	for i in range(_snake.size()):
		var c := Vector2(_snake[i]) * CELL
		var col := Color(0.2, 1.0, 0.3) if i == 0 else Color(0.2, 0.65, 0.25)
		var s := CELL * 0.92
		draw_rect(Rect2(c, Vector2(s, s)), col)
	var f := Vector2(_food) * CELL
	draw_rect(Rect2(f, Vector2(CELL * 0.92, CELL * 0.92)), Color(1.0, 0.25, 0.2))
