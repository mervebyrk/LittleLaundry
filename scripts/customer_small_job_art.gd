extends Control
# Code-native art: labels, stitch route and wrinkle removal remain legible
# without colour, audio, hovering or precision gestures.
var task: Dictionary = {}
var choice := ""
var garment_only := false
var button_only := false
var focused_work := false
var sewing_zoom := 1.0:
	set(value):
		sewing_zoom = clampf(value, 0.0, 1.0)
		queue_redraw()
var piece_visible := true:
	set(value):
		piece_visible = value
		queue_redraw()
var work_progress := 0.0:
	set(value):
		work_progress=clampf(value,0.0,1.0)
		queue_redraw()
var packing_progress := 0.0:
	set(value):
		packing_progress=clampf(value,0.0,1.0)
		queue_redraw()
var parcel_has_contents := false:
	set(value):
		parcel_has_contents=value
		queue_redraw()
const SurfaceArt = preload("res://scripts/side_job_surface_art.gd")
const Design = preload("res://scripts/design_tokens.gd")
const IRON: Texture2D = preload("res://assets/art/paper_laundry/iron.webp")
const IRON_SHIRT_SAMPLE := Rect2(0.10, 0.30, 0.80, 0.52)
const SEWING_BUTTON_UV := Vector2(0.507, 0.483)
const PaperArt = preload("res://scripts/paper_laundry_art.gd")
const Cloth = preload("res://scripts/fold_cloth.gd")
const INK := Design.INK
const PAPER := Design.PAPER
const GREEN := Design.GREEN_DARK
const THREAD := Color("#78485f")

func _init(work: Dictionary = {}, option: String = "") -> void:
	task = work.duplicate(true)
	choice = option
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(64,72)

func _draw() -> void:
	if task.is_empty(): return
	if garment_only:
		_garment(preload("res://scripts/customer_small_job.gd").target(task),Rect2(Vector2.ZERO,size))
		return
	if choice.is_empty() and not focused_work:
		SurfaceArt.draw_worktop(self, work_box())
	if task.kind == "packing":
		_packing_art(choice if not choice.is_empty() else preload("res://scripts/customer_small_job.gd").target(task))

	elif task.kind == "buttons" and (not choice.is_empty() and not choice.begins_with("point_")):
		if piece_visible:
			var button := _button_rect()
			_draw_button(button.get_center(), button.size.x * 0.5, choice)
	else:
		_draw_work()

func work_box() -> Rect2:
	if focused_work:
		var width := minf(size.x - 8.0, 620.0)
		var height := minf(size.y - 8.0, width * (1.20 if task.kind == "buttons" else 0.98))
		var extent := Vector2(width, height)
		return Rect2((size - extent) * 0.5, extent)
	var width := minf(size.x - 8, 440.0 if task.get("kind") == "buttons" else 320.0)
	return Rect2(Vector2((size.x-width)*0.5,4),Vector2(width,size.y-8))

# Coordinates are shared with the accessible 48px touch targets.
func sewing_center() -> Vector2:
	if focused_work:
		var shirt := _shirt_frame()
		return shirt.position + shirt.size * SEWING_BUTTON_UV
	var box := work_box()
	var radius := sewing_radius()
	return box.position + Vector2(box.size.x * 0.5, clampf(box.size.y * 0.43, radius + 5, maxf(radius + 5, box.size.y - radius - 43)))

func sewing_radius() -> float:
	if focused_work:
		return clampf(_shirt_frame().size.x * 0.14, 31.0, 42.0)
	return clampf((work_box().size.y - 53.0) * 0.48, 22.0, 54.0)

func _shirt_frame() -> Rect2:
	return Cloth.fit_rect(PaperArt.SHIRT.get_size(), work_box().grow(-3))

func _draw_whole_shirt(frame: Rect2) -> void:
	var shadow := frame
	shadow.position += Vector2(2, 5)
	draw_texture_rect(PaperArt.SHIRT, shadow, false, Color(INK, 0.28))
	draw_texture_rect(PaperArt.SHIRT, frame, false)

