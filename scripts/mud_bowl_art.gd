extends Control

signal finished

const PaperArt = preload("res://scripts/paper_laundry_art.gd")
const PROPS = preload("res://assets/art/paper_laundry/paste_station_props.png")
const STAGE_SIZE := Vector2(300, 174)
# These regions and the spout and spoon-head pivots match the source atlas.
const BOWL_REGION := Rect2(24, 73, 369, 278)
const JUG_REGION := Rect2(463, 77, 291, 266)
const SPOON_REGION := Rect2(912, 8, 116, 370)
const BOWL_RECT := Rect2(61, 51, 156, 118)
const JUG_SIZE := Vector2(65, 60)
const JUG_PIVOT := Vector2(0.047, 0.16)
const SPOON_SIZE := Vector2(23, 76)
const SPOON_PIVOT := Vector2(0.50, 0.83)
const JUG_REST := Vector2(220, 81)
const JUG_POUR := Vector2(174, 43)
const SPOON_REST := Vector2(39, 151)
const SURFACE := Vector2(139, 89)
const WATER_CONTACT := Vector2(155, 86)
const POWDER_CONTACT := Vector2(128, 89)
const WATER := Color("#8bbcb8")
const WATER_EDGE := Color("#679c9b")
const WATER_GLEAM := Color("#e3eee0")
const PASTE := Color("#f9e7c6")
const PASTE_EDGE := Color("#d7b68c")

var _previous_water := 0
var _water := 0
var _outcome := "mixing"
var _motion := ""
var _stage_offset := Vector2.ZERO
var _zoom := 1.0
var _progress := 1.0:
	set(value):
		_progress = value
		queue_redraw()

func present(state: Dictionary, motion := "", reduced_motion := false) -> void:
	_previous_water = _water
	_water = int(state.water)
	_outcome = str(state.outcome)
	_motion = "" if reduced_motion or motion not in ["water", "product"] else motion
	_progress = 1.0 if _motion.is_empty() else 0.0
	if is_playing():
		var duration := 0.82 if _motion == "water" else (0.72 if _water == 0 else 1.16)
		var animation := create_tween()
		animation.tween_property(self, "_progress", 1.0, duration)
		animation.tween_callback(_settle)

func is_playing() -> bool:
	return not _motion.is_empty()

func _settle() -> void:
	_motion = ""
	_progress = 1.0
	finished.emit()

func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	_draw_board()
	_zoom = minf(size.x / STAGE_SIZE.x, size.y / STAGE_SIZE.y)
	_stage_offset = (size - STAGE_SIZE * _zoom) * 0.5
	_stage_transform()

	_ellipse(Vector2(142, 159), Vector2(84, 12), Color("#75483230"))
	_ellipse(Vector2(141, 160), Vector2(64, 7), Color("#75483235"))
	_ellipse(Vector2(252, 128), Vector2(29, 6), Color("#7548322a"))
	_ellipse(Vector2(38, 126), Vector2(20, 5), Color("#75483224"))
	draw_texture_rect(PaperArt.PRODUCTS.baking_soda, Rect2(20, 76, 35, 54), false)
	if _motion != "water":
		_prop(JUG_REGION, JUG_SIZE, JUG_PIVOT, JUG_REST, 0)
	if _motion != "product":
		_prop(SPOON_REGION, SPOON_SIZE, SPOON_PIVOT, SPOON_REST, 1.36)
	draw_texture_rect_region(PROPS, BOWL_RECT, BOWL_REGION)
	_draw_contents()
	if _motion == "water":
		_draw_pour()
	elif _motion == "product":
		_draw_spoon()

