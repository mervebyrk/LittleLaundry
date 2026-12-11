extends "res://tools/test_release_chain_ui.gd"
# Explicit recipe fixtures verify presentation/input contracts; earned first and
# second orders are separately exercised by test_care_workspace_ui.gd.
func key_press(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = true
	root.push_input(event, true)
	await process_frame
	event = InputEventKey.new()
	event.keycode = code
	event.physical_keycode = code
	event.pressed = false
	root.push_input(event, true)
	await wait_ui()

func _run() -> void:
	output = "/tmp/ll-storybook-pilot-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,760)
	root.size = Vector2i(390,760)
	for language in ["tr","en"]:
		await create_scene(language)
		main.auto_demo = false
		main.game.announced_rules = {"product":0,"drying":0}
		main.game.phase = "formula"
		await tap("HomeStart")
		await ready_ui()
		if main.modal_overlay.visible: await press(find_button(main.tr("Anladım")))
		await _focus_native_window()
		var caption: Control = named("WorkFabricCaption")
		var viewport := main.content.get_parent() as ScrollContainer
		require(caption != null and viewport.get_global_rect().encloses(caption.get_global_rect()), "Fabric caption is fully visible at 390 × 760")
		await capture(language + "-product-picker")
		var tile: Button = named("ProductTile_glycerin")
		require(tile != null, "Product remains reachable in the illustrated care screen")
		tile.grab_focus()
		await process_frame
		var focus_style := tile.get_theme_stylebox("focus") as StyleBoxFlat
		require(tile.has_focus() and focus_style != null and focus_style.border_width_left >= 3, "Product has a visible keyboard focus ring")
		await key_press(KEY_SPACE)
		require(main.game.selected_product == "glycerin", "Real keyboard input selects the product")
		var apply: Button = named("WorkPrimary")
		var stock: int = main.game.stock.glycerin
		apply.grab_focus()
		await key_press(KEY_SPACE)
		require(main.game.stock.glycerin == stock-1, "Keyboard primary applies exactly one dose")
		await ready_ui()
		var soften: Button = named("WorkPrimary")
		require(soften != null and soften.text == main.tr("Yumuşat"), "Softening action shows a verb in the active language")
		require(named("WorkInstruction").text == main.tr("Süre temsili; beklemeden dokunabilirsin."), "Recipe timing is explained before softening")
		await capture(language + "-coffee-action")
		await press(main.help_button)
		require(main.help_overlay.visible and main.help_text.text.contains(main.tr("Tarifte ürün lekede 10 dakika kalır. Oyunda hemen ilerleyebilirsin.")), "Free help explains the recipe duration in the active language")
		await tap("WorkHelpClose")
		await press(soften)
		await ready_ui()
		require(main.game.stain_step == main.game.STAIN_PRODUCT_TWO, "Softening advances with a single input")
		main.queue_free()
		await process_frame
	await create_scene("tr")
	main.auto_demo = false
	main.game.announced_rules = {"product":0,"drying":0}
	main.game.set_order(["jeans"],[{"id":"mud","variant":"denim","piece":0}])
	main.game.phase = "formula"
	main.game.stain_step = main.game.STAIN_ACTION_ONE
	main.game.cleaned_variants.assign(["mud:denim"])
	main.care_motion.duration_scale = 4.0
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	await clear_teaching()
	var before: Dictionary = main.game.chapters.to_dictionary()
	var stock: Dictionary = main.game.stock.duplicate()
	await click("Kuruyunca fırçala")
	require(main.care_motion.busy and main.care_motion.overlay.action_id == "brush", "Actual mud input starts the brush-specific visual")
	await create_timer(0.55).timeout
	await capture("mud-bristle-contact")
	await ready_ui()
	require(main.game.stock == stock and main.game.chapters.to_dictionary() == before, "Brush animation does not spend stock or grant chapter progress")
	require(main.game.stain_step == main.game.STAIN_PRODUCT_TWO, "Brush advances only the intended recipe step")
	print("Storybook pilot UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
