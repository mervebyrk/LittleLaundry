extends Control

signal stirring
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
const SPOON_SIZE := Vector2(27, 82)
const SPOON_PIVOT := Vector2(0.50, 0.83)
const PACK_SIZE := Vector2(47, 53)
const PACK_PIVOT := Vector2(0.51, 0.15)
const PACK_REST := Vector2(34, 81)
const PACK_TIP := Vector2(49, 54)
const JUG_REST := Vector2(220, 81)
const JUG_POUR := Vector2(174, 43)
const SPOON_REST := Vector2(87, 154)
const SPOON_REST_ANGLE := -1.47
const SPOON_LOAD := Vector2(58, 103)
const SPOON_CARRY := Vector2(125, 46)
const SPOON_TIP := Vector2(127, 55)
const SPOON_CLEAR := Vector2(46, 64)
const SURFACE := Vector2(139, 89)
const WATER_CONTACT := Vector2(155, 86)
const POWDER_CONTACT := Vector2(124, 90)
const DOSE_START := 0.93
const DOSE_END := 1.24
const POWDER_FALL_TIME := 0.19
const STIR_START := DOSE_END + POWDER_FALL_TIME + 0.07
const STIR_END := 1.96
const SPOON_RETURN_TIME := 0.45
const WATER := Color("#8bbcb8")
const WATER_EDGE := Color("#679c9b")
const WATER_GLEAM := Color("#e3eee0")
const PASTE := Color("#f9e7c6")
const PASTE_EDGE := Color("#d7b68c")
const POWDER := Color("#fff5df")

var _animation: Tween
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
	if _animation != null:
		_animation.kill()
	_previous_water = _water
	_water = int(state.water)
	_outcome = str(state.outcome)
	_motion = "" if reduced_motion or motion not in ["water", "product"] else motion
	_progress = 1.0 if _motion.is_empty() else 0.0
	if is_playing():
		_animation = create_tween()
		if _motion == "water":
			_animation.tween_property(self, "_progress", 1.0, 0.82)
		elif _water > 0:
			_animation.tween_property(self, "_progress", STIR_START, STIR_START)
			_animation.tween_callback(stirring.emit)
			_animation.tween_property(self, "_progress", STIR_END + SPOON_RETURN_TIME, STIR_END + SPOON_RETURN_TIME - STIR_START)
		else:
			_animation.tween_property(self, "_progress", STIR_START + SPOON_RETURN_TIME, STIR_START + SPOON_RETURN_TIME)
		_animation.tween_callback(_settle)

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
	_ellipse(Vector2(33, 126), Vector2(19, 4), Color("#75483224"))
	if _motion != "water":
		_prop(JUG_REGION, JUG_SIZE, JUG_PIVOT, JUG_REST, 0)
	draw_texture_rect_region(PROPS, BOWL_RECT, BOWL_REGION)
	_draw_contents()
	if _motion == "water":
		_draw_pour()
	if _motion == "product":
		_draw_powder_action()
	else:
		_draw_pack(PACK_REST, 0.0)
		_draw_spoon_at_rest()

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
	var powder := smoothstep(DOSE_START + 0.13, DOSE_END + POWDER_FALL_TIME, _progress) if _motion == "product" else 1.0
	var thickness := 0.0
	if _outcome == "ready":
		thickness = smoothstep(STIR_START, STIR_END, _progress) if _motion == "product" else 1.0
	if amount > 0.03 and thickness < 0.995:
		var radius := Vector2(lerpf(17, 58, amount / 2.0), lerpf(4, 15, amount / 2.0))
		_ellipse(SURFACE, radius, WATER_EDGE.lerp(PASTE_EDGE, thickness))
		_ellipse(SURFACE + Vector2(0, -1), radius - Vector2(1.8, 1.1), WATER.lerp(PASTE, thickness))
		_curve(SURFACE + Vector2(-radius.x * 0.25, -1), radius * Vector2(0.57, 0.35), 0.12, 2.9, Color("#e1ece1a8"), 1.3)
	if thickness > 0.0:
		_draw_paste(thickness)
	if _outcome != "mixing" and powder > 0.0:
		var dispersed := smoothstep(STIR_START, STIR_END, _progress) if _motion == "product" else 1.0
		_draw_powder_in_bowl(powder, dispersed)

func _draw_paste(thickness: float) -> void:
	var radius := Vector2(47, 14) * lerpf(0.58, 1.0, thickness)
	var edge := PackedVector2Array()
	for index in range(48):
		var angle := TAU * index / 48.0
		var ripple := 1.0 + sin(angle * 5.0) * 0.045 + sin(angle * 3.0 + 0.8) * 0.035
		edge.append(SURFACE + Vector2.from_angle(angle) * radius * ripple)
	draw_colored_polygon(edge, PASTE_EDGE.lerp(PASTE, 0.45))
	_ellipse(SURFACE + Vector2(-1, -2), radius - Vector2(3.0, 2.4), PASTE)
	var spin := TAU * smoothstep(STIR_START, STIR_END, _progress) if _motion == "product" else 0.0
	_curve(SURFACE + Vector2(2, -2), radius * Vector2(0.66, 0.50), spin + 0.25, spin + 4.9, PASTE_EDGE, 1.4)
	_curve(SURFACE + Vector2(-3, -2), radius * Vector2(0.43, 0.29), spin + 1.0, spin + 5.1, Color("#fff6df"), 1.7)

