extends Control

signal product_chosen(id: String)
signal apply_requested
signal dismissed
const D = preload("res://scripts/design_tokens.gd")
var reduced_motion := false
var _card: PanelContainer
var _grid: GridContainer
var _title: Label
var _note: Label
var _apply: Button
var _scroll: ScrollContainer
var _tween: Tween
var _safe_bottom := 0.0
var _return_focus: Control

func _ready() -> void:
	name = "ProductChoiceSheet"
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 25
	var shade := Button.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for state in ["normal", "hover", "pressed", "focus"]:
		shade.add_theme_stylebox_override(state, _style(Color(0.25, 0.20, 0.22, 0.36), 0))
	shade.pressed.connect(func() -> void: dismissed.emit())
	add_child(shade)
	_card = PanelContainer.new()
	_card.name = "ProductSheetPanel"
	_card.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_card.add_theme_stylebox_override("panel", _style(D.PAPER, 28, 16))
	add_child(_card)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 10)
	_card.add_child(stack)
	var handle := HSeparator.new()
	handle.custom_minimum_size = Vector2(40, 4)
	handle.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	stack.add_child(handle)
	var row := HBoxContainer.new()
	stack.add_child(row)
	var title := Label.new()
	_title = title
	title.text = tr("Ürünü seç")
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", D.INK)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(title)
	var close := _button("×", D.CREAM, D.INK)
	close.name = "CloseProductSheet"
	close.custom_minimum_size = Vector2(48, 48)
	close.pressed.connect(func() -> void: dismissed.emit())
	row.add_child(close)
	_scroll = ScrollContainer.new()
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.columns = 3
	_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_grid.add_theme_constant_override("h_separation", 8)
	_grid.add_theme_constant_override("v_separation", 8)
	_scroll.add_child(_grid)
	_note = Label.new()
	_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_note.add_theme_font_size_override("font_size", 12)
	_note.add_theme_color_override("font_color", D.GREEN_DARK)
	stack.add_child(_note)
	_apply = _button(tr("Uygula · 1 doz"), D.GREEN, Color.WHITE)
	_apply.name = "SheetApplyProduct"
	_apply.pressed.connect(func() -> void: apply_requested.emit())
	stack.add_child(_apply)
	resized.connect(_fit)
	hide()

func present(options: Array[Dictionary], note: String, can_apply: bool, safe_bottom: float) -> void:
	var already_open := visible
	_title.text = tr("Ürünü seç")
	_apply.text = tr("Uygula · 1 doz")
	_safe_bottom = safe_bottom
	for child in _grid.get_children():
		_grid.remove_child(child)
		child.queue_free()
	for option in options:
		var selected: bool = option.selected
		var tile := _button("", Color("#eff7ed") if selected else D.PAPER, D.INK)
		tile.name = "SheetProduct_" + str(option.id)
		tile.custom_minimum_size = Vector2(0, 146)
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var edge := _style(Color("#eff7ed") if selected else D.PAPER, 18, 7)
		edge.border_color = D.GREEN if selected else D.TILE_EDGE
		edge.set_border_width_all(2 if selected else 1)
		tile.add_theme_stylebox_override("normal", edge)
		var box := VBoxContainer.new()
		box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		box.offset_left = 8; box.offset_right = -8; box.offset_top = 7; box.offset_bottom = -7
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(box)
		var image := TextureRect.new()
		image.texture = option.texture
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		image.custom_minimum_size.y = 78
		image.size_flags_vertical = Control.SIZE_EXPAND_FILL
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(image)
		for line in [str(option.name), tr("%d doz") % int(option.stock) if int(option.stock) > 0 else tr("BİTTİ")]:
			var label := Label.new()
			label.text = line
			label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			label.add_theme_color_override("font_color", D.INK)
			label.add_theme_font_size_override("font_size", 12)
			label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_child(label)
		tile.pressed.connect(func() -> void: product_chosen.emit(str(option.id)))
		_grid.add_child(tile)
	_note.text = note
	_apply.disabled = not can_apply
	if not already_open:
		_return_focus = get_viewport().gui_get_focus_owner()
		_scroll.scroll_vertical = 0
	show()
	_fit()
	if not already_open and not reduced_motion:
		if _tween: _tween.kill()
		var resting_top := _card.offset_top
		_card.offset_top += 50
		_card.modulate.a = 0.0
		_tween = create_tween().set_parallel(true)
		_tween.tween_property(_card, "offset_top", resting_top, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		_tween.tween_property(_card, "modulate:a", 1.0, 0.18)

func dismiss() -> void:
	if _tween: _tween.kill()
	hide()
	_card.modulate.a = 1.0
	if is_instance_valid(_return_focus) and _return_focus.is_visible_in_tree():
		_return_focus.grab_focus()

func _fit() -> void:
	if _card == null: return
	var width := minf(600, size.x)
	var height := minf(460, size.y * 0.58) if size.y >= size.x else minf(360, size.y - 20)
	height = minf(size.y - 16 - _safe_bottom, maxf(360, height))
	_card.offset_left = -width * 0.5
	_card.offset_right = width * 0.5
	_card.offset_top = -height - _safe_bottom
	_card.offset_bottom = -_safe_bottom

func _unhandled_key_input(event: InputEvent) -> void:
	if visible and event.is_action_pressed("ui_cancel"):
		dismissed.emit()
		get_viewport().set_input_as_handled()

func _button(text: String, color: Color, ink: Color) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size.y = 50
	for state in ["normal", "hover", "pressed", "disabled"]:
		button.add_theme_stylebox_override(state, _style(color.darkened(0.06) if state == "pressed" else color, 16, 8))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(state, D.readable_ink(color.darkened(0.06) if state in ["font_pressed_color", "font_hover_pressed_color"] else color, ink))
	button.add_theme_color_override("font_disabled_color", D.readable_ink(color, D.INK))
	return button

func _style(color: Color, radius: int, padding := 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.content_margin_left = padding; style.content_margin_right = padding
	style.content_margin_top = padding; style.content_margin_bottom = padding
	return style
