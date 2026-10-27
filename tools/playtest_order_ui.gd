extends SceneTree
# Drives the actual controls and garment gesture handlers through one order.
# preview_mode isolates saves; the first wash runs its real 15-second timer.
var main: Control
var viewport: SubViewport
var failures := 0
var actions: Array[String] = []
var capture_dir := ""
func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--captures="): capture_dir = arg.trim_prefix("--captures=")
	_run.call_deferred()
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func settle() -> void:
	while is_instance_valid(main) and main.care_motion.busy: await process_frame
	for frame in range(8): await process_frame
	if main.modal_overlay.visible and main.modal_stack.find_child("RuleNoticeTitle", true, false) != null:
		var acknowledge := find_text(main.modal_stack, "Anladım")
		if acknowledge != null:
			actions.append("Acknowledge life rule")
			acknowledge.pressed.emit()
			for frame in range(8): await process_frame
func press(button: Button, description: String) -> bool:
	if button == null or button.disabled:
		check(false, "Missing/enabled control: " + description)
		return false
	actions.append(description)
	button.pressed.emit()
	await settle()
	return true
func find_text(node: Node, text: String) -> Button:
	if node is Button:
		if node.text == text: return node
		for label in node.find_children("*", "Label", true, false):
			if label.text == text: return node
	for child in node.get_children():
		var found := find_text(child, text)
		if found != null: return found
	return null
func named(node: Node, name: String) -> Button:
	return node.find_child(name, true, false) as Button
func primary() -> Button:
	for child in main.task_actions.get_children():
		if child is Button: return child
	return null
func save_frame(name: String) -> void:
	if capture_dir.is_empty(): return
	for frame in range(3): await process_frame
	await RenderingServer.frame_post_draw
	var image := viewport.get_texture().get_image()
	check(not image.is_empty(), "Playthrough needs a display-backed renderer")
	if not image.is_empty():
		DirAccess.make_dir_recursive_absolute(capture_dir)
		check(image.save_png(capture_dir.path_join(name + ".png")) == OK, "Save " + name)
