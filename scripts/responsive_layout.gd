class_name ResponsiveLayout
extends RefCounted

const MIN_GUTTER := 12.0
const MAX_PORTRAIT_CONTENT_WIDTH := 760.0
const MAX_WIDE_CONTENT_WIDTH := 1180.0
# Geriye dönük ad: tüm düzenlerin ulaşabileceği mutlak üst sınır.
const MAX_CONTENT_WIDTH := MAX_WIDE_CONTENT_WIDTH
const TABLET_MIN_SHORT_SIDE := 600.0

static func metrics(viewport_size: Vector2, safe_insets: Dictionary = {}) -> Dictionary:
	var width := maxf(viewport_size.x, 1.0)
	var height := maxf(viewport_size.y, 1.0)
	var short_side := minf(width, height)
	var wide := width > height
	var tablet := short_side >= TABLET_MIN_SHORT_SIDE
	var gutter := MIN_GUTTER
	if width >= 840.0:
		gutter = 32.0
	elif width >= 600.0:
		gutter = 24.0
	elif width >= 360.0:
		gutter = 16.0
	var short_wide := wide and height < 520.0
	var vertical_gutter := minf(gutter, roundf(height * 0.055)) if short_wide else gutter
	var horizontal_insets := roundf(safe_insets.get("left", 0.0)) + roundf(safe_insets.get("right", 0.0))
	var vertical_insets := roundf(safe_insets.get("top", 0.0)) + roundf(safe_insets.get("bottom", 0.0))
	var available_width := maxf(1.0, width - horizontal_insets - gutter * 2.0)
	var content_height := maxf(1.0, height - vertical_insets - vertical_gutter * 2.0)
	var max_width := MAX_WIDE_CONTENT_WIDTH if wide else MAX_PORTRAIT_CONTENT_WIDTH
	var content_width := minf(available_width, max_width)
	var content_short_side := minf(content_width, content_height)
	var size_class := "compact"
	if available_width >= 840.0:
		size_class = "expanded"
	elif available_width >= 600.0:
		size_class = "medium"
	# Yatay telefonda iki alan da okunabilir kalmalı; tablette görev paneli biraz büyür.
	var task_dock_width := 0.0
	if wide:
		var minimum_dock := minf(280.0, content_width * 0.46)
		task_dock_width = clampf(content_width * (0.36 if tablet else 0.42), minimum_dock, 420.0)
	return {
		"gutter": gutter,
		"vertical_gutter": vertical_gutter,
		"content_width": content_width,
		"content_height": content_height,
		"compact_height": height - vertical_insets < 720.0,
		"short_wide": short_wide,
		"compact_work": short_wide or content_height <= 760.0,
		"tight_landscape": short_wide and content_height < 310.0,
		"wide": wide,
		"tablet": tablet,
		"size_class": size_class,
		"task_dock_width": task_dock_width,
		"work_gap": clampf(roundf(content_width * 0.017), 8.0, 16.0),
		"home_room_height": clampf(roundf(content_height * 0.23), 72.0, 180.0),
		"tab_width": clampf(roundf(content_width * 0.20), 48.0, 156.0) if wide else 0.0,
		"tab_height": clampf(roundf(content_height * 0.125), 50.0, 54.0) if short_wide else clampf(roundf(content_height * 0.082), 58.0, 68.0),
		"ui_scale": 1.0 + clampf((content_short_side - 352.0) / 2200.0, 0.0, 0.16),
	}

static func mobile_safe_insets(viewport_size: Vector2) -> Dictionary:
	var empty := {"left": 0.0, "top": 0.0, "right": 0.0, "bottom": 0.0}
	if not OS.has_feature("mobile"):
		return empty
	var window_size := Vector2(DisplayServer.window_get_size())
	var safe := Rect2(DisplayServer.get_display_safe_area())
	if window_size.x <= 0.0 or window_size.y <= 0.0:
		return empty
	if safe.size.x <= 0.0 or safe.size.y <= 0.0:
		return empty
	var scale := Vector2(viewport_size.x / window_size.x, viewport_size.y / window_size.y)
	return {
		"left": maxf(0.0, safe.position.x * scale.x),
		"top": maxf(0.0, safe.position.y * scale.y),
		"right": maxf(0.0, (window_size.x - safe.end.x) * scale.x),
		"bottom": maxf(0.0, (window_size.y - safe.end.y) * scale.y),
	}
