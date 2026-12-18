extends RefCounted
# Deterministic offer ordering only. GameState owns eligibility, work and payment.
const KINDS := ["socks", "packing", "buttons", "ironing"]
const STATUSES := ["offered", "accepted", "declined"]

static func eligible_kinds(chapter_index: int) -> Array:
	return KINDS.slice(0, clampi(chapter_index + 1, 1, KINDS.size()))

static func whole(value: Variant, maximum: int = 2147483647) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floorf(float(value)) and value >= 0 and value <= maximum

static func decode(raw: Variant) -> Dictionary:
	if not raw is Dictionary or raw.get("version") != 1: return {}
	if not whole(raw.get("seed")) or not whole(raw.get("sequence"), 1000000): return {}
	if not raw.get("bag") is Array or raw.bag.size() > KINDS.size(): return {}
	var bag: Array = []
	for kind in raw.bag:
		if kind not in KINDS or kind in bag: return {}
		bag.append(kind)
	if raw.get("last_kind", "") not in KINDS + [""]: return {}
	var current: Variant = raw.get("current", {})
	if not current is Dictionary: return {}
	if not current.is_empty():
		if not current.get("id") is String or str(current.id).length() != 32 or not str(current.id).is_valid_hex_number(false): return {}
		if current.get("kind") not in KINDS or current.get("status") not in STATUSES: return {}
		if not current.get("customer") is String or current.customer.is_empty() or current.customer.length() > 100: return {}
		if not whole(current.get("reward")) or not whole(current.get("balance_version")): return {}
		if current.status == "accepted" and (not current.get("job_id") is String or current.job_id.length() != 32): return {}
	var result: Dictionary = raw.duplicate(true)
	# JSON restores integers as floats; canonicalize before deterministic hashing.
	result.version = 1
	result.seed = int(result.seed)
	result.sequence = int(result.sequence)
	if not result.current.is_empty():
		result.current.reward = int(result.current.reward)
		result.current.balance_version = int(result.current.balance_version)
	return result

static func initial(seed: int) -> Dictionary:
	return {"version":1,"seed":posmod(seed,2147483647),"sequence":0,"bag":[],"last_kind":"","current":{}}

static func next(state: Dictionary, eligible: Array, customer: String, reward: int, balance: int, goal_kind := "") -> Dictionary:
	if state.is_empty() or int(state.sequence) >= 1000000: return {}
	var kinds: Array = []
	for kind in KINDS:
		if kind in eligible: kinds.append(kind)
	if kinds.is_empty(): return {}
	var result := state.duplicate(true)
	var bag: Array = []
	for kind in result.bag:
		if kind in kinds: bag.append(kind)
	if bag.is_empty():
		bag = kinds.duplicate()
		var rng := RandomNumberGenerator.new()
		rng.seed = (str(result.seed) + ":" + str(result.sequence)).hash()
		for i in range(bag.size()-1,0,-1):
			var j := rng.randi_range(0,i)
			var swap: String = bag[i]
			bag[i] = bag[j]
			bag[j] = swap
		if bag.size() > 1 and bag[0] == result.last_kind:
			var boundary_first: String = bag[0]
			bag[0] = bag[1]
			bag[1] = boundary_first
	var chosen_kind: String
	if goal_kind in kinds:
		chosen_kind = goal_kind
		bag.erase(chosen_kind)
	else:
		chosen_kind = bag.pop_front()
	result.sequence = int(result.sequence) + 1
	result.last_kind = chosen_kind
	result.bag = bag
	var id := ("customer-offer:%d:%d:%s" % [result.seed,result.sequence,chosen_kind]).sha256_text().substr(0,32)
	result.current = {"id":id,"kind":chosen_kind,"customer":customer,"status":"offered","reward":reward,"balance_version":balance}
	return result
