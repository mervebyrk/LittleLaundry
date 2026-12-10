extends Control
# Shape and seams distinguish items without relying on colour.
const PaperArt = preload("res://scripts/paper_laundry_art.gd")
const Cloth = preload("res://scripts/fold_cloth.gd")

var kind := "shirt"
func _init(value: String = "shirt") -> void:
	kind = value
	custom_minimum_size = Vector2(56, 64)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
func _draw() -> void:
	var textures := {"shirt": PaperArt.SHIRT, "trousers": PaperArt.JEANS, "towel": PaperArt.TOWEL}
	var texture: Texture2D = textures.get(kind, PaperArt.TOWEL)
	draw_texture_rect(texture, Cloth.fit_rect(texture.get_size(), Rect2(Vector2.ZERO, size).grow(-3)), false)
