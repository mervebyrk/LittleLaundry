extends "res://tools/test_gold_materials_ui.gd"
func inside(control: Control, bounds: Rect2) -> bool:
	return control != null and bounds.grow(1).encloses(control.get_global_rect())
func _run() -> void:
	output = "/tmp/ll-reward-quote-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			for legacy in [false,true]:
				await create_scene(language)
				if legacy:
					var old: Dictionary = Save.to_dictionary(main.game)
					old.extensions.erase("reward_quote_v1")
					require(Save.apply_dictionary(main.game,old),"Old quote fixture loads")
					main._queue_render()
					await wait_ui()
				var q: Dictionary = main.game.order_reward_quote()
				var wallet: int = main.game.coins
				var stock: Dictionary = main.game.stock.duplicate()
				var chapter: Dictionary = main.game.chapters.to_dictionary()
				var viewport := Rect2(Vector2.ZERO,Vector2(extent))
				require(main.find_child("HomeResumeStatus",true,false).text.contains(str(q.maximum_gross)),"Home shows backend maximum before work")
				for id in ["HomeStart","HomeChapterCTA","HomeMaterials"]:
					require(inside(named(id),viewport),"Home action fits with financial summary: " + id)
				if extent == Vector2i(390,844) and language == "tr" and not legacy: await capture("home-accepted")
				await tap("HomeStart")
				require(named("OrderRewardQuote") == null, "Quote leaves the work surface clear")
				await press(main.help_button)
				var chip: Button = named("OrderRewardQuote")
				require(chip != null and inside(chip,main.help_card.get_global_rect()),"Financial details are reachable from free work help")
				if extent.x == 320 and language == "en":
					for node in nodes(chip):
						if node is Label: node.add_theme_font_size_override("font_size",ceili(node.get_theme_font_size("font_size")*1.35))
					await wait_ui()
					require(inside(chip,main.help_card.get_global_rect()),"Large-text financial chip stays in content viewport")
				var delayed: Callable = chip.pressed.get_connections()[0].callable
				await press(chip)
				require(main.modal_overlay.visible and named("RewardQuoteMaximum").text.contains(str(q.maximum_gross)),"Pointer opens same backend quote")
				require((named("RewardQuoteLegacy") != null) == legacy,"Unknown old agreement is explicitly an estimate")
				require(main.game.coins == wallet and main.game.stock == stock and main.game.chapters.to_dictionary() == chapter and main.game.order_reward_quote() == q,"Reading quote never charges, consumes or progresses")
				if extent == Vector2i(390,844) and language == "tr": await capture("quote-legacy" if legacy else "quote-accepted")
				await tap("RewardQuoteClose")
				await press(main.back_button)
				delayed.call()
				await wait_ui()
				require(main.active_view == "home" and not main.modal_overlay.visible,"Old quote chip cannot reopen after navigation")
				main.queue_free()
				await process_frame
	# Actual delivered fixtures prove result/cost share the quote and stay read-only.
	root.content_scale_size = Vector2i(320,568)
	root.size = Vector2i(320,568)
	for kind in ["normal","unpaid"]:
		await create_scene("tr")
		require(Save.load_from_disk(main.game,"/tmp/ll-ui26-fixtures/"+kind+".json"),"Load actual paid/unpaid delivery")
		main.active_view = "game"
		main._queue_render()
		await wait_ui()
		var wallet: int = main.game.coins
		var q: Dictionary = main.game.order_reward_quote()
		var result: Dictionary = main.game.order_reward_result()
		require(not result.is_empty() and result.maximum_gross == q.maximum_gross and result.gross == main.game.last_payment,"Quote/result/actual payment agree")
		await tap("ReceiptEconomy")
		var amount := named("ReceiptPaidAmount") as Label
		require(amount != null and amount.get_line_count() == 1, "Receipt amount stays on one line on a narrow screen")
		var shows_deduction: bool = int(q.maximum_gross) > main.game.last_payment
		require((named("ReceiptQuotedMaximum") != null) == shows_deduction and named("ReceiptNet") != null, "Receipt shows maximum only when explaining a deduction and always shows net")
		await capture("receipt-"+kind)
		await tap("ReceiptEconomyClose")
		require(main.game.coins == wallet and main.game.order_reward_result() == result,"Receipt never repays or rewrites result")
		main.queue_free()
		await process_frame
	print("Reward quote UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
