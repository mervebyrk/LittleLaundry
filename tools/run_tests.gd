extends SceneTree

const GameState = preload("res://scripts/game_state.gd")
const Responsive = preload("res://scripts/responsive_layout.gd")
const BasketTarget = preload("res://scripts/drop_basket.gd")
const SwipePad = preload("res://scripts/swipe_pad.gd")
const SaveData = preload("res://scripts/save_data.gd")
const FabricProbe = preload("res://scripts/fabric_probe.gd")
const FeedbackFX = preload("res://scripts/feedback_fx.gd")
const EconomyRules = preload("res://scripts/economy_rules.gd")
const WashQueue = preload("res://scripts/wash_queue.gd")
const MonetizationService = preload("res://scripts/monetization_service.gd")
const ProgressionRules = preload("res://scripts/progression_rules.gd")
const CareHints = preload("res://scripts/care_hints.gd")
const Localization = preload("res://scripts/localization.gd")
const EnglishMessages = preload("res://scripts/locale_en.gd")
const AppSettings = preload("res://scripts/app_settings.gd")
const NotificationService = preload("res://scripts/notification_service.gd")
const DevTools = preload("res://scripts/dev_tools.gd")
const StainCatalog = preload("res://scripts/stain_catalog.gd")
const OrderGenerator = preload("res://scripts/order_generator.gd")
const FoldCloth = preload("res://scripts/fold_cloth.gd")
const RubSurface = preload("res://scripts/rub_surface.gd")
const StationArea = preload("res://scripts/station_area.gd")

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
	_test_timed_wash_queue_and_upgrades()
	_test_quality_lives_and_delivery()
	_test_monetization_grants()
	_test_side_care_during_wash()
	_test_progressive_disclosure()
	_test_care_hints()
	_test_staged_order_complexity()
	_test_learning_wash_boost()
	_test_daily_product_ads_and_store()
	_test_localization_and_settings()
	_test_notification_plan()
	_test_dev_tools()
	_test_orders_and_difficulty()
	_test_feel_cards_and_equipment()
	_test_wash_queries_do_not_finish_loads()

func _initialize() -> void:
	await _test_main_scene_layout()
	await _test_focused_care_flow()
	await _test_store_ads_and_settings_ui()
	await _test_english_screens()
	await _test_stain_book_ui()
	await _test_room_book_and_wash_ui()
	await _test_care_motion()
	await _test_home_entry()
	await _test_reference_design()
	await _test_live_stations()
	await _test_new_stain_recipe()
	await _test_told_life_rules()
	await _test_sheets_fit_small_screens()
	if failures == 0:
		print("PASS: 37 Little Laundry gameplay, economy, timer, teaching, recipe film, life rules, layout, home, motion, reference-design and station checks")
		quit(0)
	else:
		push_error("FAIL: %d check(s)" % failures)
		quit(1)

func _expect(condition: bool, message: String) -> void:
	if not condition:
		failures += 1
		push_error(message)

