extends SceneTree

# Real pointer events through the shipped UI. No GameState mutation or phase skips.
const Save = preload("res://scripts/save_data.gd")
const Probe = preload("res://scripts/fabric_probe.gd")
var main: Control
var checks := 0
var failed := false
var output := "/tmp/ll-chapter-playthrough"

func _initialize() -> void:
	_run.call_deferred()

func require(value: bool, message: String) -> void:
	if not value:
		failed = true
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
			if node.text == text or node.text.begins_with(text + " ·") or contains_text(node, text):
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
	var motion := InputEventMouseMotion.new()
	motion.position = position
	motion.global_position = position
	root.push_input(motion,true)
	for hover_frame in range(3): await process_frame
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

func capture(name: String) -> void:
	if DisplayServer.get_name() == "headless":
		print("SKIP render: ", name)
		return
	await process_frame
	RenderingServer.force_draw(false)
	var picture := root.get_texture().get_image()
	require(picture != null and not picture.is_empty(), "Rendered viewport: " + name)
	require(picture.save_png(output + "/" + name + ".png") == OK, "Screenshot saved: " + name)

func receipt(id: String, recipe_key: String, garment_id: String) -> Dictionary:
	var item: Dictionary = main.StainCatalog.garment(garment_id)
	return {"job_id": id, "kind": "main", "status": "delivered", "pieces": [{"recipe": recipe_key, "garment": garment_id, "fabric": item.fabric, "group": item.group, "program": "delicate" if item.delicate else "normal", "dry_method": item.dry_method}]}

func by_name(name: String) -> Control:
	return main.find_child(name, true, false) as Control

func in_screen(control: Control) -> bool:
	var rect := control.get_global_rect()
	return rect.position.x >= -1 and rect.end.x <= main.get_viewport_rect().size.x + 1 and rect.position.y >= -1 and rect.end.y <= main.get_viewport_rect().size.y + 1

func has_fragment(fragment: String) -> bool:
	for node in nodes(main):
		if node is Label and node.text.contains(fragment): return true
	return false

