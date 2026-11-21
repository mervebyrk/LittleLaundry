extends SceneTree
func _initialize() -> void:
	_launch.call_deferred()
func _launch() -> void:
	var folder := "/tmp/little-laundry-customer-offers-review"
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder+"/progress.json"
	var first := not FileAccess.file_exists(path)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	var main = load("res://scenes/Main.tscn").instantiate()
	main.set_script(load("res://tools/customer_offer_review_harness.gd"))
	main.test_save_path = path
	main.preview_mode = true
	main.preview_language = "tr"
	main.dev_tools_enabled = false
	root.add_child(main)
	main.game.dev_wash_seconds = 300
	if first or "--next-wash" in OS.get_cmdline_user_args():
		# Explicit pre-sorted test basket, not earned primary-order progress.
		# No money/stock/quality/goal is granted. Existing customer work is preserved.
		main.game.phase = "wash"
		main.game.wash_index = 0
		main.game.selected_wash_group = ""
		main.game.wash_queue.jobs.clear()
		main.game.save_requested.emit()
	main.active_view = "game"
	main._queue_render()
	root.title = "Little Laundry - #8 Teklif Testi (test sepeti, F8: makine biter)"
	print("Customer offer review ready; isolated fixture save: "+path)
