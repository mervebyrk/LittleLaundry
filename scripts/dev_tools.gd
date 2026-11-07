class_name LaundryDevTools
extends RefCounted

# Cheats for the developer area. main.gd only exposes them in debug builds
# (editor runs and debug exports); release exports never show the area.

const EconomyRules = preload("res://scripts/economy_rules.gd")
const ProgressionRules = preload("res://scripts/progression_rules.gd")
const GameState = preload("res://scripts/game_state.gd")
const SaveData = preload("res://scripts/save_data.gd")

const FAST_WASH_SECONDS := 5

static func add_coins(game, amount: int) -> void:
	game.coins = maxi(0, game.coins + amount)
	_done(game, "Geliştirici: %+d altın." % amount)

static func refill_lives(game) -> void:
	game.hearts = EconomyRules.MAX_LIVES
	game.next_life_at = 0
	_done(game, "Geliştirici: canlar doldu.")

static func fill_all_shelves(game) -> void:
	for product_id in game.PRODUCTS:
		game.stock[product_id] = game.shelf_capacity(product_id)
	_done(game, "Geliştirici: tüm raflar doldu.")

static func reset_product_ads(game) -> void:
	game.product_ads_used = 0
	game.product_ad_day = -1
	_done(game, "Geliştirici: günlük reklam hakları yenilendi.")

static func finish_washes(game, now: int) -> void:
	for job in game.wash_queue.jobs:
		if job.status == "running":
			job.finishes_at = now
	game.refresh_time(now)
	_done(game, "Geliştirici: çalışan yıkamalar bitti.")

static func max_stations(game, now: int) -> void:
	for slot in range(EconomyRules.RENTED_MACHINES):
		game.wash_queue.rental_ends_at[slot] = now + EconomyRules.MACHINE_RENTAL_MAX_SECONDS
	game.drying_slots = EconomyRules.station_limit("drying")
	game.folding_slots = EconomyRules.station_limit("folding")
	for equipment_id in EconomyRules.EQUIPMENT:
		if not game.equipment.has(equipment_id):
			game.equipment.append(equipment_id)
	_done(game, "Geliştirici: kiralık makineler %d dk açık, istasyonlar en üst seviyede, tüm ekipman odada." % roundi(EconomyRules.MACHINE_RENTAL_MAX_SECONDS / 60.0))

static func discover_all_stains(game) -> void:
	for stain in game.STAIN_ATLAS:
		if not game.discovered_stains.has(stain.id):
			game.discovered_stains.append(stain.id)
		game.stain_clean_counts[stain.id] = maxi(1, int(game.stain_clean_counts.get(stain.id, 0)))
		for option in stain.variants:
			var key: String = "%s:%s" % [stain.id, option.id]
			if not game.seen_stains.has(key):
				game.seen_stains.append(key)
			if not game.cleaned_variants.has(key):
				game.cleaned_variants.append(key)
	for garment in game.GARMENTS:
		if not game.care_cards.has(garment.id):
			game.care_cards.append(garment.id)
	_done(game, "Geliştirici: Leke Kitabı ve Bakım Defteri tamamen açık.")

# Jumps to a stage on the progression ladder (0 = first guided order,
# 5 = Uzman) and starts a fresh order for it. The running order is discarded.
static func jump_to_stage(game, stage: int) -> void:
	if not OS.is_debug_build():
		return
	var target := clampi(stage, 0, game.ChapterProgression.CHAPTERS.size() - 1)
	game.chapters = game.ChapterProgression.new()
	game.chapters.apply_permanent_unlocks(game.permanent_unlocks)
	for index in range(target):
		for objective in game.ChapterProgression.CHAPTERS[index].objectives:
			while not game.chapters.chapter_complete(index):
				if not game.chapters.debug_complete_objective(objective.id):
					break
	game.wash_queue.jobs.clear()
	game.last_delivery_accepted = true
	game.hearts = maxi(1, game.hearts)
	game.reset()
	_done(game, "Geliştirici: bölüm %s." % game.chapter_summary().title)

static func complete_chapter_objective(game, objective_id: String) -> bool:
	if not OS.is_debug_build() or not game.chapters.debug_complete_objective(objective_id):
		return false
	# Keep the basket/identity unchanged; only a new order consumes the new pool.
	_done(game, "Geliştirici: hedef tamamlandı.")
	return true

# Overwrites every saved field with a brand-new game, as if the save were deleted.
static func reset_progress(game) -> void:
	SaveData.apply_dictionary(game, SaveData.to_dictionary(GameState.new()))
	game.save_replace_requested = true
	game.wash_queue.jobs.clear()
	_done(game, "Geliştirici: ilerleme sıfırlandı; ilk rehberli siparişten başlıyorsun.")

static func apply_boosts(game, fast_wash: bool, infinite_lives: bool, infinite_stock: bool) -> void:
	game.dev_wash_seconds = FAST_WASH_SECONDS if fast_wash else 0
	game.dev_infinite_lives = infinite_lives
	game.dev_infinite_stock = infinite_stock

static func _done(game, message: String) -> void:
	game.feedback = message
	game.changed.emit()
	game.save_requested.emit()
