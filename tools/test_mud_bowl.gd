extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const Save = preload("res://scripts/save_data.gd")

var checks := 0
var failures := 0

func _init() -> void:
	_test_failed_and_ready()
	_test_measure_boundaries()
	_test_existing_recipe()
	print("Mud bowl model: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _test_failed_and_ready() -> void:
	var game := _fixture()
	var empty := game.mud_bowl_state()
	var piece := game.stained_piece()
	var hearts := game.hearts
	var wallet := game.coins
	_expect(empty.water == 0 and empty.outcome == "mixing", "Bowl offered at the mud soda step")
	_expect(game.act_on_mud_bowl("product", empty), "Adding powder first produces a failed attempt")
	var failed := game.mud_bowl_state()
	_expect(failed.outcome == "failed" and game.stain_step == game.STAIN_PRODUCT_TWO, "Failed mix leaves the same recipe step")
	_expect(game.stock.baking_soda == 3 and game.piece_quality[piece] == 95 and game.hearts == hearts, "Failed mix takes one dose and one standard quality penalty")
	_expect(not game.act_on_mud_bowl("product", empty) and game.stock.baking_soda == 3 and game.order_mistakes == 1, "Same callback cannot apply the penalty twice")
	_expect(game.act_on_mud_bowl("retry", failed), "Retry starts a new mix")
	_expect(game.act_on_mud_bowl("water", game.mud_bowl_state()), "Measure exactly one portion")
	var measured := game.mud_bowl_state()
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))
	var resumed := GameState.new()
	_expect(Save.apply_dictionary(resumed, saved) and resumed.mud_bowl_state() == measured, "JSON restores the half-prepared bowl")
	_expect(not resumed.act_on_mud_bowl("product", empty), "Old application still rejected after retry and load")
	_expect(resumed.act_on_mud_bowl("product", measured), "Correct mixture reaches the ordinary paste step")
	var ready := resumed.mud_bowl_state()
	_expect(ready.outcome == "ready" and resumed.stain_step == game.STAIN_ACTION_TWO and resumed.stain_progress == 70, "Prepared paste uses the existing formula state")
	_expect(resumed.stock.baking_soda == 2 and resumed.order_economy_ledger().consumed.baking_soda == 2 and resumed.coins == wallet, "Only two actual doses and no wallet effect")
	_expect(not resumed.act_on_mud_bowl("product", measured), "Correct mixture cannot consume again")
	saved = JSON.parse_string(JSON.stringify(Save.to_dictionary(resumed)))
	_expect(Save.apply_dictionary(game, saved) and game.mud_bowl_state() == ready and game.stock.baking_soda == 2, "Prepared paste survives its own saved state")
	_expect(game.perform_stain_action("paste") and game.mud_bowl_state().is_empty() and game.stock.baking_soda == 2, "First normal spread consumes no more product")
	_expect(game.perform_stain_action("paste") and game.stain_step == game.STAIN_COMPLETE and game.stain_progress == 100, "The recipe still completes by the regular movements")

func _test_measure_boundaries() -> void:
	var game := _fixture()
	var first := game.mud_bowl_state()
	_expect(game.act_on_mud_bowl("water", first), "Add water")
	_expect(not game.act_on_mud_bowl("water", first) and game.mud_bowl_state().water == 1, "Replayed water input does not add a second measure")
	_expect(game.act_on_mud_bowl("water", game.mud_bowl_state()), "A second deliberate measure is visible")
	var over := game.mud_bowl_state()
	_expect(over.water == 2 and not game.act_on_mud_bowl("water", over), "Water stops at the visible maximum")
	_expect(game.act_on_mud_bowl("product", over) and game.mud_bowl_state().outcome == "failed" and game.stock.baking_soda == 3, "Too much water spends exactly one dose")
	game.stock.baking_soda = 0
	_expect(game.act_on_mud_bowl("retry", game.mud_bowl_state()), "Retry remains available")
	_expect(not game.act_on_mud_bowl("product", game.mud_bowl_state()) and game.stock.baking_soda == 0 and game.order_mistakes == 1, "Out-of-stock attempt costs nothing")
	game.save_blocked = true
	_expect(game.mud_bowl_state().is_empty(), "Protected save blocks bowl actions")

func _test_existing_recipe() -> void:
	var game := _fixture()
	_expect(game.act_on_mud_bowl("water", game.mud_bowl_state()), "Prepare water before selecting the direct route")
	game.toggle_product("baking_soda")
	_expect(game.apply_formula() and game.stain_step == game.STAIN_ACTION_TWO, "Existing direct product route works after dismissing bowl")
	_expect(game.mud_bowl_state().is_empty() and game.stock.baking_soda == 3, "Direct route spends one dose and leaves no false ready mixture")
	var old := _fixture()
	var legacy := Save.to_dictionary(old)
	legacy.extensions.erase(game.MudBowl.SAVE_KEY)
	_expect(Save.apply_dictionary(game, legacy) and game.mud_bowl_state().water == 0, "Older saves resume an untouched bowl")
	game.order_stains[0].variant = "dried"
	game.order_stains[0].id = "coffee"
	_expect(game.mud_bowl_state().is_empty(), "Other recipes do not offer the bowl")

func _fixture() -> GameState:
	var game := GameState.new()
	for objective in ["coffee_delivery", "oil_delivery", "wine_delivery", "colored_delivery", "grass_delivery"]:
		game.chapters.debug_complete_objective(objective)
	game.known_fabrics.append("denim")
	game.stock.gall_soap = 4
	game.stock.baking_soda = 4
	game.reset()
	_expect(game.order_objective_id == "mud_delivery" and game.mud_bowl_state().is_empty(), "First product of the guaranteed mud order has only the original actions")
	game.toggle_product("gall_soap")
	_expect(game.apply_formula() and game.perform_stain_action("brush"), "Make progress through the original soap and brush")
	return game

func _expect(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
