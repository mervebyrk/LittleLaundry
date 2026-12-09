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
	var texture: Texture2D = PaperArt.SHIRT if kind == "shirt" else (PaperArt.JEANS if kind == "trousers" else null)
	if texture != null:
		draw_texture_rect(texture, Cloth.fit_rect(texture.get_size(), Rect2(Vector2.ZERO, size).grow(-3)), false)
		return
	var scale_factor := minf(size.x / 80.0, size.y / 80.0)
	draw_set_transform((size - Vector2(80, 80) * scale_factor) * 0.5, 0, Vector2.ONE * scale_factor)
	var towel := StyleBoxFlat.new()
	towel.bg_color = Color("#f4e2ba")
	towel.border_color = Color("#79503d")
	towel.set_border_width_all(2)
	towel.set_corner_radius_all(7)
	draw_style_box(towel, Rect2(14, 13, 54, 54))
	for y in [25, 30, 52, 57]:
		draw_line(Vector2(18, y), Vector2(64, y), Color("#80915c"), 2, true)
