extends "res://tools/test_release_chain_ui.gd"

func click(label: String) -> void:
	await super.click(main.tr(label))

func _run() -> void:
	require(DisplayServer.get_name() != "headless", "Native renderer required")
	var baseline := OS.get_cmdline_user_args().has("--baseline")
	output = "/tmp/ll-partial-stain-ui"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for fixture in [[Vector2i(320, 568), "tr"], [Vector2i(568, 320), "en"]]:
		var extent: Vector2i = fixture[0]
		var language: String = fixture[1]
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		await _reach_last_rub()
		await capture(language + "-choice")
		var checkpoint := Save.to_dictionary(main.game)
		await play_one_step()
		await ready_ui()
		require(main.game.stain_progress == 100, "Finishing the last rub removes the stain")
		await capture(language + "-full")
		require(main.current_art.get_node_or_null("StainOverlay") == null, "Full result hides the stain")
		if not baseline:
			main.queue_free()
			await process_frame
			await create_scene(language)
			require(Save.apply_dictionary(main.game, checkpoint), "Restore exact pre-choice basket from checkpoint")
			main.game.dev_wash_seconds = 1
			main.settings.reduced_motion = true
			main.care_motion.duration_scale = 0.1
			main._queue_render()
			await ready_ui()
			await tap("HomeStart")
			await clear_teaching()
			await _finish_partial_order(language)
		main.queue_free()
		await process_frame
	print("Partial stain UI (%s): %d checks, %d failures" % ["baseline" if baseline else "updated", checks, failures])
	quit(1 if failures else 0)

func _reach_last_rub() -> void:
	var game = main.game
	main.settings.reduced_motion = true
	main.care_motion.duration_scale = 0.1
	seed(7601)
	game.chapters.debug_complete_objective("coffee_delivery")
	game.known_fabrics.append("cotton")
	game.completed_orders = 1
	for item in game.chapters.eligible_content().products:
		game.stock[item] = 3
	game.dev_wash_seconds = 1
	game.reset()
	require(game.order_objective_id == "oil_delivery" and game.phase == "formula", "Generated Chapter 2 oil order")
	await ready_ui()
	await tap("HomeStart")
	await clear_teaching()
	await _reject_wrong_product()
	for _step in range(4):
		await play_one_step()
		await ready_ui()
	require(game.stain_progress == 85 and game.stain_step == game.STAIN_ACTION_TWO, "Oil faded to 85% before last rub")

func _reject_wrong_product() -> void:
	var game = main.game
	var options: Array[String] = game.formula_product_options()
	options.erase(game.current_stain().product_one)
	require(not options.is_empty(), "Oil order has a distractor product")
	var product: String = options[0]
	var stock: int = game.stock[product]
	var hearts: int = game.hearts
	await select_recipe_product(product)
	await ready_ui()
	require(game.selected_product == product, "Wrong product selected by real pointer")
	var apply := find_button(main.tr("Uygula · 1 doz"))
	require(apply != null, "Wrong product has the original apply control")
	var late: Callable = apply.pressed.get_connections()[0].callable
	await press(apply)
	await ready_ui()
	await capture(main.settings.language + "-failed")
	var quality: int = game.order_percent()
	var mistakes: int = game.order_mistakes
	require(game.stock[product] == stock - 1 and mistakes == 1 and game.stain_progress == 0 and quality < 100, "Failed attempt consumes one dose and leaves the stain visible")
	late.call()
	await ready_ui()
	require(game.stock[product] == stock - 1 and game.order_percent() == quality and game.hearts == hearts and game.order_mistakes == mistakes, "Delayed signal cannot charge wrong product twice")
	await clear_teaching()

func _finish_partial_order(language: String) -> void:
	var game = main.game
	var stock: Dictionary = game.stock.duplicate()
	var hearts: int = game.hearts
	var coins: int = game.coins
	var misses: int = game.order_mistakes
	var job: String = game.order_job_id
	var piece: int = game.stained_piece()
	var quality: int = mini(85, game.piece_quality[piece])
	await press(main.help_button)
	require(main.help_overlay.visible and game.stock == stock and game.coins == coins, "Recipe help remains available and free at the choice")
	await tap("WorkHelpClose")
	await ready_ui()
	var button := named("FinishPartialStain") as Button
	require(button != null and button.size.y >= 48 and Rect2(Vector2.ZERO, Vector2(root.size)).encloses(button.get_global_rect()), "Partial choice fits the viewport with a 48 px tap target")
	var late: Callable = button.pressed.get_connections()[0].callable
	await press(button)
	await ready_ui()
	require(game.stain_step == game.STAIN_COMPLETE and game.stain_progress == 85 and game.partial_stain_percent(0) == 85, "Partial finish records the current stain")
	require(game.receipt()[piece].percent == quality and game.recipe_success_count("oil:cotton") == 0, "Partial result caps garment quality and preserves full cleaning credit")
	late.call()
	await ready_ui()
	require(game.stock == stock and game.coins == coins and game.hearts == hearts and game.order_mistakes == misses, "Partial finish and its stale signal consume no dose, life or gold")
	var mark := main.current_art.get_node_or_null("StainOverlay") as TextureRect
	require(mark != null and mark.modulate.a >= 0.25 and mark.modulate.a < 1.0, "Partial result keeps a legible, faded stain")
	var opacity := mark.modulate.a
	var quality_text := main.tr("Parça kalitesi %s") % main.Localization.percent(quality)
	require(contains_text(main.task_actions, quality_text), "Quality remains visible in both orientations")
	await capture(language + "-partial")
	await play_one_step()
	await ready_ui()
	require(game.phase == "prepare", "Continue enters preparation using a real pointer")
	_require_overlay(opacity, "Preparation keeps the same remaining stain")
	await capture(language + "-prepare")
	for _step in range(80):
		if game.phase == "delivery":
			break
		await play_one_step()
		await ready_ui()
	require(game.phase == "delivery" and game.last_delivery_accepted and game.order_job_id == job, "Real preparation, sort, wash, dry and folds deliver the partial order")
	var objectives: Array = game.chapter_summary().objectives
	require(objectives[0].id == "oil_delivery" and objectives[0].completed == 1, "Partial-quality oil order counts toward the chapter")
	var result: Dictionary = game.order_reward_result()
	require(int(result.percents[piece]) == quality and game.last_payment < game.full_price() and game.coins == coins + game.last_payment, "Actual payment uses partial quality once")
	await tap("ReceiptEconomy")
	var value := "%d%%" % quality if language == "en" else "%%%d" % quality
	require(contains_text(main.modal_stack, value), "Receipt displays the localized garment quality")
	require(contains_text(main.modal_stack, main.tr("Yağ") + " · " + main.tr("Kısmi leke")), "Receipt names the partial stain")
	await capture(language + "-receipt")

func _require_overlay(expected: float, message: String) -> void:
	var overlay := main.current_art.get_node_or_null("StainOverlay") as TextureRect
	require(overlay != null and is_equal_approx(overlay.modulate.a, expected), message)
