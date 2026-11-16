extends "res://tools/test_final_chapter_chain_ui.gd"
# Requires the earned final checkpoint from test_final_chapter_chain_ui.gd.
func _run() -> void:
	output = "/tmp/ll-final-chapter-replay-ui"
	DirAccess.make_dir_recursive_absolute(output)
	var folder := "/tmp/ll-final-chapter-chain-ui"
	var path := ""
	var last_index := -1
	for file in DirAccess.get_files_at(folder):
		if not file.begins_with("delivery-") or not file.ends_with(".json"): continue
		var number := file.trim_prefix("delivery-").trim_suffix(".json")
		if number.is_valid_int() and int(number) > last_index:
			last_index = int(number)
			path = folder + "/" + file
	require(FileAccess.file_exists(path),"Run the full chapter-chain producer before the final replay test")
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	await create_scene("tr")
	require(Save.load_from_disk(main.game,path),"Load actually earned final receipt")
	accelerate_test_only()
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	await ready_ui()
	require(main.game.chapter_summary().finished,"All chapters are complete in the actual final checkpoint")
	var old_job: String = main.game.order_job_id
	var gold: int = main.game.coins
	var progress: Dictionary = main.game.chapters.to_dictionary()
	var stock: Dictionary = main.game.stock.duplicate()
	var next: Button = named("ChapterUnlockContinue")
	if next == null: next = named("DeliveryContinue")
	require(next != null,"Final receipt offers actual replay through Continue")
	var delayed: Callable = next.pressed.get_connections()[0].callable
	await press(next)
	await ready_ui()
	var new_job: String = main.game.order_job_id
	require(new_job != old_job and main.game.phase != "delivery","Final Continue creates a playable free-repeat basket")
	require(main.game.coins == gold and main.game.stock == stock,"Final Continue grants no duplicate payment or materials")
	require(main.game.chapters.to_dictionary() == progress and main.game.chapter_summary().finished,"Starting free-repeat keeps all chapter progress and rights")
	delayed.call()
	await ready_ui()
	require(main.game.order_job_id == new_job and main.game.coins == gold,"Late final Continue cannot replace or pay the replay basket")
	await restart_from_disk("free-repeat")
	require(main.game.order_job_id == new_job and main.game.chapter_summary().finished,"Free-repeat identity and completed chapters survive disk resume")
	await capture("free-repeat-after-all-chapters")
	print("Final chapter replay UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
