extends SceneTree
func _initialize() -> void:
	_launch.call_deferred()
func _launch() -> void:
	var folder := "/tmp/little-laundry-legacy-variant-review"
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder+"/progress.json"
	var first := not FileAccess.file_exists(path)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	var main = load("res://scenes/Main.tscn").instantiate()
	main.set_script(load("res://tools/release_review_harness.gd"))
	main.test_save_path = path
	main.preview_mode = true
	main.preview_language = "tr"
	main.dev_tools_enabled = false
	root.add_child(main)
	if first:
		# Accepted historical single-product fixture. No earned delivery/chapter.
		main.game.completed_orders = 2
		for id in main.game.stock: main.game.stock[id] = 4
		main.game.phase = "wash"
		main.game.wash_index = main.game.active_wash_order().size()
		main.game.wash_queue.jobs.clear()
		main.game.wash_queue.start_job(2,"white","normal",int(Time.get_unix_time_from_system()),600)
		var data: Dictionary = main.SaveData.to_dictionary(main.game)
		data.side_task_recipe_id = "coffee:fresh"
		data.side_task_stain_index = 0
		data.side_task_step = 0
		data.side_task_action_count = 0
		if not main.SaveData.apply_dictionary(main.game,data):
			push_error("Cannot load legacy review fixture")
			quit(1)
			return
		main.game.save_requested.emit()
	main.active_view = "game"
	main.side_care_open = not main.game.current_side_stain().is_empty()
	main._queue_render()
	root.title = "Little Laundry - Eski kayıt testi: taze kahve (tarihî 12 altın)"
	print("Legacy variant review ready; isolated historic fixture save: "+path)
