extends SceneTree
func _initialize() -> void:
	_launch.call_deferred()
func _launch() -> void:
	var folder := "/tmp/little-laundry-life-pattern-review" if "--pattern-review" in OS.get_cmdline_user_args() else "/tmp/little-laundry-life-review"
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder+"/progress.json"
	var first := not FileAccess.file_exists(path)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	var main = load("res://scenes/Main.tscn").instantiate()
	main.set_script(load("res://tools/life_review_harness.gd"))
	main.test_save_path = path
	main.preview_mode = true
	main.preview_language = "tr"
	main.dev_tools_enabled = false
	root.add_child(main)
	if first:
		if not main.SaveData.load_from_disk(main.game,"/tmp/ll-ui26-fixtures/zero-life.json"):
			push_error("Run tools/build_result_ui_fixtures.gd first")
			quit(1)
			return
		# Explicit QA delivered basket; its new chapter was already viewed.
		main.game.acknowledge_chapter_notice()
		main.game.next_life_at = int(Time.get_unix_time_from_system())+1800
		main.game.refresh_time()
		main._save_progress()
	main.active_view = "home"
	main._queue_render()
	root.title = "Little Laundry - #60 Can (30 dk; F8 bir cani test et)"
	print("Life review ready; isolated save: "+path)
