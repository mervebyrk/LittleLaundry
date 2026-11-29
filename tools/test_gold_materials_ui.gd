extends "res://tools/test_recovery_ui.gd"
func _run() -> void:
	output = "/tmp/ll-material-plan-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,760)
	root.size = Vector2i(390,760)
	for language in ["tr","en"]:
		await create_scene(language)
		var id: String = main.game.order_job_id
		var stock: Dictionary = main.game.stock.duplicate()
		await tap("HomeMaterials")
		require(main.modal_overlay.visible and named("MaterialPlanTotal").text.contains("0"), "Fresh starter plan costs zero extra gold")
		require(main.game.stock == stock and main.game.coins == 12, "Opening plan spends nothing")
		await tap("MaterialPlanUpcoming")
		require(named("MaterialPlanFutureChapter").text.contains("2") and main.find_child("MaterialPlanBuy_talc",true,false) == null, "Future chapter tab is a read-only forecast without buy buttons")
		require(named("MaterialPlanFutureTotal").text.contains("63"), "Base chapter recipes cost sixty-three gold")
		require(main.game.stock == stock and main.game.coins == 12, "Future forecast does not spend gold or stock")
		require(main.modal_overlay.z_index > 2, "Modal tabs render above home branding")
		await capture(language + "-future")
		await tap("MaterialPlanCurrent")
		require(named("MaterialPlanTotal").text.contains("0"), "Current job tab returns after future forecast")
		await tap("MaterialPlanClose")
		require(not main.modal_overlay.visible,"Plan close returns to home")
		main.game.stock.glycerin = 0
		main.game.stock.liquid_soap = 0
		main.game.coins = 50
		main.game.announced_rules = {"product":0}
		main.game.phase = "formula"
		main.game.stain_step = 0
		main._queue_render()
		await wait_ui()
		await tap("HomeMaterials")
		require(named("MaterialPlanTotal").text.contains("50"), "Two missing full packages cost fifty gold")
		await capture(language + "-missing")
		await tap("MaterialPlanBuy_glycerin")
		require(main.game.coins == 20 and main.game.stock.glycerin == 4, "Pointer buys four glycerin doses for thirty")
		require(named("MaterialPlanTotal").text.contains("20"), "Remaining package total updates after buy")
		main._buy_material_plan("glycerin") # Simulate a late event from the removed button.
		await wait_ui()
		require(main.game.coins == 20 and main.game.stock.glycerin == 4,"Stale buy event cannot purchase an unnecessary pack")
		await tap("MaterialPlanBuy_liquid_soap")
		require(main.game.coins == 0 and main.game.stock.liquid_soap == 6, "Pointer buys six soap doses for twenty")
		require(main.game.order_job_id == id and main.game.order_material_quote().gold == 0, "Plan covers materials without replacing the basket")
		await capture(language + "-ready")
		await tap("MaterialPlanPlay")
		require(main.active_view == "game" and main.game.phase == "formula", "Plan resumes current main work")
		if main.demo_overlay.visible:
			await click("Şimdi sen dene" if language == "tr" else "Your turn")
		await tap("ProductTile_glycerin")
		await click("Uygula · 1 doz" if language == "tr" else "Apply · 1 dose")
		require(main.game.stain_step == 1 and main.game.stock.glycerin == 3, "Purchased material consumed by real care action")
		main.queue_free()
		await process_frame
	print("Material plan pointer UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)

# Resolve hover after scrolling before pressing; native input spans frames.
func press(control: Control, hold: float = 0.08) -> void:
	var parent := control.get_parent()
	while parent != null:
		if parent is ScrollContainer: parent.ensure_control_visible(control)
		parent = parent.get_parent()
	await wait_ui(0.2)
	var position := control.get_global_rect().get_center()
	var motion := InputEventMouseMotion.new()
	motion.position = position
	motion.global_position = position
	root.push_input(motion,true)
	for frame in range(3): await process_frame
	pointer(position,true)
	await create_timer(hold).timeout
	pointer(position,false)
	await wait_ui()
