extends SceneTree
const State = preload("res://scripts/game_state.gd")
const Localization = preload("res://scripts/localization.gd")
var failures := 0
func expect(ok: bool, text: String) -> void:
	if not ok:
		failures += 1
		push_error(text)
func _initialize() -> void:
	_run.call_deferred()
func settle() -> void:
	for frame in range(8): await process_frame
func _run() -> void:
	var viewport := SubViewport.new()
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.auto_demo = false
	viewport.add_child(main)
	main.runtime_timer.stop()
	main.game.completed_orders = 3
	main.game.set_order(["white_shirt"], [{"id":"coffee","variant":"dried","piece":0}])
	main.game.perform_fabric_test("pinch")
	main.game.identify_fabric("cotton")
	main.game.announced_rules = {"product": 3, "drying": 3}
	main.settings.reduced_motion = true
	for language in ["tr", "en"]:
		Localization.set_language(language)
		for dimensions in [Vector2i(320,568), Vector2i(390,844), Vector2i(844,390)]:
			viewport.size = dimensions
			main.active_view = "game"
			main._render()
			await settle()
			var stock_before: Dictionary = main.game.stock.duplicate()
			var step_before: int = main.game.stain_step
			var coins_before: int = main.game.coins
			main._open_product_sheet()
			await settle()
			expect(main.product_sheet_open, "Picker must open above the live care screen")
			var screen := Rect2(Vector2.ZERO, Vector2(dimensions)).grow(1)
			var card: Control = main.product_sheet.find_child("ProductSheetPanel", true, false)
			var apply: Button = main.product_sheet.find_child("SheetApplyProduct", true, false)
			expect(screen.encloses(card.get_global_rect()), "Picker card must fit %s / %s: %s" % [dimensions,language,card.get_global_rect()])
			expect(screen.encloses(apply.get_global_rect()), "Apply must stay reachable without scrolling products")
			expect(apply.text == main.tr("Uygula · 1 doz"), "A reused picker must follow the current language")
			expect(apply.disabled, "No selection must not spend stock")
			main._navigate_back()
			expect(not main.product_sheet_open and main.active_view == "game", "Back must dismiss the picker before leaving the order")
			expect(main.game.stock == stock_before and main.game.stain_step == step_before and main.game.coins == coins_before, "Browsing must preserve progress, stock and money")
	Localization.set_language("tr")
	main._open_product_sheet()
	var stock_before: int = main.game.stock.glycerin
	main._select_sheet_product("glycerin")
	await settle()
	expect(main.game.stock.glycerin == stock_before, "Selection alone must not spend a dose")
	var apply: Button = main.product_sheet.find_child("SheetApplyProduct", true, false)
	expect(not apply.disabled, "A stocked selection enables apply")
	apply.pressed.emit()
	expect(main.game.stock.glycerin == stock_before-1 and main.game.stain_step == State.STAIN_ACTION_ONE, "Apply must consume exactly one dose and require the next real care action")
	main._apply_sheet_product()
	expect(main.game.stock.glycerin == stock_before-1, "Repeat input during motion must not spend another dose")
	main.care_motion.cancel()
	await settle()
	main._set_active_view("home")
	expect(main.active_view == "home" and main.content.has_node("MobileHomeHero"), "Reduced motion navigation must show the approved hero immediately")
	main._set_active_view("game")
	expect(main.game.stain_step == State.STAIN_ACTION_ONE, "Navigation must resume the exact care step")
	viewport.queue_free()
	await process_frame
	print("PASS: mobile picker, TR/EN responsive bounds, back, stock and sequential-care integration" if failures == 0 else "FAIL: %d mobile UI checks" % failures)
	quit(0 if failures == 0 else 1)
