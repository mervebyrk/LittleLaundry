extends "res://tools/test_mud_bowl_ui.gd"

const FRAME_RATE := 24.0

func _run() -> void:
	require(DisplayServer.get_name() != "headless", "Bowl motion needs a native renderer")
	var baseline := OS.get_cmdline_user_args().has("--baseline-motion")
	output = "/tmp/ll-mud-bowl-motion"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(320, 568)
	root.size = Vector2i(320, 568)
	await create_scene("tr")
	await _reach_soda(false)
	var checkpoint := Save.to_dictionary(main.game)
	await tap("MudBowlEntry")
	await capture("empty")
	await _record_action("MudBowlWater", "water", baseline)
	await capture("measured")
	await _record_action("MudBowlProduct", "paste", baseline)
	await capture("ready")
	require(main.game.mud_bowl_state().outcome == "ready" and main.game.stock.baking_soda == 3, "One real powder input settles the paste")
	if not baseline:
		await _interrupt_mix(checkpoint)
	print("Mud bowl motion UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _record_action(id: String, label: String, baseline: bool) -> void:
	var source := named(id) as Button
	require(source != null, "Visible bowl action: " + id)
	var old_art := named("MudBowlArt")
	var old_origin := old_art.get_global_rect().position
	var pos := source.get_global_rect().get_center()
	var hover := InputEventMouseMotion.new()
	hover.position = pos
	hover.global_position = pos
	root.push_input(hover, true)
	await wait_ui()
	pointer(pos, true)
	await create_timer(0.08).timeout
	var frames: Array[Image] = [rendered_frame()]
	pointer(pos, false)
	await process_frame
	await process_frame
	if not baseline:
		require(named("MudBowlArt") == old_art and old_art.is_playing(), "Same bowl surface animates through the action")
		require(source.disabled and not named("MudBowlClose").disabled, "Animation locks ingredient input while leaving the close button usable")
		require(named("MudBowlUse") == null, "Use becomes available after the animation finishes")
	for index in range(35):
		frames.append(rendered_frame())
		await create_timer(1.0 / FRAME_RATE).timeout
	if not baseline:
		require(not old_art.is_playing(), "Bowl settles at the end of the visual take")
		require(old_art.get_global_rect().position.distance_to(old_origin) <= 2.0, "Stage stays in the same place as the next action appears")
		if label == "paste":
			require(named("MudBowlUse") != null, "Settled paste can be applied")
	var dir := output.path_join(label)
	DirAccess.make_dir_recursive_absolute(dir)
	var saved := true
	for index in range(frames.size()):
		saved = frames[index].save_png(dir.path_join("%03d.png" % index)) == OK and saved
	require(saved, "Saved rendered frames: " + label)

func _interrupt_mix(checkpoint: Dictionary) -> void:
	await _restore("tr", false, checkpoint)
	await tap("MudBowlEntry")
	await tap("MudBowlWater")
	await _settle_bowl_visual()
	var product := named("MudBowlProduct") as Button
	var stale: Callable = product.pressed.get_connections()[0].callable
	await press(product)
	require(named("MudBowlArt").is_playing() and main.game.stock.baking_soda == 3, "One dose is already committed during stirring")
	await tap("MudBowlClose")
	require(not main.modal_overlay.visible, "Player can close the bowl mid-animation")
	await tap("MudBowlEntry")
	stale.call()
	require(named("MudBowlUse") != null and not named("MudBowlArt").is_playing(), "Reopened bowl presents the saved result immediately")
	require(main.game.stock.baking_soda == 3, "Interrupted visuals and an old signal never spend another dose")
