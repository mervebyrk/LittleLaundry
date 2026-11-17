class_name LaundryRubSurface
extends Control

signal activated

var _tracking := false
var _pointer := -2
var _points := PackedVector2Array()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_begin(event.position, event.index)
		else:
			_finish(event.index)
	elif event is InputEventScreenDrag and _pointer == event.index:
		_trace(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin(event.position, -1)
		else:
			_finish(-1)
	elif event is InputEventMouseMotion and _pointer == -1:
		_trace(event.position)
	accept_event()

func _begin(point: Vector2, pointer: int) -> void:
	if _tracking:
		return
	_tracking = true
	_pointer = pointer
	_points = PackedVector2Array([point])
	queue_redraw()

func _trace(point: Vector2) -> void:
	if not _tracking:
		return
	_points.append(point.clamp(Vector2.ZERO, size))
	if _points.size() > 24:
		_points.remove_at(0)
	queue_redraw()

func _finish(pointer: int) -> void:
	if not _tracking or pointer != _pointer:
		return
	_tracking = false
	_pointer = -2
	_points.clear()
	queue_redraw()
	# A stroke or accessible tap counts once, never once per motion event.
	activated.emit()

func _draw() -> void:
	if _points.size() > 1:
		draw_polyline(_points, Color(1, 1, 1, 0.75), 5.0, true)
	if not _points.is_empty():
		draw_circle(_points[-1], 12.0, Color(1, 1, 1, 0.75))

# Cancelling a partial gesture never emits its completion signal.
func cancel_interaction() -> void:
	_tracking = false
	_pointer = -2
	_points.clear()
	queue_redraw()
