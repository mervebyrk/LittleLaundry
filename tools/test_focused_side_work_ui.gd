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
	var jobs := ["buttons"] if "--sewing-only" in OS.get_cmdline_user_args() else ["buttons", "ironing"]
	for configuration in configurations:
		var extent: Vector2i = configuration[0]
		var language: String = configuration[1]
		root.content_scale_size = extent
		root.size = extent
		for kind in jobs:
			await exercise_work(kind, language, extent, baseline)
	print("Focused side work UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func exercise_work(kind: String, language: String, extent: Vector2i, baseline: bool) -> void:
	var reduced := (extent.x == 320 and language == "en") or (extent.x == 568 and language == "tr")
	await setup_job(kind, reduced, baseline)
	main.settings.language = language
	main.Localization.set_language(language)
	main._open_recovery_job()
	await wait_ui()
	var prefix := "%d-%s-%s" % [extent.x, language, kind]
	if kind == "buttons" and not baseline:
		await exercise_sewing_zoom(prefix, reduced)
		await tap("SmallJobChoice_four_holes")
		await finish_motion()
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
		if kind == "buttons":
			await tap("SmallJobZoom")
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

func exercise_sewing_zoom(prefix: String, reduced: bool) -> void:
	var art = named("SmallJobArt")
	var zoom := named("SmallJobZoom") as Button
	var original: Rect2 = art.sewing_button_global_rect()
	var order: Dictionary = task_state("buttons")
	var gold: int = main.game.coins
	var target := named("SmallJobChoice_four_holes") as Button
	require(zoom != null and zoom.size.x >= 48.0 and zoom.get_global_rect().encloses(original), "The small visible button has a full touch target")
	require(target.disabled, "Selecting a new button waits for the close-up")
	await capture(prefix + "-overview")
	await fast_tap("SmallJobZoom")
	if not reduced:
		var deadline := Time.get_ticks_msec() + 800
		while art.sewing_zoom < 0.35 and Time.get_ticks_msec() < deadline:
			await process_frame
		var moving: Rect2 = art.sewing_button_global_rect()
		require(art.sewing_zoom < 1.0 and moving.size.x > original.size.x and target.disabled, "The pointer starts a continuous zoom while work controls wait")
		await capture(prefix + "-zoom-motion")
		await wait_ui(0.55)
	var final: Rect2 = art.sewing_button_global_rect()
	require(art.sewing_zoom == 1.0 and final.size.x >= original.size.x * 5.0 and not target.disabled, "The button reaches the existing close-up and reveals the choices")
	require(task_state("buttons").id == order.id and task_state("buttons").step == order.step and main.game.coins == gold, "Inspecting the button leaves the job and gold untouched")
	await capture(prefix + "-zoom-ready")
