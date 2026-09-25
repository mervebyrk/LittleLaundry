class_name SwipePad
extends PanelContainer

signal swiped(direction: String)

const MIN_SWIPE_DISTANCE := 36.0

var _start_position := Vector2.ZERO
var _tracking := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_MOVE
	var hint := Label.new()
	hint.text = "Parmağını ok yönünde sürükle\n←   ↑   →"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 18)
	hint.add_theme_color_override("font_color", Color("#4c4a43"))
	add_child(hint)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_start_position = event.position
			_tracking = true
		elif _tracking:
			_finish_swipe(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_start_position = event.position
			_tracking = true
		elif _tracking:
			_finish_swipe(event.position)

func _finish_swipe(end_position: Vector2) -> void:
	_tracking = false
	var direction := direction_for_delta(end_position - _start_position)
	if not direction.is_empty():
		swiped.emit(direction)

static func direction_for_delta(delta: Vector2) -> String:
	if delta.length() < MIN_SWIPE_DISTANCE:
		return ""
	if absf(delta.x) > absf(delta.y):
		return "right" if delta.x > 0.0 else "left"
	return "down" if delta.y > 0.0 else "up"

