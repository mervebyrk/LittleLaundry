extends "res://tools/test_packing_animation_ui.gd"
func task_state(kind: String) -> Dictionary:
	return main.game.recovery_job() if kind=="socks" else main.game.customer_small_job()
func current_choice(kind: String) -> String:
	return main.game.recovery_sock_id() if kind=="socks" else main.game.SmallJob.target(task_state(kind))
func control_name(kind: String, choice: String) -> String:
	return ("RecoveryChoice_" if kind=="socks" else "SmallJobChoice_")+choice
func finish_motion() -> void:
	for frame in range(30):
		if main.modal_stack.find_child("SmallJobMotion",true,false)==null and main.modal_stack.find_child("PackingMotion",true,false)==null:return
		await wait_ui(0.05)
	require(false,"Work motion finishes within bounded time")
func setup_job(kind: String, reduced: bool, select_sewing_button := true) -> void:
	await create_scene("tr")
	main.settings.reduced_motion=reduced
	for chapter in range(3):
		for goal in main.game.chapters.CHAPTERS[chapter].objectives:main.game.chapters.debug_complete_objective(str(goal.id))
	await start_wash_fixture("tr")
	await tap("RecoveryEntry")
	for turn in range(4):
		if main.game.customer_offer().kind==kind:break
		await tap("CustomerOfferDecline")
		await tap("RecoveryNext")
	require(main.game.customer_offer().kind==kind,"Eligible real offer reaches "+kind)
	await tap("RecoveryStart")
	if kind=="buttons" and select_sewing_button:
		await tap("SmallJobZoom")
		await tap("SmallJobChoice_four_holes")
		await finish_motion()
