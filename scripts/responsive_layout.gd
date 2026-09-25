class_name ResponsiveLayout
extends RefCounted

const MIN_GUTTER := 12.0
const MAX_CONTENT_WIDTH := 680.0

static func metrics(viewport_size: Vector2) -> Dictionary:
	var width := maxf(viewport_size.x, 1.0)
	var height := maxf(viewport_size.y, 1.0)
	var gutter := 12.0
	if width >= 600.0:
		gutter = 28.0
	elif width >= 420.0:
		gutter = 18.0
	var available_width := maxf(1.0, width - gutter * 2.0)
	return {
		"gutter": gutter,
		"content_width": minf(available_width, MAX_CONTENT_WIDTH),
		"compact_height": height < 700.0,
		"wide": width > height,
		"ui_scale": clampf(minf(width / 390.0, height / 844.0), 0.88, 1.16),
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

