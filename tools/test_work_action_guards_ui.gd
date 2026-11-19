extends "res://tools/test_gold_materials_ui.gd"
func require(ok: bool, message: String) -> void:
	super.require(ok,message)
	if not ok:
		quit(1)
		assert(ok,message)
func delayed(button: Button) -> Callable:
	require(button != null,"Action source exists before delayed callback capture")
	return button.pressed.get_connections()[0].callable
func settle_motion() -> void:
	while main.care_motion.busy: await wait_ui(0.1)
	await wait_ui(0.1)
func snapshot() -> Dictionary:
	var g = main.game
	return {"job":g.order_job_id,"phase":g.phase,"step":g.stain_step,"repeats":g.stain_action_count,
		"piece":g.garment_index,"dry":g.dry_index,"fold":g.fold_index,"fold_step":g.fold_step,
		"stock":g.stock.duplicate(),"gold":g.coins,"hearts":g.hearts,"quality":g.piece_quality.duplicate(),
		"mistakes":g.order_mistakes,"prep":main.prep_done.duplicate(),"goals":g.chapters.to_dictionary(),
		"ledger":g.save_extensions.get("order_economy_v1",{}).duplicate(true),"wash":g.wash_queue.jobs.duplicate(true)}
func duplicate_click(button: Button) -> void:
	var pos := button.get_global_rect().get_center()
	pointer(pos,false)
	for frame in range(3): await process_frame
	for tap_index in range(2):
		pointer(pos,true)
		await create_timer(0.025).timeout
		pointer(pos,false)
		await create_timer(0.025).timeout
	await wait_ui()
	await settle_motion()
func fixture(phase: String) -> void:
	await settle_motion()
	main.game.phase = phase
	main._queue_render()
	await wait_ui()
