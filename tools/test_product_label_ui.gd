extends "res://tools/test_gold_materials_ui.gd"

func check_print(product_id: String) -> void:
	var tile := named("ProductTile_" + product_id) as Button
	require(tile != null, "Product is on the tray: " + product_id)
	if tile == null:
		return
	var art := tile.find_child("ProductPackageArt", true, false) as TextureRect
	var caption := tile.find_child("ProductTileCaption", true, false) as Label
	require(art != null and caption != null and caption.is_visible_in_tree(), "Bottle print stays visible: " + product_id)
	if art == null or caption == null:
		return
	var label_bounds := caption.get_global_rect()
	var font := caption.get_theme_font("font")
	var font_size := caption.get_theme_font_size("font_size")
	var ink_size := font.get_multiline_string_size(caption.text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size)
	var apply := named("WorkPrimary") as Button
	require(caption.text.replace("\n", " ") == tile.accessibility_name, "Bottle carries the full translated name: " + product_id)
	require(Rect2(Vector2.ZERO, caption.size).grow(0.5).encloses(Rect2(Vector2.ZERO, ink_size)), "Full lettering fits the print area: " + product_id)
	require(art.get_global_rect().encloses(label_bounds), "Bottle print follows the artwork: " + product_id)
	require(apply != null and font_size < apply.get_theme_font_size("font_size"), "Bottle print is smaller than the primary action")
	var stock := tile.find_child("ProductTileStock", true, false) as Label
	if product_id == "glycerin":
		require(stock != null and stock.text == main.tr("1 doz"), "Last dose has its own line and uses the singular")
		require(stock != null and not stock.get_global_rect().intersects(label_bounds), "Last dose never covers the printed name")

func _run() -> void:
	output = "/tmp/ll-product-label-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320, 568), Vector2i(390, 844)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr", "en"]:
			await create_scene(language)
			main.runtime_timer.stop()
			main.auto_demo = false
			main.game.phase = "formula"
			main.game.announced_rules = {"product": 0, "drying": 0}
			main.game.save_extensions["first_product_tip_seen_v1"] = true
			main.game.stock.glycerin = 1
			main._queue_render()
			await wait_ui()
			await tap("HomeStart")
			await tap("ProductTile_liquid_soap")
			require(main.game.selected_product == "liquid_soap", "Pointer selects soap from the product tile")
			check_print("glycerin")
			check_print("liquid_soap")
			await capture("%d-%s-last-dose" % [extent.x, language])
			await tap("ProductTile_glycerin")
			require(main.game.stock.glycerin == 1, "Selection alone spends no dose")
			await tap("WorkPrimary")
			require(main.game.stock.glycerin == 0 and main.game.stain_step == 1, "Pointer applies exactly the last dose")
			main.queue_free()
			await process_frame
	print("Product label UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
