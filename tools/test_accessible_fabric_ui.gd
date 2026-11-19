extends "res://tools/test_gold_materials_ui.gd"
func wait_ui(seconds: float = 0.16) -> void:
	await create_timer(seconds).timeout
	for frame in range(3): await process_frame
func fabric_fixture(fabric: String) -> void:
	var entries := {"cotton":["coffee","dried","white_shirt"],"denim":["grass","denim","jeans"],"silk":["ink","silk","silk_blouse"],"wool":["oil","wool","wool_sweater"]}
	var e: Array = entries[fabric]
	main.game.set_order([e[2]],[{"id":e[0],"variant":e[1],"piece":0}])
	main.game.phase = "feel"
	main.feel_test = ""
	main.hint_key = ""
	main.active_view = "game"
	main._queue_render()
	await wait_ui(0.3)
func outcome(test_id: String) -> Dictionary:
	return {"tests":main.game.fabric_tests.duplicate(),"remaining":main.game.fabric_tests_left(),
		"trait":main.game.fabric_trait(test_id),"stock":main.game.stock.duplicate(),"coins":main.game.coins,
		"quality":main.game.piece_quality.duplicate(),"hearts":main.game.hearts,"goals":main.game.chapters.to_dictionary()}
func gesture(test_id: String) -> void:
	var probe: Control
	for node in nodes(main.current_art):
		if node.get_script() == Probe: probe = node
	require(probe != null,"Selected test has a real gesture surface")
	if probe == null: return
	if test_id != "light":
		await press(probe,float(Probe.HOLD_SECONDS[test_id])+0.15)
	else:
		var box := probe.get_global_rect()
		var p := box.position + Vector2(20,box.size.y*0.5)
		pointer(p,true)
		for index in range(1,7):
			var move := InputEventMouseMotion.new()
			move.position = p + Vector2((box.size.x-40)*index/6.0,0)
			move.global_position = move.position
			move.button_mask = MOUSE_BUTTON_MASK_LEFT
			root.push_input(move,true)
			await create_timer(0.035).timeout
		pointer(p+Vector2(box.size.x-40,0),false)
		await wait_ui()
func _run() -> void:
	output = "/tmp/ll-accessible-fabric-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	await create_scene("tr")
	main.auto_demo = false
	for fabric in ["cotton","denim","silk","wool"]:
		for test_id in ["pinch","water","palm","light"]:
			await fabric_fixture(fabric)
			await tap("FeelTest_"+test_id)
			await gesture(test_id)
			var drawn := outcome(test_id)
			require(main.game.fabric_tests == [test_id],"Gesture consumes one test: "+fabric+"/"+test_id)
			await fabric_fixture(fabric)
			await tap("FeelTest_"+test_id)
			var apply: Button = named("FeelTestApply")
			require(apply != null,"Selected test offers an equivalent tap")
			if apply == null: continue
			var delayed: Callable = apply.pressed.get_connections()[0].callable
			await press(apply)
			require(outcome(test_id) == drawn,"Tap and gesture preserve identical trait, limits, resources and goals")
			delayed.call()
			require(outcome(test_id) == drawn,"Old test tap cannot consume another test")
	main.queue_free()
	await process_frame
	for extent in [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]:
		root.content_scale_size = extent
		root.size = extent
		for language in ["tr","en"]:
			for reduced in [false,true]:
				await create_scene(language)
				main.settings.reduced_motion = reduced
				main.care_motion.duration_scale = 0.65 if reduced else 1.0
				for test_id in ["pinch","water","palm","light"]:
					await fabric_fixture("cotton")
					await tap("FeelTest_"+test_id)
					var apply := named("FeelTestApply")
					var viewport := Rect2(Vector2.ZERO,Vector2(extent))
					require(apply != null and viewport.grow(1).encloses(apply.get_global_rect()),"Accessible test action fits viewport")
					require(main.content.get_parent().get_global_rect().grow(1).encloses(main.current_art.get_global_rect()),"Garment stays visible with tap alternative")
					await tap("FeelTestApply")
					require(main.game.fabric_tests == [test_id] and main.game.coins == 12 and main.game.hearts == 5,"TR/EN and motion modes have identical test outcome")
				if extent.x == 320 and language == "tr" and reduced: await capture("320-tap-result")
				await fabric_fixture("cotton")
				for test_id in ["pinch","water"]:
					await tap("FeelTest_"+test_id)
					if test_id == "pinch" and extent.x == 320 and language == "tr" and reduced: await capture("320-selected-tap")
					await tap("FeelTestApply")
				require(main.game.fabric_tests_left() == 0 and named("FeelTest_palm").disabled and named("FeelTest_light").disabled,"Tap alternative retains the two-test limit")
				main.queue_free()
				await process_frame
	print("Accessible fabric UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
