extends "res://tools/test_gold_materials_ui.gd"
func _run() -> void:
	output = "/tmp/ll-practice-layout"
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
			var controls: Array[Control] = []
			for node in nodes(main.modal_stack):
				if node is Button and str(node.name).begins_with("PracticeChoice_"):
					controls.append(node)
					require(node.size.x >= 48 and node.size.y >= 48,"Choice retains mobile touch size")
					for child in nodes(node):
						if child is Label:
							require(node.get_global_rect().encloses(child.get_global_rect()),"Option label stays inside card")
							require(child.size.x >= node.size.x-10,"Labels use card width instead of icon width")
			require(controls.size() == 3,"Exactly three visual choices")
			for i in range(controls.size()-1): require(not controls[i].get_global_rect().intersects(controls[i+1].get_global_rect()),"Choice touch areas do not overlap")
			if extent.y > 450:
				for control in controls+[named("PracticeWatch"),named("PracticeClose")]:
					require(Rect2(Vector2.ZERO,Vector2(extent)).encloses(control.get_global_rect()),"All decisions visible without portrait scrolling")
			await capture("%d-%s-simplified" % [extent.x,language])
			main.queue_free()
			await process_frame
	print("Practice layout UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
