extends "res://tools/test_recovery_job.gd"

const Fixture = preload("res://tools/packing_goal_fixture.gd")
const Chapters = Fixture.Chapters
const Offers = preload("res://scripts/customer_job_offers.gd")
const NOW := 1750000000

func _init() -> void:
	_catalog_contract()
	_guaranteed_offer()
	_existing_offer_and_completion()
	_chapter_unlock()
	print("Packing goal: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _catalog_contract() -> void:
	var definitions := Fixture.catalog()
	check(Chapters.validation_errors(definitions).is_empty(), "The packing fixture is reachable alongside the main goals")
	check(Chapters.validation_errors().is_empty() and Chapters.CHAPTERS.all(
		func(chapter: Dictionary) -> bool: return chapter.job_types == ["main"]), "All six shipped chapters retain main-only goals")
	var locked := definitions.duplicate(true)
	locked[0].job_types.append("packing")
	locked[0].objectives.push_front(Fixture.GOAL.duplicate())
	check(_has_error(locked, "unlocked customer job"), "A goal before packing unlock is rejected")
	var undeclared := definitions.duplicate(true)
	undeclared[1].job_types.pop_back()
	check(_has_error(undeclared, "unlocked customer job"), "A chapter must declare its required job type")
	var impossible := definitions.duplicate(true)
	impossible[0].recipes.clear()
	impossible[1].recipes.clear()
	check(_has_error(impossible, "No main basket available"), "A side goal needs a reachable wash")
	var mixed := definitions.duplicate(true)
	mixed[1].objectives[0].recipe = "oil:cotton"
	check(_has_error(mixed, "Main order filter on side goal"), "Main delivery filters cannot be attached to packing")

func _has_error(catalog: Array, fragment: String) -> bool:
	return Chapters.validation_errors(catalog).any(func(error: String) -> bool: return error.contains(fragment))

func _guaranteed_offer() -> void:
	for order_seed in range(16):
		var state := Offers.initial(order_seed)
		state.bag = ["socks"]
		var offered := Offers.next(state, ["socks", "packing"], "Deniz", 5, 1, "packing")
		check(offered.current.kind == "packing" and offered.bag == ["socks"], "A guaranteed offer leaves the remaining bag intact")
	var game := _fixture_game()
	check(game.chapters.debug_complete_objective("coffee_delivery") and game.reset(NOW), "Open the fixture's chapter and generate its basket")
	check(game.order_objective_id == "oil_delivery", "An earlier packing row leaves required oil delivery guaranteed")
	check(not game.ensure_customer_offer(NOW), "The customer is unavailable before the washer starts")
	wash(game, NOW)
	check(game.ensure_customer_offer(NOW) and game.customer_offer(NOW).kind == "packing", "First generated offer is the required job")
	var quote: Dictionary = game.customer_offer(NOW)
	check(game.ensure_customer_offer(NOW) and game.customer_offer(NOW) == quote, "Reopening keeps the exact offer")
	check(game.decline_customer_offer(quote.id, NOW), "The guaranteed offer can be freely declined")
	check(game.next_customer_offer(quote.id, NOW) and game.customer_offer(NOW).kind == "packing"
		and game.customer_offer(NOW).id != quote.id, "Next request guarantees packing again, with its own identity")
	check(Fixture.count(game.chapter_summary()) == 0 and game.coins == 12, "Offers, rejections and renewals do not award progress or gold")

func _existing_offer_and_completion() -> void:
	var game := _fixture_game()
	wash(game, NOW)
	check(game.ensure_customer_offer(NOW), "Early wash has its normal offer")
	var sock_quote: Dictionary = game.customer_offer(NOW)
	check(sock_quote.kind == "socks" and game.accept_customer_offer(sock_quote.id, NOW), "Accept the already offered socks")
	check(game.chapters.debug_complete_objective("coffee_delivery"), "Unlock packing in the fixture")
	check(game.ensure_customer_offer(NOW) and game.customer_offer(NOW).id == sock_quote.id, "A chapter goal preserves accepted side work")
	var sock_id: String = game.recovery_job().id
	for step in range(3):
		check(game.match_recovery_sock(sock_id, step, game.recovery_sock_id(), NOW), "Complete the other job through its own rules")
	check(Fixture.count(game.chapter_summary()) == 0 and game.coins == 17, "Socks pay their own gold without advancing packing")
	check(game.next_customer_offer(sock_quote.id, NOW) and game.customer_offer(NOW).kind == "packing", "Next offer is guaranteed once previous work finishes")
	var quote: Dictionary = game.customer_offer(NOW)
	check(game.accept_customer_offer(quote.id, NOW), "Accept packing")
	var task: Dictionary = game.customer_small_job()
	var job_id: String = task.id
	check(not game.perform_customer_small_job(job_id, 0, "wrong", NOW), "Wrong packing choice is neutral")
	check(game.perform_customer_small_job(job_id, 0, game.SmallJob.target(task), NOW), "Perform the first real packing step")
	check(Fixture.count(game.chapter_summary()) == 0 and game.coins == 17, "Acceptance and partial delivery do not pay")
	game.refresh_time(NOW + 61)
	check(game.customer_offer(NOW + 61).status == "paused" and Fixture.count(game.chapter_summary()) == 0, "Machine completion pauses without advancing the goal")
	task = game.customer_small_job()
	check(not game.perform_customer_small_job(job_id, 1, game.SmallJob.target(task), NOW + 61), "Paused job rejects old input")
	game = _restore(game)
	wash(game, NOW + 62)
	check(game.customer_offer(NOW + 62).id == quote.id and game.customer_small_job() == task, "Reload and next wash preserve the accepted job")
	var old_stock := game.stock.duplicate()
	for step in range(1, 3):
		task = game.customer_small_job()
		var choice := game.SmallJob.target(task)
		check(game.perform_customer_small_job(job_id, step, choice, NOW + 62), "Resume and complete the real packing step")
		check(not game.perform_customer_small_job(job_id, step, choice, NOW + 62), "Repeated input cannot complete again")
	check(Fixture.count(game.chapter_summary()) == 1 and game.chapters.current_index() == 1 and game.chapter_summary().completed == 1, "Only the packing goal advances")
	check(game.coins == 22 and game.stock == old_stock and game.hearts == 5, "The side job pays five once and preserves stock and lives")
	game = _restore(game)
	check(Fixture.count(game.chapter_summary()) == 1 and game.coins == 22, "JSON restores the matching receipt and payment together")
	check(game.chapters.delivery_objectives(job_id)[0].id == Fixture.GOAL_ID and not game.chapters.record_side_delivery(job_id, "packing"), "Restored job identity prevents duplicate credit")
	check(game.chapters.pending_side_goal_kind().is_empty(), "A finished goal stops overriding future offers")

func _chapter_unlock() -> void:
	var progress := Chapters.new(Fixture.catalog())
	var early := "1".repeat(32)
	check(not progress.record_side_delivery(early, "packing"), "A delivery before the objective is open earns no credit")
	check(progress.debug_complete_objective("coffee_delivery"), "Open the chapter")
	check(not progress.record_side_delivery(early, "packing"), "An old delivery cannot replay into the new chapter")
	check(not progress.record_side_delivery("2".repeat(32), "ironing"), "Another job type cannot satisfy packing")
	for id in ["oil_delivery", "wine_delivery", "colored_delivery"]:
		check(progress.debug_complete_objective(id), "Complete only the main objective in the fixture: " + id)
	check(progress.current_index() == 1 and progress.pending_side_goal_kind() == "packing", "All main goals still leave the declared packing goal")
	var practice := Game.OrderGenerator.generate_for_chapter(progress, 15, {})
	check(not practice.is_empty() and practice.objective_id.is_empty(), "A real practice basket can run a washer when only packing remains")
	check(progress.record_side_delivery("3".repeat(32), "packing") and progress.current_index() == 2, "The packing delivery opens the next chapter once all conditions are met")
	var old_order := {"job_id": "pre-unlock-main-order", "kind": "main", "status": "delivered",
		"chapter_id": "colored_basket", "pieces": [{"recipe": "grass:denim"}]}
	check(not progress.record_delivery(old_order) and progress.summary().completed == 0, "The in-flight main basket cannot skip a target in the new chapter")
	old_order.job_id = "new-main-order"
	old_order.chapter_id = "dark_fabrics"
	check(progress.record_delivery(old_order), "A new chapter's own main basket still counts")

func _fixture_game() -> LaundryGameState:
	var game := Game.new()
	game.chapters = Chapters.new(Fixture.catalog())
	return game

func _restore(game: LaundryGameState) -> LaundryGameState:
	var restored := _fixture_game()
	var data: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))
	check(Save.apply_dictionary(restored, data), "Exact chapter and offer state round-trips through JSON")
	return restored
