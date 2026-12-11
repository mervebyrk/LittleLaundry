class_name LaundryStainDemo
extends Control

# Shows a stain recipe as a short silent film on the garment: each product
# lands on the stain, each move is acted out, and the stain fades the way it
# does in play. A new stain opens with it; the stain book replays it.

signal step_started(index: int)
signal finished

const Cloth = preload("res://scripts/fold_cloth.gd")
const PaperArt = preload("res://scripts/paper_laundry_art.gd")
const SurfaceArt = preload("res://scripts/side_job_surface_art.gd")

const STEP_SECONDS := 2.6
const END_SECONDS := 1.6
const WAITS: Array[String] = ["soften", "sprinkle", "sun"]
const COLD_WATER: Array[String] = ["soak", "rinse"]
const STAIN_COLORS := {
	"coffee": Color("#7a4a22"),
	"wine": Color("#8c2448"),
	"grass": Color("#5f8f3e"),
	"oil": Color("#8a7440"),
	"ink": Color("#2f4fa8"),
	"mud": Color("#7b5a3c"),
	"sweat": Color("#d9b64a"),
	"rust": Color("#b0602a"),
}
const WATER := Color(0.55, 0.76, 0.87)
const CLOTH_EDGE := Color(0.77, 0.68, 0.81)

var workshop := false
var product_origin := Vector2.INF
var garment_texture: Texture2D
var stain_texture: Texture2D
var stain_color := Color("#7a4a22")
# One entry per step: {"kind": "product" or "action", "id": product or action
# id, "texture": product art, "color": product color, "opacity": how much of
# the stain is left once the step is done}.
var steps: Array[Dictionary] = []
var playing := false
var _time := 0.0
var _step := -1
var _cleaned := false

func _ready() -> void:
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	set_process(playing)

func play() -> void:
	_time = 0.0
	_step = -1
	_cleaned = false
	playing = true
	set_process(true)
	_advance(0.0)

func stop() -> void:
	playing = false
	set_process(false)

# Jumps to a moment of the film (captures and tests use a fixed frame).
func seek(seconds: float) -> void:
	_time = 0.0
	_step = -1
	_cleaned = false
	playing = true
	_advance(seconds)
	stop()

func duration() -> float:
	return steps.size() * STEP_SECONDS + END_SECONDS

func current_step() -> int:
	return _step

func _process(delta: float) -> void:
	_advance(delta)

func _advance(delta: float) -> void:
	if not playing:
		return
	_time = minf(_time + delta, duration())
	var index := mini(floori(_time / STEP_SECONDS), steps.size())
	while _step < index:
		_step += 1
		if _step < steps.size():
			step_started.emit(_step)
	# The clean garment is the end of the recipe; the sparkles play on after it.
	if index >= steps.size() and not _cleaned:
		_cleaned = true
		finished.emit()
	if _time >= duration():
		stop()
	queue_redraw()

