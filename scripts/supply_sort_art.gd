extends Control

const PaperArt = preload("res://scripts/paper_laundry_art.gd")
const Cloth = preload("res://scripts/fold_cloth.gd")
const Design = preload("res://scripts/design_tokens.gd")
const Surface = preload("res://scripts/side_job_surface_art.gd")
const SideJobTarget = preload("res://scripts/side_job_control.gd")
const PIECE_INSET := 7.0

var kind := "shirt"
var on_shelf := false
var piece_visible := true:
	set(value):
		piece_visible = value
		queue_redraw()
var occupied := false:
	set(value):
		occupied = value
		queue_redraw()
var settle := 1.0:
	set(value):
		settle = clampf(value, 0.0, 1.0)
		queue_redraw()

func _init(value: String = "shirt") -> void:
	kind = value
	custom_minimum_size = Vector2(56, 64)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

static func texture_for(item: String) -> Texture2D:
	match item:
		"shirt": return PaperArt.FOLDED_SHIRT
		"trousers": return PaperArt.FOLDED_DENIM
	return PaperArt.FOLDED_TOWEL

func _garment_rect() -> Rect2:
	var area := Rect2(Vector2.ZERO, size).grow(-5 if on_shelf else -PIECE_INSET)
	if on_shelf:
		area.size.y -= 8
	var frame := Cloth.fit_rect(texture_for(kind).get_size(), area)
	if on_shelf:
		frame.position.y = area.end.y - frame.size.y
	return frame

func garment_global_rect() -> Rect2:
	return get_global_transform() * _garment_rect()

static func drag_piece_rect(item: String, pointer: Vector2) -> Rect2:
	var extent := SideJobTarget.DRAG_PREVIEW_SIZE
	return Cloth.fit_rect(texture_for(item).get_size(), Rect2(pointer - extent * 0.5, extent).grow(-PIECE_INSET))

func _draw() -> void:
	var frame := _garment_rect()
	if on_shelf:
		_draw_cubby()
	if not piece_visible:
		return
	if on_shelf and not occupied:
		draw_texture_rect(texture_for(kind), frame, false, Color(0.76, 0.67, 0.62, 0.52))
		return
	var pressure := sin(PI * settle) * (1.0 - settle)
	var spread := frame.size.x * pressure * 0.10
	var compression := frame.size.y * pressure * 0.15
	frame = Rect2(frame.position + Vector2(-spread * 0.5, compression), frame.size + Vector2(spread, -compression))
	draw_texture_rect(texture_for(kind), frame, false)
	if on_shelf and settle > 0.58:
		var alpha := smoothstep(0.58, 1.0, settle)
		var center := Vector2(size.x - 10, 10)
		draw_circle(center, 7, Color(Design.GREEN_DARK, alpha), true, -1.0, true)
		draw_polyline(PackedVector2Array([center + Vector2(-3, 0), center + Vector2(-1, 2), center + Vector2(3, -2)]), Color(Design.PAPER, alpha), 1.6, true)

func _draw_cubby() -> void:
	var recess := Rect2(1, 1, maxf(1, size.x - 2), maxf(1, size.y - 7))
	var tint := Color("#e8dbc2")
	if kind == "towel":
		tint = Color("#dfe2c9")
	elif kind == "trousers":
		tint = Color("#dbdadd")
	Surface.draw_linen(self, recess, 6, tint)
	draw_line(recess.position + Vector2(3, 3), Vector2(recess.end.x - 3, recess.position.y + 3), Color(Design.INK, 0.16), 4, true)
	var sill := Rect2(1, size.y - 10, maxf(1, size.x - 2), 9)
	draw_rect(sill.grow(1), Color("#956c53"))
	draw_texture_rect_region(PaperArt.TABLE, sill, Rect2(PaperArt.TABLE.get_size() * Vector2(0.1, 0.42), PaperArt.TABLE.get_size() * Vector2(0.82, 0.08)), Color("#e2c19f"))
	draw_line(sill.position + Vector2(0, 2), Vector2(sill.end.x, sill.position.y + 2), Color("#f1d3aa"), 1, true)
