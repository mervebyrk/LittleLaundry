extends RefCounted

const SAVE_KEY := "order_goal_v1"

# Keep this offer immutable so an older order retains its promised terms.
static func offer(job_id: String, chapter_id: String, objective_id: String) -> Dictionary:
	if job_id.is_empty() or chapter_id != "advanced_stains" or objective_id != "sweat_delivery":
		return {}
	return {
		"version": 1,
		"job_id": job_id,
		"minimum_percent": 90,
		"bonus_gold": 5,
		"status": "offered",
	}

static func read(raw: Variant, job_id: String, chapter_id: String, objective_id: String, delivered: bool) -> Dictionary:
	var goal := offer(job_id, chapter_id, objective_id)
	if not raw is Dictionary or goal.is_empty():
		return {}
	for key in ["version", "job_id", "minimum_percent", "bonus_gold"]:
		if raw.get(key) != goal[key]:
			return {}
	var status: Variant = raw.get("status")
	if status == "declined" or (not delivered and status in ["offered", "active"]):
		goal.status = status
		return goal
	if not delivered or status not in ["met", "missed"]:
		return {}
	var quality: Variant = raw.get("quality_percent")
	if (not quality is int and not quality is float) or not is_finite(float(quality)):
		return {}
	if quality < 0 or quality > 100 or quality != floorf(float(quality)):
		return {}
	var final := settle(goal, int(quality))
	return final if final.status == status else {}

static func settle(goal: Dictionary, quality: int) -> Dictionary:
	goal.status = "met" if quality >= int(goal.minimum_percent) else "missed"
	goal.quality_percent = quality
	goal.paid_bonus = int(goal.bonus_gold) if goal.status == "met" else 0
	return goal
