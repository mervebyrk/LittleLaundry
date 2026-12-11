extends "res://scripts/care_action_art.gd"

const Design = preload("res://scripts/design_tokens.gd")

var kind := "rub"
var texture: Texture2D
var tool_texture: Texture2D
var tool_color := Color.WHITE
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
			var radius := clampf(source.size.x * 0.11, 15.0, 29.0)
			_draw_action(action_id, center, radius, source, progress, reduced_motion)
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
	if tool_texture == null:
		return
	var extent := clampf(source.size.x * 0.30, 50.0, 100.0)
	var fitted := Cloth.fit_rect(tool_texture.get_size(), Rect2(-Vector2.ONE * extent * 0.5, Vector2.ONE * extent))
	var soap_bar := action_id == "gall_soap"
	var distance := fitted.size.y * 0.30 if soap_bar else minf(64.0, source.size.y * 0.27)
	var target := center + Vector2(0 if soap_bar else 13, -distance)
	var lift := smoothstep(0.0, 0.52, progress)
	var at := target
	if has_tool_start and not reduced_motion:
		at = tool_start.lerp(target, lift)
		at.x += sin(lift * PI) * 14.0
	var application := smoothstep(0.42, 0.66, progress)
	var tilt := 0.0
	if not reduced_motion:
		if soap_bar:
			at.x += sin(application * TAU) * 10.0
		else:
			tilt = -smoothstep(0.20, 0.60, progress) * 0.64
	if not reduced_motion:
		draw_set_transform(at + Vector2(1, fitted.size.y * 0.43), 0.0, Vector2(1.0, 0.23))
		draw_circle(Vector2.ZERO, fitted.size.x * 0.34, Color(0.34, 0.20, 0.12, fade * 0.20), true, -1, true)
	draw_set_transform(at, tilt)
	draw_texture_rect(tool_texture, fitted, false, Color(1, 1, 1, fade))
	draw_set_transform(Vector2.ZERO)
	if application <= 0.0:
		return
	var mouth := Vector2(0.0, -fitted.size.y * 0.45)
	if action_id == "liquid_soap":
		mouth.x -= fitted.size.x * 0.27
	elif action_id == "lemon":
		mouth.y = fitted.size.y * 0.17
	var release := at + mouth.rotated(tilt)
	if soap_bar:
		for index in range(5):
			var bubble := center + Vector2.from_angle(index * 2.4) * 11.0
			draw_circle(bubble, 2.5 + index % 3, Color(1, 0.99, 0.94, fade), true, -1, true)
	elif action_id in PaperArt.POWDERS:
		for index in range(9):
			var drift := Vector2.from_angle(index * 2.4) * (3.0 + index)
			var grain := center + drift
			if not reduced_motion:
				grain = release.lerp(grain, smoothstep(0.46, 0.85 + index * 0.013, progress))
			draw_circle(grain, 1.6 + index % 2, Color(tool_color, fade), true, -1, true)
	else:
		var drop := center if reduced_motion else release.lerp(center, smoothstep(0.43, 0.86, progress))
		_draw_drop(drop, 3.1, Color(tool_color.darkened(0.12), fade))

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
