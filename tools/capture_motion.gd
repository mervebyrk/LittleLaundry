extends SceneTree

# Deterministic frames of the real gameplay animation; never touches player saves.
# Godot --path . --script tools/capture_motion.gd -- --output=/tmp/laundry-motion --motion=fold
const Main = preload("res://scenes/Main.tscn")
const FRAMES := 18

func _initialize() -> void:
	_capture.call_deferred()

func _capture() -> void:
	var output := "/tmp/laundry-motion"
	var kind := "fold"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
		elif arg.begins_with("--motion="):
			kind = arg.trim_prefix("--motion=")
	if kind not in ["rub", "fold", "sort"]:
		push_error("Expected --motion=rub, fold or sort")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(output)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(390, 844)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	var main: Control = Main.instantiate()
	main.preview_mode = true
	main.dev_tools_enabled = false
	viewport.add_child(main)
	main.runtime_timer.stop()
	main.active_view = "game"
	if kind == "rub":
		main.game.completed_orders = 3
		main.game.stain_step = main.GameState.STAIN_ACTION_TWO
		main.game.stain_progress = 70
		main.game.discovered_stains.append("oil")
	else:
		main.game.phase = kind
	main._render()
	for _frame in range(24):
		await process_frame
	var frame_index := 0
	if not await _save_frame(viewport, output, frame_index):
		quit(1)
		return
	frame_index += 1
	var steps := 3 if kind == "fold" else (2 if kind == "rub" else 1)
	for _step in range(steps):
		match kind:
			"rub": main._animate_care("rub")
			"fold":
				var garment: Dictionary = main.game.current_folding_garment()
				main._animate_fold(garment.fold[main.game.fold_step])
			"sort": main._animate_sort("white", main.task_actions.get_child(-1).get_child(0))
		main.care_motion._tween.pause()
		for frame in range(FRAMES + 1):
			# Match TRANS_SINE / EASE_IN_OUT used by the live tween.
			var progress := 0.5 - cos(PI * float(frame) / FRAMES) * 0.5
			main.care_motion._advance(progress)
			if not await _save_frame(viewport, output, frame_index):
				quit(1)
				return
			frame_index += 1
		main.care_motion.cancel()
		for _frame in range(8):
			await process_frame
		if not await _save_frame(viewport, output, frame_index):
			quit(1)
			return
		frame_index += 1
	print("Captured %d %s frames in %s" % [frame_index, kind, output])
	quit(0)

func _save_frame(viewport: SubViewport, folder: String, index: int) -> bool:
	await process_frame
	await process_frame
	var frame := viewport.get_texture().get_image()
	if frame == null:
		push_error("Motion capture needs a display-backed renderer")
		return false
	return frame.save_png(folder.path_join("frame-%03d.png" % index)) == OK
