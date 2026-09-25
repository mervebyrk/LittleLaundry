extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const Responsive = preload("res://scripts/responsive_layout.gd")
const BasketTarget = preload("res://scripts/drop_basket.gd")
const SwipePad = preload("res://scripts/swipe_pad.gd")
const SaveData = preload("res://scripts/save_data.gd")
const FeedbackFX = preload("res://scripts/feedback_fx.gd")

var failures := 0

func _init() -> void:
	_test_formula_and_stock()
	_test_sort_and_wash_flow()
	_test_wrong_actions()
	_test_responsive_layouts()
	_test_drag_drop_contract()
	_test_dry_fold_and_swipes()
	_test_meta_progress_and_save_data()
	_test_all_stain_formulas()
	_test_feedback_assets()
	if failures == 0:
		print("PASS: 9 Little Laundry gameplay, feedback and layout checks")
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
	_expect(game.apply_formula(), "Glycerin should start the dried coffee formula")
	_expect(game.perform_stain_action("soften"), "Dried coffee should be softened")
	game.toggle_product("liquid_soap")
	_expect(game.apply_formula(), "Liquid soap should clean softened coffee")
	for _tap in range(3):
		_expect(game.perform_stain_action("dab"), "Dabbing should lift the stain")
	_expect(game.stain_progress == 100, "Correct formula should fully remove stain")
	_expect(game.stain_step == GameState.STAIN_COMPLETE, "Correct care sequence should complete the stain")
	_expect(game.stock.glycerin == 3 and game.stock.liquid_soap == 5, "Formula should consume one dose per step")

func _test_sort_and_wash_flow() -> void:
	var game := GameState.new()
	_complete_stain(game)
	_expect(game.continue_from_formula(), "Completed formula should advance")
	_expect(game.flip_garment(), "Prepare action should advance")
	for garment in GameState.GARMENTS:
		_expect(game.sort_current(garment.group), "Correct basket should accept garment")
	_expect(game.phase == GameState.PHASE_WASH, "Sorting all garments should reach washing")
	for group in GameState.WASH_ORDER:
		_expect(game.select_wash_group(group), "Correct wash order should be accepted")
		_expect(game.run_wash_program(GameState.WASH_PROGRAMS[group]), "Matching wash program should run")
	_expect(game.phase == GameState.PHASE_DRY, "All loads should reach drying")
	for _garment in GameState.GARMENTS:
		var garment: Dictionary = game.current_drying_garment()
		_expect(game.dry_current(garment.dry_method), "Correct drying method should be accepted")
	_expect(game.phase == GameState.PHASE_FOLD, "Drying all garments should reach folding")
	for _garment in GameState.GARMENTS:
		var garment: Dictionary = game.current_folding_garment()
		for direction in garment.fold:
			_expect(game.fold_current(direction), "Correct fold direction should be accepted")
	_expect(game.phase == GameState.PHASE_DELIVERY, "Folding all garments should reach delivery")
	_expect(game.coins == 72, "Delivery should add 60 coins")
	_expect(game.completed_orders == 1, "Delivery should advance the order rotation")

func _test_wrong_actions() -> void:
	var game := GameState.new()
	game.toggle_product("vinegar")
	_expect(not game.apply_formula(), "Wrong first product must fail")
	_expect(game.stock.vinegar == 4 and game.stain_progress == 0, "Wrong product should consume one dose without progress")
	game.toggle_product("glycerin")
	game.apply_formula()
	_expect(not game.perform_stain_action("rub"), "Rubbing dried coffee should fail")
	_expect(game.stain_step == GameState.STAIN_ACTION_ONE, "Wrong movement must not advance stain care")
	_complete_stain(game)
	game.continue_from_formula()
	game.flip_garment()
	_expect(not game.sort_current("dark"), "Wrong basket must reject garment")
	_expect(game.hearts == 2 and game.garment_index == 0, "Wrong basket should cost a heart without advancing")
	for garment in GameState.GARMENTS:
		game.sort_current(garment.group)
	_expect(not game.select_wash_group("dark"), "Dark load should not wash before lighter loads")
	_expect(game.hearts == 1, "Wrong wash order should cost a heart")
	game.select_wash_group("white")
	_expect(not game.run_wash_program("delicate"), "Wrong program should be rejected")
	_expect(game.hearts == 0 and game.wash_index == 0, "Wrong program should cost a heart without washing")

func _test_responsive_layouts() -> void:
	var viewports := [Vector2(320, 568), Vector2(390, 844), Vector2(768, 1024), Vector2(1366, 768)]
	for viewport in viewports:
		var layout: Dictionary = Responsive.metrics(viewport)
		_expect(layout.gutter >= Responsive.MIN_GUTTER, "All layouts need a usable outer gutter")
		_expect(layout.content_width > 0.0, "Content width must stay positive")
		_expect(layout.content_width <= Responsive.MAX_CONTENT_WIDTH, "Tablet and desktop content must stay readable")
		_expect(layout.content_width + layout.gutter * 2.0 <= viewport.x + 0.01, "Layout must fit viewport width")
	_expect(Responsive.metrics(Vector2(1366, 768)).wide, "Landscape viewport should be detected")
	_expect(Responsive.metrics(Vector2(320, 568)).compact_height, "Short phone should use compact spacing")

