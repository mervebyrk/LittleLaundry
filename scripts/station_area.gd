extends Control

# Read-only scenery for the live work surface. Ownership is supplied by Main;
# drawing never buys equipment, consumes stock or advances the order.
const Fit = preload("res://scripts/fold_cloth.gd")
const Design = preload("res://scripts/design_tokens.gd")
const WASHER: Texture2D = preload("res://assets/art/storybook/washer_v01.svg")
const TABLE: Texture2D = preload("res://assets/art/storybook/table_v01.svg")
var kind := "care"
var capacity := 1
var equipment: Array[String] = []
var completed: Array[Texture2D] = []
var lamp_used := false
var running := false
var motion_enabled := true
var garment: Control
var lamp_target: Button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_layout)
	set_process(kind == "machine" and running and motion_enabled)
	_layout()

func _process(_delta: float) -> void:
	queue_redraw()

func _layout() -> void:
	if is_instance_valid(garment):
		match kind:
			"care":
				# The close camera fills the table with the garment. Leave room
				# beside it only when an owned lamp has an interactive target.
				garment.position = size * (Vector2(0.15, 0.02) if is_instance_valid(lamp_target) else Vector2(0.04, 0.02))
				garment.size = size * (Vector2(0.79, 0.91) if is_instance_valid(lamp_target) else Vector2(0.92, 0.91))
			"fold":
				if garment is Fit and garment.shirt_fold_layout:
					garment.position = size * Vector2(0.04, 0.09)
					garment.size = size * Vector2(0.92, 0.76)
				else:
					garment.position = size * Vector2(0.18, 0.02)
					garment.size = size * Vector2(0.64, 0.72)
			"sort":
				garment.position = size * Vector2(0.12, 0.03)
				garment.size = size * Vector2(0.76, 0.85)
			"dry":
				garment.position = size * Vector2(0.12, 0.07)
				garment.size = size * Vector2(0.76, 0.69)
			_:
				garment.position = size * Vector2(0.18, 0.02)
				garment.size = size * Vector2(0.64, 0.72)
	if is_instance_valid(lamp_target):
		lamp_target.position = Vector2(0, size.y * 0.22)
		lamp_target.size = Vector2(maxf(44, size.x * 0.24), maxf(44, size.y * 0.52))
	queue_redraw()

func slot_rect(index: int) -> Rect2:
	var width := size.x * 0.84 / maxi(1, capacity)
	return Rect2(size.x * 0.08 + width * index + 3, size.y * 0.80, width - 6, size.y * 0.16)

func _box(rect: Rect2, color: Color, radius := 6, edge := Color.TRANSPARENT) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.border_color = edge
	style.set_border_width_all(2 if edge.a > 0 else 0)
	draw_style_box(style, rect)

