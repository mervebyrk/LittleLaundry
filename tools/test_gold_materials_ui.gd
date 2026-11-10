extends "res://tools/test_chapter_ui_playthrough.gd"

# Explicit empty-stock fixtures; purchases use real pointer input.
# Full unmodified first-order pointer playthrough separately covers consumption.
func _run() -> void:
	output = "/tmp/ll-gold-materials-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390, 844)
	root.size = Vector2i(390, 844)
	for language in ["tr", "en"]:
		main = load("res://scenes/Main.tscn").instantiate()
		main.preview_mode = true
		main.preview_language = language
		main.dev_tools_enabled = false
		root.add_child(main)
		await wait_ui()
		# Returning-player fixture: the separate full playthrough covers first-use notices.
		main.game.announced_rules = {"product": 0}
		main.game.coins = 50
		main.game.stock.glycerin = 0
		main.game.stock.liquid_soap = 0
		main.game.phase = "formula"
		main.game.stain_step = 0
		main._queue_render()
		await wait_ui()
		var start: Button = main.find_child("HomeStart", true, false)
		require(start != null, "Home resume control exists")
		await press(start)
		var quote: Label = main.find_child("OrderMaterialQuote", true, false)
		require(quote != null and quote.is_visible_in_tree(), "Empty stock shows material quote: " + language)
		require(quote.text.contains("50") and quote.text.contains("Gl"), "Quote displays actual two-package gold cost")
		await capture(language + "-missing")
		await click("Gliserin al" if language == "tr" else "Buy Glycerin")
		require(main.game.coins == 20 and main.game.stock.glycerin == 4, "Real pointer purchase exchanges 30 gold for four doses")
		await capture(language + "-purchased")
		main.queue_free()
		await process_frame
	print("Gold material pointer UI: %d checks" % checks)
	quit(0)
