extends "res://tools/test_chapter_delivery.gd"

const KEY := "coffee:dried"
var checks := 0

func check(value: bool, description: String) -> void:
	checks += 1
	super.check(value, description)

func next_coffee(game) -> void:
	game.acknowledge_chapter_notice()
	check(game.reset(), "Start a new independent basket")
	game.set_order(["white_shirt"], [{"id": "coffee", "variant": "dried", "piece": 0}])
	game.phase = Game.PHASE_FEEL

func _init() -> void:
	var game := Game.new()
	check(game.recipe_delivery_count(KEY) == 0, "A fresh recipe starts at zero deliveries")
	finish_care(game)
	check(game.recipe_success_count(KEY) == 1 and game.recipe_delivery_count(KEY) == 0, "Cleaning by itself earns no delivery credit")
	finish_basket(game)
	var before := game.coins
	var base := game.calculate_payment()
	deliver(game)
	var first := game.order_job_id
	check(game.recipe_delivery_count(KEY) == 1 and game.delivery_credit_for_mastery(), "First actual delivery earns one credit")
	check(game.coins == before + base and game.last_payment == base, "Delivery mastery keeps regular pay")
	check(not game.fold_current("up") and game.recipe_delivery_count(KEY) == 1, "Duplicate final fold cannot earn again")

	next_coffee(game)
	check(game.recipe_delivery_count(KEY) == 1 and not game.delivery_credit_for_mastery(), "Next basket keeps progress but has no inherited credit")
	finish_care(game)
	finish_basket(game)
	deliver(game)
	check(game.order_job_id != first and game.recipe_delivery_count(KEY) == 2, "A second distinct delivery is credited")
	next_coffee(game)
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--fixture="):
			check(Save.save_to_disk(game, argument.trim_prefix("--fixture=")), "Save the next basket with two earned credits for UI test")
	finish_care(game)
	finish_basket(game)
	deliver(game)
	check(game.recipe_delivery_count(KEY) == Game.MASTERY_DELIVERIES, "Third actual delivery reaches the threshold")
	check(game.recipe_delivery_count("coffee:fresh") == 0, "The other coffee variant has no pilot credit")

	var snapshot := Save.to_dictionary(game)
	var restored := Game.new()
	check(Save.apply_dictionary(restored, JSON.parse_string(JSON.stringify(snapshot))), "Reload the receipt using JSON numbers")
	check(restored.recipe_delivery_count(KEY) == 3 and restored.delivery_credit_for_mastery(), "The badge and current receipt persist")
	check(not restored.fold_current("up") and restored.coins == game.coins, "Reload cannot replay the payment or mastery")
	var malformed := snapshot.duplicate(true)
	malformed.extensions.recipe_mastery_deliveries_v1[KEY] = [first, first, 17, "unknown-job"]
	check(Save.apply_dictionary(restored, malformed) and restored.recipe_delivery_count(KEY) == 1, "Unknown and duplicate IDs never inflate the badge")
	malformed.extensions.erase("recipe_mastery_deliveries_v1")
	check(Save.apply_dictionary(restored, malformed) and restored.recipe_delivery_count(KEY) == 0, "A legacy cleaning count alone creates no delivery proof")

	var abandoned := Game.new()
	finish_care(abandoned)
	next_coffee(abandoned)
	check(abandoned.recipe_success_count(KEY) == 1 and abandoned.recipe_delivery_count(KEY) == 0, "Abandoned cleaned work earns no credit")
	abandoned.phase = Game.PHASE_FOLD
	deliver(abandoned)
	check(abandoned.recipe_delivery_count(KEY) == 0, "A skipped basket earns no credit")
	print("Recipe delivery mastery model: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
