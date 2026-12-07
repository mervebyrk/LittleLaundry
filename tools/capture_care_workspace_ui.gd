extends "res://tools/test_gold_materials_ui.gd"
# Explicit identical layout fixtures, not earned progression or manual play.
func _run() -> void:
	output = OS.get_cmdline_user_args()[0] if not OS.get_cmdline_user_args().is_empty() else "/tmp/ll-care-comparison"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,760)]:
		root.content_scale_size = extent
		root.size = extent
		await create_scene("tr")
		main.runtime_timer.stop()
		main.auto_demo = false
		main.game.announced_rules = {"product":0,"drying":0}
		main.active_view = "game"
		main.game.phase = "formula"
		for step in [0,1]:
			main.game.stain_step = step
			main._queue_render()
			await wait_ui()
			await capture("%d-step-%d" % [extent.x,step])
		main.queue_free()
		await process_frame
	print("Comparison fixtures: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
