extends "res://tools/test_gold_materials_ui.gd"

func on_screen(control: Control) -> bool:
	return control != null and Rect2(Vector2.ZERO,main.get_viewport_rect().size).encloses(control.get_global_rect())

func assert_home() -> void:
	var actions: Array[Control] = [named("HomeStart"),named("HomeChapterCTA"),named("HomeMaterials")]
	for action in actions:
		require(on_screen(action),"Home action fully visible: " + str(action.name if action else "missing"))
		if action:
			require(action.size.y >= 44,"Home action has touch height")
	for a in range(actions.size()):
		for b in range(a+1,actions.size()):
			require(not actions[a].get_global_rect().intersects(actions[b].get_global_rect()),"Home actions do not overlap")
	require(on_screen(named("HomeTitleCard")),"Brand belongs inside room viewport")
	require(not main.dev_button.visible,"No developer tab over home")
	require(named("LegacyPlayMode") == null,"Migration controls do not clutter home")
	var scroll: ScrollContainer = main.content.get_parent()
	require(scroll.get_v_scroll_bar().max_value <= scroll.size.y + 1,"Home room has no vertical overflow")
	require(not main.task_dock.get_global_rect().intersects(main.nav_row.get_global_rect()),"Home panel clears bottom navigation")
	for key in ["home","workshop","atlas"]:
		require(on_screen(main.nav_buttons[key]),"Navigation visible: " + key)
		require(main.nav_buttons[key].size.x >= 48 and main.nav_buttons[key].size.y >= 48, "Navigation retains a 48 px touch target: " + key)
		require(not main.nav_buttons[key].get_global_rect().intersects(main.task_dock.get_global_rect()),"Navigation clears actions")

func _run() -> void:
	output = "/tmp/ll-home17-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,740),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			main.dev_tools_enabled = true
			main.game.migration_info = {"legacy_access":true}
			main.game.phase = "formula"
			main.game.coins = 1897
			main._queue_render()
			await wait_ui()
			assert_home()
			await capture("%dx%d-%s-home" % [extent.x,extent.y,language])
			var job: String = main.game.order_job_id
			var wallet: int = main.game.coins
			await tap("HomeMaterials")
			require(main.modal_overlay.visible,"Materials opens actual plan")
			await tap("MaterialPlanClose")
			await tap("HomeChapterCTA")
			require(main.active_view == "chapters","Chapter shortcut opens chapter map")
			await press(main.back_button)
			require(main.active_view == "home","Back returns to home")
			await press(main.settings_button)
			require(main.active_view == "settings" and named("LegacyPlayMode") != null,"Legacy mode remains accessible in Settings")
			var old_mode: bool = main.game.legacy_free_play
			await tap("LegacyPlayMode")
			require(main.game.legacy_free_play != old_mode and main.game.order_job_id == job,"Legacy switch preserves current basket")
			await press(main.back_button)
			await tap("HomeStart")
			require(main.active_view == "game" and main.game.order_job_id == job and main.game.coins == wallet,"Continue resumes same order without spending")
			main.queue_free()
			await process_frame
	# Also test the user's shorter portrait window.
	root.content_scale_size = Vector2i(390,740)
	root.size = Vector2i(390,740)
	await create_scene("tr")
	assert_home()
	await capture("390x740-launch-home")
	main.queue_free()
	await process_frame
	print("Home layout UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
