extends "res://tools/test_gold_materials_ui.gd"
var cases := 0
func _run() -> void:
	output = "/tmp/ll-customer-offers-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var extents := [Vector2i(320,568)] if "--smoke" in OS.get_cmdline_user_args() else [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]
	for extent in extents:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			cases += 1
			await create_scene(language)
			main.settings.reduced_motion = language == "en"
			await start_wash_fixture(language)
			if "--smoke" in OS.get_cmdline_user_args() and language == "en":
				main.game.order_customer = "Alexandria and a deliberately long customer name for the narrow phone layout"
			var main_id: String = main.game.order_job_id
			var stock: Dictionary = main.game.stock.duplicate()
			var goals: Dictionary = chapter_evidence()
			await tap("RecoveryEntry")
			var first: Dictionary = main.game.customer_offer()
			for key in ["RecoveryStart","CustomerOfferDecline","RecoveryBack"]:
				var control: Control = named(key)
				require(control != null and Rect2(Vector2.ZERO,Vector2(extent)).grow(1).encloses(control.get_global_rect()),"Proposal decision is visible: "+key)
			require(first.status == "offered" and main.game.recovery_job().is_empty(),"Viewing proposal does not accept or start work")
			require(named("CustomerOfferName") != null and named("CustomerOfferReward").text.contains("5"),"Customer and actual frozen fee visible before acceptance")
			var old_accept: Callable = named("RecoveryStart").pressed.get_connections()[0].callable
			await capture("%d-%s-offered" % [extent.x,language])
			await tap("RecoveryBack")
			await tap("RecoveryEntry")
			require(main.game.customer_offer() == first,"Close and reopen keep exact same proposal")
			await tap("CustomerOfferDecline")
			require(main.game.customer_offer().status == "declined" and main.game.coins == 12,"Declining is free and terminal for this offer")
			old_accept.call()
			require(main.game.recovery_job().is_empty(),"Queued acceptance from prior sheet cannot start declined work")
			await tap("RecoveryBack")
			await tap("RecoveryEntry")
			require(named("RecoveryStart") == null and named("RecoveryNext") != null,"Declined proposal is not regenerated on reopen")
			await tap("RecoveryNext")
			var next: Dictionary = main.game.customer_offer()
			require(next.id != first.id and next.status == "offered","Explicit next request produces one new proposal")
			var accepted: Callable = named("RecoveryStart").pressed.get_connections()[0].callable
			await tap("RecoveryStart")
			var id: String = main.game.recovery_job().id
			accepted.call()
			require(main.game.customer_offer().status == "accepted" and main.game.recovery_job().id == id,"Fresh Accept binds work; duplicate acceptance cannot replace it")
			await tap("RecoveryChoice_"+main.game.recovery_sock_id())
			var path: String = output+"/resume.json"
			require(Save.save_to_disk(main.game,path),"Accepted offer and actual first pair saved to disk")
			main.queue_free()
			await process_frame
			await create_scene(language)
			require(Save.load_from_disk(main.game,path),"Accepted customer work loaded into fresh scene")
			main._queue_render()
			await wait_ui()
			await tap("HomeStart")
			await tap("RecoveryEntry")
			require(main.game.customer_offer().id == next.id and main.game.recovery_job().step == 1,"Offer identity and actual pair resume together")
			for step in range(1,3):await tap("RecoveryChoice_"+main.game.recovery_sock_id())
			require(main.game.customer_offer().status == "completed" and main.game.coins == 17,"Real third pair pays exactly the shown five gold")
			if accepted.is_valid(): accepted.call()
			require(main.game.coins == 17,"Prior acceptance cannot pay completed work again")
			if "--smoke" in OS.get_cmdline_user_args():
				for job in main.game.wash_queue.jobs: job.finishes_at = int(Time.get_unix_time_from_system())+1
				await wait_ui(2.5)
				require(main.game.customer_offer().status == "completed" and main.game.coins == 17,"Washer ending after payment keeps completed, not paused work")
				require(contains_text(main,main.tr("İş tamamlandı. Altının eklendi.")),"Completed job is not described as unfinished when washer ends")
				require(named("RecoveryNext") == null and named("RecoveryStart") == null,"No next offer after the washer ends")
				await capture(language+"-completed-washer")
				main.queue_free()
				await process_frame
				continue
			await tap("RecoveryNext")
			await tap("RecoveryStart")
			await tap("RecoveryChoice_"+main.game.recovery_sock_id())
			var paused_id: String = main.game.customer_offer().id
			for job in main.game.wash_queue.jobs:job.finishes_at = int(Time.get_unix_time_from_system())+1
			await wait_ui(2.5)
			require(main.game.phase == "dry" and main.game.customer_offer().status == "paused","Actual runtime timer pauses the customer job and returns main drying")
			require(named("RecoveryStart") == null and named("RecoveryNext") == null,"No replacement/acceptance after machine ends")
			await capture("%d-%s-paused" % [extent.x,language])
			await tap("RecoveryBack")
			require(main.game.order_job_id == main_id,"Customer work preserves the original main order identity")
			require(main.game.stock == stock,"Customer work never consumes main supplies")
			require(chapter_evidence() == goals,"No chapter target or processed-job evidence changes")
			require(main.game.customer_offer().id == paused_id and main.game.recovery_job().step == 1,"Unpaid partial work remains available for a later wash")
			main.queue_free()
			await process_frame
	print("Customer offers UI: %d checks, %d failures, %d cases" % [checks,failures,cases])
	quit(1 if failures else 0)

func chapter_evidence() -> Dictionary:
	var result: Dictionary = main.game.chapters.to_dictionary()
	# Loading materializes empty sets for reachable goals. Preserve every nonempty
	# matched-job set and processed ID; only normalize equivalent zero progress.
	for key in result.matched_jobs.keys():
		if result.matched_jobs[key].is_empty(): result.matched_jobs.erase(key)
	return JSON.parse_string(JSON.stringify(result))