func _draw() -> void:
	if kind == "machine":
		_draw_machine()
		return
	var wood := Design.WOOD
	if kind == "dry":
		var rail_start := size * Vector2(0.11, 0.09)
		var rail_end := size * Vector2(0.89, 0.09)
		for side in [0.0, 1.0]:
			var top := rail_start.lerp(rail_end, side)
			var foot := size * Vector2(lerpf(0.06, 0.94, side), 0.94)
			draw_line(top, foot, Design.INK, 8, true)
			draw_line(top, foot, wood, 5, true)
			draw_line(foot + Vector2(-9, 1), foot + Vector2(9, 1), Color(Design.INK, 0.24), 3, true)
		draw_line(rail_start, rail_end, Design.INK, 7, true)
		draw_line(rail_start, rail_end, wood, 4, true)
		for x in [0.38, 0.62]:
			var pin := Vector2(size.x * x, rail_start.y)
			draw_line(pin - Vector2(0, 3), pin + Vector2(0, 10), Design.GREEN_DARK, 5, true)
	elif kind in ["care", "sort"] or (kind == "fold" and garment is Fit and garment.shirt_fold_layout):
		_draw_worktop()
	else:
		draw_texture_rect(TABLE, Rect2(size * Vector2(0.06, 0.67), size * Vector2(0.88, 0.33)), false)
	if kind in ["dry", "fold"] and not (garment is Fit and garment.shirt_fold_layout):
		for index in range(capacity):
			var slot := slot_rect(index)
			if kind == "dry":
				draw_line(slot.position, Vector2(slot.end.x, slot.position.y), wood, 3, true)
				draw_line(slot.position + Vector2(slot.size.x * 0.5, -3), slot.position + Vector2(slot.size.x * 0.5, 5), Design.GREEN_DARK, 4, true)
			else:
				_box(slot, Color("#f5e8d9"), 5, wood)
			if index < completed.size():
				var cloth_area := Fit.fit_rect(completed[index].get_size(), slot.grow(-3))
				if kind == "fold":
					cloth_area = Rect2(slot.position + slot.size * Vector2(0.18, 0.28), slot.size * Vector2(0.64, 0.44))
				draw_texture_rect(completed[index], cloth_area, false)
	if kind == "care":
		if equipment.has("stain_drawer"):
			_box(Rect2(size.x * 0.23, size.y * 0.80, size.x * 0.48, size.y * 0.15), Color("#cfa67e"), 5, wood)
			for x in [0.33, 0.60]:
				draw_line(size * Vector2(x - 0.035, 0.87), size * Vector2(x + 0.035, 0.87), Design.PAPER, 3, true)
		if equipment.has("magnifier_lamp"):
			var tint := Color("#b1a7b8") if lamp_used else Color("#806a98")
			draw_polyline(PackedVector2Array([size * Vector2(0.10, 0.70), size * Vector2(0.07, 0.49), size * Vector2(0.17, 0.34)]), tint, 5, true)
			draw_circle(size * Vector2(0.17, 0.34), minf(size.x * 0.045, 15), Color("#fff4c4"), true, -1, true)
			draw_arc(size * Vector2(0.17, 0.34), minf(size.x * 0.05, 18), 0, TAU, 24, tint, 3, true)
			_box(Rect2(size.x * 0.045, size.y * 0.69, size.x * 0.12, 6), tint, 3)
	if equipment.has("cat_cushion"):
		_box(Rect2(size.x * 0.80, size.y * 0.96, size.x * 0.18, maxf(5, size.y * 0.035)), Color("#dea898"), 6)

func _draw_worktop() -> void:
	var edge := PackedVector2Array([
		size * Vector2(0.12, 0.05), size * Vector2(0.88, 0.05),
		size * Vector2(0.98, 0.89), size * Vector2(0.02, 0.89),
	])
	var front := Vector2(0, size.y * 0.075)
	draw_colored_polygon(PackedVector2Array([edge[3], edge[2], edge[2] + front, edge[3] + front]), Design.WOOD)
	draw_colored_polygon(edge, Design.TABLE_WOOD)
	for row in range(1, 7):
		var depth := float(row) / 7.0
		var left := edge[0].lerp(edge[3], depth)
		var right := edge[1].lerp(edge[2], depth)
		draw_line(left, right, Color(Design.INK, 0.16), 1.0, true)
		draw_line(left.lerp(right, 0.12), left.lerp(right, 0.72), Color(Design.PAPER, 0.19), 1.0, true)
	draw_polyline(PackedVector2Array([edge[0], edge[1], edge[2], edge[3], edge[0]]), Design.INK, 2.0, true)
	draw_polyline(PackedVector2Array([edge[3], edge[3] + front, edge[2] + front, edge[2]]), Design.INK, 2.0, true)

func _draw_machine() -> void:
	var area := Fit.fit_rect(WASHER.get_size(), Rect2(4, 4, maxf(1, size.x - 8), maxf(1, size.y - 8)))
	var ink_shadow := Color(Design.INK, 0.20)
	var feet := area.position + area.size * Vector2(0.5, 0.92)
	draw_set_transform(feet, 0.0, Vector2(1.0, 0.16))
	draw_circle(Vector2.ZERO, area.size.x * 0.44, ink_shadow, true, -1.0, true)
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(WASHER, area, false)
	if running:
		var center := area.position + area.size * Vector2(0.5, 119.0 / 210.0)
		var radius := area.size.x * 0.17
		var angle := Time.get_ticks_msec() * 0.0015 if motion_enabled else 0.0
		draw_arc(center, radius, angle, angle + PI * 0.8, 24, Design.PAPER, 2, true)

static func machine_assignments(jobs: Array[Dictionary], count: int) -> Array[Dictionary]:
	# Each machine shows the newest load it took, so completing machine 1 never
	# moves machine 2's load.
	var result: Array[Dictionary] = []
	for _index in range(count):
		result.append({})
	for job in jobs:
		var index := int(job.get("machine", 0))
		if index < count and (result[index].is_empty() or int(job.id) > int(result[index].id)):
			result[index] = job
	return result
