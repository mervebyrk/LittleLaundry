extends Control

# A quiet title-screen vignette, not a live garment or an extra game surface.
# Normalized drawing keeps the furniture together on phones and wide screens.
var washing := false
# Kedi minderi (room equipment): a cushion, and a cat that visits now and then.
var cat_cushion := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _box(rect: Rect2, fill: Color, radius := 10.0, border := Color.TRANSPARENT) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.set_corner_radius_all(int(radius))
	style.border_color = border
	style.set_border_width_all(2 if border.a > 0 else 0)
	draw_style_box(style, rect)

func _draw() -> void:
	var factor := minf(size.x / 340.0, size.y / 250.0)
	draw_set_transform((size - Vector2(340, 250) * factor) * 0.5, 0, Vector2.ONE * factor)
	var ink := Color("#5b4a6e")
	var wood := Color("#c7986d")
	var cream := Color("#fffaf0")
	# Arched alcove and soft floor shadow.
	_box(Rect2(21, 8, 298, 220), Color("#e6d8e9"), 110)
	_box(Rect2(12, 225, 316, 13), Color("#bd946f"), 7)
	_box(Rect2(4, 218, 332, 11), Color("#eac7a1"), 5)
	# Round daylight window, matching the original room board.
	draw_circle(Vector2(170, 73), 47, wood, true, -1, true)
	draw_circle(Vector2(170, 73), 41, Color("#d3e8e8"), true, -1, true)
	draw_line(Vector2(170, 34), Vector2(170, 113), cream, 4, true)
	draw_line(Vector2(131, 73), Vector2(209, 73), cream, 4, true)
	# Small product shelf; no stock counters or shop overlays on the title screen.
	_box(Rect2(241, 83, 59, 7), wood, 3)
	_box(Rect2(248, 56, 17, 27), Color("#a7c8b2"), 5)
	_box(Rect2(252, 51, 9, 7), ink, 2)
	_box(Rect2(274, 64, 18, 19), Color("#f2d7a8"), 5)
	# Empty washer: the next garment appears only after the player starts.
	_box(Rect2(39, 119, 103, 100), cream, 14, Color("#b9adc4"))
	_box(Rect2(50, 131, 29, 8), Color("#ded3e7"), 3)
	draw_circle(Vector2(125, 135), 5, Color("#8eafa0") if washing else Color("#b9adc4"), true, -1, true)
	draw_circle(Vector2(90, 176), 32, Color("#ded3e7"), true, -1, true)
	draw_circle(Vector2(90, 176), 24, Color("#b5c7d3"), true, -1, true)
	draw_arc(Vector2(90, 176), 18, PI * 1.12, PI * 1.62, 24, Color("#e8f1ed"), 3, true)
	# Clear folding surface and a spare storage shelf.
	_box(Rect2(171, 166, 133, 12), wood, 5)
	_box(Rect2(181, 177, 8, 41), wood, 3)
	_box(Rect2(286, 177, 8, 41), wood, 3)
	_box(Rect2(181, 201, 113, 7), Color("#d8b18b"), 3)
	_box(Rect2(203, 187, 42, 13), Color("#c6b3d5"), 4)
	# A single plant keeps the room welcoming without adding another UI card.
	draw_line(Vector2(274, 151), Vector2(274, 123), Color("#78a08b"), 3, true)
	draw_colored_polygon(PackedVector2Array([Vector2(274, 140), Vector2(258, 128), Vector2(262, 117), Vector2(274, 127)]), Color("#94b69b"))
	draw_colored_polygon(PackedVector2Array([Vector2(274, 132), Vector2(290, 120), Vector2(287, 111), Vector2(274, 122)]), Color("#aac8ac"))
	_box(Rect2(262, 146, 25, 19), Color("#daa991"), 5)
	if cat_cushion:
		_draw_cat_cushion()

func _draw_cat_cushion() -> void:
	_box(Rect2(146, 207, 34, 12), Color("#e3a99a"), 6)
	# The cat is there two ten-minute stretches out of three.
	if int(Time.get_unix_time_from_system() / 600.0) % 3 == 2:
		return
	var fur := Color("#8a7768")
	draw_circle(Vector2(160, 201), 10, fur, true, -1, true)
	draw_circle(Vector2(171, 195), 7, fur, true, -1, true)
	draw_colored_polygon(PackedVector2Array([Vector2(166, 191), Vector2(167, 183), Vector2(171, 189)]), fur)
	draw_colored_polygon(PackedVector2Array([Vector2(173, 189), Vector2(177, 183), Vector2(177, 191)]), fur)
	draw_arc(Vector2(150, 206), 7, PI * 0.6, PI * 1.5, 12, fur, 3, true)
