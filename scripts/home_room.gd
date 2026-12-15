extends Control

signal basket_cue_changed(strength: float)

const Design = preload("res://scripts/design_tokens.gd")
const Backdrop = preload("res://scripts/room_backdrop.gd")
const WASHER_TEXTURE := preload("res://scripts/paper_laundry_art.gd").WASHER
const WorkshopTable = preload("res://scripts/workshop_table.gd")
const PLANT_TEXTURE: Texture2D = preload("res://assets/art/storybook/plant_v01.svg")
const CAT_CUSHION_TEXTURE: Texture2D = preload("res://assets/art/home/cat_cushion_v01.png")
const WASHER_FEET := Vector2(0.50, 0.92)
const TABLE_FEET := Vector2(0.50, 0.945)
const POT_FEET := Vector2(0.48, 0.96)
const CUSHION_FEET := Vector2(0.50, 0.91)
const BASKET_FEET := Vector2(0.50, 0.94)
const BASKET_CUE_DELAY := 0.48
const BASKET_CUE_DURATION := 0.76

# The approved concept is rebuilt as production layers. The room stays fixed,
# while the plant and washer effects can move without warping the UI or text.
var washing := false
var cat_cushion := false
var decor_id := ""
var motion_enabled := true
var _ambient_time := 0.0
var _order_basket: Button
var _basket_art: TextureRect
var _basket_lift := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	resized.connect(queue_redraw)
	set_process(motion_enabled)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if not motion_enabled:
		if _ambient_time != 0.0:
			_ambient_time = 0.0
			queue_redraw()
		return
	_ambient_time = fmod(_ambient_time + delta, Design.MOTION_AMBIENT_CYCLE)
	_update_basket_cue()
	queue_redraw()

func _update_basket_cue() -> void:
	if _order_basket == null or _order_basket.disabled:
		return
	var phase := clampf((_ambient_time - BASKET_CUE_DELAY) / BASKET_CUE_DURATION, 0.0, 1.0)
	var lift := 0.0 if _order_basket.button_pressed else pow(sin(PI * phase), 2.0)
	if is_equal_approx(lift, _basket_lift):
		return
	_basket_lift = lift
	# Move the drawing around its base so the real hit area stays put.
	_basket_art.pivot_offset = _basket_art.size * BASKET_FEET
	_basket_art.position = Vector2.UP * (_basket_art.size.y * 0.105 * _basket_lift)
	_basket_art.rotation = deg_to_rad(4.0) * sin(TAU * phase) * _basket_lift
	basket_cue_changed.emit(_basket_lift)

func _sprite_rect(texture: Texture2D, feet: Vector2, wanted_height: float, max_width: float, top: float, pivot: Vector2) -> Rect2:
	var footprint := texture.get_size()
	var height := minf(wanted_height, max_width * footprint.y / footprint.x)
	height = minf(height, maxf(0.0, feet.y - top) / pivot.y)
	var drawn_size := footprint * (height / footprint.y)
	return Rect2(feet - drawn_size * pivot, drawn_size)

func prop_layout() -> Dictionary:
	var viewport := get_viewport_rect().size
	var wide := viewport.x > viewport.y
	var tablet := minf(viewport.x, viewport.y) >= 600.0
	var floor_y := Backdrop.home_floor_y(viewport) - global_position.y
	var floor_depth := maxf(0.0, size.y - floor_y - 10.0)
	var title := get_node_or_null("HomeTitleCard") as Control
	var top := title.position.y + title.size.y + 8.0 if title != null else 8.0
	var scale_to_width := 0.33 if tablet else (0.43 if wide else 0.40)
	var unit := minf(size.x * scale_to_width, 198.0 if tablet else 156.0)
	var washer := _sprite_rect(WASHER_TEXTURE, Vector2(size.x * 0.76, floor_y + floor_depth * 0.72), unit, size.x * 0.36, top, WASHER_FEET)
	# Scale the other props against the actual washer height, after fitting it.
	# This keeps their proportions stable when the viewport gets shallower.
	unit = washer.size.y
	var table := _sprite_rect(WorkshopTable.TEXTURE, Vector2(size.x * 0.23, floor_y + floor_depth * 0.66), unit * 0.68, size.x * 0.36, top, TABLE_FEET)
	var plant := _sprite_rect(PLANT_TEXTURE, Vector2(size.x * 0.49, floor_y + floor_depth * 0.26), unit * 0.51, size.x * 0.15, top, POT_FEET)
	var cushion := _sprite_rect(CAT_CUSHION_TEXTURE, Vector2(size.x * 0.48, floor_y + floor_depth * 0.90), unit * 0.25, size.x * 0.16, top, CUSHION_FEET)

	# The window is on the left of all three paintings. Hang the cloth on the
	# clear wall between the window and the washer, above the floor props.
	var line_width := size.x * (0.34 if wide else 0.28)
	var clear_wall_bottom := minf(plant.position.y, washer.position.y) - 7.0
	var line_height := minf(clampf(line_width * 0.29, 20.0, 40.0), clear_wall_bottom - top)
	var line_top := lerpf(top, maxf(top, clear_wall_bottom - line_height), 0.40)
	var line := Rect2(Vector2(size.x * (0.38 if wide else 0.35), line_top), Vector2(line_width, line_height))
	if line_height < 18.0:
		line.size = Vector2.ZERO
	return {"washer": washer, "table": table, "plant": plant, "cushion": cushion, "line": line, "floor_y": floor_y}

