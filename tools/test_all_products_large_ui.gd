extends "res://tools/test_gold_materials_ui.gd"
var product_cases := 0
func enlarge() -> void:
	for node in nodes(main):
		if node is Label or node is Button:
			if not node.has_meta("large_product_base"):
				node.set_meta("large_product_base",node.get_theme_font_size("font_size"))
			node.add_theme_font_size_override("font_size",ceili(int(node.get_meta("large_product_base"))*1.35))
	await wait_ui(0.1)
func show_product(id: String) -> void:
	main._select_closet_product(id)
	await wait_ui(0.1)
	await enlarge()
func _run() -> void:
	output = "/tmp/ll-all-products-large-ui"
	DirAccess.make_dir_recursive_absolute(output)
	var files: Array[String] = []
	for file in DirAccess.get_files_at("/tmp/ll-final-chapter-chain-ui"):
		if file.begins_with("delivery-") and file.trim_prefix("delivery-").trim_suffix(".json").is_valid_int(): files.append(file)
	files.sort()
	require(not files.is_empty(),"Earned final chapter checkpoint is available")
	if files.is_empty(): quit(1); return
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			require(Save.load_from_disk(main.game,"/tmp/ll-final-chapter-chain-ui/"+files[-1]),"Load genuinely earned final content rights")
			require(main.game.chapter_summary().finished,"Checkpoint completed all released chapters")
			main.active_view = "closet"
			main.settings.reduced_motion = language == "en"
			var ids: Array[String] = main._unlocked_product_ids()
			require(ids.size() == main.game.PRODUCTS.size(),"All current catalog products are genuinely unlocked")
			for id in ids:
				product_cases += 1
				var product: Dictionary = main.game.PRODUCTS[id]
				# Only wallet/stock purchase boundaries are fixtures; never chapter rights.
				main.game.coins = 1000
				main.game.stock[id] = 0
				await show_product(id)
				var title: Label = named("ProductTitle_"+id)
				var buy: Button = named("ClosetBuy_"+id)
				var area: Rect2 = main.content.get_parent().get_global_rect()
				require(area.grow(1).encloses(title.get_global_rect()),"Large product name fits visible content: "+id)
				require(area.grow(1).encloses(buy.get_global_rect()),"Large package price fits above navigation: "+id)
				require(title.get_global_rect().size.y + 1 >= title.get_minimum_size().y,"Large product name is not vertically clipped: "+id)
				require(buy.accessibility_name == main.tr("%d doz al · %d altın") % [product.doses,product.price],"Package amount and gold price remain explicit: "+id)
				if id in main.StainCatalog.HARSH_PRODUCTS:
					var warning: Label = named("ProductWarning_"+id)
					require(warning != null and area.grow(1).encloses(warning.get_global_rect()),"Fabric harm warning remains visible with large text: "+id)
				require(not main.title_label.visible,"Product detail has one readable product heading")
				require(contains_text(buy,("%d doses" if language == "en" else "%d doz") % product.doses),"Visible package quantity names doses, not remaining stock")
				var before: Dictionary = Save.to_dictionary(main.game)
				await tap("ProductInfo_"+id)
				await enlarge()
				await tap("ProductInfoClose")
				require(Save.to_dictionary(main.game) == before,"Product help never changes progress or stock: "+id)
				var old_buy: Callable = buy.pressed.get_connections()[0].callable
				var chapters: Dictionary = main.game.chapters.to_dictionary()
				await tap("ClosetBuy_"+id)
				old_buy.call()
				require(main.game.coins == 1000-product.price and main.game.stock[id] == product.doses,"Native purchase and stale event grant only one displayed pack: "+id)
				require(main.game.chapters.to_dictionary() == chapters,"Buying never changes completed chapter rights: "+id)
				if id in ["alcohol","gall_soap"] and extent.x == 320:
					await enlarge()
					await capture(language+"-large-"+id)
			# Failure paths on the same actual unlocked catalog, without a fake button.
			main.game.coins = 0
			main.game.stock.glycerin = 0
			await show_product("glycerin")
			require(named("ClosetBuy_glycerin").disabled,"Zero gold disables large-text purchase")
			await tap("ClosetBuy_glycerin")
			require(main.game.coins == 0 and main.game.stock.glycerin == 0,"Disabled native purchase cannot charge or grant a pack")
			main.game.coins = 1000
			main.game.stock.glycerin = main.game.shelf_capacity("glycerin")
			await show_product("glycerin")
			require(named("ClosetBuy_glycerin").disabled,"Full shelf disables large-text purchase")
			await tap("ClosetBuy_glycerin")
			require(main.game.coins == 1000,"Full shelf native tap never charges gold")
			main.queue_free()
			await process_frame
	print("All products large UI: %d checks, %d failures, %d product cases" % [checks,failures,product_cases])
	quit(1 if failures else 0)
