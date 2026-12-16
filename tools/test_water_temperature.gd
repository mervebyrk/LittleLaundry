extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const Save = preload("res://scripts/save_data.gd")

var checks := 0
var failures := 0

func _init() -> void:
	_test_recipe_scope()
	_test_choice_and_restore()
	print("Water temperature model: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _test_recipe_scope() -> void:
	var game := GameState.new()
	game.phase = game.PHASE_FORMULA
	game.stain_step = game.STAIN_ACTION_TWO
	_expect(game.water_temperature_rule().is_empty(), "The old coffee recipe has its original moves")
	_expect(game.water_temperature_action("cold").is_empty(), "Temperature is unavailable for other recipes")
	game.set_order(["white_shirt"], [{"id": "wine", "variant": "fresh", "piece": 0}])
	game.stain_step = game.STAIN_ACTION_TWO
	_expect(game.water_temperature_rule().is_empty(), "The picker requires recipe access")
	game.chapters.debug_complete_objective("coffee_delivery")
	_expect(game.water_temperature_rule().get("preferred") == "cold", "Unlocked fresh wine has an explicit cold soak")
	game.stain_step = game.STAIN_PRODUCT_TWO
	_expect(game.water_temperature_action("cold").is_empty(), "Temperature cannot replace a product dose")
	game.stain_step = game.STAIN_ACTION_TWO
	game.save_blocked = true
	_expect(game.water_temperature_action("hot").is_empty(), "Protected saves block this action")

func _test_choice_and_restore() -> void:
	var game := _treated_wine()
	var stock := game.stock.duplicate()
	var coins := game.coins
	var hearts := game.hearts
	var job := game.order_job_id
	var piece := game.stained_piece()
	var quality := game.piece_quality[piece]
	_expect(game.water_temperature_action("invalid").is_empty(), "Unknown temperature has no action")
	_expect(not game.perform_stain_action(game.water_temperature_action("warm")), "Warm water does not clean the stain")
	_expect(game.piece_quality[piece] == quality - game.EconomyRules.PENALTY_WRONG_MOVE and game.stain_progress == 60, "Warm water uses the existing wrong-move penalty")
	_expect(game.stock == stock and game.coins == coins and game.hearts == hearts, "Warm water does not consume extra supplies, gold or a life")
	for _attempt in range(3):
		_expect(not game.perform_stain_action(game.water_temperature_action("hot")), "Hot water does not clean the stain")
	_expect(game.stain_progress == 50 and game.stain_step == game.STAIN_ACTION_TWO, "Rejected water retains a retryable stain")
	_expect(game.hearts == hearts - game.EconomyRules.MAX_LIVES_LOST_PER_ORDER, "Hot water respects the per-order life cap")
	_expect(game.piece_quality[piece] == quality - game.EconomyRules.PENALTY_WRONG_MOVE - 3 * game.EconomyRules.PENALTY_HOT_WATER, "Each deliberate hot choice applies the established quality penalty")
	var saved: Dictionary = JSON.parse_string(JSON.stringify(Save.to_dictionary(game)))
	var resumed := GameState.new()
	_expect(Save.apply_dictionary(resumed, saved), "Current recipe state survives JSON round-trip")
	_expect(resumed.order_job_id == job and resumed.piece_quality == game.piece_quality and resumed.stain_progress == 50 and resumed.hearts == game.hearts, "Identity, stain, quality and lives remain consistent")
	_expect(resumed.perform_stain_action(resumed.water_temperature_action("cold")), "Cold water completes the resumed soak")
	_expect(resumed.stain_progress == 100 and resumed.stain_step == game.STAIN_COMPLETE and resumed.stock == stock and resumed.coins == coins, "Correct choice completes the existing recipe without charging twice")
	_expect(resumed.water_temperature_action("hot").is_empty() and not resumed.perform_stain_action("hot_water"), "Completed care rejects late temperature actions")
	_expect(resumed.recipe_success_count("wine:fresh") == 1, "Recipe success records once")

func _treated_wine() -> GameState:
	var game := GameState.new()
	game.chapters.debug_complete_objective("coffee_delivery")
	game.chapters.debug_complete_objective("oil_delivery")
	game.known_fabrics.append("cotton")
	game.stock.salt = 2
	game.stock.oxygen_bleach = 2
	game.reset()
	_expect(game.order_objective_id == "wine_delivery" and game.phase == game.PHASE_FORMULA, "Chapter generates the intended wine order")
	game.toggle_product("salt")
	_expect(game.apply_formula() and game.perform_stain_action("sprinkle"), "Salt dose and sprinkle remain compatible")
	game.toggle_product("oxygen_bleach")
	_expect(game.apply_formula() and game.stain_progress == 70, "Original second dose reaches soak")
	return game

func _expect(result: bool, message: String) -> void:
	checks += 1
	if not result:
		failures += 1
		push_error(message)
