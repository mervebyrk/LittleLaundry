extends "res://tools/test_release_chain_ui.gd"

func order_snapshot() -> Dictionary:
	return {
		"id": main.game.order_job_id,
		"phase": main.game.phase,
		"step": main.game.stain_step,
		"coins": main.game.coins,
		"stock": main.game.stock.duplicate(),
		"hearts": main.game.hearts,
		"quality": main.game.order_quality,
		"tests": main.game.fabric_tests.duplicate(),
		"goals": main.game.chapter_summary(),
	}

func run_language(language: String) -> void:
	await create_scene(language)
	main.settings.reduced_motion = language == "en"
	await tap("HomeStart")
	var fabric_before := order_snapshot()
	await capture(language + "-fabric-tip")
	require(named("FirstCareTip") != null, "First fabric displays an object tip")
	var fabric_copy: String = named("FirstCareTipCopy").text
	var skip: Button = named("FirstCareTipSkip")
	require(skip.text == main.tr("Atla") and skip.size.y >= 48, "Skip is localized and touch-sized")
	require(main.current_art.get_global_rect().encloses(named("FirstCareTip").get_global_rect()), "Fabric tip stays inside the garment view")
	await tap("FirstCareTipSkip")
	require(named("FirstCareTip") == null and order_snapshot() == fabric_before, "Skipping fabric assistance changes only its teaching flag")
	await press(main.help_button)
	require(main.help_overlay.visible and main.help_text.text.contains(fabric_copy), "Free help reopens the skipped fabric instruction")
	await tap("WorkHelpClose")
	await tap("NavigationBack")
	await tap("HomeStart")
	require(named("FirstCareTip") == null and order_snapshot() == fabric_before, "Home and resume preserve the skip and order")
	await tap("FeelTest_pinch")
	await tap("FeelTestApply")
	require(main.game.fabric_tests.has("pinch"), "Existing tap alternative applies the garment test")
	await click(main.tr("Pamuk"))
	await ready_ui()
	if main.demo_overlay.visible: await click(main.tr("Şimdi sen dene"))
	await ready_ui()
	if main.modal_overlay.visible: await click(main.tr("Anladım"))
	await ready_ui()
	var product_before := order_snapshot()
	await capture(language + "-product-tip")
	require(named("FirstCareTip") != null, "First product gets an independent tip")
	require(main.current_art.get_global_rect().encloses(named("FirstCareTip").get_global_rect()), "Product tip stays inside the garment view")
	var product_tip := named("FirstCareTip").get_global_rect()
	var tray_help := named("TrayHelp")
	if tray_help != null:
		require(not product_tip.intersects(tray_help.get_global_rect()), "The starter tip leaves the tray help target clear")
	else:
		require(not product_tip.intersects(named("WorkBook").get_global_rect()), "The tip leaves the Book target clear")
		require(not product_tip.intersects(named("DemoReplay").get_global_rect()), "The tip leaves recipe replay clear")
	var product_copy: String = named("FirstCareTipCopy").text
	await tap("FirstCareTipSkip")
	require(named("FirstCareTip") == null and order_snapshot() == product_before, "Skipping product assistance changes neither dose nor progress")
	var path := output + "/" + language + "-resume.json"
	require(Save.save_to_disk(main.game, path), "Save both tip dismissals with the active order")
	main.queue_free()
	await process_frame
	await create_scene(language)
	main.settings.reduced_motion = language == "en"
	require(Save.load_from_disk(main.game, path), "Load the saved starter order")
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	if main.demo_overlay.visible: await click(main.tr("Şimdi sen dene"))
	await ready_ui()
	require(named("FirstCareTip") == null, "Restart retains both tip dismissals")
	var restored := order_snapshot()
	for key in product_before:
		require(restored[key] == product_before[key], "Restart preserves order field: " + key)
	await press(main.help_button)
	require(main.help_overlay.visible and main.help_text.text.contains(product_copy), "Free product help remains available after restart")
	if named("TrayHelp") == null:
		await tap("WorkHelpClose")
	await tap("WorkBook")
	require(main.modal_overlay.visible, "Free recipe opens without spending anything")
	await click(main.tr("Kitabı kapat"))
	await tap("ProductTile_glycerin")
	await tap("WorkPrimary")
	await ready_ui()
	require(main.game.stock.glycerin == int(product_before.stock.glycerin) - 1, "Only applying the product consumes a dose")
	require(named("FirstCareTip") == null, "Later care step does not repeat a starter tip")
	main.queue_free()
	await process_frame

func _run() -> void:
	output = "/tmp/ll-first-care-tips-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for language in ["tr", "en"]:
		var extent := Vector2i(320, 568) if language == "tr" else Vector2i(390, 760)
		root.content_scale_size = extent
		root.size = extent
		await run_language(language)
	print("First care tips UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