func _test_drag_drop_contract() -> void:
	var basket := BasketTarget.new()
	basket.group_id = "white"
	_expect(basket._can_drop_data(Vector2.ZERO, {"kind": "garment", "index": 0}), "Basket should accept garment drag payload")
	_expect(not basket._can_drop_data(Vector2.ZERO, {"kind": "product"}), "Basket should reject unrelated drag payload")
	basket.free()

func _test_dry_fold_and_swipes() -> void:
	var game := GameState.new()
	game.phase = GameState.PHASE_DRY
	_expect(not game.dry_current("flat"), "Shirt should not be dried flat")
	_expect(game.hearts == 2 and game.dry_index == 0, "Wrong drying method should cost a heart without advancing")
	for garment in GameState.GARMENTS:
		_expect(game.dry_current(garment.dry_method), "Care label drying method should work")
	_expect(game.phase == GameState.PHASE_FOLD, "Drying should advance to folding")
	_expect(not game.fold_current("down"), "Wrong fold direction should be rejected")
	_expect(game.hearts == 1 and game.fold_step == 0, "Wrong fold should cost a heart without advancing")
	_expect(SwipePad.direction_for_delta(Vector2(-60, 5)) == "left", "Horizontal swipe should resolve left")
	_expect(SwipePad.direction_for_delta(Vector2(3, -60)) == "up", "Vertical swipe should resolve up")
	_expect(SwipePad.direction_for_delta(Vector2(10, 5)).is_empty(), "Short movement should not count as a swipe")

func _test_meta_progress_and_save_data() -> void:
	var game := GameState.new()
	_complete_stain(game)
	_expect(game.discovered_stains.has("coffee"), "Completing coffee care should unlock its atlas entry")
	game.coins = 100
	game.stock.salt = 0
	_expect(game.buy_product("salt"), "Affordable package should be purchased")
	_expect(game.coins == 90 and game.stock.salt == 6, "Purchase should exchange coins for package doses")
	_expect(game.buy_product("salt"), "Second package should fit the standard shelf")
	_expect(not game.buy_product("salt"), "Third package should exceed the standard shelf")
	_expect(game.coins == 80 and game.stock.salt == 12, "Full shelf rejection must not spend coins")
	game.coins = 0
	game.stock.oxygen_bleach = 0
	_expect(not game.buy_product("oxygen_bleach"), "Unaffordable package should be rejected")
	game.coins = 80
	game.completed_orders = 5
	var snapshot := SaveData.to_dictionary(game)
	var restored := GameState.new()
	SaveData.apply_dictionary(restored, snapshot)
	_expect(restored.coins == 80 and restored.stock.salt == 12, "Saved economy should round-trip")
	_expect(restored.discovered_stains.has("coffee"), "Atlas discoveries should round-trip")
	_expect(restored.completed_orders == 5, "Order rotation should round-trip")
	restored.reset()
	_expect(restored.coins == 80 and restored.stock.salt == 12, "New basket should preserve meta progress")

func _test_all_stain_formulas() -> void:
	for index in range(GameState.STAIN_ATLAS.size()):
		var game := GameState.new()
		game.completed_orders = index
		var stain: Dictionary = game.current_stain()
		_complete_stain(game)
		_expect(game.stain_step == GameState.STAIN_COMPLETE, "%s formula should complete" % stain.name)
		_expect(game.stain_progress == 100, "%s should reach full progress" % stain.name)
		_expect(game.discovered_stains.has(stain.id), "%s should unlock its atlas entry" % stain.name)

func _test_feedback_assets() -> void:
	var success_tone := FeedbackFX.build_tone(660.0, 0.1, 0.2)
	var error_tone := FeedbackFX.build_tone(190.0, 0.16, 0.2)
	_expect(success_tone.data.size() > 0, "Success tone should contain PCM data")
	_expect(error_tone.data.size() > success_tone.data.size(), "Longer error tone should contain more PCM data")
	var game := GameState.new()
	var results: Array[bool] = []
	game.feedback_event.connect(func(success: bool, _intensity: String) -> void: results.append(success))
	game.toggle_product("vinegar")
	game.apply_formula()
	game.toggle_product("glycerin")
	game.apply_formula()
	_expect(results == [false, true], "Game actions should emit error and success feedback events")

func _complete_stain(game) -> void:
	var stain: Dictionary = game.current_stain()
	if game.stain_step == GameState.STAIN_PRODUCT_ONE:
		game.toggle_product(stain.product_one)
		game.apply_formula()
	if game.stain_step == GameState.STAIN_ACTION_ONE:
		game.perform_stain_action(stain.action_one)
	if game.stain_step == GameState.STAIN_PRODUCT_TWO:
		game.toggle_product(stain.product_two)
		game.apply_formula()
	while game.stain_step == GameState.STAIN_ACTION_TWO:
		game.perform_stain_action(stain.action_two)
