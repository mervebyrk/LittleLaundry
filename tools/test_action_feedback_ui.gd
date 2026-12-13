extends "res://tools/test_release_chain_ui.gd"

func _run() -> void:
	output = "/tmp/ll-action-feedback-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(320, 568)
	root.size = root.content_scale_size
	for language in ["tr", "en"]:
		await _verify_feedback(language, language == "en")
	print("Action feedback UI: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)

func _verify_feedback(language: String, quiet: bool) -> void:
	await create_scene(language)
	main.runtime_timer.stop()
	main.auto_demo = false
	if quiet:
		await press(main.settings_button)
		await ready_ui()
		await tap("SettingsToggle_sound")
		await tap("SettingsToggle_haptics")
		await tap("SettingsToggle_reduced_motion")
		require(not main.feedback_fx.sound_enabled and not main.feedback_fx.haptics_enabled and main.settings.reduced_motion, "Real settings controls change sound, haptics and motion independently")
		await press(main.back_button)
		await ready_ui()
		main._queue_render()
		await ready_ui()
	main.game.announced_rules = {"product": 0, "drying": 0}
	main.game.phase = "formula"
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	await ready_ui()
	var stock: int = main.game.stock.glycerin
	await tap("ProductTile_liquid_soap")
	await tap("WorkPrimary")
	if quiet:
		require(is_zero_approx(main.current_art.rotation), "Reduced-motion rejection leaves the garment still")
	await ready_ui()
	require(main.game.stain_step == main.game.STAIN_PRODUCT_ONE and main.feedback_panel.visible, "Wrong product keeps its step and displays the feedback panel")
	require(main.feedback_label.text == main.game.feedback and not main.feedback_label.text.is_empty(), "The error remains readable independently of sound")
	require(main.feedback_fx._player.stream == (null if quiet else main.feedback_fx._streams.error), "Only the enabled audio channel selects the error cue")
	await capture(language + "-wrong-product")
	await tap("ProductTile_glycerin")
	await tap("WorkPrimary")
	await ready_ui()
	require(main.game.stain_step == main.game.STAIN_ACTION_ONE and main.game.stock.glycerin == stock - 1, "One UI touch applies one real dose")
	require(main.feedback_fx._player.stream == (null if quiet else main.feedback_fx._streams.apply), "Tool use selects its own cue when sound is enabled")
	await capture(language + "-applied-product")

	main.game.phase = "fold"
	main.game.fold_step = 2
	main._queue_render()
	await ready_ui()
	var gold: int = main.game.coins
	await tap("WorkPrimary")
	await ready_ui()
	require(main.game.phase == "delivery" and main.game.coins > gold, "Actual last fold shows a paid delivery")
	require(main.feedback_fx._player.stream == (null if quiet else main.feedback_fx._streams.celebrate), "Delivery retains its own cue with the active preferences")
	require(named("DeliveryResultGold") != null, "Paid delivery is visible without sensory output")
	await capture(language + "-delivery")
	main.queue_free()
	await process_frame

func capture(name: String) -> void:
	RenderingServer.force_draw(false)
	var frame := root.get_texture().get_image()
	require(frame != null and frame.save_png(output.path_join(name + ".png")) == OK, "Captured rendered " + name)
