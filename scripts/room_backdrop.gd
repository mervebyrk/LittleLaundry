extends Control

const PaperArt = preload("res://scripts/paper_laundry_art.gd")
const Design = preload("res://scripts/design_tokens.gd")

const PORTRAIT: Texture2D = preload("res://assets/art/storybook/workshop_room_v01.png")
const TABLET: Texture2D = preload("res://assets/art/storybook/workshop_room_tablet_v01.png")
const LANDSCAPE: Texture2D = preload("res://assets/art/storybook/workshop_room_wide_v01.png")

var room := "home":
	set(value):
		room = value
		queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

static func art_layout(viewport_size: Vector2, view: String) -> Dictionary:
	var aspect := viewport_size.x / maxf(viewport_size.y, 1.0)
	var texture := PORTRAIT
	# Floor starts at the lower edge of the baseboard in each illustration.
	var source_floor := 896.0
	if aspect >= 1.58:
		texture = LANDSCAPE
		source_floor = 576.0
	elif aspect >= 1.0:
		texture = TABLET
		source_floor = 659.0

	var scale := maxf(viewport_size.x / texture.get_width(), viewport_size.y / texture.get_height())
	var drawn_size := texture.get_size() * scale
	var origin := (viewport_size - drawn_size) * 0.5
	var target_ratio := 0.54 if view == "home" else (0.48 if view in ["wash", "dry"] else 0.57)
	var short_portrait := view == "home" and aspect < 1.0 and viewport_size.y < 720.0
	if short_portrait:
		var available_height := clampf(inverse_lerp(560.0, 720.0, viewport_size.y), 0.0, 1.0)
		target_ratio = lerpf(0.405, 0.54, available_height)

	var target_y := viewport_size.y * target_ratio - source_floor * scale
	origin.y = clampf(target_y, minf(0.0, viewport_size.y - drawn_size.y), 0.0)
	var floor_extension := Rect2()
	if short_portrait and target_y < origin.y:
		# In a short portrait room the floor needs to start above the task
		# panel. Reframe the wall at its original scale and lengthen only
		# the open floor below the baseboard to fill the bottom of the screen.
		origin.y = target_y
		var floor_y := origin.y + source_floor * scale
		floor_extension = Rect2(origin.x, floor_y, drawn_size.x, viewport_size.y - floor_y)
	return {
		"texture": texture,
		"rect": Rect2(origin, drawn_size),
		"floor_y": origin.y + source_floor * scale,
		"floor_extension": floor_extension,
		"source_floor": source_floor,
	}

static func home_floor_y(viewport_size: Vector2) -> float:
	return art_layout(viewport_size, "home").floor_y

static func shows_worktop(viewport_size: Vector2, view: String) -> bool:
	return viewport_size.x < viewport_size.y and view in ["product_tray", "feel", "formula", "prepare", "sort", "fold", "atlas"]

func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	if shows_worktop(size, room):
		var scene := Rect2(Vector2.ZERO, size)
		draw_texture_rect(PaperArt.TABLE, scene, false, Color(0.98, 0.97, 0.98))
		if room == "atlas":
			draw_rect(scene, Color(Design.PAPER, 0.36))
		return
	var layout := art_layout(size, room)
	var extension: Rect2 = layout.floor_extension
	if extension.has_area():
		var texture: Texture2D = layout.texture
		var source := texture.get_size()
		var wall := Rect2(layout.rect.position, Vector2(layout.rect.size.x, extension.position.y - layout.rect.position.y))
		draw_texture_rect_region(texture, wall, Rect2(0, 0, source.x, layout.source_floor))
		draw_texture_rect_region(texture, extension, Rect2(0, layout.source_floor, source.x, source.y - layout.source_floor))
	else:
		draw_texture_rect(layout.texture, layout.rect, false)
	var opacity := 0.12 if room == "home" else 0.30
	if room in ["workshop", "atlas", "closet", "room", "store", "settings", "dev", "chapters"]:
		opacity = 0.56
	draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.96, 0.87, opacity))
