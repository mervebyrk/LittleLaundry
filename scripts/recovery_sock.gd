extends Control
# Code-native art: pattern and accessible names distinguish pairs without color.
var pattern := 0
func _init(value: int = 0) -> void:
	pattern = value
	custom_minimum_size = Vector2(54, 64)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	var scale_factor := minf(size.x / 64.0, size.y / 76.0)
	var origin := (size - Vector2(64, 76) * scale_factor) / 2.0
	draw_set_transform(origin, 0, Vector2.ONE * scale_factor)
	var shape := PackedVector2Array([Vector2(25, 3), Vector2(53, 3), Vector2(53, 45), Vector2(41, 63), Vector2(17, 72), Vector2(5, 64), Vector2(7, 54), Vector2(25, 43)])
	var colors := [Color("#dfada0"), Color("#adc6b1"), Color("#b9aed0")]
	draw_colored_polygon(shape, colors[pattern])
	var outline := shape.duplicate()
	outline.append(shape[0])
	draw_polyline(outline, Color("#5b4a6e"), 2, true)
	draw_line(Vector2(26, 12), Vector2(52, 12), Color("#fff9ee"), 5, true)
	match pattern:
		0:
			for y in [23, 33, 43]: draw_line(Vector2(28, y), Vector2(50, y), Color("#5b4a6e"), 3, true)
		1:
			for position in [Vector2(33, 24), Vector2(45, 24), Vector2(33, 36), Vector2(45, 36), Vector2(28, 51)]: draw_circle(position, 2.8, Color("#5b4a6e"))
		2:
			for y in [24, 36]: draw_polyline(PackedVector2Array([Vector2(28,y),Vector2(34,y+5),Vector2(41,y),Vector2(49,y+5)]), Color("#5b4a6e"), 2.8, true)
