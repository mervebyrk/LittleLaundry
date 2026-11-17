extends RefCounted
# Presentation reads the final receipt; it never calculates or grants a reward.
static func render(ui) -> void:
	var notice: Dictionary = ui.game.pending_chapter_notice()
	var result: Dictionary = ui.game.order_reward_result()
	var payment: int = int(result.gross) if not result.is_empty() else ui.game.last_payment
	var paid: bool = payment > 0
	var compact: bool = ui.get_viewport_rect().size.y < 640
	var panel := PanelContainer.new()
	panel.name = "DeliveryResultCard"
	panel.add_theme_stylebox_override("panel",ui._panel_style(ui.PAPER,24,ui.TILE_EDGE,1,16,14))
	ui.content.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation",8)
	panel.add_child(stack)
	var heading: String = ui.tr("Eline sağlık!") if paid else ui.tr("Bu sefer kazanç yok")
	if not notice.is_empty():
		heading = ui.tr("Bütün bölümler tamamlandı!") if notice.finished else ui.tr("Yeni bölüm açıldı!")
	var title: Label = ui._wrapping_label(heading,22 if compact else 27,ui.INK)
	title.name = "DeliveryResultTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font",ui.title_font)
	stack.add_child(title)
	var reward := HBoxContainer.new()
	reward.alignment = BoxContainer.ALIGNMENT_CENTER
	reward.add_theme_constant_override("separation",8)
	reward.add_child(ui.UiIcon.new("coin",ui.GOLD,28))
	var gold: Label = ui._small_label(ui.tr("%d altın") % payment,32 if compact else 38,ui.GREEN if paid else ui.RED,true)
	gold.name = "DeliveryResultGold"
	gold.size_flags_horizontal = Control.SIZE_FILL
	gold.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reward.add_child(gold)
	stack.add_child(reward)
	var paid_note: Label = ui._wrapping_label(ui.tr("Kazancın altınlarına eklendi.") if paid else ui.tr("Ödeme yapılmadı."),12,ui.MUTED)
	paid_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(paid_note)
	var objectives: Array[Dictionary] = ui.game.delivery_objectives(ui.settings.language)
	if not objectives.is_empty():
		var first: Dictionary = objectives[0]
		var text: String = ("✓ " if first.completed >= first.required else "↗ ") + str(first.text) + " · %d/%d" % [first.completed,first.required]
		if objectives.size() > 1: text += "\n" + ui.tr("+%d hedef daha") % (objectives.size()-1)
		var objective: Label = ui._wrapping_label(text,12,ui.GREEN)
		objective.name = "DeliveryResultObjective"
		objective.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(objective)
	var progress: Dictionary = ui.game.chapter_summary(ui.settings.language)
	var chapter_text: String = ui.tr("Bölüm %d · %s") % [progress.index+1,progress.title]
	if not notice.is_empty() and notice.finished:
		chapter_text = ui.tr("Açık içeriklerle tekrar sipariş yapabilirsin.")
	elif notice.is_empty():
		chapter_text = ui.tr("Bölüm %d · %d/%d hedef") % [progress.index+1,progress.completed,progress.total]
	var chapter: Label = ui._wrapping_label(chapter_text,14,ui.INK)
	chapter.name = "DeliveryResultChapter"
	chapter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(chapter)
	if not notice.is_empty() and not notice.finished: _preview(ui,stack,int(notice.index),compact)
	# The independent dock stays outside the body's scroll viewport.
	var details: Button = ui._button(ui.tr("Fiş ayrıntıları"),ui.CARD)
	details.name = "ReceiptEconomy"
	details.pressed.connect(ui._open_order_economy.bind(str(ui.game.order_job_id)))
	ui.task_actions.add_child(details)
	if ui.game.hearts <= 0:
		var timer: Label = ui._wrapping_label("",13,ui.MUTED)
		timer.name = "DeliveryLifeWait"
		ui.task_actions.add_child(timer)
		var remaining: int = ui.game.seconds_until_next_life()
		var prefix: String = ui.tr("Ücretsiz can: ")
		timer.text = prefix+ui._format_duration(remaining)
		ui.countdowns.append({"label":timer,"ends_at":int(Time.get_unix_time_from_system())+remaining,"prefix":prefix})
	var label: String = ui.tr("Devam et") if not notice.is_empty() else ui.tr("Yeni sipariş")
	if ui.game.hearts <= 0: label = ui.tr("Çamaşırhaneye dön")
	var next: Button = ui._primary(label,ui._continue_delivery.bind(str(ui.game.order_job_id),ui.WorkFlowUi.action_context(ui)))
	next.disabled = ui.game.save_blocked
	next.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	next.name = "ChapterUnlockContinue" if not notice.is_empty() else "DeliveryContinue"

static func _preview(ui, parent: VBoxContainer, index: int, compact: bool) -> void:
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
