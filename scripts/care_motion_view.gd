extends Control

const Design = preload("res://scripts/design_tokens.gd")
const Cloth = preload("res://scripts/fold_cloth.gd")

var kind := "rub"
var texture: Texture2D
var tool_texture: Texture2D
var tool_start := Vector2.ZERO
var has_tool_start := false
var contact := Vector2.ZERO
var has_contact := false
var source := Rect2()
var destination := Rect2()
var action_id := ""
var reduced_motion := false
var progress := 0.0:
	set(value):
		progress = value
		queue_redraw()

func _draw() -> void:
	var center := contact if has_contact else source.get_center() + Vector2(source.size.x * 0.06, source.size.y * 0.07)
	var fade := sin(PI * progress)
	match kind:
		"rub", "dab", "care":
			_draw_care(center, fade)
		"apply":
			_draw_application(center, fade)
		"sort", "hang", "flat":
			_draw_arrange()
		"flip":
			var extent := source.size
			var turn := (1.0 if progress < 0.5 else -1.0) if reduced_motion else cos(PI * progress)
			draw_set_transform(source.get_center(), 0.0, Vector2(turn, 1.0))
			draw_texture_rect(texture, Rect2(-extent * 0.5, extent), false, Color.WHITE.darkened(sin(PI * progress) * 0.2))
			draw_set_transform(Vector2.ZERO)
		"reject":
			draw_arc(center, 30, 0, TAU, 32, Color(0.78, 0.37, 0.32, fade * 0.6), 2, true)
		"prepare":
			_draw_preparation(fade)

func _draw_application(center: Vector2, fade: float) -> void:
	var distance := minf(64.0, source.size.y * 0.27)
	if tool_texture != null:
		var target := center + Vector2(13.0, -distance)
		var lift := smoothstep(0.0, 0.52, progress)
		var at := target
		if has_tool_start and not reduced_motion:
			at = tool_start.lerp(target, lift)
			at.x += sin(lift * PI) * 14.0
		var extent := minf(100.0, maxf(50.0, source.size.x * 0.30))
		var fitted := Cloth.fit_rect(tool_texture.get_size(), Rect2(-extent * 0.5, -extent * 0.5, extent, extent))
		var tilt := 0.0 if reduced_motion else smoothstep(0.20, 0.60, progress) * 0.64
		draw_set_transform(at, -tilt)
		draw_texture_rect(tool_texture, fitted, false, Color(1, 1, 1, fade))
		draw_set_transform(Vector2.ZERO)
	var fall := smoothstep(0.42, 0.86, progress)
	if fall > 0.0:
		var drop := center if reduced_motion else center + Vector2(4, -distance * 0.63).lerp(Vector2.ZERO, fall)
		draw_circle(drop, 4.0, Color(0.51, 0.72, 0.73, fade), true, -1.0, true)

func _draw_preparation(fade: float) -> void:
	var ink := Color(Design.INK, fade)
	var paper := Color(Design.PAPER, fade)
	var chest := source.position + source.size * Vector2(0.5, 0.40)
	match action_id:
		"pockets":
			var pocket := source.position + source.size * Vector2(0.63, 0.40)
			var lift := 0.0 if reduced_motion else sin(PI * progress) * 22.0
			draw_rect(Rect2(pocket - Vector2(8, 6 + lift), Vector2(16, 12)), paper)
		"fasten":
			for index in range(3):
				var button := chest + Vector2(0, float(index) * 13.0)
				if progress >= float(index) / 4.0:
					draw_circle(button, 4.0, paper, true, -1.0, true)
					draw_arc(button, 4.0, 0, TAU, 16, ink, 1.0, true)
		"zip":
			var travel := 0.5 if reduced_motion else 1.0 - progress
			draw_line(chest, chest + Vector2(0, 28), ink, 2.0, true)
			draw_rect(Rect2(chest + Vector2(-3, travel * 28), Vector2(6, 8)), paper)
		"label":
			var tag := source.position + source.size * Vector2(0.5, 0.18)
			draw_rect(Rect2(tag - Vector2(10, 0), Vector2(20, 13)), paper)
			draw_line(tag + Vector2(-5, 5), tag + Vector2(5, 5), ink, 1.0, true)

