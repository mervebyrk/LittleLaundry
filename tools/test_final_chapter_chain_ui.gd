extends "res://tools/test_release_chain_ui.gd"
# Final development-chain acceptance, not a merged-release or physical-device test.
# Production order generation, stock, gold and chapter rules are never skipped.
var restarted_chapters: Array[int] = []
var delivery_deltas: Dictionary = {}
var accepted_quotes: Dictionary = {}
var restart_count := 0

func accelerate_test_only() -> void:
	main.settings.reduced_motion = true
	main.care_motion.duration_scale = 0.1
	main.game.dev_wash_seconds = 1

func evidence() -> Dictionary:
	var g = main.game
	var chapter: Dictionary = g.chapters.to_dictionary()
	# Missing and empty matched-job sets both mean zero progress. Loading
	# materializes empty sets for currently reachable objectives. Keep every
	# nonempty set and processed ID, so lost/duplicated progress still fails.
	for objective_id in chapter.matched_jobs.keys():
		if chapter.matched_jobs[objective_id].is_empty(): chapter.matched_jobs.erase(objective_id)
	# Canonicalize JSON numbers on both sides; int-vs-float import is not progress.
	return JSON.parse_string(JSON.stringify({
		"job":g.order_job_id,"chapter":chapter,"chapter_summary":g.chapter_summary(),"phase":g.phase,
		"stain":g.stain_index,"step":g.stain_step,"repeats":g.stain_action_count,
		"garments":g.order_garments,"stains":g.order_stains,
		"coins":g.coins,"stock":g.stock,"quality":g.piece_quality,"hearts":g.hearts,
		"orders":g.completed_orders,"quote":g.order_reward_quote(),
		"ledger":g.order_economy_ledger(),"payment":g.last_payment,
		"notice":g.pending_chapter_notice(),"delivered":g.delivered_order_ids,
	}))

func restart_from_disk(tag: String) -> void:
	await ready_ui()
	var before := evidence()
	var path := output + "/" + tag + ".json"
	require(Save.save_to_disk(main.game,path),"Atomic native checkpoint: " + tag)
	require(not FileAccess.get_sha256(path).is_empty(),"Saved checkpoint has a checksum")
	main.queue_free()
	await process_frame
	await create_scene("tr")
	require(Save.load_from_disk(main.game,path),"Load checkpoint into a fresh scene: " + tag)
	accelerate_test_only()
	var after := evidence()
	if after != before:
		var diff := {}
		for key in before:
			if before[key] != after[key]: diff[key] = {"before":before[key],"after":after[key]}
		var file := FileAccess.open(output + "/" + tag + "-difference.json",FileAccess.WRITE)
		file.store_string(JSON.stringify(diff,"  "))
	require(after == before,"Fresh scene preserves order, quote, gold, stock and chapter evidence")
	main._queue_render()
	await ready_ui()
	await tap("HomeStart")
	await clear_teaching()
	require(evidence() == before,"Native resume cannot pay or progress the loaded order")
	restart_count += 1

func _run() -> void:
	output = "/tmp/ll-final-chapter-chain-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	await create_scene("tr")
	accelerate_test_only()
	await create_timer(0.8).timeout
	await ready_ui()
	await tap("HomeStart")
	var orders := 0
	var visited: Array[int] = [0]
	for tick in range(1800):
		await ready_ui()
		var g = main.game
		var job: String = g.order_job_id
		if not accepted_quotes.has(job): accepted_quotes[job] = g.order_reward_quote().duplicate(true)
		require(g.order_reward_quote() == accepted_quotes[job],"Accepted order price stays fixed through all work steps")
		if g.phase == "delivery":
			orders += 1
			var after: Dictionary = g.chapter_summary()
			if not visited.has(after.index): visited.append(after.index)
			require(g.last_delivery_accepted and g.last_payment > 0 and g.hearts == 5,"Correct native delivery earns gold and counts as accepted")
			require(delivery_deltas.get(job,-1) == g.last_payment,"Wallet increases by actual payment exactly at final fold")
			var reward: Dictionary = g.order_reward_result()
			require(not reward.is_empty() and int(reward.gross) == g.last_payment,"Frozen result equals the actual wallet payment")
			require(named("DeliveryResultGold").text == main.tr("%d altın") % g.last_payment,"Visible result shows the exact gold actually paid")
			require(g.processed_transactions.is_empty() and g.product_ads_used == 0,"No ad, IAP or debug gold is needed")
			await restart_from_disk("delivery-%02d" % orders)
			await capture("delivery-%02d-chapter-%d" % [orders,after.index+1])
			if after.finished: break
			var next: Button = named("ChapterUnlockContinue") if not main.game.pending_chapter_notice().is_empty() else named("DeliveryContinue")
			require(next != null,"Loaded receipt has a reachable Continue action")
			var delayed: Callable = next.pressed.get_connections()[0].callable
			await press(next)
			await ready_ui()
			var after_continue := evidence()
			require(main.game.order_job_id != job,"Continue creates exactly one new basket")
			delayed.call()
			delayed.call()
			await ready_ui()
			require(evidence() == after_continue,"Old receipt cannot skip new basket, pay again or progress targets")
			await buy_required()
		else:
			var chapter: int = int(g.chapter_summary().index)
			if g.phase == "formula" and g.stain_step == g.STAIN_ACTION_ONE and not restarted_chapters.has(chapter):
				restarted_chapters.append(chapter)
				await restart_from_disk("chapter-%d-active-care" % [chapter+1])
				await capture("chapter-%d-active-care" % [chapter+1])
			var before_gold: int = main.game.coins
			await play_one_step()
			if main.game.phase == "delivery": delivery_deltas[main.game.order_job_id] = main.game.coins - before_gold
		require(main.game.coins >= 0 and main.game.hearts == 5,"Real job income covers all required material purchases")
	require(main.game.chapter_summary().finished and visited == [0,1,2,3,4,5],"Latest UI completes every chapter in the actual game")
	require(restarted_chapters == [0,1,2,3,4,5],"Every chapter resumes active care from disk")
	require(orders <= 12 and restart_count == orders + 6,"Bounded orders and all delivery/active checkpoints were verified")
	await capture("all-chapters-finished")
	print("Final chapter chain UI: %d checks, %d failures, %d orders, %d restarts" % [checks,failures,orders,restart_count])
	quit(1 if failures else 0)
