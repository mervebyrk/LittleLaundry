extends RefCounted
# Presentation reads the final receipt; it never calculates or grants a reward.
static func render(ui) -> void:
	var notice: Dictionary = ui.game.pending_chapter_notice()
	var result: Dictionary = ui.game.order_reward_result()
	var goal: Dictionary = ui.game.order_goal_result()
	var payment: int = int(result.gross) if not result.is_empty() else ui.game.last_payment
	payment += int(goal.get("paid_bonus", 0))
	var paid: bool = payment > 0
	var compact: bool = ui.get_viewport_rect().size.y < 640
	var tight: bool = ui.page_layout.tight_landscape
	var panel := PanelContainer.new()
	panel.name = "DeliveryResultCard"
	var inset := 6 if tight else (10 if compact else 14)
	panel.add_theme_stylebox_override("panel", ui._paper_panel_style(16, inset))
	ui.content.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 4 if tight else (6 if compact else 8))
	panel.add_child(stack)
	var heading: String = ui.tr("Eline sağlık!") if paid else ui.tr("Bu sefer kazanç yok")
	if not notice.is_empty():
		heading = ui.tr("Bütün bölümler tamamlandı!") if notice.finished else ui.tr("Yeni bölüm açıldı!")
	var title: Label = ui._wrapping_label(heading,18 if tight else (22 if compact else 27),ui.INK)
	title.name = "DeliveryResultTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font",ui.display_font)
	stack.add_child(title)

	var result_row := BoxContainer.new()
	result_row.vertical = not ui.page_layout.wide
	result_row.add_theme_constant_override("separation", 6 if compact else 10)
	stack.add_child(result_row)
	if ui.game.last_delivery_accepted:
		_folded_delivery(ui, result_row, compact, tight)
	var details_column := VBoxContainer.new()
	details_column.alignment = BoxContainer.ALIGNMENT_CENTER
	details_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	details_column.add_theme_constant_override("separation", 4)
	result_row.add_child(details_column)
	var reward := HBoxContainer.new()
	reward.alignment = BoxContainer.ALIGNMENT_CENTER
	reward.add_theme_constant_override("separation",8)
	reward.add_child(ui.UiIcon.new("coin",ui.GOLD,28))
	var gold: Label = ui._small_label(("+%d" % payment) if paid else "0",25 if tight else (32 if compact else 38),ui.GREEN if paid else ui.RED,true)
	gold.name = "DeliveryResultGold"
	gold.accessibility_name = ui.tr("%d altın") % payment
	gold.size_flags_horizontal = Control.SIZE_FILL
	gold.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reward.add_child(gold)
	details_column.add_child(reward)
	var progress: Dictionary = ui.game.chapter_summary(ui.settings.language)
	var chapter_text: String = ui.tr("Bölüm %d · %s") % [progress.index+1,progress.title]
	if not notice.is_empty() and notice.finished:
		chapter_text = ui.tr("Serbest oyun")
	elif notice.is_empty():
		chapter_text = ui.tr("Bölüm %d · %d/%d hedef") % [progress.index+1,progress.completed,progress.total]
	var chapter: Label = ui._wrapping_label(chapter_text,14,ui.INK)
	chapter.name = "DeliveryResultChapter"
	chapter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	details_column.add_child(chapter)
	ui.OrderGoalUi.add_result(ui, stack, goal)
	if ui.game.delivery_credit_for_mastery():
		var count: int = ui.game.recipe_delivery_count(ui.GameState.MASTERY_RECIPE)
		var target: int = ui.GameState.MASTERY_DELIVERIES
		var row: HBoxContainer = ui._receipt_row(ui.tr("Kahve tarifi"), ui.tr("Teslim ustalığı") if count == target else ui.tr("%d/%d teslim") % [count, target], ui.GREEN)
		row.name = "DeliveryRecipeMastery"
		stack.add_child(row)
	if not notice.is_empty() and not notice.finished:
		if ui.game.legacy_free_play:
			_preview(ui, stack, int(notice.index), compact, ui.tr("Bu bölümde açılanlar"))
		else:
			_next_order_preview(ui, stack, progress)
	if notice.is_empty() and progress.total > 0:
		var bar := ProgressBar.new()
		bar.name = "DeliveryChapterProgress"
		bar.custom_minimum_size.y = 12
		bar.show_percentage = false
		bar.max_value = progress.total
		bar.value = progress.completed
		bar.add_theme_stylebox_override("background",ui._panel_style(ui.CARD,6,Color.TRANSPARENT,0,0,0))
		bar.add_theme_stylebox_override("fill",ui._panel_style(ui.GREEN,6,Color.TRANSPARENT,0,0,0))
		bar.accessibility_name = chapter_text
		stack.add_child(bar)
	if ui.page_layout.compact_work:
		ui.task_dock.add_theme_stylebox_override("panel", ui._paper_panel_style(12, 8))
	if ui.game.hearts <= 0:
		var waiting: Label = ui._wrapping_label(ui.tr("Canın yenileniyor"),13,ui.MUTED)
		waiting.name = "DeliveryLifeWait"
		ui.task_actions.add_child(waiting)
	var label: String = ui.tr("Devam et") if not notice.is_empty() else ui.tr("Yeni sipariş")
	if ui.game.hearts <= 0: label = ui.tr("Ana ekrana dön")
	var actions := HBoxContainer.new()
	actions.name = "DeliveryActions"
	actions.add_theme_constant_override("separation", ui._ui_size(8))
	ui.task_actions.add_child(actions)
	var next: Button = ui._primary(label,ui._continue_delivery.bind(str(ui.game.order_job_id),ui.WorkFlowUi.action_context(ui)))
	next.disabled = ui.game.save_blocked
	next.name = "ChapterUnlockContinue" if not notice.is_empty() else "DeliveryContinue"
	next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next.reparent(actions, false)

	var details := Button.new()
	details.name = "ReceiptEconomy"
	details.text = ui.tr("Fiş")
	details.accessibility_name = ui.tr("Fiş ayrıntıları")
	var primary_style := next.get_theme_stylebox("normal") as StyleBoxFlat
	ui._style_button(details, ui.Design.CREAM, ui.INK, ui.Design.TRAY_WOOD, primary_style.corner_radius_top_left, 10)
	details.custom_minimum_size.x = ui._ui_size(60)
	details.pressed.connect(ui._open_order_economy.bind(str(ui.game.order_job_id)))
	actions.add_child(details)

	var horizontal_padding: int = ui._ui_size(10)
	var vertical_padding: int = ui._ui_size(8)
	for button in [next, details]:
		for state in ["normal", "hover", "pressed", "disabled"]:
			var style := button.get_theme_stylebox(state) as StyleBoxFlat
			style.content_margin_left = horizontal_padding
			style.content_margin_right = horizontal_padding
			style.content_margin_top = vertical_padding
			style.content_margin_bottom = vertical_padding
			if state != "disabled":
				style.set_border_width_all(2)

