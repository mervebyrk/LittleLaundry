extends SceneTree
func _initialize() -> void:
	_launch.call_deferred()
func _launch() -> void:
	var folder := "/tmp/little-laundry-paid-stock-review"
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder+"/progress.json"
	var first := not FileAccess.file_exists(path)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	var main = load("res://scenes/Main.tscn").instantiate()
	main.set_script(load("res://tools/paid_care_review_harness.gd"))
	main.test_save_path = path
	main.preview_mode = true
	main.preview_language = "tr"
	main.dev_tools_enabled = false
	root.add_child(main)
	if first:
		# Explicit known-coffee, zero-resource QA fixture; not earned progression.
		main.game.completed_orders = 2
		main.game.cleaned_variants.assign(["coffee:dried"])
		main.game.coins = 0
		main.game.hearts = 0
		main.game.next_life_at = int(Time.get_unix_time_from_system())+7200
		for id in main.game.stock: main.game.stock[id] = 0
		main.next_test_wash()
	elif "--next-wash" in OS.get_cmdline_user_args(): main.next_test_wash()
	main.active_view = "game"
	main._queue_render()
	root.title = "Little Laundry - #8 Malzeme kurtarma (test sepeti; F8 bitir, F9 yeni yıkama)"
	await create_timer(0.8).timeout
	main._open_paid_care()
	print("Paid stock recovery review ready; isolated fixture save: "+path)