func _draw_board() -> void:
	var texture_size := PaperArt.TABLE.get_size()
	var crop_height := minf(texture_size.x * size.y / maxf(1.0, size.x), texture_size.y * 0.58)
	var source := Rect2(0, (texture_size.y - crop_height) * 0.62, texture_size.x, crop_height)
	var radius := 10.0
	var centers := [Vector2(size.x - radius, radius), size - Vector2.ONE * radius,
		Vector2(radius, size.y - radius), Vector2.ONE * radius]
	var points := PackedVector2Array()
	var uv := PackedVector2Array()
	for corner in range(4):
		for segment in range(9):
			var angle := (float(corner) - 1.0 + segment / 8.0) * PI * 0.5
			var point: Vector2 = centers[corner] + Vector2.from_angle(angle) * radius
			points.append(point)
			uv.append((source.position + point / size * source.size) / texture_size)
	draw_polygon(points, PackedColorArray([Color.WHITE]), uv, PaperArt.TABLE)
	draw_colored_polygon(points, Color("#fff0d41c"))

func _draw_contents() -> void:
	var amount := float(_water)
	if _motion == "water":
		amount = lerpf(_previous_water, _water, smoothstep(0.29, 0.71, _progress))
	var powder := smoothstep(0.25, 0.56, _progress) if _motion == "product" else 1.0
	var thickness := 0.0
	if _outcome == "ready":
		thickness = smoothstep(0.43, 0.85, _progress) if _motion == "product" else 1.0
	if amount > 0.03 and thickness < 0.995:
		var radius := Vector2(lerpf(17, 58, amount / 2.0), lerpf(4, 15, amount / 2.0))
		_ellipse(SURFACE, radius, WATER_EDGE.lerp(PASTE_EDGE, thickness))
		_ellipse(SURFACE + Vector2(0, -1), radius - Vector2(1.8, 1.1), WATER.lerp(PASTE, thickness))
		_curve(SURFACE + Vector2(-radius.x * 0.25, -1), radius * Vector2(0.57, 0.35), 0.12, 2.9, Color("#e1ece1a8"), 1.3)
	if thickness > 0.0:
		_draw_paste(thickness)
	if thickness < 1.0 and _outcome != "mixing" and powder > 0.0:
		_draw_grains(powder * (1.0 - thickness))

func _draw_paste(thickness: float) -> void:
	var radius := Vector2(47, 14) * lerpf(0.58, 1.0, thickness)
	var edge := PackedVector2Array()
	for index in range(48):
		var angle := TAU * index / 48.0
		var ripple := 1.0 + sin(angle * 5.0) * 0.045 + sin(angle * 3.0 + 0.8) * 0.035
		edge.append(SURFACE + Vector2.from_angle(angle) * radius * ripple)
	draw_colored_polygon(edge, PASTE_EDGE.lerp(PASTE, 0.45))
	_ellipse(SURFACE + Vector2(-1, -2), radius - Vector2(3.0, 2.4), PASTE)
	var spin := TAU * smoothstep(0.42, 0.84, _progress) if _motion == "product" else 0.0
	_curve(SURFACE + Vector2(2, -2), radius * Vector2(0.66, 0.50), spin + 0.25, spin + 4.9, PASTE_EDGE, 1.4)
	_curve(SURFACE + Vector2(-3, -2), radius * Vector2(0.43, 0.29), spin + 1.0, spin + 5.1, Color("#fff6df"), 1.7)

func _draw_grains(amount: float) -> void:
	if amount < 0.03:
		return
	var origin := POWDER_CONTACT if _water == 0 else SURFACE
	var width := 1.0 if _water == 0 else 1.65
	if _water == 0:
		_ellipse(origin + Vector2(0, 1), Vector2(19, 5) * amount, Color("#edd4ac"))
	for index in range(13):
		var offset := Vector2(((index * 17) % 34 - 17) * width, (index * 7) % 11 - 5)
		draw_circle(origin + offset * amount, (1.2 + (index % 3) * 0.5) * amount, PASTE, true)

