extends SceneTree
# Human review entry point. Does not change the player's normal save/settings.
func _initialize() -> void:
	_launch.call_deferred()
func _launch() -> void:
	var folder := "/tmp/little-laundry-release-020-review"
	DirAccess.make_dir_recursive_absolute(folder)
	# Snapshot the prior review only on first launch; never write its live save.
	var prior := "/tmp/little-laundry-work-review/progress.json"
	if not FileAccess.file_exists(folder + "/progress.json") and FileAccess.file_exists(prior):
		var copied := DirAccess.copy_absolute(prior,folder + "/progress.json")
		if copied != OK: push_warning("Review snapshot copy failed: %s" % copied)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	root.title = "Little Laundry · v0.2.0 Release Adayı"
	var main = load("res://scenes/Main.tscn").instantiate()
	main.set_script(load("res://tools/release_review_harness.gd"))
	main.test_save_path = folder + "/progress.json"
	main.preview_mode = true
	main.preview_language = "tr"
	main.dev_tools_enabled = false
	root.add_child(main)
	root.title = "Little Laundry · v0.2.0 Release Adayı"
	print("Review ready; separate progress: "+main.test_save_path)