func _draw() -> void:
	if garment_texture == null or steps.is_empty():
		return
	var inset := 7.0 if workshop else 10.0
	var area := Rect2(Vector2.ZERO, size).grow(-inset)
	if workshop:
		SurfaceArt.draw_worktop(self, Rect2(Vector2.ZERO, size).grow(-4))
	else:
		var grain := PaperArt.TABLE.get_size()
		var wood := Rect2(0.0, grain.y * 0.29, grain.x, grain.y * 0.38)
		draw_texture_rect_region(PaperArt.TABLE, Rect2(Vector2.ZERO, size), wood, Color(1.0, 0.96, 0.94))
	var garment := Cloth.fit_rect(garment_texture.get_size(), area)
	draw_texture_rect(garment_texture, Rect2(garment.position + Vector2(2, 4), garment.size), false, Color(0.28, 0.13, 0.08, 0.25))
	draw_texture_rect(garment_texture, garment, false)
	var spot := PaperArt.stain_rect(garment, garment_texture, stain_texture)
	var center := spot.get_center()
	var radius := spot.size.x * 0.5
	var index := clampi(floori(_time / STEP_SECONDS), 0, steps.size())
	var t := clampf(_time / STEP_SECONDS - index, 0.0, 1.0)
	if index >= steps.size():
		_draw_stain(spot, 0.0)
		_draw_done(center, radius, clampf((_time - steps.size() * STEP_SECONDS) / END_SECONDS, 0.0, 1.0))
		return
	var step: Dictionary = steps[index]
	var before := 1.0 if index == 0 else float(steps[index - 1].opacity)
	var fade := _smooth(0.35, 0.95, t)
	# A product sits on the stain until the move after it has done its work.
	var coat := {}
	if step.kind == "product":
		coat = {"color": step.color, "amount": _smooth(0.4, 0.8, t)}
	elif index > 0 and steps[index - 1].kind == "product":
		var lasting: float = 1.0 if step.id in WAITS or step.id == "paste" else 1.0 - fade
		coat = {"color": steps[index - 1].color, "amount": lasting}
		if step.id == "sprinkle":
			coat.color = (steps[index - 1].color as Color).lerp(stain_color, t * 0.45)
	if step.id == "sun":
		var warmth := sin(PI * t)
		for ring in range(4):
			draw_circle(center, radius * (1.2 + ring * 0.55), Color(1.0, 0.86, 0.45, 0.07 * warmth))
	_draw_stain(spot, lerpf(before, float(step.opacity), fade))
	if workshop and t < 0.12:
		_draw_workshop_target(center, radius, 1.0 - smoothstep(0, 0.12, t))
	if not coat.is_empty():
		_draw_coat(center, radius, coat.color, coat.amount, step.kind == "product" and step.id in PaperArt.POWDERS)
	if step.kind == "product":
		if not workshop or t > 0.0:
			_draw_product(step, center, radius, garment, t)
	else:
		_draw_action(str(step.id), center, radius, garment, t)

func _draw_workshop_target(center: Vector2, radius: float, opacity: float) -> void:
	var ink := Color("#8f5d82", opacity * 0.82)
	for mark in range(4):
		var angle := TAU * mark / 4.0
		draw_arc(center, radius * 0.88, angle + 0.26, angle + 1.04, 12, ink, 1.3, true)

func _draw_stain(spot: Rect2, opacity: float) -> void:
	if stain_texture == null or opacity <= 0.01:
		return
	draw_texture_rect(stain_texture, Cloth.fit_rect(stain_texture.get_size(), spot), false, Color(1, 1, 1, opacity))

func _draw_coat(center: Vector2, radius: float, color: Color, amount: float, powder: bool) -> void:
	if amount <= 0.01:
		return
	var alpha := (0.5 if powder else 0.34) * amount
	draw_circle(center, radius * lerpf(0.25, 0.95, amount), Color(color.darkened(0.12 if powder else 0.0), alpha))
	if powder:
		# White powders vanish on a white shirt, so their grains are drawn darker.
		for grain in range(18):
			var angle := float(grain) * 2.399
			var distance := radius * (0.15 + fmod(grain * 0.37, 0.75)) * amount
			draw_circle(center + Vector2(cos(angle), sin(angle)) * distance, 1.8, Color(color.darkened(0.45), 0.85 * amount))

