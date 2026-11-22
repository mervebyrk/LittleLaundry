extends "res://tools/test_final_chapter_chain_ui.gd"
const SaveHarness = preload("res://tools/resume_save_harness.gd")
var progress_path := ""
var current_language := "tr"
var reduced := false
var rounds := 0
func wait_ui(seconds: float = 0.16) -> void:
	await create_timer(seconds).timeout
	for frame in range(3): await process_frame
func create_scene(language: String) -> void:
	main = load("res://scenes/Main.tscn").instantiate()
	main.set_script(SaveHarness)
	main.test_save_path = progress_path
	main.preview_mode = true
	main.preview_language = language
	main.dev_tools_enabled = false
	root.add_child(main)
	main.auto_demo = false
	main.settings.reduced_motion = reduced
	main.care_motion.duration_scale = 0.65 if reduced else 1.0
	main.notifications.enabled = false
	await wait_ui(0.3)
func full_evidence() -> Dictionary:
	var d: Dictionary = evidence()
	var g = main.game
	d["micro"] = [g.stain_progress,g.garment_index,g.wash_index,g.selected_wash_group,g.dry_index,g.fold_index,g.fold_step,g.selected_product]
	d["tests"] = g.fabric_tests.duplicate()
	d["care"] = g.order_care.duplicate(true)
	d["prep"] = main.prep_done.duplicate() if g.phase == "prepare" else []
	d["recovery"] = g.recovery_job()
	d["supply"] = g.supply_sort_job()
	d["wash"] = g.wash_queue.to_dictionary()
	return JSON.parse_string(JSON.stringify(d))
func assert_state(expected: Dictionary, message: String, tag: String) -> void:
	var actual := full_evidence()
	if actual != expected:
		var diff := {}
		for key in expected:
			if actual.get(key) != expected[key]: diff[key] = {"before":expected[key],"after":actual.get(key)}
		var file := FileAccess.open(output+"/"+tag+"-difference.json",FileAccess.WRITE)
		file.store_string(JSON.stringify(diff,"  "))
		file.close()
	require(actual == expected,message)
func cycle(tag: String, delayed: Callable = Callable()) -> void:
	var state := full_evidence()
	main._on_app_backgrounded() # Simulated lifecycle delivery to production handler.
	require(main.app_input_suspended and not main.visible and not main.care_motion.busy,"Background suspends input and settles the current animation")
	require(main.last_autosave_ok and FileAccess.file_exists(progress_path),"Production SaveData autosaves into the isolated test path")
	if delayed.is_valid(): delayed.call()
	assert_state(state,"Late background event cannot mutate the committed microstep",tag+"-background")
	main._on_app_foregrounded()
	await ready_ui()
	if delayed.is_valid(): delayed.call()
	assert_state(state,"Old foreground event cannot replay after resume",tag+"-foreground")
	main.queue_free()
	await process_frame
	await create_scene(current_language)
	require(Save.load_from_disk(main.game,progress_path),"Load autosaved microstep into a new scene: "+tag)
	main.active_view = "game"
	main._queue_render()
	await ready_ui()
	assert_state(state,"Disk resume preserves job, phase, gold, stock, quality, ledger and targets",tag+"-disk")
	rounds += 1
