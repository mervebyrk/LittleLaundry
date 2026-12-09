extends RefCounted
const ROOTS := ["home","workshop","atlas"]
static func section(view: String) -> String:
	return "workshop" if view in ["workshop","closet","room","store"] else ("atlas" if view == "atlas" else "home")
static func render(ui) -> void:
	var extent: Vector2 = ui.get_viewport_rect().size
	var short_wide: bool = ui.page_layout.short_wide
	ui.nav_dock.size_flags_horizontal = Control.SIZE_SHRINK_CENTER if short_wide else Control.SIZE_FILL
	var art := {"home":ui.HOME_NAV_ROOM,"workshop":ui.HOME_NAV_CABINET,"atlas":ui.HOME_NAV_BOOK}
	var names := {"home":"İşler","workshop":"Atölye","atlas":"Kitap"}
	for id in ui.nav_buttons:
		var button: Button = ui.nav_buttons[id]
		button.visible = id in ROOTS
		button.disabled = not ui._view_unlocked(id)
		if not button.visible: continue
		ui._clear(button)
		button.text = ""
		button.name = "Nav_"+id
		button.custom_minimum_size = Vector2(ui.page_layout.tab_width, ui.page_layout.tab_height)
		var selected: bool = section(ui.active_view) == id
		ui._style_button(button, ui.SAGE_LIGHT if selected else ui.PAPER, ui.INK, ui.GREEN if selected else ui.TILE_EDGE, 12)
		button.tooltip_text = ui.tr(names[id])
		button.accessibility_name = ui.tr(names[id])
		button.accessibility_description = ui.tr("Seçili") if selected else ""
		var stack := VBoxContainer.new()
		stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		stack.offset_top = 3
		stack.offset_bottom = -3
		stack.alignment = BoxContainer.ALIGNMENT_CENTER
		stack.add_theme_constant_override("separation",0)
		button.add_child(stack)
		var image := TextureRect.new()
		image.texture = art[id]
		image.custom_minimum_size = Vector2(0, 21 if short_wide else (26 if extent.y < 640 else 31))
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		stack.add_child(image)
		var label: Label = ui._small_label(ui.tr(names[id]),13,ui.GREEN if selected else ui.INK,true)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(label)
		ui._ignore_mouse(stack)
	ui.nav_row.visible = ui.active_view in ["home","workshop","atlas","closet","room","store"]
	ui.nav_dock.visible = ui.nav_row.visible

static func workshop(ui) -> void:
	var items := [
		["closet","WorkshopProducts","Ürünler","Stok ve paketler",ui.PaperArt.GLYCERIN],
		["room","WorkshopEquipment","Ekipman","Kapasite ve kiralama",ui.PaperArt.WASHER],
		["store","WorkshopGold","Altın al","İsteğe bağlı altın paketleri.",null],
	]
	for item in items:
		var unlocked: bool = ui._view_unlocked(str(item[0]))
		var icon: Control
		if item[4] != null:
			icon = ui._texture_rect(item[4],TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
			icon.custom_minimum_size = Vector2(58, 64)
		else: icon = ui.UiIcon.new("coin",ui.GOLD,38)
		var note: String = ui.tr(str(item[3])) if unlocked else ui.tr("İki sipariş tesliminden sonra açılır.")
		var card: Button = ui._choice_card(ui.tr(str(item[2])), note, ui.PAPER, false, icon)
		card.custom_minimum_size.y = 86
		card.name = str(item[1])
		card.disabled = not unlocked
		card.pressed.connect(ui._set_active_view.bind(str(item[0])))
		ui.content.add_child(card)
