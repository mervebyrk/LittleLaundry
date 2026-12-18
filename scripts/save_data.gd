class_name LaundrySaveData
extends RefCounted

const Chapters = preload("res://scripts/chapter_progression.gd")
const Economy = preload("res://scripts/economy_rules.gd")
const LegacyProgression = preload("res://scripts/progression_rules.gd")
const StainCatalog = preload("res://scripts/stain_catalog.gd")
const MainOrderContextData = preload("res://scripts/main_order_context_data.gd")

const SAVE_PATH := "user://little_laundry_save.json"
const SINGLE_ORDER_SAVE_VERSION := 9
const SAVE_VERSION := 10
const BACKUP_SUFFIX := ".bak"
const TEMP_SUFFIX := ".tmp"
const REQUIRED_FIELDS := [
	"legacy_free_play", "extensions", "version", "migration_info", "side_task_recipe_id",
	"coins", "stock", "discovered_stains", "completed_orders", "chapters",
	"permanent_unlocks", "order_job_id", "delivered_order_ids", "order_objective_id", "order_chapter_id",
	"order_care", "last_chapter_change", "order_seed", "order_garments", "order_stains",
	"stain_index", "piece_quality", "order_assist", "seen_stains", "cleaned_variants",
	"stain_clean_counts", "recent_order_percents", "order_customer", "care_cards", "new_care_cards",
	"equipment", "lamp_used", "phase", "hearts", "next_life_at",
	"order_quality", "order_mistakes", "last_payment", "last_delivery_accepted", "stain_progress",
	"stain_step", "stain_action_count", "fabric_tests", "known_fabrics", "order_lives_lost",
	"charged_wash_mistakes", "announced_rules", "selected_product", "garment_index", "sorted",
	"wash_index", "selected_wash_group", "dry_index", "fold_index", "fold_step",
	"drying_slots", "folding_slots", "wash_queue", "side_task_stain_index", "side_task_step",
	"side_task_action_count", "side_tasks_completed", "processed_transactions", "last_rewarded_ad_at", "support_reward_claimed",
	"product_ad_day", "product_ads_used", "store_revealed",
]
const ARRAY_FIELDS := [
	"discovered_stains", "order_garments", "order_stains", "piece_quality", "seen_stains",
	"cleaned_variants", "recent_order_percents", "care_cards", "new_care_cards", "equipment",
	"fabric_tests", "known_fabrics", "charged_wash_mistakes", "processed_transactions", "delivered_order_ids",
]
const DICT_FIELDS := [
	"extensions", "stock", "chapters", "permanent_unlocks", "order_care",
	"last_chapter_change", "stain_clean_counts", "announced_rules", "sorted", "wash_queue",
	"migration_info",
]
const STRING_FIELDS := [
	"phase", "selected_product", "selected_wash_group", "order_customer", "order_job_id",
	"order_objective_id", "order_chapter_id", "side_task_recipe_id",
]
const BOOL_FIELDS := ["legacy_free_play", "order_assist", "lamp_used", "last_delivery_accepted", "support_reward_claimed", "store_revealed"]
const NUMBER_FIELDS := [
	"version", "coins", "completed_orders", "order_seed", "stain_index",
	"hearts", "next_life_at", "order_quality", "order_mistakes", "last_payment",
	"stain_progress", "stain_step", "stain_action_count", "order_lives_lost", "garment_index",
	"wash_index", "dry_index", "fold_index", "fold_step", "drying_slots",
	"folding_slots", "side_task_stain_index", "side_task_step", "side_task_action_count", "side_tasks_completed",
	"last_rewarded_ad_at", "product_ad_day", "product_ads_used",
]
const STRING_ARRAY_FIELDS := [
	"discovered_stains", "order_garments", "seen_stains", "cleaned_variants", "care_cards",
	"new_care_cards", "equipment", "fabric_tests", "known_fabrics", "charged_wash_mistakes",
	"processed_transactions", "delivered_order_ids",
]


