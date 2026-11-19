extends "res://tools/test_gold_materials_ui.gd"
# Fixtures isolate presentation. Native pointers perform inspection and purchase.
func _run() -> void:
	output = "/tmp/ll-mobile-density-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			main.game.stock.glycerin = 0
			main.game.coins = 60
			main.active_view = "closet"
			main._select_closet_product("glycerin")
			await wait_ui()
			var buy: Button = named("ClosetBuy_glycerin")
			require(buy != null and buy.accessibility_name.contains("4") and buy.accessibility_name.contains("30"),"Purchase shows actual quantity and gold price")
			require(Rect2(Vector2.ZERO,Vector2(extent)).grow(1).encloses(buy.get_global_rect()),"Package price and purchase fit without scrolling")
			var before: Dictionary = Save.to_dictionary(main.game)
			await tap("ProductInfo_glycerin")
			require(main.modal_overlay.visible,"Touch opens full product information")
			await tap("ProductInfoClose")
			require(Save.to_dictionary(main.game) == before,"Reading product information does not change game")
			await tap("ClosetBuy_glycerin")
			require(main.game.coins == 30 and main.game.stock.glycerin == 4,"Native purchase grants exactly displayed package")
			await capture("product-%s-%s" % [extent.x,language])
			var old_info: Callable = named("ProductInfo_glycerin").pressed.get_connections()[0].callable
			main.active_view = "chapters"
			main._select_chapter(5)
			await wait_ui()
			old_info.call()
			await wait_ui()
			require(not main.modal_overlay.visible,"Detached product button cannot open a stale information sheet")
			require(named("ChapterGoal_set_wine_delivery") == null,"Locked chapter does not expose future recipe prose")
			require(named("DeliveryUnlockPreview") != null,"Locked chapter keeps visual contents preview")
			await capture("locked-%s-%s" % [extent.x,language])
			await tap("ChapterAll")
			main.queue_free()
			await process_frame
	print("Mobile density UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
