class_name DraggableGarment
extends Button

var payload: Dictionary = {}

func _ready() -> void:
	mouse_default_cursor_shape = Control.CURSOR_DRAG

func _get_drag_data(_at_position: Vector2) -> Variant:
	if payload.is_empty():
		return null
	var preview := Label.new()
	preview.text = text
	preview.add_theme_font_size_override("font_size", 15)
	preview.add_theme_color_override("font_color", Color("#4c4a43"))
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#fff6dc")
	style.corner_radius_top_left = 12
	style.corner_radius_top_right = 12
	style.corner_radius_bottom_left = 12
	style.corner_radius_bottom_right = 12
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	preview.add_theme_stylebox_override("normal", style)
	set_drag_preview(preview)
	return payload.duplicate(true)

