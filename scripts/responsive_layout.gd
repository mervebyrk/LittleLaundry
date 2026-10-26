class_name ResponsiveLayout
extends RefCounted

const MIN_GUTTER := 12.0
const MAX_PORTRAIT_CONTENT_WIDTH := 760.0
const MAX_WIDE_CONTENT_WIDTH := 1180.0
# Geriye dönük ad: tüm düzenlerin ulaşabileceği mutlak üst sınır.
const MAX_CONTENT_WIDTH := MAX_WIDE_CONTENT_WIDTH
const TABLET_MIN_SHORT_SIDE := 600.0

static func metrics(viewport_size: Vector2) -> Dictionary:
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
	var available_width := maxf(1.0, width - gutter * 2.0)
	var max_width := MAX_WIDE_CONTENT_WIDTH if wide else MAX_PORTRAIT_CONTENT_WIDTH
	var content_width := minf(available_width, max_width)
	var size_class := "compact"
	if available_width >= 840.0:
		size_class = "expanded"
	elif available_width >= 600.0:
		size_class = "medium"
	# Yatay telefonda iki alan da okunabilir kalmalı; tablette görev paneli biraz büyür.
	var task_dock_width := 0.0
	if wide:
		task_dock_width = clampf(content_width * (0.36 if tablet else 0.38), 280.0, 420.0)
	return {
		"gutter": gutter,
		"content_width": content_width,
		"compact_height": height < 720.0,
		"wide": wide,
		"tablet": tablet,
		"size_class": size_class,
		"task_dock_width": task_dock_width,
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

# Product shelves use the available content width, including tablet/landscape caps.
static func product_columns(content_width: float) -> int:
	if content_width >= 900.0:
		return 4
	if content_width >= 600.0:
		return 3
	return 2
