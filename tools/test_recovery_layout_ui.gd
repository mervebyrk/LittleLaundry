extends "res://tools/test_recovery_ui.gd"
func in_screen(control: Control) -> bool:
	return control != null and Rect2(Vector2.ZERO, main.get_viewport_rect().size).encloses(control.get_global_rect())
func _run() -> void:
	output = "/tmp/ll-recovery-layout"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568), Vector2i(390,844), Vector2i(844,390), Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr", "en"]:
			await create_scene(language)
			main.game.hearts = 0
			main.game.coins = 0
			main._queue_render()
			await wait_ui()
			require(main.get_viewport_rect().size == Vector2(extent), "Exact logical viewport")
			require(in_screen(named("RecoveryEntry")), "Recovery entry fits home: %s %s" % [extent, language])
			require(in_screen(named("HomeStart")) and in_screen(named("HomeChapterCTA")), "Play and chapters remain visible")
			await tap("RecoveryEntry")
			await tap("RecoveryStart")
			for index in range(3): require(in_screen(named("RecoveryChoice_" + str(index))), "Sock target inside screen")
			await tap("RecoveryChoice_" + str(main.game.recovery_pattern()))
			require(main.game.recovery_job().step == 1, "Pointer matches a real pair")
			await capture("%s-%s-active" % [extent.x, language])
			await tap("RecoveryBack")
			require(not main.modal_overlay.visible and main.game.recovery_job().step == 1, "Close preserves progress")
			await tap("RecoveryEntry")
			require(main.game.recovery_job().step == 1, "Reopen retains same pair count")
			main.queue_free()
			await process_frame
	print("Recovery layout UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
