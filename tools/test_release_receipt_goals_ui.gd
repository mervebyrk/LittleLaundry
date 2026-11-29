extends "res://tools/test_gold_materials_ui.gd"
func _run() -> void:
	output = "/tmp/ll-release-receipt-goals-ui"
	DirAccess.make_dir_recursive_absolute(output)
	var folder := "/tmp/ll-final-chapter-chain-ui"
	require(DirAccess.dir_exists_absolute(folder),"Run final chapter-chain producer for earned receipt checkpoints")
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var paths: Array[String] = []
	for file in DirAccess.get_files_at(folder):
		if file.begins_with("delivery-") and file.trim_prefix("delivery-").trim_suffix(".json").is_valid_int(): paths.append(folder+"/"+file)
	paths.sort()
	require(paths.size() >= 6,"Earned receipts cover normal, multiple-goal and final deliveries")
	for extent in ([Vector2i(320,568)] if "--smoke" in OS.get_cmdline_user_args() else [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]):
		root.content_scale_size = extent
		root.size = extent
		for language in (["en"] if "--smoke" in OS.get_cmdline_user_args() else ["tr","en"]):
			await create_scene(language)
			for path in ([paths[5]] if "--smoke" in OS.get_cmdline_user_args() else [paths[0],paths[5],paths[-1]]):
				require(Save.load_from_disk(main.game,path),"Load actually earned main receipt")
				main.active_view = "game"
				main._queue_render()
				(main.content.get_parent() as ScrollContainer).scroll_vertical = 0
				await wait_ui()
				var goals: Array[Dictionary] = main.game.delivery_objectives(language)
				require(not goals.is_empty(),"Actual matching delivery exposes its completed objectives")
				if path == paths[0]: require(goals[0].id == "coffee_delivery","Unlock receipt names completed coffee, not next chapter oil target")
				if path == paths[5]: require(goals.size() >= 2,"One actual receipt may advance multiple objectives")
				var row: Control = named("DeliveryResultObjective")
				require(row == null,"Objective prose stays in receipt details instead of a repeated summary row")
				require(named("DeliveryResultGold").text == "+%d" % main.game.last_payment,"Visual coin amount equals the actual paid gold")
				var progress: Dictionary = main.game.chapter_summary(language)
				var bar: ProgressBar = named("DeliveryChapterProgress")
				if main.game.pending_chapter_notice().is_empty() and progress.total > 0:
					require(bar != null and bar.value == progress.completed and bar.max_value == progress.total,"Visual progress uses actual completed chapter targets")
				else:
					require(bar == null,"Unlock celebration does not show a misleading old chapter bar")
				var area: Rect2 = main.content.get_parent().get_global_rect()
				require(area.grow(1).encloses(named("DeliveryResultGold").get_global_rect()),"Gold remains visible without scrolling")
				var next: Control = named("ChapterUnlockContinue")
				if next == null: next = named("DeliveryContinue")
				require(Rect2(Vector2.ZERO,Vector2(extent)).grow(1).encloses(next.get_global_rect()),"Continue stays visible in fixed dock")
				var notice: Dictionary = main.game.pending_chapter_notice()
				var caption: Label = named("DeliveryUnlockCaption")
				if not notice.is_empty() and not notice.finished:
					require(caption != null and caption.text == main.tr("Bu bölümde açılanlar"),"New chapter preview explicitly labels its unlocked contents")
				else:
					require(caption == null,"Normal/final delivery does not invent a new-content heading")
				var before: Dictionary = Save.to_dictionary(main.game)
				await tap("ReceiptEconomy")
				for goal in goals: require(named("ReceiptObjective_"+str(goal.id)) != null,"Detailed receipt includes actual objective: "+str(goal.id))
				await tap("ReceiptEconomyClose")
				require(Save.to_dictionary(main.game) == before,"Objective presentation does not count goals or change reward/resources")
				if extent.x == 320 and language == "tr": await capture("320-"+path.get_file().trim_suffix(".json"))
			# Legacy without objective evidence: preserve actual payment, invent no target.
			main.game.chapters = main.game.ChapterProgression.new()
			main._queue_render()
			await wait_ui()
			require(named("DeliveryResultObjective") == null and main.game.delivery_objectives(language).is_empty(),"Missing legacy goal evidence does not invent completed objectives")
			main.queue_free()
			await process_frame
	print("Release receipt goals UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
