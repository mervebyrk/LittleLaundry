extends "res://tools/test_release_chain_ui.gd"

func _run() -> void:
	require(DisplayServer.get_name() != "headless", "Native renderer required")
	var args := OS.get_cmdline_user_args()
	var baseline := args.has("--baseline")
	var landscape := args.has("--landscape")
	var language := "en" if landscape else "tr"
	var extent := Vector2i(568, 320) if landscape else Vector2i(320, 568)
	output = "/tmp/ll-catalog-gold-ui"
	for arg in args:
		if arg.begins_with("--output="):
			output = arg.trim_prefix("--output=")
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = extent
	root.size = extent
	await create_scene(language)
	main.settings.reduced_motion = landscape
	main.monetization.enable_debug_mock()
	var job_id: String = main.game.order_job_id
	var chapter: Dictionary = main.game.chapter_summary(language)
	if landscape:
		await _landscape()
	else:
		await _portrait(baseline)
	require(main.game.order_job_id == job_id and main.game.chapter_summary(language) == chapter, "Gold and catalog choices preserve the current order and goals")
	print("Catalog gold UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _portrait(baseline: bool) -> void:
	await tap("Nav_workshop")
	await tap("WorkshopProducts")
	await tap("ClosetInspect_glycerin")
	_require_item("closet", "ClosetBuy_glycerin", true, 12)
	await capture("item")
	if baseline:
		await tap("NavigationBack")
		await tap("NavigationBack")
		await tap("WorkshopGold")
		await ready_ui()
		await capture("offers")
		await tap("GoldOffer_gold_250")
		await capture("approval")
		return
	var stock: Dictionary = main.game.stock.duplicate()
	await tap("CatalogGold_glycerin")
	_require_quote(main.tr("Gliserin"), "18 altın eksik")
	require(named("GoldOffer_gold_250").text == "39,99 TL" and named("CatalogGoldTestNotice").text == "Test fiyatları · Gerçek ödeme alınmaz.",
		"The displayed mock price is identified as a test before choosing it")
	require((named("CatalogGoldFit_gold_250") as Label).text == "Hedefe yeter", "Pack shows that it covers the catalog item")
	await capture("offers")
	await tap("CatalogGoldBack")
	_require_item("closet", "ClosetBuy_glycerin", true, 12)
	await tap("CatalogGold_glycerin")
	await tap("GoldOffer_gold_250")
	await capture("approval")
	var old_confirm: Callable = named("GoldPurchaseConfirm").pressed.get_connections()[0].callable
	await tap("GoldPurchaseCancel")
	old_confirm.call()
	_require_item("closet", "ClosetBuy_glycerin", true, 12)
	await tap("CatalogGold_glycerin")
	await tap("GoldOffer_gold_250")
	old_confirm.call()
	require(main.modal_overlay.visible and main.game.coins == 12, "Old confirm cannot authorize a fresh checkout")
	var late: Callable = named("GoldPurchaseConfirm").pressed.get_connections()[0].callable
	await tap("GoldPurchaseConfirm")
	late.call()
	_require_item("closet", "ClosetBuy_glycerin", false, 262)
	require(main.game.stock == stock and main.game.processed_transactions.size() == 1, "Success and repeat confirmation credit one gold pack and no stock")
	await capture("funded-item")
	await tap("ClosetBuy_glycerin")
	require(main.game.stock.glycerin == 8 and main.game.coins == 232, "Only the separate catalog click buys the product")
	var path := output.path_join("purchased.json")
	require(Save.save_to_disk(main.game, path), "Wallet and transaction save")
	main.queue_free()
	await process_frame
	await create_scene("tr")
	require(Save.load_from_disk(main.game, path), "Physical disk reload preserves the completed checkout")
	require(main.game.coins == 232 and main.game.stock.glycerin == 8 and main.game.processed_transactions.size() == 1,
		"Restored wallet and stock match the two explicit actions")

func _landscape() -> void:
	main.game.completed_orders = 2
	await tap("Nav_workshop")
	await tap("WorkshopDecor")
	await tap("DecorPreview_lavender_vase")
	require(named("DecorBuy").disabled, "Vase cannot be bought at the starting balance")
	await tap("CatalogGold_lavender_vase")
	_require_quote("Lavender vase", "6 gold short")
	await tap("GoldOffer_gold_250")
	await tap("GoldPurchaseCancel")
	require(main.active_view == "decor" and main.modal_overlay.visible and named("DecorTablePreview").decor_id == "lavender_vase",
		"Cancel restores the exact decor preview")
	require(main.game.coins == 12 and main.game.workshop_decor().owned.is_empty(), "Decor and balance remain unpurchased")
	await tap("DecorClose")
	await tap("NavigationBack")
	await tap("WorkshopEquipment")
	await tap("RoomTab_equipment")
	_require_item("room", "EquipmentBuy_magnifier_lamp", true, 12)
	await capture("item")
	main.monetization.mock_mode = false
	main.monetization.localized_prices["gold_250"] = "€1.49"
	await tap("CatalogGold_magnifier_lamp")
	_require_quote("Magnifier lamp", "208 gold short")
	require(named("GoldOffer_gold_250").text == "€1.49" and not named("GoldOffer_gold_250").disabled
		and named("GoldOffer_gold_700").disabled and named("CatalogGoldTestNotice") == null,
		"Provider-supplied price is displayed and unpriced pack stays locked")
	await capture("offers")
	await tap("GoldOffer_gold_250")
	var cancelled: String = main.monetization.purchase_request().id
	require(named("CatalogGoldPending") != null, "Real pack input waits for the sandbox adapter")
	require(main.monetization.resolve_purchase_failure(cancelled, true), "Sandbox payment cancellation received")
	await ready_ui()
	_require_item("room", "EquipmentBuy_magnifier_lamp", true, 12)
	await tap("CatalogGold_magnifier_lamp")
	await tap("GoldOffer_gold_250")
	var failed: String = main.monetization.purchase_request().id
	require(not main.monetization.resolve_purchase_failure(cancelled, false) and named("CatalogGoldPending") != null,
		"Stale sandbox error cannot close the new checkout")
	require(main.monetization.resolve_purchase_failure(failed, false), "Sandbox payment error received")
	await ready_ui()
	_require_item("room", "EquipmentBuy_magnifier_lamp", true, 12)
	_require_equipment_in_view()
	await capture("error-return")
	await tap("CatalogGold_magnifier_lamp")
	await tap("GoldOffer_gold_250")
	var success: String = main.monetization.purchase_request().id
	require(main.monetization.fulfill_verified_purchase(main.game, "gold_250", "sandbox-ui-99", success), "Sandbox sends a verified pack receipt")
	require(not main.monetization.fulfill_verified_purchase(main.game, "gold_250", "sandbox-ui-99", success), "Replayed sandbox receipt changes nothing")
	await ready_ui()
	_require_item("room", "EquipmentBuy_magnifier_lamp", false, 262)
	_require_equipment_in_view()
	require(not main.game.has_equipment("magnifier_lamp"), "Equipment awaits a separate purchase")
	await capture("funded-item")
	await tap("EquipmentBuy_magnifier_lamp")
	require(main.game.has_equipment("magnifier_lamp") and main.game.coins == 42, "Explicit item action pays only the catalog price")

func _require_item(view: String, button: String, disabled: bool, gold: int) -> void:
	var item := named(button) as Button
	require(main.active_view == view and not main.modal_overlay.visible and item != null and item.disabled == disabled,
		"Original catalog item retains its current affordability: " + button)
	require(main.game.coins == gold, "Wallet has expected balance: " + str(gold))

func _require_equipment_in_view() -> void:
	var scroll := main.content.get_parent() as ScrollContainer
	var card := named("EquipmentCard_magnifier_lamp")
	require(scroll.get_global_rect().grow(1).encloses(card.get_global_rect()), "Return shows the selected equipment title and its action together")

func _require_quote(title: String, shortage: String) -> void:
	require(named("CatalogGoldTarget").text == title and named("CatalogGoldMissing").text == shortage, "Selected title and live shortage are displayed")
	for id in ["GoldOffer_gold_250", "GoldOffer_gold_700", "CatalogGoldBack"]:
		var button := named(id)
		require(button != null and button.size.y >= 48 and main.modal_scroll.get_global_rect().grow(1).encloses(button.get_global_rect()),
			"Quote action fits the sheet with a full touch target: " + id)
