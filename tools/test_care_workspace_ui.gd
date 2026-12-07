extends "res://tools/test_final_chapter_chain_ui.gd"
# Two earned orders through actual pointer input. Only wash/animation durations
# are shortened; no phase, inventory, reward or chapter progression is injected.
func _run() -> void:
	output = "/tmp/ll-care-workspace-ui"
	var compact := "--compact" in OS.get_cmdline_user_args()
	if compact:
		output += "-compact"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var extent := Vector2i(320, 568) if compact else Vector2i(390, 760)
	root.content_scale_size = extent
	root.size = extent
	await create_scene("tr")
	accelerate_test_only()
	await ready_ui()
	await capture("workshop")
	await tap("HomeStart")
	var orders := 0
	var seen: Dictionary = {}
	for tick in range(500):
		await clear_teaching()
		var phase: String = main.game.phase
		if compact:
			var scrollbar: VScrollBar = main.content.get_parent().get_v_scroll_bar()
			require(scrollbar.max_value - scrollbar.page <= 1.0, "Earned %s step fits without a scrollbar" % phase)
		var key := "%d-%s" % [orders+1,phase]
		if not seen.has(key):
			seen[key] = true
			if phase in ["feel","formula","prepare"]:
				require(main.active_station != null and main.active_station.kind == "care", "Care angle uses its own table")
				for node in nodes(main):
					if node.get_script() == main.StationArea:
						require(node.kind != "machine", "Care table contains no washer station")
				var progress_row: Node = main.journey_row if compact else main.hearts_pill.get_parent()
				require(main.chapter_button.get_parent() == progress_row, "Care progress shares a header row")
				require(main.chapter_button.accessibility_name.contains("0/") or main.chapter_button.accessibility_name.contains("1/"), "Compact progress retains its full accessible description")
			await capture(key)
		if phase == "delivery":
			orders += 1
			require(main.game.last_delivery_accepted and main.game.last_payment > 0 and main.game.hearts == 5, "Earned delivery preserves payment and lives")
			if orders == 2: break
			await press(named("ChapterUnlockContinue") if not main.game.pending_chapter_notice().is_empty() else named("DeliveryContinue"))
			await ready_ui()
			await buy_required()
		else:
			if phase == "formula" and main.game.stain_step == main.game.STAIN_ACTION_ONE and restart_count == 0:
				await restart_from_disk("active-care")
			await play_one_step()
	require(orders == 2 and main.game.completed_orders == 2, "First two orders finish through rendered InputEvents")
	require(restart_count == 1, "Active care resumes from disk without progression changes")
	print("Care workspace UI: %d checks, %d failures, %d orders" % [checks,failures,orders])
	quit(1 if failures else 0)
