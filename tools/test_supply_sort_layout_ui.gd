extends "res://tools/test_supply_sort_ui.gd"
func in_screen(control: Control) -> bool:
	return control != null and Rect2(Vector2.ZERO,main.get_viewport_rect().size).encloses(control.get_global_rect())
func _run() -> void:
	output = "/tmp/ll-supply-sort-layout"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			main.game.phase = main.game.PHASE_FORMULA
			main.game.coins = 0
			for id in main.game.PRODUCTS: main.game.stock[id] = 0
			await tap("HomeMaterials")
			await tap("SupplySortEntry")
			await tap("SupplySortStart")
			for kind in ["shirt","towel","trousers"]:
				require(in_screen(named("SupplySortChoice_"+kind)),"Each visual shelf fits viewport")
			await capture("%s-%s-active" % [extent.x,language])
			await tap("SupplySortChoice_" + main.game.supply_sort_item())
			require(main.game.supply_sort_job().step == 1,"Pointer works at this viewport")
			await tap("SupplySortBack")
			require(main.game.coins == 0,"Closing partial work cannot pay")
			await tap("MaterialPlanPlay")
			require(named("SupplySortEntry") != null,"Stalled care also offers the earned recovery job")
			await tap("SupplySortEntry")
			require(main.game.supply_sort_job().step == 1,"Care entry resumes the pending item")
			main.queue_free()
			await process_frame
	print("Supply sort layout: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
