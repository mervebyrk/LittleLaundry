extends "res://tools/test_release_chain_ui.gd"

func _run() -> void:
	output = "/tmp/ll-focused-shirt-fold-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for language in ["tr", "en"]:
		var extent := Vector2i(320, 568) if language == "tr" else Vector2i(390, 760)
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		main.settings.reduced_motion = language == "en"
		require(Save.load_from_disk(main.game, "/tmp/ll-ui26-fixtures/before-payment.json"), "Load earned folding fixture")
		main._queue_render()
		await wait_ui()
		await tap("HomeStart")
		await ready_ui()
		var expected_job: String = main.game.order_job_id
		var starting_gold: int = main.game.coins
		require(main.game.phase == "fold" and main.current_art.garment_id == "white_shirt", "White shirt opens in the focused layout")
		require(not main.journey_row.visible and named("WorkObjective") == null and named("WorkInstruction") == null, "Repeated stage and instruction stay out of the folding scene")
		require(main.chapter_button.is_visible_in_tree(), "Chapter access stays available")
		var viewport := main.content.get_parent() as ScrollContainer
		require(viewport.get_v_scroll_bar().max_value - viewport.get_v_scroll_bar().page <= 1.0, "Folding scene fits without scrolling")
		require(Rect2(Vector2.ZERO, Vector2(extent)).encloses(named("WorkPrimary").get_global_rect()), "The primary fold action remains on screen")
		await press(main.help_button)
		require(main.help_overlay.visible and main.help_text.text.contains(main._work_objective_text()), "Free help retains the order goal")
		await tap("WorkHelpClose")
		var fold := main.current_art.get_global_rect() as Rect2
		var origin := fold.get_center() + Vector2(24, 0)
		await _focus_native_window()
		pointer(origin, true)
		await process_frame
		pointer(origin - Vector2(64, 0), false)
		if language == "tr":
			await create_timer(0.24).timeout
			require(main.care_motion.busy and main.current_art.progress > 0.0, "The real swipe lifts the cloth before it lands")
			await capture("tr-sleeve-lifting")
		await ready_ui()
		require(main.game.fold_step == 1 and main.current_art.completed_folds == 1, "A real swipe moves one fold and keeps the landed sleeve")
		RenderingServer.force_draw()
		await capture(language + "-second-fold")
		await tap("WorkPrimary")
		await ready_ui()
		require(main.game.fold_step == 2 and main.current_art.completed_folds == 2, "A real button advances the next fold")
		await capture(language + "-final-fold")
		await tap("WorkPrimary")
		await ready_ui()
		require(main.game.phase == "delivery" and main.game.order_job_id == expected_job, "Final fold enters the receipt for the same order")
		require(main.game.coins == starting_gold + 30 and main.game.completed_orders == 1, "Final fold pays exactly once")
		main.queue_free()
		await process_frame
	for garment_id in ["silk_blouse", "tshirt", "wool_sweater", "jeans"]:
		await create_scene("tr")
		main.game.set_order([garment_id], [{"id": "coffee", "variant": "dried", "piece": 0}])
		main.game.phase = "fold"
		main._queue_render()
		await ready_ui()
		await tap("HomeStart")
		await ready_ui()
		require(main.current_art.garment_id == garment_id, "Fold layout uses the current garment")
		for step in range(3):
			var cloth = main.current_art
			require(cloth.completed_folds == step and not cloth.pieces_after(step + 1).is_empty(), "Fold keeps the previous fabric layers")
			if step == 1:
				await capture(garment_id + "-second-fold")
			await tap("WorkPrimary")
			await ready_ui()
		require(main.game.phase == "delivery" and main.game.completed_orders == 1, "All three folds reach delivery once for " + garment_id)
		main.queue_free()
		await process_frame
	print("Focused shirt fold UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
