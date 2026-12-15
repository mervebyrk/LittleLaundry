extends RefCounted
# Read-only presentation of the accepted backend snapshot. No local pricing.
static func summary(ui, compact := false) -> String:
	var quote: Dictionary = ui.game.order_reward_quote()
	var pattern: String = ui.tr("En fazla %d altın · Kaliteye bağlı") if quote.source == "accepted" else ui.tr("Tahmini: %d altın · Kaliteye bağlı")
	if compact:
		pattern = ui.tr("En fazla %d altın") if quote.source == "accepted" else ui.tr("Tahmini %d altın")
	return pattern % int(quote.maximum_gross)

static func add_chip(ui, parent: Control) -> void:
	var quote: Dictionary = ui.game.order_reward_quote()
	var chip: Button = ui._button("",ui.PAPER)
	chip.name = "OrderRewardQuote"
	var compact: bool = ui.page_layout.tight_landscape
	var width := 68 if compact else 120
	chip.custom_minimum_size = Vector2(width,ui.Design.TOUCH_MIN)
	chip.size_flags_horizontal = Control.SIZE_SHRINK_END
	chip.tooltip_text = summary(ui)
	chip.accessibility_name = chip.tooltip_text
	parent.add_child(chip)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8
	row.offset_right = -8
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",5)
	chip.add_child(row)
	row.add_child(ui.UiIcon.new("coin",ui.GOLD,15))
	var amount := str(int(quote.maximum_gross))
	if not compact:
		amount = (ui.tr("En fazla %d") if quote.source == "accepted" else ui.tr("Tahmini %d")) % int(quote.maximum_gross)
	var label: Label = ui._small_label(amount,12,ui.INK,true)
	row.add_child(label)
	row.minimum_size_changed.connect(func() -> void: chip.custom_minimum_size.x = maxf(width,row.get_combined_minimum_size().x+16))
	ui._ignore_mouse(row)
	chip.pressed.connect(open.bind(ui,str(quote.job_id),weakref(chip)))

static func open(ui, expected_job_id: String, source: WeakRef) -> void:
	var button = source.get_ref()
	if not is_instance_valid(button) or not button.is_visible_in_tree(): return
	if ui.active_view != "game" or ui.game.phase == ui.GameState.PHASE_DELIVERY or ui.modal_overlay.visible or expected_job_id != ui.game.order_job_id: return
	var quote: Dictionary = ui.game.order_reward_quote()
	ui._open_modal(ui.tr("Sipariş kazancı"))
	var pattern: String = ui.tr("En fazla %d altın") if quote.source == "accepted" else ui.tr("Tahmini en fazla %d altın")
	var summary_card: VBoxContainer = ui._paper_section(ui.modal_stack)
	var amount: Label = ui._paper_heading(pattern % int(quote.maximum_gross), 25, HORIZONTAL_ALIGNMENT_CENTER)
	amount.name = "RewardQuoteMaximum"
	summary_card.add_child(amount)
	ui.OrderGoalUi.add_summary(ui, summary_card)
	var icon: Control = ui.UiIcon.new("coin", ui.GOLD, 26)
	icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	summary_card.add_child(icon)
	summary_card.move_child(icon, 0)
	if quote.source != "accepted":
		var legacy: Label = ui._wrapping_label(ui.tr("İlk teklif bu kayıtta yok; tutar mevcut tarifenin tahminidir."),13,ui.MUTED)
		legacy.name = "RewardQuoteLegacy"
		ui.modal_stack.add_child(legacy)
	ui.modal_stack.add_child(ui._wrapping_label(ui.tr("Ücret, teslimdeki bakım kalitesine göre değişir."),14,ui.INK))
	ui.modal_stack.add_child(ui._wrapping_label(ui.tr("Ödeme için en az yüzde %d temizlik gerekir.") % int(quote.minimum_percent),13,ui.MUTED))
	ui.modal_stack.add_child(ui._wrapping_label(ui.tr("Tarif ve ipuçları ücretsizdir."),13,ui.MUTED))
	ui.modal_stack.add_child(ui._wrapping_label(ui.tr("Malzeme alımı ayrı; net kazanç kullanılan dozlara göre değişir."),13,ui.MUTED))
	var close: Button = ui._paper_action(ui.tr("Kapat"))
	close.name = "RewardQuoteClose"
	close.pressed.connect(func() -> void: ui.modal_overlay.hide())
	ui.modal_stack.add_child(close)
