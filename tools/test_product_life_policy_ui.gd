extends "res://tools/test_gold_materials_ui.gd"
func _run() -> void:
	output = "/tmp/ll-fix29-product-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	for extent in [Vector2i(320,568),Vector2i(844,390)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			await create_scene(language)
			main.auto_demo = false
			main.game.phase = main.game.PHASE_FORMULA
			main.active_view = "game"
			main._queue_render()
			await wait_ui()
			require(named("RuleNoticeTitle") != null,"First product choice displays corrected teaching")
			require(named("RuleNoticeTitle").text == ("Yanlış ürün doz ve kalite kaybettirir" if language == "tr" else "Wrong products cost supplies and quality"),"Teaching no longer threatens a life for harmless products")
			await capture("%s-%s-teaching" % [extent.x,language])
			await click("Anladım" if language == "tr" else "Got it")
			# Saved acknowledgement from an earlier order must not arm life loss.
			main.game.completed_orders = 3
			await tap("ProductTile_liquid_soap")
			await click("Uygula · 1 doz" if language == "tr" else "Apply · 1 dose")
			require(main.game.hearts == 5 and main.game.order_lives_lost == 0,"Wrong actual pointer choice after teaching costs no life")
			require(main.game.stock.liquid_soap == 5 and main.game.order_percent() == 95,"Wrong pointer choice spends one dose and quality")
			await capture("%s-%s-wrong" % [extent.x,language])
			var path: String = output+"/"+str(extent.x)+"-"+language+".json"
			require(Save.save_to_disk(main.game,path),"Save old acknowledged product state after wrong dose")
			main.queue_free()
			await process_frame
			await create_scene(language)
			main.auto_demo = false
			require(Save.load_from_disk(main.game,path),"Reload old acknowledgement and real dose history")
			main.active_view = "game"
			main._queue_render()
			await wait_ui()
			await tap("ProductTile_liquid_soap")
			await click("Uygula · 1 doz" if language == "tr" else "Apply · 1 dose")
			require(main.game.hearts == 5 and main.game.stock.liquid_soap == 4 and main.game.order_percent() == 90,"Reload does not restore the old life penalty")
			main._open_book_tab("stains")
			await wait_ui()
			await click("Tuzaklar" if language == "tr" else "Traps")
			var help_text: String = ("Uygun olmayan ürün 1 doz harcar ve kaliteyi %d azaltır; can eksiltmez." if language == "tr" else "An unsuitable product uses 1 dose and reduces quality by %d; it does not cost a life.") % main.game.EconomyRules.PENALTY_WRONG_PRODUCT
			require(contains_text(main,help_text),"Trap book explains the same quality/dose-only policy")
			require(main.game.hearts == 5 and main.game.order_percent() == 90 and main.game.stock.liquid_soap == 4,"Reading policy help changes no resources or quality")
			await capture("%s-%s-traps" % [extent.x,language])
			main.queue_free()
			await process_frame
	print("Product policy pointer UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
