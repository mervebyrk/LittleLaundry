extends "res://tools/test_chapter_ui_playthrough.gd"
var failures := 0
func require(value: bool, message: String) -> void:
	checks += 1
	if not value:
		failures += 1
		push_error(message)
	else: print("PASS: ", message)
func named(name: String) -> Control:
	for node in nodes(main):
		if node is Control and node.name == name and node.is_visible_in_tree(): return node
	return null
func tap(name: String) -> void:
	# Resolve the control after native focus has settled; foregrounding can
	# rebuild the view and correctly invalidate an earlier button generation.
	root.move_to_foreground()
	await wait_ui(0.2)
	var node := named(name)
	require(node != null, "Visible pointer target: " + name)
	if node != null: await press(node)
func create_scene(language: String) -> void:
	main = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.preview_language = language
	main.dev_tools_enabled = false
	root.add_child(main)
	await wait_ui()
	main.monetization.rewarded_ads_available = false
	main.monetization.store_available = false
func start_wash_fixture(language: String) -> void:
	# Explicit pre-sorted basket fixture. Starting the washer uses real UI inputs.
	main.game.phase = "wash"
	main.game.dev_wash_seconds = 120
	main._queue_render()
	await wait_ui()
	require(named("RecoveryEntry") == null, "No home sock shortcut")
	await tap("HomeStart")
	require(named("RecoveryEntry") == null, "No offer before washer starts")
	await click("Beyazlar" if language == "tr" else "Whites")
	await click("Normal")
	require(main.game.recovery_available(), "Actual program starts running machine")
func _run() -> void:
	output = "/tmp/ll-sock-wait-ui"
	DirAccess.make_dir_recursive_absolute(output)
	var viewport := Vector2i(390, 760)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = viewport
	root.size = viewport
	for language in ["tr", "en"]:
		await create_scene(language)
		var job_id: String = main.game.order_job_id
		var chapter: Dictionary = main.game.chapter_summary()
		await start_wash_fixture(language)
		await tap("RecoveryEntry")
		await tap("RecoveryStart")
		var id: String = main.game.recovery_job().id
		var options: Array[String] = main.game.recovery_sock_options()
		var correct: String = main.game.recovery_sock_id()
		var wrong := options[0] if options[0] != correct else options[1]
		await tap("RecoveryChoice_" + wrong)
		require(main.game.recovery_job().step == 0, "Incorrect visual identity does not advance")
		await tap("RecoveryChoice_" + correct)
		await capture(language + "-varied-socks")
		var path: String = output + "/" + language + "-pending.json"
		require(Save.save_to_disk(main.game,path), "Save mid-wash sock task")
		main.queue_free()
		await process_frame
		await create_scene(language)
		require(Save.load_from_disk(main.game,path), "Load pending sock task")
		main._queue_render()
		await wait_ui()
		require(named("RecoveryEntry") == null, "Pending task still has no home shortcut")
		await tap("HomeStart")
		await tap("RecoveryEntry")
		require(main.game.recovery_job().id == id and main.game.recovery_job().step == 1, "Same task resumes on waiting screen")
		for step in range(1,3): await tap("RecoveryChoice_" + main.game.recovery_sock_id())
		require(main.game.coins == 17, "Final match awards five gold exactly once")
		await tap("RecoveryNext")
		await tap("RecoveryStart")
		await tap("RecoveryChoice_" + main.game.recovery_sock_id())
		var pending: Dictionary = main.game.recovery_job()
		# Time-boundary fixture: shorten only the machine clock and wait for real tick.
		for machine in main.game.wash_queue.jobs: machine.finishes_at = int(Time.get_unix_time_from_system()) + 1
		await wait_ui(2.5)
		require(main.game.phase == "dry", "Real timer tick advances main work to drying")
		require(main.game.recovery_job() == pending and main.game.coins == 17, "Machine completion preserves unfinished work and gold")
		require(named("RecoveryStart") == null, "No new task after washer finishes")
		for sock in main.game.recovery_sock_options(): require(named("RecoveryChoice_" + sock) == null, "Finished washer pauses choice controls")
		await capture(language + "-wash-finished")
		await tap("RecoveryBack")
		require(main.active_view == "game" and main.game.phase == "dry" and not main.modal_overlay.visible, "Back returns to main drying stage")
		require(named("RecoveryEntry") == null and main.game.order_job_id == job_id and main.game.chapter_summary() == chapter, "No dry-stage offer or main objective mutation")
		main.queue_free()
		await process_frame
	print("Wash-only sock UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
