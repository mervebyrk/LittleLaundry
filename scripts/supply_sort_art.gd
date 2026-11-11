extends Control
# Shape and seams distinguish items without relying on colour.
var kind := "shirt"
func _init(value: String = "shirt") -> void:
	kind = value
	custom_minimum_size = Vector2(56, 64)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	var scale_factor := minf(size.x / 80.0, size.y / 80.0)
	draw_set_transform((size - Vector2(80,80)*scale_factor)/2, 0, Vector2.ONE * scale_factor)
	var outline: PackedVector2Array
	var color := Color("#adc6b1")
	match kind:
		"shirt": outline = PackedVector2Array([Vector2(24,12),Vector2(10,23),Vector2(19,39),Vector2(27,34),Vector2(27,69),Vector2(61,69),Vector2(61,34),Vector2(69,39),Vector2(77,23),Vector2(61,12),Vector2(51,12),Vector2(44,20),Vector2(36,12)])
		"trousers":
			outline = PackedVector2Array([Vector2(23,10),Vector2(60,10),Vector2(67,70),Vector2(46,70),Vector2(41,37),Vector2(36,70),Vector2(15,70)])
			color = Color("#b9aed0")
		_:
			outline = PackedVector2Array([Vector2(14,19),Vector2(68,19),Vector2(68,65),Vector2(14,65)])
			color = Color("#dfbd78")
	draw_colored_polygon(outline,color)
	outline.append(outline[0])
	draw_polyline(outline,Color("#5b4a6e"),2,true)
	if kind == "towel":
		for y in [25,30,54,59]: draw_line(Vector2(17,y),Vector2(65,y),Color("#fff9ee"),2,true)
	elif kind == "trousers": draw_line(Vector2(24,20),Vector2(59,20),Color("#5b4a6e"),2,true)
