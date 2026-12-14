extends "res://tools/test_release_chain_ui.gd"

const DIRECTIONS := {"left": Vector2.LEFT, "right": Vector2.RIGHT, "up": Vector2.UP, "down": Vector2.DOWN}

func cloth_grip(direction: Vector2) -> Vector2:
	var cloth: Control = main.current_art
	var split: Dictionary = cloth._split(cloth.pieces_after(cloth.completed_folds), cloth.sequence[cloth.completed_folds], cloth.completed_folds)
	var normalized: Vector2 = cloth._swipe_origin(split, direction)
	require(normalized != Vector2.INF and cloth._cloth_covers(split.moving, normalized),
		"Visible grip sits on fabric that moves in this fold")
	var image: Rect2 = cloth.fit_rect(cloth.texture.get_size(), cloth.get_global_rect())
	return image.position + image.size * normalized

func mouse_swipe(origin: Vector2, delta: Vector2) -> void:
	pointer(origin, true)
	await process_frame
	pointer(origin + delta, false)

func push_touch(at: Vector2, pressed: bool, canceled := false) -> void:
	var event := InputEventScreenTouch.new()
	event.index = 3
	event.position = at
	event.pressed = pressed
	event.canceled = canceled
	root.push_input(event, true)

func restore_fold(path: String, language: String) -> void:
	await create_scene(language)
	main.settings.reduced_motion = language == "en"
	require(Save.load_from_disk(main.game, path), "Restore the earned and partly folded shirt")
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	await ready_ui()

func _run() -> void:
	output = "/tmp/ll-focused-shirt-fold-ui"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for language in ["tr", "en"]:
		var extent := Vector2i(320, 568) if language == "tr" else Vector2i(390, 760)
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		main.settings.reduced_motion = language == "en"
		require(Save.load_from_disk(main.game, "/tmp/ll-ui26-fixtures/before-payment.json"), "Load earned folding fixture")
		main._queue_render()
		await wait_ui()
		await tap("HomeStart")
		await ready_ui()
		var expected_job: String = main.game.order_job_id
		var starting_gold: int = main.game.coins
		require(main.game.phase == "fold" and main.current_art.garment_id == "white_shirt", "White shirt opens in the focused layout")
		require(not main.journey_row.visible and named("WorkObjective") == null and named("WorkInstruction") == null, "Repeated stage and instruction stay out of the folding scene")
		require(main.chapter_button.is_visible_in_tree(), "Chapter access stays available")
		var viewport := main.content.get_parent() as ScrollContainer
		require(viewport.get_v_scroll_bar().max_value - viewport.get_v_scroll_bar().page <= 1.0, "Folding scene fits without scrolling")
		var initial_button := named("WorkPrimary") as Button
		require(Rect2(Vector2.ZERO, Vector2(extent)).encloses(initial_button.get_global_rect()), "The alternative fold action remains on screen")
		var label_width := initial_button.get_theme_font("font").get_string_size(initial_button.text, HORIZONTAL_ALIGNMENT_LEFT, -1, initial_button.get_theme_font_size("font_size")).x
		require(initial_button.size.x >= label_width and initial_button.size.y < 72.0, "The compact alternative fits the whole label on one line")
		await press(main.help_button)
		require(main.help_overlay.visible and main.help_text.text.contains(main._work_objective_text()), "Free help retains the order goal")
		await tap("WorkHelpClose")
		await capture(language + "-fold-1")
		var origin := cloth_grip(Vector2.LEFT)
		await mouse_swipe(origin, Vector2(-15, 0))
		await ready_ui()
		require(main.game.fold_step == 0, "A short drag never completes a fold")
		push_touch(origin, true)
		await process_frame
		push_touch(origin + Vector2(-62, 0), false, true)
		await ready_ui()
		require(main.game.fold_step == 0 and main.game.order_quality == 100, "A cancelled touch leaves the shirt unchanged")
		await mouse_swipe(origin, Vector2(-62, 0))
		if language == "tr":
			await create_timer(0.24).timeout
			require(main.care_motion.busy and main.current_art.progress > 0.0, "A real swipe lifts the cloth")
			await capture("tr-sleeve-lifting")
		await ready_ui()
		require(main.game.fold_step == 1 and main.current_art.completed_folds == 1, "One left swipe keeps the landed sleeve")
		var resume := output.path_join(language + "-fold-resume.json")
		require(Save.save_to_disk(main.game, resume), "Save the first completed fold")
		main.queue_free()
		await process_frame
		await restore_fold(resume, language)
		require(main.game.order_job_id == expected_job and main.game.fold_step == 1 and main.current_art.completed_folds == 1,
			"Restart restores the same order and first fold")
		await capture(language + "-fold-2")
		origin = cloth_grip(Vector2.RIGHT)
		await mouse_swipe(origin, Vector2(62, 0))
		await ready_ui()
		require(main.game.fold_step == 2 and main.current_art.completed_folds == 2, "A right swipe preserves the previous folds")
		await capture(language + "-fold-3")
		if language == "tr":
			origin = cloth_grip(Vector2.UP)
			push_touch(origin, true)
			await process_frame
			push_touch(origin + Vector2(0, -62), false)
			push_touch(origin, true)
			push_touch(origin + Vector2(0, -62), false)
		else:
			var alternative := named("WorkPrimary") as Button
			var font_size := alternative.get_theme_font_size("font_size")
			alternative.add_theme_font_size_override("font_size", ceili(font_size * 1.35))
			await wait_ui()
			require(alternative.get_global_rect().size.y >= 48 and Rect2(Vector2.ZERO, Vector2(extent)).encloses(alternative.get_global_rect()),
				"The reduced-motion button fits with larger text")
			alternative.grab_focus()
			require(alternative.has_focus(), "The alternative has keyboard focus")
			for pressed in [true, false]:
				var key := InputEventKey.new()
				key.keycode = KEY_ENTER
				key.pressed = pressed
				root.push_input(key, true)
				await process_frame
		await ready_ui()
		require(main.game.phase == "delivery" and main.game.order_job_id == expected_job, "The final fold enters the receipt for the same order")
		require(main.game.coins == starting_gold + 30 and main.game.completed_orders == 1, "Final fold pays exactly once")
		main.queue_free()
		await process_frame
	for garment_id in ["silk_blouse", "tshirt", "wool_sweater", "jeans"]:
		await create_scene("tr")
		main.game.set_order([garment_id], [{"id": "coffee", "variant": "dried", "piece": 0}])
		main.game.phase = "fold"
		main._queue_render()
		await ready_ui()
		await tap("HomeStart")
		await ready_ui()
		require(main.current_art.garment_id == garment_id, "Fold layout uses the current garment")
		for step in range(3):
			var cloth = main.current_art
			require(cloth.completed_folds == step and not cloth.pieces_after(step + 1).is_empty(), "Fold keeps the previous fabric layers")
			cloth_grip(DIRECTIONS[cloth.sequence[step]])
			if step == 1:
				await capture(garment_id + "-second-fold")
			await tap("WorkPrimary")
			await ready_ui()
		require(main.game.phase == "delivery" and main.game.completed_orders == 1, "All three folds reach delivery once for " + garment_id)
		main.queue_free()
		await process_frame
	print("Focused shirt fold UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