func fixture(kind: String) -> void:
	var g = main.game
	g.announced_rules = {"product":0,"drying":0}
	if kind == "delivery":
		require(Save.load_from_disk(g,"/tmp/ll-final-chapter-chain-ui/delivery-01.json"),"Use an actually earned delivery checkpoint")
	else:
		g.phase = "formula"
		g.stain_step = 4
		g.stain_progress = 100
		g.order_care.cleaned = [0]
		if kind.begins_with("feel"):
			g.phase = "feel"
			g.stain_step = 0
			g.stain_progress = 0
			if kind == "feel-tested": g.fabric_tests.assign(["pinch"])
		elif kind.begins_with("formula"):
			g.stain_step = int(kind.get_slice("-",1))
			g.stain_action_count = int(kind.get_slice("-",2)) if kind.get_slice_count("-") > 2 else 0
			g.stain_progress = [0,25,45,70][g.stain_step]
			g.order_care.cleaned = []
		elif kind.begins_with("prepare"):
			g.phase = "prepare"
			var steps: Array[String] = main.CareHints.prep_steps_for(g.current_stain().garment)
			var completed: Array[String] = []
			for i in range(int(kind.get_slice("-",1))): completed.append(steps[i])
			main.WorkFlowUi.save_prepare(g,completed)
		elif kind == "sort": g.phase = "sort"
		else:
			g.phase = "sort"
			g.sort_current("white")
			if kind != "wash-group": g.select_wash_group("white")
			if kind not in ["wash-group","wash-program"]:
				g.dev_wash_seconds = 120
				g.run_wash_program("normal",int(Time.get_unix_time_from_system())-(121 if kind != "wash-running" else 0))
				g.refresh_time()
				if kind.begins_with("fold"):
					g.dry_current("sun")
					g.fold_step = int(kind.get_slice("-",1))
	main.active_view = "game"
	main._queue_render()
	await ready_ui()
	if kind == "feel": await tap("FeelTest_pinch")
	elif kind.begins_with("formula") and main.game.stain_step in [0,2]:
		await tap("ProductTile_"+(main.game.current_stain().product_one if main.game.stain_step == 0 else main.game.current_stain().product_two))
func action_button(kind: String) -> Button:
	if kind == "feel": return named("FeelTestApply")
	if kind == "feel-tested": return find_button(main.tr("Pamuk"))
	if kind == "sort" or kind == "wash-group": return find_button(main.tr("Beyazlar"))
	if kind == "wash-program": return find_button(main.tr("Normal"))
	if kind == "dry": return named("WorkDry_sun")
	if kind == "delivery":
		var next: Button = named("ChapterUnlockContinue")
		return next if next != null else named("DeliveryContinue")
	return named("WorkPrimary")
func raw_action(button: Button) -> void:
	if button == null or button.disabled:
		var diagnostic := {"phase":main.game.phase,"step":main.game.stain_step,"selected":main.game.selected_product,"modal":main.modal_overlay.visible,"help":main.help_overlay.visible,"demo":main.demo_overlay.visible,"suspended":main.app_input_suspended}
		var file := FileAccess.open(output+"/unusable-action.json",FileAccess.WRITE)
		file.store_string(JSON.stringify(diagnostic,"  "))
		file.close()
	require(button != null and not button.disabled,"Fresh microstep has a usable actual action")
	var p := button.get_global_rect().get_center()
	pointer(p,false)
	for frame in range(3): await process_frame
	pointer(p,true)
	await create_timer(0.025).timeout
	pointer(p,false)
	await process_frame
func interrupted_gesture() -> void:
	progress_path = output+"/partial-gesture.json"
	await create_scene("tr")
	await fixture("feel")
	var probe: Control
	for node in nodes(main.current_art):
		if node.get_script() == Probe: probe = node
	require(probe != null,"Partial gesture has a real probe")
	var late: Callable = probe.performed.get_connections()[0].callable
	var point := probe.get_global_rect().get_center()
	pointer(point,false)
	for frame in range(3): await process_frame
	pointer(point,true)
	await create_timer(0.15).timeout
	require(probe._active and probe.progress() > 0.0 and probe.progress() < 1.0,"Actual held gesture is interrupted before completion")
	main._on_app_backgrounded()
	await create_timer(0.8).timeout
	late.call("pinch")
	require(main.game.fabric_tests.is_empty(),"Background cancels the hold before its threshold without consuming a test")
	main._on_app_foregrounded()
	await ready_ui()
	pointer(point,false)
	late.call("pinch")
	require(main.game.fabric_tests.is_empty() and main.feel_test.is_empty(),"Late release/completion cannot finish the cancelled hold")
	await tap("FeelTest_pinch")
	await tap("FeelTestApply")
	require(main.game.fabric_tests == ["pinch"],"Tap remains usable after cancelling an interrupted gesture")
	main.queue_free()
	await process_frame

