extends "res://tools/test_gold_materials_ui.gd"
const Flow = preload("res://scripts/work_flow_ui.gd")
func _run() -> void:
	output = "/tmp/ll-work-stages-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568), Vector2i(390,844), Vector2i(844,390), Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr", "en"]:
			await create_scene(language)
			await tap("HomeStart")
			for phase in main.PHASE_ORDER:
				main.game.phase = phase
				main._queue_render()
				await wait_ui()
				require(Flow.stage(phase) == (0 if phase in ["feel","formula","prepare","sort"] else (1 if phase == "wash" else 2)), "Business phase maps to one stage")
				if phase in ["fold", "delivery"]:
					require(not main.journey_row.visible, "Finishing work avoids a duplicate journey banner")
				else:
					require(main.journey_row.get_child_count() == 1, "Only the current stage label is shown")
					for child in main.journey_row.get_children():
						require(Rect2(Vector2.ZERO,Vector2(extent)).encloses(child.get_global_rect()), "Stage label fits viewport")
			main.queue_free()
			await process_frame
			await create_scene(language)
			main.game.phase = "prepare"
			await tap("HomeStart")
			main._queue_render()
			await wait_ui()
			var steps: Array[String] = main.CareHints.prep_steps_for(main.game.current_stain().garment)
			await click(main.tr(main.CareHints.PREP_STEPS[steps[0]].title))
			require(main.prep_done == [steps[0]], "Real pointer completes first preparation step")
			main._complete_prep_step(steps[0])
			require(main.prep_done.size() == 1, "Removed preparation button cannot repeat its step")
			var path := output + "/resume.json"
			require(Save.save_to_disk(main.game,path), "Preparation checkpoint saved to disk")
			main.queue_free()
			await process_frame
			await create_scene(language)
			require(Save.load_from_disk(main.game,path), "Preparation checkpoint loaded into fresh scene")
			await tap("HomeStart")
			require(main.prep_done == [steps[0]], "Preparation resumes at next step after restart")
			await capture("%d-%s-resumed" % [extent.x,language])
			main.game.save_extensions.care_ui_progress_v1.job_id = "different-order"
			require(Flow.restore_prepare(main.game,steps).is_empty(), "Another basket cannot inherit preparation progress")
			main.queue_free()
			await process_frame
	print("Work stages UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
