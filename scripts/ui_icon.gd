class_name LaundryUiIcon
extends Control

# Nunito has no star, heart, check or arrow glyphs, so these small symbols are drawn in code.

var kind := "star"
var color := Color.WHITE

func _init(p_kind := "star", p_color := Color.WHITE, p_size := 18.0) -> void:
	kind = p_kind
	color = p_color
	custom_minimum_size = Vector2(p_size, p_size)
	size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var s := minf(size.x, size.y)
	var c := size * 0.5
	var stroke := maxf(1.6, s * 0.13)
	match kind:
		"lock":
			draw_arc(c + Vector2(0, -0.15) * s, s * 0.22, PI, TAU, 20, color, s * 0.09, true)
			draw_rect(Rect2(c + Vector2(-0.32, -0.12) * s, Vector2(0.64, 0.5) * s), color)
		"book":
			draw_rect(Rect2(c + Vector2(-0.4, -0.38) * s, Vector2(0.8, 0.76) * s), color, false, s * 0.08)
			draw_line(c + Vector2(0, -0.38) * s, c + Vector2(0, 0.38) * s, color, s * 0.08, true)
		"bottle":
			draw_rect(Rect2(c + Vector2(-0.25, -0.2) * s, Vector2(0.5, 0.62) * s), color, false, s * 0.08)
			draw_rect(Rect2(c + Vector2(-0.14, -0.42) * s, Vector2(0.28, 0.22) * s), color)
		"washer":
			draw_rect(Rect2(c + Vector2(-0.4, -0.44) * s, Vector2(0.8, 0.88) * s), color, false, s * 0.08)
			draw_arc(c + Vector2(0, 0.07) * s, s * 0.23, 0, TAU, 24, color, s * 0.07, true)
			draw_line(c + Vector2(-0.26, -0.27) * s, c + Vector2(-0.05, -0.27) * s, color, s * 0.07)
		"touch":
			draw_arc(c, s * 0.44, 0.0, TAU, 32, Color("#9c86c4"), 2.0, true)
			draw_circle(c, s * 0.29, Color("#5b4a6e"))
			draw_line(c + Vector2(0, 0.28) * s, c + Vector2(0, -0.14) * s, color, s * 0.15, true)
			draw_circle(c + Vector2(0.06, 0.2) * s, s * 0.15, color)
		"star":
			draw_colored_polygon(_star_points(c, s * 0.5, s * 0.21), color)
		"heart":
			draw_colored_polygon(_heart_points(c, s), color)
		"coin":
			draw_circle(c, s * 0.48, color)
			draw_arc(c, s * 0.31, 0.0, TAU, 28, color.darkened(0.28), maxf(1.2, s * 0.08), true)
		"check":
			draw_polyline(PackedVector2Array([c + Vector2(-0.32, 0.02) * s, c + Vector2(-0.08, 0.26) * s, c + Vector2(0.34, -0.24) * s]), color, stroke, true)
		"cross":
			draw_line(c + Vector2(-0.28, -0.28) * s, c + Vector2(0.28, 0.28) * s, color, stroke, true)
			draw_line(c + Vector2(0.28, -0.28) * s, c + Vector2(-0.28, 0.28) * s, color, stroke, true)
		"left", "right", "up", "down":
			_draw_arrow(c, s, stroke)
		"back":
			draw_polyline(PackedVector2Array([c + Vector2(0.12, -0.3) * s, c + Vector2(-0.16, 0.0) * s, c + Vector2(0.12, 0.3) * s]), color, stroke, true)
		"hint":
			draw_circle(c + Vector2(0.0, -0.1) * s, s * 0.3, color)
			draw_rect(Rect2(c + Vector2(-0.14, 0.18) * s, Vector2(0.28, 0.1) * s), color)
			draw_rect(Rect2(c + Vector2(-0.1, 0.32) * s, Vector2(0.2, 0.08) * s), color)
		"timer":
			draw_arc(c + Vector2(0.0, 0.06) * s, s * 0.38, 0.0, TAU, 28, color, maxf(1.4, s * 0.1), true)
			draw_line(c + Vector2(0.0, 0.06) * s, c + Vector2(0.0, -0.16) * s, color, maxf(1.4, s * 0.1), true)
			draw_line(c + Vector2(0.0, 0.06) * s, c + Vector2(0.14, 0.12) * s, color, maxf(1.4, s * 0.1), true)
			draw_rect(Rect2(c + Vector2(-0.1, -0.5) * s, Vector2(0.2, 0.1) * s), color)
		"hang":
			var line_width := maxf(1.4, s * 0.08)
			draw_line(c + Vector2(-0.48, -0.34) * s, c + Vector2(0.48, -0.34) * s, color, line_width, true)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.3, -0.3) * s, c + Vector2(0.3, -0.3) * s, c + Vector2(0.22, 0.36) * s, c + Vector2(-0.22, 0.36) * s]), color)
			draw_rect(Rect2(c + Vector2(-0.2, -0.42) * s, Vector2(0.08, 0.16) * s), color.darkened(0.3))
			draw_rect(Rect2(c + Vector2(0.12, -0.42) * s, Vector2(0.08, 0.16) * s), color.darkened(0.3))
		"flat":
			var leg_width := maxf(1.4, s * 0.08)
			draw_colored_polygon(PackedVector2Array([c + Vector2(-0.4, -0.02) * s, c + Vector2(0.4, -0.02) * s, c + Vector2(0.34, -0.2) * s, c + Vector2(-0.34, -0.2) * s]), color)
			draw_line(c + Vector2(-0.48, 0.04) * s, c + Vector2(0.48, 0.04) * s, color.darkened(0.3), leg_width, true)
			draw_line(c + Vector2(-0.36, 0.04) * s, c + Vector2(-0.44, 0.38) * s, color.darkened(0.3), leg_width, true)
			draw_line(c + Vector2(0.36, 0.04) * s, c + Vector2(0.44, 0.38) * s, color.darkened(0.3), leg_width, true)
		"sun":
			draw_circle(c, s * 0.2, color)
			for ray in range(8):
				var direction := Vector2.from_angle(TAU * ray / 8.0)
				draw_line(c + direction * s * 0.3, c + direction * s * 0.46, color, maxf(1.6, s * 0.08), true)
		"shade":
			draw_circle(c + Vector2(-0.16, 0.06) * s, s * 0.17, color)
			draw_circle(c + Vector2(0.04, -0.06) * s, s * 0.22, color)
			draw_circle(c + Vector2(0.24, 0.08) * s, s * 0.15, color)
			draw_rect(Rect2(c + Vector2(-0.32, 0.06) * s, Vector2(0.7, 0.17) * s), color)
		"gear":
			for tooth in range(8):
				var angle := TAU * tooth / 8.0
				draw_line(c + Vector2.from_angle(angle) * s * 0.3, c + Vector2.from_angle(angle) * s * 0.47, color, s * 0.16, true)
			draw_circle(c, s * 0.33, color)
			draw_circle(c, s * 0.13, Color("#fffaf0"))
		"dot":
			draw_circle(c, s * 0.5, color)
		"ring":
			draw_arc(c, s * 0.42, 0.0, TAU, 24, color, maxf(1.2, s * 0.14), true)

