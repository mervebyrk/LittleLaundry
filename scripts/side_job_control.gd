extends Button

signal dropped(choice: String)
signal stroke_preview(amount: float)
signal stroke_finished

const DRAG_PREVIEW_SIZE := Vector2(72, 76)

var drag_context: Dictionary = {}
var drag_choice := ""
var drop_global_position := Vector2.ZERO
var drag_art: Callable
var drop_context: Dictionary = {}
var stroke_axis := Vector2.ZERO
var suppress_tap := false
var _stroke_start := Vector2.ZERO
var _stroke_active := false
var _stroke_committed := false
var _release_position := Vector2.INF

func _get_drag_data(_position: Vector2) -> Variant:
	if disabled or drag_context.is_empty() or not drag_art.is_valid():
		return null
	var preview := Control.new()
	var art: Control = drag_art.call()
	art.size = DRAG_PREVIEW_SIZE
	art.position = -art.size * 0.5
	preview.add_child(art)
	set_drag_preview(preview)
	return {"context": drag_context.duplicate(), "choice": drag_choice}

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return not disabled and not drop_context.is_empty() and data is Dictionary and data.get("context") == drop_context

func _drop_data(position: Vector2, data: Variant) -> void:
	if _can_drop_data(position, data):
		drop_global_position = _release_position if _release_position.is_finite() else get_global_transform() * position
		dropped.emit(str(data.get("choice", "")))

func _input(event: InputEvent) -> void:
	if drop_context.is_empty() or not get_viewport().gui_is_dragging():
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		# Keep the release event's coordinates even when the window cursor has moved.
		_release_position = get_canvas_transform().affine_inverse() * event.position
		set_deferred("_release_position", Vector2.INF)

func _gui_input(event: InputEvent) -> void:
	if stroke_axis == Vector2.ZERO or disabled:
		return
	# Godot's touch-to-mouse events use the same path as a pointer. Presses
	# and keyboard activation can still finish the step without a stroke.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_stroke_start = event.position
			_stroke_active = true
			_stroke_committed = false
			suppress_tap = false
		elif _stroke_active:
			_stroke_active = false
			if not _stroke_committed:
				stroke_preview.emit(0.0)
			_release_tap.call_deferred()
	elif event is InputEventMouseMotion and _stroke_active and not _stroke_committed:
		var distance: Vector2 = event.position - _stroke_start
		var along := distance.dot(stroke_axis)
		var across := absf(distance.cross(stroke_axis))
		suppress_tap = suppress_tap or distance.length() > 8.0
		if not suppress_tap:
			return
		if across > along * 0.8:
			stroke_preview.emit(0.0)
			return
		stroke_preview.emit(minf(along / 42.0, 0.64))
		if along >= 27.0:
			_stroke_committed = true
			accept_event()
			stroke_finished.emit()

func _release_tap() -> void:
	suppress_tap = false
