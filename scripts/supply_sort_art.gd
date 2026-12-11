extends Control

const PaperArt = preload("res://scripts/paper_laundry_art.gd")
const Cloth = preload("res://scripts/fold_cloth.gd")
const Design = preload("res://scripts/design_tokens.gd")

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

func _init(value: String = "shirt") -> void:
	kind = value
	custom_minimum_size = Vector2(56, 64)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

static func texture_for(item: String) -> Texture2D:
	match item:
		"shirt": return PaperArt.SHIRT
		"trousers": return PaperArt.JEANS
	return PaperArt.TOWEL

func _garment_rect() -> Rect2:
	var area := Rect2(Vector2.ZERO, size).grow(-8 if not on_shelf else -4)
	if on_shelf:
		area.size.y *= 0.79
	return Cloth.fit_rect(texture_for(kind).get_size(), area)

func garment_global_rect() -> Rect2:
	return get_global_transform() * _garment_rect()

func _draw() -> void:
	var frame := _garment_rect()
	if on_shelf:
		var sill := Rect2(4, size.y - 13, maxf(1, size.x - 8), 9)
		draw_rect(sill.grow(1), Color("#9a6c4e"))
		draw_texture_rect(PaperArt.TABLE, sill, false, Color("#e3bd97"))
		draw_line(sill.position + Vector2(0, 2), Vector2(sill.end.x, sill.position.y + 2), Color("#f1d3aa"), 1, true)
	if not piece_visible:
		return
	if on_shelf and not occupied:
		draw_texture_rect(texture_for(kind), frame, false, Color(0.88, 0.78, 0.69, 0.68))
		return
	draw_texture_rect(texture_for(kind), Rect2(frame.position + Vector2(1, 3), frame.size), false, Color(Design.INK, 0.20))
	draw_texture_rect(texture_for(kind), frame, false)
