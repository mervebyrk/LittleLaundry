extends "res://tools/test_gold_materials_ui.gd"
func in_screen(control: Control) -> bool:
	return control != null and Rect2(Vector2.ZERO,main.get_viewport_rect().size).encloses(control.get_global_rect())
func _run() -> void:
	output = "/tmp/ll-material-plan-layout"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			require(main.get_viewport_rect().size == Vector2(extent),"Exact logical viewport")
			require(in_screen(named("HomeStart")) and in_screen(named("HomeChapterCTA")) and in_screen(named("HomeMaterials")),"Home actions fit")
			require(not named("HomeMaterials").get_global_rect().intersects(named("HomeChapterCTA").get_global_rect()),"Materials does not cover chapters")
			main.game.stock.glycerin = 0
			main.game.stock.liquid_soap = 0
			var id: String = main.game.order_job_id
			await tap("HomeMaterials")
			require(named("MaterialPlanTotal").text.contains("50"),"Full package total shown")
			var buy: Button = named("MaterialPlanBuy_glycerin")
			require(buy.disabled and main.game.coins == 12,"Unaffordable purchase disabled")
			await capture("%s-%s-plan" % [extent.x,language])
			await tap("MaterialPlanUpcoming")
			require(named("MaterialPlanFutureTotal").text.contains("63"), "Current package leftovers avoid a duplicate future soap purchase")
			await capture("%s-%s-future" % [extent.x,language])
			await tap("MaterialPlanClose")
			require(main.game.order_job_id == id and main.game.stock.glycerin == 0 and main.game.coins == 12,"Read-only close preserves basket and money")
			require(named("RecoveryEntry") == null,"No home sock shortcut")
			main.queue_free()
			await process_frame
	print("Material plan layout: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
