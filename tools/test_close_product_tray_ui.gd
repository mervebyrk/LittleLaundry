extends "res://tools/test_release_chain_ui.gd"

func _run() -> void:
	output = "/tmp/ll-a-tray-after"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for language in ["tr", "en"]:
		var extent := Vector2i(320, 568) if language == "tr" else Vector2i(390, 760)
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		main.game.phase = "formula"
		main.game.announced_rules = {"product": 0}
		main.auto_demo = false
		await tap("HomeStart")
		await tap("ProductTile_glycerin")
		require(main.game.selected_product == "glycerin", "Actual touch selects the same product as the concept")
		RenderingServer.force_draw()
		await capture(language + "-selected")
		var body := main.content.get_parent() as ScrollContainer
		require(main.current_art.size.y > extent.y * 0.46, "Garment area reserves at least 46 percent of screen height")
		require(body.get_v_scroll_bar().max_value - body.get_v_scroll_bar().page <= 1.0, "Close-up and tray fit without scrolling")
		require(named("TrayHelp") != null and named("WorkFabricCaption") == null and named("WorkBook") == null, "Only one visible help entry and no duplicate fabric caption")
		await tap("TrayHelp")
		require(named("WorkBook") != null and named("DemoReplay") != null and named("OrderRewardQuote") != null, "Recipe, film and quotation are reachable from help")
		await tap("WorkHelpClose")
		var stock: int = main.game.stock.glycerin
		await tap("WorkPrimary")
		require(main.game.stock.glycerin == stock - 1 and main.game.stain_step == 1, "Actual Apply uses one dose and advances the same order")
		main.queue_free()
		await process_frame
	print("Tray visual check: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
