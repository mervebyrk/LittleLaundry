extends "res://tools/test_gold_materials_ui.gd"
func _run() -> void:
	output = "/tmp/ll-legacy-reward-receipt-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	await create_scene("tr")
	await tap("HomeStart")
	await capture("work-accepted")
	main.queue_free()
	await process_frame
	root.content_scale_size = Vector2i(320,568)
	root.size = Vector2i(320,568)
	for language in ["tr","en"]:
		for known_cost in [true,false]:
			await create_scene(language)
			require(Save.load_from_disk(main.game,"/tmp/ll-ui26-fixtures/normal.json"),"Load actual receipt fixture")
			var old: Dictionary = Save.to_dictionary(main.game)
			old.extensions.erase("reward_quote_v1")
			old.last_payment = 17 # Historical amount differs from the current thirty-gold tariff.
			old.coins = 29
			if known_cost:
				old.extensions.order_economy_v1.receipt.erase("reward")
				old.extensions.order_economy_v1.receipt.gross = 17
				old.extensions.order_economy_v1.receipt.net = 17-float(old.extensions.order_economy_v1.cost)
			else: old.extensions.erase("order_economy_v1")
			require(Save.apply_dictionary(main.game,JSON.parse_string(JSON.stringify(old))),"Legacy paid history loads without an original quote")
			main.active_view = "game"
			main._queue_render()
			await wait_ui()
			require(named("DeliveryResultGold").text.contains("17"),"Historical actual payment is shown, not recomputed as thirty")
			await tap("ReceiptEconomy")
			require(named("ReceiptQuoteLegacy") != null and named("ReceiptQuotedMaximum") == null,"Receipt does not invent an agreed historical fee")
			require((named("ReceiptNet") != null) == known_cost and (named("ReceiptEconomyUnknown") != null) != known_cost,"Unknown cost stays unknown; known history stays readable")
			await capture(language+("-known" if known_cost else "-unknown"))
			await tap("ReceiptEconomyClose")
			require(main.game.coins == 29 and main.game.last_payment == 17,"Reading historical receipt never repays or rewrites it")
			main.queue_free()
			await process_frame
	print("Legacy reward receipt UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
