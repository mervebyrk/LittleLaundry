extends "res://tools/test_release_chain_ui.gd"

func click(label: String) -> void:
	await super.click(main.tr(label))

func _run() -> void:
	require(DisplayServer.get_name() != "headless", "Native renderer required")
	var baseline := OS.get_cmdline_user_args().has("--baseline")
	output = "/tmp/ll-water-temperature-ui"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for fixture in [[Vector2i(320, 568), "tr", false], [Vector2i(568, 320), "en", true]]:
		var extent: Vector2i = fixture[0]
		var language: String = fixture[1]
		var reduced_motion: bool = fixture[2]
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		await _reach_wine_soak(reduced_motion)
		await capture(language + "-soak")
		var checkpoint := Save.to_dictionary(main.game)
		await play_one_step()
		await ready_ui()
		require(main.game.stain_step == main.game.STAIN_COMPLETE, "Original soak completes fresh wine")
		await capture(language + "-complete")
		if not baseline:
			await _restore(language, reduced_motion, checkpoint)
			await _play_temperature_choices(language, reduced_motion)
		main.queue_free()
		await process_frame
	print("Water temperature UI (%s): %d checks, %d failures" % ["baseline" if baseline else "updated", checks, failures])
	quit(1 if failures else 0)

func _reach_wine_soak(reduced_motion: bool) -> void:
	var game = main.game
	main.settings.reduced_motion = reduced_motion
	seed(11029)
	require(game.chapters.debug_complete_objective("coffee_delivery"), "Chapter 1 fixture unlocked")
	require(game.chapters.debug_complete_objective("oil_delivery"), "First Chapter 2 objective completed")
	game.completed_orders = 2
	game.known_fabrics.append("cotton")
	for item in game.chapters.eligible_content().products:
		game.stock[item] = 3
	game.dev_wash_seconds = 1
	game.reset()
	require(game.order_objective_id == "wine_delivery" and game.phase == "formula", "Generated Chapter 2 wine order")
	await ready_ui()
	await tap("HomeStart")
	await clear_teaching()
	for _step in range(3):
		await play_one_step()
		await ready_ui()
	require(game.stain_step == game.STAIN_ACTION_TWO and game.stain_progress == 70, "Both original doses and first move reach the soak step")

func _restore(language: String, reduced_motion: bool, checkpoint: Variant) -> void:
	main.queue_free()
	await process_frame
	await create_scene(language)
	var restored := Save.load_from_disk(main.game, checkpoint) if checkpoint is String else Save.apply_dictionary(main.game, checkpoint)
	require(restored, "Load same order at saved soak")
	main.settings.reduced_motion = reduced_motion
	main.game.dev_wash_seconds = 1
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	await clear_teaching()

func _play_temperature_choices(language: String, reduced_motion: bool) -> void:
	var game = main.game
	var stock: Dictionary = game.stock.duplicate()
	var coins: int = game.coins
	var hearts: int = game.hearts
	var job: String = game.order_job_id
	var piece: int = game.stained_piece()
	var quality: int = game.piece_quality[piece]
	var entry := named("WaterTemperature") as Button
	require(entry != null and entry.size.y >= 48 and Rect2(Vector2.ZERO, Vector2(root.size)).encloses(entry.get_global_rect()), "Optional temperature entry fits the viewport")
	await tap("WaterTemperature")
	require(named("WaterTemperatureReason") != null, "Free explanation is rendered with the options")
	for temperature in ["cold", "warm", "hot"]:
		var control := named("WaterTemperature_" + temperature)
		require(control != null and control.size.x >= 48 and control.size.y >= 48 and main.modal_scroll.get_global_rect().grow(1).encloses(control.get_global_rect()), "Temperature tile has a full visible tap target")
	await capture(language + "-choices")
	await tap("WaterTemperatureClose")
	require(not main.modal_overlay.visible and game.stain_progress == 70 and game.piece_quality[piece] == quality and game.stock == stock and game.coins == coins, "Opening and closing the picker is free")

	await _choose_temperature("warm")
	var warm := int(game.EconomyRules.PENALTY_WRONG_MOVE)
	require(game.stain_step == game.STAIN_ACTION_TWO and game.stain_progress == 60, "Warm selection remains on the soak step")
	require(game.piece_quality[piece] == quality - warm and game.hearts == hearts and game.stock == stock, "Warm water costs quality only")
	await capture(language + "-warm")

	await _choose_temperature("hot")
	var hot := int(game.EconomyRules.PENALTY_HOT_WATER)
	require(game.stain_progress == 50 and game.piece_quality[piece] == quality - warm - hot and game.hearts == hearts - 1 and game.stock == stock, "Hot water costs quality and one life without another dose")
	await capture(language + "-hot")
	var path := output.path_join(language + "-after-hot.json")
	require(Save.save_to_disk(game, path), "Save order after the rejected temperature")
	await _restore(language, reduced_motion, path)
	game = main.game
	require(game.order_job_id == job and game.stain_progress == 50 and game.hearts == hearts - 1 and game.piece_quality[piece] == quality - warm - hot, "Reopened basket keeps current stain, life and quality")
	require(game.stock == stock and game.coins == coins, "Reopen preserves doses and wallet")

	await _choose_temperature("cold", reduced_motion)
	require(game.stain_step == game.STAIN_COMPLETE and game.stain_progress == 100 and game.stock == stock, "Cold alternative completes the original step without an extra dose")
	require(main.current_art.get_node_or_null("StainOverlay") == null, "The rendered stain clears")
	await capture(language + "-resumed-complete")
	for _step in range(80):
		if game.phase == "delivery":
			break
		await play_one_step()
		await ready_ui()
	require(game.phase == "delivery" and game.last_delivery_accepted and game.order_job_id == job, "Real inputs deliver the restored wine order")
	var objectives: Array = game.delivery_objectives()
	require(objectives.any(func(goal: Dictionary) -> bool: return goal.id == "wine_delivery" and goal.completed == 1), "Actual delivery grants the wine objective for this job")
	require(game.receipt()[piece].percent == quality - warm - hot and game.coins == coins + game.last_payment, "Delivered receipt settles the reduced quality once")
	await tap("ReceiptEconomy")
	await capture(language + "-receipt")
	print("Wine receipt (%s): garment %d%%, paid %d gold" % [language, game.receipt()[piece].percent, game.last_payment])

func _choose_temperature(temperature: String, use_touch := false) -> void:
	await tap("WaterTemperature")
	var choice := named("WaterTemperature_" + temperature) as Button
	require(choice != null, "Visible " + temperature + " water choice")
	var late: Callable = choice.pressed.get_connections()[0].callable
	if use_touch:
		var position := choice.get_global_rect().get_center()
		for pressed in [true, false]:
			var event := InputEventScreenTouch.new()
			event.position = position
			event.pressed = pressed
			Input.parse_input_event(event)
			Input.flush_buffered_events()
			await wait_ui()
	else:
		await press(choice)
	await ready_ui()
	var input := "InputEventScreenTouch" if use_touch else "pointer"
	require(not main.modal_overlay.visible, "Temperature choice returns to the work surface after " + input)
	var after := Save.to_dictionary(main.game)
	late.call()
	await ready_ui()
	require(Save.to_dictionary(main.game) == after, "The same " + temperature + " signal cannot apply twice")