func place_order_basket(basket: Button, illustration: TextureRect) -> void:
	_order_basket = basket
	_basket_art = illustration
	add_child(basket)
	var place := func() -> void:
		if not is_inside_tree() or not is_instance_valid(basket):
			return
		var props := prop_layout()
		var table: Rect2 = props.table
		var washer: Rect2 = props.washer
		var feet := table.position + table.size * Vector2(0.53, 0.23)
		if not decor_id.is_empty():
			feet = Vector2(table.end.x, maxf(table.end.y, washer.end.y) + 4.0)
		var available := (size - basket.size).max(Vector2.ZERO)
		basket.position = (feet - basket.size * BASKET_FEET).clamp(Vector2.ZERO, available)
		queue_redraw()
	resized.connect(place)
	var title := get_node_or_null("HomeTitleCard") as Control
	if title != null:
		title.resized.connect(place)
	place.call_deferred()

func _draw_rotated_sprite(texture: Texture2D, rect: Rect2, pivot: Vector2, angle: float) -> void:
	var origin := rect.position + rect.size * pivot
	draw_set_transform(origin, angle)
	draw_texture_rect(texture, Rect2(-rect.size * pivot, rect.size), false)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw() -> void:
	if size.x <= 1.0 or size.y <= 1.0:
		return
	var phase := _ambient_time / Design.MOTION_AMBIENT_CYCLE * TAU
	var sway := sin(phase) * deg_to_rad(0.8)
	var props := prop_layout()
	var line: Rect2 = props.line
	if line.has_area():
		_draw_laundry_line(line, phase)
	_draw_window_motes(phase)

	var plant_rect: Rect2 = props.plant
	_draw_contact_shadow(plant_rect, POT_FEET, 0.32)
	_draw_rotated_sprite(PLANT_TEXTURE, plant_rect, POT_FEET, sway if motion_enabled else 0.0)

	var table_rect: Rect2 = props.table
	_draw_contact_shadow(table_rect, TABLE_FEET, 0.43)
	WorkshopTable.draw_at(self, table_rect, decor_id)

	var washer_rect: Rect2 = props.washer
	_draw_contact_shadow(washer_rect, WASHER_FEET, 0.46)
	draw_texture_rect(WASHER_TEXTURE, washer_rect, false)

	var door_center := washer_rect.position + washer_rect.size * Vector2(0.50, 0.57)
	var door_radius := washer_rect.size.x * 0.215
	var drum_angle := _ambient_time * 2.8 if washing and motion_enabled else -0.52
	draw_arc(door_center, door_radius, drum_angle, drum_angle + PI * 0.72, 32, Color(1.0, 0.91, 0.69, 0.36), maxf(1.2, washer_rect.size.x * 0.012), true)
	if washing:
		draw_circle(door_center + Vector2.from_angle(drum_angle) * door_radius * 0.44, door_radius * 0.10, Color(0.72, 0.83, 0.78, 0.38))

	if cat_cushion:
		var cushion: Rect2 = props.cushion
		if motion_enabled:
			var feet := cushion.position + cushion.size * CUSHION_FEET
			cushion.size *= 1.0 + sin(phase) * 0.003
			cushion.position = feet - cushion.size * CUSHION_FEET
		_draw_contact_shadow(cushion, CUSHION_FEET, 0.42)
		draw_texture_rect(CAT_CUSHION_TEXTURE, cushion, false)

	if _order_basket != null:
		var basket := Rect2(_order_basket.position, _order_basket.size)
		var feet := basket.position + basket.size * BASKET_FEET
		_draw_ellipse(feet + Vector2.DOWN,
			Vector2(basket.size.x * lerpf(0.31, 0.27, _basket_lift), clampf(basket.size.y * 0.034, 2.0, 7.0)),
			Color(Design.INK, lerpf(0.16, 0.09, _basket_lift)))
		if not _order_basket.disabled:
			_draw_basket_cue(basket)

