extends "res://tools/test_other_job_motion_ui.gd"
# Pause only presentation tweens after a real action to inspect its intermediate
# render frames deterministically. This is not a human/device animation review.
func _run() -> void:
	output="/tmp/ll-sewing-storyboard-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(844,390)]:
		cases+=1
		root.content_scale_size=extent
		root.size=extent
		await setup_job("buttons",false)
		for step in range(1,4):
			var art=main.modal_stack.find_child("SmallJobArt",true,false)
			var surface: Control=named("SmallJobSurface")
			for index in range(3):
				var target: Control=named("SmallJobChoice_point_%d"%(index+1))
				require(surface.get_global_rect().grow(1).encloses(target.get_global_rect()),"Sewing hit area stays inside fabric work surface")
			for column in range(2):
				for row in range(2):require(art.sewing_hole(column,row).distance_to(art.sewing_center())<art.sewing_radius()-3,"Needle passes through holes inside physical button")
			var choice: String=main.game.SmallJob.target(main.game.customer_small_job())
			await fast_tap("SmallJobChoice_"+choice)
			require(main.game.customer_small_job().step==step+1,"Real pointer commits exactly one sewing action")
			var tweens:=get_processed_tweens()
			for tween in tweens:tween.pause()
			for progress in [0.0,0.22,0.48,0.72,1.0]:
				art.work_progress=progress
				await process_frame
				await capture("%d-stitch-%d-phase-%02d"%[extent.x,step,int(progress*100)])
			for tween in tweens:tween.play()
			await finish_motion()
		require(main.game.coins==17,"All sewing phases finish with one five-gold payment")
		main.queue_free()
		await process_frame
	print("Sewing storyboard UI: %d checks, %d failures, %d cases"%[checks,failures,cases])
	quit(1 if failures else 0)
