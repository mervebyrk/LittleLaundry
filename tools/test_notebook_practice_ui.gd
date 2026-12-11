extends "res://tools/test_gold_materials_ui.gd"
var cases := 0
func _run() -> void:
	output = "/tmp/ll-practice-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var extents := [Vector2i(320,568)] if "--smoke" in OS.get_cmdline_user_args() else [Vector2i(320,568),Vector2i(844,390)]
	if "--portrait-matrix" in OS.get_cmdline_user_args():
		extents = [Vector2i(320, 568), Vector2i(768, 1024)]
	for extent in extents:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			cases += 1
			await create_scene(language)
			main.settings.reduced_motion = language == "en"
			main.game.coins = 0
			main.game.hearts = 0
			for id in main.game.stock: main.game.stock[id] = 0
			main.game.refresh_time()
			var before: Dictionary = Save.to_dictionary(main.game)
			# Navigate the actual notebook. Only zero-resource conditions are a fixture.
			await click("Kitap" if language == "tr" else "Book")
			await tap("Recipe_coffee_dried")
			if "--portrait-matrix" in OS.get_cmdline_user_args():
				for node in nodes(main.content):
					if node is Label or node is Button:
						node.add_theme_font_size_override("font_size", ceili(node.get_theme_font_size("font_size") * 1.35))
				await wait_ui()
				var book_body: Control = main.content.get_parent()
				require(main.content.get_combined_minimum_size().x <= book_body.size.x, "Large recipe text stays within the screen width")
				await capture("%d-%s-recipe" % [extent.x,language])
			await tap("PracticeRecipe_coffee_dried")
			require(main.notebook_practice != null and main.notebook_practice.cursor == 0,"Zero lives/gold/stock does not block exercise")
			var session: RefCounted = main.notebook_practice
			await capture("%d-%s-practice" % [extent.x,language])
			require(named("PracticeGarment") != null and named("PracticeInstruction") != null,"Garment and explicit instruction visible")
			require(named("PracticeApply") != null and named("PracticeChoice_glycerin") == null,"Guided practice has one action and no quiz choices")
			var old: Callable = named("PracticeApply").pressed.get_connections()[0].callable
			await apply_step(session)
			old.call()
			require(session.cursor == 1,"Stale double tap cannot skip an action")
			await tap("PracticeWatch")
			require(main.demo_overlay.visible,"Practice shares shipped recipe demonstration")
			await tap("DemoClose")
			require(main.modal_overlay.visible and main.notebook_practice == session and session.cursor == 1,"Demo returns to same exercise step")
			while not session.completed():
				await apply_step(session)
			require(named("PracticeCompleted") != null,"Actual repeated actions reach completion")
			var after: Dictionary = Save.to_dictionary(main.game)
			for key in before:
				if before[key] != after[key]: print("SNAPSHOT DIFFERENCE ",key,": ",JSON.stringify(before[key])," -> ",JSON.stringify(after[key]))
			require(after == before,"Completed exercise leaves wallet/supply/lives/quality/goals/mastery unchanged")
			await capture("%d-%s-completed" % [extent.x,language])
			await tap("PracticeAgain")
			require(main.notebook_practice != session and main.notebook_practice.cursor == 0,"Restart makes a fresh rewardless session")
			await tap("PracticeClose")
			require(main.notebook_practice == null and not main.modal_overlay.visible,"Close returns to notebook")
			old.call()
			require(not main.modal_overlay.visible and Save.to_dictionary(main.game) == before,"Old closed choice cannot change game or reopen sheet")
			if "--portrait-matrix" in OS.get_cmdline_user_args():
				await click(main.tr("Siparişe dön"))
				require(main.active_view == "game" and main.game.order_job_id == before.order_job_id, "Recipe returns to the same order")
			var path: String = output+"/unchanged.json"
			require(Save.save_to_disk(main.game,path),"Real save after practice succeeds")
			main.queue_free()
			await process_frame
			await create_scene(language)
			require(Save.load_from_disk(main.game,path),"Real saved game restores after exercise")
			require(main.notebook_practice == null and main.game.coins == 0 and main.game.hearts == 0 and main.game.cleaned_variants.is_empty(),"Restart grants no practice reward or mastery")
			main.queue_free()
			await process_frame
	if "--smoke" not in OS.get_cmdline_user_args():
		for key in ["coffee:fresh","ink:silk","oil:wool"]:
			await advanced_variant(key,"en" if key == "ink:silk" else "tr")
	print("Notebook practice UI: %d checks, %d failures, %d cases" % [checks,failures,cases])
	quit(1 if failures else 0)

func advanced_variant(key: String, language: String) -> void:
	cases += 1
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	await create_scene(language)
	main.settings.reduced_motion = language == "en"
	# Explicit legacy-access fixture; no chapter delivery/unlock was earned here.
	var recipes: Array = []
	var garments: Array = []
	for base in main.StainCatalog.STAINS:
		for variant in base.variants: recipes.append(main.StainCatalog.variant_key(base.id,variant.id))
	for garment in main.StainCatalog.GARMENTS: garments.append(garment.id)
	main.game.chapters.apply_permanent_unlocks({"recipes":recipes,"garments":garments,"products":main.GameState.PRODUCTS.keys()})
	main.game.coins = 0
	main.game.hearts = 0
	for id in main.game.stock: main.game.stock[id] = 0
	main.game.refresh_time()
	var before: Dictionary = Save.to_dictionary(main.game)
	await tap("Nav_atlas")
	await tap("Recipe_"+key.replace(":","_"))
	await tap("PracticeRecipe_"+key.replace(":","_"))
	var session: RefCounted = main.notebook_practice
	require(session != null and session.recipe.variant == key.get_slice(":",1),"Exact unlocked variant starts: "+key)
	if key == "coffee:fresh": require(session.current().step == 2,"Single-product UI starts at real second-product phase")
	while not session.completed():
		await apply_step(session)
	require(named("PracticeCompleted") != null and Save.to_dictionary(main.game) == before,"Advanced practice is rewardless and leaves progress unchanged: "+key)
	await tap("PracticeAgain")
	main._on_app_backgrounded()
	main._on_app_foregrounded()
	await wait_ui()
	require(main.notebook_practice == null and not main.modal_overlay.visible,"Background discards disposable practice without saving completion")
	require(Save.to_dictionary(main.game) == before,"Foreground creates no exercise reward or mastery")
	main.queue_free()
	await process_frame

func apply_step(session: RefCounted) -> void:
	var cursor: int = session.cursor
	await tap("PracticeApply")
	for attempt in range(20):
		if session.cursor != cursor: break
		await wait_ui(0.1)
	require(session.cursor == cursor+1,"Single tap/animation advances exactly one real recipe step")