func _draw_care(center: Vector2, fade: float) -> void:
	var radius := minf(24, source.size.x * 0.12)
	var tool := center
	if not reduced_motion and action_id == "brush":
		tool.x += sin(progress * TAU * 2) * radius
	elif not reduced_motion and kind == "rub":
		tool += Vector2(cos(progress * TAU * 2), sin(progress * TAU * 2) * 0.55) * radius
	elif not reduced_motion and kind == "dab":
		tool.y -= absf(sin(progress * PI * 3)) * 15
	elif not reduced_motion:
		tool.x += sin(progress * TAU * 2) * radius
	for index in range(6 if not reduced_motion and kind in ["dab", "rub"] and action_id != "brush" else 0):
		var angle := float(index) * 2.399
		var distance := 8.0 + fmod(index * 13.0, 34.0)
		var bubble := center + Vector2(cos(angle), sin(angle)) * distance
		draw_circle(bubble, (3.0 + index % 4) * fade, Color(1, 1, 1, fade * 0.8))
	if action_id in ["rinse", "soak", "hot_water"]:
		for index in range(3):
			var y := center.y - 20 + index * 17 + sin(progress * TAU) * 8
			draw_arc(Vector2(center.x, y), 28, 0.2, PI - 0.2, 20, Color(0.55, 0.76, 0.87, fade), 4, true)
		return
	if action_id in ["soften", "sun", "sprinkle", "squeeze", "paste"]:
		draw_arc(center, 24, -PI * 0.5, -PI * 0.5 + TAU * progress, 40, Color(Design.GREEN_DARK, fade), 3, true)
		return
	if action_id == "brush":
		# Bristle tips touch the cloth below the wooden back; the handle is above.
		draw_set_transform(tool)
		for tooth in range(8):
			var x := -21.0 + tooth * 6.0
			draw_line(Vector2(x, -9), Vector2(x, 5), Color(0.92, 0.82, 0.57, fade), 4, true)
		var back := StyleBoxFlat.new()
		back.bg_color = Color(Design.WOOD, fade)
		back.border_color = Color(Design.INK, fade)
		back.set_border_width_all(2)
		back.set_corner_radius_all(5)
		draw_style_box(back, Rect2(-28, -22, 56, 15))
		draw_line(Vector2(20, -17), Vector2(48, -36), Color(Design.GREEN_DARK, fade), 9, true)
		draw_set_transform(Vector2.ZERO)
		return
	var cloth := StyleBoxFlat.new()
	cloth.bg_color = Color(1.0, 0.98, 0.93, fade)
	cloth.border_color = Color(Design.WOOD, fade)
	cloth.set_border_width_all(2)
	cloth.set_corner_radius_all(7)
	cloth.shadow_color = Color(0.29, 0.24, 0.36, fade * 0.16)
	cloth.shadow_size = 4
	draw_set_transform(tool, 0.0 if reduced_motion else sin(progress * TAU * 2) * 0.12)
	draw_style_box(cloth, Rect2(-22, -16, 44, 32))
	for line in range(3):
		draw_line(Vector2(-15, -8 + line * 8), Vector2(15, -8 + line * 8), Color(0.77, 0.68, 0.81, fade * 0.5), 1, true)
	draw_set_transform(Vector2.ZERO)

func _draw_arrange() -> void:
	if texture == null:
		return
	var target := destination if kind == "flat" else Cloth.fit_rect(texture.get_size(), destination)
	var at := source.get_center().lerp(target.get_center(), progress)
	if not reduced_motion:
		at.y -= sin(PI * progress) * 24
	var extent := source.size.lerp(target.size, progress)
	if kind == "hang":
		draw_line(destination.position, destination.position + Vector2(destination.size.x, 0), Color("#9c86c4"), 3, true)
	elif kind == "flat":
		draw_rect(destination.grow(6), Color(0.84, 0.68, 0.51, progress * 0.45))
	draw_set_transform(at, 0.0 if reduced_motion else sin(PI * progress) * (-0.1 if kind == "sort" else 0.04))
	var alpha := 1.0 - maxf(0, progress - 0.8) * 3 if kind == "sort" else 1.0
	draw_texture_rect(texture, Rect2(-extent * 0.5, extent), false, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)
	if progress > 0.65:
		var settle := (progress - 0.65) / 0.35
		draw_arc(target.get_center(), maxf(18, target.size.x * 0.4) + settle * 12, 0, TAU, 40, Color(0.37, 0.59, 0.47, (1 - settle) * 0.5), 2, true)
