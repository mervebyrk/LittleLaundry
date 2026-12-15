extends "res://tools/test_gold_materials_ui.gd"
var cases := 0
func _run() -> void:
	output="/tmp/ll-four-customer-jobs-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
	var extents := [Vector2i(320,568)] if "--smoke" in OS.get_cmdline_user_args() else ([Vector2i(844,390)] if "--landscape-only" in OS.get_cmdline_user_args() else [Vector2i(320,568),Vector2i(844,390)])
	for extent in extents:
		root.content_scale_size=extent
		root.size=extent
		for language in ["tr","en"]:
			for kind in (["packing"] if "--packing-only" in OS.get_cmdline_user_args() else ["packing","buttons","ironing"]):
				cases+=1
				await create_scene(language)
				main.settings.reduced_motion=language=="en"
				for chapter in range(3):
					for goal in main.game.chapters.CHAPTERS[chapter].objectives:
						main.game.chapters.debug_complete_objective(str(goal.id))
				await start_wash_fixture(language)
				await tap("RecoveryEntry")
				for attempt in range(8):
					if main.game.customer_offer().kind==kind:break
					await tap("CustomerOfferDecline")
					await tap("RecoveryNext")
				require(main.game.customer_offer().kind==kind,"Real declined/next proposals reach eligible kind: "+kind)
				var offered: Dictionary=main.game.customer_offer()
				require(offered.reward==5 and main.game.coins==12,"Opening/declining offers cannot pay")
				await tap("RecoveryStart")
				if kind == "buttons":
					await tap("SmallJobZoom")
				var job_id: String=main.game.customer_small_job().id
				var total: int=main.game.SmallJob.total(kind)
				for step in range(total):
					var task: Dictionary=main.game.customer_small_job()
					var correct: String=main.game.SmallJob.target(task)
					var options: Array=main.game.SmallJob.options(task)
					var wrong: String=options[0] if options[0]!=correct else options[1]
					await tap("SmallJobChoice_"+wrong)
					require(main.game.customer_small_job().step==step and main.game.coins==12,"Wrong choice is neutral for "+kind)
					var screen := Rect2(Vector2.ZERO,Vector2(extent)).grow(1)
					for name in ["RecoveryBack","SmallJobChoice_"+correct,"SmallJobInstruction"]:
						var control: Control=named(name)
						require(control!=null and screen.encloses(control.get_global_rect()),"Visible task action: "+name)
					await capture("%d-%s-%s-%d" % [extent.x,language,kind,step])
					var stale: Callable=named("SmallJobChoice_"+correct).pressed.get_connections()[0].callable
					# Real machine tick after every step boundary: choice controls pause.
					for job in main.game.wash_queue.jobs:job.finishes_at=int(Time.get_unix_time_from_system())+1
					await wait_ui(2.5)
					for tick in range(15):
						if main.game.phase=="dry":break
						await wait_ui(0.2)
					require(main.game.customer_offer().status=="paused" and named("SmallJobChoice_"+correct)==null,"Every task step pauses when washer finishes")
					stale.call()
					require(main.game.customer_small_job().step==step and main.game.coins==12,"Removed action cannot advance paused work")
					await tap("RecoveryBack")
					require(not main.modal_overlay.visible and main.game.phase=="dry","One action returns to main drying")
					# Next wash fixture resumes exactly the same saved customer work.
					main.game.phase="wash"
					main.game.wash_queue.jobs.clear()
					main.game.wash_queue.start_job(main.game.completed_orders,"white","normal",int(Time.get_unix_time_from_system()),900)
					var path: String=output+"/resume.json"
					require(Save.save_to_disk(main.game,path),"Every kind/step saves to disk")
					main.queue_free()
					await process_frame
					await create_scene(language)
					require(Save.load_from_disk(main.game,path),"Fresh scene loads same small job")
					main._queue_render()
					await wait_ui()
					require(named("RecoveryEntry")==null,"No home task shortcut after reload")
					await tap("HomeStart")
					await tap("RecoveryEntry")
					if kind == "buttons":
						await tap("SmallJobZoom")
					require(main.game.customer_small_job().id==job_id and main.game.customer_small_job().step==step,"Same identity and placements resume")
					stale=named("SmallJobChoice_"+correct).pressed.get_connections()[0].callable
					await tap("SmallJobChoice_"+correct)
					for frame in range(15):
						if main.modal_stack.find_child("PackingMotion",true,false)==null and main.modal_stack.find_child("SmallJobMotion",true,false)==null:break
						await wait_ui(0.1)
					require(main.game.customer_small_job().step==step+1,"Real pointer advances one task step")
					stale.call()
					require(main.game.customer_small_job().step==step+1,"Old action cannot advance twice")
				require(main.game.customer_offer().status=="completed" and main.game.coins==17,"Each kind pays exactly the offered five gold")
				await capture("%d-%s-%s-completed" % [extent.x,language,kind])
				main.queue_free()
				await process_frame
	print("Four customer jobs UI: %d checks, %d failures, %d cases" % [checks,failures,cases])
	quit(1 if failures else 0)
