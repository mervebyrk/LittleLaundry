extends "res://tools/test_other_job_motion_ui.gd"

# Run with a rendered Godot window. The first attempt in each job uses a
# cancelled or wrong gesture, followed by a valid gesture and pointer taps.
func _run() -> void:
	output = "/tmp/ll-side-job-gestures-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var wide := "--wide" in OS.get_cmdline_user_args()
	var extent := Vector2i(844, 390) if wide else Vector2i(320, 568)
	root.content_scale_size = extent
	root.size = extent
	for kind in ["socks", "packing", "buttons", "ironing", "shelf"]:
		await prepare_job(kind, wide)
		var step := int(job_state(kind).step)
		var funds: int = main.game.coins
		var goal := choice_for(kind)
		var correct_button: Control = named(button_for(kind, goal))
		require(correct_button != null, "Visible correct target for " + kind)
		var wrong_goal := incorrect_choice(kind, goal)
		var origin: Control = correct_button
		var target := correct_button.get_global_rect().get_center()
		var wrong_target := target
		match kind:
			"socks":
				target = named("SockPairSlot").get_global_rect().get_center()
				origin = named(button_for(kind, wrong_goal))
				wrong_target = target
			"packing", "shelf":
				origin = named("PackingDrag" if kind == "packing" else "ShelfDrag")
				wrong_target = named(button_for(kind, wrong_goal)).get_global_rect().get_center()
			"buttons":
				target += Vector2.DOWN * 38
				wrong_target += Vector2.DOWN * 14
			"ironing":
				target += Vector2.RIGHT * 38
				wrong_target += Vector2.RIGHT * 14
		var origin_center := origin.get_global_rect().get_center()
		await gesture(origin_center, wrong_target)
		require(int(job_state(kind).step) == step and main.game.coins == funds, "Wrong or incomplete gesture leaves job and gold untouched for " + kind)
		if kind == "socks":
			origin = named(button_for(kind, goal))
			target = named("SockPairSlot").get_global_rect().get_center()
		elif kind in ["packing", "shelf"]:
			origin = named("PackingDrag" if kind == "packing" else "ShelfDrag")
			target = named(button_for(kind, goal)).get_global_rect().get_center()
		await gesture(origin.get_global_rect().get_center(), target)
		require(int(job_state(kind).step) == step + 1, "A valid gesture commits exactly one " + kind + " step")
		await finish_motion()
		for remaining in range(step + 1, 3 if kind in ["socks", "shelf"] else int(main.game.SmallJob.total(kind))):
			await tap(button_for(kind, choice_for(kind)))
			await finish_motion()
			require(int(job_state(kind).step) == remaining + 1, "An accessible tap still advances " + kind)
		require(main.game.coins == funds + 5, "The agreed job pays once for " + kind)
		main.queue_free()
		await process_frame
	print("Side job gestures UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func prepare_job(kind: String, wide: bool) -> void:
	if kind == "shelf":
		await create_scene("en" if wide else "tr")
		main.game.coins = 0
		main.game.stock.glycerin = 0
		main._open_supply_sort()
		await tap("SupplySortStart")
		return
	if kind == "packing":
		await setup_packing(false)
	else:
		await setup_job(kind, false)
	main.settings.reduced_motion = wide
	if wide:
		main.settings.language = "en"
		main.Localization.set_language("en")
	main._open_recovery_job()
	await wait_ui()

func job_state(kind: String) -> Dictionary:
	return main.game.supply_sort_job() if kind == "shelf" else task_state(kind)

func choice_for(kind: String) -> String:
	return main.game.supply_sort_item() if kind == "shelf" else current_choice(kind)

func button_for(kind: String, choice: String) -> String:
	return "SupplySortChoice_" + choice if kind == "shelf" else control_name(kind, choice)

func incorrect_choice(kind: String, goal: String) -> String:
	var options: Array
	match kind:
		"socks": options = main.game.recovery_sock_options()
		"packing": options = main.game.SmallJob.options(main.game.customer_small_job())
		"shelf": options = ["shirt", "towel", "trousers"]
		_: return ""
	return options[1] if options[0] == goal else options[0]

func gesture(start: Vector2, finish: Vector2) -> void:
	var hover := InputEventMouseMotion.new()
	hover.position = start
	hover.global_position = start
	root.push_input(hover, true)
	await process_frame
	pointer(start, true)
	await process_frame
	var previous := start
	for step in range(1, 9):
		var point := start.lerp(finish, float(step) / 8)
		var drag := InputEventMouseMotion.new()
		drag.button_mask = MOUSE_BUTTON_MASK_LEFT
		drag.position = point
		drag.global_position = point
		drag.relative = point - previous
		root.push_input(drag, true)
		previous = point
		await process_frame
	pointer(finish, false)
	await process_frame
	await wait_ui(0.14)
