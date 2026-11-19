class_name LaundrySaveData
extends RefCounted

const StainCatalog = preload("res://scripts/stain_catalog.gd")

const SAVE_PATH := "user://little_laundry_save.json"
const SAVE_VERSION := 8

static func to_dictionary(game) -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"coins": game.coins,
		"stock": game.stock.duplicate(true),
		"discovered_stains": game.discovered_stains.duplicate(),
		"completed_orders": game.completed_orders,
		"chapters": game.chapters.to_dictionary(),
		"order_job_id": game.order_job_id,
		"order_objective_id": game.order_objective_id,
		"order_chapter_id": game.order_chapter_id,
		"order_care": game.order_care.duplicate(true),
		"last_chapter_change": game.last_chapter_change.duplicate(true),
		"order_seed": game.order_seed,
		"order_garments": game.order_garments.duplicate(),
		"order_stains": game.order_stains.duplicate(true),
		"stain_index": game.stain_index,
		"piece_quality": game.piece_quality.duplicate(),
		"order_assist": game.order_assist,
		"seen_stains": game.seen_stains.duplicate(),
		"cleaned_variants": game.cleaned_variants.duplicate(),
		"stain_clean_counts": game.stain_clean_counts.duplicate(),
		"recent_order_percents": game.recent_order_percents.duplicate(),
		"order_customer": game.order_customer,
		"care_cards": game.care_cards.duplicate(),
		"new_care_cards": game.new_care_cards.duplicate(),
		"equipment": game.equipment.duplicate(),
		"lamp_used": game.lamp_used,
		"phase": game.phase,
		"hearts": game.hearts,
		"next_life_at": game.next_life_at,
		"order_quality": game.order_quality,
		"order_mistakes": game.order_mistakes,
		"last_payment": game.last_payment,
		"last_delivery_accepted": game.last_delivery_accepted,
		"stain_progress": game.stain_progress,
		"stain_step": game.stain_step,
		"stain_action_count": game.stain_action_count,
		"fabric_tests": game.fabric_tests.duplicate(),
		"known_fabrics": game.known_fabrics.duplicate(),
		"order_lives_lost": game.order_lives_lost,
		"charged_wash_mistakes": game.charged_wash_mistakes.duplicate(),
		"announced_rules": game.announced_rules.duplicate(),
		"selected_product": game.selected_product,
		"garment_index": game.garment_index,
		"sorted": game.sorted.duplicate(true),
		"wash_index": game.wash_index,
		"selected_wash_group": game.selected_wash_group,
		"dry_index": game.dry_index,
		"fold_index": game.fold_index,
		"fold_step": game.fold_step,
		"drying_slots": game.drying_slots,
		"folding_slots": game.folding_slots,
		"wash_queue": game.wash_queue.to_dictionary(),
		"side_task_stain_index": game.side_task_stain_index,
		"side_task_step": game.side_task_step,
		"side_task_action_count": game.side_task_action_count,
		"side_tasks_completed": game.side_tasks_completed,
		"processed_transactions": game.processed_transactions.duplicate(),
		"last_rewarded_ad_at": game.last_rewarded_ad_at,
		"support_reward_claimed": game.support_reward_claimed,
		"product_ad_day": game.product_ad_day,
		"product_ads_used": game.product_ads_used,
		"store_revealed": game.store_revealed,
	}