func _button_rect() -> Rect2:
	if choice.is_empty():
		var extent := Vector2.ONE * _shown_sewing_radius() * 2.0
		return Rect2(sewing_center() - extent * 0.5, extent)
	var diameter := minf(size.x, size.y) if button_only else maxf(0.0, minf(size.x, size.y) - 10.0) * 0.86
	var extent := Vector2.ONE * diameter
	return Rect2((size - extent) * 0.5, extent)

func sewing_button_global_rect() -> Rect2:
	return get_global_transform() * _button_rect()

func _shown_sewing_radius() -> float:
	var radius := sewing_radius()
	if focused_work:
		return lerpf(_shirt_frame().size.x * 0.014, radius, sewing_zoom)
	return radius

func sewing_hole(column: int, row: int) -> Vector2:
	return _button_hole(sewing_center(), sewing_radius(), column, row)

func _button_hole(center: Vector2, radius: float, column: int, row: int) -> Vector2:
	return center + Vector2(-1 if column == 0 else 1, -0.74 if row == 0 else 0.74) * radius * 0.44

func work_point(index: int) -> Vector2:
	if task.kind == "ironing":
		var fabric := _ironing_fabric()
		if focused_work:
			var span := maxf(26.0, fabric.size.x * 0.135)
			var rise := maxf(26.0, fabric.size.y * 0.13)
			var spots: Array[Vector2] = [Vector2(-span, -rise), Vector2(span, 0), Vector2(-span * 0.35, rise * 2.0)]
			return fabric.get_center() + spots[index]
		var spacing := clampf(fabric.size.x * 0.24, 50.0, 86.0)
		return fabric.position + Vector2(fabric.size.x * 0.5 + (index - 1) * spacing, fabric.size.y * 0.64)
	var span := clampf(sewing_radius() * 0.67, 29.0, 42.0)
	var knot_offset := maxf(49.0, sewing_radius() + 15.0)
	return sewing_center() + [Vector2(-span, 0), Vector2(span, 0), Vector2(0, knot_offset)][index]

func _draw_work() -> void:
	if task.kind=="buttons":
		_draw_sewing()
		return
	_draw_ironing()

func _draw_sewing() -> void:
	var box := work_box()
	var center := sewing_center()
	var radius := _shown_sewing_radius()
	if focused_work:
		var shirt := _shirt_frame()
		var scale_factor := lerpf(0.80, 1.0, sewing_zoom)
		shirt.position = center + (shirt.position - center) * scale_factor
		shirt.size *= scale_factor
		_draw_whole_shirt(shirt)
		# Borrow a clean section of the same placket under the playable button.
		var patch_size := shirt.size * Vector2(0.033, 0.033)
		var texture_size := PaperArt.SHIRT.get_size()
		var source := Rect2(texture_size * Vector2(0.4905, 0.427), texture_size * Vector2(0.033, 0.033))
		draw_texture_rect_region(PaperArt.SHIRT, Rect2(center - patch_size * 0.5, patch_size), source)
	else:
		_draw_placket_closeup(box, center, radius)
	var spool_size := Vector2(minf(67, box.size.x * 0.23), minf(74, box.size.y * 0.37))
	var spool := Rect2(box.end - spool_size - Vector2(8, 9), spool_size)
	draw_texture_rect(PaperArt.SEWING_SPOOL, Cloth.fit_rect(PaperArt.SEWING_SPOOL.get_size(), spool), false)
	if focused_work and sewing_zoom < 1.0:
		var opacity := 1.0
		if int(task.step) == 0:
			opacity = lerpf(1.0, 0.24, smoothstep(0.45, 1.0, sewing_zoom))
		_draw_button(center, radius, "four_holes", opacity)
		var hint_opacity := 1.0 - smoothstep(0.0, 0.45, sewing_zoom)
		draw_arc(center, radius + 6.0, 0, TAU, 32, Color(PAPER, hint_opacity), 3.0, true)
		draw_arc(center, radius + 6.0, 0, TAU, 32, Color(Design.SELECTION_EDGE, hint_opacity), 1.6, true)
		return
	_draw_sewing_contact(center, radius)