func _draw_arrow(c: Vector2, s: float, stroke: float) -> void:
	var forward: Vector2 = {"left": Vector2.LEFT, "right": Vector2.RIGHT, "up": Vector2.UP, "down": Vector2.DOWN}[kind]
	var side := Vector2(-forward.y, forward.x)
	var tip := c + forward * s * 0.4
	draw_line(c - forward * s * 0.4, tip - forward * s * 0.12, color, stroke, true)
	draw_colored_polygon(PackedVector2Array([tip, tip - forward * s * 0.34 + side * s * 0.26, tip - forward * s * 0.34 - side * s * 0.26]), color)

static func _star_points(c: Vector2, outer: float, inner: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	for index in range(10):
		var angle := -PI / 2.0 + index * PI / 5.0
		var radius := outer if index % 2 == 0 else inner
		points.append(c + Vector2(cos(angle), sin(angle)) * radius)
	return points

static func _heart_points(c: Vector2, s: float) -> PackedVector2Array:
	var points := PackedVector2Array()
	var scale := s / 34.0
	for index in range(36):
		var t := TAU * index / 36.0
		var x := 16.0 * pow(sin(t), 3)
		var y := -(13.0 * cos(t) - 5.0 * cos(2.0 * t) - 2.0 * cos(3.0 * t) - cos(4.0 * t))
		points.append(c + Vector2(x, y + 1.5) * scale)
	return points
