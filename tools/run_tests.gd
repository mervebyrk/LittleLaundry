extends SceneTree

const GameState = preload("res://scripts/game_state.gd")

var failures := 0

func _init() -> void:
	_test_formula_and_stock()
	_test_sort_and_wash_flow()
	_test_wrong_actions()
	if failures == 0:
		print("PASS: 3 Little Laundry gameplay checks")
		quit(0)
	else:
		push_error("FAIL: %d check(s)" % failures)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _test_formula_and_stock() -> void:
	var game := GameState.new()
	game.toggle_product("glycerin")
	game.toggle_product("liquid_soap")
	_expect(game.apply_formula(), "Correct coffee formula should work")
	_expect(game.stain_progress == 100, "Correct formula should fully remove stain")
	_expect(game.stock.glycerin == 3 and game.stock.liquid_soap == 5, "Formula should consume one dose per step")

func _test_sort_and_wash_flow() -> void:
	var game := GameState.new()
	game.stain_progress = 100
	_expect(game.continue_from_formula(), "Completed formula should advance")
	_expect(game.flip_garment(), "Prepare action should advance")
	for garment in GameState.GARMENTS:
		_expect(game.sort_current(garment.group), "Correct basket should accept garment")
	_expect(game.phase == GameState.PHASE_WASH, "Sorting all garments should reach washing")
	for group in GameState.WASH_ORDER:
		_expect(game.wash_group(group), "Correct wash order should be accepted")
	_expect(game.phase == GameState.PHASE_DELIVERY, "All loads should reach delivery")
	_expect(game.coins == 72, "Delivery should add 60 coins")

func _test_wrong_actions() -> void:
	var game := GameState.new()
	game.toggle_product("vinegar")
	game.toggle_product("baking_soda")
	_expect(not game.apply_formula(), "Neutralizing mixture must fail")
	_expect(game.stock.vinegar == 4 and game.stock.baking_soda == 4, "Failed mixture should still consume doses")
	game.stain_progress = 100
	game.continue_from_formula()
	game.flip_garment()
	_expect(not game.sort_current("dark"), "Wrong basket must reject garment")
	_expect(game.hearts == 2 and game.garment_index == 0, "Wrong basket should cost a heart without advancing")

