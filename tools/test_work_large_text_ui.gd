extends "res://tools/test_mobile_header_ui.gd"
func _run() -> void:
	output = "/tmp/ll-work-large-text-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			main.runtime_timer.stop()
			main.auto_demo = false
			# Teaching/notice overlays have separate tests; expose the work layout here.
			main.game.announced_rules = {"product":0,"drying":0}
			main.game.coins = 99999
			main.settings.reduced_motion = language == "en"
			main.active_view = "game"
			for phase in main.PHASE_ORDER:
				# Phase fixtures inspect layout; they do not claim earned delivery.
				main.game.phase = phase
				main._queue_render()
				await wait_ui(0.15)
				await enlarge()
				header_fits(phase)
				var area := Rect2(Vector2.ZERO,Vector2(extent)).grow(1)
				require(area.encloses(main.task_dock.get_global_rect()),"Action dock fits large-text work phase: "+phase)
				for child in main.journey_row.get_children():
					if main.journey_row.visible: require(area.encloses(child.get_global_rect()),"Stage indicator fits: "+phase)
				for node in nodes(main.task_actions):
					if node is Button and node.is_visible_in_tree():
						require(area.encloses(node.get_global_rect()),"Work action stays on screen: "+str(node.name))
						if node.get_script() == main.BasketTarget:
							require(not node.accessibility_name.is_empty(),"Short basket label retains full accessible group")
							require(node.size.x >= node.get_theme_font("font").get_string_size(node.text,HORIZONTAL_ALIGNMENT_LEFT,-1,node.get_theme_font_size("font_size")).x,"Basket label fits as a whole word")
				if extent.x == 320 or extent.x == 844: await capture("%d-%s-%s" % [extent.x,language,phase])
			main.queue_free()
			await process_frame
	print("Work large text UI: %d checks, %d failures, %d views" % [checks,failures,inspected])
	quit(1 if failures else 0)