func modal_checkpoint(kind: String) -> void:
	progress_path = output+"/modal-"+kind+".json"
	await create_scene("tr")
	if kind == "socks": await fixture("wash-running")
	else:
		main.game.stock.glycerin = 0
		main.game.stock.liquid_soap = 0
		main.game.coins = 0
		main.game.phase = "formula"
		main.game.stain_step = 0
		main.game.announced_rules = {"product":0,"drying":0}
		main.active_view = "game"
		main._queue_render()
		await ready_ui()
	var entry := "RecoveryEntry" if kind == "socks" else "SupplySortEntry"
	var start := "RecoveryStart" if kind == "socks" else "SupplySortStart"
	await tap(entry)
	await tap(start)
	var id: String = main.game.recovery_sock_id() if kind == "socks" else main.game.supply_sort_item()
	var target := "RecoveryChoice_" if kind == "socks" else "SupplySortChoice_"
	var stale: Callable = named(target+id).pressed.get_connections()[0].callable
	var before := full_evidence()
	main._on_app_backgrounded()
	stale.call()
	assert_state(before,"Background blocks pending small-job choice",kind+"-background")
	main._on_app_foregrounded()
	await ready_ui()
	await tap(entry)
	stale.call()
	assert_state(before,"Reopened sheet rejects the previous sheet's queued choice",kind+"-reopened")
	await tap(target+id)
	var active: Dictionary = main.game.recovery_job() if kind == "socks" else main.game.supply_sort_job()
	require(active.step == 1,"Fresh reopened sheet processes exactly one choice")
	await cycle(kind+"-active")
	await tap(entry)
	var last := Callable()
	for step in range(1,3):
		var correct: String = main.game.recovery_sock_id() if kind == "socks" else main.game.supply_sort_item()
		last = named(target+correct).pressed.get_connections()[0].callable
		await tap(target+correct)
	var paid := full_evidence()
	last.call()
	assert_state(paid,"Completed small job cannot pay twice",kind+"-paid")
	var reward := 17 if kind == "socks" else 5
	require(main.game.coins == reward,"Exactly one small-job reward is kept")
	await cycle(kind+"-paid")
	if kind == "socks":
		await tap(entry)
		await tap("RecoveryNext")
		await tap(start)
		await tap(target+main.game.recovery_sock_id())
		var correct: String = main.game.recovery_sock_id()
		var late: Callable = named(target+correct).pressed.get_connections()[0].callable
		for job in main.game.wash_queue.jobs: job.finishes_at = int(Time.get_unix_time_from_system())-1
		main._on_app_backgrounded()
		main._on_app_foregrounded()
		await ready_ui()
		late.call()
		require(main.game.phase == "dry" and main.game.recovery_job().step == 1 and main.game.coins == 17 and not main.modal_overlay.visible,"Washer finishing in background pauses the sock job without extra reward")
		await cycle("socks-washer-ended",late)
	main.queue_free()
	await process_frame

func _run() -> void:
	output = "/tmp/ll-background-resume-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	var cases := ["feel","feel-tested","formula-0","formula-1","formula-2","formula-3-0","formula-3-1","formula-3-2","prepare-0","prepare-1","prepare-2","sort","wash-group","wash-program","wash-running","dry","fold-0","fold-1","fold-2","delivery"]
	for motion in [false,true]:
		reduced = motion
		for kind in cases:
			progress_path = output + "/"+kind+("-reduced" if reduced else "-normal")+".json"
			await create_scene(current_language)
			await fixture(kind)
			var before: Button = action_button(kind)
			var old: Callable = before.pressed.get_connections()[0].callable if before != null else Callable()
			await cycle(kind+"-before",old)
			if kind == "feel": await tap("FeelTest_pinch") # Pending selection is intentionally cancelled.
			var action: Button = action_button(kind)
			var queued: Callable = action.pressed.get_connections()[0].callable if action != null else Callable()
			if kind != "wash-running":
				await raw_action(action)
				await cycle(kind+"-after",queued)
			if kind in ["feel","fold-2"]: await capture(kind+("-reduced" if reduced else "-normal"))
			else: await wait_ui(0.01)
			main.queue_free()
			await process_frame
	await interrupted_gesture()
	await modal_checkpoint("socks")
	await modal_checkpoint("supply")
	print("Background resume UI: %d checks, %d failures, %d checkpoints" % [checks,failures,rounds])
	quit(1 if failures else 0)
