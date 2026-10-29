extends Control

const Design = preload("res://scripts/design_tokens.gd")
const Backdrop = preload("res://scripts/room_backdrop.gd")
const ROOM_TEXTURE: Texture2D = preload("res://assets/art/home/atelier_room_base_v01.png")
const WASHER_TEXTURE: Texture2D = preload("res://assets/art/home/washer_v01.png")
const TABLE_TEXTURE: Texture2D = preload("res://assets/art/home/folding_table_v01.png")
const PLANT_TEXTURE: Texture2D = preload("res://assets/art/home/foreground_plant_v01.png")
const CAT_CUSHION_TEXTURE: Texture2D = preload("res://assets/art/home/cat_cushion_v01.png")

# The approved concept is rebuilt as production layers. The room stays fixed,
# while the plant and washer effects can move without warping the UI or text.
var washing := false
var cat_cushion := false
var motion_enabled := true
var draw_background := true
var _ambient_time := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# A floor-anchored sprite may extend a few pixels beyond this layout slot.
	# The task paper below provides the visual boundary, so transparent overflow
	# is preferable to cutting off appliance feet.
	clip_contents = false
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	resized.connect(queue_redraw)
	set_process(true)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	if not motion_enabled:
		if _ambient_time != 0.0:
			_ambient_time = 0.0
			queue_redraw()
		return
	_ambient_time = fmod(_ambient_time + delta, Design.MOTION_AMBIENT_CYCLE)
	queue_redraw()

func _cover_rect(texture_size: Vector2, target: Rect2) -> Rect2:
	var scale := maxf(target.size.x / texture_size.x, target.size.y / texture_size.y)
	var drawn := texture_size * scale
	return Rect2(target.position + (target.size - drawn) * 0.5, drawn)