func _draw_placket_closeup(box: Rect2, center: Vector2, radius: float) -> void:
	var fabric := box.grow(-10)
	var edge := minf(18.0, fabric.size.x * 0.08)
	fabric.position.x += edge
	fabric.size.x -= edge * 2.0
	SurfaceArt.draw_linen(self, fabric.grow(1), 8, Color("#d2baa7"))
	var fabric_uv_height := minf(0.56, 0.46 / fabric.size.aspect())
	var shirt_region := Rect2(0.27, 0.52 - fabric_uv_height * 0.5, 0.46, fabric_uv_height)
	SurfaceArt.paint(self, fabric, SurfaceArt._rounded_rect(fabric, 8), PaperArt.SHIRT, Color.WHITE, shirt_region)
	var seam_width := maxf(38.0, radius * 1.28)
	var placket := Rect2(center.x - seam_width * 0.5, fabric.position.y + 2, seam_width, fabric.size.y - 4)
	SurfaceArt.draw_linen(self, placket, 5, Color("#f6e5ce"))
	for x in [placket.position.x + 5, placket.end.x - 5]:
		for y in range(int(placket.position.y) + 6, int(placket.end.y) - 4, 7):
			draw_line(Vector2(x, y), Vector2(x, y + 3), Color("#a38872"), 1.0, true)

func _draw_sewing_contact(center: Vector2, radius: float) -> void:
	var present := int(task.step) > 0
	if not present and is_zero_approx(work_progress):
		if focused_work:
			_draw_button(center, radius, "four_holes", 0.24)
		for segment in range(12):
			var angle := TAU * segment / 12.0
			draw_arc(center, radius, angle, angle + 0.23, 5, Color(GREEN, 0.57), 1.5, true)
		_needle(center + Vector2(-radius - 6, radius * 0.53), Vector2(0.82, -0.57), 1.0)
		return
	_draw_button(center, radius, "four_holes")
	if not present:
		return
	var completed:=clampi(int(task.step)-1,0,3)
	if work_progress==0 and completed<2:
		# Only the next pair is marked; no numbered cards obscure the sewing.
		var from:=sewing_hole(completed,0)
		var to:=sewing_hole(completed,1)
		for point in [from, to]:
			draw_arc(point, radius * 0.23, 0, TAU, 32, PAPER, 3.1, true)
			draw_arc(point, radius * 0.23, 0, TAU, 32, GREEN, 1.6, true)
		for dash in range(3):
			var weight: float=(dash+1)/4.0
			var point:=from.lerp(to,weight)
			draw_line(point+Vector2(0,-1),point+Vector2(0,1),Color(GREEN,0.6),1.5,true)
		_needle(from + Vector2(-3, -3), Vector2(0.68, 0.73).normalized(), 0.9)
	elif work_progress==0 and completed==2:
		var knot:=work_point(2)
		draw_arc(knot,12,0,TAU,32,GREEN,2,true)
		draw_arc(knot,6,0,TAU,24,Color(GREEN,0.55),1.5,true)
	for column in range(2):
		if column<completed:_sewn_bar(sewing_hole(column,0),sewing_hole(column,1),1.0)
	if completed<2 and work_progress>0:
		_needle_pass(sewing_hole(completed,0),sewing_hole(completed,1),work_progress)
	elif completed >= 2:
		_draw_knot(1.0 if completed == 3 else work_progress)