static func apply_dictionary(game, data: Dictionary) -> void:
	game.coins = maxi(0, int(data.get("coins", game.coins)))
	game.completed_orders = maxi(0, int(data.get("completed_orders", game.completed_orders)))
	_apply_order(game, data)
	# Additive v8 fields. Legacy chapter rights migration is handled in #6;
	# missing chapter evidence never invents a completed objective.
	game.chapters = game.ChapterProgression.new()
	if data.get("chapters") is Dictionary:
		game.chapters.apply_dictionary(data.chapters)
	game.order_objective_id = str(data.get("order_objective_id", ""))
	game.order_chapter_id = str(data.get("order_chapter_id", ""))
	var saved_job: String = str(data.get("order_job_id", ""))
	if not saved_job.is_empty():
		game.order_job_id = saved_job
	var care: Variant = data.get("order_care", {})
	if care is Dictionary and care.get("programs") is Dictionary and care.get("drying") is Dictionary and care.get("cleaned") is Array:
		game.order_care = {"programs": {}, "drying": {}, "cleaned": []}
		for group in game.WASH_ORDER:
			if care.programs.get(group, "") in ["normal", "delicate"]:
				game.order_care.programs[group] = care.programs[group]
		for index in range(game.order_garments.size()):
			var key := str(index)
			if care.drying.get(key, "") in ["sun", "shade", "flat"]:
				game.order_care.drying[key] = care.drying[key]
		for value in care.cleaned:
			if (value is int or value is float) and value == int(value) and int(value) >= 0 and int(value) < game.order_stains.size() and not game.order_care.cleaned.has(int(value)):
				game.order_care.cleaned.append(int(value))
	game.last_chapter_change = {}
	var change: Variant = data.get("last_chapter_change", {})
	if change is Dictionary and change.get("before") is Dictionary:
		var previous := int(change.before.get("index", -1))
		if previous >= 0 and previous <= game.chapters.current_index():
			var chapter: Dictionary = game.ChapterProgression.CHAPTERS[previous]
			if change.before.get("chapter_id", "") == chapter.id:
				game.last_chapter_change = {"before": {"index": previous, "chapter_id": chapter.id}, "after": game.chapter_summary()}
	var valid_phases := [game.PHASE_FEEL, game.PHASE_FORMULA, game.PHASE_PREPARE, game.PHASE_SORT, game.PHASE_WASH, game.PHASE_DRY, game.PHASE_FOLD, game.PHASE_DELIVERY]
	var saved_phase := str(data.get("phase", game.phase))
	if saved_phase in valid_phases:
		game.phase = saved_phase
	game.hearts = clampi(int(data.get("hearts", game.hearts)), 0, game.EconomyRules.MAX_LIVES)
	game.next_life_at = maxi(0, int(data.get("next_life_at", game.next_life_at)))
	game.order_mistakes = maxi(0, int(data.get("order_mistakes", game.order_mistakes)))
	game.last_payment = maxi(0, int(data.get("last_payment", game.last_payment)))
	game.last_delivery_accepted = bool(data.get("last_delivery_accepted", game.last_delivery_accepted))
	game.stain_progress = clampi(int(data.get("stain_progress", game.stain_progress)), 0, 100)
	game.stain_step = clampi(int(data.get("stain_step", game.stain_step)), game.STAIN_PRODUCT_ONE, game.STAIN_COMPLETE)
	game.stain_action_count = maxi(0, int(data.get("stain_action_count", game.stain_action_count)))
	game.fabric_tests.clear()
	var saved_tests: Variant = data.get("fabric_tests", [])
	if saved_tests is Array:
		for test_id in saved_tests:
			if StainCatalog.FABRIC_TEST_NAMES.has(str(test_id)) and not game.fabric_tests.has(str(test_id)):
				game.fabric_tests.append(str(test_id))
	game.known_fabrics.clear()
	var saved_fabrics: Variant = data.get("known_fabrics", [])
	if saved_fabrics is Array:
		for fabric_id in saved_fabrics:
			if StainCatalog.FABRICS.has(str(fabric_id)) and not game.known_fabrics.has(str(fabric_id)):
				game.known_fabrics.append(str(fabric_id))
	game.order_lives_lost = clampi(int(data.get("order_lives_lost", 0)), 0, game.EconomyRules.MAX_LIVES_LOST_PER_ORDER)
	game.announced_rules.clear()
	var saved_rules: Variant = data.get("announced_rules", {})
	if saved_rules is Dictionary:
		for rule in saved_rules:
			if str(rule) in game.TOLD_LIFE_RULES:
				game.announced_rules[str(rule)] = maxi(-1, int(saved_rules[rule]))
	game.charged_wash_mistakes.clear()
	for value in data.get("charged_wash_mistakes", []):
		if str(value).get_slice(":", 0) in ["order", "program"] and not game.charged_wash_mistakes.has(str(value)):
			game.charged_wash_mistakes.append(str(value))
	var saved_product := str(data.get("selected_product", ""))
	game.selected_product = saved_product if saved_product.is_empty() or game.PRODUCTS.has(saved_product) else ""
	game.garment_index = clampi(int(data.get("garment_index", game.garment_index)), 0, game.active_garments().size())
	game.wash_index = clampi(int(data.get("wash_index", game.wash_index)), 0, game.active_wash_order().size())
	var saved_group := str(data.get("selected_wash_group", ""))
	game.selected_wash_group = saved_group if saved_group.is_empty() or saved_group in game.active_wash_order() else ""
	game.dry_index = clampi(int(data.get("dry_index", game.dry_index)), 0, game.active_garments().size())
	game.fold_index = clampi(int(data.get("fold_index", game.fold_index)), 0, game.active_garments().size())
	game.fold_step = clampi(int(data.get("fold_step", game.fold_step)), 0, 3)
	game.drying_slots = clampi(int(data.get("drying_slots", game.drying_slots)), 2, game.EconomyRules.station_limit("drying"))
	game.folding_slots = clampi(int(data.get("folding_slots", game.folding_slots)), 1, game.EconomyRules.station_limit("folding"))
	var saved_queue: Variant = data.get("wash_queue", {})
	if saved_queue is Dictionary:
		game.wash_queue.apply_dictionary(saved_queue)
	game.side_task_stain_index = clampi(int(data.get("side_task_stain_index", -1)), -1, game.STAIN_ATLAS.size() - 1)
	game.side_task_step = clampi(int(data.get("side_task_step", game.STAIN_PRODUCT_ONE)), game.STAIN_PRODUCT_ONE, game.STAIN_ACTION_TWO)
	game.side_task_action_count = maxi(0, int(data.get("side_task_action_count", 0)))
	game.side_tasks_completed = clampi(int(data.get("side_tasks_completed", 0)), 0, game.side_care_limit())
	var saved_sorted: Variant = data.get("sorted", {})
	if saved_sorted is Dictionary:
		for group in game.WASH_ORDER:
			if saved_sorted.has(group) and saved_sorted[group] is Array:
				game.sorted[group] = saved_sorted[group].duplicate()
	game.processed_transactions.clear()
	var saved_transactions: Variant = data.get("processed_transactions", [])
	if saved_transactions is Array:
		for transaction_id in saved_transactions:
			var clean_id := str(transaction_id)
			if not clean_id.is_empty() and not game.processed_transactions.has(clean_id):
				game.processed_transactions.append(clean_id)
	game.last_rewarded_ad_at = maxi(0, int(data.get("last_rewarded_ad_at", game.last_rewarded_ad_at)))
	game.support_reward_claimed = bool(data.get("support_reward_claimed", false))
	game.product_ad_day = int(data.get("product_ad_day", -1))
	game.product_ads_used = clampi(int(data.get("product_ads_used", 0)), 0, game.EconomyRules.PRODUCT_AD_DAILY_LIMIT)
	game.store_revealed = bool(data.get("store_revealed", false))
	game.equipment.clear()
	for value in data.get("equipment", []):
		if game.EconomyRules.EQUIPMENT.has(str(value)) and not game.equipment.has(str(value)):
			game.equipment.append(str(value))
	game.lamp_used = bool(data.get("lamp_used", false))
	var saved_stock: Dictionary = data.get("stock", {})
	for product_id in game.PRODUCTS:
		if saved_stock.has(product_id):
			game.stock[product_id] = clampi(int(saved_stock[product_id]), 0, game.shelf_capacity(product_id))
	var saved_stains: Array = data.get("discovered_stains", [])
	game.discovered_stains.clear()
	for stain_id in saved_stains:
		if _is_known_stain(game, str(stain_id)) and not game.discovered_stains.has(str(stain_id)):
			game.discovered_stains.append(str(stain_id))
	_apply_stain_memory(game, data)
	game.refresh_time()

