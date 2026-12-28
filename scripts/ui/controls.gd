class_name Controls
extends Control
## Touch: left side moves, right side looks, one button acts.
## Desktop: WASD, mouse, E or left click.

const STICK := 95.0
const TOUCH_LOOK := 0.0048
const MOUSE_LOOK := 0.0024
const BUTTON := 74.0
const INK := Color(0.56, 0.6, 0.2)

var player: Player
var action_held := false
## "", "dig", "break" or "feed".
var action := ""
var enabled := false
var progress := 0.0

var _stick_id := -1
var _stick_from := Vector2.ZERO
var _stick := Vector2.ZERO
var _look_id := -1
var _button_id := -1
var _touch := false
var _mouse_held := false


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_touch = DisplayServer.is_touchscreen_available()


func _button_at() -> Vector2:
	return size - Vector2(150, 150)


func _input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventScreenTouch:
		_touch = true
		if event.pressed:
			_press(event.index, event.position)
		else:
			_release(event.index)
	elif event is InputEventScreenDrag:
		if event.index == _stick_id:
			_stick = ((event.position - _stick_from) / STICK).limit_length(1.0)
		elif event.index == _look_id or event.index == _button_id:
			player.look(event.relative * TOUCH_LOOK)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		player.look(event.relative * MOUSE_LOOK)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT \
			and event.device != InputEvent.DEVICE_ID_EMULATION and not _touch:
		if event.pressed and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			_mouse_held = event.pressed


func _press(id: int, at: Vector2) -> void:
	if at.distance_to(_button_at()) < BUTTON * 1.35:
		_button_id = id
	elif at.x < size.x * 0.45 and _stick_id < 0:
		_stick_id = id
		_stick_from = at
		_stick = Vector2.ZERO
	elif _look_id < 0:
		_look_id = id


func _release(id: int) -> void:
	if id == _stick_id:
		_stick_id = -1
		_stick = Vector2.ZERO
	if id == _look_id:
		_look_id = -1
	if id == _button_id:
		_button_id = -1


func _process(_delta: float) -> void:
	var keys := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_W)) - float(Input.is_physical_key_pressed(KEY_S)))
	if enabled:
		player.move_input = (keys + Vector2(_stick.x, -_stick.y)).limit_length(1.0)
		action_held = _button_id >= 0 or _mouse_held or Input.is_physical_key_pressed(KEY_E)
	queue_redraw()


func _draw() -> void:
	if not enabled:
		return
	if _touch:
		var base := _stick_from if _stick_id >= 0 else Vector2(170, size.y - 150)
		var ink := Color(INK, 0.4 if _stick_id >= 0 else 0.16)
		draw_arc(base, STICK, 0, TAU, 24, ink, 2.0)
		draw_circle(base + _stick * STICK, 26, Color(ink, ink.a * 0.8))
	if action == "":
		return
	var c := _button_at()
	draw_circle(c, BUTTON, Color(0.07, 0.08, 0.02, 0.75))
	draw_arc(c, BUTTON, 0, TAU, 28, Color(INK, 0.55), 3.0)
	if progress > 0.0:
		draw_arc(c, BUTTON + 7, -PI / 2, -PI / 2 + TAU * progress, 28, INK, 5.0)
	if action == "feed":
		for i in 5:
			var x := -34.0 + i * 17.0
			for s: float in [-1.0, 1.0]:
				draw_colored_polygon(PackedVector2Array([c + Vector2(x - 8, s * 24), c + Vector2(x + 8, s * 24), c + Vector2(x, s * 3)]), INK)
	else:
		for i in 3:
			var x := -24.0 + i * 24.0
			draw_polyline(PackedVector2Array([c + Vector2(x + 12, -34), c + Vector2(x + 2, 0), c + Vector2(x - 12, 34)]), INK, 7.0)
	if not _touch:
		draw_string(ThemeDB.fallback_font, c + Vector2(-60, BUTTON + 34), "hold E", HORIZONTAL_ALIGNMENT_CENTER, 120, 20, INK)
