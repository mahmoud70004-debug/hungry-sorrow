class_name Monologue
extends PanelContainer
## The creature talking to itself. Lines live in data/monologue.json.

const LETTERS_PER_SECOND := 42.0

var _lines: Dictionary = {}
var _said := {}
var _queue: Array[String] = []
var _label := Label.new()
var _shown := 0.0
var _hold := 0.0


func _ready() -> void:
	_lines = JSON.parse_string(FileAccess.get_file_as_string("res://data/monologue.json"))
	var box := StyleBoxFlat.new()
	box.bg_color = Color(0.27, 0.29, 0.07, 0.94)
	box.border_color = Color(0.1, 0.11, 0.03)
	box.set_border_width_all(5)
	box.set_content_margin_all(20)
	add_theme_stylebox_override("panel", box)
	_label.add_theme_color_override("font_color", Color(0.03, 0.035, 0.01))
	_label.add_theme_font_size_override("font_size", 26)
	_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_label)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	anchor_left = 0.5
	anchor_right = 0.5
	anchor_top = 1.0
	anchor_bottom = 1.0
	grow_vertical = Control.GROW_DIRECTION_BEGIN
	visible = false


## Says a line once per game.
func say(id: String) -> void:
	if _said.has(id):
		return
	if not _lines.has(id):
		push_error("No monologue line: " + id)
		return
	_said[id] = true
	# Only the newest thought matters: a line about a place already left is noise.
	_queue = [_lines[id]]
	_hold = minf(_hold, 0.9)


func has_said(id: String) -> bool:
	return _said.has(id)


func _process(delta: float) -> void:
	var half := minf(340.0, get_parent_area_size().x * 0.5 - 20.0)
	offset_left = -half
	offset_right = half
	offset_bottom = -28.0
	if not visible:
		if _queue.is_empty():
			return
		_label.text = _queue.pop_front()
		_shown = 0.0
		_hold = 2.4 + _label.text.length() * 0.035
		visible = true
	_shown += delta * LETTERS_PER_SECOND
	_label.visible_characters = int(_shown)
	if _shown >= _label.text.length():
		_hold -= delta
		if _hold <= 0.0:
			visible = false