# Restores the basket. Saves from before per-piece orders are rebuilt from
# their size tier and the old one-stain rotation.
static func _apply_order(game, data: Dictionary) -> void:
	var garments: Array = []
	for value in data.get("order_garments", []):
		if not StainCatalog.garment(str(value)).is_empty():
			garments.append(str(value))
	var stains: Array = []
	for value in data.get("order_stains", []):
		if value is Dictionary and StainCatalog.has_variant(str(value.get("id", "")), str(value.get("variant", ""))):
			var piece := int(value.get("piece", -1))
			if piece >= 0 and piece < garments.size():
				var guess := str(value.get("guess", ""))
				stains.append({"id": str(value.id), "variant": str(value.variant), "piece": piece, "guess": guess if StainCatalog.FABRICS.has(guess) else ""})
	if garments.is_empty() or stains.is_empty():
		var tier := clampi(int(data.get("order_complexity_tier", 2)), 0, 2)
		garments = StainCatalog.garment_ids().slice(0, [1, 3, 5][tier])
		var legacy_id: String = StainCatalog.STAINS[game.completed_orders % StainCatalog.STAINS.size()].id
		var legacy_variant := StainCatalog.default_variant(legacy_id)
		var legacy_piece := maxi(0, garments.find(StainCatalog.variant(legacy_id, legacy_variant).garment_type))
		stains = [{"id": legacy_id, "variant": legacy_variant, "piece": legacy_piece}]
	game.order_seed = int(data.get("order_seed", game.order_seed))
	game.set_order(garments, stains)
	game.stain_index = clampi(int(data.get("stain_index", 0)), 0, stains.size() - 1)
	var legacy_quality := clampi(int(data.get("order_quality", 100)), 0, 100)
	var saved_quality: Array = data.get("piece_quality", [])
	for index in range(game.piece_quality.size()):
		game.piece_quality[index] = clampi(int(saved_quality[index]), 0, 100) if index < saved_quality.size() else legacy_quality
	game.order_quality = game.order_percent()
	game.order_assist = bool(data.get("order_assist", false))

