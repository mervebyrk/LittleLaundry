extends "res://tools/test_background_resume_ui.gd"
var stage := ""
var scenario := ""
func write_json(path: String, value: Dictionary) -> void:
	var file := FileAccess.open(path,FileAccess.WRITE)
	file.store_string(JSON.stringify(value))
	file.close()
func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var folder := ""
	for i in range(args.size()-1):
		if args[i] == "--stage": stage = args[i+1]
		elif args[i] == "--case": scenario = args[i+1]
		elif args[i] == "--output": folder = args[i+1]
	require(not folder.is_empty() and stage in ["prepare","resume"] and scenario in ["product","delivery"],"Process test arguments are explicit")
	output = folder
	progress_path = folder + "/progress.json"
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	await create_scene("tr")
	main.auto_demo = false
	if stage == "resume":
		var expected: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(folder+"/expected.json"))
		require(FileAccess.get_sha256(progress_path) == expected.sha256,"Fresh process has not overwritten the autosave")
		require(Save.load_from_disk(main.game,progress_path),"Fresh process loads actual pre-kill autosave")
		main.active_view = "game"
		main._queue_render()
		await ready_ui()
		require(full_evidence() == expected.state,"Hard-kill restart preserves the committed job, dose, payment and goals")
		if scenario == "product":
			require(main.game.phase == "formula" and main.game.stain_step == 1 and main.game.stock.glycerin == 3,"Killed product animation neither loses nor repeats its dose")
			var balance: int = main.game.coins
			await raw_action(named("WorkPrimary"))
			await ready_ui()
			require(main.game.stain_step == 2 and main.game.coins == balance,"Fresh next step is playable after actual process restart")
		else:
			require(main.game.phase == "delivery" and main.game.coins == 42 and main.game.last_payment == 30,"Killed final-fold animation restores paid receipt exactly once")
			var next: Button = named("ChapterUnlockContinue")
			require(next != null,"Restored real unlock offers Continue")
			var old: Callable = next.pressed.get_connections()[0].callable
			await press(next)
			await ready_ui()
			var job: String = main.game.order_job_id
			old.call()
			require(main.game.coins == 42 and main.game.order_job_id == job and main.game.chapter_summary().index == 1,"Continue after hard kill does not repay or skip another basket")
		await capture("resumed-"+scenario)
		write_json(folder+"/resume-result.json",{"passed":failures==0,"checks":checks,"case":scenario})
		print("Process resume worker: PASS "+scenario)
		quit(1 if failures else 0)
		return
	if scenario == "product":
		main.active_view = "game"
		main._queue_render()
		await ready_ui()
		await tap("FeelTest_pinch")
		await tap("FeelTestApply")
		await click("Pamuk")
		await clear_teaching()
		await tap("ProductTile_glycerin")
	else:
		require(Save.load_from_disk(main.game,"/tmp/ll-ui26-fixtures/before-payment.json"),"Use valid pre-payment main-order fixture")
		main.active_view = "game"
		main._queue_render()
		await ready_ui()
		main.care_motion.duration_scale = 0.1
		for i in range(2):
			await press(named("WorkPrimary"))
			await ready_ui()
		require(main.game.fold_step == 2 and main.game.coins == 12,"Final native fold starts before payment")
	# Long visual motion exposes the committed/save boundary to the parent killer.
	main.care_motion.duration_scale = 20.0
	await raw_action(named("WorkPrimary"))
	require(main.care_motion.busy and main.last_autosave_ok and main.autosave_count > 0,"Real action is autosaved while its rendered animation is still active")
	var state := full_evidence()
	write_json(folder+"/expected.json",{"state":state,"sha256":FileAccess.get_sha256(progress_path)})
	await capture("before-kill-"+scenario)
	require(main.care_motion.busy,"Parent kill boundary remains inside visual animation")
	write_json(folder+"/ready.json",{"case":scenario,"animation_busy":true})
	# The parent SIGKILLs this exact process. A normal exit is a failed kill test.
	await create_timer(80).timeout
	push_error("Parent did not kill the prepared worker")
	quit(1)
