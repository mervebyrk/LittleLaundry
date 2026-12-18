extends "res://tools/test_release_chain_ui.gd"

func click(label: String) -> void:
	await super.click(main.tr(label))

func _run() -> void:
	require(DisplayServer.get_name() != "headless", "Native renderer required")
	var baseline := OS.get_cmdline_user_args().has("--baseline")
	output = "/tmp/ll-mud-bowl-ui"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for fixture in [[Vector2i(320, 568), "tr", false], [Vector2i(568, 320), "en", true]]:
		var extent: Vector2i = fixture[0]
		var language: String = fixture[1]
		var reduced: bool = fixture[2]
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		await _reach_soda(reduced)
		await capture(language + "-soda")
		var checkpoint := Save.to_dictionary(main.game)
		await play_one_step()
		await ready_ui()
		require(main.game.stain_step == main.game.STAIN_ACTION_TWO, "Existing direct soda application proceeds to paste")
		await capture(language + "-direct")
		if not baseline:
			require(main.game.mud_bowl_state().is_empty(), "Direct application remains independent of the bowl")
			await _restore(language, reduced, checkpoint)
			await _play_bowl(language, reduced)
		main.queue_free()
		await process_frame
	print("Mud bowl UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _reach_soda(reduced: bool) -> void:
	var game = main.game
	main.settings.reduced_motion = reduced
	main.care_motion.duration_scale = 0.2
	seed(7504)
	for objective in ["coffee_delivery", "oil_delivery", "wine_delivery", "colored_delivery", "grass_delivery"]:
		require(game.chapters.debug_complete_objective(objective), "Fixture progression records " + objective)
	game.completed_orders = 4
	game.known_fabrics.assign(["cotton", "denim"])
	for product in game.chapters.eligible_content().products:
		game.stock[product] = 4
	game.dev_wash_seconds = 1
	require(game.reset(), "Generate required mud order")
	require(game.order_objective_id == "mud_delivery" and game.phase == "formula", "Mud denim is the guaranteed Chapter 3 basket")
	await ready_ui()
	await tap("HomeStart")
	await clear_teaching()
	for step in range(2):
		await play_one_step()
		await ready_ui()
	require(game.stain_step == game.STAIN_PRODUCT_TWO and game.stain_progress == 45, "Original first dose and brush reach soda")

func _restore(language: String, reduced: bool, checkpoint: Variant) -> void:
	main.queue_free()
	await process_frame
	await create_scene(language)
	var loaded := Save.load_from_disk(main.game, checkpoint) if checkpoint is String else Save.apply_dictionary(main.game, checkpoint)
	require(loaded, "Resume the same basket in a fresh rendered scene")
	main.settings.reduced_motion = reduced
	main.care_motion.duration_scale = 0.2
	main.game.dev_wash_seconds = 1
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	await clear_teaching()

func _play_bowl(language: String, reduced: bool) -> void:
	var game = main.game
	var job: String = game.order_job_id
	var piece: int = game.stained_piece()
	var stock: int = game.stock.baking_soda
	var grade: int = game.piece_quality[piece]
	var hearts: int = game.hearts
	var wallet: int = game.coins
	var entry := named("MudBowlEntry")
	require(entry != null and Rect2(Vector2.ZERO, Vector2(root.size)).encloses(entry.get_global_rect()), "Optional bowl fits in the care dock")
	await tap("MudBowlEntry")
	require(named("MudBowlGuidance") != null and game.stock.baking_soda == stock, "Free guidance opens without spending")
	_require_controls(["MudBowlWater", "MudBowlProduct", "MudBowlClose"])
	require(absf(named("MudBowlWater").size.x - named("MudBowlProduct").size.x) <= 1, "Water and powder keep equal readable space after styling")
	await capture(language + "-empty")
	if language == "en":
		await tap("MudBowlWater")
		await tap("MudBowlWater")
		require(named("MudBowlWater").disabled and game.mud_bowl_state().water == 2, "Too much water remains visible at its limit")
	var stale: Callable = named("MudBowlProduct").pressed.get_connections()[0].callable
	await tap("MudBowlProduct")
	await _settle_bowl_visual()
	await ready_ui()
	var failed: Dictionary = game.mud_bowl_state()
	require(failed.outcome == "failed" and game.stain_step == game.STAIN_PRODUCT_TWO, "Wrong order or measure leaves the recipe retryable")
	require(game.stock.baking_soda == stock - 1 and game.piece_quality[piece] == grade - game.EconomyRules.PENALTY_WRONG_PRODUCT and game.hearts == hearts, "Wrong mix takes one dose and one quality penalty")
	stale.call()
	await ready_ui()
	require(game.mud_bowl_state() == failed and game.stock.baking_soda == stock - 1 and game.order_mistakes == 1, "Old powder signal cannot charge twice")
	await capture(language + "-failed")
	await tap("MudBowlRetry")
	await tap("MudBowlWater")
	await _settle_bowl_visual()
	require(game.mud_bowl_state().water == 1 and game.stock.baking_soda == stock - 1, "Correct measure adds water without a dose")
	await capture(language + "-measured")
	await tap("MudBowlClose")
	var water_path := output.path_join(language + "-water.json")
	require(Save.save_to_disk(game, water_path), "Save the unfinished measure")
	await _restore(language, reduced, water_path)
	game = main.game
	require(game.order_job_id == job and game.mud_bowl_state().water == 1 and game.stock.baking_soda == stock - 1, "Load keeps the measure and prior correction")
	await tap("MudBowlEntry")
	await tap("MudBowlProduct")
	await _settle_bowl_visual()
	await ready_ui()
	require(game.mud_bowl_state().outcome == "ready" and game.stain_step == game.STAIN_ACTION_TWO and game.stock.baking_soda == stock - 2, "Good paste uses one normal soda dose")
	_require_controls(["MudBowlUse", "MudBowlClose"])
	await capture(language + "-ready")
	await tap("MudBowlClose")
	var ready_path := output.path_join(language + "-paste.json")
	require(Save.save_to_disk(game, ready_path), "Save the prepared paste")
	await _restore(language, reduced, ready_path)
	game = main.game
	require(game.mud_bowl_state().outcome == "ready" and game.stock.baking_soda == stock - 2, "Ready mix survives disk resume")
	await tap("MudBowlEntry")
	await tap("MudBowlUse")
	await ready_ui()
	require(game.stain_action_count == 1 and game.stock.baking_soda == stock - 2, "Use the prepared paste on the garment without a second dose")
	for step in range(90):
		if game.phase == "delivery":
			break
		await play_one_step()
		await ready_ui()
	require(game.phase == "delivery" and game.order_job_id == job and game.last_delivery_accepted, "Real preparation, wash, dry and folds finish the order")
	require(game.delivery_objectives().any(func(goal: Dictionary) -> bool: return goal.id == "mud_delivery"), "Mud objective still counts through the usual delivery")
	require(game.order_economy_ledger().consumed.baking_soda == 2 and game.coins == wallet + game.last_payment, "Delivered receipt settles actual failed and successful doses with one payment")
	await tap("ReceiptEconomy")
	await capture(language + "-receipt")

func _require_controls(names: Array) -> void:
	for id in names:
		var button := named(id)
		require(button != null and button.size.x >= 48 and button.size.y >= 48 and main.modal_scroll.get_global_rect().grow(1).encloses(button.get_global_rect()), "Bowl control is visible with a full touch target: " + id)

func _settle_bowl_visual() -> void:
	var art := named("MudBowlArt")
	for tick in range(20):
		if not art.is_playing():
			return
		await wait_ui()
	require(false, "The bowl animation settles before the next input")
