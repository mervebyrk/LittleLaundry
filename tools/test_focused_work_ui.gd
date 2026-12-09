extends "res://tools/test_gold_materials_ui.gd"
func fits(control: Control, bounds: Rect2) -> bool:
	return control != null and bounds.grow(1).encloses(control.get_global_rect())
func focused_bounds() -> void:
	var viewport := Rect2(Vector2.ZERO, main.get_viewport_rect().size)
	var scroll: Rect2 = main.content.get_parent().get_global_rect()
	if main.portrait_product_tray:
		require(fits(main.product_help_button, viewport), "Help and chapter route visible without scrolling")
		require(viewport.has_point(main.current_art.get_global_rect().get_center()), "Full-bleed garment is centered on the visible worktop")
	else:
		require(fits(main.chapter_button, viewport), "Chapter entry visible without scrolling")
		require(fits(main.current_art, scroll), "Active garment visible without scrolling")
	require(fits(main.task_dock, viewport), "Action dock fits viewport")
	require(fits(named("WorkPrimary"), viewport), "Primary action fits viewport")
func _run() -> void:
	output = "/tmp/ll-focused-work-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in ([Vector2i(320,568)] if "--smoke" in OS.get_cmdline_user_args() or "--compact" in OS.get_cmdline_user_args() else [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]):
		root.content_scale_size = extent
		root.size = extent
		for language in (["tr"] if "--smoke" in OS.get_cmdline_user_args() else ["tr","en"]):
			await create_scene(language)
			main.auto_demo = false # Dedicated replay and model tests cover the automatic first demo.
			main.game.phase = "formula"
			await tap("HomeStart")
			if main.modal_overlay.visible: await click(main.tr("Anladım"))
			var wallet: int = main.game.coins
			var stock: Dictionary = main.game.stock.duplicate()
			var chapter: Dictionary = main.game.chapters.to_dictionary()
			for step in [0,1,2,3]:
				main.game.stain_step = step # Explicit layout fixture, not an earned completion.
				main._queue_render()
				await wait_ui()
				if main.modal_overlay.visible: await click(main.tr("Anladım"))
				focused_bounds()
				require(named("RecipeStrip") == null, "Full recipe does not duplicate the active work")
				if main.portrait_product_tray:
					await tap("TrayHelp")
					require(named("WorkBook") != null and named("DemoReplay") != null and named("HelpChapterMap") != null, "One help button opens the recipe, film and chapters")
					await tap("WorkHelpClose")
				else:
					require(named("WorkBook") != null and named("DemoReplay") != null, "New recipe keeps book and replay access")
				if step == 1:
					require(named("WorkInstruction").text == main.tr("Süre temsili; beklemeden dokunabilirsin."), "Recipe duration is explicitly illustrative")
					await press(main.help_button)
					require(main.help_overlay.visible and main.help_text.text.length() > named("WorkInstruction").text.length(), "Full explanation stays available from real help input")
					require(named("WorkHelpClose").text == main.tr("Anladım, devam et"), "Help close label uses active language")
					await tap("WorkHelpClose")
			await tap("WorkBook")
			require(main.modal_overlay.visible, "Full free recipe opens from real book input")
			await click(main.tr("Kitabı kapat"))
			await tap("DemoReplay")
			require(main.demo_overlay.visible, "Recipe replay opens from real input")
			main._close_demo()
			main.game.cleaned_variants.assign(["coffee:dried"])
			main.game.stain_step = 0
			main._queue_render()
			await wait_ui()
			require(named("RecipeStrip") == null, "Known recipe has a compact workspace")
			if main.portrait_product_tray:
				await tap("TrayHelp")
				require(named("WorkBook") != null, "Known recipe is still free in help")
				await tap("WorkHelpClose")
			else:
				require(named("WorkBook") != null and named("DemoReplay") == null, "Known recipe keeps book access")
			focused_bounds()
			require(main.game.coins == wallet and main.game.stock == stock and main.game.chapters.to_dictionary() == chapter, "Reading help, recipe and demo consumes no resources or goals")
			await tap("ProductTile_glycerin")
			focused_bounds()
			await tap("WorkPrimary")
			require(main.game.stock.glycerin == stock.glycerin-1 and main.game.stain_step == 1, "Simplified primary still applies exactly one dose")
			if extent.x in [320,390] and language == "tr": await capture("%d-active" % extent.x)
			main.queue_free()
			await process_frame
	print("Focused work UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
