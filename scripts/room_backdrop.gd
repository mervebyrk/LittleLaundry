extends Control

# Quiet, code-drawn room from the original Tactile Puzzle boards.
# The garment and tools remain separate interactive layers.
var room := "home":
	set(value):
		room = value
		queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	var wall := Color("#efdfeb")
	if room == "dry":
		wall = Color("#dfedf4")
	elif room in ["feel", "formula", "prepare", "fold"]:
		wall = Color("#f3e7dc")
	draw_rect(Rect2(Vector2.ZERO, size), wall)
	var floor_y := size.y * 0.70
	for x in range(18, int(size.x), 36):
		for y in range(90, int(floor_y), 36):
			draw_circle(Vector2(x, y), 1.3, Color(1, 1, 1, 0.42))
	draw_rect(Rect2(0, floor_y, size.x, size.y - floor_y), Color("#d9b18d"))
	draw_rect(Rect2(0, floor_y, size.x, 6), Color("#e9c6a3"))
	for y in range(int(floor_y + 70), int(size.y), 72):
		draw_line(Vector2(0, y), Vector2(size.x, y), Color(0.62, 0.43, 0.30, 0.12), 1.0)
	# A soft spotlight instead of detailed furniture behind the controls.
	for ring in range(10, 0, -1):
		draw_circle(Vector2(size.x * 0.5, size.y * 0.36), minf(size.x * 0.46, size.y * 0.26) * ring / 10.0, Color(1, 1, 1, 0.025))
