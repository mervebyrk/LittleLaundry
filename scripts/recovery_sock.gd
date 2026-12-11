class_name RecoverySock
extends Control

# Code-native sock catalogue. The id is the visual identity: matching never
# falls back to a colour comparison.
const Design = preload("res://scripts/design_tokens.gd")
const DEFINITIONS := [
	{"id": "rose_stripe_crew", "name": "Çizgili", "shape": "crew", "color": "#dfada0", "pattern": "stripe"},
	{"id": "rose_dot_ankle", "name": "Benekli", "shape": "ankle", "color": "#dfada0", "pattern": "dot"},
	{"id": "sage_zigzag_crew", "name": "Zikzaklı", "shape": "crew", "color": "#adc6b1", "pattern": "zigzag"},
	{"id": "sage_spot_knee", "name": "Puantiyeli", "shape": "knee", "color": "#adc6b1", "pattern": "spot"},
	{"id": "lilac_grid_ankle", "name": "Kareli", "shape": "ankle", "color": "#b9aed0", "pattern": "grid"},
	{"id": "lilac_wave_crew", "name": "Dalgalı", "shape": "crew", "color": "#b9aed0", "pattern": "wave"},
	{"id": "ochre_star_knee", "name": "Yıldızlı", "shape": "knee", "color": "#dfbd78", "pattern": "star"},
	{"id": "sky_dash_ankle", "name": "Kesik çizgi", "shape": "ankle", "color": "#9fc7dd", "pattern": "dash"},
]

var identity := "rose_stripe_crew"

static func definition(value: String) -> Dictionary:
	for item in DEFINITIONS:
		if item.id == value: return item
	return {}

static func ids() -> Array[String]:
	var result: Array[String] = []
	for item in DEFINITIONS: result.append(str(item.id))
	return result

func _init(value: String = "rose_stripe_crew") -> void:
	identity = value if not definition(value).is_empty() else "rose_stripe_crew"
	custom_minimum_size = Vector2(54, 64)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func rendered_frame_global_rect() -> Rect2:
	var factor:=minf(size.x/64.0,size.y/76.0)
	var extent:=Vector2(64,76)*factor
	return get_global_transform()*Rect2((size-extent)*0.5,extent)

func _draw() -> void:
	var item := definition(identity)
	var scale_factor := minf(size.x / 64.0, size.y / 76.0)
	var origin := (size - Vector2(64, 76) * scale_factor) / 2.0
	draw_set_transform(origin, 0, Vector2.ONE * scale_factor)
	var top := 2.0 if item.shape == "knee" else (13.0 if item.shape == "crew" else 25.0)
	var cuff := top + 7.0
	var shape := PackedVector2Array([
		Vector2(25, top + 2), Vector2(28, top), Vector2(50, top), Vector2(53, top + 3),
		Vector2(53, 44), Vector2(50, 53), Vector2(42, 63), Vector2(28, 69),
		Vector2(17, 72), Vector2(9, 70), Vector2(5, 65), Vector2(5, 59),
		Vector2(9, 54), Vector2(23, 46), Vector2(25, 41),
	])
	var wool := Color(str(item.color))
	draw_colored_polygon(shape, wool)
	var heel := PackedVector2Array([Vector2(40, 51), Vector2(52, 45), Vector2(49, 55), Vector2(42, 63), Vector2(34, 65), Vector2(35, 57)])
	draw_colored_polygon(heel, wool.darkened(0.18))
	var toe := PackedVector2Array([Vector2(7, 57), Vector2(14, 56), Vector2(22, 62), Vector2(23, 70), Vector2(17, 72), Vector2(9, 70), Vector2(5, 65)])
	draw_colored_polygon(toe, wool.darkened(0.14))
	for line in range(4):
		var x := 29.0 + line * 5.5
		draw_line(Vector2(x, top + 4), Vector2(x, 48), Color(Design.PAPER, 0.22), 1, true)
	var outline := shape.duplicate()
	outline.append(shape[0])
	draw_polyline(outline, Design.INK, 1.65, true)
	draw_line(Vector2(27, cuff), Vector2(51, cuff), Color(Design.PAPER, 0.78), 4, true)
	var ink := Design.INK
	match str(item.pattern):
		"stripe":
			for y in [24, 34, 44]: draw_line(Vector2(28, y), Vector2(50, y), ink, 3, true)
		"dot", "spot":
			for point in [Vector2(33, 25), Vector2(45, 25), Vector2(33, 37), Vector2(45, 37), Vector2(29, 51)]: draw_circle(point, 2.6 if item.pattern == "dot" else 3.4, ink)
		"zigzag":
			for y in [24, 37]: draw_polyline(PackedVector2Array([Vector2(28,y),Vector2(34,y+5),Vector2(41,y),Vector2(49,y+5)]), ink, 2.8, true)
		"grid":
			for x in [32, 41, 50]: draw_line(Vector2(x, 20), Vector2(x, 48), ink, 1.8, true)
			for y in [25, 34, 43]: draw_line(Vector2(27, y), Vector2(52, y), ink, 1.8, true)
		"wave":
			for y in [26, 39]:
				draw_arc(Vector2(32, y), 7, 0, PI, 10, ink, 2.5, true)
				draw_arc(Vector2(46, y), 7, PI, TAU, 10, ink, 2.5, true)
		"star":
			for point in [Vector2(34, 23), Vector2(46, 36), Vector2(31, 49)]:
				var star := PackedVector2Array()
				for vertex in range(10):
					var angle := -PI / 2.0 + vertex * PI / 5.0
					star.append(point + Vector2(cos(angle), sin(angle)) * (5.0 if vertex % 2 == 0 else 2.2))
				draw_colored_polygon(star, ink)
		"dash":
			for y in [25, 35, 45]:
				draw_line(Vector2(30, y), Vector2(38, y), ink, 3, true)
				draw_line(Vector2(44, y), Vector2(50, y), ink, 3, true)
