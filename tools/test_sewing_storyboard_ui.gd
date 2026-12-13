extends "res://tools/test_other_job_motion_ui.gd"
# Pause only presentation tweens after a real action to inspect its intermediate
# render frames deterministically. This is not a human/device animation review.
func _run() -> void:
	output="/tmp/ll-sewing-storyboard-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
	for config in [[Vector2i(320,568),"tr"],[Vector2i(568,320),"en"],[Vector2i(844,390),"tr"],[Vector2i(390,844),"en"]]:
		var extent: Vector2i=config[0]
		var language: String=config[1]
		cases+=1
		root.content_scale_size=extent
		root.size=extent
		await setup_job("buttons",false)
		main.settings.language=language
		main.Localization.set_language(language)
		main._open_recovery_job()
		await wait_ui()
		for step in range(1,4):
			var art=main.modal_stack.find_child("SmallJobArt",true,false)
			var surface: Control=named("SmallJobSurface")
			var screen:=Rect2(Vector2.ZERO,Vector2(extent))
			var back: Control=named("RecoveryBack")
			require(screen.grow(1).encloses(back.get_global_rect()),"Return action stays visible with revised fabric proportions")
			var ancestor: Node=back.get_parent()
			while ancestor!=null:
				if ancestor is Control and ancestor.clip_contents:
					require(ancestor.get_global_rect().grow(1).encloses(back.get_global_rect()),"Return action is fully inside each clipping parent")
				ancestor=ancestor.get_parent()
			require(art.work_point(2).y>art.sewing_center().y+art.sewing_radius(),"Securing loop is visibly below the button")
			await capture("%d-stitch-%d-ready"%[extent.x,step])
			require(absf(art.sewing_thread_slack(0.5999)-art.sewing_thread_slack(0.6001))<0.01,"Slack loop joins tightening without a visual size jump")
			require(art.sewing_thread_slack(0.0)==0 and art.sewing_thread_slack(1.0)==0,"Thread starts at hole and finishes fully taut")
			for index in range(3):
				var target: Control=named("SmallJobChoice_point_%d"%(index+1))
				require(surface.get_global_rect().grow(1).encloses(target.get_global_rect()),"Sewing hit area stays inside fabric work surface")
				require(not target.accessibility_name.is_empty(),"Transparent sewing target retains accessible name")
				for previous in range(index):
					var other: Control=named("SmallJobChoice_point_%d"%(previous+1))
					require(not target.get_global_rect().grow(-0.5).intersects(other.get_global_rect().grow(-0.5)),"Invisible touch targets do not overlap")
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
		var finished_art := named("SmallJobArt")
		require(finished_art != null and main.game.customer_small_job().status == "completed", "Finished shirt and secured button remain visible")
		await capture("%d-sewing-finished" % extent.x)
		main.queue_free()
		await process_frame
	print("Sewing storyboard UI: %d checks, %d failures, %d cases"%[checks,failures,cases])
	quit(1 if failures else 0)
