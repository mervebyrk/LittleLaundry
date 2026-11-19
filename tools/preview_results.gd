extends SceneTree
# Preview fixtures only; user save and live store providers are never used.
func _initialize() -> void:
	open_preview.call_deferred()
func open_preview() -> void:
	var args := OS.get_cmdline_user_args()
	var kind: String = args[0] if not args.is_empty() else "unlock"
	if kind not in ["normal","unlock","final","unpaid","zero-life"]: kind = "unlock"
	var language: String = args[1] if args.size() > 1 and args[1] in ["tr","en"] else "tr"
	root.title = "Little Laundry - Bolum Sonu #26"
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	var main = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true
	main.preview_language = language
	main.dev_tools_enabled = false
	root.add_child(main)
	await process_frame
	if not main.SaveData.load_from_disk(main.game,"/tmp/ll-ui26-fixtures/"+kind+".json"):
		push_error("Run tools/build_result_ui_fixtures.gd before the preview")
		quit(1)
		return
	main.monetization.rewarded_ads_available = false
	main.monetization.store_available = false
	main.active_view = "game"
	main._queue_render()
