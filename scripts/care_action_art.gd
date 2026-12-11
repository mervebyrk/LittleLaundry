extends Control

# A recipe and its playable step use the same cloth, water and tools.
const Cloth = preload("res://scripts/fold_cloth.gd")
const PaperArt = preload("res://scripts/paper_laundry_art.gd")

const WATER := Color("#92c4d3")

var stain_color := Color("#7a4a22")

func _draw_action(action_id: String, center: Vector2, radius: float, garment: Rect2, progress: float, still := false) -> void:
	var t := 0.56 if still else progress
	var appear := sin(PI * progress) if still else _smooth(0.0, 0.15, t) * (1.0 - _smooth(0.85, 1.0, t))
	var work := clampf((t - 0.15) / 0.7, 0.0, 1.0)
	match action_id:
		"dab":
			var lift := 0.0 if still else absf(sin(work * PI * 3.0)) * radius * 0.82
			if lift < radius * 0.12 and work > 0.05 and work < 0.95:
				draw_arc(center, radius * 0.75, 0, TAU, 32, Color(stain_color, 0.25 * appear), 2, true)
			_draw_cloth(center + Vector2(0, -lift), radius, appear, work, work * 0.08)
		"rub":
			var turn := work * TAU * 2.0
			for bubble in range(10):
				var angle := float(bubble) * 2.399
				draw_circle(center + Vector2(cos(angle), sin(angle)) * radius * (0.3 + fmod(bubble * 0.29, 0.6)), (2.0 + bubble % 4) * work, Color(1, 1, 1, 0.85 * appear))
			_draw_cloth(center + Vector2(cos(turn), sin(turn) * 0.6) * radius * 0.45, radius, appear, work, sin(turn) * 0.15)
		"soak":
			var rise := _smooth(0.1, 0.4, t) * (1.0 - _smooth(0.82, 1.0, t))
			_draw_bowl(center, radius, rise, t, appear)
			_draw_cold(center + Vector2(radius * 1.9, -radius * 1.3), appear)
		"rinse", "hot_water":
			var flow := _smooth(0.1, 0.25, t) * (1.0 - _smooth(0.8, 0.92, t))
			var width := maxf(8.0, radius * 0.4)
			var from_y := maxf(garment.position.y, center.y - radius * 2.05)
			var stream := Rect2(center.x - width * 0.5 + sin(t * TAU * 4.0) * 1.5, from_y, width, maxf(1.0, center.y - from_y + 6.0))
			var water := WATER if action_id == "rinse" else Color("#efad89")
			var style := StyleBoxFlat.new()
			style.bg_color = Color(water, 0.55 * flow)
			style.set_corner_radius_all(int(width * 0.5))
			draw_style_box(style, stream)
			for drop in range(6):
				var phase := fmod(t * 2.5 + drop / 6.0, 1.0)
				var start := center + Vector2((drop - 2.5) * radius * 0.22, 0)
				_draw_drop(start + Vector2(0, phase * (garment.end.y - center.y)), 3.0, Color(water, flow * (1.0 - phase)))
			if action_id == "rinse":
				_draw_cold(center + Vector2(radius * 1.5, -radius * 1.5), appear)
		"soften", "sprinkle":
			_draw_timer(center + Vector2(radius * 1.5, -radius * 1.3), radius, work, appear)
			if action_id == "sprinkle":
				for grain in range(13):
					var angle := grain * 2.399
					var distance := (0.18 + fmod(grain * 0.19, 0.67)) * radius
					var at := center + Vector2.from_angle(angle) * distance
					at.y -= (1.0 - smoothstep(0.07, 0.58 + grain * 0.013, work)) * radius
					draw_circle(at + Vector2(0, 1), 2.15, Color(Color("#8c715e"), appear * 0.56), true, -1, true)
					draw_circle(at, 1.6 + grain % 2 * 0.5, Color(Color("#fff1d8"), appear), true, -1, true)
			else:
				var damp := radius * (0.35 + 0.32 * work)
				draw_arc(center, damp, 0, TAU, 36, Color(Color("#97b5b4"), appear * 0.45), 2.0, true)
				for glint in range(4):
					var angle := float(glint) * 1.7 + t * 2.0
					_draw_sparkle(center + Vector2(cos(angle), sin(angle)) * radius * 0.55, 4.0 + 2.0 * sin(t * TAU * 2.0 + glint), Color(1, 1, 1, 0.9 * appear))
		"sun":
			var sun := Vector2(garment.position.x + garment.size.x * 0.12, garment.position.y + garment.size.y * 0.1)
			var sun_radius := maxf(10.0, radius * 0.55)
			for ray in range(8):
				var angle := TAU * ray / 8.0 + t * 1.5
				var direction := Vector2.from_angle(angle)
				draw_line(sun + direction * sun_radius * 1.3, sun + direction * sun_radius * 1.9, Color(0.96, 0.72, 0.2, appear), 3, true)
			draw_circle(sun, sun_radius, Color(0.98, 0.8, 0.3, appear))
			_draw_timer(center + Vector2(radius * 1.5, -radius * 1.3), radius, work, appear)
		"brush":
			var sweep := sin(work * TAU * 1.5)
			var head := center + Vector2(sweep * radius * 0.8, -radius * 0.15)
			for crumb in range(8):
				var phase := fmod(t * 2.0 + crumb / 8.0, 1.0)
				var side := 1.0 if crumb % 2 == 0 else -1.0
				var fly := center + Vector2(side * phase * radius * 1.6, -radius * 0.4 + phase * phase * radius * 1.8 - phase * radius * 0.9)
				draw_circle(fly, 2.2, Color(stain_color, appear * (1.0 - phase)))
			_draw_brush(head, radius, sweep * 0.25, appear)
		"paste":
			if work < 0.35:
				for drop in range(3):
					var phase := fmod(work / 0.35 * 1.5 + drop / 3.0, 1.0)
					_draw_drop(center + Vector2((drop - 1) * radius * 0.3, -radius * 1.8 + phase * radius * 1.6), 3.2, Color(WATER, appear))
			var mix := _smooth(0.35, 0.9, work)
			draw_circle(center, radius * lerpf(0.35, 0.8, mix), Color(0.93, 0.95, 0.98, 0.75 * mix * appear))
			if work >= 0.35:
				var turn := (work - 0.35) * TAU * 3.0
				_draw_fingertip(center + Vector2(cos(turn), sin(turn) * 0.6) * radius * 0.4, radius, appear)
		"squeeze":
			var lemon := center + Vector2(0, -radius * 1.5)
			var squeeze := 1.0 - 0.18 * absf(sin(work * PI * 3.0))
			var lemon_radius := maxf(10.0, radius * 0.5)
			draw_set_transform(lemon, 0.0, Vector2(1.0, squeeze))
			var fruit := Vector2.ONE * lemon_radius * 3.3
			var lemon_art := PaperArt.PRODUCTS["lemon"]
			draw_texture_rect(lemon_art, Cloth.fit_rect(lemon_art.get_size(), Rect2(-fruit * 0.5, fruit)), false, Color(1, 1, 1, appear))
			draw_set_transform(Vector2.ZERO)
			for drop in range(4):
				var phase := fmod(work * 2.0 + drop / 4.0, 1.0)
				_draw_drop(lemon.lerp(center, phase) + Vector2((drop - 1.5) * 3.0, lemon_radius * 0.8 * (1.0 - phase)), 3.0, Color(0.94, 0.8, 0.25, appear * 0.9))
		_:
			_draw_timer(center + Vector2(radius * 1.5, -radius * 1.3), radius, work, appear)

