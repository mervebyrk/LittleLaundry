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
func _run() -> void:
	output = "/tmp/ll-recovery-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.size = Vector2i(390, 760)
	for language in ["tr", "en"]:
		await create_scene(language)
		main.game.coins = 0
		main.game.hearts = 0
		main.game.next_life_at = int(Time.get_unix_time_from_system()) + 7200
		main.game.phase = "formula"
		main.game.announced_rules = {"product": 0}
		for id in main.game.PRODUCTS: main.game.stock[id] = 0
		var job_id: String = main.game.order_job_id
		var chapters: Dictionary = main.game.chapter_summary()
		main._queue_render()
		await wait_ui()
		await tap("RecoveryEntry")
		await tap("RecoveryStart")
		var recovery_id: String = main.game.recovery_job().id
		var target: int = main.game.recovery_pattern()
		await tap("RecoveryChoice_" + str((target + 1) % 3))
		require(main.game.coins == 0 and main.game.recovery_job().step == 0, "Wrong pair costs nothing")
		await tap("RecoveryChoice_" + str(target))
		if language == "tr":
			var path := output + "/partial.json"
			require(Save.save_to_disk(main.game, path), "Atomic disk save at pair one")
			main.queue_free()
			await process_frame
			await create_scene(language)
			require(Save.load_from_disk(main.game, path), "Reload unfinished job")
			main._queue_render()
			await wait_ui()
			await tap("RecoveryEntry")
			require(main.game.recovery_job().id == recovery_id and main.game.recovery_job().step == 1, "Same job and step after disk restart")
		for step in range(1, 3): await tap("RecoveryChoice_" + str(main.game.recovery_pattern()))
		require(main.game.coins == 5 and main.game.hearts == 0, "Three real matches earn five gold at zero lives")
		await capture(language + "-earned")
		if language == "tr":
			for job in range(9):
				await tap("RecoveryStart")
				for step in range(3): await tap("RecoveryChoice_" + str(main.game.recovery_pattern()))
			require(main.game.coins == 50, "Ten real jobs earn full initial materials cost")
		await tap("RecoveryBack")
		require(main.game.order_job_id == job_id and main.game.chapter_summary() == chapters, "Recovery preserves main order and objectives")
		await tap("HomeStart")
		require(main.active_view == "game" and main.game.phase == "formula", "Return to original main care stage")
		await tap("RecoveryEntry")
		await tap("RecoveryBack")
		require(main.game.order_job_id == job_id, "Restock recovery entry preserves main order")
		if language == "tr":
			await click("Gliserin al")
			require(main.game.coins == 20 and main.game.stock.glycerin == 4, "Recovery gold buys real package through UI")
			await capture("tr-material-purchased")
		main.queue_free()
		await process_frame
	print("Recovery pointer UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