func _sprite_rect(texture: Texture2D, anchor: Vector2, height_ratio: float, pivot: Vector2) -> Rect2:
	# Very short landscape phones have a shallow layout slot. Preserve a useful
	# prop scale from the available width while the Control itself stays inside
	# its scroll viewport.
	var visual_height := size.y
	var viewport_size := get_viewport_rect().size
	if viewport_size.x > viewport_size.y and size.x > size.y * 1.8:
		visual_height = maxf(size.y, minf(size.x * 0.42, 200.0))
	var drawn_height := visual_height * height_ratio
	var drawn_size := texture.get_size() * (drawn_height / texture.get_height())
	return Rect2(size * anchor - drawn_size * pivot, drawn_size)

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
	var breathe := (sin(phase * 0.5) + 1.0) * 0.5
	# The backdrop is full-screen while this layer lives inside the responsive
	# content column. Convert the shared background floor to local coordinates so
	# every prop remains grounded when the task dock changes height.
	var floor_y := Backdrop.home_floor_y(get_viewport_rect().size) - global_position.y
	# The room Control is only the layout slot; the visible perspective floor can
	# be well below it on tall tablets. Keep a lower bound for shallow landscape
	# slots, but never pull props upward with an arbitrary upper clamp.
	floor_y = maxf(floor_y, size.y * 0.78)

	# Cover-cropping protects the composition across phones and tablets.
	if draw_background:
		draw_texture_rect(ROOM_TEXTURE, _cover_rect(ROOM_TEXTURE.get_size(), Rect2(Vector2.ZERO, size)), false)
		draw_colored_polygon(PackedVector2Array([
			Vector2(size.x * 0.08, size.y * 0.50),
			Vector2(size.x * 0.43, size.y * 0.40),
			Vector2(size.x * 0.70, size.y),
			Vector2(size.x * 0.18, size.y),
		]), Color(1.0, 0.88, 0.60, 0.018 + breathe * 0.018))

	# Props sit at different depths in the approved perspective: the table is
	# closest to the viewer, the plant is just over the sill line, and the washer
	# remains nearer the back wall. Landscape phones use restrained offsets so
	# these layers never collide with the navigation row.
	var depth_scale := 0.25 if get_viewport_rect().size.x > get_viewport_rect().size.y else 1.0
	var table_floor_y := floor_y + size.y * 0.17 * depth_scale
	var plant_floor_y := floor_y + size.y * 0.07 * depth_scale
	var washer_floor_y := floor_y + size.y * 0.04 * depth_scale

	_draw_ellipse(Vector2(size.x * 0.90, table_floor_y + 1.0), Vector2(size.x * 0.14, size.y * 0.018), Color(0.25, 0.17, 0.12, 0.16))
	var table_rect := _sprite_rect(TABLE_TEXTURE, Vector2(0.92, table_floor_y / size.y), 0.56, Vector2(0.72, 0.955))
	# Only the right-hand part of the folding table enters this composition. The
	# unused empty tabletop/left leg would otherwise emerge below the washer.
	var table_crop := 0.58 if get_viewport_rect().size.x < 600.0 else 0.32
	var table_source_size := TABLE_TEXTURE.get_size()
	var table_visible_rect := Rect2(
		table_rect.position + Vector2(table_rect.size.x * table_crop, 0),
		Vector2(table_rect.size.x * (1.0 - table_crop), table_rect.size.y)
	)
	var table_source_rect := Rect2(
		Vector2(table_source_size.x * table_crop, 0),
		Vector2(table_source_size.x * (1.0 - table_crop), table_source_size.y)
	)
	draw_texture_rect_region(TABLE_TEXTURE, table_visible_rect, table_source_rect)

	# The plant pivots at the pot base; the pot itself visually stays grounded.
	_draw_ellipse(Vector2(size.x * 0.08, plant_floor_y + 1.0), Vector2(size.x * 0.075, size.y * 0.014), Color(0.25, 0.17, 0.12, 0.13))
	var plant_pivot := Vector2(0.45, 0.965)
	var plant_rect := _sprite_rect(PLANT_TEXTURE, Vector2(0.07, plant_floor_y / size.y), 0.54, plant_pivot)
	_draw_rotated_sprite(PLANT_TEXTURE, plant_rect, plant_pivot, sway if motion_enabled else 0.0)

	# Washer body is static; only the glass highlight/drum layer rotates.
	# The approved composition places the washer in the right-hand visual third,
	# leaving the window and plant as a clear group on the left.
	_draw_ellipse(Vector2(size.x * 0.68, washer_floor_y + 1.0), Vector2(size.x * 0.13, size.y * 0.020), Color(0.25, 0.17, 0.12, 0.18))
	var washer_rect := _sprite_rect(WASHER_TEXTURE, Vector2(0.68, washer_floor_y / size.y), 0.64, Vector2(0.50, 0.91))
	draw_texture_rect(WASHER_TEXTURE, washer_rect, false)
	var door_center := washer_rect.position + washer_rect.size * Vector2(0.50, 0.57)
	var door_radius := washer_rect.size.x * 0.215
	var drum_angle := _ambient_time * 2.8 if washing and motion_enabled else -0.52
	draw_arc(door_center, door_radius, drum_angle, drum_angle + PI * 0.72, 32, Color(1.0, 0.91, 0.69, 0.36), maxf(1.2, washer_rect.size.x * 0.012), true)
	if washing:
		draw_circle(door_center + Vector2.from_angle(drum_angle) * door_radius * 0.44, door_radius * 0.10, Color(0.72, 0.83, 0.78, 0.38))

	if cat_cushion:
		_draw_cat_cushion(floor_y, breathe)

func _draw_cat_cushion(floor_y: float, breathe: float) -> void:
	var height_ratio := 0.205 * (1.0 + (breathe - 0.5) * 0.006 if motion_enabled else 1.0)
	var pivot := Vector2(0.50, 0.91)
	var rect := _sprite_rect(CAT_CUSHION_TEXTURE, Vector2(0.31, floor_y / size.y + 0.006), height_ratio, pivot)
	draw_texture_rect(CAT_CUSHION_TEXTURE, rect, false)

func _draw_ellipse(center: Vector2, radii: Vector2, color: Color) -> void:
	var points := PackedVector2Array()
	for index in range(32):
		var angle := TAU * index / 32.0
		points.append(center + Vector2(cos(angle) * radii.x, sin(angle) * radii.y))
	draw_colored_polygon(points, color)
