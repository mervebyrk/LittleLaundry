extends "res://tools/test_release_chain_ui.gd"

func close_scene() -> void:
	main.queue_free()
	await process_frame

func show_washer() -> void:
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	await ready_ui()

func expire_loads() -> void:
	for job in main.game.wash_queue.jobs:
		if job.status == "running":
			job.finishes_at = int(Time.get_unix_time_from_system()) - 1
	await create_timer(1.25).timeout
	await ready_ui()

func station_fits(names: Array[String]) -> void:
	var view := main.content.get_parent() as ScrollContainer
	var area := view.get_global_rect().grow(1.0)
	for node_name in names:
		var control := named(node_name)
		require(control != null and area.encloses(control.get_global_rect()), "Station shows " + node_name + " without scrolling")
		if control is Button:
			require(minf(control.size.x, control.size.y) >= 48.0, "Station preserves a 48px target: " + node_name)

func check_first_load(language: String) -> void:
	await create_scene(language)
	main.settings.reduced_motion = language == "en"
	main.game.phase = "wash"
	main.game.dev_wash_seconds = 90
	var balance: int = main.game.coins
	var order: String = main.game.order_job_id
	await show_washer()
	station_fits(["MachineArea", "WashBasket_white"])
	require(named("WashStation").is_ancestor_of(named("WashBasket_white")), "The basket is part of the visible machine scene")
	await capture(language + "-basket")
	await tap("WashBasket_white")
	await ready_ui()
	station_fits(["MachineArea", "WashProgramDuration", "WashProgram_normal", "WashProgram_delicate"])
	var duration := named("WashProgramDuration") as Label
	require(duration.text.contains(main.ProgressionRules.duration_label(90)), "Program shows the duration the machine will actually use")
	await capture(language + "-program")
	var program := named("WashProgram_normal") as Button
	var stale: Callable = program.pressed.get_connections()[0].callable
	await press(program)
	stale.call()
	await ready_ui()
	require(main.game.wash_queue.jobs.size() == 1 and main.game.wash_index == 1,
		"Program and stale input start a single load")
	var job: Dictionary = main.game.wash_queue.jobs[0].duplicate()
	require(job.program == "normal" and job.group == "white", "The real job owns the selected load and program")
	var clock := named("MachineLoadStatus_0") as Label
	require(clock != null and not clock.text.is_empty(), "Live countdown is visible beside the machine")
	await capture(language + "-running")
	var start_clock := clock.text
	await create_timer(1.3).timeout
	require(clock.text != start_clock, "The machine countdown updates without changing the deadline")

	await tap("NavigationBack")
	await ready_ui()
	require(main.active_view == "home" and main.game.wash_queue.jobs[0].finishes_at == job.finishes_at,
		"Leaving the station preserves the running load and deadline")
	var path := output.path_join(language + "-running.json")
	require(Save.save_to_disk(main.game, path), "Save the running job")
	await close_scene()
	await create_scene(language)
	main.settings.reduced_motion = language == "en"
	require(Save.load_from_disk(main.game, path), "Reload the running job")
	await show_washer()
	require(main.game.order_job_id == order and main.game.wash_queue.jobs[0].finishes_at == job.finishes_at,
		"Returning from disk reopens the exact load and timer")
	await expire_loads()
	require(main.game.phase == "dry" and named("WorkTaskTitle").text == main.tr("Yük hazır"),
		"The runtime clock carries the same load directly to the drying decision")
	require(not main.modal_overlay.visible and named("DryRisk").text == main.tr("Bu siparişte can eksilmez."),
		"The first warning is visible without blocking the drying choice")
	require(named("DryFabric").text.contains(main.tr("Pamuk")), "Fabric is next to the drying choices")
	var dry_button := named("WorkDry_sun")
	require(dry_button != null and main.get_viewport_rect().encloses(dry_button.get_global_rect()), "Correct drying choice fits the rendered viewport")
	await capture(language + "-dry")
	if language == "en":
		for control in nodes(main):
			if control is Label or control is Button:
				var base := int(control.get_theme_font_size("font_size"))
				control.add_theme_font_size_override("font_size", ceili(base * 1.35))
		await ready_ui()
		require(main.get_viewport_rect().grow(1.0).encloses(main.task_dock.get_global_rect()),
			"The complete short landscape decision fits large text")
		for method in ["sun", "shade", "flat"]:
			require(main.get_viewport_rect().grow(1.0).encloses(named("WorkDry_" + method).get_global_rect()),
				"Each short landscape drying choice remains available: " + method)
		await capture(language + "-dry-large")
		main._queue_render()
		await ready_ui()
	await press(main.help_button)
	require(main.help_overlay.visible and main.help_text.text.contains(main.tr("Sonraki siparişlerde yanlış kurutma 1 can götürür.")),
		"Free help contains the complete future life rule")
	await tap("WorkHelpClose")
	var quality: int = main.game.order_percent()
	await tap("WorkDry_shade")
	await ready_ui()
	require(main.game.dry_index == 0 and main.game.order_percent() < quality and main.game.hearts == 5,
		"First wrong drying still lowers quality and keeps all lives")
	require(main.game.announced_rules.get("drying") == 0 and main.game.coins == balance,
		"The new warning arms the next order without spending gold")
	await tap("WorkDry_sun")
	await ready_ui()
	require(main.game.phase == "fold" and main.game.order_care.drying.get("0") == "sun",
		"The valid choice dries the piece and advances the real order")

	# Represent a subsequent basket with the same saved rule and two real loads.
	main.game.completed_orders = 1
	main.game.set_order(["white_shirt", "silk_blouse"], [{"id": "coffee", "variant": "dried", "piece": 0}])
	main.game.wash_index = 0
	main.game.selected_wash_group = ""
	main.game.dry_index = 0
	main.game.phase = "wash"
	main.game.dev_wash_seconds = 90
	main._queue_render()
	await ready_ui()
	await tap("WashBasket_colored")
	await ready_ui()
	require(main.game.selected_wash_group.is_empty() and main.game.wash_index == 0,
		"A later basket cannot skip the required first load")
	await tap("WashBasket_white")
	await tap("WashProgram_normal")
	await expire_loads()
	require(main.game.phase == "wash" and named("MachineLoadStatus_0").text == main.tr("Yük hazır"),
		"The first load is shown ready while the next basket is available")
	await tap("WashBasket_colored")
	await tap("WashProgram_delicate")
	await expire_loads()
	require(main.game.phase == "dry" and named("DryRisk").text == main.tr("Yanlış seçim 1 can götürür."),
		"The later order keeps its original life rule")
	await tap("WorkDry_shade")
	await ready_ui()
	require(main.game.hearts == 4 and main.game.dry_index == 0,
		"A later wrong drying costs a life and cannot advance")
	await tap("WorkDry_sun")
	await ready_ui()
	await tap("WorkDry_shade")
	await ready_ui()
	require(main.game.phase == "fold" and main.game.order_care.drying.get("1") == "shade",
		"Both real garments dry with their respective methods")
	await close_scene()

func _run() -> void:
	output = "/tmp/ll-wash-dry-station-ui"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for example in [[Vector2i(320, 568), "tr"], [Vector2i(568, 320), "en"]]:
		var extent: Vector2i = example[0]
		var language: String = example[1]
		root.content_scale_size = extent
		root.size = extent
		await check_first_load(language)
	print("Wash/dry station UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
