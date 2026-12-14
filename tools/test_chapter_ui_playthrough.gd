extends SceneTree

# Real pointer events through the shipped UI. No GameState mutation or phase skips.
const Save = preload("res://scripts/save_data.gd")
const Probe = preload("res://scripts/fabric_probe.gd")
var main: Control
var checks := 0
var output := "/tmp/ll-chapter-playthrough"

func _initialize() -> void:
	if DisplayServer.get_name() != "headless" and not OS.get_cmdline_user_args().has("--foreground-ui"):
		root.set_flag(Window.FLAG_NO_FOCUS, true)
	_run.call_deferred()

func require(value: bool, message: String) -> void:
	if not value:
		push_error(message)
		quit(1)
		assert(value, message)
	checks += 1
	print("PASS: ", message)

func wait_ui(seconds: float = 0.6) -> void:
	await create_timer(seconds).timeout
	for _frame in range(3):
		await process_frame

func nodes(node: Node) -> Array[Node]:
	var result: Array[Node] = [node]
	for child in node.get_children():
		result.append_array(nodes(child))
	return result

func contains_text(node: Node, text: String) -> bool:
	for child in nodes(node):
		if child is Label and child.text == text:
			return true
	return false

func find_button(text: String) -> Button:
	for node in nodes(main):
		if node is Button and node.is_visible_in_tree() and not node.disabled:
			if node.text == text or node.accessibility_name == text or node.text.begins_with(text + " ·") or contains_text(node, text):
				return node
	return null

func pointer(position: Vector2, pressed: bool) -> void:
	var motion := InputEventMouseMotion.new()
	motion.position = position
	motion.global_position = position
	root.push_input(motion, true)
	var event := InputEventMouseButton.new()
	event.position = position
	event.global_position = position
	event.button_index = MOUSE_BUTTON_LEFT
	event.pressed = pressed
	root.push_input(event, true)

func press(control: Control, hold: float = 0.08) -> void:
	var parent := control.get_parent()
	while parent != null:
		if parent is ScrollContainer:
			parent.ensure_control_visible(control)
		parent = parent.get_parent()
	await wait_ui(0.15)
	var position := control.get_global_rect().get_center()
	# Native macOS input needs a settled hover frame before the press; otherwise a
	# recycled/scrolling target can receive a stale click.
	var motion := InputEventMouseMotion.new()
	motion.position = position
	motion.global_position = position
	root.push_input(motion, true)
	for _frame in range(3):
		await process_frame
	pointer(position, true)
	await create_timer(hold).timeout
	pointer(position, false)
	await wait_ui()

func click(text: String) -> void:
	while main.care_motion.busy or main.view_transitioning:
		await wait_ui(0.1)
	var button: Button
	for _attempt in range(80):
		button = find_button(text)
		if button != null:
			break
		await wait_ui(0.2)
	require(button != null, "UI button: " + text)
	await press(button)

func _focus_native_window() -> void:
	if OS.get_cmdline_user_args().has("--foreground-ui") and DisplayServer.get_name() != "headless":
		if OS.get_name() == "macOS":
			OS.execute("/usr/bin/osascript", PackedStringArray(["-e", 'tell application id "org.godotengine.godot" to activate']))
		root.move_to_foreground()
	await wait_ui(0.2)

func rendered_frame() -> Image:
	# An occluded window may stop scheduling frames on macOS.
	RenderingServer.force_draw(false)
	return root.get_texture().get_image()

