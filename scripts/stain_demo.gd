class_name LaundryStainDemo
extends "res://scripts/care_action_art.gd"

# Shows a stain recipe as a short silent film on the garment: each product
# lands on the stain, each move is acted out, and the stain fades the way it
# does in play. A new stain opens with it; the stain book replays it.

signal step_started(index: int)
signal finished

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

var workshop := false
var product_origin := Vector2.INF
var garment_texture: Texture2D
var stain_texture: Texture2D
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


static func _ease_out(value: float) -> float:
	var inverse := 1.0 - clampf(value, 0.0, 1.0)
	return 1.0 - inverse * inverse * inverse
