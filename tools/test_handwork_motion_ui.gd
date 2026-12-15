extends "res://tools/test_side_job_gestures_ui.gd"

func release_at(position: Vector2, start := Vector2.INF) -> void:
	var origin := position if start == Vector2.INF else start
	var hover := InputEventMouseMotion.new()
	hover.position = origin
	hover.global_position = origin
	root.push_input(hover, true)
	await process_frame
	pointer(origin, true)
	await process_frame
	if start != Vector2.INF:
		var last := origin
		for step in range(1, 9):
			var point := origin.lerp(position, step / 8.0)
			var motion := InputEventMouseMotion.new()
			motion.button_mask = MOUSE_BUTTON_MASK_LEFT
			motion.position = point
			motion.global_position = point
			motion.relative = point - last
			root.push_input(motion, true)
			last = point
			await process_frame
	pointer(position, false)

func check_flight(name: String, start: Rect2, receiver_bounds: Callable, reduced: bool) -> void:
	var carrier := main.modal_stack.find_child(name, true, false) as Node2D
	require((carrier == null) == reduced, "Moving piece follows the reduced-motion preference: " + name)
	if carrier == null:
		return
	var local_rect := Rect2(-carrier.frame_size * 0.5, carrier.frame_size)
	var initial: Rect2 = carrier.get_global_transform() * local_rect
	require(initial.get_center().distance_to(start.get_center()) < 1.0 and initial.size.distance_to(start.size) < 1.0,
		"Flight starts at the visible piece or drag preview: %s, expected %s, measured %s" % [name, start, initial])
	var moved := false
	var deadline := Time.get_ticks_msec() + 1350
	while is_instance_valid(carrier) and carrier.visible and Time.get_ticks_msec() < deadline:
		moved = moved or carrier.global_position.distance_to(start.get_center()) > 3.0
		await process_frame
	require(is_instance_valid(carrier) and not carrier.visible and moved, "Flight reaches the handoff after visible movement: " + name)
	if is_instance_valid(carrier):
		var landing: Rect2 = carrier.get_global_transform() * local_rect
		var finish: Rect2 = receiver_bounds.call()
		require(landing.get_center().distance_to(finish.get_center()) < 1.0 and landing.size.distance_to(finish.size) < 1.0,
			"Flight meets the current receiver: %s, expected %s, measured %s" % [name, finish, landing])

func prepare_new_sewing(language: String, reduced: bool) -> void:
	await create_scene(language)
	main.settings.reduced_motion = reduced
	main.game.order_seed = 135
	for chapter in range(3):
		for goal in main.game.chapters.CHAPTERS[chapter].objectives:
			main.game.chapters.debug_complete_objective(str(goal.id))
	main.game.phase = "wash"
	main.game.wash_queue.start_job(0, "white", "normal", int(Time.get_unix_time_from_system()), 900)
	main.game.ensure_customer_offer()
	for attempt in range(4):
		var offer: Dictionary = main.game.customer_offer()
		if offer.kind == "buttons":
			break
		main.game.decline_customer_offer(offer.id)
		main.game.next_customer_offer(offer.id)
	main.active_view = "game"
	main._render()
	main._open_recovery_job()
	await wait_ui()
	await tap("RecoveryStart")
	await tap("SmallJobZoom")
	require(main.game.customer_small_job().get("step") == 0, "Button selection is open through the actual offer control")

func _run() -> void:
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for reduced in [false, true]:
		var extent := Vector2i(844, 390) if reduced else Vector2i(320, 568)
		var language := "en" if reduced else "tr"
		root.content_scale_size = extent
		root.size = extent
		await prepare_new_sewing(language, reduced)
		var button := named("SmallJobChoice_four_holes")
		var source: Control = button.find_child("SmallJobParcelArt", true, false)
		var fabric := named("SmallJobArt")
		var start: Rect2 = source.sewing_button_global_rect()
		await release_at(button.get_global_rect().get_center())
		require(main.game.customer_small_job().step == 1, "Button choice advances the model once before motion")
		await check_flight("SewingButtonFlight", start, fabric.sewing_button_global_rect, reduced)
		require(fabric.work_progress == 1.0, "The button is drawn on the fabric at the handoff")
		await finish_motion()
		var sewing := named("SmallJobArt")
		var first: Vector2 = sewing.sewing_hole(0, 0)
		var second: Vector2 = sewing.sewing_hole(0, 1)
		require(sewing._stitch_needle_pose(first, second, 0.18).tip.is_equal_approx(first), "Needle meets the opening hole")
		require(sewing._stitch_needle_pose(first, second, 0.62).tip.is_equal_approx(second), "Needle enters the receiving hole")
		require(is_zero_approx(sewing._stitch_needle_pose(first, second, 0.9).visible), "Needle clears the frame before the taut stitch settles")
		main.queue_free()
		await process_frame

		await prepare_job("shelf", reduced)
		main.settings.reduced_motion = reduced
		for step in range(2):
			await wait_ui(0.12)
			var piece: String = main.game.supply_sort_item()
			var shelf := named("SupplySortChoice_" + piece)
			var folded := named("ShelfSourceArt")
			var cubby: Control = shelf.find_child("ShelfTargetArt", true, false)
			var point := shelf.get_global_rect().get_center()
			if step == 1:
				point += Vector2(shelf.size.x * 0.22, 6)
				start = folded.drag_piece_rect(piece, point)
				await release_at(point, folded.get_global_rect().get_center())
			else:
				start = folded.garment_global_rect()
				await release_at(point)
			require(main.game.supply_sort_job().step == step + 1 and main.game.coins == 0, "A tap or drop accepts one item without early payment")
			await check_flight("ShelfFlight", start, cubby.garment_global_rect, reduced)
			require(cubby.occupied, "Finished motion hands the piece to the cubby")
			await finish_motion()
		await fast_tap("SupplySortChoice_" + main.game.supply_sort_item())
		await finish_motion()
		require(main.game.supply_sort_job().status == "completed" and main.game.coins == 5,
			"Completing all visible placements pays once")
		main.queue_free()
		await process_frame
	print("Handwork motion UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
