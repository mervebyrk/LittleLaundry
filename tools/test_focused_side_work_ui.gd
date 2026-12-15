extends "res://tools/test_side_job_gestures_ui.gd"

func _run() -> void:
	var baseline := "--baseline" in OS.get_cmdline_user_args()
	output = "/tmp/ll-v034-issue147/after"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var configurations := [[Vector2i(320, 568), "tr"], [Vector2i(568, 320), "en"]]
	if not baseline:
		configurations.append_array([[Vector2i(320, 568), "en"], [Vector2i(568, 320), "tr"]])
	for configuration in configurations:
		var extent: Vector2i = configuration[0]
		var language: String = configuration[1]
		root.content_scale_size = extent
		root.size = extent
		for kind in ["buttons", "ironing"]:
			await exercise_work(kind, language, extent, baseline)
	print("Focused side work UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func exercise_work(kind: String, language: String, extent: Vector2i, baseline: bool) -> void:
	var reduced := (extent.x == 320 and language == "en") or (extent.x == 568 and language == "tr")
	await setup_job(kind, reduced)
	main.settings.language = language
	main.Localization.set_language(language)
	main._open_recovery_job()
	await wait_ui()
	var prefix := "%d-%s-%s" % [extent.x, language, kind]
	var work: Dictionary = task_state(kind)
	var wallet: int = main.game.coins
	if not baseline:
		var surface := named("SmallJobSurface")
		var back := named("RecoveryBack")
		var tray := named("FocusedWorkTray")
		require(named("FocusedSideWorktop") != null, "Active work uses a full scene")
		var wide := extent.x > extent.y
		require(surface != null and surface.size.x >= extent.x * (0.54 if wide else 0.80) and surface.size.y >= extent.y * 0.55, "Garment gets the largest part of the workspace")
		require(Rect2(Vector2.ZERO, Vector2(extent)).encloses(back.get_global_rect()), "Return control is in the first view")
		require(tray != null and not tray.get_global_rect().intersects(surface.get_global_rect()), "Action tray leaves the garment unobstructed")
	await capture(prefix + "-ready")
	var initial_choice := current_choice(kind)
	var target := named(control_name(kind, initial_choice))
	await fast_tap(target.name)
	require(task_state(kind).step == int(work.step) + 1, "Pointer commits exactly one contact")
	if not reduced:
		var motion: Node = main.modal_stack.find_child("SmallJobMotion", true, false)
		require(motion != null, "Contact starts the existing animation")
		if motion != null:
			var tweens := get_processed_tweens()
			for tween in tweens:
				tween.pause()
			var art = named("SmallJobArt")
			art.work_progress = 0.46
			await capture(prefix + "-contact")
			for tween in tweens:
				tween.play()
	await finish_motion()
	if not baseline:
		await tap("RecoveryBack")
		require(not main.modal_overlay.visible, "Return hides the work scene")
		var path := output.path_join(prefix + "-partial.json")
		require(Save.save_to_disk(main.game, path), "Partial job saves")
		main.queue_free()
		await process_frame
		await create_scene(language)
		main.settings.reduced_motion = reduced
		require(Save.load_from_disk(main.game, path), "Partial job reloads")
		main._queue_render()
		await wait_ui()
		await tap("HomeStart")
		await tap("RecoveryEntry")
		require(task_state(kind).id == work.id and task_state(kind).step == int(work.step) + 1 and main.game.coins == wallet, "Return and reload retain the exact work and wallet")
	var total: int = main.game.SmallJob.total(kind)
	for step in range(int(work.step) + 1, total):
		var choice := current_choice(kind)
		var choice_node := named(control_name(kind, choice))
		if not baseline and step == int(work.step) + 1:
			var start := choice_node.get_global_rect().get_center()
			var direction := Vector2.DOWN if kind == "buttons" else Vector2.RIGHT
			await gesture(start, start + direction * 38.0)
		elif not baseline and step == total - 1:
			await tap("SmallJobApply")
		else:
			await tap(choice_node.name)
		require(task_state(kind).step == step + 1, "Each contact advances one step")
		await finish_motion()
	require(task_state(kind).status == "completed" and main.game.coins == wallet + 5, "Completed work pays five gold once")
	await capture(prefix + "-result")
	main.queue_free()
	await process_frame
