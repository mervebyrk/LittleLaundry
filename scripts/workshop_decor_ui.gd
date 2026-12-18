extends RefCounted

const Economy = preload("res://scripts/economy_rules.gd")
const Art = preload("res://scripts/paper_laundry_art.gd")
const Table = preload("res://scripts/workshop_table.gd")
const Design = preload("res://scripts/design_tokens.gd")
const CatalogGoldUi = preload("res://scripts/catalog_gold_ui.gd")

static func render(ui) -> void:
	var state: Dictionary = ui.game.workshop_decor()
	var grid := GridContainer.new()
	var tight: bool = ui.page_layout.tight_landscape
	if ui.page_layout.wide:
		grid.columns = 3 if ui.get_viewport_rect().size.x >= 740.0 else 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 8 if tight else 10)
	ui.content.add_child(grid)
	var compact: bool = ui.page_layout.short_wide
	var icon_size := Vector2(72, 66)
	var card_height := 82.0
	if compact:
		icon_size = Vector2(48, 38) if tight else Vector2(60, 52)
		card_height = 58.0 if tight else 68.0
	for id in Economy.WORKSHOP_DECOR:
		var item: Dictionary = Economy.WORKSHOP_DECOR[id]
		var placed: bool = id == state.placed
		var status: String = ui.tr("%d altın") % item.price
		if state.owned.has(id):
			status = ui.tr("Masada") if placed else ui.tr("Sende")
		var art: TextureRect = ui._texture_rect(Art.WORKSHOP_DECOR[id], TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		art.custom_minimum_size = icon_size
		var caption: String = ui.tr(item.name)
		var card: Button = ui._choice_card(caption, status, Design.SELECTION_PAPER if placed else ui.PAPER, false, art)
		card.name = "DecorPreview_" + id
		card.custom_minimum_size.y = card_height
		card.accessibility_name = "%s · %s" % [caption, status]
		card.accessibility_description = ui.tr("Masada önizle")
		card.pressed.connect(open_preview.bind(ui, id))
		grid.add_child(card)

static func open_preview(ui, id: String, error := "") -> void:
	var item: Dictionary = Economy.WORKSHOP_DECOR[id]
	var state: Dictionary = ui.game.workshop_decor()
	var owned: bool = state.owned.has(id)
	var placed: bool = state.placed == id
	ui._open_modal(ui.tr(item.name))
	var tight: bool = ui.page_layout.tight_landscape
	if tight:
		ui.modal_stack.add_theme_constant_override("separation", 8)
	ui.modal_stack.add_child(ui._wrapping_label(ui.tr("Atölye masasını süsler."), 14, ui.MUTED))

	var preview: VBoxContainer = ui._paper_section(ui.modal_stack)
	var table := Table.new()
	table.name = "DecorTablePreview"
	table.decor_id = id
	table.custom_minimum_size.y = 96 if ui.get_viewport_rect().size.y < 450.0 else 142
	if tight:
		table.custom_minimum_size.y = 72
	preview.add_child(table)
	if owned:
		preview.add_child(ui._small_label(ui.tr("Masada") if placed else ui.tr("Sende"), 14, ui.INK, true))
	elif ui.game.coins < int(item.price):
		preview.add_child(ui._small_label(ui.tr("%d altın eksik") % (int(item.price) - ui.game.coins), 14, ui.RED, true))
	if not error.is_empty():
		preview.add_child(ui._wrapping_label(error, 13, ui.RED))

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	ui.modal_stack.add_child(row)
	var close: Button = ui._paper_segment(ui.tr("Kapat"), false)
	close.name = "DecorClose"
	close.size_flags_horizontal = Control.SIZE_FILL
	close.custom_minimum_size.x = Design.TOUCH_MIN
	close.autowrap_mode = TextServer.AUTOWRAP_OFF
	close.pressed.connect(ui.modal_overlay.hide)
	row.add_child(close)
	var action_text: String = ui.tr("Kaldır") if placed else ui.tr("Masaya koy")
	if not owned:
		action_text = ui.tr("Al · %d altın") % item.price
	var action: Button = ui._paper_action(action_text)
	action.name = "DecorRemove" if placed else ("DecorPlace" if owned else "DecorBuy")
	action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action.disabled = ui.game.save_blocked or (not owned and ui.game.coins < int(item.price))
	action.pressed.connect(_apply.bind(ui, id, owned, placed, weakref(action)))
	row.add_child(action)
	CatalogGoldUi.add_link(ui, ui.modal_stack, "decor", id, ui.tr(item.name))

static func _apply(ui, id: String, owned: bool, placed: bool, source: WeakRef) -> void:
	if ui.active_view != "decor" or not ui._live_purchase_source(source):
		return
	if owned:
		if placed and ui.game.workshop_decor().placed != id:
			return
		ui.game.place_workshop_decor("" if placed else id)
	else:
		ui.game.buy_workshop_decor(id)
	open_preview(ui, id)