func _draw_pour() -> void:
	var lean := smoothstep(0.06, 0.26, _progress) * (1.0 - smoothstep(0.71, 0.98, _progress))
	var spout := JUG_REST.lerp(JUG_POUR, lean)
	var arrival := smoothstep(0.19, 0.32, _progress)
	var departure := smoothstep(0.62, 0.77, _progress)
	if arrival > departure:
		var stream := PackedVector2Array()
		for index in range(17):
			var t := lerpf(departure, arrival, index / 16.0)
			var bend := spout + Vector2(-17, 5)
			stream.append(spout.lerp(bend, t).lerp(bend.lerp(WATER_CONTACT, t), t))
		draw_polyline(stream, WATER_EDGE, 5.2, true)
		draw_polyline(stream, WATER_GLEAM, 2.2, true)
	if _progress > 0.30 and _progress < 0.84:
		var spread := smoothstep(0.30, 0.84, _progress)
		var alpha := 1.0 - spread
		_curve(WATER_CONTACT, Vector2(6 + 28 * spread, 2 + 6 * spread), 0, TAU, Color(WATER_GLEAM, alpha), 1.2)
		for index in range(3):
			var travel := clampf((_progress - 0.33 - index * 0.035) / 0.28, 0, 1)
			var drift := Vector2((index - 1) * 15 * travel, -sin(PI * travel) * (11 + 3 * index))
			draw_circle(WATER_CONTACT + drift, 2.0 * sin(PI * travel), WATER_GLEAM, true)
	_prop(JUG_REGION, JUG_SIZE, JUG_PIVOT, spout, -0.84 * lean)

func _draw_spoon() -> void:
	var scoop := smoothstep(0.0, 0.12, _progress)
	var forward := smoothstep(0.10, 0.28, _progress)
	var retreat := smoothstep(0.80, 1.0, _progress)
	var at := SPOON_REST.lerp(Vector2(41, 87), scoop).lerp(Vector2(120, 55), forward)
	var angle := lerpf(1.36, -0.45, forward)
	var stirring := smoothstep(0.39, 0.77, _progress)
	if _water > 0 and _progress >= 0.35:
		var circle := Vector2.from_angle(TAU * stirring * 1.45 + PI)
		var contact := SURFACE + circle * Vector2(28, 6)
		at = at.lerp(contact, smoothstep(0.35, 0.45, _progress))
		angle = lerpf(-0.45, circle.x * 0.27, smoothstep(0.35, 0.49, _progress))
	at = at.lerp(SPOON_REST, retreat) + Vector2(0, -12.0 * sin(PI * retreat))
	angle = lerpf(angle, 1.36, retreat)
	_prop(SPOON_REGION, SPOON_SIZE, SPOON_PIVOT, at, angle)

	if _progress > 0.09 and _progress < 0.41:
		var holding := 1.0 - smoothstep(0.22, 0.35, _progress)
		_ellipse(at, Vector2(8, 4) * holding, PASTE)
		for index in range(8):
			var fall := clampf((_progress - 0.22 - index * 0.012) / 0.13, 0, 1)
			if fall > 0.0 and fall < 1.0:
				var target := POWDER_CONTACT + Vector2((index - 3) * 2, index % 2)
				draw_circle(at.lerp(target, fall * fall), 1.2 + 0.25 * (index % 3), PASTE, true)

func _stage_transform() -> void:
	draw_set_transform(_stage_offset, 0, Vector2.ONE * _zoom)

func _prop(source: Rect2, extent: Vector2, pivot: Vector2, at: Vector2, angle: float) -> void:
	draw_set_transform(_stage_offset + at * _zoom, angle, Vector2.ONE * _zoom)
	draw_texture_rect_region(PROPS, Rect2(-extent * pivot, extent), source)
	_stage_transform()

func _ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	if radius.x < 0.25 or radius.y < 0.25:
		return
	var points := PackedVector2Array()
	for index in range(40):
		points.append(center + Vector2.from_angle(TAU * index / 40.0) * radius)
	draw_colored_polygon(points, color)

func _curve(center: Vector2, radius: Vector2, start: float, end: float, color: Color, width: float) -> void:
	var points := PackedVector2Array()
	for index in range(33):
		points.append(center + Vector2.from_angle(lerpf(start, end, index / 32.0)) * radius)
	draw_polyline(points, color, width, true)
