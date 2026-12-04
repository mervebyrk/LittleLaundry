extends Control

const Design = preload("res://scripts/design_tokens.gd")
const Cloth = preload("res://scripts/fold_cloth.gd")

var kind := "rub"
var texture: Texture2D
var source := Rect2()
var destination := Rect2()
var action_id := ""
var finish_stack := false
var progress := 0.0:
	set(value):
		progress = value
		queue_redraw()

func _draw() -> void:
	var center := source.get_center() + Vector2(source.size.x * 0.06, source.size.y * 0.07)
	var fade := sin(PI * progress)
	match kind:
		"rub", "dab", "care":
			_draw_care(center, fade)
		"apply":
			for index in range(5):
				var phase := fmod(progress * 1.8 + index * 0.12, 1.0)
				var drop := center + Vector2((index - 2) * 7.0, -45.0 + phase * 50.0)
				draw_circle(drop, 3.0 + phase * 2.0, Color(0.65, 0.81, 0.82, fade))
			draw_arc(center, 12.0 + progress * 23.0, 0, TAU, 40, Color(1, 1, 1, fade * 0.7), 3, true)
		"sort", "hang", "flat":
			_draw_arrange()
		"flip":
			var extent := source.size
			var turn := cos(PI * progress)
			draw_set_transform(source.get_center(), 0.0, Vector2(turn, 1.0))
			draw_texture_rect(texture, Rect2(-extent * 0.5, extent), false, Color.WHITE.darkened(sin(PI * progress) * 0.2))
			draw_set_transform(Vector2.ZERO)
		"reject":
			draw_arc(center, 30, 0, TAU, 32, Color(0.78, 0.37, 0.32, fade * 0.6), 2, true)
		"prepare":
			draw_arc(center, 16 + progress * 28, -PI * 0.5, -PI * 0.5 + TAU * progress, 40, Color(0.37, 0.59, 0.47, fade), 4, true)
		"fold":
			if finish_stack and progress > 0.65:
				var alpha := clampf((progress - 0.65) / 0.2, 0, 1)
				var shelf := Rect2(source.position + source.size * Vector2(0.31, 0.82), source.size * Vector2(0.62, 0.035))
				var style := StyleBoxFlat.new()
				style.bg_color = Color(0.68, 0.48, 0.32, alpha)
				style.set_corner_radius_all(4)
				draw_style_box(style, shelf)

func _draw_care(center: Vector2, fade: float) -> void:
	var radius := minf(24, source.size.x * 0.12)
	var tool := center
	if action_id == "brush":
		tool.x += sin(progress * TAU * 2) * radius
	elif kind == "rub":
		tool += Vector2(cos(progress * TAU * 2), sin(progress * TAU * 2) * 0.55) * radius
	elif kind == "dab":
		tool.y -= absf(sin(progress * PI * 3)) * 15
	else:
		tool.x += sin(progress * TAU * 2) * radius
	for index in range(12):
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
	draw_set_transform(tool, sin(progress * TAU * 2) * 0.12)
	draw_style_box(cloth, Rect2(-22, -16, 44, 32))
	for line in range(3):
		draw_line(Vector2(-15, -8 + line * 8), Vector2(15, -8 + line * 8), Color(0.77, 0.68, 0.81, fade * 0.5), 1, true)
	draw_set_transform(Vector2.ZERO)

func _draw_arrange() -> void:
	if texture == null:
		return
	var target := destination if kind == "flat" else Cloth.fit_rect(texture.get_size(), destination)
	var at := source.get_center().lerp(target.get_center(), progress)
	at.y -= sin(PI * progress) * 24
	var extent := source.size.lerp(target.size, progress)
	if kind == "hang":
		draw_line(destination.position, destination.position + Vector2(destination.size.x, 0), Color("#9c86c4"), 3, true)
	elif kind == "flat":
		draw_rect(destination.grow(6), Color(0.84, 0.68, 0.51, progress * 0.45))
	draw_set_transform(at, sin(PI * progress) * (-0.1 if kind == "sort" else 0.04))
	var alpha := 1.0 - maxf(0, progress - 0.8) * 3 if kind == "sort" else 1.0
	draw_texture_rect(texture, Rect2(-extent * 0.5, extent), false, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)
	if progress > 0.65:
		var settle := (progress - 0.65) / 0.35
		draw_arc(target.get_center(), maxf(18, target.size.x * 0.4) + settle * 12, 0, TAU, 40, Color(0.37, 0.59, 0.47, (1 - settle) * 0.5), 2, true)
