class_name SwipePad
extends PanelContainer

signal swiped(direction: String)

const MIN_SWIPE_DISTANCE := 36.0

var _start_position := Vector2.ZERO
var _tracking := false
var _touch_index := -1

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_MOVE

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.canceled:
			if event.index == _touch_index:
				cancel_interaction()
		elif event.pressed and not _tracking:
			_start_position = event.position
			_tracking = true
			_touch_index = event.index
		elif not event.pressed and _tracking and event.index == _touch_index:
			_finish_swipe(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.device == InputEvent.DEVICE_ID_EMULATION or _touch_index >= 0:
			return
		if event.pressed:
			_start_position = event.position
			_tracking = true
		elif _tracking:
			_finish_swipe(event.position)

func _finish_swipe(end_position: Vector2) -> void:
	var direction := direction_for_delta(end_position - _start_position)
	cancel_interaction()
	if not direction.is_empty():
		swiped.emit(direction)

static func direction_for_delta(delta: Vector2) -> String:
	if delta.length() < MIN_SWIPE_DISTANCE:
		return ""
	if absf(delta.x) > absf(delta.y):
		return "right" if delta.x > 0.0 else "left"
	return "down" if delta.y > 0.0 else "up"


# Cancelling a partial gesture never emits its completion signal.
func cancel_interaction() -> void:
	_tracking = false
	_touch_index = -1
	_start_position = Vector2.ZERO
