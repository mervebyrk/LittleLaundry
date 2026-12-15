extends RefCounted

static func add_summary(ui, parent: Node, compact := false) -> void:
	var goal: Dictionary = ui.game.order_goal()
	if goal.get("status") not in ["offered", "active"]:
		return
	var full_text: String = ui.tr("Bonus · %s · +%d altın") % [_condition(ui, goal), goal.bonus_gold]
	var caption := full_text
	if compact:
		caption = ui.tr("Bonus · %s+ temizlik · +%d altın") % [_percent(ui, goal), goal.bonus_gold]
	var summary: Label = ui._wrapping_label(caption, 12, ui.INK)
	summary.name = "OrderGoalSummary"
	summary.accessibility_name = full_text
	parent.add_child(summary)

static func _condition(ui, goal: Dictionary) -> String:
	return ui.tr("En az %s temizlik") % _percent(ui, goal)

static func _percent(ui, goal: Dictionary) -> String:
	var threshold := int(goal.minimum_percent)
	return "%d%%" % threshold if ui.settings.language == "en" else "%%%d" % threshold

static func show_offer(ui) -> void:
	if ui.modal_overlay.visible or ui.help_overlay.visible or ui.demo_overlay.visible or ui.app_input_suspended:
		return
	var goal: Dictionary = ui.game.pending_order_goal()
	if goal.is_empty():
		return
	ui._open_modal(ui.tr("Bonus hedef"))
	var card: VBoxContainer = ui._paper_section(ui.modal_stack)
	var condition: Label = ui._paper_heading(_condition(ui, goal), 18, HORIZONTAL_ALIGNMENT_CENTER)
	condition.name = "OrderGoalCondition"
	card.add_child(condition)
	var reward := HBoxContainer.new()
	reward.alignment = BoxContainer.ALIGNMENT_CENTER
	reward.add_theme_constant_override("separation", 8)
	reward.add_child(ui.UiIcon.new("coin", ui.GOLD, 22))
	var amount: Label = ui._small_label(ui.tr("+%d altın") % goal.bonus_gold, 18, ui.GREEN, true)
	amount.name = "OrderGoalBonus"
	reward.add_child(amount)
	card.add_child(reward)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	ui.modal_stack.add_child(actions)
	var generation: int = ui.modal_generation
	var decline: Button = ui._paper_segment(ui.tr("Hedefi atla"), false)
	decline.name = "OrderGoalDecline"
	decline.pressed.connect(_choose.bind(ui, goal.job_id, false, generation))
	actions.add_child(decline)
	var accept: Button = ui._paper_action(ui.tr("Hedefi al"))
	accept.name = "OrderGoalAccept"
	accept.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	accept.pressed.connect(_choose.bind(ui, goal.job_id, true, generation))
	actions.add_child(accept)
	decline.grab_focus.call_deferred()

static func _choose(ui, job_id: String, accept: bool, generation: int) -> void:
	if ui.active_view != "game" or not ui._modal_action_live(generation):
		return
	if ui.game.choose_order_goal(job_id, accept):
		ui.modal_overlay.hide()

static func add_result(ui, parent: Node, goal: Dictionary) -> void:
	if goal.is_empty():
		return
	var met: bool = goal.status == "met"
	var caption: String = ui.tr("Bonus kazanıldı") if met else ui.tr("Hedef tutmadı")
	var amount: String = ui.tr("+%d altın") % goal.paid_bonus if met else ui.tr("%d altın") % 0
	var line: HBoxContainer = ui._receipt_row(caption, amount, ui.GREEN if met else ui.MUTED)
	line.name = "OrderGoalResult"
	parent.add_child(line)
