extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const Responsive = preload("res://scripts/responsive_layout.gd")
const BasketTarget = preload("res://scripts/drop_basket.gd")

var failures := 0

func _init() -> void:
	_test_formula_and_stock()
	_test_sort_and_wash_flow()
	_test_wrong_actions()
	_test_responsive_layouts()
	_test_drag_drop_contract()
	if failures == 0:
		print("PASS: 5 Little Laundry gameplay, input and layout checks")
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
	_expect(game.phase == GameState.PHASE_DRY, "All loads should reach drying")
	for _garment in GameState.GARMENTS:
		_expect(game.dry_current(), "Each garment should be accepted for drying")
	_expect(game.phase == GameState.PHASE_FOLD, "Drying all garments should reach folding")
	for _garment in GameState.GARMENTS:
		_expect(game.fold_current(), "Each garment should be accepted for folding")
	_expect(game.phase == GameState.PHASE_DELIVERY, "Folding all garments should reach delivery")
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
