extends Control
# Shape and seams distinguish items without relying on colour.
const PaperArt = preload("res://scripts/paper_laundry_art.gd")
const Cloth = preload("res://scripts/fold_cloth.gd")

var kind := "shirt"
var on_shelf := false
func _init(value: String = "shirt") -> void:
	kind = value
	custom_minimum_size = Vector2(56, 64)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	var textures := {"shirt": PaperArt.SHIRT, "trousers": PaperArt.JEANS, "towel": PaperArt.TOWEL}
	var texture: Texture2D = textures.get(kind, PaperArt.TOWEL)
	var frame := Rect2(Vector2.ZERO, size).grow(-3)
	if on_shelf:
		frame.size.y = maxf(1, frame.size.y - 4)
		var sill := Rect2(frame.position + Vector2(3, frame.size.y - 3), Vector2(maxf(1, frame.size.x - 6), 7))
		draw_texture_rect(PaperArt.TABLE, sill, false)
		draw_line(sill.position + Vector2(0, 6), sill.end - Vector2(0, 1), Color("#936f58"), 1, true)
	draw_texture_rect(texture, Cloth.fit_rect(texture.get_size(), frame), false)