static func _apply_stain_memory(game, data: Dictionary) -> void:
	game.seen_stains.clear()
	for value in data.get("seen_stains", []):
		var parts := str(value).split(":")
		if parts.size() == 2 and StainCatalog.has_variant(parts[0], parts[1]) and not game.seen_stains.has(str(value)):
			game.seen_stains.append(str(value))
	# Older saves only remember cleaned stains; the current stain is always met.
	var met: Array = game.discovered_stains.duplicate()
	for stain_id in met:
		if not game.seen_stain_ids().has(stain_id):
			game.seen_stains.append(StainCatalog.variant_key(stain_id, StainCatalog.default_variant(stain_id)))
	var current: Dictionary = game.current_stain()
	var current_key := StainCatalog.variant_key(current.id, current.variant)
	if not game.seen_stains.has(current_key):
		game.seen_stains.append(current_key)
	game.cleaned_variants.clear()
	var saved_cleaned: Variant = data.get("cleaned_variants", null)
	if saved_cleaned is Array:
		for value in saved_cleaned:
			var parts := str(value).split(":")
			if parts.size() == 2 and StainCatalog.has_variant(parts[0], parts[1]) and not game.cleaned_variants.has(str(value)):
				game.cleaned_variants.append(str(value))
	else:
		# Older saves only know which stains were cleaned: count every variant
		# met of those stains as cleaned, so no old recipe turns up as new.
		for key in game.seen_stains:
			if game.discovered_stains.has(key.get_slice(":", 0)):
				game.cleaned_variants.append(key)
	game.stain_clean_counts.clear()
	var saved_counts: Variant = data.get("stain_clean_counts", {})
	if saved_counts is Dictionary:
		for stain_id in saved_counts:
			if _is_known_stain(game, str(stain_id)):
				game.stain_clean_counts[str(stain_id)] = maxi(0, int(saved_counts[stain_id]))
	for stain_id in game.discovered_stains:
		if not game.stain_clean_counts.has(stain_id):
			game.stain_clean_counts[stain_id] = 1
	game.recent_order_percents.clear()
	for value in data.get("recent_order_percents", []):
		game.recent_order_percents.append(clampi(int(value), 0, 100))
	var customer := str(data.get("order_customer", ""))
	game.order_customer = customer if customer in StainCatalog.CUSTOMERS else StainCatalog.CUSTOMERS[absi(game.order_seed) % StainCatalog.CUSTOMERS.size()]
	for field in ["care_cards", "new_care_cards"]:
		var target: Array = game.get(field)
		target.clear()
		for value in data.get(field, []):
			if not StainCatalog.garment(str(value)).is_empty() and not target.has(str(value)):
				target.append(str(value))

static func save_to_disk(game) -> bool:
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		return false
	file.store_string(JSON.stringify(to_dictionary(game)))
	return true

static func load_from_disk(game) -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		return false
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if not parsed is Dictionary:
		return false
	apply_dictionary(game, parsed)
	return true

static func _is_known_stain(game, stain_id: String) -> bool:
	for stain in game.STAIN_ATLAS:
		if stain.id == stain_id:
			return true
	return false
