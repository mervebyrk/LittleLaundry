extends Control

const PaperArt = preload("res://scripts/paper_laundry_art.gd")

const INK := Color("#714f47")
const CERAMIC := Color("#eed9b9")
const RIM := Color("#fff0d4")
const INTERIOR := Color("#c79e80")
const WATER := Color("#87b8b9")
const PASTE := Color("#fbebd2")

var water := 0
var outcome := "mixing"
var effect := ""
var progress := 1.0:
	set(value):
		progress = value
		queue_redraw()

func present(state: Dictionary, motion: String, reduced_motion: bool) -> void:
	water = int(state.water)
	outcome = str(state.outcome)
	effect = "" if reduced_motion else motion
	if effect.is_empty():
		progress = 1.0
	else:
		progress = 0.0
		create_tween().tween_property(self, "progress", 1.0, 0.45).set_trans(Tween.TRANS_SINE)

func _draw() -> void:
	var texture_size := PaperArt.TABLE.get_size()
	var crop_height := minf(texture_size.x * size.y / maxf(1.0, size.x), texture_size.y * 0.58)
	var source := Rect2(0, (texture_size.y - crop_height) * 0.62, texture_size.x, crop_height)
	draw_texture_rect_region(PaperArt.TABLE, Rect2(Vector2.ZERO, size), source)
	var zoom := minf(size.x / 180.0, size.y / 126.0)
	draw_set_transform((size - Vector2(220, 134) * zoom) * 0.5, 0, Vector2.ONE * zoom)
	_ellipse(Vector2(112, 112), Vector2(78, 13), Color("#734a382a"))
	_ellipse(Vector2(111, 113), Vector2(55, 8), Color("#734a3828"))
	_ellipse(Vector2(110, 110), Vector2(43, 7), INK)
	_ellipse(Vector2(110, 109), Vector2(40, 5), CERAMIC)
	var bowl := _body_curve(Vector2(110, 62), Vector2(75, 52))
	draw_colored_polygon(bowl, CERAMIC)
	draw_polyline(bowl, INK, 2.8, true)
	draw_colored_polygon(_body_curve(Vector2(108, 63), Vector2(66, 39)), Color("#f7e4c7"))
	draw_polyline(_body_curve(Vector2(110, 65), Vector2(62, 38)), Color("#dfbe9b"), 1.5, true)
	_ellipse(Vector2(110, 60), Vector2(76, 24), INK)
	_ellipse(Vector2(110, 60), Vector2(73, 21), RIM)
	_ellipse(Vector2(110, 59), Vector2(64, 15), INTERIOR)
	var incoming := progress if effect == "water" else 1.0
	if water > 0:
		var liquid := 31.0 + 15.0 * (float(water) - 1.0 + incoming)
		var width := minf(58, liquid)
		_ellipse(Vector2(110, 61), Vector2(width, 10 + minf(2, water)), WATER)
		_ellipse(Vector2(103, 60), Vector2(width * 0.62, 2), Color("#a3cacc"))
	if outcome == "ready":
		var spread := 0.35 + progress * 0.65 if effect == "product" else 1.0
		_ellipse(Vector2(110, 61), Vector2(47, 12) * spread, PASTE)
		draw_arc(Vector2(112, 60), 6 + spread * 7, 0.10, 2.84, 24, Color("#d7bc9a"), 1.5, true)
	elif outcome == "failed":
		var wet := water > 0
		for index in range(10):
			var point := Vector2(85 + (index * 17) % 48, 54 + (index * 11) % 12)
			draw_circle(point, (1.3 + (index % 3) * 0.7) * progress, PASTE if wet else RIM, true)
	if not effect.is_empty() and progress < 0.90:
		var color := WATER if effect == "water" else PASTE
		for index in range(3):
			var fraction := clampf(progress * 1.25 - float(index) * 0.11, 0, 1)
			if fraction > 0 and fraction < 1:
				draw_circle(Vector2(137 - 11 * index, lerpf(13, 58, fraction * fraction)), 4.0 - index, color, true)

func _body_curve(center: Vector2, radius: Vector2) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(41):
		points.append(center + Vector2.from_angle(PI * index / 40.0) * radius)
	return points

func _ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(48):
		points.append(center + Vector2.from_angle(TAU * index / 48.0) * radius)
	draw_colored_polygon(points, color)
