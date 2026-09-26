class_name LaundryWashQueue
extends RefCounted

const EconomyRules = preload("res://scripts/economy_rules.gd")

var slots := 1
var jobs: Array[Dictionary] = []
var next_job_id := 1

func configure(machine_slots: int) -> void:
	slots = clampi(machine_slots, 1, EconomyRules.station_limit("machine"))

func refresh(now: int) -> bool:
	var changed := false
	for job in jobs:
		if job.status == "running" and now >= int(job.finishes_at):
			job.status = "ready"
			changed = true
	return changed

func running_count(now: int) -> int:
	refresh(now)
	var count := 0
	for job in jobs:
		if job.status == "running":
			count += 1
	return count

func available_slots(now: int) -> int:
	return maxi(0, slots - running_count(now))

func start_job(order_id: int, group: String, program: String, now: int, duration_seconds: int = EconomyRules.WASH_DURATION_SECONDS) -> Dictionary:
	if available_slots(now) <= 0:
		return {}
	var job := {
		"id": next_job_id,
		"order_id": order_id,
		"group": group,
		"program": program,
		"started_at": now,
		"finishes_at": now + maxi(1, duration_seconds),
		"status": "running",
	}
	next_job_id += 1
	jobs.append(job)
	return job.duplicate(true)

func jobs_for_order(order_id: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for job in jobs:
		if int(job.order_id) == order_id:
			result.append(job)
	return result

func order_is_ready(order_id: int, expected_jobs: int, now: int) -> bool:
	refresh(now)
	var order_jobs := jobs_for_order(order_id)
	if order_jobs.size() < expected_jobs:
		return false
	for job in order_jobs:
		if job.status != "ready":
			return false
	return true

func remaining_seconds(job: Dictionary, now: int) -> int:
	if job.status == "ready":
		return 0
	return maxi(0, int(job.finishes_at) - now)

func accelerate_first_running(seconds: int, now: int) -> bool:
	refresh(now)
	for job in jobs:
		if job.status == "running":
			job.finishes_at = maxi(now, int(job.finishes_at) - maxi(0, seconds))
			refresh(now)
			return true
	return false

func clear_order(order_id: int) -> void:
	for index in range(jobs.size() - 1, -1, -1):
		if int(jobs[index].order_id) == order_id:
			jobs.remove_at(index)

func to_dictionary() -> Dictionary:
	return {
		"slots": slots,
		"jobs": jobs.duplicate(true),
		"next_job_id": next_job_id,
	}

func apply_dictionary(data: Dictionary) -> void:
	configure(int(data.get("slots", slots)))
	next_job_id = maxi(1, int(data.get("next_job_id", next_job_id)))
	jobs.clear()
	var saved_jobs: Array = data.get("jobs", [])
	for value in saved_jobs:
		if not value is Dictionary:
			continue
		var job: Dictionary = value
		if not job.has("id") or not job.has("finishes_at") or not job.has("group"):
			continue
		jobs.append(job.duplicate(true))
