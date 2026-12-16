extends "res://tools/test_chapter_delivery.gd"

var checks := 0

func check(value: bool, message: String) -> void:
	checks += 1
	super.check(value, message)

func _init() -> void:
	_visit(false)
	_visit(true)
	_test_old_order()
	print("Regular customer model: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _visit(mistake: bool) -> void:
	var game := _oil_order()
	var story := game.regular_customer_story()
	var job_id := game.order_job_id
	var piece := game.stained_piece()
	check(game.order_customer == "Deniz" and story.customer_id == "deniz" and story.first_job_id == job_id, "Stable customer uses the guaranteed initial basket")
	check(story.first_quality == -1 and game.regular_customer_note() == game.RegularCustomer.FIRST_NOTE, "First visit has its own optional note")
	var before := Save.to_dictionary(game)
	game.regular_customer_note()
	check(before == Save.to_dictionary(game), "Reading a note has no side effects")
	if mistake:
		game.toggle_product("talc")
		check(game.apply_formula() and not game.perform_stain_action("brush"), "Normal wrong move yields reduced garment quality")
	finish_care(game)
	finish_basket(game)
	deliver(game)
	var expected := 92 if mistake else 100
	check(game.phase == game.PHASE_DELIVERY and game.piece_quality[piece] == expected, "Normal oil delivery completes and stores its actual piece quality")
	check(game.delivery_objectives().any(func(goal: Dictionary) -> bool: return goal.id == "oil_delivery"), "The main oil objective counts")
	check(game.regular_customer_story().first_quality == expected and game.regular_customer_note().is_empty(), "Receipt records first result and closes the arrival note")
	var recorded_story := game.regular_customer_story()
	check(not game.fold_current("up") and game.regular_customer_story() == recorded_story, "Late delivery cannot change the stored outcome")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))
	var resumed := Game.new()
	check(Save.apply_dictionary(resumed, saved), "Completed first visit restores from JSON")
	check(resumed.order_customer == "Deniz" and resumed.order_job_id == job_id and resumed.regular_customer_story() == recorded_story, "Saved customer order and result are retained on the receipt")
	check(resumed.reset() and resumed.order_objective_id == "wine_delivery" and resumed.order_customer == "Deniz", "Next normal basket pairs the return with guaranteed wine")
	var expected_note := game.RegularCustomer.RETURN_NOTE if mistake else game.RegularCustomer.RETURN_CLEAN_NOTE
	check(resumed.regular_customer_note() == expected_note, "Return note is derived from the delivered garment quality")
	var return_job := resumed.order_job_id
	check(return_job != job_id and resumed.regular_customer_story().return_job_id == return_job, "Two visits use independent order identities")
	saved = JSON.parse_string(JSON.stringify(Save.to_dictionary(resumed)))
	var second := Game.new()
	check(Save.apply_dictionary(second, saved) and second.order_job_id == return_job and second.regular_customer_note() == expected_note, "Return note survives a second JSON restore")
	finish_care(second)
	finish_basket(second)
	deliver(second)
	check(second.delivery_objectives().any(func(goal: Dictionary) -> bool: return goal.id == "wine_delivery"), "Return basket qualifies for the wine objective")
	check(second.regular_customer_story().first_quality == expected, "Return delivery retains the previous quality")
	check(second.reset() and second.regular_customer_note().is_empty() and second.order_customer != "Deniz", "Next generated basket has no additional visit")

func _test_old_order() -> void:
	var old := _oil_order()
	var saved := Save.to_dictionary(old)
	saved.extensions.erase(old.RegularCustomer.SAVE_KEY)
	saved.order_customer = "Mert Bey"
	var game := Game.new()
	check(Save.apply_dictionary(game, saved), "Legacy active order without story data loads")
	check(game.order_customer == "Mert Bey" and game.order_job_id == old.order_job_id and game.regular_customer_note().is_empty(), "Existing customer and order identity are preserved")
	finish_care(game)
	finish_basket(game)
	deliver(game)
	check(game.reset() and game.order_objective_id == "wine_delivery" and game.regular_customer_note().is_empty(), "Legacy save keeps the wine goal without a fabricated previous visit")
	var malformed := old.regular_customer_story()
	malformed.first_quality = 96
	old.save_extensions[old.RegularCustomer.SAVE_KEY] = malformed
	check(old.regular_customer_story().is_empty(), "A previous result needs evidence of its delivered job")
	malformed.first_quality = 105
	check(old.RegularCustomer.read(malformed).is_empty(), "Quality outside the saved range is rejected")
	malformed.first_quality = -1
	malformed.return_job_id = old.order_job_id
	check(old.RegularCustomer.read(malformed).is_empty(), "Return identity cannot reuse the first identity")

func _oil_order() -> Game:
	var game := Game.new()
	game.chapters.debug_complete_objective("coffee_delivery")
	game.completed_orders = 1
	game.known_fabrics.append("cotton")
	for id in game.chapters.eligible_content().products:
		game.stock[id] = 4
	game.reset()
	return game