func _run() -> void:
	viewport = SubViewport.new()
	viewport.size = Vector2i(390,844)
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(viewport)
	main = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.auto_demo = false
	main.dev_tools_enabled = false
	viewport.add_child(main)
	main.settings.reduced_motion = true
	main.care_motion.duration_scale = 0.06
	await settle()
	var initial_coins: int = main.game.coins
	var initial_stock: Dictionary = main.game.stock.duplicate()
	check(main.game.completed_orders == 0 and main.game.phase == "feel", "Start with a real fresh player order")
	await save_frame("01-home")
	if not await press(named(main,"HomeStart"), "Start order"): quit(1); return
	await save_frame("02-feel")
	if not await press(named(main,"FeelTest_pinch"), "Choose fabric pinch"): quit(1); return
	var probe: Control
	for child in main.current_art.get_children():
		if child.get_script() == load("res://scripts/fabric_probe.gd"): probe = child
	check(probe != null, "Pinch creates the real garment gesture control")
	if probe == null: quit(1); return
	var touch := InputEventScreenTouch.new()
	touch.position = probe.size*.5; touch.pressed = true; touch.index = 0
	probe._gui_input(touch)
	# Wait for the control's real hold timer; do not set fabric test state.
	await create_timer(.72).timeout
	await settle()
	main.back_button.pressed.emit()
	await settle()
	check(named(main,"HomeStart").text == "Kaldığın yerden devam et", "A partly tested first garment must resume, not restart")
	await press(named(main,"HomeStart"), "Resume the same fabric test")
	check(main.game.fabric_tests.has("pinch"), "Home round-trip preserves the fabric result")
	await press(find_text(main.task_actions, "Pamuk"), "Identify cotton")
	check(main.game.phase == "formula", "Fabric identification opens care")
	await save_frame("03-care")
	for move in range(12):
		if main.game.stain_step == main.GameState.STAIN_COMPLETE: break
		var stain: Dictionary = main.game.current_stain()
		if main.game.stain_step in [main.GameState.STAIN_PRODUCT_ONE, main.GameState.STAIN_PRODUCT_TWO]:
			await press(primary(), "Open product picker")
			var needed: String = stain.product_one if main.game.stain_step == main.GameState.STAIN_PRODUCT_ONE else stain.product_two
			var tile := named(main.product_sheet, "SheetProduct_"+needed)
			if tile == null:
				# Product tiles expose their catalog identity in metadata/name.
				for node in main.product_sheet.find_children("*", "Button", true, false):
					if str(node.name).ends_with(needed): tile = node; break
			if tile == null: check(false,"No product tile for "+needed); quit(1); return
			await press(tile, "Select "+needed)
			await press(named(main.product_sheet,"SheetApplyProduct"), "Apply one dose")
		else:
			var id: String = stain.action_one if main.game.stain_step == main.GameState.STAIN_ACTION_ONE else stain.action_two
			var action := named(main.task_actions,"Move_"+id)
			await press(action if action != null else primary(), "Care motion "+id)
	check(main.game.stain_step == main.GameState.STAIN_COMPLETE, "Actual repeated care completes")
	await save_frame("04-care-result")
	await press(primary(), "Prepare clean garment")
	for step in range(8):
		if main.game.phase != "prepare": break
		await press(primary(), "Preparation task")
	check(main.game.phase == "sort", "Preparation reaches sorting")
	await save_frame("05-sort")
	await press(find_text(main.task_actions,"Beyazlar"), "Sort into white basket")
	check(main.game.phase == "wash", "Sorted order reaches machine")
	await press(find_text(main.task_actions,"Beyazlar"), "Select white load")
	var normal: Button
	for button in main.task_actions.find_children("*","Button",true,false):
		for label in button.find_children("*","Label",true,false):
			if label.text == "Normal": normal = button
	await press(normal, "Start normal program")
	check(main.game.wash_queue.running_count(int(Time.get_unix_time_from_system())) == 1, "One real washer starts")
	await save_frame("06-washing")
	# Real first-order timer (15 seconds). No clock or queue-state mutation.
	for second in range(20):
		if main.game.phase != "wash": break
		await create_timer(1).timeout
	await settle()
	check(main.game.phase == "dry", "Live timer advances to drying")
	await save_frame("07-dry")
	await press(find_text(main.task_actions,"Güneşte as"), "Hang cotton in sunlight")
	check(main.game.phase == "fold", "Correct drying opens folding")
	await save_frame("08-fold")
	for fold in range(3):
		var garment: Dictionary = main.game.current_folding_garment()
		var direction: String = garment.fold[main.game.fold_step]
		var pad: Control
		for child in main.content.get_children():
			if child.get_script() == load("res://scripts/swipe_pad.gd"): pad = child
		check(pad != null, "Actual fold gesture pad exists")
		if pad == null: quit(1); return
		var start := InputEventScreenTouch.new()
		start.position = pad.size*.5;start.pressed = true;start.index = 0
		pad._gui_input(start)
		var end := InputEventScreenTouch.new()
		end.position = start.position + {"left":Vector2(-60,0),"right":Vector2(60,0),"up":Vector2(0,-60)}[direction]
		end.pressed = false;end.index = 0
		pad._gui_input(end)
		actions.append("Swipe fold "+direction)
		await settle()
	check(main.game.phase == "delivery" and main.game.completed_orders == 1, "Swipes deliver the first order")
	check(main.game.order_percent() == 100 and main.game.hearts == 5, "Correct UI play preserves full quality and lives")
	check(main.game.last_payment > 0 and main.game.coins == initial_coins + main.game.last_payment, "Receipt pays exactly once")
	check(main.game.stock.glycerin == initial_stock.glycerin-1 and main.game.stock.liquid_soap == initial_stock.liquid_soap-1, "Full UI care consumes exactly its two product doses")
	await save_frame("09-delivery")
	print("PLAYTHROUGH ACTIONS: ", JSON.stringify(actions))
	print("PASS: UI order from fresh home through real fabric hold, product buttons, care repeats, prepare, sort, real wash timer, dry and three touch swipes to paid delivery" if failures == 0 else "FAIL: %d UI playthrough checks" % failures)
	quit(0 if failures == 0 else 1)