func _draw_button(center: Vector2, radius: float, kind: String, opacity := 1.0) -> void:
	var tone := Color("#d9ab74")
	if kind == "two_holes":
		tone = Color("#c18d80")
	elif kind == "shank":
		tone = Color("#9ca386")
	tone.a = opacity
	draw_set_transform(center + Vector2(radius * 0.06, radius * 0.16), 0.0, Vector2(1.0, 0.78))
	draw_circle(Vector2.ZERO, radius, Color(INK, 0.22 * opacity), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	draw_circle(center, radius, tone.darkened(0.32), true, -1.0, true)
	draw_circle(center - Vector2(0, radius * 0.06), radius * 0.94, tone, true, -1.0, true)
	draw_circle(center, radius * 0.76, tone.lightened(0.17), true, -1.0, true)
	draw_arc(center, radius * 0.79, PI, TAU * 0.96, 45, Color(PAPER, 0.73 * opacity), 1.6, true)
	draw_arc(center, radius * 0.90, 0.13, PI * 0.84, 28, tone.darkened(0.14), 1.4, true)
	if kind == "shank":
		draw_arc(center, radius * 0.29, PI, TAU, 26, tone.darkened(0.48), radius * 0.17, true)
		draw_arc(center, radius * 0.31, PI * 1.06, TAU * 0.98, 26, tone.lightened(0.44), 1.2, true)
		return
	for column in range(2):
		var rows := 2 if kind == "four_holes" else 1
		for row in range(rows):
			var hole := _button_hole(center, radius, column, row) if rows == 2 else center + Vector2((column * 2 - 1) * radius * 0.38, 0)
			draw_circle(hole + Vector2(0, 1), radius * 0.13, tone.darkened(0.22), true, -1.0, true)
			draw_circle(hole, radius * 0.095, Color(Color("#60463e"), opacity), true, -1.0, true)

func _sewn_bar(from: Vector2, to: Vector2, amount: float) -> void:
	var end := from.lerp(to, amount)
	draw_line(from + Vector2(1, 1), end + Vector2(1, 1), Color(INK, 0.25), 4, true)
	draw_line(from, end, THREAD, 3.0, true)
	draw_line(from + Vector2(-0.8, 0), end + Vector2(-0.8, 0), Color("#b186a7"), 1.0, true)

func _needle_pass(from: Vector2, to: Vector2, progress: float) -> void:
	if progress >= 0.97:
		_sewn_bar(from, to, 1.0)
		return
	var pose := _stitch_needle_pose(from, to, progress)
	var tip: Vector2 = pose.tip
	var direction: Vector2 = pose.direction
	var visible: float = pose.visible
	if progress > 0.18:
		var eye := tip - direction * maxf(0.0, _needle_length() * visible - 4.0)
		var endpoint := eye.lerp(to, smoothstep(0.60, 0.82, progress))
		var slack := sewing_thread_slack(progress)
		var thread := PackedVector2Array()
		for index in range(25):
			var weight := index / 24.0
			thread.append(from.lerp(endpoint, weight) + Vector2(-slack, slack * 0.42) * sin(PI * weight))
		draw_polyline(thread, Color(THREAD, smoothstep(0.18, 0.29, progress)), 2.5, true)
	if visible > 0.01:
		_needle(tip, direction, visible)

func _stitch_needle_pose(from: Vector2, to: Vector2, progress: float) -> Dictionary:
	# Both contact frames use the same hole centres as the static button.
	var travel := smoothstep(0.18, 0.62, progress)
	var arc := Vector2(0.45, -0.16) * sewing_radius()
	var tip := from.lerp(to, travel) + arc * sin(PI * travel)
	tip += Vector2(-3, -3) * (1.0 - smoothstep(0.0, 0.18, progress))
	var tangent := (to - from + arc * PI * cos(PI * travel)).normalized()
	var ready := Vector2(0.68, 0.73).normalized()
	var direction := ready.slerp(tangent, smoothstep(0.18, 0.43, progress))
	var visible := (0.9 + 0.1 * smoothstep(0.18, 0.42, progress)) * (1.0 - smoothstep(0.62, 0.79, progress))
	return {"tip": tip, "direction": direction, "visible": visible}

func sewing_thread_slack(progress: float) -> float:
	return minf(29.0, sewing_radius() * 0.58) * smoothstep(0.18, 0.56, progress) * (1.0 - smoothstep(0.60, 0.97, progress))

func _draw_knot(progress: float) -> void:
	var anchor := sewing_center() + Vector2(0, sewing_radius() - 4)
	var knot := work_point(2)
	if progress >= 0.97:
		draw_polyline(PackedVector2Array([anchor, knot + Vector2(-3, -4), knot, knot + Vector2(7, 2)]), THREAD, 2.2, true)
		draw_circle(knot, 3, THREAD, true, -1.0, true)
		return
	if is_zero_approx(progress):
		_needle(knot + Vector2(-10, -4), Vector2(0.93, 0.37).normalized(), 0.85)
		return
	var feed := smoothstep(0.06, 0.42, progress)
	var tighten := smoothstep(0.46, 0.92, progress)
	var loop_radius := lerpf(2.0, minf(17.0, sewing_radius() * 0.43), feed) * (1.0 - tighten)
	var thread := PackedVector2Array([anchor, knot + Vector2(-loop_radius, 0)])
	for index in range(1, 33):
		var angle := PI + TAU * index / 32.0 * feed
		thread.append(knot + Vector2(cos(angle), sin(angle) * 0.61) * loop_radius)
	var direction := Vector2(0.93, 0.37).normalized()
	var visible := 1.0 - smoothstep(0.64, 0.92, progress)
	var tip := knot + Vector2(lerpf(-10.0, 5.0, feed) + 18.0 * tighten, lerpf(-4.0, 1.0, tighten))
	if visible > 0.0:
		thread.append((tip - direction * maxf(0.0, _needle_length() * visible - 4.0)).lerp(knot + Vector2(7, 2), tighten))
		_needle(tip, direction, visible)
	else:
		thread.append(knot + Vector2(7, 2))
	draw_polyline(thread, THREAD, 2.2, true)

func _needle_length() -> float:
	return minf(30.0, sewing_radius() * 0.65)

func _needle(tip: Vector2, direction: Vector2, visibility: float) -> void:
	var tail := tip - direction * _needle_length() * visibility
	draw_line(tail+Vector2(1,1),tip+Vector2(1,1),Color(INK,0.18),3,true)
	draw_line(tail,tip,Color("77828d"),2.6,true)
	draw_line(tail+Vector2(-0.6,0),tip,Color("f4f2e9"),0.9,true)
	draw_arc(tail+direction*4,1.5,0,TAU,12,INK,0.8,true)

func _draw_ironing() -> void:
	if focused_work:
		_draw_whole_shirt(_ironing_fabric())
	else:
		var texture_size := PaperArt.SHIRT.get_size()
		var source := Rect2(texture_size * IRON_SHIRT_SAMPLE.position, texture_size * IRON_SHIRT_SAMPLE.size)
		draw_texture_rect_region(PaperArt.SHIRT, _ironing_fabric(), source)
	var active := int(task.step)
	var travel := _iron_travel(work_progress)
	for index in range(active, 3):
		_draw_crease(work_point(index), index, travel if index == active else 0.0, index == active)
	if active < 3:
		_draw_iron(work_point(active), travel, work_progress)

func _ironing_fabric() -> Rect2:
	if focused_work:
		return _shirt_frame()
	return Cloth.fit_rect(PaperArt.SHIRT.get_size() * IRON_SHIRT_SAMPLE.size, work_box().grow(-4))

func _iron_scale() -> float:
	return clampf(_ironing_fabric().size.x / 245.0, 1.0, 1.45)

func _iron_travel(progress: float) -> float:
	return smoothstep(0.19, 0.76, progress)

func _draw_crease(center: Vector2, index: int, travel: float, active: bool) -> void:
	# The remaining ridge is shorter than a pixel at the end of the pass.
	if travel >= 0.985:
		return
	var strength := (0.61 if active else 0.34) * (1.0 - smoothstep(0.92, 0.985, travel))
	var ridge := PackedVector2Array()
	var shadow := PackedVector2Array()
	var highlight := PackedVector2Array()
	var half_width := 26.0 * _iron_scale()
	for point in range(19):
		var weight := lerpf(travel, 1.0, point / 18.0)
		var taper := sin(PI * weight) * smoothstep(0.0, 0.23, float(point) / 18.0)
		var bend := sin(weight * PI * 2.0 + index * 0.8) * (4.0 + float(index))
		var edge := center + Vector2(lerpf(-half_width, half_width, weight), bend)
		ridge.append(edge)
		if point > 0 and point < 18:
			shadow.append(edge + Vector2(0, taper * 7.0))
			highlight.append(edge - Vector2(0, taper * 5.0))
	for side in range(2):
		var surface := shadow if side == 0 else highlight
		surface.reverse()
		var band := ridge.duplicate()
		band.append_array(surface)
		var tint := Color("#a27558") if side == 0 else Color("#fff7e8")
		draw_colored_polygon(band, Color(tint, strength))
	draw_polyline(ridge, Color(Color("#79543f"), strength * 0.8), 1.0, true)

func _draw_iron(center: Vector2, travel: float, progress: float) -> void:
	if progress >= 0.999:
		return
	var approach := smoothstep(0.0, 0.19, progress)
	var lift := smoothstep(0.76, 1.0, progress)
	var rise := 13.0 * (1.0 - approach) + 18.0 * lift
	var alpha := 1.0 - smoothstep(0.87, 1.0, progress)
	var tool_scale := _iron_scale()
	var half_width := 26.0 * tool_scale
	var toe := center + Vector2(lerpf(-half_width, half_width, travel), 1.5)
	var contact := 1.0 - clampf(rise / 20.0, 0.0, 1.0)
	if progress <= 0.001:
		var guide := center + Vector2(0, 14)
		draw_line(guide + Vector2(-21, 0), guide + Vector2(19, 0), GREEN, 1.5, true)
		draw_polyline(PackedVector2Array([guide + Vector2(14, -3), guide + Vector2(19, 0), guide + Vector2(14, 3)]), GREEN, 1.5, true)
	# The sole is behind its toe. The wrinkle flattens under the leading edge.
	var extent := IRON.get_size() * (61.0 * tool_scale / IRON.get_width())
	var heel := toe - Vector2(24.0 * tool_scale, 0)
	heel.x = maxf(heel.x, work_box().position.x + extent.x * 0.56)
	draw_set_transform(heel + Vector2(0, 2), 0.0, Vector2(1.0, lerpf(0.39, 0.19, contact)))
	draw_circle(Vector2.ZERO, 27.0 * tool_scale, Color(Color("#76533a"), alpha * lerpf(0.14, 0.35, contact)), true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	_draw_steam(center, progress, false)
	draw_set_transform(heel - Vector2(0, rise), lerpf(0.11, 0.0, approach) - 0.22 * lift)
	draw_texture_rect(IRON, Rect2(-extent * Vector2(0.52, 0.93), extent), false, Color(1, 1, 1, alpha))
	draw_set_transform(Vector2.ZERO)
	_draw_steam(center, progress, true)

func _draw_steam(center: Vector2, progress: float, in_front: bool) -> void:
	var half_width := 26.0 * _iron_scale()
	for puff in range(5):
		if (puff % 2 == 0) != in_front:
			continue
		var emitted := 0.22 + 0.115 * puff
		var age := (progress - emitted) / 0.32
		if age <= 0.0 or age >= 1.0:
			continue
		var vent := center + Vector2(lerpf(-half_width, half_width, _iron_travel(emitted)) - 3.0, 0)
		var opacity := sin(PI * age) * (0.83 if in_front else 0.62)
		var wisp := PackedVector2Array()
		for point in range(15):
			var height := point / 14.0
			var curl := sin(height * TAU + age * 2.4 + puff) * height * (3.0 + 4.0 * age)
			wisp.append(vent + Vector2(4.0 * age + curl + height * 6.0, -3.0 - age * 28.0 - height * (9.0 + 11.0 * age)))
		draw_polyline(wisp, Color(Color("#927e6c"), opacity * 0.43), 3.7, true)
		draw_polyline(wisp, Color(Color("#fff9ef"), opacity), lerpf(2.7, 1.2, age), true)

# The flight uses the actual garment frame, not the wide Control or the entire
# parcel. The two render frames differ in size and vertical centre.
func packing_garment_global_rect() -> Rect2:
	if garment_only:return get_global_rect()
	var factor := minf(size.x/100.0,size.y/88.0)
	var origin := (size-Vector2(100,88)*factor)*0.5
	var frame := Rect2(5,0,90,88) if choice.is_empty() else Rect2(10,packing_progress*42,80,70-packing_progress*28)
	return get_global_transform()*Rect2(origin+frame.position*factor,frame.size*factor)

func _packing_art(garment: String) -> void:
	var scale_factor := minf(size.x/100.0,size.y/88.0)
	draw_set_transform((size-Vector2(100,88)*scale_factor)*0.5,0,Vector2.ONE*scale_factor)
	if choice.is_empty():
		if piece_visible:
			draw_set_transform((size - Vector2(100, 88) * scale_factor) * 0.5, 0.0, Vector2.ONE * scale_factor)
			draw_style_box(_panel(Color(INK, 0.14), false), Rect2(25, 63, 50, 7))
			_garment(garment, Rect2(5, 0, 90, 88))
		return
	# Render the front and the flap separately. The crease stays hinged
	# while the paper moves over the garment.
	var frame := Rect2(8, 32, 84, 49)
	var close := smoothstep(0.0, 0.64, packing_progress)
	draw_style_box(_panel(Color(Design.INK, 0.14), false), Rect2(12, 80, 76, 6))
	draw_style_box(_panel(Color("#9c704d")), Rect2(8, 43, 84, 36))
	var back := PackedVector2Array([Vector2(8, 48), Vector2(17, 32), Vector2(83, 32), Vector2(92, 48), Vector2(92, 61), Vector2(8, 61)])
	SurfaceArt.paint(self, frame, back, SurfaceArt.KRAFT, Color(0.78, 0.76, 0.80))
	if parcel_has_contents:
		_garment(garment, Rect2(10, packing_progress * 42, 80, 70 - packing_progress * 28))
	var top := lerpf(53, 43, close)
	var front := PackedVector2Array([Vector2(8, top), Vector2(50, top + 5), Vector2(92, top), Vector2(92, 80), Vector2(8, 80)])
	SurfaceArt.paint(self, frame, front, SurfaceArt.KRAFT, Color(0.94, 0.95, 1.0))
	var flap_depth := lerpf(0.0, 20.0, close)
	var flap := PackedVector2Array([Vector2(8, 44), Vector2(17, 32), Vector2(83, 32), Vector2(92, 44), Vector2(50, 44 + flap_depth)])
	if close > 0.01:
		draw_colored_polygon(PackedVector2Array([Vector2(8, 45), Vector2(92, 45), Vector2(50, 49 + flap_depth)]), Color(INK, close * 0.22))
		SurfaceArt.paint(self, frame, flap, SurfaceArt.KRAFT, Color(0.98, 0.98, 1.0))
		draw_polyline(PackedVector2Array([Vector2(8, 44), Vector2(50, 44 + flap_depth), Vector2(92, 44)]), Color("#b18a68"), 1.35, true)
	draw_polyline(PackedVector2Array([Vector2(8, 45), Vector2(8, 80), Vector2(92, 80), Vector2(92, 45)]), Color("#a77b5b"), 1.5, true)
	if close < 0.5:
		var tag := Rect2(30, top + 6, 40, 21)
		draw_style_box(_panel(Color("#fff2d7")), tag)
		_garment(garment, tag.grow(1))
	var ribbon := smoothstep(0.47, 0.85, packing_progress)
	if ribbon > 0.0:
		_draw_parcel_ribbon(ribbon, smoothstep(0.72, 1.0, packing_progress))

func _draw_parcel_ribbon(ribbon: float, bow: float) -> void:
	var knot := Vector2(50, 58)
	var ribbon_color := Color("#80936a")
	draw_rect(Rect2(47, lerpf(80, 32, ribbon), 6, 48 * ribbon), ribbon_color)
	draw_rect(Rect2(50 - 40 * ribbon, 55, 80 * ribbon, 6), ribbon_color)
	draw_line(Vector2(50 - 40 * ribbon, 56), Vector2(50 + 40 * ribbon, 56), Color("#b2bd91"), 1, true)
	if bow <= 0.0:
		return
	for side in [-1.0, 1.0]:
		var loop := PackedVector2Array()
		for index in range(20):
			var angle := TAU * index / 19.0
			var point := Vector2(side * (1.0 - cos(angle)) * 8.0, sin(angle) * 4.0 - (1.0 - cos(angle)) * 1.5)
			loop.append(knot + point * bow)
		draw_polyline(loop, GREEN, 2.2, true)
		draw_line(knot, knot + Vector2(7 * side, 9) * bow, ribbon_color, 3.2, true)
	draw_circle(knot, 2.2 * bow, GREEN, true, -1, true)

func _garment(kind: String, box: Rect2) -> void:
	var textures := {"shirt": PaperArt.TSHIRT, "trousers": PaperArt.JEANS, "towel": PaperArt.TOWEL}
	var texture: Texture2D = textures.get(kind, PaperArt.TOWEL)
	draw_texture_rect(texture, Cloth.fit_rect(texture.get_size(), box.grow(-3)), false)

func _panel(color: Color, bordered := true) -> StyleBoxFlat:
	var panel := StyleBoxFlat.new()
	panel.bg_color=color
	panel.border_color=INK
	panel.set_border_width_all(1 if bordered else 0)
	panel.set_corner_radius_all(8)
	return panel
