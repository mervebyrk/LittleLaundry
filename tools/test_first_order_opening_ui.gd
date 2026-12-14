extends "res://tools/test_release_chain_ui.gd"

func click(label: String) -> void:
	await super.click(main.tr(label))

func close_scene() -> void:
	main.queue_free()
	await process_frame

func create_opening(language: String) -> void:
	main = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.preview_language = language
	main.preview_first_care_opening = true
	main.dev_tools_enabled = false
	root.add_child(main)
	main.game.dev_wash_seconds = 1
	await ready_ui()

func check_help() -> void:
	var before: Dictionary = Save.to_dictionary(main.game)
	await tap("TrayHelp")
	require(main.help_overlay.visible and main.help_text.text.contains(main.tr("Kumaş: %s").get_slice(":", 0)), "Fabric explanation is in free help")
	await tap("DemoReplay")
	require(main.demo_overlay.visible and not main.demo_first_time, "Full recipe film opens on request")
	await tap("DemoClose")
	require(not main.modal_overlay.visible, "Closing free replay does not introduce a product warning")
	await tap("TrayHelp")
	await tap("WorkBook")
	require(main.modal_overlay.visible, "Free book opens on request")
	await click("Kitabı kapat")
	require(Save.to_dictionary(main.game) == before, "Free help leaves the saved order and wallet unchanged")

func run_language(language: String) -> void:
	await create_opening(language)
	require(main.active_view == "game" and main.game.first_care_opening_active(),
		"Fresh players start on the real stained shirt")
	require(main.game.fabric_tests.is_empty() and main.game.known_fabrics.is_empty(),
		"Quick introduction awards no learned fabrics")
	require(not main.modal_overlay.visible and not main.demo_overlay.visible and named("FirstCareTip") == null,
		"No dialog interrupts the first useful input")
	var original_id: String = main.game.order_job_id
	var original_coins: int = main.game.coins
	var starting_stock: int = main.game.stock.glycerin
	var stained_piece := named("StainOverlay")
	var target := named("FirstStainTarget") as Button
	require(target != null and target.size.x >= 48 and target.size.y >= 48,
		"Visible stain target meets the touch minimum")
	require(target.get_global_rect().get_center().distance_to(stained_piece.get_global_rect().get_center()) < 1.0,
		"First action targets the actual rendered stain")
	require(target.accessibility_name == main.tr("Lekeye dokun") and named("WorkPrimary") != null,
		"Both accessible localized controls reach the first dose")
	await capture(language + "-opening")

	# Back and resume should keep the same first care step, even after loading.
	var path := output.path_join(language + "-resume.json")
	require(Save.save_to_disk(main.game, path), "Persist the untouched first care step")
	await close_scene()
	await create_scene(language)
	require(Save.load_from_disk(main.game, path), "Reload paused first care from disk")
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	await ready_ui()
	require(main.game.order_job_id == original_id and named("FirstStainTarget") != null,
		"Returning to the saved first step restores its contact cue")
	main.game.dev_wash_seconds = 1
	main.settings.reduced_motion = language == "en"
	await check_help()

	var started := Time.get_ticks_msec()
	var stale: Callable = named("FirstStainTarget").pressed.get_connections()[0].callable
	await tap("FirstStainTarget" if language == "tr" else "WorkPrimary")
	await ready_ui()
	var elapsed := Time.get_ticks_msec() - started
	stale.call()
	await ready_ui()
	require(main.game.stain_progress == 25 and main.game.stock.glycerin == starting_stock - 1,
		"Applying once reveals the first visible effect and consumes exactly one dose")
	require(main.game.coins == original_coins and main.game.order_quality == 100 and main.game.hearts == 5,
		"Opening preserves regular quality, balance and lives")
	require(is_equal_approx(named("StainOverlay").modulate.a, 0.75) and named("FirstStainTarget") == null,
		"Object visibly changes and the opening target is retired")
	print("First visible effect: one input, %d automated ms (%s)" % [elapsed, language])
	await capture(language + "-first-effect")

	require(Save.save_to_disk(main.game, path), "Persist the committed first dose")
	await close_scene()
	await create_scene(language)
	require(Save.load_from_disk(main.game, path), "Load the committed first dose after restart")
	require(main.game.order_job_id == original_id and main.game.stock.glycerin == starting_stock - 1,
		"Restart keeps the same basket and single spent dose")
	main.game.dev_wash_seconds = 1
	main.settings.reduced_motion = true
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	await ready_ui()
	require(named("FirstStainTarget") == null and main.game.stain_step == main.game.STAIN_ACTION_ONE,
		"Existing orders resume the committed step instead of starting over")

	for step in range(90):
		if main.game.phase == "delivery":
			break
		await play_one_step()
	require(main.game.phase == "delivery" and main.game.last_delivery_accepted and main.game.last_payment > 0,
		"Real first delivery completes with its regular reward")
	require(main.game.chapter_summary().index == 1 and main.game.coins == original_coins + main.game.last_payment,
		"Real delivery advances the chapter and pays once")
	await capture(language + "-delivery")
	await close_scene()

func _run() -> void:
	output = "/tmp/ll-first-order-opening-ui"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(320, 568)
	root.size = Vector2i(320, 568)
	for language in ["tr", "en"]:
		await run_language(language)
	print("First-order opening UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