# Use the last pose of the actual pieces. The display never changes quality or
# reward and does not recreate a fold action.
static func _folded_delivery(ui, parent: Container, compact: bool, tight: bool) -> void:
	var garments: Array[Dictionary] = ui.game.active_garments()
	if garments.is_empty():
		return
	var tray := PanelContainer.new()
	tray.name = "DeliveryFoldedPieces"
	var visible_count := mini(garments.size(), 3)
	var wide: bool = ui.page_layout.wide
	tray.size_flags_horizontal = Control.SIZE_EXPAND_FILL if wide else Control.SIZE_SHRINK_CENTER
	var tray_width := (96 if tight else 112) if wide else maxi(144, visible_count * 68)
	tray.custom_minimum_size = Vector2(tray_width, 70 if tight else (88 if compact else 132))
	tray.add_theme_stylebox_override("panel", ui._panel_style(ui.Design.TABLE_WOOD.lightened(0.14), 14, ui.Design.TRAY_WOOD, 1, 9, 4))
	var pieces := HBoxContainer.new()
	pieces.alignment = BoxContainer.ALIGNMENT_CENTER
	pieces.add_theme_constant_override("separation", 3 if tight else 8)
	tray.add_child(pieces)
	parent.add_child(tray)

	for index in range(visible_count):
		var garment := garments[index]
		var cloth := ui.FoldCloth.new() as Control
		cloth.name = "DeliveryFoldedPiece_%d" % index
		cloth.accessibility_name = ui.tr(garment.name)
		cloth.garment_id = garment.id
		cloth.texture = ui._garment_texture(garment.name)
		cloth.sequence = garment.fold
		cloth.completed_folds = garment.fold.size()
		cloth.frame_folded = true
		cloth.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pieces.add_child(cloth)

static func _next_order_preview(ui, parent: VBoxContainer, progress: Dictionary) -> void:
	var target: Dictionary = ui.game.ChapterProgression.next_order_objective(progress)
	if target.is_empty():
		return
	var remaining: int = target.required - target.completed
	var caption: Label = ui._wrapping_label(ui.tr("Sıradaki sipariş · Kalan teslim: %d") % remaining, 12, ui.MUTED)
	caption.name = "DeliveryNextOrderCaption"
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(caption)
	var goal: Label = ui._wrapping_label(target.text, 15, ui.INK)
	goal.name = "DeliveryNextOrderGoal"
	goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(goal)

static func _preview(ui, parent: VBoxContainer, index: int, compact: bool, caption: String = "") -> void:
	if not caption.is_empty():
		var label: Label = ui._small_label(caption,13,ui.MUTED,true)
		label.name = "DeliveryUnlockCaption"
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		parent.add_child(label)
	var chapter: Dictionary = ui.game.ChapterProgression.CHAPTERS[index]
	var items: Array[Dictionary] = []
	for id in chapter.garments:
		var garment: Dictionary = ui.StainCatalog.garment(id)
		items.append({"label":ui.tr(garment.name),"texture":ui._garment_texture(garment.name)})
	for key in chapter.recipes:
		var recipe: Dictionary = ui.StainCatalog.variant(key.get_slice(":",0),key.get_slice(":",1))
		items.append({"label":ui.tr(recipe.name),"texture":ui._stain_overlay_texture(recipe.id)})
	var grid := GridContainer.new()
	grid.name = "DeliveryUnlockPreview"
	grid.columns = mini(3,items.size()) if not items.is_empty() else 1
	grid.add_theme_constant_override("h_separation",8)
	parent.add_child(grid)
	for item_index in range(mini(3,items.size())):
		var tile := PanelContainer.new()
		tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tile.add_theme_stylebox_override("panel",ui._panel_style(ui.CARD,14,Color.TRANSPARENT,0,6,6))
		grid.add_child(tile)
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation",4)
		tile.add_child(stack)
		var image: TextureRect = ui._texture_rect(items[item_index].texture,TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		image.custom_minimum_size.y = 40 if compact else 58
		stack.add_child(image)
		var name_label: Label = ui._wrapping_label(items[item_index].label,12,ui.INK)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(name_label)
	if items.size() > 3:
		var more: Label = ui._wrapping_label(ui.tr("+%d içerik") % (items.size()-3),12,ui.MUTED)
		more.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		parent.add_child(more)