func capture(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		print("SKIP render: ", name)
		return
	await process_frame
	var picture := rendered_frame()
	require(picture != null and not picture.is_empty(), "Rendered viewport: " + name)
	if picture != null and not picture.is_empty():
		require(picture.save_png(output.path_join(name + ".png")) == OK, "Screenshot saved: " + name)

func resume_saved_session() -> void:
	var expected_phase: String = main.game.phase
	var expected_id: String = main.game.order_job_id
	var expected_coins: int = main.game.coins
	var path := output + "/migration-playthrough.json"
	require(Save.save_to_disk(main.game, path), "Atomic disk checkpoint during UI play")
	main.queue_free()
	await process_frame
	main = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.preview_language = "tr"
	main.dev_tools_enabled = false
	root.add_child(main)
	require(Save.load_from_disk(main.game, path), "Disk load into fresh game scene")
	main._queue_render()
	await wait_ui(0.8)
	require(main.game.order_job_id == expected_id and main.game.coins == expected_coins, "Restart keeps job identity and gold")
	require(main.game.phase == expected_phase, "Restart keeps current work stage")
	await press(main.find_child("HomeStart",true,false))

func check_migration_notices() -> void:
	var legacy: Dictionary = Save.to_dictionary(main.game)
	legacy.version = 7
	legacy.completed_orders = 15
	legacy.coins = 777
	for key in ["order_job_id", "order_chapter_id", "order_objective_id", "order_care", "chapters", "delivered_order_ids", "permanent_unlocks", "migration_info", "extensions"]:
		legacy.erase(key)
	var path := output + "/legacy-v7.json"
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(legacy))
	file = null
	main.queue_free()
	await process_frame
	main = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.preview_language = "tr"
	main.dev_tools_enabled = false
	root.add_child(main)
	require(Save.load_from_disk(main.game, path), "Legacy v7 loaded into real home scene")
	main._queue_render()
	await wait_ui(0.8)
	await press(main.settings_button)
	require(main.active_view == "settings", "Legacy options open through Settings")
	require(contains_text(main, "Eski içerik hakların korundu. Bölüm hedefleri zorunlu değil."), "Legacy access exception is visible in Settings")
	require(main.game.coins == 777 and main.game.chapters.available("products").size() == 10 and main.game.chapter_summary().index == 0, "Legacy money/access survive without inventing completed goals")
	await capture("05-legacy-access")
	var active_job: String = main.game.order_job_id
	await click("Bölüm hedeflerini takip et")
	require(not main.game.legacy_free_play and main.game.order_job_id == active_job, "Legacy player can opt into goals without replacing basket")
	await click("Eski içeriklerle serbest oyna")
	require(main.game.legacy_free_play and main.game.order_job_id == active_job, "Legacy player can choose free play without losing access")
	var future: Dictionary = Save.to_dictionary(main.game)
	future.version = 999
	file = FileAccess.open(path, FileAccess.WRITE)
	file.store_string(JSON.stringify(future))
	file = null
	require(not Save.load_from_disk(main.game, path), "Future-version file rejected")
	main._queue_render()
	await wait_ui(0.6)
	require(contains_text(main, main.game.save_warning), "Protected-save warning is visible")
	await capture("06-save-protected")

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(output)
	var viewport := Vector2i(390, 844)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = viewport
	root.size = viewport
	main = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.preview_language = "tr"
	main.dev_tools_enabled = false
	root.add_child(main)
	await wait_ui(1.0)
	require(main.game.chapter_summary().index == 0, "First chapter starts locked at 0/1")
	require(contains_text(main, "1 · 0/1"), "Home chapter shortcut shows current chapter and objective count")
	await capture("01-home")
	await click("Oynamaya başla")
	require(main.active_view == "game", "Home button opened gameplay")
	await click("Sık")
	var probe: Control
	for node in nodes(main):
		if node.get_script() == Probe:
			probe = node
	require(probe != null, "Fabric probe present")
	await press(probe, 0.85)
	require(main.game.fabric_tests.has("pinch"), "Real hold completed fabric test")
	await click("Pamuk")
	await click("Şimdi sen dene")
	await click("Anladım")
	await click("Gliserin")
	await click("Uygula · 1 doz")
	require(contains_text(main, "Süre temsili; beklemeden dokunabilirsin."), "Care explains that the recipe time is illustrative")
	await capture("02a-recipe-time")
	await click("Yumuşat")
	require(main.game.stain_step == main.game.STAIN_PRODUCT_TWO, "Softening advances without a countdown")
	await click("Sıvı sabun")
	await click("Uygula · 1 doz")
	for _repeat in range(3):
		await click("Tamponla")
	require(main.game.chapter_summary().index == 0, "Cleaning alone does not unlock chapter")
	await click("Hazırla")
	for label in ["Cepleri boşalt", "Düğmeleri kapat", "Ters çevir", "Beyazlar", "Beyazlar", "Normal"]:
		await click(label)
	require(main.countdowns.size() == 1, "Running load has one countdown on the work screen")
	await capture("02-washing")
	await resume_saved_session()
	for _second in range(25):
		if main.game.phase == "dry":
			break
		await wait_ui(1.0)
	require(main.game.phase == "dry", "Real machine timer completed")
	await click("Anladım")
	await click("Güneşte as")
	for label in ["Sola katla", "Sağa katla", "Yukarı katla"]:
		await click(label)
	require(main.game.phase == "delivery", "Final fold delivered order")
	require(main.game.chapter_summary().index == 1, "Real delivery unlocked chapter 2")
	require(main.game.coins == 42 and main.game.completed_orders == 1, "Delivery paid 30 gold once")
	require(main._chapter_progress_text().contains("0/3"), "Result shows new chapter goals 0/3")
	while main.care_motion.busy or main.view_transitioning:
		await wait_ui(0.1)
	await wait_ui(0.5)
	require(contains_text(main, "Yeni bölüm açıldı!"), "Rendered receipt announces chapter unlock")
	await capture("03-chapter-unlocked")
	var wallet: int = main.game.coins
	await press(main.find_child("ReceiptEconomy",true,false))
	require(is_equal_approx(main.game.order_economy_receipt().cost,30.0/4+20.0/6),"Real UI consumption retains exact fractional cost")
	require(contains_text(main,"10,83 altın") and contains_text(main,"19,17 altın"),"Optional receipt shows rounded cost and net only at display")
	require(main.game.coins == wallet,"Opening earnings details never charges the wallet")
	await capture("03b-earnings-details")
	await click("Kapat")
	await resume_saved_session()
	require(main.game.chapter_summary().index == 1, "Restart after payment retains unlocked chapter")
	await click("Devam et")
	require(main.game.pending_chapter_notice().is_empty(), "Chapter opening acknowledgement survives separately from payment")
	require(main.game.chapter_summary().index == 1 and main.game.coins == 42, "Next order preserves chapter without paying twice")
	require(main.game.order_objective_id == "oil_delivery", "Next visible order guarantees the missing oil objective")
	require(main.game.current_stain().id == "oil" and main.game.current_stain().variant == "cotton", "Next care table contains the guaranteed oil recipe")
	for garment in main.game.order_garments:
		require(main.game.chapters.available("garments").has(garment), "Next order has no locked garment")
	await wait_ui(0.5)
	await capture("04-guaranteed-next-order")
	# Exercise the approved policy after a real delivery/reset, not a phase skip.
	await click("Talk pudrası al · 18 altın")
	if main.demo_overlay.visible:
		await click("Şimdi sen dene")
	# Distractors are seed-dependent. Use an owned, visible wrong option rather
	# than assuming soap is offered; the dedicated policy suite covers all cases.
	var wrong_id := ""
	for id in main.game.formula_product_options():
		if id != main.game.current_stain().product_one and main.game.stock[id] > 0:
			wrong_id = id
			break
	if not wrong_id.is_empty():
		var wrong: Control = main.find_child("ProductTile_"+wrong_id,true,false)
		var stock_before: int = main.game.stock[wrong_id]
		require(wrong != null and wrong.is_visible_in_tree(),"Second real order offers the chosen owned distractor")
		await press(wrong)
		await click("Uygula · 1 doz")
		require(main.game.hearts == 5 and main.game.order_lives_lost == 0,"A harmless wrong dose after a real previous order costs no life")
		require(main.game.stock[wrong_id] == stock_before-1 and main.game.piece_quality[main.game.stained_piece()] == 95 and main.game.coins == 24,"Second-order mistake spends one dose/quality, not extra wallet gold")
		await capture("04b-second-order-wrong-product")
		await resume_saved_session()
		require(main.game.hearts == 5 and main.game.stock[wrong_id] == stock_before-1,"Real second-order restart keeps the corrected life/dose state")
	else:
		print("SKIP optional second-order mistake: no owned distractor in this generated tray; mandatory policy suite is separate")
	await check_migration_notices()
	print("PASS: actual UI chapter playthrough; checks=", checks, "; display=", DisplayServer.get_name())
	main.queue_free()
	await process_frame
	quit(0)