func _run() -> void:
	output = "/tmp/ll-work-action-guards-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,760)
	root.size = Vector2i(390,760)
	for language in (["tr"] if "--smoke" in OS.get_cmdline_user_args() else ["tr","en"]):
		for reduced in ([false] if "--smoke" in OS.get_cmdline_user_args() else [false,true]):
			await create_scene(language)
			main.auto_demo = false
			main.settings.reduced_motion = reduced
			main.care_motion.duration_scale = 0.65 if reduced else 1.0
			main.game.announced_rules = {"product":0,"drying":0}
			main.active_view = "game"
			await fixture("formula")
			await tap("ProductTile_glycerin")
			var old_apply := delayed(named("WorkPrimary"))
			await duplicate_click(named("WorkPrimary"))
			require(main.game.stock.glycerin == 3 and main.game.stain_step == 1,"Actual rapid double click consumes one dose and advances once")
			var state := snapshot()
			old_apply.call()
			old_apply.call()
			await wait_ui()
			require(snapshot() == state,"Queued old Apply is inert after animation finishes")
			# Return to the same product and step: matching phase alone is insufficient.
			main.game.stain_step = 0
			await fixture("formula")
			await tap("ProductTile_glycerin")
			state = snapshot()
			old_apply.call()
			await wait_ui()
			require(snapshot() == state,"Old callback cannot act on a later matching microstep")
			var overlay_apply := delayed(named("WorkPrimary"))
			await press(main.help_button)
			state = snapshot()
			overlay_apply.call()
			require(main.help_overlay.visible and snapshot() == state,"Open help blocks underlying queued actions")
			await tap("WorkHelpClose")
			await tap("ProductTile_liquid_soap")
			var wrong_apply := delayed(named("WorkPrimary"))
			await duplicate_click(named("WorkPrimary"))
			require(main.game.stock.liquid_soap == 5 and main.game.order_percent() == 95 and main.game.hearts == 5,"Harmless wrong double tap costs one dose and quality, no life")
			state = snapshot()
			wrong_apply.call()
			await wait_ui()
			require(snapshot() == state,"Wrong same-step event cannot repeat its penalty")
			# Preparation checkpoint: fixture entry, then real buttons and disk restart.
			await fixture("prepare")
			var steps: Array[String] = main.CareHints.prep_steps_for(main.game.current_stain().garment)
			var old_prepare := delayed(named("WorkPrimary"))
			var old_context: Dictionary = main.WorkFlowUi.action_context(main)
			await duplicate_click(named("WorkPrimary"))
			require(main.prep_done == [steps[0]],"Preparation rapid double tap completes just one microstep")
			state = snapshot()
			old_prepare.call()
			await wait_ui()
			require(snapshot() == state,"Removed preparation control cannot skip next step")
			var path := output + "/resume.json"
			require(Save.save_to_disk(main.game,path),"Save guarded preparation progress")
			main.queue_free()
			await process_frame
			await create_scene(language)
			main.auto_demo = false
			main.settings.reduced_motion = reduced
			main.care_motion.duration_scale = 0.65 if reduced else 1.0
			require(Save.load_from_disk(main.game,path),"Reload exact guarded checkpoint")
			main.active_view = "game"
			main._queue_render()
			await wait_ui()
			require(main.prep_done == [steps[0]],"Restart retains completed preparation prefix")
			state = snapshot()
			main._animate_prepare(steps[1],old_context)
			await wait_ui()
			require(snapshot() == state,"Previous scene token is rejected after disk restart")
			await tap("WorkPrimary")
			await settle_motion()
			require(main.prep_done.size() == 2,"Fresh control after restart remains usable")
			await tap("WorkPrimary")
			await settle_motion()
			require(main.game.phase == "sort","Fresh final preparation enters sorting")
			var basket: Button = find_button(main.tr("Beyazlar"))
			var old_sort := delayed(basket)
			var payload: Dictionary = main.current_art.payload.duplicate(true)
			require(basket._can_drop_data(Vector2.ZERO,payload),"Current garment drag payload is accepted")
			var foreign := payload.duplicate(true)
			foreign.context.job = "another-basket"
			require(not basket._can_drop_data(Vector2.ZERO,foreign),"Foreign basket drag payload is rejected")
			await press(basket)
			await settle_motion()
			require(main.game.phase == "wash","Native basket choice enters washer")
			state = snapshot()
			old_sort.call()
			await wait_ui()
			require(snapshot() == state,"Old basket button cannot sort a new piece")
			var loads := find_button(main.tr("Beyazlar"))
			var old_load := delayed(loads)
			await press(loads)
			state = snapshot()
			old_load.call()
			require(snapshot() == state,"Old washer group control cannot select again")
			main.game.dev_wash_seconds = 120
			var program := find_button(main.tr("Normal"))
			var old_program := delayed(program)
			await duplicate_click(program)
			require(main.game.wash_queue.jobs.size() == 1 and main.active_view == "game","Rapid program click starts one washer job without clicking through to Home")
			state = snapshot()
			old_program.call()
			await wait_ui()
			require(snapshot() == state,"Queued program cannot add another machine job")
			# Shorten only the machine deadline; its real runtime tick enters drying.
			for job in main.game.wash_queue.jobs: job.finishes_at = int(Time.get_unix_time_from_system()) - 1
			await wait_ui(1.3)
			require(main.game.phase == "dry","Real runtime tick finishes shortened washer deadline")
			var dry: Button
			for tick in range(20):
				dry = named("WorkDry_" + main.game.current_drying_garment().dry_method)
				if dry != null: break
				await wait_ui(0.15)
			if dry == null:
				await capture("dry-debug")
				print("DRY DEBUG view=",main.active_view," phase=",main.game.phase," modal=",main.modal_overlay.visible," busy=",main.care_motion.busy," render=",main.render_queued)
			var old_dry := delayed(dry)
			await press(dry)
			await settle_motion()
			require(main.game.phase == "fold","Native correct drying enters folding")
			state = snapshot()
			old_dry.call()
			await wait_ui()
			require(snapshot() == state,"Old drying event cannot act during folding")
			var old_fold := delayed(named("WorkPrimary"))
			await duplicate_click(named("WorkPrimary"))
			require(main.game.fold_step == 1,"Rapid fold click advances one fold")
			state = snapshot()
			old_fold.call()
			await wait_ui()
			require(snapshot() == state,"Late fold callback cannot skip or penalize the next fold")
			await capture("%s-%s-guarded-fold" % [language,"reduced" if reduced else "normal"])
			main.queue_free()
			await process_frame
	print("Work action guards UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