func _test_live_stations() -> void:
	var queue := WashQueue.new()
	queue.rent_machine(0, EconomyRules.MACHINE_RENTAL_SECONDS, 100)
	queue.rent_machine(1, EconomyRules.MACHINE_RENTAL_SECONDS, 100)
	queue.start_job(3, "white", "normal", 100, 300)
	queue.start_job(3, "colored", "normal", 120, 300)
	queue.start_job(3, "dark", "normal", 401, 300)
	var snapshot := queue.to_dictionary()
	var assignments := StationArea.machine_assignments(queue.jobs, WashQueue.MACHINES)
	_expect(assignments[0].group == "dark" and assignments[1].group == "colored" and assignments[2].is_empty(), "Finished machines may take another load without moving another machine's clothes")
	_expect(queue.to_dictionary() == snapshot, "Machine scenery must not mutate the queue")
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.dev_tools_enabled = false
	viewport.add_child(main)
	main.runtime_timer.stop()
	main.active_view = "game"
	main.game.completed_orders = 3
	main.game.set_order(["white_shirt", "silk_blouse", "tshirt", "jeans", "wool_sweater"], [{"id": "coffee", "variant": "dried", "piece": 0}])
	main._render()
	await _settle_ui()
	_expect(main.active_station != null and main.active_station.equipment.is_empty(), "Unpurchased equipment must not appear on the care desk")
	main.game.coins = 10000
	for equipment_id in ["magnifier_lamp", "stain_drawer", "cat_cushion"]:
		_expect(main.game.buy_equipment(equipment_id), "Fixture must purchase " + equipment_id)
	await _settle_ui()
	_expect(main.active_station.equipment.size() == 3, "Purchased equipment must appear on the live desk")
	var lamp: Button = main.active_station.lamp_target
	_expect(is_instance_valid(lamp) and lamp.size.x >= 44 and lamp.size.y >= 44, "The desk lamp needs a usable touch target")
	if is_instance_valid(lamp):
		lamp.pressed.emit()
		await _settle_ui()
		_expect(main.game.lamp_used and main.game.phase == GameState.PHASE_FORMULA and not is_instance_valid(main.active_station.lamp_target), "The visible lamp must read the label only once per order")
	for upgraded in [false, true]:
		for slot in range(EconomyRules.RENTED_MACHINES):
			main.game.wash_queue.rental_ends_at[slot] = int(Time.get_unix_time_from_system()) + EconomyRules.MACHINE_RENTAL_SECONDS if upgraded else 0
		main.game.drying_slots = 6 if upgraded else 2
		main.game.folding_slots = 4 if upgraded else 1
		for dimensions in [Vector2i(320, 568), Vector2i(390, 844), Vector2i(412, 915), Vector2i(600, 960), Vector2i(768, 1024), Vector2i(820, 1180), Vector2i(844, 390), Vector2i(960, 600), Vector2i(1024, 768), Vector2i(1366, 1024)]:
			viewport.size = dimensions
			for phase in [GameState.PHASE_FORMULA, GameState.PHASE_DRY, GameState.PHASE_FOLD, GameState.PHASE_WASH]:
				main.game.phase = phase
				main.game.dry_index = 2
				main.game.fold_index = 2
				var before := SaveData.to_dictionary(main.game)
				main._render()
				await _settle_ui()
				_expect(SaveData.to_dictionary(main.game) == before, "Showing stations must not change progress or currency")
				var bounds: Rect2 = main.root_layout.get_global_rect()
				_expect(bounds.end.x <= dimensions.x + 1 and bounds.end.y <= dimensions.y + 1, "Station layout must fit %s at %s (upgraded: %s, bounds: %s)" % [phase, dimensions, upgraded, bounds])
				if phase == GameState.PHASE_WASH:
					var machines: Node = main.content.find_child("MachineArea", true, false)
					_expect(machines != null and machines.get_child_count() == main.game.machine_count(), "Only owned and rented machines should be visible")
				else:
					var station: Control = main.active_station
					_expect(station != null and station.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Scenery must not intercept cloth gestures")
					if station == null:
						continue
					_expect(Rect2(Vector2.ZERO, station.size).encloses(station.garment.get_rect()), "Clothes must fit inside the station")
					if phase != GameState.PHASE_FORMULA:
						var capacity: int = main.game.drying_slots if phase == GameState.PHASE_DRY else main.game.folding_slots
						_expect(station.capacity == capacity and station.completed.size() == mini(2, capacity), "Visible slots and completed clothes must reflect owned capacity")
						_expect(Rect2(Vector2.ZERO, station.size).encloses(station.slot_rect(capacity - 1)), "The last purchased slot must remain inside the station")
	viewport.queue_free()
	await process_frame

func _test_care_motion() -> void:
	var cloth := FoldCloth.new()
	cloth.sequence = ["left", "right", "up"]
	var previous_area := 1.0
	for count in range(4):
		var pieces: Array[Dictionary] = cloth.pieces_after(count)
		var bounds: Rect2 = pieces[0].rect
		for piece in pieces:
			bounds = bounds.merge(piece.rect)
			var uv: Rect2 = piece.uv
			_expect(uv.position.x >= -0.001 and uv.position.y >= -0.001 and uv.end.x <= 1.001 and uv.end.y <= 1.001, "Fold patches must sample only their own garment texture")
		_expect(bounds.get_area() <= previous_area, "Each completed fold should preserve a smaller folded garment")
		previous_area = bounds.get_area()
	_expect(previous_area < 0.3, "Three folds must visibly compact the garment")
	cloth.free()
	var surface := RubSurface.new()
	var gestures := [0]
	surface.activated.connect(func() -> void: gestures[0] += 1)
	surface._begin(Vector2(20, 20), 0)
	surface._begin(Vector2(20, 20), -1)
	surface._finish(-1)
	surface._finish(0)
	surface._finish(0)
	_expect(gestures[0] == 1, "A touch plus emulated mouse release must complete only one rubbing stroke")
	surface.free()
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	root.add_child(main)
	main.runtime_timer.stop()
	main.active_view = "game"
	main._render()
	await _settle_ui()
	_feel(main.game)
	main.game.toggle_product("glycerin")
	await _settle_ui()
	var stock_before: int = main.game.stock.glycerin
	main._animate_product()
	main._animate_product()
	_expect(main.care_motion.busy and main.game.stock.glycerin == stock_before - 1, "Fast apply taps must consume exactly one dose during animation")
	_expect(SaveData.to_dictionary(main.game).stain_step == GameState.STAIN_ACTION_ONE, "Progress must already be saveable while the movement is playing")
	main.care_motion.cancel()
	await _settle_ui()
	main.game.phase = GameState.PHASE_SORT
	_full_basket(main.game)
	main._render()
	await _settle_ui()
	var basket: Control = main.task_actions.get_child(-1).get_child(0)
	main._animate_sort("white", basket)
	main._animate_sort("white", basket)
	_expect(main.game.garment_index == 1, "Repeated basket taps must not move the next garment during the same flight")
	await _settle_ui()
	main.game.phase = GameState.PHASE_FOLD
	main._render()
	await _settle_ui()
	main._animate_fold("left")
	main._animate_fold("left")
	_expect(main.game.fold_step == 1 and main.game.order_quality == 100, "Duplicate fold input must neither skip a fold nor punish the player")
	main._apply_responsive_layout()
	await _settle_ui()
	_expect(not main.care_motion.busy and main.current_art.completed_folds == 1, "Resizing must settle the animation into the committed folded state")
	main.queue_free()
	await process_frame

func _test_formula_and_stock() -> void:
	var game := GameState.new()
	_expect(game.phase == GameState.PHASE_FEEL, "Every order should start by feeling the fabric")
	_feel(game)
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
	_full_basket(game)
	_complete_stain(game)
	_expect(game.continue_from_formula(), "Completed formula should advance")
	_expect(game.flip_garment(), "Prepare action should advance")
	for garment in GameState.GARMENTS:
		_expect(game.sort_current(garment.group), "Correct basket should accept garment")
	_expect(game.phase == GameState.PHASE_WASH, "Sorting all garments should reach washing")
	var now := 1000
	game.coins += EconomyRules.MACHINE_RENTAL_PRICE
	_expect(game.rent_machine(-1, now) and game.machine_count(now) == 2 and game.coins == 12, "Gold should rent a second machine")
	for group in GameState.WASH_ORDER:
		if game.wash_queue.available_slots(now) == 0:
			now += EconomyRules.WASH_DURATION_SECONDS
		_expect(game.select_wash_group(group, now), "Correct wash order should be accepted")
		_expect(game.run_wash_program(game.load_program(group), now), "Matching wash program should run")
	_expect(now == 1000 + EconomyRules.WASH_DURATION_SECONDS, "Two machines should wash three loads in two rounds")
	_expect(game.phase == GameState.PHASE_WASH, "Loads should remain in timed washing until the last load finishes")
	game.refresh_time(now + EconomyRules.WASH_DURATION_SECONDS)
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
	_expect(game.coins == 12 + EconomyRules.STAINED_PIECE_PRICE + 4 * EconomyRules.CLEAN_PIECE_PRICE, "A perfect basket should pay full price for every piece")
	_expect(game.completed_orders == 1, "Delivery should advance the order rotation")

func _test_wrong_actions() -> void:
	var game := _stocked_fixture()
	_full_basket(game)
	_feel(game)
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
	_expect(game.hearts == EconomyRules.MAX_LIVES and game.piece_quality[0] == 75 and game.order_quality == 95 and game.garment_index == 0, "Care mistakes should lower only that piece's percent without spending a life")
	for garment in GameState.GARMENTS:
		game.sort_current(garment.group)
	_expect(not game.select_wash_group("dark", 1000), "Dark load should not wash before lighter loads")
	_expect(game.hearts == EconomyRules.MAX_LIVES and game.piece_quality[0] == 60 and game.order_quality == 92, "A wrong wash order should lower the pieces of the load it put at risk")
	game.select_wash_group("white", 1000)
	_expect(not game.run_wash_program("delicate", 1000), "Wrong program should be rejected")
	_expect(game.hearts == EconomyRules.MAX_LIVES and game.piece_quality[0] == 42 and game.order_quality == 88 and game.wash_index == 0, "A wrong program should lower the load's pieces without starting a wash")

func _test_responsive_layouts() -> void:
	var viewports := [
		Vector2(320, 568),
		Vector2(360, 800),
		Vector2(390, 844),
		Vector2(412, 915),
		Vector2(600, 960),
		Vector2(768, 1024),
		Vector2(820, 1180),
		Vector2(844, 390),
		Vector2(1024, 768),
		Vector2(1366, 1024),
	]
	for viewport in viewports:
		var layout: Dictionary = Responsive.metrics(viewport)
		_expect(layout.gutter >= Responsive.MIN_GUTTER, "All layouts need a usable outer gutter")
		_expect(layout.content_width > 0.0, "Content width must stay positive")
		_expect(layout.content_width <= Responsive.MAX_CONTENT_WIDTH, "Tablet and desktop content must stay readable")
		_expect(layout.content_width + layout.gutter * 2.0 <= viewport.x + 0.01, "Layout must fit viewport width")
		_expect(layout.size_class in ["compact", "medium", "expanded"], "Every viewport needs a stable size class")
	_expect(Responsive.metrics(Vector2(1366, 768)).wide, "Landscape viewport should be detected")
	_expect(Responsive.metrics(Vector2(768, 1024)).tablet, "A tablet must not inherit phone-only layout decisions")
	_expect(not Responsive.metrics(Vector2(844, 390)).tablet, "A landscape phone remains a phone")
	_expect(Responsive.metrics(Vector2(1366, 768)).content_width > 680.0, "A landscape tablet should use its canvas instead of a phone-width column")
	_expect(Responsive.metrics(Vector2(844, 390)).task_dock_width >= 280.0, "Landscape controls need a usable action rail")
	_expect(Responsive.metrics(Vector2(320, 568)).compact_height, "Short phone should use compact spacing")

func _test_main_scene_layout() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	viewport.add_child(main)
	for _frame in range(3):
		await process_frame
	if not "content" in main:
		_expect(false, "Main scene script failed to load")
		viewport.queue_free()
		return
	var viewport_height: float = main.get_viewport_rect().size.y
	var scroll := main.content.get_parent() as ScrollContainer
	_expect(main.root_layout.size.y >= viewport_height * 0.8, "Game column should fill the screen height")
	_expect(scroll.size.y >= 200.0, "Current screen content must get visible height")
	_expect(main.active_view == "home" and not main.back_button.visible, "The app should open on the resumable home screen")
	_expect(main.task_dock.visible and main.task_actions.find_child("HomeStart", true, false) != null, "Home must keep its start action in the fixed task area")
	main._finish_view_swap("game")
	for _frame in range(3):
		await process_frame
	_expect(main.active_view == "game" and main.back_button.visible and main.journey_row.visible, "Continue should enter gameplay with a visible route back home")
	_expect(not main.nav_row.visible, "Room navigation must not compete with the current care decision")
	viewport.queue_free()

func _test_home_entry() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.dev_tools_enabled = false
	viewport.add_child(main)
	main.runtime_timer.stop()
	await _settle_ui()
	_expect(main.active_view == "home" and main.current_art == null, "Startup must show a lobby, never an active garment")
	_expect(main.content.has_node("HomeRoom") and not main.journey_row.visible, "The lobby must show the room without gameplay step indicators")
	_expect((main.task_actions.find_child("HomeStart", true, false) as Button).text == "Oynamaya başla", "First entry needs an explicit play action")
	for view_id in ["home","workshop","atlas"]:
		_expect(main.nav_buttons[view_id].visible and not main.nav_buttons[view_id].disabled,"Primary navigation is available: " + view_id)
	_expect(main.nav_buttons["atlas"].visible and not main.nav_buttons["atlas"].disabled, "Free notebook is accessible from first entry")
	main._set_active_view("room")
	_expect(main.active_view == "home" and not main.view_transitioning, "Locked room must not bypass progression")
	var before: Dictionary = SaveData.to_dictionary(main.game)
	(main.task_actions.find_child("HomeStart", true, false) as Button).pressed.emit()
	await create_timer(0.4).timeout
	await _settle_ui()
	_expect(main.active_view == "game" and main.current_art != null, "Play must reveal the real care screen")
	_expect(main.game.stain_step == before.stain_step and main.game.stock == before.stock, "Entering play must not spend products or advance care")
	main.game.phase = "fold"
	main.game.fold_step = 1
	main.back_button.pressed.emit()
	await create_timer(0.4).timeout
	await _settle_ui()
	_expect(main.current_art == null and (main.task_actions.find_child("HomeStart", true, false) as Button).text == "Devam et", "Returning mid-fold must restore the garment-free resume lobby")
	(main.task_actions.find_child("HomeStart", true, false) as Button).pressed.emit()
	await create_timer(0.4).timeout
	await _settle_ui()
	_expect(main.game.phase == "fold" and main.game.fold_step == 1, "Resume must preserve the exact fold step")
	main.active_view = "home"
	for language in ["tr", "en"]:
		Localization.set_language(language)
		for dimensions in [Vector2i(320, 568), Vector2i(390, 844), Vector2i(412, 915), Vector2i(600, 960), Vector2i(768, 1024), Vector2i(820, 1180), Vector2i(844, 390), Vector2i(960, 600), Vector2i(1024, 768), Vector2i(1366, 1024)]:
			viewport.size = dimensions
			for orders in [0, 1, 3]:
				main.game.completed_orders = orders
				main.game.discovered_stains.clear()
				if orders > 0:
					main.game.discovered_stains.append("coffee")
				main._render()
				await _settle_ui()
				for control in [main.task_dock, main.nav_row, main.task_actions.find_child("HomeStart", true, false)]:
					var bounds: Rect2 = control.get_global_rect()
					_expect(bounds.position.x >= 0 and bounds.position.y >= 0 and bounds.end.x <= dimensions.x + 1 and bounds.end.y <= dimensions.y + 1, "Home controls must fit %s in %s: %s" % [dimensions, language, bounds])
				var scene_bounds: Rect2 = main.content.get_node("HomeRoom").get_global_rect()
				var scene_area: Rect2 = main.content.get_parent().get_global_rect()
				_expect(scene_bounds.position.y >= scene_area.position.y - 1 and scene_bounds.end.y <= scene_area.end.y + 1, "Home illustration must be fully visible without scrolling at %s in %s" % [dimensions, language])
				_expect(main._view_unlocked("room") == (orders >= 2), "Equipment retains its existing unlock progress")
	main.nav_buttons.workshop.pressed.emit()
	await create_timer(0.4).timeout
	main.content.find_child("WorkshopProducts",true,false).pressed.emit()
	await create_timer(0.4).timeout
	_expect(main.active_view == "closet", "Unlocked lobby shortcut must open its room")
	main.active_view = "home"
	main.settings.reduced_motion = true
	main.care_motion.duration_scale = 0.65
	main._render()
	await _settle_ui()
	_expect(not main.content.get_node("HomeRoom").motion_enabled and main.care_motion.duration_scale < 1.0, "Reduced motion must stop ambient room loops and shorten task motion")
	Localization.set_language("tr")
	viewport.queue_free()
	await process_frame

func _settle_ui() -> void:
	# Synthetic signal steps must respect the shipped 100ms physical repeat guard.
	await create_timer(0.12).timeout
	var deadline := Time.get_ticks_msec() + 4000
	while Time.get_ticks_msec() < deadline:
		var moving := false
		for motion in get_nodes_in_group("care_motion"):
			moving = moving or motion.busy
		if not moving:
			break
		await process_frame
	for _frame in range(8):
		await process_frame

func _test_focused_care_flow() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	viewport.add_child(main)
	main.runtime_timer.stop()
	main.active_view = "game"
	main._render()
	await _settle_ui()
	var cotton := _find_any_button(main.task_actions, "Pamuk")
	_expect(cotton != null and cotton.disabled, "Fabric choices should wait until the garment is tested")
	var pinch: Button = main.content.find_child("FeelTest_pinch", true, false)
	_expect(pinch != null, "Hisset should offer its tests under the garment")
	if pinch != null:
		pinch.pressed.emit()
	await _settle_ui()
	_expect(main.feel_test == "pinch" and main.current_art.find_children("*", "", true, false).any(func(node: Node) -> bool: return node is FabricProbe), "Picking a test should put its gesture surface on the garment")
	main._on_fabric_tested("pinch")
	await _settle_ui()
	cotton = _find_any_button(main.task_actions, "Pamuk")
	_expect(cotton != null and not cotton.disabled and main.game.fabric_tests == ["pinch"], "A finished test should reveal its trait and enable the choices")
	cotton.pressed.emit()
	await _settle_ui()
	_expect(main.game.phase == GameState.PHASE_FORMULA, "Naming the right fabric should open the stain formula")
	# Shipped controls reject events behind demo/teaching overlays. Close them first.
	if main.demo_overlay.visible:
		(main.demo_primary as Button).pressed.emit()
		await _settle_ui()
	if main.modal_overlay.visible:
		(_find_any_button(main.modal_stack, "Anladım") as Button).pressed.emit()
		await _settle_ui()
	main.game.toggle_product("glycerin")
	await _settle_ui()
	var apply: Button = main.task_actions.get_child(-1)
	_expect(not apply.disabled, "Selecting a stocked product must enable the visible apply action")
	apply.pressed.emit()
	await _settle_ui()
	_expect(main.game.stain_step == GameState.STAIN_ACTION_ONE, "The visible apply button must advance care")
	main.help_button.pressed.emit()
	_expect(main.help_overlay.visible and not main.help_text.text.is_empty(), "Help must open a readable explanation without changing care progress")
	main.help_overlay.hide()
	(main.task_actions.get_child(-1) as Button).pressed.emit()
	await _settle_ui()
	main.game.toggle_product("liquid_soap")
	await _settle_ui()
	(main.task_actions.get_child(-1) as Button).pressed.emit()
	await _settle_ui()
	for _tap in range(3):
		(main.task_actions.get_child(-1) as Button).pressed.emit()
		await _settle_ui()
	_expect(main.game.stain_progress == 100, "Guided on-screen actions must remove the first stain")
	(main.task_actions.get_child(-1) as Button).pressed.emit()
	await _settle_ui()
	for _step in CareHints.prep_steps_for(main.game.current_stain().garment):
		(main.task_actions.get_child(-1) as Button).pressed.emit()
		await _settle_ui()
	_expect(main.game.phase == GameState.PHASE_SORT, "One-at-a-time preparation buttons must reach sorting")
	var baskets: HBoxContainer = main.task_actions.get_child(-1)
	(baskets.get_child(0) as Button).pressed.emit()
	await _settle_ui()
	_expect(main.game.phase == GameState.PHASE_WASH, "The first basket must sort the guided white shirt")
	(main.content.find_child("WashBasket_white", true, false) as Button).pressed.emit()
	await _settle_ui()
	(main.content.find_child("WashProgram_normal", true, false) as Button).pressed.emit()
	await _settle_ui()
	_expect(main.game.wash_index == 1 and main.game.phase == GameState.PHASE_WASH, "Program controls must start a real timed wash")
	var waiting_button: Button = main.task_actions.get_child(-1)
	main._on_runtime_tick()
	await _settle_ui()
	_expect(is_instance_valid(waiting_button) and waiting_button == main.task_actions.get_child(-1), "Countdown ticks must not rebuild a control beneath a player's finger")
	main.game.refresh_time(int(Time.get_unix_time_from_system()) + EconomyRules.WASH_DURATION_SECONDS + 1)
	await _settle_ui()
	_expect(not main.modal_overlay.visible and main.task_actions.find_child("DryRisk", true, false) != null,
		"Drying should explain the risk inline and leave the choices usable")
	(main.task_actions.find_child("WorkDry_sun", true, false) as Button).pressed.emit()
	await _settle_ui()
	for _fold in range(3):
		(main.task_actions.get_child(-1) as Button).pressed.emit()
		await _settle_ui()
	_expect(main.game.phase == GameState.PHASE_DELIVERY and main.game.last_delivery_accepted, "The simplified controls must complete a paid first order")
	# Exercise actual Control bounds, not just the layout metrics helper.
	for dimensions in [Vector2i(320, 568), Vector2i(390, 844), Vector2i(412, 915), Vector2i(600, 960), Vector2i(768, 1024), Vector2i(820, 1180), Vector2i(844, 390), Vector2i(960, 600), Vector2i(1024, 768), Vector2i(1366, 1024)]:
		viewport.size = dimensions
		await _settle_ui()
		for phase in ["feel", "formula", "prepare", "sort", "wash", "dry", "fold", "delivery"]:
			main.game.phase = phase
			main.game.stain_step = GameState.STAIN_PRODUCT_ONE
			main.game.garment_index = 0
			main.game.dry_index = 0
			main.game.fold_index = 0
			main.game.fold_step = 0
			main._render()
			await _settle_ui()
			var station := main.content.find_child("WashStationChoices", true, false) as Control
			var actions: Control = station if station != null else main.task_actions
			var bounds: Rect2 = actions.get_global_rect()
			_expect(bounds.end.y <= dimensions.y + 1 and bounds.end.x <= dimensions.x + 1, "%s controls must stay on-screen at %s (bounds: %s)" % [phase, dimensions, bounds])
			if phase == "delivery":
				_expect(main.task_actions.get_child_count() == 1 and main.find_child("ReceiptEconomy",true,false) != null, "Delivery keeps one primary dock action and a separate compact receipt entry")
			else:
				_expect(actions.get_child_count() >= 2, "%s must show its next instruction and tools" % phase)
		for view_id in ["home", "closet", "room", "atlas"]:
			main.game.completed_orders = 3
			main.active_view = view_id
			main._render()
			await _settle_ui()
			_expect(main.root_layout.get_global_rect().end.x <= dimensions.x + 1, "%s must not crop horizontally at %s" % [view_id, dimensions])
		main.active_view = "game"
		main.game.phase = "formula"
		main.game.stain_step = GameState.STAIN_ACTION_ONE
		main._render()
		await _settle_ui()
		_expect(main.task_dock.get_global_rect().end.y <= dimensions.y + 1, "Unfamiliar action choices must fit at %s" % dimensions)
	viewport.queue_free()
	await process_frame

func _test_care_hints() -> void:
	_expect(CareHints.level_for(0, false) == CareHints.LEVEL_CLUE, "Hints should start at the principle clue")
	_expect(CareHints.level_for(1, false) == CareHints.LEVEL_NUDGE, "One miss should narrow the hint")
	_expect(CareHints.level_for(5, false) == CareHints.LEVEL_REVEAL, "Repeated misses should cap at the revealed method")
	_expect(CareHints.level_for(0, true) == CareHints.LEVEL_REVEAL, "Guided or known steps should show the method")
	for stain in _all_variants():
		_expect(not CareHints.principle_for(stain).is_empty(), "%s needs a care principle" % stain.name)
		var answers: Array[String] = [
			GameState.PRODUCTS[stain.product_one].name if not stain.product_one.is_empty() else "",
			CareHints.ACTION_NAMES.get(stain.action_one, ""),
			GameState.PRODUCTS[stain.product_two].name,
			CareHints.ACTION_NAMES.get(stain.action_two, ""),
		]
		for step in range(0 if not stain.product_one.is_empty() else 2, 4):
			var answer: String = answers[step]
			_expect(not answer.is_empty(), "%s step %d needs a readable answer name" % [stain.name, step + 1])
			var clue := CareHints.formula_hint(stain, step, CareHints.LEVEL_CLUE, answer)
			var nudge := CareHints.formula_hint(stain, step, CareHints.LEVEL_NUDGE, answer)
			var reveal := CareHints.formula_hint(stain, step, CareHints.LEVEL_REVEAL, answer)
			_expect(not clue.is_empty() and nudge.length() > clue.length(), "%s step %d needs a clue and a longer nudge" % [stain.name, step + 1])
			_expect(clue.findn(answer) < 0, "%s step %d clue must teach without naming %s" % [stain.name, step + 1, answer])
			_expect(reveal.contains(answer), "%s step %d reveal must name %s" % [stain.name, step + 1, answer])
	for product_id in GameState.PRODUCTS:
		_expect(CareHints.PRODUCT_NOTES.has(product_id), "%s needs a product note" % product_id)
	for action_id in GameState.STAIN_ACTIONS:
		_expect(CareHints.ACTION_NOTES.has(action_id) and CareHints.ACTION_NAMES.has(action_id), "%s needs a how-to note and name" % action_id)
	for garment in GameState.GARMENTS:
		var hints: Dictionary = CareHints.GARMENT_HINTS.get(garment.name, {})
		_expect(hints.get("sort", []).size() == 3 and hints.get("dry", []).size() == 3 and hints.has("fold"), "%s needs sort, dry and fold hints" % garment.name)
	for group in GameState.WASH_ORDER:
		_expect(CareHints.WASH_GROUP_HINTS.get(group, []).size() == 3, "%s load needs order hints" % group)
	_expect(CareHints.program_hint(["İpek bluz"], CareHints.LEVEL_CLUE, "Hassas").contains("İpek bluz"), "A delicate load hint should name its delicate pieces")
	_expect(not CareHints.program_hint([], CareHints.LEVEL_CLUE, "Normal").is_empty(), "A sturdy load needs a hint too")
	_expect(CareHints.PROGRAM_NOTES.has("normal") and CareHints.PROGRAM_NOTES.has("delicate"), "Both programs need notes")
	for stain in _all_variants():
		var steps: Array[String] = CareHints.prep_steps_for(stain.garment)
		_expect(not steps.is_empty() and steps[-1] == "flip", "%s preparation should end by turning it inside out" % stain.garment)
		for step_id in steps:
			_expect(CareHints.PREP_STEPS.has(step_id), "Preparation step %s needs copy" % step_id)

func _test_drag_drop_contract() -> void:
	var basket := BasketTarget.new()
	basket.group_id = "white"
	_expect(basket._can_drop_data(Vector2.ZERO, {"kind": "garment", "index": 0}), "Basket should accept garment drag payload")
	_expect(not basket._can_drop_data(Vector2.ZERO, {"kind": "product"}), "Basket should reject unrelated drag payload")
	basket.free()

func _test_dry_fold_and_swipes() -> void:
	var game := GameState.new()
	_full_basket(game)
	game.phase = GameState.PHASE_DRY
	_expect(not game.dry_current("flat"), "Shirt should not be dried flat")
	_expect(game.hearts == EconomyRules.MAX_LIVES and game.piece_quality[0] == 90 and game.dry_index == 0, "Wrong drying should lower that piece without advancing")
	for garment in GameState.GARMENTS:
		_expect(game.dry_current(garment.dry_method), "Care label drying method should work")
	_expect(game.phase == GameState.PHASE_FOLD, "Drying should advance to folding")
	_expect(not game.fold_current("down"), "Wrong fold direction should be rejected")
	_expect(game.hearts == EconomyRules.MAX_LIVES and game.piece_quality[0] == 85 and game.fold_step == 0, "Wrong fold should lower that piece without advancing")
	_expect(SwipePad.direction_for_delta(Vector2(-60, 5)) == "left", "Horizontal swipe should resolve left")
	_expect(SwipePad.direction_for_delta(Vector2(3, -60)) == "up", "Vertical swipe should resolve up")
	_expect(SwipePad.direction_for_delta(Vector2(10, 5)).is_empty(), "Short movement should not count as a swipe")

func _test_meta_progress_and_save_data() -> void:
	var game := GameState.new()
	# This fixture exercises legacy shelf/save behavior, with preserved product access.
	game.legacy_free_play = true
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
	game.set_order(["white_shirt", "silk_blouse", "jeans", "tshirt", "wool_sweater"], [{"id": "ink", "variant": "silk", "piece": 1}, {"id": "mud", "variant": "denim", "piece": 2}])
	game.stain_index = 1
	game.piece_quality.assign([60, 100, 100, 100, 60])
	game.phase = GameState.PHASE_SORT
	game.garment_index = 2
	game.stain_clean_counts = {"coffee": 3}
	game.recent_order_percents.assign([55, 40])
	game.support_reward_claimed = true
	game.product_ad_day = 20000
	game.product_ads_used = 2
	game.store_revealed = true
	var snapshot := SaveData.to_dictionary(game)
	var restored := GameState.new()
	SaveData.apply_dictionary(restored, snapshot)
	_expect(restored.coins == 80 and restored.stock.salt == 12, "Saved economy should round-trip")
	_expect(restored.discovered_stains.has("coffee"), "Atlas discoveries should round-trip")
	_expect(restored.completed_orders == 5, "Order rotation should round-trip")
	_expect(restored.phase == GameState.PHASE_SORT and restored.order_percent() == 84 and restored.piece_quality[0] == 60 and restored.garment_index == 2, "In-progress order should round-trip")
	_expect(restored.order_garments == game.order_garments and restored.order_stains == game.order_stains and restored.stain_index == 1, "The basket and its stained pieces should round-trip")
	_expect(restored.seen_stains.has("ink:silk") and restored.stain_clean_counts.get("coffee") == 3 and restored.recent_order_percents == [55, 40], "Stain book pages, clean counts and recent results should round-trip")
	_expect(restored.support_reward_claimed, "One-use support reward state should round-trip")
	_expect(restored.product_ad_day == 20000 and restored.product_ads_used == 2 and restored.store_revealed, "Daily ad refills and store reveal should round-trip")
	restored.reset()
	_expect(restored.coins == 80 and restored.stock.salt == 12, "New basket should preserve meta progress")

func _test_all_stain_formulas() -> void:
	for variant in _all_variants():
		var game := _stocked_fixture()
		game.set_order([variant.garment_type], [{"id": variant.id, "variant": variant.variant, "piece": 0}])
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
	_feel(game)
	game.feedback_event.connect(func(success: bool, _intensity: String) -> void: results.append(success))
	game.toggle_product("vinegar")
	game.apply_formula()
	game.toggle_product("glycerin")
	game.apply_formula()
	_expect(results == [false, true], "Game actions should emit error and success feedback events")

func _test_timed_wash_queue_and_upgrades() -> void:
	var queue := WashQueue.new()
	var first := queue.start_job(0, "white", "normal", 1000)
	_expect(not first.is_empty(), "An empty machine should accept a wash job")
	_expect(queue.start_job(0, "colored", "delicate", 1000).is_empty(), "A single busy machine should reject another job")
	_expect(EconomyRules.WASH_DURATION_SECONDS == 180, "A load washes for three minutes")
	_expect(not queue.order_is_ready(0, 1, 1179), "A wash must not finish before three minutes")
	_expect(queue.order_is_ready(0, 1, 1180), "A wash should finish after three minutes")
	var game := GameState.new()
	game.coins = 1200
	_expect(not game.upgrade_station("machine") and game.coins == 1200, "The second machine is rented, never bought for good")
	_expect(game.upgrade_station("drying"), "Coins should buy another drying slot")
	_expect(game.drying_slots == 3, "Drying capacity should increase")
	_expect(game.side_care_limit() == 3, "A purchased hanger should add one staged side-care job")
	_expect(game.upgrade_station("folding"), "Coins should buy another folding shelf")
	_expect(game.side_care_limit() == 4, "A purchased folding shelf should add one staged side-care job")
	_test_machine_rental()

# One machine is owned; the other two are rented one by one for a short while,
# can be rented again or extended as often as the player likes, and never
# strand a load.
func _test_machine_rental() -> void:
	var price := EconomyRules.MACHINE_RENTAL_PRICE
	var rental := EconomyRules.MACHINE_RENTAL_SECONDS
	var wash := EconomyRules.WASH_DURATION_SECONDS
	var game := GameState.new()
	# Loading a save refreshes timers with the real clock, so start from it.
	var now := int(Time.get_unix_time_from_system())
	_expect(WashQueue.MACHINES == 3 and game.machine_count(now) == 1, "A new laundry owns one of its three machines")
	game.coins = price - 1
	_expect(not game.rent_machine(-1, now) and game.coins == price - 1 and game.machine_count(now) == 1, "Renting needs enough gold")
	game.coins = price * 10
	_expect(game.rent_machine(-1, now) and game.coins == price * 9 and game.machine_count(now) == 2 and game.machine_rental_seconds_left(0, now) == rental, "Gold should rent machine 2 for its configured time")
	_expect(game.rent_machine(-1, now + 60) and game.coins == price * 8 and game.machine_count(now) == 3 and game.machine_rental_seconds_left(1, now + 60) == rental, "Gold should rent machine 3 on its own timer")
	_expect(not game.can_rent_machine(-1, now) and not game.rent_machine(-1, now) and game.coins == price * 8, "There is no fourth machine to rent")
	_expect(game.rent_machine(0, now) and game.machine_rental_seconds_left(0, now) == rental * 2 and game.coins == price * 7, "A running rental can be extended")
	_expect(EconomyRules.MACHINE_RENTAL_MAX_SECONDS == rental * 2 and not game.can_rent_machine(0, now) and not game.rent_machine(0, now) and game.coins == price * 7, "Extensions stop at the maximum time left")
	_expect(not game.can_rent_machine(1, now) and game.can_rent_machine(1, now + 60) and game.can_rent_machine(0, now + rental), "Each machine's extension follows its own time left")
	var saved := SaveData.to_dictionary(game)
	var restored := GameState.new()
	SaveData.apply_dictionary(restored, saved)
	_expect(restored.machine_count(now) == 3 and restored.machine_rental_seconds_left(0, now) == rental * 2 and restored.machine_rental_seconds_left(1, now) == rental + 60, "Rentals should survive saving and loading")
	# All three loads wash at once; machine 3's rental ends while they run.
	var ends := now + 60 + rental
	var start := ends - wash + 10
	game.completed_orders = 3
	_full_basket(game)
	game.phase = GameState.PHASE_WASH
	for group in GameState.WASH_ORDER:
		game.select_wash_group(group, start)
		game.run_wash_program(game.load_program(group), start)
	var jobs: Array[Dictionary] = game.wash_queue.jobs_for_order(3)
	_expect(jobs.size() == 3 and WashQueue.machine_of(jobs[0]) == 0 and WashQueue.machine_of(jobs[1]) == 1 and WashQueue.machine_of(jobs[2]) == 2, "Three machines wash all three loads at once, owned machine first")
	game.feedback = ""
	game.refresh_time(ends)
	_expect(game.machine_count(ends) == 2 and game.wash_queue.rental_ends_at[1] == 0 and game.wash_queue.rental_active(0, ends) and game.feedback.contains("3"), "An ended rental removes only its own machine and tells the player")
	_expect(game.wash_queue.running_count(ends) == 3 and game.wash_queue.visible_machines(ends).size() == 3, "A rented machine still finishes the load inside it")
	game.refresh_time(start + wash)
	_expect(game.phase == GameState.PHASE_DRY, "Three machines finish the whole order in one wash round")
	_expect(game.rent_machine(-1, start + wash) and game.machine_count(start + wash) == 3 and game.machine_rental_seconds_left(1, start + wash) == rental, "An ended rental can be rented again")
	# Only machine 3 is rented; its rental ends before its load does.
	var queue := WashQueue.new()
	queue.rent_machine(1, 100, 0)
	queue.start_job(0, "white", "normal", 0, 200)
	queue.start_job(0, "colored", "normal", 10, 150)
	_expect(WashQueue.machine_of(queue.jobs[1]) == 2 and queue.visible_machines(20) == [0, 2], "With only machine 3 rented, machines 1 and 3 are shown")
	_expect(queue.frees_up_at(20) == 200, "A load in a rental that ends first must not promise a free machine")
	_expect(queue.visible_machines(170) == [0], "A rented machine leaves once its last load is done")
	# Machine 2's rental ends while its load runs and the owned machine is free.
	queue = WashQueue.new()
	queue.rent_machine(0, 100, 0)
	queue.start_job(0, "white", "normal", 0, 50)
	queue.start_job(0, "colored", "normal", 0, 180)
	_expect(queue.machine_count(120) == 1 and queue.visible_machines(120) == [0, 1], "An ended rental still shows its machine until the load inside finishes")
	_expect(not queue.start_job(0, "dark", "normal", 120, 180).is_empty() and WashQueue.machine_of(queue.jobs[2]) == 0, "A leftover load in a rented machine must not block the owned machine")

func _test_quality_lives_and_delivery() -> void:
	var poor := _stocked_fixture()
	_full_basket(poor)
	poor.piece_quality.assign([10, 20, 10, 20, 30])
	_fold_last_piece(poor)
	_expect(poor.phase == GameState.PHASE_DELIVERY and poor.last_delivery_accepted and poor.completed_orders == 1, "Every delivery should be accepted; there is no rewash")
	_expect(poor.last_payment == 0 and poor.coins == 12 and poor.hearts == EconomyRules.MAX_LIVES - 1, "An order below 20 percent pays nothing and costs a life")
	var partial := _stocked_fixture()
	_full_basket(partial)
	partial.piece_quality.assign([100, 50, 100, 100, 100])
	_fold_last_piece(partial)
	_expect(partial.last_payment == 30 + 5 + 30, "Fully cleaned pieces pay full price and the rest pay their percent")
	_expect(partial.receipt().size() == 5 and partial.receipt()[0].stained and partial.receipt()[1].payment == 5, "The receipt should list every piece with its pay")
	var silk := _stocked_fixture()
	silk.set_order(["silk_blouse"], [{"id": "ink", "variant": "silk", "piece": 0}])
	_feel(silk)
	silk.toggle_product("alcohol")
	_expect(not silk.apply_formula(), "Alcohol must not be accepted on silk")
	_expect(silk.hearts == EconomyRules.MAX_LIVES - 1 and silk.piece_quality[0] == 100 - EconomyRules.PENALTY_FABRIC_DAMAGE and silk.stock.alcohol == 3, "Fabric damage costs a life, the piece's percent and the dose")
	silk.toggle_product("vinegar")
	silk.apply_formula()
	_expect(silk.hearts == EconomyRules.MAX_LIVES - 1, "Ordinary wrong products must not cost a life")
	var game := _stocked_fixture()
	game.hearts = 0
	game.next_life_at = 2100
	_expect(not game.reset(2050), "Zero lives should temporarily block a new order")
	game.refresh_time(2100)
	_expect(game.hearts == 1, "A life should regenerate for free when its timer completes")
	_test_life_rules()

# Damage/lost-order lives are capped per order; the separate teaching test
# also covers the existing drying rule and harmless-product exemption.
func _test_life_rules() -> void:
	var game := GameState.new()
	game.completed_orders = 3
	_full_basket(game)
	game.phase = GameState.PHASE_WASH
	game.select_wash_group("white", 1000)
	_expect(not game.run_wash_program("delicate", 1000) and game.hearts == EconomyRules.MAX_LIVES, "The delicate program on a sturdy load costs percent, not a life")
	game.run_wash_program("normal", 1000)
	var later := 1000 + EconomyRules.WASH_DURATION_SECONDS
	game.select_wash_group("colored", later)
	_expect(not game.run_wash_program("normal", later) and game.hearts == EconomyRules.MAX_LIVES - 1 and game.order_lives_lost == 1, "The normal program on a delicate load wears it out and costs a life")
	var charged: Array[int] = game.piece_quality.duplicate()
	_expect(not game.run_wash_program("normal", later) and game.hearts == EconomyRules.MAX_LIVES - 1 and game.piece_quality == charged, "Tapping the same wrong program again must not charge the load twice")
	var order_game := GameState.new()
	order_game.completed_orders = 3
	_full_basket(order_game)
	order_game.phase = GameState.PHASE_WASH
	order_game.select_wash_group("dark", 1000)
	var after_first: Array[int] = order_game.piece_quality.duplicate()
	order_game.select_wash_group("dark", 1000)
	_expect(after_first != [100, 100, 100, 100, 100] and order_game.piece_quality == after_first, "A wrong wash order is charged once per load")
	var restored := GameState.new()
	SaveData.apply_dictionary(restored, SaveData.to_dictionary(order_game))
	_expect(restored.charged_wash_mistakes == ["order:white"], "Charged wash mistakes should survive a reload")
	var failed := GameState.new()
	failed.set_order(["white_shirt"], [{"id": "coffee", "variant": "dried", "piece": 0}])
	failed.piece_quality.assign([10])
	var events: Array = []
	var losses: Array[int] = [0]
	failed.feedback_event.connect(func(success: bool, intensity: String) -> void: events.append([success, intensity]))
	failed.life_lost.connect(func() -> void: losses[0] += 1)
	_fold_last_piece(failed)
	_expect(events[-1] == [false, "error"] and losses[0] == 1 and failed.hearts == EconomyRules.MAX_LIVES - 1, "An unpaid delivery costs a life without a celebration")
	var hot := GameState.new()
	hot.set_order(["white_shirt"], [{"id": "coffee", "variant": "dried", "piece": 0}])
	_feel(hot)
	hot.toggle_product("glycerin")
	hot.apply_formula()
	hot.perform_stain_action("hot_water")
	_expect(hot.hearts == EconomyRules.MAX_LIVES - 1, "Hot water that sets a stain costs a life")
	hot.perform_stain_action("hot_water")
	_expect(hot.hearts == EconomyRules.MAX_LIVES - 2 and hot.order_lives_lost == EconomyRules.MAX_LIVES_LOST_PER_ORDER, "A second ruin in the same order costs a second life")
	hot.perform_stain_action("hot_water")
	_expect(hot.hearts == EconomyRules.MAX_LIVES - 2 and not hot.feedback.contains(tr("1 can gitti.")), "An order never costs more than its life cap")
	hot.phase = GameState.PHASE_DELIVERY
	hot.reset(1000)
	_expect(hot.order_lives_lost == 0, "A new order starts with a fresh life cap")

func _test_monetization_grants() -> void:
	var game := GameState.new()
	var service := MonetizationService.new()
	_expect(not service.mock_mode and not service.store_available and not service.rewarded_ads_available, "Unconfigured adapters expose no mock commerce")
	_expect(service.fulfill_verified_purchase(game, "gold_250", "tx-1"), "Verified coin purchase should be granted")
	_expect(game.coins == 262, "Coin purchase should add its declared amount")
	_expect(not service.fulfill_verified_purchase(game, "gold_250", "tx-1"), "Duplicate transaction must not grant twice")
	game.hearts = 3
	game.stock.glycerin = 0
	var stock := game.stock.duplicate()
	var chapter := game.chapters.to_dictionary()
	_expect(not service.fulfill_rewarded_ad(game, "life_refill", 1000, "old-life"), "An ad cannot grant a life")
	_expect(not service.fulfill_rewarded_ad(game, "product_refill:glycerin", 1000, "old-dose"), "An ad cannot grant a dose")
	_expect(not service.fulfill_rewarded_ad(game, "gold_reward", 1000, ""), "A callback needs a completion identity")
	_expect(service.fulfill_rewarded_ad(game, "gold_reward", 1000, "ad-1"), "Completed ad grants its announced gold")
	_expect(game.coins == 270 and game.hearts == 3 and game.stock == stock and game.chapters.to_dictionary() == chapter, "An ad only adds gold")
	_expect(not service.fulfill_rewarded_ad(game, "gold_reward", 1001, "ad-2"), "A distinct rapid completion still respects cooldown")
	var resumed := GameState.new()
	_expect(SaveData.apply_dictionary(resumed, JSON.parse_string(JSON.stringify(SaveData.to_dictionary(game)))), "Commerce history reloads")
	_expect(not service.fulfill_rewarded_ad(resumed, "gold_reward", 1600, "ad-1"), "Completed ID is rejected after reload and cooldown")
	_expect(service.fulfill_rewarded_ad(resumed, "gold_reward", 1600, "ad-2") and resumed.coins == 278, "Another actual completion grants once after cooldown")
	_expect(not service.complete_mock_purchase(resumed, "gold_250") and not service.complete_mock_ad(resumed, "gold_reward", 2200, "mock"), "Mock grants are disabled by default")
	service.enable_debug_mock()
	_expect(not service.request_purchase("shelf_glycerin") and not service.complete_mock_purchase(resumed, "shelf_glycerin"), "A mock cannot order or grant a retired SKU")
	_expect(service.complete_mock_purchase(resumed, "gold_250") and resumed.coins == 528, "A debug gold purchase goes through the wallet")
	service.free()

func _test_side_care_during_wash() -> void:
	var game := GameState.new()
	game.completed_orders = 2
	game.phase = GameState.PHASE_WASH
	game.wash_queue.start_job(0, "white", "normal", 1000)
	_expect(game.start_side_care(1000), "A running washer should unlock a side-care task")
	var stain: Dictionary = game.current_side_stain()
	var starting_coins: int = game.coins
	_expect(game.apply_side_product(stain.product_one, 1000), "Side care should consume the correct first product")
	_expect(game.perform_side_action(stain.action_one, 1000), "Side care should accept the correct first action")
	_expect(game.apply_side_product(stain.product_two, 1000), "Side care should consume the correct second product")
	while game.side_task_stain_index >= 0:
		_expect(game.perform_side_action(stain.action_two, 1000), "Side care should accept its finishing action")
	_expect(game.coins == starting_coins + EconomyRules.SIDE_CARE_REWARD, "Completing side care should grant its declared coin reward")
	_expect(game.side_tasks_completed == 1 and game.order_quality == 100, "Side care should not change the main order quality")

func _test_progressive_disclosure() -> void:
	_expect(ProgressionRules.feature_unlocked("home", 0), "The home screen should always be available")
	_expect(ProgressionRules.feature_unlocked("game", 0), "The core game should be visible from the start")
	_expect(not ProgressionRules.feature_unlocked("closet", 0), "The closet should stay hidden during the first guided order")
	_expect(ProgressionRules.feature_unlocked("closet", 1), "The closet should unlock after one completed order")
	_expect(not ProgressionRules.feature_unlocked("side_care", 1), "Side work should not appear before its explanation stage")
	_expect(ProgressionRules.feature_unlocked("side_care", 2), "Side work should unlock with laundry management")
	_expect(not ProgressionRules.feature_unlocked("offers", 2), "Offers should remain hidden until the mastery stage")
	_expect(ProgressionRules.feature_unlocked("offers", 3), "Optional offers should unlock after three completed orders")
	_expect(ProgressionRules.product_choice_count(0) == 3 and ProgressionRules.product_choice_count(2) == 10, "Product choices should grow from guided to full complexity")
	_expect(FileAccess.file_exists("res://assets/fonts/Nunito-Variable.ttf"), "The bundled interface font should be available")

func _test_staged_order_complexity() -> void:
	var game := GameState.new()
	_expect(game.active_garments().size() == 1 and game.active_wash_order() == ["white"], "The first guided order should contain one garment and one load")
	game.completed_orders = 1
	game.reset(1000)
	_expect(game.active_garments().size() == 1 and game.chapter_summary().index == 0, "Order count does not unlock new content without delivering the goal")
	DevTools.jump_to_stage(game, 1)
	_expect(game.active_garments().size() == 2 and game.current_stain().id == "oil" and not game.order_garments.has("silk_blouse"), "Chapter 2 guarantees oil without leaking locked silk")
	game.completed_orders = 2
	game.reset(1000)
	_expect(game.chapter_summary().index == 1, "Further order count changes cannot unlock the next chapter")
	DevTools.jump_to_stage(game, 2)
	_expect(game.active_garments().size() == 3 and game.current_stain().id == "grass", "Chapter 3 guarantees grass with a larger eligible basket")
	var legacy := GameState.new()
	SaveData.apply_dictionary(legacy, {"version": 4, "completed_orders": 0, "phase": GameState.PHASE_SORT, "garment_index": 3})
	_expect(legacy.active_garments().size() == 5 and legacy.garment_index == 3, "Older in-progress saves should retain the full legacy order size")

func _test_learning_wash_boost() -> void:
	_expect(ProgressionRules.wash_duration_seconds(0) == 15 and ProgressionRules.wash_duration_seconds(1) == 45 and ProgressionRules.wash_duration_seconds(2) == 90, "Learning orders should use short, gradually longer washes")
	_expect(ProgressionRules.wash_duration_seconds(3) == EconomyRules.WASH_DURATION_SECONDS and not ProgressionRules.wash_boosted(3), "The wash boost should end after the learning stages")
	var game := GameState.new()
	_complete_stain(game)
	game.continue_from_formula()
	game.flip_garment()
	game.sort_current("white")
	var now := 1000
	_expect(game.select_wash_group("white", now) and game.run_wash_program("normal", now), "The guided load should start washing")
	game.refresh_time(now + 14)
	_expect(game.phase == GameState.PHASE_WASH, "The boosted first wash should still show a real countdown")
	game.refresh_time(now + 15)
	_expect(game.phase == GameState.PHASE_DRY, "The first guided wash should finish in fifteen seconds")
	var veteran := GameState.new()
	veteran.completed_orders = 3
	_full_basket(veteran)
	veteran.phase = GameState.PHASE_WASH
	veteran.select_wash_group("white", now)
	veteran.run_wash_program("normal", now)
	var jobs: Array[Dictionary] = veteran.wash_queue.jobs_for_order(3)
	_expect(jobs.size() == 1 and int(jobs[0].finishes_at) - now == EconomyRules.WASH_DURATION_SECONDS, "Mastery orders should keep the full wash time")

func _test_daily_product_ads_and_store() -> void:
	var game := _stocked_fixture()
	game.coins = 0
	var now := 1_000_000
	for attempt in range(EconomyRules.PRODUCT_AD_DAILY_LIMIT):
		game.stock.alcohol = 0
		_expect(game.claim_emergency_dose("alcohol", now + attempt), "Free help can add a missing dose")
		_expect(game.stock.alcohol == 1, "Free help adds a single dose")
	game.stock.alcohol = 0
	_expect(game.product_ads_left(now) == 0 and not game.claim_emergency_dose("alcohol", now), "The legacy daily allowance is preserved")
	_expect(game.product_ads_left(now + 86400) == EconomyRules.PRODUCT_AD_DAILY_LIMIT, "Free help resets on the next local day")
	_expect(game.claim_emergency_dose("alcohol", now + 86400), "Free help remains available without ads")
	game.stock.glycerin = 1
	_expect(not game.store_purchasable("shelf_glycerin") and not game.store_purchasable("lives_full"), "New shelf and life sales are retired")
	_expect(game.grant_verified_purchase("shelf_glycerin", "tx-shelf") and game.stock.glycerin == game.shelf_capacity("glycerin"), "An already verified legacy transaction retains its grant")
	var resumed := GameState.new()
	_expect(SaveData.apply_dictionary(resumed, SaveData.to_dictionary(game)), "Legacy grant reloads")
	_expect(resumed.stock.glycerin == game.stock.glycerin and not resumed.grant_verified_purchase("shelf_glycerin", "tx-shelf"), "Legacy grant is retained without replay")
	for store_id in EconomyRules.NEW_STORE_PRODUCTS:
		_expect(not MonetizationService.MOCK_PRICES.get(store_id, {}).is_empty(), "%s needs a test price" % store_id)
	for product_id in GameState.PRODUCTS:
		_expect(EconomyRules.STORE_PRODUCTS.has(EconomyRules.shelf_store_id(product_id)), "%s keeps its old verified SKU" % product_id)
	_expect(not game.store_revealed and not ProgressionRules.feature_unlocked("store", 0), "The store should stay hidden early on")
	game.reveal_store()
	_expect(game.store_revealed, "The existing store link can reveal it")

func _test_localization_and_settings() -> void:
	Localization.set_language("tr")
	_expect(Localization.text("Oynamaya başla") == "Oynamaya başla", "Turkish must not fall back to the English table")
	Localization.set_language("en")
	_expect(Localization.text("Oynamaya başla") == "Start playing" and Localization.text("Kahve") == "Coffee", "English should translate UI and data text")
	_expect(CareHints.stain_principle("coffee").begins_with("Dried coffee"), "Hints should be translated when returned")
	Localization.set_language("tr")
	var messages: Dictionary = EnglishMessages.MESSAGES
	var pattern := RegEx.new()
	pattern.compile("(?:\\btr|\\b_t|translate)\\(\"((?:[^\"\\\\]|\\\\.)*)\"")
	var specifiers := RegEx.new()
	specifiers.compile("%[sd%]")
	for file_name in DirAccess.get_files_at("res://scripts"):
		if not file_name.ends_with(".gd") or file_name == "locale_en.gd":
			continue
		var source := FileAccess.get_file_as_string("res://scripts/" + file_name)
		for found in pattern.search_all(source):
			var key := found.get_string(1).replace("\\n", "\n").replace("\\\"", "\"")
			if key == "Normal":
				continue
			_expect(messages.has(key), "%s: missing English text for \"%s\"" % [file_name, key])
	var data_keys: Array = []
	for stain in _all_variants():
		data_keys.append_array([stain.name, stain.garment, stain.warning, stain.variant_label, CareHints.principle_for(stain)])
	for product in GameState.PRODUCTS.values():
		data_keys.append(product.name)
	for garment in GameState.GARMENTS:
		data_keys.append(garment.name)
	data_keys.append_array(GameState.STAIN_ACTIONS.values())
	for table in [CareHints.PRODUCT_NOTES, CareHints.ACTION_NOTES, CareHints.ACTION_NAMES]:
		data_keys.append_array(table.values())
	for hint in CareHints.STAIN_HINTS.values() + CareHints.VARIANT_HINTS.values():
		data_keys.append(hint.principle)
		for step in hint.get("steps", []):
			data_keys.append_array([step.clue, step.nudge, step.why])
	data_keys.append_array(CareHints.DELICATE_LOAD_HINTS + CareHints.STURDY_LOAD_HINTS)
	data_keys.append_array(ProgressionRules.STAGE_NAMES)
	for key in data_keys:
		_expect(messages.has(key), "Missing English text for data \"%s\"" % key)
	var all_sources := ""
	for file_name in DirAccess.get_files_at("res://scripts"):
		if file_name.ends_with(".gd") and file_name != "locale_en.gd":
			all_sources += FileAccess.get_file_as_string("res://scripts/" + file_name)
	for key in messages:
		_expect(all_sources.contains(key.replace("\n", "\\n")), "Unused English entry should be removed: \"%s\"" % key)
	for key in messages:
		var source_specifiers := specifiers.search_all(key).map(func(m): return m.get_string())
		var english_specifiers := specifiers.search_all(messages[key]).map(func(m): return m.get_string())
		_expect(source_specifiers == english_specifiers, "Format specifiers must match for \"%s\"" % key)
	var settings_path := "user://test_settings.cfg"
	var settings := AppSettings.new()
	settings.path = settings_path
	settings.language = "en"
	settings.sound_enabled = false
	settings.reduced_motion = true
	settings.notifications_enabled = false
	settings.dev_fast_wash = true
	_expect(settings.save_to_disk(), "Settings should save")
	var restored := AppSettings.new()
	restored.path = settings_path
	restored.load_from_disk()
	_expect(restored.language == "en" and not restored.sound_enabled and restored.haptics_enabled and restored.reduced_motion and not restored.notifications_enabled, "Settings should round-trip")
	_expect(restored.dev_fast_wash and not restored.dev_skip_ads, "Developer boosts should round-trip")
	DirAccess.remove_absolute(ProjectSettings.globalize_path(settings_path))

func _test_notification_plan() -> void:
	var service := NotificationService.new()
	service.persist = false
	var game := GameState.new()
	game.completed_orders = 3
	_full_basket(game)
	game.phase = GameState.PHASE_WASH
	game.select_wash_group("white", 1000)
	game.run_wash_program("normal", 1000)
	var plan: Array[Dictionary] = service.plan_for(game, 1000)
	_expect(plan.size() == 1 and plan[0].id == NotificationService.WASH_READY_ID and plan[0].fire_at == 1000 + EconomyRules.WASH_DURATION_SECONDS, "A running wash should plan a machine-free reminder when it ends")
	game.hearts = 3
	game.next_life_at = 2000
	plan = service.plan_for(game, 1000)
	_expect(plan.size() == 2 and plan[1].fire_at == 2000 + EconomyRules.LIFE_REGEN_SECONDS, "Missing lives should plan a reminder for when all lives are full")
	service.schedule_for_game(game, 1000)
	_expect(service.pending.size() == 2, "Leaving the game should schedule every planned reminder")
	var delivered: Array[String] = []
	service.delivered.connect(func(title: String, _body: String) -> void: delivered.append(title))
	_expect(service.deliver_due(1000 + EconomyRules.WASH_DURATION_SECONDS).size() == 1 and delivered.size() == 1, "Only reminders that are due should be shown on return")
	_expect(service.pending.is_empty(), "Returning to the game should cancel the remaining reminders")
	service.enabled = false
	service.schedule_for_game(game, 1000)
	_expect(service.pending.is_empty(), "Disabled notifications must not be scheduled")
	service.free()

func _test_dev_tools() -> void:
	var game := GameState.new()
	DevTools.add_coins(game, 5000)
	_expect(game.coins == 5012, "The dev area should add any amount of gold")
	DevTools.add_coins(game, -99999)
	_expect(game.coins == 0, "Removing gold must not go below zero")
	game.hearts = 1
	DevTools.refill_lives(game)
	game.stock.glycerin = 0
	DevTools.fill_all_shelves(game)
	_expect(game.hearts == EconomyRules.MAX_LIVES and game.stock.glycerin == game.shelf_capacity("glycerin"), "Dev refills should restore lives and shelves")
	game.product_ad_day = EconomyRules.local_day(1000)
	game.product_ads_used = EconomyRules.PRODUCT_AD_DAILY_LIMIT
	DevTools.reset_product_ads(game)
	_expect(game.product_ads_left(1000) == EconomyRules.PRODUCT_AD_DAILY_LIMIT, "Dev should renew daily ad refills")
	DevTools.apply_boosts(game, true, true, true)
	game.completed_orders = 3
	_full_basket(game)
	game.phase = GameState.PHASE_WASH
	game.select_wash_group("white", 1000)
	game.run_wash_program("normal", 1000)
	var job: Dictionary = game.wash_queue.jobs_for_order(3)[0]
	_expect(int(job.finishes_at) - 1000 == DevTools.FAST_WASH_SECONDS, "Fast wash should shorten newly started loads")
	DevTools.finish_washes(game, 1001)
	_expect(game.wash_queue.jobs_for_order(3)[0].status == "ready", "Finishing washes should complete running loads")
	game.phase = GameState.PHASE_FORMULA
	game.stain_step = GameState.STAIN_PRODUCT_ONE
	var stain: Dictionary = game.current_stain()
	var doses: int = game.stock[stain.product_one]
	game.toggle_product(stain.product_one)
	game.apply_formula()
	_expect(game.stock[stain.product_one] == doses, "Infinite stock should keep doses")
	var hearts: int = game.hearts
	game._lose_life(1000)
	_expect(game.hearts == hearts, "Infinite lives should prevent life loss")
	DevTools.apply_boosts(game, false, false, false)
	_expect(game.dev_wash_seconds == 0 and not game.dev_infinite_lives and not game.dev_infinite_stock, "Boosts should switch off")
	DevTools.jump_to_stage(game, 1)
	_expect(game.chapter_summary().index == 1 and game.active_garments().size() == 2, "Developer chapter jump starts the matching guaranteed order")
	DevTools.jump_to_stage(game, ProgressionRules.STAGE_UZMAN)
	_expect(game.chapter_summary().index == 5 and game.active_garments().size() == 5 and game.order_objective_id == "sweat_delivery", "Jumping to advanced chapter preserves content-based target selection")
	DevTools.discover_all_stains(game)
	DevTools.max_stations(game, 1000)
	_expect(game.discovered_stains.size() == GameState.STAIN_ATLAS.size() and game.machine_count(1000) == 3, "Dev should unlock the atlas and stations")
	DevTools.reset_progress(game)
	_expect(game.completed_orders == 0 and game.coins == 12 and game.discovered_stains.is_empty() and game.machine_count(1000) == 1, "Dev reset should return to a brand-new game")

func _test_store_ads_and_settings_ui() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.dev_tools_enabled = true
	viewport.add_child(main)
	main.runtime_timer.stop()
	main.active_view = "game"
	_feel(main.game)
	main.game.stock.glycerin = 0
	main.game.coins = 0
	main._render()
	await _settle_ui()
	_expect(_find_button(main.task_actions,"Reklam izle") == null,"Stock UI never offers direct ad doses")
	var store_button: Button = main.task_actions.find_child("RestockGold",true,false)
	_expect(store_button != null,"Missing material offers optional gold separately")
	if store_button != null:
		store_button.pressed.emit()
		await _settle_view_swap()
		_expect(main.active_view == "store" and main.store_focus_product == "glycerin","Gold store remembers the originating order")
		_expect(main.content.find_child("GoldOffer_gold_250",true,false) != null,"Gold pack is reachable")
		_expect(not main.monetization.request_purchase("shelf_glycerin"),"New direct resource purchases are rejected")
		main.monetization.request_purchase("gold_250")
		await _settle_ui()
		_expect(main.modal_overlay.visible and main.pending_purchase == "gold_250","Gold uses the explicit test purchase sheet")
		main._finish_mock_purchase(true)
		await _settle_ui()
		_expect(main.game.coins == 250 and main.game.stock.glycerin == 0,"Mock gold purchase grants only gold")
	main.game.stock.salt = 0
	var before_ad: int = main.game.coins
	main._on_rewarded_ad_requested("gold_reward")
	main._finish_mock_ad(true)
	_expect(main.game.coins == before_ad and main.game.stock.salt == 0, "Closing the mock ad early must not grant a reward")
	main._set_active_view("settings")
	await _settle_view_swap()
	_expect(main.active_view == "settings", "Settings should always be reachable")
	main._set_setting("sound", false)
	_expect(not main.feedback_fx.sound_enabled, "The sound toggle should mute feedback sounds")
	main._set_language("en")
	await _settle_ui()
	_expect(main.title_label.text == "Settings", "Switching language should re-render the screen in English")
	main._set_language("tr")
	await _settle_ui()
	_expect(_find_button(main.content, "Sıfırla") == null and _find_button(main.content, "İlerlemeyi") == null, "Settings must not offer a progress reset")
	_expect(main.dev_button.visible == OS.is_debug_build(), "The DEV button should exist only in debug builds")
	_expect(main.dev_button.get_parent() == main, "The DEV button floats outside the top bar, so screens look the same without it")
	if OS.is_debug_build():
		main._set_active_view("dev")
		await _settle_view_swap()
		var hide_dev: Button = main.content.find_child("HideDevButton", true, false)
		_expect(hide_dev != null, "The developer area can hide its own button")
		if hide_dev != null:
			hide_dev.pressed.emit()
			await _settle_view_swap()
			_expect(main.settings.dev_button_hidden and not main.dev_button.visible, "A hidden DEV button stays hidden")
		main._set_setting("dev_button", true)
		await _settle_ui()
		_expect(not main.dev_button.visible, "DEV stays off home even when enabled")
		main._set_active_view("settings")
		await _settle_view_swap()
		_expect(not main.settings.dev_button_hidden and main.dev_button.visible, "Settings can bring the DEV button back")
	main._set_active_view("dev")
	await _settle_view_swap()
	_expect(main.active_view == "dev" and _find_button(main.content, "+1000") != null, "The dev area should offer gold and boosts")
	main._set_setting("dev_skip_ads", true)
	DevTools.reset_product_ads(main.game)
	main.game.stock.salt = 0
	main._on_rewarded_ad_requested("gold_reward")
	_expect(main.game.coins == before_ad + EconomyRules.REWARDED_AD_GOLD and main.game.stock.salt == 0 and not main.modal_overlay.visible, "Debug skip grants the gold reward without the test ad")
	main._set_setting("dev_skip_ads", false)
	main.dev_tools_enabled = false
	main._set_active_view("home")
	await _settle_view_swap()
	main._render()
	_expect(not main.dev_button.visible and not main._view_unlocked("dev"), "Release builds must hide the dev area")
	viewport.queue_free()

func _test_english_screens() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.preview_language = "en"
	viewport.add_child(main)
	main.runtime_timer.stop()
	var turkish := RegEx.new()
	turkish.compile("[çğıöşüÇĞİÖŞÜ]")
	main.game.completed_orders = 3
	main.game.discovered_stains.append("coffee")
	for view_id in ["home", "atlas", "closet", "room", "store", "settings"]:
		main.active_view = view_id
		main._render()
		await _settle_ui()
		_expect_english(main, turkish, view_id)
	main.active_view = "game"
	for phase in ["feel", "formula", "prepare", "sort", "wash", "dry", "fold", "delivery"]:
		main.game.phase = phase
		main._render()
		await _settle_ui()
		_expect_english(main, turkish, phase)
	main._on_purchase_requested("gold_250")
	await _settle_ui()
	_expect_english(main, turkish, "purchase sheet")
	main._finish_mock_purchase(false)
	main._on_rewarded_ad_requested("gold_reward")
	await _settle_ui()
	_expect_english(main, turkish, "mock ad")
	main._finish_mock_ad(false)
	viewport.queue_free()
	Localization.set_language("tr")

func _expect_english(node: Node, turkish: RegEx, screen: String) -> void:
	if (node is Label or node is Button) and node.is_visible_in_tree() and node.auto_translate_mode != Node.AUTO_TRANSLATE_MODE_DISABLED:
		var shown: String = node.atr(node.text)
		_expect(turkish.search(shown) == null, "%s shows untranslated text in English: %s" % [screen, shown])
	for child in node.get_children():
		_expect_english(child, turkish, screen)

func _find_any_button(node: Node, prefix: String) -> Button:
	if node is Button and node.text.begins_with(prefix):
		return node
	for child in node.get_children():
		var found := _find_any_button(child, prefix)
		if found != null:
			return found
	return null

func _find_button(node: Node, prefix: String) -> Button:
	if node is Button and node.text.begins_with(prefix) and not node.disabled:
		return node
	for child in node.get_children():
		var found := _find_button(child, prefix)
		if found != null:
			return found
	return null

func _settle_view_swap() -> void:
	# View swaps fade out before rendering the new view. The living-workshop
	# motion profile gives the paper surfaces a slightly heavier settle.
	for _frame in range(80):
		await process_frame

func _test_orders_and_difficulty() -> void:
	_expect(ProgressionRules.stage_for(2) == 2 and ProgressionRules.stage_for(3) == ProgressionRules.STAGE_KESIF and ProgressionRules.stage_for(8) == ProgressionRules.STAGE_USTA and ProgressionRules.stage_for(20) == ProgressionRules.STAGE_UZMAN, "The ladder should run from onboarding to Uzman")
	var seen: Array = ["coffee:dried", "wine:fresh", "grass:denim"]
	var first := OrderGenerator.generate(3, 42, seen, {})
	_expect(first == OrderGenerator.generate(3, 42, seen, {}), "The same seed should build the same order")
	_expect(first.stains.size() == 1 and first.stains[0].id == "oil", "Keşif should introduce the next unseen stain")
	for seed in range(30):
		var order := OrderGenerator.generate(15, seed, ["coffee:dried", "wine:fresh", "grass:denim", "oil:cotton", "ink:cotton", "mud:denim", "sweat:cotton", "rust:cotton"], {})
		_expect(order.garments.size() == 6 and order.stains.size() >= 2 and order.stains.size() <= 3, "Uzman orders should hold six pieces and two or three stains")
		for entry in order.stains:
			var variant: Dictionary = StainCatalog.variant(entry.id, entry.variant)
			_expect(order.garments[entry.piece] == variant.garment_type, "A stained piece must be in the basket as the garment its stain needs")
	var favored := 0
	for seed in range(60):
		var order := OrderGenerator.generate(8, seed, ["coffee:dried", "wine:fresh", "grass:denim", "oil:cotton", "ink:cotton", "mud:denim", "sweat:cotton", "rust:cotton"], {"coffee": 20, "wine": 20, "grass": 20, "oil": 20, "ink": 20, "mud": 20, "sweat": 20})
		for entry in order.stains:
			if entry.id == "rust":
				favored += 1
	_expect(favored > 30, "Stains cleaned the fewest times should come back most often")
	var game := _stocked_fixture()
	game.completed_orders = 8
	game.set_order(["silk_blouse", "white_shirt", "jeans", "tshirt", "wool_sweater"], [{"id": "ink", "variant": "silk", "piece": 0}, {"id": "mud", "variant": "denim", "piece": 2}])
	var products: Array[String] = game.formula_product_options()
	_expect(products.size() == 10 and products.has("glycerin") and products == game.formula_product_options(), "Product choices should be complete and stable for the same order")
	var actions: Array[String] = game.formula_action_options()
	_expect(actions.size() == 4 and not actions.has("hot_water"), "Usta should offer four moves without the hot-water trap")
	game.completed_orders = 15
	_expect(game.formula_action_options().size() == 4, "Uzman should keep four move choices")
	game.completed_orders = 1
	game.set_order(["silk_blouse"], [{"id": "ink", "variant": "silk", "piece": 0}])
	_expect(game.formula_product_options().size() == 6, "Temel Bakım should show six products")
	game.completed_orders = 8
	_expect(game.product_options_for(game.current_stain(), GameState.STAIN_PRODUCT_ONE, 3, true, 1).has("alcohol"), "From Usta on, harsh products should tempt the player on silk")
	var multi := _stocked_fixture()
	multi.set_order(["white_shirt", "jeans", "tshirt"], [{"id": "coffee", "variant": "fresh", "piece": 0}, {"id": "mud", "variant": "denim", "piece": 1}])
	_expect(multi.stain_step == GameState.STAIN_PRODUCT_TWO, "A one-step stain should start at its only product")
	_complete_stain(multi)
	multi.continue_from_formula()
	_expect(multi.flip_garment() and multi.phase == GameState.PHASE_FEEL and multi.current_stain().id == "mud", "After preparing one stained piece the next stain should come to the table")
	_complete_stain(multi)
	multi.continue_from_formula()
	_expect(multi.flip_garment() and multi.phase == GameState.PHASE_SORT, "The last stained piece should lead to sorting")
	_expect(multi.seen_stains.has("coffee:fresh") and multi.seen_stains.has("mud:denim") and multi.stain_clean_counts.get("mud") == 1, "Every stain met should open its book page and count its clean")
	var hot := _stocked_fixture()
	hot.set_order(["white_shirt"], [{"id": "coffee", "variant": "dried", "piece": 0}])
	_feel(hot)
	hot.toggle_product("glycerin")
	hot.apply_formula()
	hot.perform_stain_action("hot_water")
	_expect(hot.piece_quality[0] == 100 - EconomyRules.PENALTY_HOT_WATER and hot.hearts == EconomyRules.MAX_LIVES - 1, "Hot water should cost more than an ordinary wrong move, and a life")
	var struggling := _stocked_fixture()
	struggling.completed_orders = 8
	struggling.recent_order_percents.assign([40, 55])
	struggling.reset(1000)
	_expect(struggling.order_assist and struggling.formula_action_options().size() == 3, "Two weak orders in a row should quietly ease the next order")
	struggling.recent_order_percents.assign([40, 90])
	struggling.reset(1000)
	_expect(not struggling.order_assist, "A good order should switch the help off again")
	var mixed := _stocked_fixture()
	mixed.set_order(["white_shirt", "tshirt", "silk_blouse"], [{"id": "coffee", "variant": "dried", "piece": 0}])
	_expect(mixed.load_program("colored") == "delicate", "A load with silk needs the delicate program")
	mixed.set_order(["white_shirt", "tshirt"], [{"id": "coffee", "variant": "dried", "piece": 0}])
	_expect(mixed.load_program("colored") == "normal", "A colored load without delicate pieces takes the normal program")

func _test_stain_book_ui() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	viewport.add_child(main)
	main.runtime_timer.stop()
	main.game.completed_orders = 4
	main.game.reset(1000)
	main.active_view = "game"
	main._render()
	await _settle_ui()
	_expect(not _has_recommended_tile(main.task_actions), "After the guided order, answers must not be highlighted up front")
	main._open_book_page()
	await _settle_ui()
	var stain: Dictionary = main.game.current_stain()
	_expect(main.modal_overlay.visible and _has_text(main.modal_stack, main.tr(stain.name)), "The book should open on the current stain's page")
	main.modal_overlay.hide()
	main.game.discovered_stains.append("coffee")
	main.active_view = "atlas"
	main._render()
	await _settle_ui()
	_expect((main.content.find_child("Recipe_wine_set", true, false) as Button).disabled and not (main.content.find_child("Recipe_coffee_dried", true, false) as Button).disabled, "Chapter access opens required teaching before discovery and keeps future variants locked")
	viewport.queue_free()

# Asking the queue about machines must never finish a load on the side: only
# refresh() may, so GameState.refresh_time notices it and the screen redraws.
# (A background/focus-out right after a load finished used to leave the wash
# screen stuck on "Yıkanıyor…" while a machine was free.)
func _test_wash_queries_do_not_finish_loads() -> void:
	var queue := WashQueue.new()
	queue.start_job(3, "white", "normal", 1000, 180)
	_expect(queue.available_slots(1200) == 1 and queue.running_count(1200) == 0 and queue.frees_up_at(1200) == 0 and queue.visible_machines(1200) == [0], "A finished load frees its machine for every query")
	_expect(queue.jobs[0].status == "running", "Queries must not change a load's state")
	_expect(queue.refresh(1200) and queue.jobs[0].status == "ready", "Only refresh() finishes a load")
	var game := GameState.new()
	game.completed_orders = 3
	game.set_order(["white_shirt", "tshirt"], [{"id": "coffee", "variant": "dried", "piece": 0}])
	game.phase = GameState.PHASE_WASH
	game.select_wash_group("white", 1000)
	game.run_wash_program("normal", 1000)
	var service := NotificationService.new()
	service.persist = false
	service.plan_for(game, 1000 + EconomyRules.WASH_DURATION_SECONDS + 5)
	_expect(game.refresh_time(1000 + EconomyRules.WASH_DURATION_SECONDS + 5), "Planning reminders on the way out must leave the finished load for refresh_time to announce")
	_expect(game.select_wash_group("colored", 1000 + EconomyRules.WASH_DURATION_SECONDS + 6), "The next basket can go into the freed machine")
	service.free()

# Long help, the ad sheet and an imperfect receipt must fit small phones and
# landscape screens; buttons are never cut off.
func _test_sheets_fit_small_screens() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.auto_demo = false
	viewport.add_child(main)
	main.runtime_timer.stop()
	main.active_view = "game"
	for dimensions in [Vector2i(320, 568), Vector2i(844, 390), Vector2i(390, 844)]:
		viewport.size = dimensions
		var screen := Rect2(Vector2.ZERO, Vector2(dimensions)).grow(1)
		main.game.set_order(["white_shirt"], [{"id": "coffee", "variant": "dried", "piece": 0}])
		main.game.phase = GameState.PHASE_FEEL
		main._render()
		await _settle_ui()
		main._show_help()
		for _frame in range(6):
			await process_frame
		var close := _find_button(main.help_overlay, "Anladım")
		_expect(screen.encloses(main.help_card.get_global_rect()) and close != null and screen.encloses(close.get_global_rect()), "Hisset help must fit %s with its close button on screen (card %s)" % [dimensions, main.help_card.get_global_rect()])
		main.help_overlay.hide()
		main.game.hearts = 3
		main._on_rewarded_ad_requested("gold_reward")
		for _frame in range(6):
			await process_frame
		var card: Control = main.modal_scroll.get_parent()
		var skip := _find_any_button(main.modal_stack, main.tr("Kapat · ödülsüz"))
		_expect(screen.encloses(card.get_global_rect()) and skip != null and screen.encloses(skip.get_global_rect()), "The ad sheet must fit %s with its close button reachable" % dimensions)
		main._finish_mock_ad(false)
		main.game.set_order(["white_shirt", "silk_blouse", "tshirt", "jeans", "wool_sweater"], [{"id": "coffee", "variant": "dried", "piece": 0}, {"id": "ink", "variant": "silk", "piece": 1}])
		main.game.order_stains[1]["guess"] = "cotton"
		main.game.piece_quality.assign([72, 81, 100, 90, 100])
		main.game.phase = GameState.PHASE_DELIVERY
		main.game.last_payment = main.game.calculate_payment()
		main._render()
		await _settle_ui()
		_expect(main.root_layout.get_global_rect().end.x <= dimensions.x + 1, "An imperfect receipt must not push the page past %s (%s)" % [dimensions, main.root_layout.get_global_rect()])
	viewport.queue_free()
	await process_frame

# Product acknowledgement must never arm a life penalty. The existing drying
# rule only takes effect after its announcing order.
func _test_told_life_rules() -> void:
	var game := _stocked_fixture()
	_feel(game)
	game.toggle_product("vinegar")
	game.apply_formula()
	_expect(game.hearts == EconomyRules.MAX_LIVES and game.announced_rules.get("product") == 0 and not game.rule_armed("product"), "Wrong product records acknowledgement without arming life loss")
	game.toggle_product("salt")
	game.apply_formula()
	_expect(game.hearts == EconomyRules.MAX_LIVES, "The order that announced a rule stays a warning-only order")
	game.completed_orders = 1
	game.toggle_product("vinegar")
	game.apply_formula()
	_expect(game.hearts == EconomyRules.MAX_LIVES and not game.rule_armed("product"), "Even after the announcing order harmless products do not cost lives")
	var dry := _stocked_fixture()
	dry.completed_orders = 3
	dry.set_order(["wool_sweater"], [{"id": "oil", "variant": "wool", "piece": 0}])
	dry.phase = GameState.PHASE_DRY
	dry.announce_rule("drying")
	dry.dry_current("shade")
	_expect(dry.hearts == EconomyRules.MAX_LIVES, "Wrong drying in the announcing order only warns")
	dry.completed_orders = 4
	dry.dry_current("sun")
	_expect(dry.hearts == EconomyRules.MAX_LIVES - 1 and dry.dry_current("flat"), "Later, hanging wet wool costs a life")
	var restored := _stocked_fixture()
	SaveData.apply_dictionary(restored, SaveData.to_dictionary(dry))
	_expect(restored.announced_rules == {"drying": 3} and restored.rule_armed("drying"), "Announced rules should survive a reload")
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.auto_demo = false
	viewport.add_child(main)
	main.runtime_timer.stop()
	main.active_view = "game"
	_feel(main.game)
	main._render()
	await _settle_ui()
	_expect(main.modal_overlay.visible and main.modal_stack.find_child("RuleNoticeTitle", true, false) != null and not main.game.announced_rules.has("product"), "Reaching the first product choice should show the rule card without changing progress")
	var understood := _find_button(main.modal_stack, main.tr("Anladım"))
	if understood != null:
		understood.pressed.emit()
	_expect(not main.modal_overlay.visible and main.game.announced_rules.get("product") == 0, "Acknowledging the card announces the rule for this order")
	main._render()
	await _settle_ui()
	_expect(not main.modal_overlay.visible, "The rule card is shown only once")
	viewport.queue_free()
	await process_frame

# A stain the player has never cleaned shows its recipe on the care screen and
# plays it once; after the first clean it is up to memory and the stain book.
func _test_new_stain_recipe() -> void:
	var game := GameState.new()
	_expect(game.is_new_stain(), "A stain never cleaned should count as new")
	_complete_stain(game)
	_expect(game.cleaned_variants.has("coffee:dried") and not game.is_new_stain(), "Cleaning a stain should stop it counting as new")
	_expect(game.is_new_stain(StainCatalog.variant("coffee", "fresh")), "Another variant of a cleaned stain has its own recipe and stays new")
	var restored := GameState.new()
	SaveData.apply_dictionary(restored, SaveData.to_dictionary(game))
	_expect(restored.cleaned_variants == ["coffee:dried"], "Cleaned recipes should round-trip")
	var legacy := GameState.new()
	SaveData.apply_dictionary(legacy, {"version": 6, "discovered_stains": ["coffee"], "seen_stains": ["coffee:dried", "wine:fresh"], "order_garments": ["white_shirt"], "order_stains": [{"id": "wine", "variant": "fresh", "piece": 0}]})
	_expect(legacy.cleaned_variants == ["coffee:dried"], "Old saves should count the recipes of cleaned stains as known")
	_expect(CareHints.recipe(StainCatalog.variant("coffee", "fresh")).size() == 2 and CareHints.recipe(StainCatalog.variant("wine", "fresh")).size() == 4, "A recipe lists only the steps its formula has")
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	viewport.add_child(main)
	main.runtime_timer.stop()
	main.game.completed_orders = 3
	main.game.known_fabrics.assign(["cotton", "silk", "wool", "denim"])
	main.game.reset(1000)
	main.active_view = "game"
	main._render()
	await _settle_ui()
	var stain: Dictionary = main.game.current_stain()
	_expect(main.game.phase == GameState.PHASE_FORMULA and main.game.is_new_stain(), "A known fabric with an unseen stain goes straight to its new recipe")
	_expect(main.demo_overlay.visible and main.demo_view.steps.size() == CareHints.recipe(stain).size(), "A new stain should open its recipe film by itself")
	_expect(main.content.find_child("RecipeStrip", true, false) == null, "A new stain does not duplicate the recipe strip")
	_expect(not _has_recommended_tile(main.task_actions), "The recipe names the steps but the shelf still has to be searched")
	main.demo_view.seek(main.demo_view.duration())
	_expect(main.demo_step_title.text == main.tr("Leke çıktı!"), "The film should end on the clean garment")
	main._close_demo()
	main._render()
	await _settle_ui()
	_expect(not main.demo_overlay.visible, "The film opens only once per stained piece")
	var recipe_controls: Control = main.content
	if main.portrait_product_tray:
		main._show_help()
		recipe_controls = main.help_actions
	_expect(recipe_controls.find_child("DemoReplay", true, false) != null and recipe_controls.find_child("WorkBook", true, false) != null, "A new stain exposes its free recipe and film")
	main.help_overlay.hide()
	for dimensions in [Vector2i(320, 568), Vector2i(390, 844), Vector2i(844, 390), Vector2i(1366, 768)]:
		viewport.size = dimensions
		main._open_demo(stain, false)
		await _settle_ui()
		var card: Rect2 = main.demo_card.get_global_rect()
		_expect(card.position.x >= 0 and card.position.y >= 0 and card.end.x <= dimensions.x + 1 and card.end.y <= dimensions.y + 1, "The recipe film must fit %s (card: %s)" % [dimensions, card])
		main._close_demo()
		var dock: Rect2 = main.task_dock.get_global_rect()
		_expect(dock.end.y <= dimensions.y + 1, "A new stain's tools must stay on-screen at %s" % dimensions)
	viewport.size = Vector2i(390, 844)
	main._open_book_page()
	await _settle_ui()
	var watch := _find_button(main.modal_stack, main.tr("Nasıl yapıldığını izle"))
	_expect(watch != null, "The stain book page should offer to play its recipe")
	if watch != null:
		watch.pressed.emit()
		await _settle_ui()
		_expect(main.demo_overlay.visible and not main.modal_overlay.visible and not main.demo_first_time, "Watching from the book replaces the page with the film")
	main._close_demo()
	main.game.cleaned_variants.append(StainCatalog.variant_key(stain.id, stain.variant))
	main.game.stain_index = 0
	main.demo_auto_key = ""
	main._render()
	await _settle_ui()
	_expect(not main.demo_overlay.visible and main.content.find_child("RecipeStrip", true, false) == null, "A stain cleaned before is left to memory and the book")
	viewport.queue_free()
	await process_frame

func _has_text(node: Node, text: String) -> bool:
	if (node is Label or node is Button) and node.text.contains(text):
		return true
	for child in node.get_children():
		if _has_text(child, text):
			return true
	return false

func _test_reference_design() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.dev_tools_enabled = false
	viewport.add_child(main)
	main.runtime_timer.stop()
	main.game.completed_orders = 3
	main.game.coins = 1000
	main.game.stock.glycerin = 0
	main.game.care_cards.assign(["white_shirt"])
	for file_name in DirAccess.get_files_at("res://assets/reference"):
		if file_name.ends_with(".svg"):
			var texture: Texture2D = load("res://assets/reference/" + file_name)
			_expect(texture != null and texture.get_width() > 0, "Reference SVG must import: " + file_name)
	for art_path in [
		"res://assets/art/home/atelier_room_portrait_v01.png",
		"res://assets/art/home/atelier_room_base_v01.png",
		"res://assets/art/home/washer_v01.png",
		"res://assets/art/home/folding_table_v01.png",
		"res://assets/art/home/foreground_plant_v01.png",
		"res://assets/art/home/cat_cushion_v01.png",
		"res://assets/art/ui/torn_paper_wide_v01.png",
		"res://assets/art/ui/torn_paper_nav_v01.png",
	]:
		var art_texture: Texture2D = load(art_path)
		_expect(art_texture != null and art_texture.get_width() > 0, "Approved home art must import: " + art_path)
	main.active_view = "closet"
	main._render()
	await _settle_ui()
	_expect(_find_button(main.content, "Al ·") == null, "The product list must keep buying and long instructions on the detail page")
	var before: Dictionary = SaveData.to_dictionary(main.game)
	main._select_closet_product("glycerin")
	await _settle_ui()
	_expect(SaveData.to_dictionary(main.game) == before, "Browsing a product must not spend currency or advance the order")
	var buy: Button = main.find_child("ClosetBuy_glycerin", true, false)
	_expect(buy != null and not buy.disabled, "Product detail must offer an affordable refill")
	if buy != null:
		buy.pressed.emit()
		await _settle_ui()
		_expect(main.game.stock.glycerin == GameState.PRODUCTS.glycerin.doses and main.game.coins == 1000 - GameState.PRODUCTS.glycerin.price, "Product detail must buy exactly one pack")
	main.back_button.pressed.emit()
	await _settle_ui()
	_expect(main.active_view == "closet" and main.selected_closet_product.is_empty(), "Back from product detail must return to the product list")
	for language in ["tr", "en"]:
		Localization.set_language(language)
		for dimensions in [Vector2i(320, 568), Vector2i(390, 844), Vector2i(768, 1024), Vector2i(844, 390), Vector2i(1366, 768)]:
			viewport.size = dimensions
			for page in ["product", "stain", "care", "stations", "equipment"]:
				main.active_view = "closet" if page == "product" else ("room" if page in ["stations", "equipment"] else "atlas")
				main.selected_closet_product = "glycerin"
				main.selected_book_stain = "coffee" if page == "stain" else ""
				main.selected_care_card = "white_shirt" if page == "care" else ""
				main.book_tab = "cards" if page == "care" else "stains"
				main.room_tab = page
				main._render()
				await _settle_ui()
				var bounds: Rect2 = main.root_layout.get_global_rect()
				_expect(bounds.end.x <= dimensions.x + 1 and bounds.end.y <= dimensions.y + 1, "%s detail must fit %s in %s" % [page, dimensions, language])
	main.active_view = "atlas"
	main._select_care_card("silk_blouse")
	_expect(main.selected_care_card.is_empty(), "Closed care cards must not reveal their detail")
	Localization.set_language("tr")
	viewport.queue_free()
	await process_frame

func _has_recommended_tile(node: Node) -> bool:
	if node is Button and node.has_theme_stylebox_override("normal"):
		var style := node.get_theme_stylebox("normal") as StyleBoxFlat
		if style != null and style.border_color == Color("#5f9678") and style.border_width_left == 4:
			return true
	for child in node.get_children():
		if _has_recommended_tile(child):
			return true
	return false

func _all_variants() -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for stain in StainCatalog.STAINS:
		for option in stain.variants:
			result.append(StainCatalog.variant(stain.id, option.id))
	return result

func _full_basket(game) -> void:
	game.set_order(StainCatalog.garment_ids(), [{"id": "coffee", "variant": "dried", "piece": 0}])

func _fold_last_piece(game) -> void:
	game.phase = GameState.PHASE_FOLD
	game.fold_index = game.active_garments().size() - 1
	for direction in game.current_folding_garment().fold:
		game.fold_current(direction)

func _feel(game) -> void:
	if game.phase == GameState.PHASE_FEEL:
		game.perform_fabric_test("pinch")
		game.identify_fabric(game.current_stain().fabric)

# Pinch and water split the four fabrics two by two, so together they always
# name the fabric; one of them alone never does.
func _test_fabric_traits() -> void:
	var signatures := {}
	for fabric_id in StainCatalog.FABRIC_ORDER:
		var traits: Dictionary = StainCatalog.FABRICS[fabric_id].traits
		_expect(traits.size() == StainCatalog.FABRIC_TESTS.size(), "%s should answer every Hisset test" % fabric_id)
		signatures[traits.pinch + "|" + traits.water] = fabric_id
	_expect(signatures.size() == StainCatalog.FABRIC_ORDER.size(), "Pinch and water together should name every fabric")
	for test_id in ["pinch", "water"]:
		var answers := {}
		for fabric_id in StainCatalog.FABRIC_ORDER:
			answers[StainCatalog.FABRICS[fabric_id].traits[test_id]] = true
		_expect(answers.size() == 2, "%s alone should leave two fabrics open" % test_id)

# Hisset comes only for a new fabric, allows two of the four tests, and a
# wrong fabric costs a life (the fabric stays new until named correctly).
func _test_fabric_choice_rules() -> void:
	var game := _stocked_fixture()
	game.completed_orders = 3
	game.set_order(["silk_blouse", "white_shirt", "tshirt"], [{"id": "ink", "variant": "silk", "piece": 0}, {"id": "ink", "variant": "cotton", "piece": 1}, {"id": "oil", "variant": "cotton", "piece": 2}])
	_expect(game.perform_fabric_test("light") and game.perform_fabric_test("palm") and game.fabric_tests_left() == 0, "The player picks two of the four tests")
	_expect(not game.perform_fabric_test("pinch") and game.fabric_tests.size() == GameState.FABRIC_TEST_LIMIT, "A third test is not allowed")
	_expect(not game.identify_fabric("cotton") and game.phase == GameState.PHASE_FORMULA, "A wrong fabric still moves on to the stain")
	_expect(game.hearts == EconomyRules.MAX_LIVES - 1 and game.piece_quality[0] == 100 - EconomyRules.PENALTY_WRONG_FABRIC, "A wrong fabric costs a life and a little of the piece")
	_expect(not game.known_fabrics.has("silk") and game.receipt()[0].wrong_guess == "Pamuk" and game.receipt()[0].fabric == "İpek", "A wrong fabric stays new and the receipt shows the real one")
	_complete_stain(game)
	game.continue_from_formula()
	game.flip_garment()
	_expect(game.phase == GameState.PHASE_FEEL and game.fabric_tests.is_empty(), "A new fabric on the next piece brings Hisset again with fresh tests")
	game.perform_fabric_test("pinch")
	game.perform_fabric_test("water")
	_expect(game.identify_fabric("cotton") and game.known_fabrics == ["cotton"] and game.hearts == EconomyRules.MAX_LIVES - 1, "A right fabric costs nothing and is remembered")
	_complete_stain(game)
	game.continue_from_formula()
	game.flip_garment()
	_expect(game.phase == GameState.PHASE_FORMULA and game.fabric_tests.is_empty() and game.receipt()[2].wrong_guess == "", "A known fabric skips Hisset")
	var saved := SaveData.to_dictionary(game)
	var restored := _stocked_fixture()
	SaveData.apply_dictionary(restored, saved)
	_expect(restored.known_fabrics == ["cotton"], "Known fabrics should survive saving")
	game.phase = GameState.PHASE_DELIVERY
	game.completed_orders = 0
	game.reset(1000)
	_expect(game.current_stain().fabric == "cotton" and game.phase == GameState.PHASE_FORMULA, "A new order on a known fabric starts at the stain")
	var lamp := _stocked_fixture()
	lamp.set_order(["jeans"], [{"id": "mud", "variant": "denim", "piece": 0}])
	lamp.coins = 1000
	lamp.buy_equipment("magnifier_lamp")
	_expect(lamp.use_lamp() and lamp.known_fabrics.has("denim"), "Reading the label also teaches the fabric")

func _test_feel_cards_and_equipment() -> void:
	_test_fabric_traits()
	_test_fabric_choice_rules()
	var game := GameState.new()
	game.set_order(["silk_blouse", "white_shirt"], [{"id": "ink", "variant": "silk", "piece": 0}])
	var options: Array[String] = game.fabric_options()
	_expect(options.size() == 4 and options.has("silk") and options == game.fabric_options(), "Hisset should offer the four fabrics in a stable order")
	_expect(not game.identify_fabric("silk") and game.phase == GameState.PHASE_FEEL and game.piece_quality[0] == 100, "The fabric can only be named after a test")
	_expect(game.perform_fabric_test("water") and not game.perform_fabric_test("water") and game.fabric_trait("water") == "boncuklanır", "A test reveals the real fabric's trait once")
	_expect(not game.can_use_lamp(), "The lamp needs to be bought first")
	game.coins = 1000
	_expect(game.buy_equipment("magnifier_lamp") and not game.buy_equipment("magnifier_lamp"), "Equipment is bought once")
	_expect(game.use_lamp() and game.phase == GameState.PHASE_FORMULA and game.lamp_used, "The lamp should read the label once and open the formula")
	_expect(game.piece_quality[0] == 100 and game.hearts == EconomyRules.MAX_LIVES, "Reading the label costs nothing")
	game.reset(1000)
	_expect(not game.lamp_used and game.phase == GameState.PHASE_FEEL and game.order_customer in StainCatalog.CUSTOMERS, "Each new order brings a customer and a fresh lamp use")
	_expect(game.shelf_capacity("salt") == 12, "Shelves hold two packs by default")
	_expect(game.buy_equipment("stain_drawer") and game.shelf_capacity("salt") == 18, "The stain drawer should raise shelves to three packs")
	game.legacy_free_play = true # Shelf capacity fixture requires salt access.
	game.stock.salt = 12
	_expect(game.buy_product("salt") and game.stock.salt == 18, "A third pack should fit once the drawer is in the room")
	var perfect := GameState.new()
	_full_basket(perfect)
	perfect.piece_quality.assign([100, 100, 90, 100, 100])
	_fold_last_piece(perfect)
	_expect(perfect.care_cards.has("white_shirt") and perfect.care_cards.has("jeans") and not perfect.care_cards.has("tshirt"), "Only garments delivered spotless should open their care card")
	_expect(perfect.new_care_cards.size() == 4, "The receipt should know which cards just opened")
	var rows := perfect.receipt()
	_expect(rows[0].stain == "Kahve" and rows[1].stain == "" and perfect.full_price() == 70, "The receipt should name each stain and the full price")
	var dry := GameState.new()
	dry.set_order(["silk_blouse", "white_shirt"], [{"id": "ink", "variant": "silk", "piece": 0}])
	dry.phase = GameState.PHASE_DRY
	_expect(not dry.dry_current("sun") and dry.piece_quality[0] == 100 - EconomyRules.PENALTY_WRONG_DRYING, "Silk must not dry in the sun")
	_expect(dry.dry_current("shade") and dry.dry_current("sun"), "Silk dries in the shade and white cotton in the sun")
	var snapshot := SaveData.to_dictionary(game)
	var restored := GameState.new()
	SaveData.apply_dictionary(restored, snapshot)
	_expect(restored.equipment == game.equipment and restored.order_customer == game.order_customer and restored.stock.salt == 18, "Equipment, customer and three-pack shelves should round-trip")

func _test_room_book_and_wash_ui() -> void:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	root.add_child(viewport)
	var main: Control = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	viewport.add_child(main)
	main.runtime_timer.stop()
	main.game.completed_orders = 3
	main.game.discovered_stains.append("coffee")
	main.game.coins = 1000
	main.active_view = "room"
	main.room_tab = "equipment"
	main._render()
	await _settle_ui()
	var drawer := _find_button(main.content, main.tr("Al · %d altın") % EconomyRules.EQUIPMENT.stain_drawer.price)
	_expect(drawer != null, "The laundry room should sell equipment")
	for tab in ["cards", "traps", "stains"]:
		main.book_tab = tab
		main.active_view = "atlas"
		main._render()
		await _settle_ui()
		_expect(main.content.get_child_count() > 2, "The %s tab of the stain book should render" % tab)
	main.game.set_order(["white_shirt", "tshirt", "jeans"], [{"id": "coffee", "variant": "dried", "piece": 0}])
	main.game.phase = GameState.PHASE_WASH
	main.game.completed_orders = 3
	main.game.wash_index = main.game.active_wash_order().size()
	var started_at := int(Time.get_unix_time_from_system()) - 100
	for group in main.game.active_wash_order():
		main.game.wash_queue.start_job(3, group, main.game.load_program(group), started_at, 1)
		started_at += 2
	main.game.side_task_stain_index = 0
	main.active_view = "game"
	main._render()
	await _settle_ui()
	_expect(_has_text(main.task_actions, main.tr("Yük hazır")), "A finished wash with an open side job should say so instead of washing")
	_expect(_find_button(main.task_actions, main.tr("Yan işi bırak ve kurutmaya geç")) != null, "Finished loads must offer a direct exit from optional work")
	main.game.side_task_stain_index = -1
	main.game.wash_queue.clear_order(3)
	main.game.wash_index = 1
	main.game.wash_queue.start_job(main.game.completed_orders, "white", "normal", int(Time.get_unix_time_from_system()))
	main._render()
	await _settle_ui()
	_expect(_has_text(main.content, "1 · " + main.tr("Beyazlar")) and _has_text(main.content, main.tr("sırada")), "The wash queue should list every load and its state")
	viewport.queue_free()

func _complete_stain(game) -> void:
	_feel(game)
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

# Non-onboarding unit fixtures isolate care rules from the starter economy.
# Fresh defaults and paid progression are covered by dedicated starter tests.
func _stocked_fixture() -> LaundryGameState:
	var game := GameState.new()
	for product_id in GameState.PRODUCTS:
		game.stock[product_id] = int(GameState.PRODUCTS[product_id].doses)
	return game
