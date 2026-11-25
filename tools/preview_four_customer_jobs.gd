extends SceneTree
func _initialize() -> void:
	_launch.call_deferred()
func _launch() -> void:
	var requested := "packing" if "--packing-first" in OS.get_cmdline_user_args() else ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--job=") and argument.substr(6) in ["socks","packing","buttons","ironing"]:requested=argument.substr(6)
	var folder := "/tmp/little-laundry-four-jobs-review" if requested in ["","packing"] else "/tmp/little-laundry-"+requested+"-review"
	DirAccess.make_dir_recursive_absolute(folder)
	var path := folder+"/progress.json"
	var first := not FileAccess.file_exists(path)
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size=Vector2i(390,844)
	root.size=Vector2i(390,844)
	var main=load("res://scenes/Main.tscn").instantiate()
	main.set_script(load("res://tools/four_customer_jobs_review_harness.gd"))
	main.test_save_path=path
	main.preview_mode=true
	main.preview_language="tr"
	main.dev_tools_enabled=false
	root.add_child(main)
	if first:
		# QA-only chapter access. These objectives were not earned by playing.
		for chapter in range(3):
			for goal in main.game.chapters.CHAPTERS[chapter].objectives:
				main.game.chapters.debug_complete_objective(str(goal.id))
		main.next_test_wash()
	elif "--next-wash" in OS.get_cmdline_user_args():main.next_test_wash()
	if not requested.is_empty():
		# Review fixture: use the real decline/next lifecycle; never replace an
		# accepted or paused task merely to show a different screen.
		main.game.ensure_customer_offer()
		for turn in range(4):
			var offer: Dictionary=main.game.customer_offer()
			if offer.is_empty() or offer.status in ["accepted","paused"]:break
			if offer.kind==requested and offer.status=="offered":break
			if offer.status=="offered":main.game.decline_customer_offer(offer.id)
			main.game.next_customer_offer(offer.id)
	main.active_view="game"
	main._queue_render()
	root.title="Little Laundry - #14 Dort kucuk is (test sepeti; F8 bitir, F9 yeni yikama)"
	await create_timer(0.8).timeout
	main._open_recovery_job()
	print("Four job review ready; isolated QA fixture save: "+path)