func _draw_cloth(at: Vector2, radius: float, alpha: float, work: float, angle: float) -> void:
	var extent := Vector2(maxf(37.0, radius * 2.1), maxf(28.0, radius * 1.42))
	var frame := Cloth.fit_rect(PaperArt.TOWEL.get_size(), Rect2(-extent * 0.5, extent))
	draw_set_transform(at + Vector2(1, 4), angle)
	draw_texture_rect(PaperArt.TOWEL, frame, false, Color(0.29, 0.20, 0.16, alpha * 0.22))
	draw_set_transform(at, angle)
	draw_texture_rect(PaperArt.TOWEL, frame, false, Color(1, 1, 1, alpha))
	# A light transfer mark follows the pad, so it reads as lifting the stain.
	if work > 0.1:
		draw_circle(Vector2(2, 3), frame.size.y * 0.19 * work, Color(stain_color, alpha * 0.32), true, -1, true)
	draw_set_transform(Vector2.ZERO)

func _draw_fingertip(at: Vector2, radius: float, alpha: float) -> void:
	var tip := maxf(9.0, radius * 0.38)
	draw_circle(at + Vector2(2, 3), tip, Color(0.29, 0.24, 0.36, 0.14 * alpha))
	draw_circle(at, tip, Color(0.96, 0.8, 0.68, alpha))
	draw_arc(at, tip, 0, TAU, 24, Color(0.78, 0.56, 0.45, alpha), 1.5, true)
	draw_circle(at + Vector2(0, -tip * 0.35), tip * 0.45, Color(1.0, 0.92, 0.88, alpha * 0.8))

func _draw_brush(at: Vector2, radius: float, angle: float, alpha: float) -> void:
	var width := maxf(36.0, radius * 1.85)
	draw_set_transform(at, angle)
	draw_texture_rect(PaperArt.BRUSH, PaperArt.brush_rect(Vector2.ZERO, width), false, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)

