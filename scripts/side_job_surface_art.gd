extends Control

const Design = preload("res://scripts/design_tokens.gd")
const PaperArt = preload("res://scripts/paper_laundry_art.gd")
const LINEN: Texture2D = preload("res://assets/art/paper_laundry/job_linen.webp")
const KRAFT: Texture2D = preload("res://assets/art/paper_laundry/job_kraft.webp")
const EDGE := Color("#9c6f52")

enum Finish { WOOD, CLOTH }
var finish_kind: int = Finish.WOOD

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	var frame := Rect2(Vector2.ZERO, size).grow(-2)
	if frame.size.x <= 0 or frame.size.y <= 0:
		return
	if finish_kind == Finish.CLOTH:
		draw_linen(self, frame, 12.0, Color("#dbdfc9"))
	else:
		draw_worktop(self, frame)

static func draw_worktop(canvas: CanvasItem, frame: Rect2) -> void:
	var shape := _rounded_rect(frame, 11.0)
	var rim := _rounded_rect(Rect2(frame.position + Vector2(0, 3), frame.size), 11.0)
	canvas.draw_colored_polygon(rim, Color("#b38461"))
	paint(canvas, frame, shape, PaperArt.TABLE, Color("#e9d2bb"), Rect2(0.08, 0.26, 0.84, 0.38))
	_outline(canvas, shape, Color("#a67452"), 1.5)
	var inside := _rounded_rect(frame.grow(-4), 8.0)
	_outline(canvas, inside, Color(1, 0.94, 0.74, 0.46), 1.0)

static func draw_linen(canvas: CanvasItem, frame: Rect2, radius: float, tint: Color = Color.WHITE) -> void:
	paint(canvas, frame, _rounded_rect(frame, radius), LINEN, tint)
	_outline(canvas, _rounded_rect(frame, radius), Color("#b2ab89"), 1.3)
	_outline(canvas, _rounded_rect(frame.grow(-4), maxf(2.0, radius - 4)), Color(1.0, 0.97, 0.86, 0.64), 1.0)

static func paint(canvas: CanvasItem, frame: Rect2, shape: PackedVector2Array, texture: Texture2D, color: Color, region := Rect2(0, 0, 1, 1)) -> void:
	var uvs := PackedVector2Array()
	for point in shape:
		uvs.append(region.position + (point - frame.position) / frame.size * region.size)
	canvas.draw_polygon(shape, PackedColorArray([color]), uvs, texture)

static func _outline(canvas: CanvasItem, shape: PackedVector2Array, color: Color, width: float) -> void:
	var outline := shape.duplicate()
	outline.append(outline[0])
	canvas.draw_polyline(outline, color, width, true)

static func _rounded_rect(frame: Rect2, radius: float) -> PackedVector2Array:
	var r := minf(radius, minf(frame.size.x, frame.size.y) * 0.5)
	var centers := [
		frame.position + Vector2(r, r), Vector2(frame.end.x - r, frame.position.y + r),
		frame.end - Vector2(r, r), Vector2(frame.position.x + r, frame.end.y - r),
	]
	var shape := PackedVector2Array()
	for corner in range(4):
		for step in range(5):
			var angle := (float(corner) - 2.0 + float(step) / 4.0) * PI * 0.5
			shape.append(centers[corner] + Vector2.from_angle(angle) * r)
	return shape