func _draw_basket_cue(basket: Rect2) -> void:
	var origin := basket.position + basket.size * Vector2(0.92, 0.37)
	var strength := lerpf(0.80, 1.0, _basket_lift)
	var length := basket.size.y * lerpf(0.09, 0.13, _basket_lift)
	for angle in [-1.10, -0.48, 0.14]:
		var direction := Vector2.from_angle(angle)
		var start := origin + direction * (basket.size.y * 0.045)
		var end := start + direction * length
		draw_line(start, end, Color(Design.INK, strength * 0.55), 4.2, true)
		draw_line(start, end, Color(Design.PAPER, strength), 2.4, true)

func _draw_laundry_line(bounds: Rect2, phase: float) -> void:
	var start := bounds.position + Vector2(0, bounds.size.y * 0.11)
	var middle := start + Vector2(bounds.size.x * 0.5, bounds.size.y * 0.10)
	var finish := start + Vector2(bounds.size.x, -1)
	draw_polyline(PackedVector2Array([start, middle, finish]), Design.INK, 1.5, true)
	for hook in [start, finish]:
		draw_circle(hook, 3.2, Design.INK, true, -1, true)
		draw_circle(hook + Vector2(-0.5, -0.5), 1.8, Design.WOOD, true, -1, true)
	for index in range(2):
		var fabric_origin := start.lerp(middle, 0.58) if index == 0 else middle.lerp(finish, 0.47)
		var width := bounds.size.x * (0.24 if index == 0 else 0.20)
		var length := bounds.size.y * (0.56 if index == 0 else 0.65)
		var drift := sin(phase + float(index) * 1.2) * minf(3.0, width * 0.07) if motion_enabled else 0.0
		var cloth := PackedVector2Array([
			fabric_origin + Vector2(-width * 0.5, 0), fabric_origin + Vector2(width * 0.5, 1),
			fabric_origin + Vector2(width * 0.53 + drift, length), fabric_origin + Vector2(drift, length + 2),
			fabric_origin + Vector2(-width * 0.49 + drift, length - 1),
		])
		draw_colored_polygon(cloth, Design.PAPER if index == 0 else Design.SAGE_LIGHT)
		draw_polyline(PackedVector2Array([cloth[0], cloth[1], cloth[2], cloth[3], cloth[4], cloth[0]]), Design.INK, 1.5, true)
		draw_line(cloth[0].lerp(cloth[4], 0.76), cloth[1].lerp(cloth[2], 0.76), Design.WOOD, 1.3, true)
		for pin in [-0.34, 0.34]:
			var point := fabric_origin + Vector2(width * pin, 0)
			draw_line(point - Vector2(0, 3), point + Vector2(0, 5), Design.WOOD, 3.0, true)

func _draw_window_motes(phase: float) -> void:
	if not motion_enabled:
		return
	for index in range(7):
		var offset := float(index) * 1.9
		var origin := size * Vector2(0.09 + float(index % 4) * 0.09, 0.23 + float(index) * 0.075)
		var drift := Vector2(sin(phase + offset) * 7.0, cos(phase + offset) * 5.0)
		draw_circle(origin + drift, 1.3 + float(index % 3) * 0.35, Color(Design.PAPER, 0.48), true, -1, true)

func _draw_contact_shadow(rect: Rect2, pivot: Vector2, width_ratio: float) -> void:
	var feet := rect.position + rect.size * pivot
	_draw_ellipse(feet + Vector2(0, 1), Vector2(rect.size.x * width_ratio, clampf(rect.size.y * 0.034, 2.0, 7.0)), Color(Design.INK, 0.16))

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(32):
		var angle := TAU * index / 32.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