func _draw_product(step: Dictionary, center: Vector2, radius: float, garment: Rect2, t: float) -> void:
	var texture: Texture2D = step.get("texture")
	var color: Color = step.color
	var product_id: String = step.id
	var extent := clampf(garment.size.y * 0.3, 34.0, 76.0)
	var hover := center + Vector2(radius * 0.8, -radius * 1.1 - extent * 0.35)
	var enter := Vector2(size.x + extent, hover.y - extent * 0.4)
	if workshop and product_origin.is_finite():
		enter = product_origin
	var at := hover
	var tilt := 0.0
	var alpha := 1.0
	if t < 0.28:
		var travel := _ease_out(t / 0.28)
		at = enter.lerp(hover, travel)
		if workshop:
			at.y -= sin(PI * travel) * minf(11, radius * 0.6)
	elif t > 0.82:
		var leave := (t - 0.82) / 0.18
		at = hover.lerp(enter, leave * leave)
		alpha = 1.0 - leave
	if product_id == "gall_soap":
		# A soap bar is rubbed on the stain instead of poured.
		var rub := _smooth(0.28, 0.4, t) * (1.0 - _smooth(0.74, 0.82, t))
		at = at.lerp(center + Vector2(sin(t * TAU * 3.0) * radius * 0.5, -extent * 0.15), rub)
		for bubble in range(7):
			var angle := float(bubble) * 2.1 + t * 3.0
			draw_circle(center + Vector2(cos(angle), sin(angle)) * radius * 0.7, 2.5 + bubble % 3, Color(1, 1, 1, 0.8 * rub))
	else:
		tilt = -0.6 * _smooth(0.28, 0.4, t) * (1.0 - _smooth(0.74, 0.82, t))
		var pour := _smooth(0.36, 0.42, t) * (1.0 - _smooth(0.8, 0.86, t))
		if pour > 0.0:
			var spout := at + Vector2(-extent * 0.42, extent * 0.1)
			var powder := product_id in PaperArt.POWDERS
			var count := 14 if powder else 6
			for particle in range(count):
				var phase := fmod((t - 0.36) * (3.2 if powder else 2.2) + float(particle) / count, 1.0)
				var landing := center + Vector2(fmod(particle * 0.61, 1.0) - 0.5, fmod(particle * 0.37, 1.0) - 0.5) * radius * (1.2 if powder else 0.7)
				var falling := spout.lerp(landing, phase)
				if powder:
					draw_circle(falling, 2.0, Color(color.darkened(0.45), pour))
				else:
					_draw_drop(falling, 3.2 + phase * 1.4, Color((Color("#f0cf4a") if product_id == "lemon" else color.darkened(0.1)), pour * 0.95))
	if texture != null:
		if workshop:
			draw_set_transform(Vector2(at.x, maxf(at.y + extent * 0.32, center.y)), 0.0, Vector2(1.0, 0.20))
			draw_circle(Vector2.ZERO, extent * 0.28, Color(0.33, 0.20, 0.14, 0.20 * alpha), true, -1, true)
		draw_set_transform(at, tilt)
		var fitted := Cloth.fit_rect(texture.get_size(), Rect2(-Vector2.ONE * extent * 0.5, Vector2.ONE * extent))
		draw_texture_rect(texture, fitted, false, Color(1, 1, 1, alpha))
		draw_set_transform(Vector2.ZERO)

func _draw_action(action_id: String, center: Vector2, radius: float, garment: Rect2, t: float) -> void:
	var appear := _smooth(0.0, 0.15, t) * (1.0 - _smooth(0.85, 1.0, t))
	var work := clampf((t - 0.15) / 0.7, 0.0, 1.0)
	match action_id:
		"dab":
			var lift := absf(sin(work * PI * 3.0)) * radius * 0.9
			if lift < radius * 0.12 and work > 0.05 and work < 0.95:
				draw_arc(center, radius * 0.75, 0, TAU, 32, Color(stain_color, 0.25 * appear), 2, true)
			_draw_cloth(center + Vector2(0, -radius * 0.2 - lift), radius, appear, work)
		"rub":
			var turn := work * TAU * 2.0
			for bubble in range(10):
				var angle := float(bubble) * 2.399
				draw_circle(center + Vector2(cos(angle), sin(angle)) * radius * (0.3 + fmod(bubble * 0.29, 0.6)), (2.0 + bubble % 4) * work, Color(1, 1, 1, 0.85 * appear))
			_draw_fingertip(center + Vector2(cos(turn), sin(turn) * 0.6) * radius * 0.5, radius, appear)
		"soak":
			var rise := _smooth(0.1, 0.4, t) * (1.0 - _smooth(0.82, 1.0, t))
			_draw_bowl(center, radius, rise, t, appear)
			_draw_cold(center + Vector2(radius * 1.9, -radius * 1.3), appear)
		"rinse":
			var flow := _smooth(0.1, 0.25, t) * (1.0 - _smooth(0.8, 0.92, t))
			var width := maxf(8.0, radius * 0.4)
			var stream := Rect2(center.x - width * 0.5 + sin(t * TAU * 4.0) * 1.5, 0, width, center.y)
			var style := StyleBoxFlat.new()
			style.bg_color = Color(WATER, 0.55 * flow)
			style.set_corner_radius_all(int(width * 0.5))
			draw_style_box(style, stream)
			for drop in range(6):
				var phase := fmod(t * 2.5 + drop / 6.0, 1.0)
				var start := center + Vector2((drop - 2.5) * radius * 0.22, 0)
				_draw_drop(start + Vector2(0, phase * (garment.end.y - center.y)), 3.0, Color(WATER, flow * (1.0 - phase)))
			_draw_cold(center + Vector2(radius * 1.5, -radius * 1.5), appear)
		"soften", "sprinkle":
			_draw_timer(center + Vector2(radius * 1.5, -radius * 1.3), radius, work, appear)
			if action_id == "soften":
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
			draw_circle(Vector2.ZERO, lemon_radius, Color(0.94, 0.8, 0.25, appear))
			draw_circle(Vector2.ZERO, lemon_radius * 0.75, Color(1.0, 0.94, 0.62, appear))
			for segment in range(6):
				draw_line(Vector2.ZERO, Vector2.from_angle(TAU * segment / 6.0) * lemon_radius * 0.7, Color(0.94, 0.8, 0.25, appear), 1.5, true)
			draw_set_transform(Vector2.ZERO)
			for drop in range(4):
				var phase := fmod(work * 2.0 + drop / 4.0, 1.0)
				_draw_drop(lemon.lerp(center, phase) + Vector2((drop - 1.5) * 3.0, lemon_radius * 0.8 * (1.0 - phase)), 3.0, Color(0.94, 0.8, 0.25, appear * 0.9))
		_:
			_draw_timer(center + Vector2(radius * 1.5, -radius * 1.3), radius, work, appear)

