extends "res://tools/test_gold_materials_ui.gd"
func _run() -> void:
	output = "/tmp/ll-practice-guided-layout"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(844,390)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			await tap("Nav_atlas")
			await tap("Recipe_coffee_dried")
			await tap("PracticeRecipe_coffee_dried")
			var primary: Button = named("PracticeApply")
			require(primary != null and not primary.text.is_empty(),"One named primary action")
			require(named("PracticeGarment") != null and named("PracticeInstruction") != null,"Garment and explicit instruction present")
			require(primary.size.y >= 48,"Guided action retains touch height")
			var controls: Array[Control] = [primary,named("PracticeWatch"),named("PracticeClose")]
			for control in controls:
				require(Rect2(Vector2.ZERO,Vector2(extent)).encloses(control.get_global_rect()),"All named decisions visible without scrolling")
			require(not controls[1].get_global_rect().intersects(controls[2].get_global_rect()),"Help and exit do not overlap")
			await capture("%d-%s-guided" % [extent.x,language])
			main.queue_free()
			await process_frame
	print("Practice layout UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
