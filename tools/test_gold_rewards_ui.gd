extends "res://tools/test_recovery_ui.gd"

func _initialize() -> void:
	if DisplayServer.get_name() != "headless":
		root.set_flag(Window.FLAG_NO_FOCUS, true)
	super._initialize()

func _focus_native_window() -> void:
	await wait_ui(0.1)

func _run() -> void:
	if DisplayServer.get_name() == "headless":
		push_error("Gold reward UI requires a real render driver")
		quit(1)
		return
	output = "/tmp/ll-gold-rewards-ui"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="):
			output = argument.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for fixture in [[Vector2i(320, 568), "tr"], [Vector2i(844, 390), "en"]]:
		var extent: Vector2i = fixture[0]
		var language: String = fixture[1]
		root.content_scale_size = extent
		root.size = extent
		await create_scene(language)
		main.monetization.enable_debug_mock()
		var game = main.game
		var wallet: int = game.coins
		var stock: Dictionary = game.stock.duplicate()
		var chapter: Dictionary = game.chapters.to_dictionary()
		await tap("Nav_workshop")
		await tap("WorkshopGold")
		await snap("store-" + language)
		require(named("GoldOffer_gold_250") != null and named("GoldOffer_gold_700") != null, "Only current gold packages are offered")
		await tap("GoldAdOffer")
		var claim := named("GoldAdClaim") as Button
		require(claim != null and claim.disabled, "Claim is disabled before ad completion")
		var stale: Callable = claim.pressed.get_connections()[0].callable
		await snap("ad-" + language)
		await tap("GoldAdClose")
		stale.call()
		require(game.coins == wallet and not main.modal_overlay.visible, "Cancelling and old button callbacks grant nothing")
		await tap("GoldAdOffer")
		await create_timer(3.15).timeout
		await tap("GoldAdClaim")
		require(game.coins == wallet + 8 and game.stock == stock and game.hearts == 5, "Completed test ad only adds the announced gold")
		require(game.chapters.to_dictionary() == chapter and named("GoldAdOffer").disabled, "Ad progresses no chapter and cooldown is shown")
		await tap("GoldOffer_gold_250")
		var old_confirm := find_button(main.tr("Satın al"))
		var old_purchase: Callable = old_confirm.pressed.get_connections()[0].callable
		await click(main.tr("Vazgeç"))
		require(game.coins == wallet + 8, "Cancelling test IAP grants nothing")
		await tap("GoldOffer_gold_250")
		old_purchase.call()
		require(game.coins == wallet + 8 and main.modal_overlay.visible, "A stale purchase button cannot confirm the next order")
		await click(main.tr("Satın al"))
		require(game.coins == wallet + 258 and game.processed_transactions.size() == 1, "Test purchase credits the same wallet once")
		await tap("NavigationBack")
		await tap("WorkshopProducts")
		await tap("ClosetInspect_glycerin")
		await tap("ClosetBuy_glycerin")
		require(game.coins == wallet + 228 and game.stock.glycerin == 8, "The same wallet buys supplies at the existing price")
		main.queue_free()
		await process_frame
	print("Gold rewards UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func snap(name: String) -> void:
	RenderingServer.force_draw(false)
	var frame := root.get_texture().get_image()
	require(frame != null and not frame.is_empty() and frame.save_png(output.path_join(name + ".png")) == OK, "Capture rendered " + name)
