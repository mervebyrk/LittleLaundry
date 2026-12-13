extends "res://tools/test_recovery_ui.gd"

func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		root.set_flag(Window.FLAG_NO_FOCUS, true)
	super._initialize()

func _focus_native_window() -> void:
	await wait_ui(0.2)

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Workshop decor UI requires a rendered driver")
		quit(1)
		return
	output = "/tmp/ll-workshop-decor-ui"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for fixture in [[Vector2i(320, 568), "tr"], [Vector2i(568, 320), "tr"], [Vector2i(844, 390), "en"]]:
		var extent: Vector2i = fixture[0]
		var language: String = fixture[1]
		var label := "%d-%s" % [extent.x, language]
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		main.settings.reduced_motion = language == "en"
		main._queue_render()
		await wait_ui()
		await capture("empty-" + label)
		await tap("Nav_workshop")
		var available := (main.content.get_parent() as ScrollContainer).get_global_rect().grow(1)
		for id in ["WorkshopProducts", "WorkshopEquipment", "WorkshopDecor", "WorkshopGold"]:
			var card := named(id)
			require(card != null and available.encloses(card.get_global_rect()), "Workshop entry fits: " + id)
		await capture("workshop-" + label)
		await tap("WorkshopDecor")
		var job: String = main.game.order_job_id
		var stock: Dictionary = main.game.stock.duplicate()
		for id in main.game.EconomyRules.WORKSHOP_DECOR:
			var card := named("DecorPreview_" + id)
			require(card != null and available.encloses(card.get_global_rect()), "Decor entry fits: " + id)
		await capture("catalog-" + label)

		await tap("DecorPreview_lavender_vase")
		var buy := named("DecorBuy") as Button
		require(buy != null and buy.disabled, "Initial balance cannot buy the vase")
		var modal_bounds: Rect2 = main.modal_scroll.get_global_rect().grow(1)
		require(buy != null and modal_bounds.encloses(buy.get_global_rect()), "Purchase stays fully visible with insufficient gold")
		require(named("DecorTablePreview") != null, "Preview shows the item on the same table")
		await capture("balance-" + label)
		await tap("DecorClose")
		require(main.game.coins == 12 and main.game.workshop_decor().owned.is_empty(), "Closing preview does not spend gold")

		main.game.coins = 60
		main.game.equipment.append("cat_cushion")
		main._queue_render()
		await wait_ui()
		await tap("DecorPreview_lavender_vase")
		await capture("vase-preview-" + label)
		buy = named("DecorBuy") as Button
		var close := named("DecorClose")
		require(buy != null and close != null and buy.size.x > close.size.x and buy.size.y >= 48, "Purchase gets more width and keeps a full touch target")
		require(close != null and main.modal_scroll.get_global_rect().grow(1).encloses(close.get_global_rect()), "Close action fits without scrolling")
		var repeat: Callable = buy.pressed.get_connections()[0].callable if buy != null else Callable()
		await tap("DecorBuy")
		if repeat.is_valid():
			repeat.call()
		require(main.game.coins == 42 and main.game.workshop_decor().owned == ["lavender_vase"], "Click and stale event spend exactly once")
		require(main.game.workshop_decor().placed.is_empty(), "Purchase leaves placement to the player")
		await tap("DecorPlace")
		await tap("DecorClose")
		await tap("Nav_home")
		var room := named("HomeRoom")
		require(room != null and room.get("decor_id") == "lavender_vase", "The real home table shows the placed vase")
		await capture("vase-home-" + label)

		var path := output.path_join("resume-" + label + ".json")
		require(Save.save_to_disk(main.game, path), "Save the active order and placed decor to disk")
		main.queue_free()
		await process_frame
		await create_scene(language)
		main.settings.reduced_motion = language == "en"
		require(Save.load_from_disk(main.game, path), "Reload after restarting the rendered scene")
		main._queue_render()
		await wait_ui()
		room = named("HomeRoom")
		require(room != null and room.get("decor_id") == "lavender_vase", "Reloaded home still displays the vase")
		require(main.game.order_job_id == job and main.game.stock == stock and main.game.coins == 42, "Reload preserves order, stock and coin balance")
		require(main.game.has_equipment("cat_cushion"), "Existing cushion remains owned")
		await capture("restored-" + label)

		await tap("Nav_workshop")
		await tap("WorkshopDecor")
		await tap("DecorPreview_lavender_vase")
		await tap("DecorRemove")
		await tap("DecorClose")
		require(main.game.workshop_decor().placed.is_empty() and main.game.workshop_decor().owned == ["lavender_vase"], "Removing the vase preserves ownership")
		for id in ["gingham_linen", "notions_basket"]:
			await tap("DecorPreview_" + id)
			buy = named("DecorBuy") as Button
			require(buy != null and not buy.disabled, "Unowned decoration offers a gold purchase")
			await capture(id + "-preview-" + label)
			await tap("DecorClose")
		await tap("Nav_home")
		room = named("HomeRoom")
		require(room != null and room.get("decor_id").is_empty(), "Home table is empty after removal")
		require(main.game.coins == 42 and main.game.workshop_decor().owned == ["lavender_vase"], "Other previews and removal preserve balance")
		await capture("removed-" + label)
		main.queue_free()
		await process_frame
	print("Workshop decor UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func capture(name: String) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = Vector2(-8, -8)
	motion.global_position = motion.position
	root.push_input(motion, true)
	await process_frame
	RenderingServer.force_draw(false)
	var image := root.get_texture().get_image()
	require(image != null and not image.is_empty() and image.save_png(output.path_join(name + ".png")) == OK, "Rendered frame saved: " + name)
