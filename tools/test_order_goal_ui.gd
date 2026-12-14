extends "res://tools/test_release_chain_ui.gd"

const Dev = preload("res://scripts/dev_tools.gd")

func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		root.set_flag(Window.FLAG_NO_FOCUS, true)
	super._initialize()

func _focus_native_window() -> void:
	await wait_ui()

func click(label: String) -> void:
	await super.click(main.tr(label))

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Optional order goal UI requires a real render driver")
		quit(1)
		return
	output = "/tmp/ll-order-goal-ui"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for fixture in [[Vector2i(320, 568), "tr", true], [Vector2i(844, 390), "en", false]]:
		var extent: Vector2i = fixture[0]
		var language: String = fixture[1]
		var accept: bool = fixture[2]
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		_prepare_advanced()
		await ready_ui()
		await capture("home-%d" % extent.x)
		await tap("HomeStart")
		var game = main.game
		var job: String = game.order_job_id
		var coins: int = game.coins
		var grade: Array = game.piece_quality.duplicate()
		require(game.order_goal().get("status") == "offered" and main.modal_overlay.visible, "Eligible player sees the goal before work")
		require(named("OrderGoalCondition") != null and named("OrderGoalBonus") != null, "Offer shows both the threshold and the amount")
		for id in ["OrderGoalAccept", "OrderGoalDecline"]:
			var button := named(id)
			require(button != null and button.size.y >= 48 and main.modal_scroll.get_global_rect().grow(1).encloses(button.get_global_rect()), "Offer action is visible and has a full touch target")
		await capture("offer-%d" % extent.x)
		var target := "OrderGoalAccept" if accept else "OrderGoalDecline"
		await tap(target)
		require(game.order_goal().get("status") == ("active" if accept else "declined"), "Real pointer choice saves the selected path")
		require(game.coins == coins and game.piece_quality == grade, "Answering the offer is free")
		if accept:
			await press(main.help_button)
			await tap("OrderRewardQuote")
			require(named("OrderGoalSummary") != null and game.order_goal().get("status") == "active", "Free help shows the accepted terms without changing eligibility")
			await capture("help-%d" % extent.x)
			await tap("RewardQuoteClose")
		await clear_teaching()
		var fold_checkpoint := ""
		for tick in range(180):
			await ready_ui()
			if game.phase == "delivery":
				break
			if accept and game.phase == "fold" and fold_checkpoint.is_empty():
				fold_checkpoint = output.path_join("before-fold.json")
				require(Save.save_to_disk(game, fold_checkpoint), "Save the accepted goal before the actual folds")
			await play_one_step()
		await ready_ui()
		require(game.phase == "delivery" and game.last_delivery_accepted, "Real treatment, washing, drying and folds deliver the order")
		require(game.order_job_id == job and game.chapter_summary().objectives[0].completed == 1, "Main chapter target counts with or without the optional goal")
		var bonus := 5 if accept else 0
		require(game.coins == coins + game.last_payment + bonus, "Wallet adds actual base and optional bonus exactly once")
		require((named("OrderGoalResult") != null) == accept, "Receipt shows the selected bonus result")
		require(named("DeliveryResultGold").text == "+%d" % (game.last_payment + bonus), "Receipt shows the exact credited amount")
		await capture("delivery-%d" % extent.x)
		await tap("ReceiptEconomy")
		require(named("ReceiptPaidAmount").text == main.tr("%d altın") % (game.last_payment + bonus), "Receipt details show the combined payment")
		var net := "%.2f" % (float(game.order_economy_receipt().net) + bonus)
		if language == "tr":
			net = net.replace(".", ",")
		require(contains_text(main, main.tr("%s altın") % net), "Displayed net includes the earned bonus and subtracts supplies only once")
		require(game.coins == coins + game.last_payment + bonus, "Viewing paid receipt does not pay again")
		await capture("receipt-%d" % extent.x)
		await tap("ReceiptEconomyClose")
		var path := output.path_join("paid-%d.json" % extent.x)
		var settled: Dictionary = game.order_goal_result()
		var paid: int = game.coins
		require(Save.save_to_disk(game, path), "Save the actual delivered receipt")
		main.queue_free()
		await process_frame
		await create_scene(language)
		require(Save.load_from_disk(main.game, path), "Load receipt into a fresh real UI")
		main._queue_render()
		await ready_ui()
		await tap("HomeStart")
		await ready_ui()
		require(main.game.order_job_id == job and main.game.order_goal_result() == settled and main.game.coins == paid, "Restart preserves receipt, bonus and wallet")
		await capture("resumed-%d" % extent.x)
		main.queue_free()
		await process_frame
	await _missed_goal()
	print("Optional order goal UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _missed_goal() -> void:
	root.content_scale_size = Vector2i(568, 320)
	root.size = root.content_scale_size
	await create_scene("tr")
	require(Save.load_from_disk(main.game, output.path_join("before-fold.json")), "Load the actual advanced order before its folds")
	var game = main.game
	game.piece_quality.fill(89) # Fixed boundary fixture for the missed-goal view.
	var coins: int = game.coins
	main.settings.reduced_motion = true
	main.care_motion.duration_scale = 0.1
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	for tick in range(24):
		await ready_ui()
		if game.phase == "delivery":
			break
		await play_one_step()
	await ready_ui()
	require(game.order_goal_result().get("status") == "missed" and named("OrderGoalResult") != null, "89 percent renders the missed bonus result")
	require(game.last_payment > 0 and game.coins == coins + game.last_payment, "Missing the goal leaves the base payment in the wallet")
	require(game.chapter_summary().objectives[0].completed == 1, "Missing the goal still advances the chapter objective")
	await capture("missed-568")
	await tap("DeliveryContinue")
	require(game.order_goal().is_empty() and named("OrderGoalAccept") == null, "Continuing starts a regular next order")
	main.queue_free()
	await process_frame

func _prepare_advanced() -> void:
	main.settings.reduced_motion = true
	main.care_motion.duration_scale = 0.1
	seed(10043)
	Dev.jump_to_stage(main.game, 5)
	main.game.dev_wash_seconds = 1
	for product_id in main.GameState.PRODUCTS:
		main.game.stock[product_id] = int(main.GameState.PRODUCTS[product_id].doses)
	main._queue_render()

func capture(name: String) -> void:
	await process_frame
	RenderingServer.force_draw(false)
	var image := root.get_texture().get_image()
	require(image != null and not image.is_empty() and image.save_png(output.path_join(name + ".png")) == OK, "Saved rendered frame: " + name)
