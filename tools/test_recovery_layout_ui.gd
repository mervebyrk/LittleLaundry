extends "res://tools/test_recovery_ui.gd"
func in_screen(control: Control) -> bool:
	return control != null and Rect2(Vector2.ZERO, main.get_viewport_rect().size).encloses(control.get_global_rect())
func _run() -> void:
	output = "/tmp/ll-sock-wait-layout"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,844),Vector2i(568,320),Vector2i(844,390),Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			require(main.get_viewport_rect().size == Vector2(extent), "Exact logical viewport")
			require(named("RecoveryEntry") == null and in_screen(named("HomeChapterCTA")), "Home has chapters, no sock shortcut")
			# Running-wash fixture covers geometry; real start is in test_recovery_ui.
			main.game.phase = "wash"
			main.game.wash_index = 1
			main.game.wash_queue.start_job(main.game.completed_orders,"white","normal",int(Time.get_unix_time_from_system()),300)
			main.active_view = "game"
			main._queue_render()
			await wait_ui()
			await tap("RecoveryEntry")
			await tap("RecoveryStart")
			var scrollbar: VScrollBar = main.modal_scroll.get_v_scroll_bar()
			require(scrollbar.max_value - scrollbar.page <= 1.0, "Sock matching fits without scrolling")
			require(in_screen(named("RecoveryBack")), "Back stays visible during the small job")
			for sock in main.game.recovery_sock_options(): require(in_screen(named("RecoveryChoice_" + sock)), "Sock choice inside viewport")
			await tap("RecoveryChoice_" + main.game.recovery_sock_id())
			require(main.game.recovery_job().step == 1, "Pointer matches patterned sock")
			await capture("%s-%s-active" % [extent.x,language])
			await tap("RecoveryBack")
			await tap("RecoveryEntry")
			require(main.game.recovery_job().step == 1, "Reopen preserves task")
			main.queue_free()
			await process_frame
	print("Wash-only sock layout: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
