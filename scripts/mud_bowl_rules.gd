extends RefCounted

const SAVE_KEY := "mud_bowl_v1"
const MAX_WATER := 2
const MAX_REVISION := 2147483647

static func initial(job_id: String, stain_index: int) -> Dictionary:
	return {"job_id": job_id, "stain_index": stain_index, "water": 0, "revision": 0, "outcome": "mixing"}

static func read(raw: Variant, job_id: String, stain_index: int, target_water: int) -> Dictionary:
	var result := initial(job_id, stain_index)
	if not raw is Dictionary or raw.get("job_id") != job_id or raw.get("stain_index") != stain_index:
		return result
	if not _integer_in(raw.get("water"), MAX_WATER) or not _integer_in(raw.get("revision"), MAX_REVISION):
		return result
	var outcome: Variant = raw.get("outcome")
	if outcome not in ["mixing", "failed", "ready"]:
		return result
	if (outcome == "ready" and raw.water != target_water) or (outcome == "failed" and raw.water == target_water):
		return result
	result.water = int(raw.water)
	result.revision = int(raw.revision)
	result.outcome = outcome
	return result

static func _integer_in(value: Variant, maximum: int) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and value >= 0 and value <= maximum and value == floorf(float(value))