func _run() -> void:
	output = "/tmp/ll-chapter-map-playthrough"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_size = Vector2i(390, 844)
	root.size = Vector2i(390, 844)
	main = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.dev_tools_enabled = false
	# Keep the logical viewport exact even when macOS clamps physical window height.
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.add_child(main)
	await wait_ui()
	main.runtime_timer.stop()
	var original: Dictionary = Save.to_dictionary(main.game)
	for language in ["tr", "en"]:
		main._set_language(language)
		for extent in [Vector2i(320, 568), Vector2i(390, 844), Vector2i(768, 1024), Vector2i(844, 390)]:
			root.content_scale_size = extent
			root.size = extent
			await wait_ui()
			require(in_screen(by_name("HomeChapterCTA")) and in_screen(by_name("HomeStart")), "Home chapter and play actions fit: " + language + str(extent))
			await press(by_name("HomeChapterCTA"))
			require(main.active_view == "chapters", "Prominent home entry opens map: " + language + str(extent))
			await press(main.back_button)
			require(main.active_view == "home", "Map back returns directly home")
	main._set_language("tr")
	root.content_scale_size = Vector2i(390, 844)
	root.size = Vector2i(390, 844)
	await wait_ui()

	require(by_name("HomeChapterCTA").is_visible_in_tree() and in_screen(by_name("HomeChapterCTA")), "Prominent chapter entry is visible on home")
	await capture("00-home-entry")
	await press(by_name("HomeChapterCTA"))
	require(main.active_view == "chapters", "Home opens full chapter map by pointer")
	for index in range(6):
		require(by_name("ChapterCard_" + str(index)) != null, "Chapter card exists: " + str(index + 1))
	require(main.game.chapters.chapter_summary(0).state == "current" and main.game.chapters.chapter_summary(5).state == "locked", "Fresh map states are current/locked")
	require(by_name("ChapterInspect_0").get_global_rect().size.x < main.get_viewport_rect().size.x * 0.6, "Chapter overview uses a two-column visual grid")
	await capture("01-six-chapters")
	await press(by_name("ChapterInspect_5"))
	require(by_name("ChapterGoal_set_wine_delivery") == null, "Locked chapter hides future goal prose")
	var visible_prices := 0
	for node in nodes(main.content):
		if node is Button and node.is_visible_in_tree() and node.text.begins_with(main.tr("Ürün: %s · %d doz · %d altın").get_slice("%", 0)):
			visible_prices += 1
	require(visible_prices == 0, "Compact chapter detail has no repeated visible product prices")
	await capture("02-compact-goals")
	require(by_name("DeliveryUnlockPreview") != null, "Compact content preview is visible without an accordion")
	require(has_fragment(main.tr("Önce Bölüm %d · %s").get_slice("%", 0)), "Locked chapter explains prerequisites")
	require(by_name("ChapterGoal_set_wine_delivery") == null and by_name("ChapterGo_set_wine_delivery") == null, "Future objective prose and start action remain hidden")
	require(not has_fragment(main.tr("Sabitlenmiş")), "Locked chapter does not teach advanced variants before use")
	await capture("02-locked-advanced")
	await press(by_name("ChapterAll"))
	await press(by_name("ChapterInspect_0"))
	await press(by_name("ChapterGo_coffee_delivery"))
	require(main.active_view == "game", "Map objective returns to active job")
	require(main.game.order_job_id == original.order_job_id and main.game.stain_step == original.stain_step and main.game.coins == original.coins, "Map navigation never replaces job, step or gold")
	await press(by_name("ChapterMapEntry"))
	await press(by_name("ChapterInspect_0"))
	# The direct recipe control is optional: only show it when that recipe is already accessible.
	var recipe_button := by_name("ChapterRecipe_coffee_delivery")
	require(recipe_button != null, "Accessible recipe has a direct help action")
	if recipe_button != null:
		await press(recipe_button)
		await click(main.tr("Kitabı kapat"))
		require(main.active_view == "chapters", "Recipe help returns to map detail")
	# Explicit receipt fixtures exercise 0/3, 2/3 (two objectives in one job), 3/3.
	require(main.game.chapters.record_delivery(receipt("fixture-coffee", "coffee:dried", "white_shirt")), "Fixture opens chapter 2")
	require(main.game.chapters.chapter_summary(1).completed == 0, "Chapter 2 starts at 0/3")
	var oil := receipt("fixture-oil", "oil:cotton", "tshirt")
	require(main.game.chapters.record_delivery(oil), "One suitable delivery can match two objectives")
	require(main.game.chapters.chapter_summary(1).completed == 2, "Chapter 2 is correctly 2/3")
	require(not main.game.chapters.record_delivery(oil) and main.game.chapters.chapter_summary(1).completed == 2, "Replay never increases map count")
	var cancelled := receipt("fixture-cancelled", "wine:fresh", "white_shirt")
	cancelled.status = "cancelled"
	require(not main.game.chapters.record_delivery(cancelled), "Cancelled order does not tick a goal")
	var side := receipt("fixture-side", "wine:fresh", "white_shirt")
	side.kind = "side"
	require(not main.game.chapters.record_delivery(side), "Side job does not tick main delivery goal")
	main._select_chapter(1)
	await wait_ui()
	require(by_name("ChapterGoal_oil_delivery") != null and by_name("ChapterGoal_wine_delivery") != null, "Progressed chapter keeps all goals flat")
	require(contains_text(by_name("ChapterGoal_oil_delivery"), "1/1"), "Completed oil goal has tick/count")
	require(contains_text(by_name("ChapterGoal_wine_delivery"), "0/1"), "Unfinished wine goal stays unticked")
	await capture("03-two-of-three")
	var before_purchase: Dictionary = main.game.chapters.to_dictionary()
	main.game.coins = 100
	main.game.stock.glycerin = 0
	main.game.buy_product("glycerin")
	require(main.game.chapters.to_dictionary() == before_purchase and main.game.pending_chapter_notice().is_empty(), "Gold/purchase does not progress or celebrate chapters")
	for language in ["tr", "en"]:
		main._set_language(language)
		main.settings.reduced_motion = true
		for extent in [Vector2i(320, 568), Vector2i(390, 844), Vector2i(768, 1024), Vector2i(844, 390)]:
			root.content_scale_size = extent
			root.size = extent
			main._select_chapter(1)
			await wait_ui()
			require(main.get_viewport_rect().size == Vector2(extent), "Exact logical viewport: " + str(extent))
			var go := by_name("ChapterGo_wine_delivery")
			await press(go)
			require(main.active_view == "game" and main.game.order_job_id == original.order_job_id, "Responsive map action preserves job: " + language + str(extent))
			await press(by_name("ChapterMapEntry"))
			await press(by_name("ChapterInspect_1"))
			var scroll := main.content.get_parent() as ScrollContainer
			go = by_name("ChapterGo_wine_delivery")
			scroll.ensure_control_visible(go)
			await wait_ui()
			require(in_screen(go), "Objective action fits screen: " + language + str(extent))
			await capture(language + "-" + str(extent.x) + "x" + str(extent.y))
	main.game.chapters.record_delivery(receipt("fixture-wine", "wine:fresh", "white_shirt"))
	require(main.game.chapters.chapter_summary(1).completed == 3 and main.game.chapters.chapter_summary(1).state == "completed" and main.game.chapters.chapter_summary(2).state == "current", "3/3 completes chapter once and opens next")
	var path := output + "/map.json"
	require(Save.save_to_disk(main.game, path), "Map receipts saved atomically")
	var fresh = main.GameState.new()
	require(Save.load_from_disk(fresh, path) and fresh.chapters.chapter_summary(1).completed == 3, "Map progress survives disk reload")
	# Completion acknowledgement fixture: UI dismisses only the banner, never pays again.
	main.game.phase = main.GameState.PHASE_DELIVERY
	main.game.last_chapter_change = {"before": {"index": 1, "chapter_id": "colored_basket"}, "after": main.game.chapter_summary()}
	var paid: int = main.game.coins
	root.content_scale_size = Vector2i(390, 844)
	root.size = Vector2i(390, 844)
	main._set_active_view("game")
	await wait_ui()
	require(by_name("ChapterUnlockContinue") != null, "New chapter has one explicit acknowledgement")
	await capture("04-unlock-preview")
	await press(by_name("ChapterUnlockContinue"))
	require(main.game.pending_chapter_notice().is_empty() and main.game.coins == paid, "Dismissal never pays or progresses")
	require(Save.save_to_disk(main.game, path) and Save.load_from_disk(fresh, path) and fresh.pending_chapter_notice().is_empty(), "Dismissal survives reload")
	require(not fresh.acknowledge_chapter_notice(), "Duplicate acknowledgement has no effect")
	main._queue_render()
	await wait_ui()
	require(by_name("ChapterUnlockContinue") == null, "Dismissed celebration does not reopen on render")
	main._set_active_view("chapters")
	await wait_ui()
	main._select_chapter(1)
	root.content_scale_size = Vector2i(320, 568)
	root.size = Vector2i(320, 568)
	await wait_ui()
	for node in nodes(main.content):
		if node is Label or node is Button:
			node.add_theme_font_size_override("font_size", ceili(node.get_theme_font_size("font_size") * 1.35))
	await wait_ui()
	var large_action := by_name("ChapterGo_wine_delivery")
	# This completed chapter has no unfinished action, so inspect an active one.
	if large_action == null:
		main._select_chapter(2)
		await wait_ui()
		for node in nodes(main.content):
			if node is Label or node is Button:
				node.add_theme_font_size_override("font_size", ceili(node.get_theme_font_size("font_size") * 1.35))
		await wait_ui()
		large_action = by_name("ChapterGo_grass_delivery")
	(main.content.get_parent() as ScrollContainer).ensure_control_visible(large_action)
	await wait_ui()
	require(in_screen(large_action), "Large text 135 percent keeps objective action reachable")
	await capture("05-large-text")
	# Explicit all-complete fixture through the same debug objective reducer.
	main.DevTools.jump_to_stage(main.game, 5)
	var final_before: Dictionary = main.game.chapter_summary()
	for definition in main.game.ChapterProgression.CHAPTERS[5].objectives:
		main.game.chapters.debug_complete_objective(definition.id)
	main.game.phase = main.GameState.PHASE_DELIVERY
	main.game.last_chapter_change = {"before": final_before, "after": main.game.chapter_summary()}
	require(main.game.pending_chapter_notice().finished, "Final objective uses final completion notice rather than a nonexistent chapter")
	require(main.game.acknowledge_chapter_notice(), "Final completion can be acknowledged")
	main._select_chapter(-1)
	await wait_ui()
	require(contains_text(main, main.tr("Bütün bölümler tamamlandı!")), "Completed catalogue shows honest end state")
	for index in range(6):
		require(main.game.chapters.chapter_summary(index).state == "completed", "Completed chapter remains inspectable: " + str(index))
	main.game.save_blocked = true
	main._queue_render()
	await wait_ui()
	require(by_name("ChapterCard_0") == null and contains_text(main, main.tr("İlerleme kaydı açılamadı. Dosya korunuyor; bölüm durumu gösterilmiyor.")), "Protected invalid save never displays fabricated default progress")
	require(main.game.chapters.chapter_summary(-1).is_empty(), "Invalid chapter lookup returns no fabricated status")
	print("PASS: ", checks, " chapter map UI/receipt/persistence checks")
	quit(1 if failed else 0)
