extends "res://tools/test_mobile_header_ui.gd"
func _run() -> void:
	output = "/tmp/ll-work-large-text-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,844),Vector2i(568,320),Vector2i(667,375),Vector2i(844,390),Vector2i(768,1024),Vector2i(1024,768)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			main.runtime_timer.stop()
			main.auto_demo = false
			# Teaching/notice overlays have separate tests; expose the work layout here.
			main.game.announced_rules = {"product":0,"drying":0}
			main.game.coins = 99999
			main.settings.reduced_motion = language == "en"
			var work_viewport := main.content.get_parent() as ScrollContainer
			if main.page_layout.compact_work:
				await enlarge()
				var scrollbar := work_viewport.get_v_scroll_bar()
				var home_area := Rect2(Vector2.ZERO, Vector2(extent)).grow(1)
				require(scrollbar.max_value - scrollbar.page <= 1.0, "Compact home fits without scrolling")
				require(home_area.encloses(main.task_dock.get_global_rect()) and home_area.encloses(main.nav_dock.get_global_rect()), "Home actions and navigation fit")
				var brand := named("HomeTitleCard")
				require(brand != null and home_area.encloses(brand.get_global_rect()), "The full home title fits")
				if extent == Vector2i(320, 568) or extent == Vector2i(568, 320):
					await capture("%d-%s-home" % [extent.x, language])
			main.active_view = "game"
			for phase in main.PHASE_ORDER:
				# Phase fixtures inspect layout; they do not claim earned delivery.
				main.game.phase = phase
				main._queue_render()
				await wait_ui(0.15)
				await enlarge()
				header_fits(phase)
				var area := Rect2(Vector2.ZERO,Vector2(extent)).grow(1)
				require(area.encloses(main.task_dock.get_global_rect()), "Action dock fits large-text work phase: " + phase)
				if main.page_layout.compact_work:
					var scrollbar := work_viewport.get_v_scroll_bar()
					require(scrollbar.max_value - scrollbar.page <= 1.0, "Compact work fits without a vertical scrollbar: " + phase)
					require(main.task_actions.find_children("*", "ScrollContainer", true, false).is_empty(), "Compact actions have no nested scroll rail")
					if phase == "feel":
						for test_id in main.StainCatalog.FABRIC_TESTS:
							var test_button := named("FeelTest_" + test_id)
							require(test_button != null and work_viewport.get_global_rect().grow(1).encloses(test_button.get_global_rect()), "Fabric test is visible in the work area: " + test_id)
				for child in main.journey_row.get_children():
					if main.journey_row.visible: require(area.encloses(child.get_global_rect()),"Stage indicator fits: "+phase)
				for node in nodes(main.task_actions):
					if node is Button and node.is_visible_in_tree():
						require(area.encloses(node.get_global_rect()), "Work action stays reachable: " + str(node.name))
						var caption: Label = node.find_child("ChoiceCaption", true, false)
						if caption != null:
							require(node.get_global_rect().grow(1).encloses(caption.get_global_rect()), "Choice label stays inside its button: " + caption.text)
						if main.page_layout.compact_work and str(node.name).begins_with("ProductTile_"):
							var product_label: Label = node.find_child("ProductTileCaption", true, false)
							require(not node.accessibility_name.is_empty() and node.get_global_rect().grow(1).encloses(product_label.get_global_rect()), "Product name stays inside its tile: " + product_label.text)
						if node.get_script() == main.BasketTarget:
							require(not node.accessibility_name.is_empty(),"Short basket label retains full accessible group")
							require(node.size.x >= node.get_theme_font("font").get_string_size(node.text,HORIZONTAL_ALIGNMENT_LEFT,-1,node.get_theme_font_size("font_size")).x,"Basket label fits as a whole word")
				if extent.x > extent.y and phase == "wash":
					var machine_details: Control = named("MachineDetails")
					require(machine_details != null and work_viewport.get_global_rect().grow(1).encloses(machine_details.get_global_rect()), "Machine status fits beside the washer")
				if extent.x in [320, 568, 667, 844, 1024]: await capture("%d-%s-%s" % [extent.x,language,phase])
			if extent == Vector2i(568, 320) and language == "en":
				await check_product_pages()
			if extent == Vector2i(320, 568) or extent == Vector2i(568, 320):
				await check_restock(work_viewport, extent, language)
			main.queue_free()
			await process_frame
	print("Work large text UI: %d checks, %d failures, %d views" % [checks,failures,inspected])
	quit(1 if failures else 0)

func check_product_pages() -> void:
	# A later shelf is wider than the compact layout. Changing pages must not
	# apply a dose or reset a selection that is still part of the order.
	main.game.phase = main.GameState.PHASE_FORMULA
	main.game.stain_step = main.GameState.STAIN_PRODUCT_ONE
	main.game.completed_orders = 20
	main.game.order_chapter_id = ""
	main.game.order_assist = false
	var options: Array[String] = main.game.formula_product_options()
	require(options.size() > 2, "Later shelf requires more than one page")
	if options.size() < 3:
		return
	var selected := options.front() as String
	main.game.stock[selected] = maxi(1, main.game.stock[selected])
	main.game.selected_product = selected
	var stock: Dictionary = main.game.stock.duplicate()
	var job: String = main.game.order_job_id
	main._queue_render()
	await wait_ui(0.2)
	await tap("ProductPageNext")
	var apply := named("WorkPrimary") as Button
	require(apply != null and apply.disabled, "A product on another page cannot be applied")
	require(named("ProductTile_" + selected) == null and named("ProductTile_" + options[2]) != null, "Next arrow shows the next products")
	await tap("ProductPagePrevious")
	apply = named("WorkPrimary") as Button
	require(named("ProductTile_" + selected) != null and apply != null and not apply.disabled, "Returning to the page restores the selected product action")
	require(main.game.selected_product == selected and main.game.stock == stock and main.game.order_job_id == job, "Pagination preserves selection, stock and active order")
	await capture("568-en-product-pages")

func check_restock(work_viewport: ScrollContainer, extent: Vector2i, language: String) -> void:
	main.game.phase = main.GameState.PHASE_FORMULA
	main.game.stain_step = main.GameState.STAIN_PRODUCT_ONE
	var needed: String = main.game.current_stain().product_one
	main.game.stock[needed] = 0
	main._queue_render()
	await wait_ui(0.15)
	await enlarge()
	var scrollbar := work_viewport.get_v_scroll_bar()
	var area := Rect2(Vector2.ZERO, Vector2(extent)).grow(1)
	var buy := named("RestockBuy_" + needed)
	require(area.encloses(main.task_dock.get_global_rect()) and buy != null and area.encloses(buy.get_global_rect()), "Restock remains reachable after a product runs out")
	require(scrollbar.max_value - scrollbar.page <= 1.0, "Restock fits without scrolling")
	await capture("%d-%s-restock" % [extent.x, language])
