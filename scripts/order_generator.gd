class_name LaundryOrderGenerator
extends RefCounted

# Builds a customer order: which garments are in the basket and which of them
# carry which stain variant. The same seed always builds the same order, so a
# resumed save and a test see identical baskets.

const Catalog = preload("res://scripts/stain_catalog.gd")
const ProgressionRules = preload("res://scripts/progression_rules.gd")

# The three teaching orders are fixed so onboarding stays predictable.
const ONBOARDING := [
	{"garments": ["white_shirt"], "stains": [{"id": "coffee", "variant": "dried", "piece": 0}]},
	{"garments": ["white_shirt", "silk_blouse", "tshirt"], "stains": [{"id": "wine", "variant": "fresh", "piece": 0}]},
	{"garments": ["white_shirt", "silk_blouse", "tshirt", "wool_sweater", "jeans"], "stains": [{"id": "grass", "variant": "denim", "piece": 4}]},
]

# seen: "stain:variant" keys the player has met; clean_counts: stain id -> times cleaned.
static func generate(completed_orders: int, seed: int, seen: Array, clean_counts: Dictionary) -> Dictionary:
	var stage := ProgressionRules.stage_for(completed_orders)
	if stage < ONBOARDING.size():
		return ONBOARDING[stage].duplicate(true)
	var rng := RandomNumberGenerator.new()
	rng.seed = seed
	var stained_range: Array = ProgressionRules.stained_range(completed_orders)
	var stain_count := rng.randi_range(int(stained_range[0]), int(stained_range[1]))
	var stain_ids := _pick_stains(stain_count, rng, seen, clean_counts)
	var garments: Array[String] = []
	var stains: Array[Dictionary] = []
	for stain_id in stain_ids:
		var variant_id := _pick_variant(stain_id, stage, rng, seen)
		garments.append(Catalog.variant(stain_id, variant_id).garment_type)
		stains.append({"id": stain_id, "variant": variant_id, "piece": stains.size()})
	var pool := Catalog.garment_ids()
	while garments.size() < ProgressionRules.pieces_for(completed_orders):
		garments.append(pool[rng.randi_range(0, pool.size() - 1)])
	# Shuffle the basket so stained pieces are not always first to be sorted.
	var positions := shuffled(range(garments.size()), rng)
	var basket: Array[String] = []
	for position in positions:
		basket.append(garments[position])
	for entry in stains:
		entry.piece = positions.find(entry.piece)
	return {"garments": basket, "stains": stains}

# Keşif introduces one unseen stain per order; later stages still introduce any
# stain that was skipped, then favor the stains cleaned the fewest times.
static func _pick_stains(count: int, rng: RandomNumberGenerator, seen: Array, clean_counts: Dictionary) -> Array[String]:
	var picked: Array[String] = []
	for entry in Catalog.STAINS:
		if not _stain_seen(entry.id, seen):
			picked.append(entry.id)
			break
	var known: Array[String] = []
	for entry in Catalog.STAINS:
		if _stain_seen(entry.id, seen) and not picked.has(entry.id):
			known.append(entry.id)
	while picked.size() < count and not known.is_empty():
		var total := 0.0
		for stain_id in known:
			total += _weight(stain_id, clean_counts)
		var roll := rng.randf() * total
		var choice: String = known[known.size() - 1]
		for stain_id in known:
			roll -= _weight(stain_id, clean_counts)
			if roll <= 0.0:
				choice = stain_id
				break
		picked.append(choice)
		known.erase(choice)
	return picked

static func _weight(stain_id: String, clean_counts: Dictionary) -> float:
	return 1.0 / (1.0 + float(clean_counts.get(stain_id, 0)))

# A variant the player has not met yet is introduced first; otherwise any
# variant allowed at this stage.
static func _pick_variant(stain_id: String, stage: int, rng: RandomNumberGenerator, seen: Array) -> String:
	var allowed: Array[String] = []
	for option in Catalog.stain(stain_id).variants:
		if int(option.stage) <= stage:
			allowed.append(option.id)
	if allowed.is_empty():
		return Catalog.default_variant(stain_id)
	for variant_id in allowed:
		if not seen.has(Catalog.variant_key(stain_id, variant_id)):
			return variant_id
	return allowed[rng.randi_range(0, allowed.size() - 1)]

static func _stain_seen(stain_id: String, seen: Array) -> bool:
	for key in seen:
		if str(key).begins_with(stain_id + ":"):
			return true
	return false

static func shuffled(items: Array, rng: RandomNumberGenerator) -> Array:
	var result := items.duplicate()
	for index in range(result.size() - 1, 0, -1):
		var other := rng.randi_range(0, index)
		var swap = result[index]
		result[index] = result[other]
		result[other] = swap
	return result
