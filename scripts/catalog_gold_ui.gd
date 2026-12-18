extends RefCounted

static func add_link(ui, parent: Node, kind: String, id: String, title: String) -> void:
	var quote: Dictionary = ui.game.workshop_item_quote(kind, id)
	if quote.is_empty() or quote.missing == 0:
		return
	var button: Button = ui._paper_segment(ui.tr("Altın paketlerine bak"), false)
	button.name = "CatalogGold_" + id
	button.accessibility_description = ui.tr("%d altın eksik") % quote.missing
	if parent is HBoxContainer:
		button.autowrap_mode = TextServer.AUTOWRAP_OFF
		button.add_theme_font_size_override("font_size", 13)
		button.custom_minimum_size.y = 48
	button.pressed.connect(ui._open_catalog_gold.bind(kind, id, title, weakref(button), ui.modal_generation))
	parent.add_child(button)

static func render(ui, quote: Dictionary) -> void:
	ui._open_modal(ui.tr("Altın paketleri"), false, true)
	var compact: bool = ui.page_layout.short_wide
	ui.modal_stack.add_theme_constant_override("separation", 6 if compact else 8)
	if compact:
		var modal_card: PanelContainer = ui.modal_scroll.get_parent()
		modal_card.add_theme_stylebox_override("panel", ui._paper_panel_style(16, 12))
		ui._fit_modal_to_screen()
	if ui.monetization.mock_mode and not compact:
		_line(ui, ui.modal_stack, "CatalogGoldTestNotice", ui.tr("Test fiyatları · Gerçek ödeme alınmaz."), ui.MUTED)
	var body: BoxContainer = HBoxContainer.new() if compact else VBoxContainer.new()
	body.add_theme_constant_override("separation", 8)
	ui.modal_stack.add_child(body)
	var target: VBoxContainer = ui._paper_section(body)
	if compact:
		(target.get_parent() as Control).custom_minimum_size.x = 134
		(target.get_parent() as Control).size_flags_horizontal = Control.SIZE_FILL
	var heading: Label = ui._paper_heading(ui.catalog_gold_target.title, 17)
	heading.name = "CatalogGoldTarget"
	target.add_child(heading)
	_line(ui, target, "CatalogGoldCost", ui.tr("%d altın · Bakiye %d") % [quote.price, quote.balance], ui.INK)
	_line(ui, target, "CatalogGoldMissing", ui.tr("%d altın eksik") % quote.missing, ui.RED)
	var offers := HBoxContainer.new()
	offers.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	offers.add_theme_constant_override("separation", 6)
	body.add_child(offers)
	for id in ui.MonetizationService.NEW_PURCHASE_IDS:
		ui._render_gold_offer(offers, id, quote)
	var notes: VBoxContainer = ui.modal_stack
	var footer: HBoxContainer
	if compact:
		footer = HBoxContainer.new()
		footer.add_theme_constant_override("separation", 8)
		ui.modal_stack.add_child(footer)
		notes = VBoxContainer.new()
		notes.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		notes.alignment = BoxContainer.ALIGNMENT_CENTER
		notes.add_theme_constant_override("separation", 2)
		footer.add_child(notes)
		if ui.monetization.mock_mode:
			_line(ui, notes, "CatalogGoldTestNotice", ui.tr("Test fiyatları · Gerçek ödeme alınmaz."), ui.MUTED)
	if not ui.monetization.store_available:
		_line(ui, notes, "CatalogGoldUnavailable", ui.tr("Mağaza şu an kullanılamıyor."), ui.MUTED)
	_line(ui, notes, "CatalogGoldTerms", ui.tr("Altın bakiyende kalır. Öğe alımı ayrı yapılır."), ui.MUTED)
	_add_back(ui, footer)

static func wait_for_checkout(ui) -> void:
	ui._open_modal(ui.tr("Altın paketleri"), false, true)
	_line(ui, ui.modal_stack, "CatalogGoldPending", ui.tr("Mağazadan işlem sonucu bekleniyor."), ui.INK)
	_add_back(ui)

static func _line(ui, parent: Node, id: String, message: String, color: Color) -> void:
	var label: Label = ui._wrapping_label(message, 13, color)
	label.name = id
	parent.add_child(label)

static func _add_back(ui, parent: HBoxContainer = null) -> void:
	var back: Button = ui._paper_segment(ui.tr("Seçimine dön"), false)
	back.name = "CatalogGoldBack"
	back.custom_minimum_size.y = 48
	back.pressed.connect(ui._close_catalog_gold.bind(ui.modal_generation))
	if parent == null:
		ui.modal_stack.add_child(back)
	else:
		back.autowrap_mode = TextServer.AUTOWRAP_OFF
		back.size_flags_horizontal = Control.SIZE_FILL
		parent.add_child(back)
