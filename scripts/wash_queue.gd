class_name LaundryWashQueue
extends RefCounted

const EconomyRules = preload("res://scripts/economy_rules.gd")

const MACHINES := EconomyRules.OWNED_MACHINES + EconomyRules.RENTED_MACHINES

# Owned machines come first (index 0); rented machines follow them, and rental
# slot N is machine OWNED_MACHINES + N. Each job remembers its machine, so a
# rental that ends never blocks another machine.
var jobs: Array[Dictionary] = []
var next_job_id := 1
# One end time per rental slot; 0 means not rented.
var rental_ends_at: Array[int] = []

func _init() -> void:
	_clear_rentals()

func _clear_rentals() -> void:
	rental_ends_at.clear()
	for _slot in range(EconomyRules.RENTED_MACHINES):
		rental_ends_at.append(0)

# The only place a job changes state. Queries below never call it: they read
# the finish time instead, so GameState.refresh_time is always the one that
# sees a load finish and redraws the screen (a query flipping a job to "ready"
# on the side left the wash screen waiting on a free machine).
func refresh(now: int) -> bool:
	var changed := false
	for job in jobs:
		if job.status == "running" and now >= int(job.finishes_at):
			job.status = "ready"
			changed = true
	return changed

func rental_active(slot: int, now: int) -> bool:
	return now < rental_ends_at[slot]

func rental_seconds_left(slot: int, now: int) -> int:
	return maxi(0, rental_ends_at[slot] - now)

func rent_machine(slot: int, seconds: int, now: int) -> void:
	rental_ends_at[slot] = maxi(rental_ends_at[slot], now) + maxi(0, seconds)

# The first rental slot that is not running, or -1 when every one is rented.
func free_rental_slot(now: int) -> int:
	for slot in range(rental_ends_at.size()):
		if not rental_active(slot, now):
			return slot
	return -1

static func rental_slot(index: int) -> int:
	return index - EconomyRules.OWNED_MACHINES

static func is_rented_machine(index: int) -> bool:
	return index >= EconomyRules.OWNED_MACHINES

static func machine_of(job: Dictionary) -> int:
	return int(job.get("machine", 0))

# A load is running until its finish time, whether or not refresh() has run yet.
static func is_running(job: Dictionary, now: int) -> bool:
	return job.status == "running" and now < int(job.finishes_at)

# Owned machines always take loads; a rented one only while its rental runs.
func machine_usable(index: int, now: int) -> bool:
	return not is_rented_machine(index) or rental_active(rental_slot(index), now)

# Machines a new load may go into right now.
func machine_count(now: int) -> int:
	var count := 0
	for index in range(MACHINES):
		if machine_usable(index, now):
			count += 1
	return count

# Machine indices to draw: a rented machine stays until the load inside it finishes.
func visible_machines(now: int) -> Array[int]:
	var result: Array[int] = []
	for index in range(MACHINES):
		if machine_usable(index, now) or _machine_busy(index, now):
			result.append(index)
	return result

func running_count(now: int) -> int:
	var count := 0
	for job in jobs:
		if is_running(job, now):
			count += 1
	return count

func available_slots(now: int) -> int:
	var count := 0
	for index in range(MACHINES):
		if machine_usable(index, now) and not _machine_busy(index, now):
			count += 1
	return count

func _free_machine(now: int) -> int:
	for index in range(MACHINES):
		if machine_usable(index, now) and not _machine_busy(index, now):
			return index
	return -1

func _machine_busy(index: int, now: int) -> bool:
	for job in jobs:
		if is_running(job, now) and machine_of(job) == index:
			return true
	return false

func start_job(order_id: int, group: String, program: String, now: int, duration_seconds: int = EconomyRules.WASH_DURATION_SECONDS) -> Dictionary:
	var machine := _free_machine(now)
	if machine < 0:
		return {}
	var job := {
		"id": next_job_id,
		"order_id": order_id,
		"group": group,
		"program": program,
		"machine": machine,
		"started_at": now,
		"finishes_at": now + maxi(1, duration_seconds),
		"status": "running",
	}
	next_job_id += 1
	jobs.append(job)
	return job.duplicate(true)

# When a machine the player may load next frees up (0 when none is running).
# A rented machine only counts if its rental outlasts the load inside it.
func frees_up_at(now: int) -> int:
	var earliest := 0
	for job in jobs:
		if not is_running(job, now):
			continue
		var finishes := int(job.finishes_at)
		var index := machine_of(job)
		if is_rented_machine(index) and finishes >= rental_ends_at[rental_slot(index)]:
			continue
		if earliest == 0 or finishes < earliest:
			earliest = finishes
	return earliest

func jobs_for_order(order_id: int) -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for job in jobs:
		if int(job.order_id) == order_id:
			result.append(job)
	return result

func order_is_ready(order_id: int, expected_jobs: int, now: int) -> bool:
	var order_jobs := jobs_for_order(order_id)
	if order_jobs.size() < expected_jobs:
		return false
	for job in order_jobs:
		if is_running(job, now) or job.status not in ["running", "ready"]:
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
		"jobs": jobs.duplicate(true),
		"next_job_id": next_job_id,
		"rental_ends_at": rental_ends_at.duplicate(),
	}

func apply_dictionary(data: Dictionary) -> void:
	next_job_id = maxi(1, int(data.get("next_job_id", next_job_id)))
	_clear_rentals()
	var saved_rentals: Variant = data.get("rental_ends_at", [])
	if saved_rentals is Array:
		for slot in range(mini(rental_ends_at.size(), saved_rentals.size())):
			rental_ends_at[slot] = maxi(0, int(saved_rentals[slot]))
	jobs.clear()
	var saved_jobs: Array = data.get("jobs", [])
	for value in saved_jobs:
		if not value is Dictionary:
			continue
		var job: Dictionary = value
		if not job.has("id") or not job.has("finishes_at") or not job.has("group"):
			continue
		jobs.append(job.duplicate(true))
