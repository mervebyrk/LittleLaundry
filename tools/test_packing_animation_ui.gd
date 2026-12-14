extends "res://tools/test_gold_materials_ui.gd"
var cases := 0
func setup_packing(reduced: bool) -> void:
	await create_scene("tr")
	main.settings.reduced_motion=reduced
	for chapter in range(3):
		for goal in main.game.chapters.CHAPTERS[chapter].objectives:main.game.chapters.debug_complete_objective(str(goal.id))
	await start_wash_fixture("tr")
	await tap("RecoveryEntry")
	for turn in range(4):
		if main.game.customer_offer().kind=="packing":break
		await tap("CustomerOfferDecline")
		await tap("RecoveryNext")
	await tap("RecoveryStart")

func fast_tap(name: String) -> void:
	await _focus_native_window()
	var node: Control=named(name)
	require(node!=null,"Actual fast pointer target: "+name)
	if node==null:return
	var position:=node.get_global_rect().get_center()
	var motion:=InputEventMouseMotion.new()
	motion.position=position
	motion.global_position=position
	root.push_input(motion,true)
	await process_frame
	pointer(position,true)
	await process_frame
	pointer(position,false)
	await process_frame

func finish_motion() -> void:
	for frame in range(25):
		if main.modal_stack.find_child("PackingMotion",true,false)==null:return
		await wait_ui(0.05)
	require(false,"Packing motion finishes within bounded time")

func _run() -> void:
	output="/tmp/ll-packing-motion-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect=Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size=Vector2i(390,844)
	root.size=Vector2i(390,844)
	for mode in (["normal"] if "--normal-only" in OS.get_cmdline_user_args() else ["normal","reduced","back","machine","background"]):
		cases+=1
		await setup_packing(mode=="reduced")
		var task: Dictionary=main.game.customer_small_job()
		var choice: String=main.game.SmallJob.target(task)
		var control: Button=named("SmallJobChoice_"+choice)
		var old_action: Callable=control.pressed.get_connections()[0].callable
		var original_stock: Dictionary=main.game.stock.duplicate()
		await fast_tap("SmallJobChoice_"+choice)
		require(main.game.customer_small_job().step==1 and main.game.coins==12,"Step is saved before cosmetic motion, no early reward")
		var layer: Node=main.modal_stack.find_child("PackingMotion",true,false)
		require(layer!=null,"Packing motion is rendered")
		if layer==null:
			quit(1)
			return
		var ready: Control=layer.find_child("PackingReady",true,false)
		require(ready!=null and ready.size.x>=24 and ready.size.y>=24,"Parcel-ready mark has visible drawing bounds")
		require(bool(layer.get_meta("reduced_motion"))==(mode=="reduced"),"Motion follows accessibility preference")
		require((layer.find_child("PackingFlight",true,false)!=null)==(mode!="reduced"),"Reduced motion has no moving garment")
		old_action.call()
		require(main.game.customer_small_job().step==1 and main.game.coins==12,"Duplicate action during tween is ignored")
		if mode=="normal":
			var flight: Control=layer.find_child("PackingFlight",true,false)
			var initial_position:=flight.global_position
			await wait_ui(0.1)
			require(flight.global_position.distance_to(initial_position)>5.0,"Garment actually moves toward the selected parcel")
			var picture := rendered_frame()
			require(picture != null and not picture.is_empty() and picture.save_png(output.path_join("packing-motion-frame.png")) == OK, "Actual animated frame captured")
		if mode=="back":
			await fast_tap("RecoveryBack")
			await wait_ui(0.8)
			require(not main.modal_overlay.visible,"Closing during animation cannot reopen the sheet")
			await tap("RecoveryEntry")
		elif mode=="machine":
			for job in main.game.wash_queue.jobs:job.finishes_at=int(Time.get_unix_time_from_system())
			await wait_ui(1.2)
			require(main.game.customer_offer().status=="paused" and main.game.phase=="dry","Actual washer tick interrupts the cosmetic tween safely")
			main.modal_overlay.hide()
			main.game.phase="wash"
			main.game.wash_queue.jobs.clear()
			main.game.wash_queue.start_job(main.game.completed_orders,"white","normal",int(Time.get_unix_time_from_system()),900)
			main._queue_render()
			await wait_ui()
			await tap("RecoveryEntry")
		elif mode=="background":
			# Production lifecycle handler injection, not a physical OS/device test.
			main._on_app_backgrounded()
			var path: String=output+"/animation-save.json"
			require(Save.save_to_disk(main.game,path),"Committed step persists while animation is interrupted")
			await wait_ui(0.8)
			main._on_app_foregrounded()
			await wait_ui()
			await tap("RecoveryEntry")
			var restored=main.GameState.new()
			require(Save.load_from_disk(restored,path) and restored.customer_small_job().step==1 and restored.coins==12,"Reload never replays a cosmetic step or reward")
		else:await finish_motion()
		require(main.game.customer_small_job().id==task.id and main.game.customer_small_job().step==1,"Interruption retains exact work identity and completed step")
		for step in range(1,3):
			await tap("SmallJobChoice_"+main.game.SmallJob.target(main.game.customer_small_job()))
			await finish_motion()
		require(main.game.coins==17 and main.game.customer_offer().status=="completed","Animated job settles shown five gold once")
		old_action.call()
		require(main.game.coins==17 and main.game.stock==original_stock and main.game.hearts==5,"Late callbacks cannot change gold, stock or lives")
		main.queue_free()
		await process_frame
	print("Packing animation UI: %d checks, %d failures, %d cases" % [checks,failures,cases])
	quit(1 if failures else 0)
