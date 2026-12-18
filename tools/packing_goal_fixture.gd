extends RefCounted

const Chapters = preload("res://scripts/chapter_progression.gd")
const GOAL_ID := "fixture_packing_delivery"
const GOAL := {"id": GOAL_ID, "job_type": "packing", "event": "delivered",
	"step": "delivery", "count_policy": "distinct_jobs_per_objective", "count": 1,
	"tr": "Bir paketleme işini teslim et", "en": "Deliver one packing job"}

static func catalog() -> Array:
	var definitions := Chapters.CHAPTERS.duplicate(true)
	definitions[1].job_types.append("packing")
	definitions[1].objectives.push_front(GOAL.duplicate())
	return definitions

static func count(progress: Dictionary) -> int:
	for goal in progress.objectives:
		if goal.id == GOAL_ID:
			return int(goal.completed)
	return -1
