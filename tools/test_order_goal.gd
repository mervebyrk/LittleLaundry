extends "res://tools/test_chapter_delivery.gd"

const Dev = preload("res://scripts/dev_tools.gd")
var goal_checks := 0

func check(value: bool, message: String) -> void:
	goal_checks += 1
	super.check(value, message)

func _init() -> void:
	var first := Game.new()
	check(first.order_goal().is_empty(), "The starter order has no bonus offer")
	check(not first.choose_order_goal(first.order_job_id, true), "Locked orders cannot accept the offer")
	Dev.jump_to_stage(first, 5)
	for product_id in Game.PRODUCTS:
		first.stock[product_id] = int(Game.PRODUCTS[product_id].doses)
	var goal := first.pending_order_goal()
	check(goal.get("job_id") == first.order_job_id and goal.get("bonus_gold") == 5 and goal.get("minimum_percent") == 90, "New advanced order freezes this job's terms")
	var ready := Save.to_dictionary(first)
	var old := ready.duplicate(true)
	old.extensions.erase(Game.OrderGoalRules.SAVE_KEY)
	var restored := Game.new()
	check(Save.apply_dictionary(restored, old) and restored.order_goal().is_empty(), "Old active jobs keep their original terms")
	var broken := ready.duplicate(true)
	broken.extensions[Game.OrderGoalRules.SAVE_KEY].bonus_gold = 1000
	check(Save.apply_dictionary(restored, broken) and restored.order_goal().is_empty(), "Invalid saved award is ignored")
	check(not first.choose_order_goal("previous-job", true), "A stale offer cannot be accepted")
	first.save_blocked = true
	check(not first.choose_order_goal(first.order_job_id, true), "Protected save cannot change an offer")

	for scenario in [[true, 90, "met", 5], [true, 89, "missed", 0], [false, 100, "declined", 0]]:
		var game := Game.new()
		check(Save.apply_dictionary(game, JSON.parse_string(JSON.stringify(ready))), "Offer survives JSON round trip")
		check(game.pending_order_goal() == goal, "Reload keeps the same offered amount and condition")
		var job := game.order_job_id
		check(game.choose_order_goal(job, scenario[0]), "Select the optional goal path")
		check(not game.choose_order_goal(job, not scenario[0]), "An already answered offer cannot be toggled")
		var resumed := Game.new()
		check(Save.apply_dictionary(resumed, Save.to_dictionary(game)), "Decision survives a save before play")
		check(resumed.order_goal() == game.order_goal(), "Resuming keeps the same goal status")
		finish_care(resumed)
		finish_basket(resumed)
		resumed.piece_quality.fill(int(scenario[1])) # Explicit threshold fixture.
		var wallet := resumed.coins
		var base := resumed.calculate_payment()
		deliver(resumed)
		check(resumed.phase == Game.PHASE_DELIVERY and resumed.last_delivery_accepted, "Every path accepts the main delivery")
		check(resumed.order_goal().get("status") == scenario[2], "Exactly 90 qualifies and 89 misses")
		check(resumed.last_payment == base and resumed.coins == wallet + base + int(scenario[3]), "Only the promised bonus joins the normal payment")
		check(resumed.chapter_summary().objectives[0].completed == 1, "The same chapter delivery counts on every path")
		check(resumed.order_reward_result().gross == base, "Original reward contract still describes base payment")
		check(resumed.order_goal_result().get("paid_bonus", 0) == scenario[3], "Visible result reads the frozen bonus")
		var paid := resumed.coins
		var result := resumed.order_goal_result()
		check(Save.apply_dictionary(game, Save.to_dictionary(resumed)) and game.order_goal_result() == result, "Frozen result survives reload")
		check(not game.fold_current("up") and game.coins == paid, "Duplicate delivery after reload never pays again")
		check(game.reset() and game.order_job_id != job and game.order_goal().is_empty(), "The next required order does not inherit the offer")
	print("Optional order goal model: %d checks, %d failures" % [goal_checks, failures])
	quit(1 if failures else 0)
