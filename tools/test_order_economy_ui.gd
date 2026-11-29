extends "res://tools/test_gold_materials_ui.gd"
func _run() -> void:
	output = "/tmp/ll-order-economy-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(844,390)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			require(Save.load_from_disk(main.game,"/tmp/ll-order-economy-known.json"),"Load actual delivered order fixture")
			main.active_view = "game"
			main._queue_render()
			await wait_ui()
			var wallet: int = main.game.coins
			await tap("ReceiptEconomy")
			require(named("ReceiptMaterialCost") != null and named("ReceiptNet") != null,"Known receipt shows cost and net")
			require(contains_text(main,"10,83 altın" if language == "tr" else "10.83 gold"),"Fractional cost rounded at display only")
			require(contains_text(main,"19,17 altın" if language == "tr" else "19.17 gold"),"Fractional net translated consistently")
			await capture("%s-%s-known" % [extent.x,language])
			await tap("ReceiptEconomyClose")
			require(main.game.coins == wallet,"Details charge no gold")
			main.game.save_extensions.erase("order_economy_v1")
			await tap("ReceiptEconomy")
			require(named("ReceiptEconomyUnknown") != null and named("ReceiptNet") == null,"Legacy unknown history never fabricates zero cost or net")
			await capture("%s-%s-legacy" % [extent.x,language])
			await tap("ReceiptEconomyClose")
			main.queue_free()
			await process_frame
	print("Order economy pointer UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
