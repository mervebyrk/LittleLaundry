extends Control

# Read-only scenery for the live work surface. Ownership is supplied by Main;
# drawing never buys equipment, consumes stock or advances the order.
const Fit = preload("res://scripts/fold_cloth.gd")
const Design = preload("res://scripts/design_tokens.gd")
const WASHER_RENDER: Texture2D = preload("res://assets/art/stations/washer_render_v07.png")
const FOLDING_TABLE_RENDER: Texture2D = preload("res://assets/art/stations/folding_table_render_v07.png")
const DRYING_RACK_RENDER: Texture2D = preload("res://assets/art/stations/drying_rack_render_v07.png")
var completed_sequences: Array = []
var completed_colors: Array[Color] = []
var active_texture: Texture2D
var drying_method := "shade"
var _folded_views: Array[Control] = []
var kind := "care"
var mobile_surface := false
var room_background := true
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
	if kind == "fold":
		for index in range(completed.size()):
			var view := Fit.new()
			view.texture = completed[index]
			view.sequence = completed_sequences[index] if index < completed_sequences.size() else ["left", "right", "up"]
			view.completed_folds = view.sequence.size()
			_folded_views.append(view)
			add_child(view)
	_layout()

func _process(_delta: float) -> void:
	queue_redraw()

func _layout() -> void:
	if is_instance_valid(garment):
		var area := Rect2(Vector2(18, 12), size - Vector2(36, 24)) if mobile_surface else Rect2(size * Vector2(.18,.02), size * Vector2(.64,.72))
		if kind == "dry" and drying_method != "flat":
			var equipment := _equipment_rect()
			area = Rect2(equipment.position + equipment.size * Vector2(.19,.055), equipment.size * Vector2(.62,.54))
			if active_texture != null:
				area = Fit.fit_rect(active_texture.get_size(), area)
				area.position.y = equipment.position.y + equipment.size.y * .065
		elif kind == "fold" or (kind == "dry" and drying_method == "flat"):
			var equipment := _equipment_rect()
			area = Rect2(equipment.position + equipment.size * Vector2(.12,.09), equipment.size * Vector2(.76,.49))
		garment.position = area.position
		garment.size = area.size
	for index in range(_folded_views.size()):
		var slot := slot_rect(index)
		_folded_views[index].position = slot.position - Vector2(0, slot.size.y * .20)
		_folded_views[index].size = Vector2(slot.size.x, slot.size.y * 1.7)
	if is_instance_valid(lamp_target):
		lamp_target.position = Vector2(4, 4) if mobile_surface else Vector2(0, size.y * 0.22)
		lamp_target.size = Vector2(48, 48) if mobile_surface else Vector2(maxf(44, size.x * 0.24), maxf(44, size.y * 0.52))
	queue_redraw()

func _equipment_rect() -> Rect2:
	# Cropping production padding does not stretch the furniture. These regions
	# are shared by the visible prop, garment placement and animation targets.
	var source := Vector2(800, 580) if kind == "fold" or (kind == "dry" and drying_method == "flat") else Vector2(800, 820)
	return Fit.fit_rect(source, Rect2(size * Vector2(.02,.025), size * Vector2(.96,.95)))

func slot_rect(index: int) -> Rect2:
	var equipment := _equipment_rect()
	var count := maxi(1, capacity)
	var width := equipment.size.x * .84 / count
	var position := equipment.position + Vector2(equipment.size.x*.08 + width*index, equipment.size.y * (.66 if kind == "dry" and drying_method != "flat" else .72))
	return Rect2(position, Vector2(width - 2, equipment.size.y * (.23 if kind == "dry" else .14)))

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
	if kind in ["machine", "dry", "fold", "architecture"] and room_background:
		_draw_room()
	if kind == "architecture":
		return
	if kind == "machine":
		_draw_machine()
		return
	var wood := Color("#c7986d")
	if kind in ["dry", "fold"]:
		var equipment := _equipment_rect()
		var hanging := kind == "dry" and drying_method != "flat"
		var render := DRYING_RACK_RENDER if hanging else FOLDING_TABLE_RENDER
		var source := Rect2(100, 100, 800, 820) if hanging else Rect2(100, 210, 800, 580)
		draw_texture_rect_region(render, equipment, source)
		if hanging and is_instance_valid(garment):
			var top := Vector2(equipment.get_center().x, equipment.position.y + equipment.size.y * .055)
			var collar := Vector2(garment.get_rect().get_center().x, garment.position.y + 4)
			draw_line(top, collar, Color("#947858"), 2, true)
			draw_polyline(PackedVector2Array([collar, collar + Vector2(-20,12), collar + Vector2(20,12), collar]), Color("#b99a75"), 2, true)
		for index in range(capacity):
			var slot := slot_rect(index)
			if kind == "dry":
				if index < completed.size():
					var cloth := Fit.fit_rect(completed[index].get_size(), slot)
					# Each collar is attached to the lower rail, rather than floating.
					cloth.position.y = slot.position.y
					draw_texture_rect(completed[index], cloth, false)
			else:
				_box(slot, Color("#e8ddc8"), 5, Color("#c9bca4"))
				if index < completed.size():
					var tint := completed_colors[index] if index < completed_colors.size() else Design.PAPER
					_box(slot.grow(-4), tint.lightened(.15), 4)
		return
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

func _draw_room() -> void:
	var wall := Color("#e5e9dc") if kind == "dry" else Color("#e7ddd0") if kind == "fold" else Color("#dde8e3")
	_box(Rect2(Vector2.ZERO, size), wall, 20, Design.TILE_EDGE)
	var horizon := size.y * (0.58 if kind == "architecture" else 0.63)
	_box(Rect2(2, horizon, size.x - 4, size.y - horizon - 2), Color("#dec49e"), 14)
	for line in range(5):
		var y := horizon + line * size.y * .075
		draw_line(Vector2(4, y), Vector2(size.x - 4, y), Color("#cbae88"), 1, true)
	draw_line(Vector2(3, horizon), Vector2(size.x - 3, horizon), Color("#b99e7a"), 4, true)
	var window := Rect2(size * Vector2(.06,.06), size * Vector2(.22,.31))
	_box(window.grow(3), Design.PAPER, 14)
	_box(window, Color("#f2dda8") if kind == "dry" else Color("#c2dcdf"), 12)
	draw_line(Vector2(window.get_center().x,window.position.y), Vector2(window.get_center().x,window.end.y),Design.PAPER,3,true)
	draw_line(Vector2(window.position.x,window.get_center().y),Vector2(window.end.x,window.get_center().y),Design.PAPER,3,true)
	# A wall shelf belongs to the station; the foreground remains the touch surface.
	_box(Rect2(size.x*.64,size.y*.22,size.x*.29,5),Color("#b79a76"),2)
	for item in range(3):
		_box(Rect2(size.x*(.67+item*.08),size.y*.13,size.x*.055,size.y*.09),[Design.SAGE_LIGHT,Design.PAPER,Color("#d8b1a3")][item],3)

func _draw_machine() -> void:
	var render_area := Fit.fit_rect(Vector2(800, 840), Rect2(size.x*.01, 0, size.x*.98, size.y))
	draw_texture_rect_region(WASHER_RENDER, render_area, Rect2(100, 70, 800, 840))
	if running:
		var center := render_area.position + render_area.size * Vector2(.44,.58)
		var radius := render_area.size.x * .20
		var angle := Time.get_ticks_msec() * .0015
		draw_arc(center, radius, angle, angle + PI * 1.35, 30, Color("#b9d9c9"), 2, true)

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
