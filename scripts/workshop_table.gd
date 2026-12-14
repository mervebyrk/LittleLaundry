extends Control

const Design = preload("res://scripts/design_tokens.gd")
const Art = preload("res://scripts/paper_laundry_art.gd")
const TEXTURE: Texture2D = preload("res://assets/art/storybook/table_v01.svg")

var decor_id := ""

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	var table_size := TEXTURE.get_size()
	table_size *= minf(size.x * 0.82 / table_size.x, size.y / table_size.y)
	var visible_height := 0.48
	var table := Rect2(Vector2((size.x - table_size.x) * 0.5, size.y - table_size.y * visible_height), table_size)
	draw_at(self, table, decor_id, visible_height)

static func draw_at(canvas: Control, table: Rect2, id: String, visible_height := 1.0) -> void:
	var crop := Vector2(1.0, visible_height)
	canvas.draw_texture_rect_region(TEXTURE, Rect2(table.position, table.size * crop), Rect2(Vector2.ZERO, TEXTURE.get_size() * crop))
	var prop := Art.WORKSHOP_DECOR.get(id) as Texture2D
	if prop == null or not table.has_area():
		return
	var prop_size := prop.get_size()
	prop_size *= minf(table.size.x * 0.64 / prop_size.x, table.size.y * 0.62 / prop_size.y)
	var contact := table.position + table.size * Vector2(0.50, 0.21)
	var box := Rect2(contact - prop_size * Vector2(0.50, 1.0), prop_size)
	canvas.draw_set_transform(contact, 0.0, Vector2(1.0, 0.14))
	canvas.draw_circle(Vector2.ZERO, prop_size.x * 0.34, Color(Design.INK, 0.20), true, -1.0, true)
	canvas.draw_set_transform(Vector2.ZERO)
	canvas.draw_texture_rect(prop, box, false)