# A bowl of cold water held under the stain; the water rises over it and settles.
func _draw_bowl(center: Vector2, radius: float, rise: float, t: float, alpha: float) -> void:
	var half := radius * 1.9
	var rim := center.y - radius * 1.1
	var depth := radius * 2.2
	var water_top := lerpf(rim + depth * 0.9, rim + radius * 0.15, rise)
	var outline := PackedVector2Array()
	var across := 24
	for index in range(across + 1):
		var angle := PI * index / across
		outline.append(Vector2(center.x + cos(angle) * half, rim + sin(angle) * depth))
	# Both water edges meet the bowl at the current fill line.
	var base_angle := asin(clampf((water_top - rim) / depth, 0.0, 1.0))
	var reach := cos(base_angle) * half
	var water := PackedVector2Array()
	for index in range(across + 1):
		var weight := float(index) / across
		var x := center.x + lerpf(-reach, reach, weight)
		var floor := rim + sqrt(maxf(0.0, 1.0 - pow((x - center.x) / half, 2.0))) * depth
		var ripple := sin(x * 0.12 + t * TAU * 2.0) * 2.5 * sin(PI * weight)
		water.append(Vector2(x, minf(water_top + ripple, lerpf(water_top, floor, 0.6))))
	for index in range(1, across):
		var angle := lerpf(base_angle, PI - base_angle, float(index) / across)
		water.append(Vector2(center.x + cos(angle) * half, rim + sin(angle) * depth))
	draw_colored_polygon(water, Color(WATER, 0.67 * alpha))
	draw_polyline(outline, Color(0.47, 0.37, 0.54, alpha), 3.0, true)
	var rim_left := Vector2(center.x - half - 4, rim)
	var rim_right := Vector2(center.x + half + 4, rim)
	draw_line(rim_left, rim_right, Color(0.47, 0.37, 0.54, alpha), 4.0, true)
	draw_line(rim_left + Vector2(0, -1), rim_right + Vector2(0, -1), Color(0.88, 0.81, 0.85, alpha), 1.1, true)
	for bubble in range(5):
		var phase := fmod(t * 1.5 + bubble / 5.0, 1.0)
		var x := center.x - half * 0.6 + half * 0.3 * bubble
		draw_arc(Vector2(x, lerpf(rim + depth * 0.8, water_top, phase)), 3.0, 0, TAU, 12, Color(1, 1, 1, 0.7 * (1.0 - phase) * alpha), 1.2, true)

# A small snowflake: this water is cold.
func _draw_cold(at: Vector2, alpha: float) -> void:
	var arm := 8.0
	for spoke in range(3):
		var direction := Vector2.from_angle(PI * spoke / 3.0)
		draw_line(at - direction * arm, at + direction * arm, Color(0.35, 0.6, 0.8, alpha), 2, true)
	draw_circle(at, 2.0, Color(0.35, 0.6, 0.8, alpha))

func _draw_timer(at: Vector2, radius: float, work: float, alpha: float) -> void:
	var face := maxf(12.0, radius * 0.5)
	draw_circle(at, face + 3, Color(0.29, 0.24, 0.36, 0.12 * alpha))
	draw_circle(at, face, Color(1, 1, 1, alpha))
	draw_arc(at, face - 2, -PI * 0.5, -PI * 0.5 + TAU * work, 32, Color(0.61, 0.53, 0.77, alpha), 4, true)
	var hand := Vector2.from_angle(-PI * 0.5 + TAU * work * 3.0) * face * 0.6
	draw_line(at, at + hand, Color(0.36, 0.29, 0.43, alpha), 2, true)
	draw_circle(at, 2.0, Color(0.36, 0.29, 0.43, alpha))

func _draw_drop(at: Vector2, radius: float, color: Color) -> void:
	draw_circle(at, radius, color)
	draw_colored_polygon(PackedVector2Array([at + Vector2(-radius * 0.8, -radius * 0.5), at + Vector2(radius * 0.8, -radius * 0.5), at + Vector2(0, -radius * 2.2)]), color)

func _draw_sparkle(at: Vector2, extent: float, color: Color) -> void:
	if extent <= 0.0 or color.a <= 0.01:
		return
	var thin := extent * 0.28
	draw_colored_polygon(PackedVector2Array([at + Vector2(0, -extent), at + Vector2(thin, -thin), at + Vector2(extent, 0), at + Vector2(thin, thin), at + Vector2(0, extent), at + Vector2(-thin, thin), at + Vector2(-extent, 0), at + Vector2(-thin, -thin)]), color)

static func _smooth(from: float, to: float, value: float) -> float:
	return smoothstep(from, to, value)
