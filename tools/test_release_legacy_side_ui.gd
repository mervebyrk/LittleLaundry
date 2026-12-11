extends "res://tools/test_gold_materials_ui.gd"
func _run() -> void:
	output = "/tmp/ll-release-legacy-side-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	for language in ["tr","en"]:
		await create_scene(language)
		main.game.completed_orders = 2
		main.game.discovered_stains.assign(["coffee"])
		await start_wash_fixture(language)
		require(named("LegacySideCareResume") == null,"Running washer offers no new legacy stain job")
		main._toggle_side_care() # Queued event from a removed historic offer.
		await wait_ui()
		require(main.game.current_side_stain().is_empty() and not main.side_care_open,"Removed offer event cannot open a new job")
		# Fixture uses the old backend to represent an already accepted historical job.
		require(main.game.start_side_care(),"Create accepted historical-job fixture")
		var path := output + "/pending.json"
		require(Save.save_to_disk(main.game,path),"Save historical unfinished stain job")
		main.queue_free()
		await process_frame
		await create_scene(language)
		require(Save.load_from_disk(main.game,path),"Reload preserved historical job")
		main._queue_render()
		await wait_ui()
		await tap("HomeStart")
		await tap("LegacySideCareResume")
		var coins: int = main.game.coins
		var goals: Dictionary = main.game.chapters.to_dictionary()
		var original := named("StainOverlay")
		require(original != null and is_equal_approx(original.modulate.a, 1.0), "An unused historical dose starts with the full stain")
		var first_product: String = main.game.current_side_stain().product_one
		await tap("LegacySideProduct_" + first_product)
		while main.care_motion.busy:
			await wait_ui()
		await wait_ui()
		var faded := named("StainOverlay")
		require(faded != null and faded.modulate.a > 0.0 and faded.modulate.a < 1.0, "Spending one dose visibly fades the historical stain")
		for tick in range(20):
			if main.game.current_side_stain().is_empty(): break
			var stain: Dictionary = main.game.current_side_stain()
			if main.game.side_task_step in [0,2]:
				await tap("LegacySideProduct_" + (stain.product_one if main.game.side_task_step == 0 else stain.product_two))
			else: await tap("LegacySideAction_" + (stain.action_one if main.game.side_task_step == 1 else stain.action_two))
		require(main.game.current_side_stain().is_empty() and main.game.coins == coins+12,"Historical job completes with its unchanged twelve-gold reward")
		require(main.game.chapters.to_dictionary() == goals,"Historical side reward never completes main chapter goals")
		require(named("LegacySideCareResume") == null,"Completion returns to washer without a new legacy offer")
		main._toggle_side_care()
		await wait_ui()
		require(not main.side_care_open,"Finished historical job cannot reopen an empty job page")
		# A second accepted historic fixture tests cancellation without refund/reward.
		require(main.game.start_side_care(),"Create second historical cancellation fixture")
		await wait_ui()
		await tap("LegacySideCareResume")
		var stock: Dictionary = main.game.stock.duplicate()
		var balance: int = main.game.coins
		await tap("LegacySideCancel")
		require(main.game.coins == balance and main.game.stock == stock and main.game.current_side_stain().is_empty(),"Historical cancellation grants neither reward nor materials")
		# Start the historic job, spend a dose, and let the timer expire in its view.
		require(main.game.start_side_care(), "Create accepted washer-finished historical fixture")
		await wait_ui()
		await tap("LegacySideCareResume")
		var recipe: Dictionary = main.game.current_side_stain()
		await tap("LegacySideProduct_" + recipe.product_one)
		require(main.game.side_task_step == 1, "A real input advances the side job before the timer expires")
		var partial_stock: Dictionary = main.game.stock.duplicate()
		require(named("WorkTaskTitle").text != main.tr("Yük hazır"), "Running load has no ready message")
		for job in main.game.wash_queue.jobs:
			job.finishes_at = int(Time.get_unix_time_from_system()) - 1
		await wait_ui(1.3)
		require(main.game.phase == "wash" and main.side_care_open, "Machine deadline keeps the partially completed side job visible")
		require(named("WorkTaskTitle").text == main.tr("Yük hazır"), "Ready message appears inside the side job")
		await capture(language + "-ready-in-side-job")
		await tap("LegacySideReturnToWasher")
		require(not main.side_care_open and main.game.side_task_step == 1 and main.game.stock == partial_stock and main.game.coins == balance, "Return keeps the step, spent dose and balance")
		require(named("WorkTaskTitle").text == main.tr("Yük hazır"), "Washer shows the same ready status")
		await capture(language + "-ready-at-washer")
		require(Save.save_to_disk(main.game, path), "Save the partial side job after the washer is ready")
		main.queue_free()
		await process_frame
		await create_scene(language)
		require(Save.load_from_disk(main.game, path), "Reload the ready washer and partial job")
		main._queue_render()
		await wait_ui()
		await tap("HomeStart")
		await tap("LegacySideCareResume")
		require(main.game.side_task_step == 1 and main.game.stock == partial_stock, "Reopened side job resumes at its paid-for action")
		for tick in range(20):
			if main.game.current_side_stain().is_empty(): break
			var stain: Dictionary = main.game.current_side_stain()
			if main.game.side_task_step in [0,2]:
				await tap("LegacySideProduct_" + (stain.product_one if main.game.side_task_step == 0 else stain.product_two))
			else: await tap("LegacySideAction_" + (stain.action_one if main.game.side_task_step == 1 else stain.action_two))
		await wait_ui(1.3)
		require(main.game.phase == "dry" and main.game.coins == balance+12,"Saved historical job can finish after washer, then resume main drying")
		require(main.game.chapters.to_dictionary() == goals,"Late historical completion still does not count main goals")
		await capture(language+"-washer-no-new-legacy-offer")
		main.queue_free()
		await process_frame
	print("Release legacy side UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
