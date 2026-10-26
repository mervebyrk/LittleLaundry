extends Control

# Read-only scenery for the live work surface. Ownership is supplied by Main;
# drawing never buys equipment, consumes stock or advances the order.
const Fit = preload("res://scripts/fold_cloth.gd")
const Design = preload("res://scripts/design_tokens.gd")
var kind := "care"
var mobile_surface := false
var capacity := 1
var equipment: Array[String] = []
var completed: Array[Texture2D] = []
var lamp_used := false
var running := false
var garment: Control
var lamp_target: Button

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(_layout)
	set_process(kind == "machine" and running)
	_layout()

func _process(_delta: float) -> void:
	queue_redraw()

func _layout() -> void:
	if is_instance_valid(garment):
		garment.position = Vector2(18, 12) if mobile_surface else size * Vector2(0.18, 0.02)
		garment.size = size - Vector2(36, 24) if mobile_surface else size * Vector2(0.64, 0.72)
	if is_instance_valid(lamp_target):
		lamp_target.position = Vector2(4, 4) if mobile_surface else Vector2(0, size.y * 0.22)
		lamp_target.size = Vector2(48, 48) if mobile_surface else Vector2(maxf(44, size.x * 0.24), maxf(44, size.y * 0.52))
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
	if mobile_surface:
		_box(Rect2(Vector2.ZERO, size), Color("#e9eedf"), 24, Design.TILE_EDGE)
		if equipment.has("magnifier_lamp"):
			draw_circle(Vector2(28, 28), 20, Design.HONEY_LIGHT if not lamp_used else Design.CREAM)
			draw_arc(Vector2(26, 26), 7, 0, TAU, 20, Design.GREEN_DARK, 2, true)
			draw_line(Vector2(31, 31), Vector2(37, 37), Design.GREEN_DARK, 2, true)
		return
	if kind == "machine":
		_draw_machine()
		return
	var wood := Color("#c7986d")
	if kind == "dry":
		var rope_y := size.y * 0.08
		draw_line(Vector2(size.x * 0.06, rope_y), Vector2(size.x * 0.94, rope_y), wood, 4, true)
		for index in range(capacity):
			var x := size.x * (0.10 + 0.80 * (index + 0.5) / capacity)
			draw_line(Vector2(x, rope_y - 3), Vector2(x, rope_y + 9), Color("#8f79a9"), 5, true)
	else:
		_box(Rect2(size.x * 0.08, size.y * 0.71, size.x * 0.84, size.y * 0.07), Color("#e6c49e"), 7, wood)
		for x in [0.12, 0.85]:
			_box(Rect2(size.x * x, size.y * 0.77, size.x * 0.035, size.y * 0.21), wood, 3)
	if kind in ["dry", "fold"]:
		for index in range(capacity):
			var slot := slot_rect(index)
			if kind == "dry":
				draw_line(slot.position, Vector2(slot.end.x, slot.position.y), wood, 3, true)
				draw_line(slot.position + Vector2(slot.size.x * 0.5, -3), slot.position + Vector2(slot.size.x * 0.5, 5), Color("#8f79a9"), 4, true)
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

func _draw_machine() -> void:
	var area := Fit.fit_rect(Vector2(180, 210), Rect2(4, 4, maxf(1, size.x - 8), maxf(1, size.y - 8)))
	_box(area, Design.PAPER, 13, Color("#b9adc4"))
	_box(Rect2(area.position + Vector2(8, 10), Vector2(area.size.x * 0.30, 7)), Color("#ded3e7"), 3)
	draw_circle(area.position + Vector2(area.size.x - 15, 14), 4, Color("#5f9678") if running else Color("#b9adc4"), true, -1, true)
	var center := area.position + area.size * Vector2(0.5, 0.59)
	var radius := minf(area.size.x * 0.35, area.size.y * 0.32)
	draw_circle(center, radius, Color("#dcd2de"), true, -1, true)
	draw_circle(center, radius * 0.78, Color("#b5c7d3"), true, -1, true)
	var angle := Time.get_ticks_msec() * 0.0015 if running else 0.0
	draw_arc(center, radius * 0.56, angle, angle + PI * 1.35, 30, Color("#edf5f2"), 3, true)
	if running:
		draw_circle(center + Vector2.from_angle(angle) * radius * 0.3, radius * 0.22, Color("#dfb6a4"), true, -1, true)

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
