extends "res://tools/test_gold_materials_ui.gd"

const PHONE := Vector2i(568, 320)
const WIDE_PHONE := Vector2i(844, 390)
const TABLET := Vector2i(1024, 768)
const PORTRAIT := Vector2i(390, 844)

func assert_target(button: Control, bounds: Rect2) -> void:
	require(button != null, "A usable control is present")
	if button == null:
		return
	require(bounds.grow(1).encloses(button.get_global_rect()), "Control fits its layout: " + str(button.name))
	require(minf(button.size.x, button.size.y) >= 48, "Control keeps a 48 px touch target: " + str(button.name))

func check_pager() -> void:
	main.game.completed_orders = 20
	main.game.set_order(["white_shirt"], [{"id": "wine", "variant": "fresh", "piece": 0}])
	main.game.order_assist = false
	main.game.phase = "formula"
	main.game.stain_step = main.GameState.STAIN_PRODUCT_TWO
	main.game.stock.oxygen_bleach = 1
	main._queue_render()
	await wait_ui()
	var dock: Rect2 = main.task_dock.get_global_rect()
	for name in ["ProductPagePrevious", "ProductPageNext"]:
		var button := named(name)
		assert_target(button, dock)
		require(button != null and is_equal_approx(button.size.x, button.size.y), "Pager stays square: " + name)
	var apply := named("WorkPrimary") as Button
	assert_target(apply, dock)
	if apply != null:
		var width := apply.get_theme_font("font").get_string_size(
			apply.text, HORIZONTAL_ALIGNMENT_LEFT, -1, apply.get_theme_font_size("font_size")
		).x
		var margins := (apply.get_theme_stylebox("disabled") if apply.disabled else apply.get_theme_stylebox("normal")).get_minimum_size().x
		require(width + margins <= apply.size.x + 1, "Product action has room for its full label")
	var stock: Dictionary = main.game.stock.duplicate()
	await tap("ProductPageNext")
	require(main.product_page == 1, "Native right arrow shows the next page")
	await tap("ProductPagePrevious")
	require(main.product_page == 0 and main.game.stock == stock, "Returning from the next page spends no stock")
	await capture(main.settings.language + "-pager")

func _run() -> void:
	output = "/tmp/ll-responsive-control-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for language in ["tr", "en"]:
		root.content_scale_size = PHONE
		root.size = PHONE
		await create_scene(language)
		main.auto_demo = false
		main.runtime_timer.stop()
		main.settings.reduced_motion = true
		main.game.announced_rules = {"product": 0, "drying": 0}
		var dock: Rect2 = main.task_dock.get_global_rect()
		assert_target(named("HomeStart"), dock)
		assert_target(named("HomeChapterCTA"), dock)
		assert_target(named("HomeMaterials"), dock)
		require(named("HomeChapterCTA").size.x > named("HomeMaterials").size.x, "Home shortcuts distribute room by content")
		await tap("HomeStart")
		var scroll := main.content.get_parent() as ScrollContainer
		var tip := named("FirstCareTip")
		require(tip != null and not tip.get_global_rect().intersects(main.current_art.get_global_rect()), "Landscape guidance leaves the garment clear")
		assert_target(named("FirstCareTipSkip"), scroll.get_global_rect())
		var test := named("FeelTest_water")
		assert_target(test, scroll.get_global_rect())
		var caption := test.find_child("FabricTestCaption", true, false) as Label
		require(caption != null and caption.size.x >= caption.get_theme_font("font").get_string_size(
			caption.text, HORIZONTAL_ALIGNMENT_LEFT, -1, caption.get_theme_font_size("font_size")
		).x, "Fabric test name fits on its button")
		await tap("FirstCareTipSkip")
		await tap("FeelTest_pinch")
		await tap("FeelTestApply")
		require(main.game.fabric_tests.size() == 1, "Landscape fabric control applies one test")
		await click(main.tr(main.StainCatalog.FABRICS[main.game.current_stain().fabric].name))
		if main.modal_overlay.visible:
			await click(main.tr("Anladım"))
		await tap("ProductTile_glycerin")
		var job: String = main.game.order_job_id
		var stock: Dictionary = main.game.stock.duplicate()
		var previous_height := 0.0
		var previous_type := 0
		for extent in [PHONE, WIDE_PHONE, TABLET, PORTRAIT]:
			root.content_scale_size = extent
			root.size = extent
			await wait_ui()
			require(main.game.order_job_id == job and main.game.selected_product == "glycerin" and main.game.stock == stock, "Resizing preserves the selected product and order")
			assert_target(named("WorkPrimary"), Rect2(Vector2.ZERO, Vector2(extent)))
			if extent.x > extent.y:
				var height: float = main.current_art.size.y
				var heading := named("WorkTaskTitle") as Label
				var type_size := heading.get_theme_font_size("font_size")
				require(height > previous_height and type_size >= previous_type, "Work art grows and title stays readable on a larger landscape screen")
				require(main.chapter_button.size.x <= type_size * 6.0, "Short chapter progress does not fill the header")
				previous_height = height
				previous_type = type_size
			await capture("%d-%s-work" % [extent.x, language])
		await tap("WorkPrimary")
		require(main.game.stock.glycerin == stock.glycerin - 1 and main.game.stain_step == 1, "Apply still spends exactly one dose after device rotation")
		root.content_scale_size = PHONE
		root.size = PHONE
		await check_pager()
		main.queue_free()
		await process_frame
	print("Responsive control UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
