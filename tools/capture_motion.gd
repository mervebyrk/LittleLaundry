extends SceneTree

# Deterministic frames of the real gameplay animation; never touches player saves.
# Godot --path . --script tools/capture_motion.gd -- --output=/tmp/laundry-motion --motion=fold
const Main = preload("res://scenes/Main.tscn")
const Design = preload("res://scripts/design_tokens.gd")
const FRAMES := 18
const HOME_FRAMES := 30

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
	if kind not in ["rub", "fold", "sort", "home"]:
		push_error("Expected --motion=rub, fold, sort or home")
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
	main.active_view = "home" if kind == "home" else "game"
	if kind == "rub":
		main.game.completed_orders = 3
		main.game.stain_step = main.GameState.STAIN_ACTION_TWO
		main.game.stain_progress = 70
		main.game.discovered_stains.append("oil")
	elif kind == "home":
		main.game.phase = "wash"
		main.game.select_wash_group("white")
		main.game.run_wash_program("normal")
	else:
		main.game.phase = kind
	main._render()
	for _frame in range(24):
		await process_frame
	if kind == "home":
		var room: Control = main.content.get_node("HomeRoom")
		room.motion_enabled = true
		for frame in range(HOME_FRAMES + 1):
			room._ambient_time = Design.MOTION_AMBIENT_CYCLE * float(frame) / HOME_FRAMES
			room.queue_redraw()
			if not await _save_frame(viewport, output, frame):
				quit(1)
				return
		print("Captured %d home ambient frames in %s" % [HOME_FRAMES + 1, output])
		quit(0)
		return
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
			var linear := float(frame) / FRAMES
			# Rub remains tactile/symmetric. Moving objects use the same weighted
			# TRANS_QUAD / EASE_OUT curve as the live animation.
			var progress := 0.5 - cos(PI * linear) * 0.5 if kind == "rub" else 1.0 - pow(1.0 - linear, 2.0)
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