func _run() -> void:
	output="/tmp/ll-other-job-motion-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size=Vector2i(390,844)
	root.size=Vector2i(390,844)
	var scenarios: Array=[]
	for kind in ["socks","buttons","ironing"]:
		for mode in ["normal","reduced"]:scenarios.append([kind,mode])
	scenarios.append_array([["buttons","back"],["ironing","machine"],["socks","background"]])
	for scenario in scenarios:
		cases+=1
		var kind: String=scenario[0]
		var mode: String=scenario[1]
		await setup_job(kind,mode=="reduced")
		var before: Dictionary=task_state(kind)
		var stock: Dictionary=main.game.stock.duplicate()
		var goals: Dictionary=main.game.chapters.to_dictionary()
		var quality: int=main.game.order_percent()
		var choice: String=current_choice(kind)
		var action: Callable=named(control_name(kind,choice)).pressed.get_connections()[0].callable
		var expected_sock_end:=Rect2()
		var expected_sock_start:=Rect2()
		if kind=="socks":
			var button=named(control_name(kind,choice))
			expected_sock_start=button.find_child("RecoverySockArt",true,false).rendered_frame_global_rect()
			expected_sock_end=main.modal_stack.find_child("SockPairSlot",true,false).rendered_frame_global_rect()
		else:
			var controls: Array=[]
			for index in range(3):
				var id: String=("point_%d"%(index+1)) if kind=="buttons" else "zone_%d"%index
				var target: Control=named("SmallJobChoice_"+id)
				require(target!=null and target.size.x>=48 and target.size.y>=48,"Real garment target is at least 48 pixels")
				controls.append(target)
			for first in range(3):
				for second in range(first+1,3):require(not controls[first].get_global_rect().grow(-0.5).intersects(controls[second].get_global_rect().grow(-0.5)),"Garment touch targets do not overlap")
		await fast_tap(control_name(kind,choice))
		require(task_state(kind).step==int(before.step)+1 and main.game.coins==12,"Model step commits before cosmetic work")
		var layer: Node=main.modal_stack.find_child("SmallJobMotion",true,false)
		require(layer!=null,"Actual work animation exists: "+kind)
		if layer==null:
			quit(1)
			return
		require(layer.get_meta("kind")==kind and bool(layer.get_meta("reduced_motion"))==(mode=="reduced"),"Motion uses correct work and accessibility mode")
		action.call()
		require(task_state(kind).step==int(before.step)+1,"Double action during motion cannot advance again")
		if mode=="normal":
			if kind=="socks":
				var actual: Rect2=layer.get_meta("flight_start_rect")
				require(actual.get_center().distance_to(expected_sock_start.get_center())<1 and actual.size.distance_to(expected_sock_start.size)<1,"Sock departs from actual rendered frame")
			else:
				await wait_ui(0.1)
				var art=main.modal_stack.find_child("SmallJobArt",true,false)
				require(art.work_progress>0 and art.work_progress<1,"Needle or iron progresses in the actual garment renderer")
			var picture := rendered_frame()
			require(picture != null and not picture.is_empty() and picture.save_png(output.path_join(kind + "-moving.png")) == OK, "Actual work frame captured")
			if kind=="socks":
				var deadline := Time.get_ticks_msec() + 1500
				while is_instance_valid(layer) and not layer.has_meta("flight_landing_rect") and Time.get_ticks_msec() < deadline:
					await process_frame
				if not is_instance_valid(layer) or not layer.has_meta("flight_landing_rect"):
					require(false, "Sock flight reaches its landing before sheet redraw")
					quit(1)
					return
				var landing: Rect2=layer.get_meta("flight_landing_rect")
				require(landing.get_center().distance_to(expected_sock_end.get_center())<1 and landing.size.distance_to(expected_sock_end.size)<1,"Matched sock lands exactly in its pair slot")
		elif mode=="reduced":
			require(layer.find_child("SmallJobFlight",true,false)==null,"Reduced motion has no travelling sock")
			if kind!="socks":require(main.modal_stack.find_child("SmallJobArt",true,false).work_progress==1,"Reduced work resolves without a travelling tool")
		if mode=="back":
			await fast_tap("RecoveryBack")
			await wait_ui(0.8)
			require(not main.modal_overlay.visible,"Closing work during animation cannot reopen it")
			await tap("RecoveryEntry")
			await tap("SmallJobZoom")
		elif mode=="machine":
			for job in main.game.wash_queue.jobs:job.finishes_at=int(Time.get_unix_time_from_system())
			await wait_ui(1.2)
			require(main.game.customer_offer().status=="paused" and main.game.phase=="dry","Actual timer interrupts iron and preserves work")
			main.modal_overlay.hide()
			main.game.phase="wash"
			main.game.wash_queue.jobs.clear()
			main.game.wash_queue.start_job(main.game.completed_orders,"white","normal",int(Time.get_unix_time_from_system()),900)
			main._queue_render()
			await wait_ui()
			await tap("RecoveryEntry")
		elif mode=="background":
			main._on_app_backgrounded()
			var path: String=output+"/interrupted.json"
			require(Save.save_to_disk(main.game,path),"Interrupted matched pair snapshot saves")
			await wait_ui(0.8)
			main._on_app_foregrounded()
			await wait_ui()
			await tap("RecoveryEntry")
			var restored=main.GameState.new()
			require(Save.load_from_disk(restored,path) and restored.recovery_job().step==int(before.step)+1 and restored.coins==12,"Reload cannot replay pair or reward")
		else:await finish_motion()
		require(task_state(kind).id==before.id and task_state(kind).step==int(before.step)+1,"Exact work and step survive the interruption")
		var total: int=3 if kind=="socks" else main.game.SmallJob.total(kind)
		while int(task_state(kind).step)<total:
			await tap(control_name(kind,current_choice(kind)))
			await finish_motion()
		require(main.game.coins==17 and main.game.customer_offer().status=="completed","Finished work pays the shown five gold once")
		action.call()
		require(main.game.coins==17 and main.game.stock==stock and main.game.hearts==5 and main.game.order_percent()==quality and main.game.chapters.to_dictionary()==goals,"Late events preserve gold, supplies, lives, quality and chapter goals")
		main.queue_free()
		await process_frame
	print("Other job motion UI: %d checks, %d failures, %d cases"%[checks,failures,cases])
	quit(1 if failures else 0)