static func to_dictionary(game) -> Dictionary:
	return {
		"version": SAVE_VERSION if game.save_extensions.has(MainOrderContextData.SAVE_KEY) else SINGLE_ORDER_SAVE_VERSION,
		"migration_info": game.migration_info.duplicate(true),
		"legacy_free_play": game.legacy_free_play,
		"extensions": game.save_extensions.duplicate(true),
		"side_task_recipe_id": "" if game.side_task_stain_index < 0 else StainCatalog.variant_key(game.current_side_stain().id, game.current_side_stain().variant),
		"coins": game.coins,
		"stock": game.stock.duplicate(true),
		"discovered_stains": game.discovered_stains.duplicate(),
		"completed_orders": game.completed_orders,
		"chapters": game.chapters.to_dictionary(),
		"permanent_unlocks": game.permanent_unlocks.duplicate(true),
		"order_job_id": game.order_job_id,
		"delivered_order_ids": game.delivered_order_ids.duplicate(),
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

static func apply_dictionary(game, data: Dictionary, refresh_clock := true) -> bool:
	var normalized := _migrate_and_validate(data)
	if normalized.is_empty(): return false
	data = normalized
	game.save_blocked = false
	game.save_replace_requested = false
	game.save_warning = ""
	game.migration_info = data.get("migration_info", {}).duplicate(true)
	game.legacy_free_play = bool(data.get("legacy_free_play", false)) and bool(game.migration_info.get("legacy_access", false))
	game.save_extensions = data.get("extensions", {}).duplicate(true)
	game.coins = maxi(0, int(data.get("coins", game.coins)))
	game.completed_orders = maxi(0, int(data.get("completed_orders", game.completed_orders)))
	_apply_order(game, data)
	# Additive v8 fields. Legacy chapter rights migration is handled in #6;
	# missing chapter evidence never invents a completed objective.
	game.chapters = game.ChapterProgression.new()
	if data.get("chapters") is Dictionary:
		game.chapters.apply_dictionary(data.chapters)
	game.permanent_unlocks = _sanitize_unlocks(data.get("permanent_unlocks", {}))
	game.chapters.apply_permanent_unlocks(game.permanent_unlocks)
	game.order_objective_id = str(data.get("order_objective_id", ""))
	game.order_chapter_id = str(data.get("order_chapter_id", ""))
	var saved_job: String = str(data.get("order_job_id", ""))
	if not saved_job.is_empty():
		game.order_job_id = saved_job
	# set_order initializes fresh order terms. Restore the saved quote, goal
	# and ledger, keeping any absent legacy evidence absent.
	for key in ["order_economy_v1","reward_quote_v1",game.OrderGoalRules.SAVE_KEY]:
		if data.get("extensions", {}).has(key):
			game.save_extensions[key] = data.extensions[key].duplicate(true) if data.extensions[key] is Dictionary else {}
		else: game.save_extensions.erase(key)
	game.ensure_order_reward_quote()
	game.delivered_order_ids.clear()
	var delivered_seen: Dictionary = {}
	for value in data.get("delivered_order_ids", []):
		var job_id := str(value)
		if _valid_job_id(job_id) and not delivered_seen.has(job_id):
			game.delivered_order_ids.append(job_id)
			delivered_seen[job_id] = true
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
	game.side_task_stain_index = -1
	game.side_task_variant_id = ""
	var side_key: String = data.get("side_task_recipe_id", "")
	if not side_key.is_empty():
		for index in range(game.STAIN_ATLAS.size()):
			if game.STAIN_ATLAS[index].id == side_key.get_slice(":", 0):
				game.side_task_stain_index = index
				game.side_task_variant_id = side_key.get_slice(":",1)
	game.side_task_step = clampi(int(data.get("side_task_step", game.STAIN_PRODUCT_ONE)), game.STAIN_PRODUCT_ONE, game.STAIN_ACTION_TWO)
	if not game.current_side_stain().is_empty() and game.current_side_stain().product_one.is_empty() and game.side_task_step < game.STAIN_PRODUCT_TWO:
		game.side_task_step = game.STAIN_PRODUCT_TWO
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
			game.stock[product_id] = maxi(0, int(saved_stock[product_id]))
	var saved_stains: Array = data.get("discovered_stains", [])
	game.discovered_stains.clear()
	for stain_id in saved_stains:
		if _is_known_stain(game, str(stain_id)) and not game.discovered_stains.has(str(stain_id)):
			game.discovered_stains.append(str(stain_id))
	_apply_stain_memory(game, data)
	if refresh_clock:
		game.refresh_time()
	return true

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
	game.set_order(garments, stains, str(data.get("order_job_id", "")))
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

# Same-directory rename is the commit boundary. Never delete/replace the last
# valid snapshot before the replacement is fully written and checked.
static func save_to_disk(game, path: String = SAVE_PATH) -> bool:
	var previous: Variant = _read_json(path)
	if (game.save_blocked or _unsupported(previous)) and not game.save_replace_requested:
		game.save_warning = "Bu kayıt daha yeni bir sürümden. Oyunu güncelle; dosya korunuyor."
		return false
	var snapshot := to_dictionary(game)
	if _migrate_and_validate(snapshot).is_empty():
		game.save_warning = "İlerleme kaydedilemedi. Mevcut kayıt dosyaları korundu."
		return false
	var temporary := path + TEMP_SUFFIX
	if not _write_checked(temporary, snapshot):
		game.save_warning = "İlerleme kaydedilemedi. Mevcut kayıt dosyaları korundu."
		return false
	# Corrupt primaries must never overwrite a good backup after recovery.
	if game.save_replace_requested or (previous is Dictionary and not _migrate_and_validate(previous).is_empty()):
		var backup_temp := path + BACKUP_SUFFIX + TEMP_SUFFIX
		# An explicit full reset must not resurrect old rights from its backup.
		var backup_data: Dictionary = snapshot if game.save_replace_requested else previous
		if not _write_checked(backup_temp, backup_data) or DirAccess.rename_absolute(backup_temp, path + BACKUP_SUFFIX) != OK:
			DirAccess.remove_absolute(temporary)
			game.save_warning = "İlerleme kaydedilemedi. Mevcut kayıt dosyaları korundu."
			return false
	if DirAccess.rename_absolute(temporary, path) != OK:
		DirAccess.remove_absolute(temporary)
		game.save_warning = "İlerleme kaydedilemedi. Mevcut kayıt dosyaları korundu."
		return false
	game.save_replace_requested = false
	game.save_blocked = false
	game.save_warning = ""
	return true

static func _write_checked(path: String, data: Dictionary) -> bool:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null: return false
	var payload := JSON.stringify(data)
	var encoded := JSON.stringify({"format": 1, "payload_json": payload, "sha256": payload.sha256_text()})
	file.store_string(encoded)
	file.flush()
	var ok := file.get_error() == OK
	file = null
	if not ok: return false
	# Read back bytes before promoting a snapshot; a partial write cannot commit.
	return FileAccess.get_file_as_string(path) == encoded

static func _read_json(path: String) -> Variant:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null: return null
	var json := JSON.new()
	if json.parse(file.get_as_text()) != OK: return null
	var data: Variant = json.data
	if data is Dictionary and data.has("format"):
		if _integer(data.format) and int(data.format) > 1: return {"version": SAVE_VERSION + 1}
		if data.get("format") != 1 or not data.get("payload_json") is String or not data.get("sha256") is String: return null
		if data.payload_json.sha256_text() != data.sha256: return null
		var payload := JSON.new()
		if payload.parse(data.payload_json) != OK: return null
		return payload.data
	# v1-v8 were plain JSON. Plain future saves are still detected and protected.
	if data is Dictionary and _integer(data.get("version")) and int(data.version) in [SINGLE_ORDER_SAVE_VERSION, SAVE_VERSION]: return null
	return data

static func _unsupported(data: Variant) -> bool:
	if not data is Dictionary: return false
	if _integer(data.get("version")) and int(data.version) > SAVE_VERSION: return true
	var chapter: Variant = data.get("chapters")
	if chapter is Dictionary and _integer(chapter.get("version")) and int(chapter.version) > Chapters.CATALOG_VERSION:
		return true
	var extensions: Variant = data.get("extensions")
	if extensions is Dictionary:
		var context: Variant = extensions.get(MainOrderContextData.SAVE_KEY)
		return context is Dictionary and _integer(context.get("version")) and int(context.version) > MainOrderContextData.VERSION
	return false

static func load_from_disk(game, path: String = SAVE_PATH) -> bool:
	var existed := false
	for candidate in [path, path + BACKUP_SUFFIX]:
		if not FileAccess.file_exists(candidate): continue
		existed = true
		var parsed: Variant = _read_json(candidate)
		if _unsupported(parsed):
			game.save_blocked = true
			game.save_warning = "Bu kayıt daha yeni bir sürümden. Oyunu güncelle; dosya korunuyor."
			return false
		if parsed is Dictionary and apply_dictionary(game, parsed):
			if candidate != path:
				game.save_warning = "İlerleme son sağlam yedekten kurtarıldı."
			return true
	if existed:
		game.save_blocked = true
		game.save_warning = "Kayıt okunamadı. Dosyalar korunuyor; yeni ilerleme kaydedilmiyor."
	return false

static func _integer(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floor(float(value)) and abs(float(value)) < 9007199254740992.0

static func _migrate_and_validate(source: Variant) -> Dictionary:
	if not source is Dictionary or not _integer(source.get("version")): return {}
	var version := int(source.version)
	if version < 1 or version > SAVE_VERSION or _unsupported(source): return {}
	var data: Dictionary = source.duplicate(true)
	# Validate every provided container before any mutation of the live model.
	if not _valid_field_types(data): return {}
	if version >= SINGLE_ORDER_SAVE_VERSION:
		for field in REQUIRED_FIELDS:
			if not data.has(field): return {}
	if data.get("extensions", {}).has(MainOrderContextData.SAVE_KEY) != (version == SAVE_VERSION):
		return {}
	if version < SINGLE_ORDER_SAVE_VERSION:
		# Saves predating machine slots implicitly used the first machine.
		var queue: Dictionary = data.get("wash_queue", {})
		if queue.get("jobs", []) is Array:
			for job in queue.get("jobs", []):
				if job is Dictionary and not job.has("machine"):
					job["machine"] = 0
	if not _valid_nested(data): return {}
	if version < SINGLE_ORDER_SAVE_VERSION:
		var legacy_access := version <= 7 or str(data.get("order_chapter_id", "")).is_empty()
		data["permanent_unlocks"] = _legacy_unlocks(data) if legacy_access else _sanitize_unlocks(data.get("permanent_unlocks", {}))
		data["migration_info"] = {"from_version": version, "legacy_access": legacy_access}
		data["legacy_free_play"] = legacy_access
		var job: String = str(data.get("order_job_id", ""))
		if not _valid_job_id(job):
			job = "legacy:" + JSON.stringify([data.get("completed_orders", 0), data.get("order_seed", 0), data.get("order_garments", []), data.get("order_stains", [])]).sha256_text()
		data["order_job_id"] = job
		data["delivered_order_ids"] = data.get("delivered_order_ids", [])
		if data.get("phase", "") == "delivery" and not data.delivered_order_ids.has(job):
			data.delivered_order_ids.append(job)
		# A persisted delivery screen is evidence of delivery; recipe discovery
		# alone is not. Never infer special program/drying/sorting achievements.
		if data.get("chapters", {}).is_empty() and data.get("phase", "") == "delivery" and int(data.get("completed_orders", 0)) > 0:
			data["chapters"] = _legacy_delivery_progress(data, job)
		var side := int(data.get("side_task_stain_index", -1))
		if side >= 0 and side < StainCatalog.STAINS.size():
			var id: String = StainCatalog.STAINS[side].id
			data["side_task_recipe_id"] = StainCatalog.variant_key(id, StainCatalog.default_variant(id))
		else:
			data["side_task_recipe_id"] = ""
	# Preserve obsolete/unrecognized data without granting invented gameplay rights.
	var extensions: Dictionary = data.get("extensions", {}).duplicate(true)
	for key in data:
		if key not in REQUIRED_FIELDS:
			extensions[key] = data[key]
	var retired_stock: Dictionary = extensions.get("retired_stock", {}) if extensions.get("retired_stock", {}) is Dictionary else {}
	for key in data.get("stock", {}):
		if not Chapters._valid_unlock("products", str(key)):
			retired_stock[key] = data.stock[key]
	if not retired_stock.is_empty(): extensions["retired_stock"] = retired_stock
	var retired: Array = extensions.get("retired_equipment", []) if extensions.get("retired_equipment", []) is Array else []
	for key in data.get("equipment", []):
		if not Economy.EQUIPMENT.has(key) and not retired.has(key): retired.append(key)
	if not retired.is_empty(): extensions["retired_equipment"] = retired
	var known_objectives: Dictionary = {}
	for chapter in Chapters.CHAPTERS:
		for objective in chapter.objectives:
			known_objectives[objective.id] = true
	var archived: Dictionary = extensions.get("retired_objectives", {}) if extensions.get("retired_objectives", {}) is Dictionary else {}
	for key in data.get("chapters", {}).get("matched_jobs", {}):
		if not known_objectives.has(key):
			archived[key] = data.chapters.matched_jobs[key]
	if not archived.is_empty(): extensions["retired_objectives"] = archived
	var retired_access: Dictionary = extensions.get("retired_access", {}) if extensions.get("retired_access", {}) is Dictionary else {}
	for field in ["products", "garments", "recipes", "features"]:
		for value in source.get("permanent_unlocks", {}).get(field, []):
			if not Chapters._valid_unlock(field, value):
				if not retired_access.has(field): retired_access[field] = []
				if not retired_access[field].has(value): retired_access[field].append(value)
	if not retired_access.is_empty(): extensions["retired_access"] = retired_access
	data["extensions"] = extensions
	data["version"] = maxi(SINGLE_ORDER_SAVE_VERSION, version)
	if not _valid_main_order_contexts(data): return {}
	return data

static func valid_snapshot(data: Dictionary) -> bool:
	return not _migrate_and_validate(data).is_empty()

static func _valid_field_types(data: Dictionary) -> bool:
	for field in ARRAY_FIELDS:
		if data.has(field) and not data[field] is Array: return false
	for field in DICT_FIELDS:
		if data.has(field) and not data[field] is Dictionary: return false
	for field in NUMBER_FIELDS:
		if data.has(field) and not _integer(data[field]): return false
	for field in STRING_FIELDS:
		if data.has(field) and not data[field] is String: return false
	for field in BOOL_FIELDS:
		if data.has(field) and not data[field] is bool: return false
	return true

static func _valid_main_order_contexts(data: Dictionary) -> bool:
	if not data.extensions.has(MainOrderContextData.SAVE_KEY):
		return true
	var state: Variant = data.extensions[MainOrderContextData.SAVE_KEY]
	if not MainOrderContextData.valid_shape(state, data.order_job_id):
		return false
	var second := data.duplicate()
	second.merge(state.standby.order, true)
	return _valid_field_types(second) and _valid_nested(second) \
		and _valid_context_order(data, int(state.active_wash_key)) and _valid_context_order(second, int(state.standby.wash_key))

static func _valid_context_order(data: Dictionary, wash_key: int) -> bool:
	if data.piece_quality.size() != data.order_garments.size():
		return false
	if (data.phase == "delivery") != data.delivered_order_ids.has(data.order_job_id):
		return false
	if data.phase == "wash":
		var groups: Array[String] = []
		for load in data.wash_queue.jobs:
			if int(load.order_id) == wash_key:
				if groups.has(load.group):
					return false
				groups.append(load.group)
		return data.wash_index == groups.size()
	if data.phase == "fold":
		var index := int(data.fold_index)
		if index < 0 or index >= data.order_garments.size():
			return false
		var sequence: Array = StainCatalog.garment(data.order_garments[index]).fold
		return data.fold_step >= 0 and data.fold_step < sequence.size()
	return true

static func _valid_nested(data: Dictionary) -> bool:
	if int(data.version) >= SINGLE_ORDER_SAVE_VERSION:
		if data.chapters.is_empty(): return false
		for field in ["version", "matched_jobs", "processed_jobs"]:
			if not data.chapters.has(field): return false
		for field in ["next_job_id", "jobs", "rental_ends_at"]:
			if not data.wash_queue.has(field): return false
		for field in ["programs", "drying", "cleaned"]:
			if not data.order_care.has(field): return false
		for product in StainCatalog.formula_products():
			if not data.stock.has(product): return false
	var info: Dictionary = data.get("migration_info", {})
	if info.has("legacy_access") and not info.legacy_access is bool: return false
	if info.has("from_version") and not _integer(info.from_version): return false
	var phases := ["feel", "formula", "prepare", "sort", "wash", "dry", "fold", "delivery"]
	if data.has("phase") and data.phase not in phases: return false
	for field in ["stock", "stain_clean_counts"]:
		for value in data.get(field, {}).values():
			if not _integer(value): return false
	for field in STRING_ARRAY_FIELDS:
		for value in data.get(field, []):
			if not value is String: return false
	for field in ["piece_quality", "recent_order_percents"]:
		for value in data.get(field, []):
			if not _integer(value): return false
	for id in data.get("order_garments", []):
		if StainCatalog.garment(id).is_empty(): return false
	for entry in data.get("order_stains", []):
		if not entry is Dictionary or not _integer(entry.get("piece")): return false
		if not entry.get("id") is String or not entry.get("variant") is String: return false
		if not StainCatalog.has_variant(entry.id, entry.variant): return false
		if int(entry.piece) < 0 or int(entry.piece) >= data.get("order_garments", []).size(): return false
	var queue: Dictionary = data.get("wash_queue", {})
	if queue.has("next_job_id") and not _integer(queue.next_job_id): return false
	if not queue.get("jobs", []) is Array or not queue.get("rental_ends_at", []) is Array: return false
	for time in queue.get("rental_ends_at", []):
		if not _integer(time): return false
	for job in queue.get("jobs", []):
		if not job is Dictionary: return false
		for key in ["id", "order_id", "machine", "started_at", "finishes_at"]:
			if not _integer(job.get(key)): return false
		if job.get("group") not in ["white", "colored", "dark"] or job.get("program") not in ["normal", "delicate"] or job.get("status") not in ["running", "ready"]: return false
	for values in data.get("sorted", {}).values():
		if not values is Array: return false
	for value in data.get("announced_rules", {}).values():
		if not _integer(value): return false
	var care: Dictionary = data.get("order_care", {})
	if not care.get("cleaned", []) is Array or not care.get("programs", {}) is Dictionary or not care.get("drying", {}) is Dictionary: return false
	for index in care.get("cleaned", []):
		if not _integer(index): return false
	var chapters: Dictionary = data.get("chapters", {})
	if not chapters.is_empty():
		if not _integer(chapters.get("version")) or int(chapters.version) != Chapters.CATALOG_VERSION: return false
		if not chapters.get("matched_jobs", {}) is Dictionary or not chapters.get("processed_jobs", []) is Array: return false
		for values in chapters.get("matched_jobs", {}).values():
			if not values is Array: return false
			for value in values:
				if not value is String: return false
		for value in chapters.get("processed_jobs", []):
			if not value is String: return false
	for field in ["products", "garments", "recipes", "features"]:
		var values: Variant = data.get("permanent_unlocks", {}).get(field, [])
		if not values is Array: return false
		for value in values:
			if not value is String: return false
	var change: Dictionary = data.get("last_chapter_change", {})
	if change.has("before"):
		if not change.before is Dictionary or not _integer(change.before.get("index")): return false
	var side: String = data.get("side_task_recipe_id", "")
	if not side.is_empty():
		if not StainCatalog.has_variant(side.get_slice(":", 0), side.get_slice(":", 1)): return false
		if side.get_slice_count(":") != 2: return false
	if int(data.version) >= SINGLE_ORDER_SAVE_VERSION:
		if not _valid_job_id(data.order_job_id) or data.order_garments.is_empty() or data.order_stains.is_empty(): return false
		for value in data.delivered_order_ids:
			if not _valid_job_id(value): return false
	return true

static func _legacy_delivery_progress(data: Dictionary, job: String) -> Dictionary:
	var chapters := Chapters.new()
	var pieces: Array[Dictionary] = []
	for entry in data.get("order_stains", []):
		var garment: String = data.get("order_garments", [])[int(entry.piece)]
		var recipe: Dictionary = StainCatalog.variant(entry.id, entry.variant)
		if recipe.garment_type == garment:
			pieces.append({"garment": garment, "recipe": StainCatalog.variant_key(entry.id, entry.variant)})
	chapters.record_delivery({"job_id": job, "kind": "main", "status": "delivered", "pieces": pieces})
	return chapters.to_dictionary()

static func _legacy_unlocks(data: Dictionary) -> Dictionary:
	var result := _sanitize_unlocks(data.get("permanent_unlocks", {}))
	var completed := maxi(0, int(data.get("completed_orders", 0)))
	for feature in ["closet", "room", "side_care", "offers", "store"]:
		if LegacyProgression.feature_unlocked(feature, completed) and not result.features.has(feature): result.features.append(feature)
	var garment_ids: Array = data.get("order_garments", []) + data.get("care_cards", [])
	if completed >= 2:
		garment_ids.append_array(StainCatalog.garment_ids())
	elif completed >= 1:
		garment_ids.append_array(["white_shirt", "silk_blouse", "tshirt"])
	for garment in garment_ids:
		if not result.garments.has(garment): result.garments.append(garment)
	var keys: Array = data.get("seen_stains", []) + data.get("cleaned_variants", [])
	for entry in data.get("order_stains", []):
		keys.append(StainCatalog.variant_key(entry.id, entry.variant))
	if completed >= 3:
		for stain in StainCatalog.STAINS:
			for option in stain.variants:
				if int(option.stage) <= LegacyProgression.stage_for(completed):
					keys.append(StainCatalog.variant_key(stain.id, option.id))
		result.products = StainCatalog.formula_products()
	for key in keys:
		if not key is String or not StainCatalog.has_variant(key.get_slice(":", 0), key.get_slice(":", 1)): continue
		if not result.recipes.has(key): result.recipes.append(key)
		var recipe: Dictionary = StainCatalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
		if not result.garments.has(recipe.garment_type): result.garments.append(recipe.garment_type)
		for product in [recipe.product_one, recipe.product_two]:
			if not product.is_empty() and not result.products.has(product): result.products.append(product)
	return _sanitize_unlocks(result)

static func _sanitize_unlocks(source: Variant) -> Dictionary:
	var result := {"products": [], "garments": [], "recipes": [], "features": []}
	if not source is Dictionary: return result
	for field in result:
		var values: Variant = source.get(field, [])
		if values is Array:
			for value in values:
				var id := str(value)
				if Chapters._valid_unlock(field, id) and not result[field].has(id): result[field].append(id)
	return result

static func _valid_job_id(id: String) -> bool:
	return id.length() >= 8 and id.length() <= 128 and id.strip_edges() == id

static func _is_known_stain(game, stain_id: String) -> bool:
	for stain in game.STAIN_ATLAS:
		if stain.id == stain_id:
			return true
	return false
