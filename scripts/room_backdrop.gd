extends Control

const Design = preload("res://scripts/design_tokens.gd")
const HOME_PORTRAIT: Texture2D = preload("res://assets/art/home/atelier_room_portrait_v01.png")
const HOME_LANDSCAPE: Texture2D = preload("res://assets/art/home/atelier_room_base_v01.png")
const HOME_PORTRAIT_FLOOR_RATIO := 0.558
const HOME_LANDSCAPE_FLOOR_RATIO := 0.653

# Quiet, code-drawn room from the original Tactile Puzzle boards.
# The garment and tools remain separate interactive layers.
var room := "home":
	set(value):
		room = value
		queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

static func home_art_layout(viewport_size: Vector2) -> Dictionary:
	var portrait := viewport_size.x < viewport_size.y
	var texture := HOME_PORTRAIT if portrait else HOME_LANDSCAPE
	var scale := maxf(viewport_size.x / texture.get_width(), viewport_size.y / texture.get_height())
	var drawn_size := texture.get_size() * scale
	var origin := (viewport_size - drawn_size) * 0.5
	if drawn_size.y > viewport_size.y:
		var vertical_overflow := drawn_size.y - viewport_size.y
		var crop_bias := 0.68 if portrait or viewport_size.y < 500.0 else 0.59
		origin.y = -vertical_overflow * crop_bias
	return {
		"texture": texture,
		"rect": Rect2(origin, drawn_size),
		"floor_y": origin.y + drawn_size.y * (HOME_PORTRAIT_FLOOR_RATIO if portrait else HOME_LANDSCAPE_FLOOR_RATIO),
	}

static func home_floor_y(viewport_size: Vector2) -> float:
	return float(home_art_layout(viewport_size).floor_y)

# Bottom edge of the painted skirting board, measured in source-art space.
# Its perspective slopes toward the room corner: a horizontal floor line would
# put the left plant on the wall when the landscape background is cover-cropped.
static func home_floor_at(viewport_size: Vector2, screen_x: float) -> float:
	var layout := home_art_layout(viewport_size)
	var rect: Rect2 = layout.rect
	var art_x := clampf((screen_x - rect.position.x) / rect.size.x, 0.0, 1.0)
	var portrait := viewport_size.x < viewport_size.y
	var corner_x := 0.583 if portrait else 0.475
	var left_y := 0.590 if portrait else 0.730
	var corner_y := 0.540 if portrait else 0.674
	var right_y := 0.566 if portrait else 0.700
	var edge_y := lerpf(left_y, corner_y, art_x / corner_x) if art_x <= corner_x else lerpf(corner_y, right_y, (art_x - corner_x) / (1.0 - corner_x))
	# Place feet just in front of the board, on the visible wooden floor.
	return rect.position.y + rect.size.y * (edge_y + 0.012)

func _draw() -> void:
	if room == "home":
		var layout := home_art_layout(size)
		draw_texture_rect(layout.texture, layout.rect, false)
		# A light mauve veil keeps runtime text and status controls readable while
		# preserving the room's sunlight and material detail.
		draw_rect(Rect2(Vector2.ZERO, size), Color(0.26, 0.18, 0.28, 0.035))
		return
	var wall := Design.CANVAS_LAVENDER
	if room == "dry":
		wall = Design.CANVAS_COOL
	elif room in ["feel", "formula", "prepare", "fold"]:
		wall = Design.CANVAS_WARM
	draw_rect(Rect2(Vector2.ZERO, size), wall)
	var floor_y := size.y * 0.70
	for x in range(18, int(size.x), 36):
		for y in range(90, int(floor_y), 36):
			draw_circle(Vector2(x, y), 1.3, Color(1, 1, 1, 0.42))
	draw_rect(Rect2(0, floor_y, size.x, size.y - floor_y), Design.FLOOR)
	draw_rect(Rect2(0, floor_y, size.x, 6), Design.FLOOR_EDGE)
	for y in range(int(floor_y + 70), int(size.y), 72):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.62, 0.43, 0.30, 0.12), 1.0)
	# A soft spotlight instead of detailed furniture behind the controls.
	for ring in range(10, 0, -1):
		draw_circle(Vector2(size.x * 0.5, size.y * 0.36), minf(size.x * 0.46, size.y * 0.26) * ring / 10.0, Color(1, 1, 1, 0.025))
