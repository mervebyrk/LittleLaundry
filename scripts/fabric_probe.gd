class_name LaundryFabricProbe
extends Control

# Hisset: the chosen test is a gesture on the garment. Pinch, water and palm
# are a press-and-hold; light is a drag across the cloth. While the gesture
# runs, the cloth answers the way the real fabric would: fingertips stop far
# apart on thick cloth, a drop soaks in or beads up, the palm warms or cools,
# light glints or stays dull. Letting go early reveals nothing. GameState
# names the trait once the gesture finishes.

signal performed(test_id: String)

const HOLD_SECONDS := {"pinch": 0.6, "water": 0.8, "palm": 1.0}
const DRAG_DISTANCE := 140.0

var test_id := ""
# The real fabric's answer to this test (StainCatalog.FABRICS traits).
var fabric_trait := ""
var _active := false
var _done := false
var _pointer := -2
var _point := Vector2.ZERO
var _elapsed := 0.0
var _travel := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	set_process(false)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_begin(event.position, event.index)
		elif event.index == _pointer:
			_release()
	elif event is InputEventScreenDrag and event.index == _pointer:
		_move(event.position)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_begin(event.position, -1)
		elif _pointer == -1:
			_release()
	elif event is InputEventMouseMotion and _pointer == -1:
		_move(event.position)
	accept_event()

func _begin(position: Vector2, pointer: int) -> void:
	if _active or _done:
		return
	_active = true
	_pointer = pointer
	_point = position
	_elapsed = 0.0
	_travel = 0.0
	set_process(true)
	queue_redraw()

func _move(position: Vector2) -> void:
	if not _active:
		return
	_travel += position.distance_to(_point)
	_point = position
	if test_id == "light" and _travel >= DRAG_DISTANCE:
		_finish()
	queue_redraw()

func _release() -> void:
	_active = false
	_pointer = -2
	set_process(false)
	queue_redraw()

func _process(delta: float) -> void:
	_elapsed += delta
	if HOLD_SECONDS.has(test_id) and _elapsed >= float(HOLD_SECONDS[test_id]):
		_finish()
	queue_redraw()

func progress() -> float:
	if test_id == "light":
		return clampf(_travel / DRAG_DISTANCE, 0.0, 1.0)
	return clampf(_elapsed / float(HOLD_SECONDS.get(test_id, 1.0)), 0.0, 1.0)

func _finish() -> void:
	if _done:
		return
	_done = true
	_active = false
	set_process(false)
	performed.emit(test_id)

func _draw() -> void:
	if not _active:
		return
	var p := progress()
	match test_id:
		"pinch":
			# Thin cloth lets the fingertips nearly meet; thick cloth keeps them apart.
			var gap := 7.0 if fabric_trait == "ince" else 22.0
			var offset := lerpf(44.0, gap, p)
			for side in [-1.0, 1.0]:
				var tip := _point + Vector2(side * offset, 0)
				draw_circle(tip, 11.0, Color(0.96, 0.84, 0.74, 0.95))
				draw_arc(tip, 11.0, 0.0, TAU, 24, Color(0.45, 0.32, 0.3, 0.7), 1.5)
			draw_line(_point + Vector2(-offset + 11, 0), _point + Vector2(offset - 11, 0), Color(0.29, 0.24, 0.36, 0.35), 2.0 if fabric_trait == "ince" else 6.0)
		"water":
			if fabric_trait == "emer":
				# Absorbent cloth: the drop spreads into a wide, darker patch.
				draw_circle(_point, lerpf(6.0, 40.0, p), Color(0.2, 0.28, 0.42, lerpf(0.35, 0.18, p)))
			else:
				# Silk and wool: the drop stays a round, shiny bead.
				draw_circle(_point, 11.0, Color(0.55, 0.75, 0.95, 0.85))
				draw_circle(_point + Vector2(-3.5, -3.5), 3.0, Color(1, 1, 1, 0.9))
		"palm":
			var glow := Color(1.0, 0.8, 0.55, 0.28)
			if fabric_trait == "sıcak":
				glow = Color(1.0, 0.5, 0.25, 0.38)
			elif fabric_trait == "serin":
				glow = Color(0.45, 0.7, 1.0, 0.4)
			draw_circle(_point, lerpf(18.0, 64.0, p), glow)
		"light":
			# A band of light follows the finger; only silk throws it back.
			var strength := 0.6 if fabric_trait == "parlak" else 0.1
			for step in range(4):
				var half := 10.0 + step * 9.0
				draw_rect(Rect2(_point.x - half, 0, half * 2.0, size.y), Color(1, 1, 1, strength / 4.0))
	# Progress ring: how long to keep holding, or how far to keep sliding.
	draw_arc(_point, 52.0, -PI / 2.0, -PI / 2.0 + TAU * p, 48, Color(0.37, 0.59, 0.47, 0.9), 4.0)

# Cancelling a partial gesture never emits its completion signal.
func cancel_interaction() -> void:
	_release()
	_elapsed = 0.0
	_travel = 0.0
