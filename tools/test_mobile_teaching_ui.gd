extends "res://tools/test_gold_materials_ui.gd"
func _run() -> void:
	output = "/tmp/ll-mobile-teaching-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			main.settings.reduced_motion = language == "en"
			# Focused first-meeting presentation fixture; no claim of earned progress.
			main.game.phase = "formula"
			main.game.announced_rules = {"product":0}
			main.active_view = "game"
			main._queue_render()
			await wait_ui()
			var before: Dictionary = Save.to_dictionary(main.game)
			main._open_demo(main.game.current_stain(),true)
			await wait_ui()
			require(main.demo_intro.text.length() < 30 and not main.demo_step_why.visible,"First meeting uses a short cue instead of stacked explanations")
			require(Rect2(Vector2.ZERO,Vector2(extent)).grow(1).encloses(main.demo_primary.get_global_rect()),"First meeting action remains visible")
			await capture("first-%s-%s" % [extent.x,language])
			await press(main.demo_primary)
			require(not main.demo_overlay.visible,"Native tap closes first meeting")
			main._open_demo(main.game.current_stain(),false)
			await wait_ui()
			require(main.demo_step_why.visible and not main.demo_intro.text.is_empty(),"Voluntary replay retains full explanations")
			await press(main.demo_primary)
			require(Save.to_dictionary(main.game) == before,"Reading and closing both films never spends or advances")
			main.queue_free()
			await process_frame
	print("Mobile teaching UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