func _draw_done(center: Vector2, radius: float, t: float) -> void:
	var glow := sin(PI * minf(1.0, t * 1.4))
	for sparkle in range(5):
		var angle := TAU * sparkle / 5.0 - PI * 0.5
		var place := center + Vector2.from_angle(angle) * radius * (0.9 + 0.2 * sin(t * TAU + sparkle))
		_draw_sparkle(place, 6.0 + 4.0 * glow, Color(0.93, 0.7, 0.18, glow))
	var badge := center + Vector2(radius * 1.25, -radius * 1.2)
	var badge_radius := maxf(11.0, radius * 0.45)
	var appear := _smooth(0.0, 0.25, t)
	draw_circle(badge, badge_radius * appear, Color("#5f9678"))
	if appear > 0.9:
		var s := badge_radius
		draw_polyline(PackedVector2Array([badge + Vector2(-0.45, 0.02) * s, badge + Vector2(-0.12, 0.35) * s, badge + Vector2(0.48, -0.32) * s]), Color.WHITE, maxf(2.0, s * 0.22), true)

func _draw_cloth(at: Vector2, radius: float, alpha: float, work: float) -> void:
	var extent := Vector2(maxf(38.0, radius * 1.4), maxf(28.0, radius * 1.0))
	var cloth := StyleBoxFlat.new()
	cloth.bg_color = Color(1.0, 0.98, 0.93, alpha)
	cloth.border_color = Color(CLOTH_EDGE, alpha)
	cloth.set_border_width_all(2)
	cloth.set_corner_radius_all(7)
	cloth.shadow_color = Color(0.29, 0.24, 0.36, alpha * 0.18)
	cloth.shadow_size = 4
	var box := Rect2(at - extent * 0.5, extent)
	draw_style_box(cloth, box)
	for line in range(3):
		var y := box.position.y + extent.y * (0.3 + line * 0.2)
		draw_line(Vector2(box.position.x + 7, y), Vector2(box.end.x - 7, y), Color(CLOTH_EDGE, alpha * 0.5), 1, true)
	# The cloth picks up the stain as it is pressed.
	if work > 0.1:
		draw_circle(Vector2(at.x, box.end.y - extent.y * 0.25), extent.y * 0.22 * work, Color(stain_color, 0.45 * alpha))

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
	var water := PackedVector2Array()
	var across := 20
	for index in range(across + 1):
		var x := center.x - half + 2.0 * half * index / across
		water.append(Vector2(x, water_top + sin(x * 0.12 + t * TAU * 2.0) * 2.5))
	for index in range(across + 1):
		var angle := PI * index / across
		var point := Vector2(center.x + cos(angle) * half, rim + sin(angle) * depth)
		outline.append(point)
		if point.y > water_top:
			water.append(point)
	if water.size() > across + 3:
		draw_colored_polygon(water, Color(WATER, 0.5 * alpha))
	draw_polyline(outline, Color(0.6, 0.53, 0.7, alpha), 3.0, true)
	draw_line(Vector2(center.x - half - 4, rim), Vector2(center.x + half + 4, rim), Color(0.6, 0.53, 0.7, alpha), 3.0, true)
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

static func _ease_out(value: float) -> float:
	var inverse := 1.0 - clampf(value, 0.0, 1.0)
	return 1.0 - inverse * inverse * inverse