func _draw_powder_in_bowl(amount: float, dispersed: float) -> void:
	var mound := amount if _water == 0 else amount * (1.0 - dispersed)
	_draw_powder_mound(POWDER_CONTACT, Vector2(19, 6) * mound)
	if _water > 0 and _outcome == "failed":
		for index in range(12):
			var offset := Vector2(index * 17 % 57 - 28, index * 7 % 12 - 6)
			draw_circle(SURFACE + offset * dispersed, 1.4 * dispersed, Color("#ece2c9"), true)

func _draw_powder_mound(center: Vector2, radius: Vector2) -> void:
	_ellipse(center + Vector2(0, 1), radius, PASTE_EDGE)
	_ellipse(center - Vector2(1, 1), radius * Vector2(0.91, 0.88), POWDER)
	for index in range(4):
		var offset := Vector2(-0.5 + index * 0.28, 0.2 if index % 2 == 0 else -0.22)
		draw_circle(center + radius * offset, radius.y * 0.16, PASTE, true)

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

func _draw_spoon_at_rest() -> void:
	_ellipse(Vector2(52, 159), Vector2(38, 4), Color("#75483238"))
	_prop(SPOON_REGION, SPOON_SIZE, SPOON_PIVOT, SPOON_REST, SPOON_REST_ANGLE)

func _draw_pack(at: Vector2, lean: float) -> void:
	draw_set_transform(_stage_offset + at * _zoom, 1.95 * lean, Vector2.ONE * _zoom)
	draw_texture_rect(PaperArt.PRODUCTS.baking_soda, Rect2(-PACK_SIZE * PACK_PIVOT, PACK_SIZE), false)
	if lean > 0.15:
		var opening := smoothstep(0.15, 0.65, lean)
		_ellipse(Vector2.ZERO, Vector2(10, 3.6) * opening, Color("#b8997b"))
		_ellipse(Vector2(0, -0.3), Vector2(8, 2.4) * opening, Color("#745448"))
		_ellipse(Vector2(1, 0.7), Vector2(6, 1.3) * opening, POWDER)
	_stage_transform()

func _draw_powder_action() -> void:
	var time := _progress
	var scoop := smoothstep(0.0, 0.22, time)
	var carry := smoothstep(0.65, 0.89, time)
	var tip := smoothstep(0.84, DOSE_START, time)
	var lean := smoothstep(0.08, 0.25, time) * (1.0 - smoothstep(0.54, 0.74, time))
	var at := SPOON_REST.lerp(SPOON_LOAD, scoop).lerp(SPOON_CARRY, carry).lerp(SPOON_TIP, tip)
	# Start with the handle pointing left. Travel over the bowl handle-first,
	# then tip the spoon's lower edge toward the center of the bowl.
	var angle := lerpf(SPOON_REST_ANGLE, 0.93, scoop)
	angle = lerpf(angle, 1.34, carry)
	angle = lerpf(angle, 0.40, tip)
	var return_start := STIR_START
	if _water > 0:
		var stir := smoothstep(STIR_START, STIR_END, time)
		var circle := Vector2.from_angle(TAU * stir * 1.45 + PI)
		var dip := smoothstep(STIR_START, STIR_START + 0.13, time)
		at = at.lerp(SURFACE + circle * Vector2(24, 4.5), dip)
		angle = lerpf(angle, circle.x * 0.31, dip)
		return_start = STIR_END
	var retreat := clampf((time - return_start) / SPOON_RETURN_TIME, 0.0, 1.0)
	if retreat > 0.0:
		# Raise the spoon above the rim before crossing to the empty space
		# on the left. Turn it flat only as it reaches the table.
		var lift := smoothstep(0.0, 0.26, retreat)
		var clear := smoothstep(0.16, 0.66, retreat)
		var lower := smoothstep(0.60, 1.0, retreat)
		at.y = lerpf(at.y, SPOON_CLEAR.y, lift)
		at = at.lerp(SPOON_CLEAR, clear).lerp(SPOON_REST, lower)
		angle = lerpf(lerpf(angle, 1.14, lift), SPOON_REST_ANGLE, lower)
	var pack_at := PACK_REST.lerp(PACK_TIP, lean)
	_draw_pack(pack_at, lean)
	if scoop < 1.0 or retreat > 0.0:
		var on_table := maxf(1.0 - scoop, smoothstep(0.68, 1.0, retreat))
		_ellipse(Vector2(52, 159), Vector2(38, 4), Color("#754832", on_table * 0.22))
	_prop(SPOON_REGION, SPOON_SIZE, SPOON_PIVOT, at, angle)
	var held := smoothstep(0.37, 0.63, time) * (1.0 - smoothstep(DOSE_START, DOSE_END, time))
	_draw_powder_mound(at - Vector2(0, 1), Vector2(11, 6) * held)
	_draw_powder_fall(PACK_TIP + Vector2(2, 1), SPOON_LOAD, time, 0.25, 0.48, 5.0)
	var lip := SPOON_TIP + Vector2(0, 12).rotated(0.40)
	_draw_powder_fall(lip, POWDER_CONTACT, time, DOSE_START, DOSE_END, 8.0)

func _draw_powder_fall(origin: Vector2, target: Vector2, time: float, start: float, end: float, spread: float) -> void:
	if time < start or time >= end + POWDER_FALL_TIME:
		return
	for index in range(24):
		var age := (time - lerpf(start, end, index / 23.0)) / POWDER_FALL_TIME
		if age > 0.0 and age < 1.0:
			var offset := Vector2((index * 13 % 17 - 8) / 8.0 * spread, index % 3 - 1)
			var point := origin.lerp(target + offset, age * age)
			draw_circle(point, 1.05 + (index % 4) * 0.34, POWDER.lerp(PASTE, (index % 3) * 0.28), true)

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
