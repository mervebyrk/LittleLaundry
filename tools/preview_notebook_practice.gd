extends SceneTree
func _initialize() -> void:
	_launch.call_deferred()
func _launch() -> void:
	var folder := "/tmp/little-laundry-notebook-practice-review"
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	var main = load("res://scenes/Main.tscn").instantiate()
	main.set_script(load("res://tools/release_review_harness.gd"))
	main.test_save_path = folder+"/progress.json"
	main.preview_mode = true
	main.preview_language = "tr"
	main.dev_tools_enabled = false
	root.add_child(main)
	main._set_active_view("atlas")
	main._select_book_stain("coffee:dried")
	root.title = "Little Laundry - #8 Ücretsiz Defter Pratiği"
	await create_timer(0.8).timeout
	main._start_notebook_practice("coffee:dried")
	print("Notebook practice review ready; isolated save: "+main.test_save_path)
