extends RefCounted

const SAVE_KEY := "main_order_contexts_v1"
const VERSION := 1

# The active context uses the existing v9 order fields. Only the standby
# context is stored under this extension. The profile and washer stay shared.
const ORDER_FIELDS := [
	"order_job_id", "order_chapter_id", "order_objective_id", "order_seed",
	"order_garments", "order_stains", "stain_index", "piece_quality", "order_assist",
	"phase", "order_quality", "order_mistakes", "order_lives_lost", "last_payment",
	"last_delivery_accepted", "last_chapter_change", "new_care_cards", "order_customer",
	"order_care", "lamp_used", "stain_progress", "stain_step", "stain_action_count",
	"fabric_tests", "charged_wash_mistakes", "selected_product", "garment_index",
	"sorted", "wash_index", "selected_wash_group", "dry_index", "fold_index", "fold_step",
	"side_task_stain_index", "side_task_recipe_id", "side_task_step",
	"side_task_action_count", "side_tasks_completed", "support_reward_claimed",
]

const ORDER_EXTENSIONS := [
	"order_economy_v1", "reward_quote_v1", "order_goal_v1", "care_ui_progress_v1",
	"mud_bowl_v1", "life_wait_delivery_v1",
]

static func project(snapshot: Dictionary, wash_key: int) -> Dictionary:
	var order := {}
	for field in ORDER_FIELDS:
		order[field] = snapshot[field]
	var scoped := {}
	for key in ORDER_EXTENSIONS:
		var value: Variant = snapshot.extensions.get(key)
		if _belongs_to(key, value, snapshot.order_job_id):
			scoped[key] = value
	return {"wash_key": wash_key, "order": order.duplicate(true), "extensions": scoped.duplicate(true)}

static func _belongs_to(key: String, value: Variant, job_id: String) -> bool:
	if key == "life_wait_delivery_v1":
		return value is String and value == job_id
	return value is Dictionary and value.get("job_id") == job_id

static func valid_shape(raw: Variant, active_id: String) -> bool:
	if not raw is Dictionary or raw.size() != 3 or raw.get("version") != VERSION or not _valid_key(raw.get("active_wash_key")):
		return false
	var standby: Variant = raw.get("standby")
	if not standby is Dictionary or standby.size() != 3 or not _valid_key(standby.get("wash_key")) or standby.wash_key == raw.active_wash_key:
		return false
	var order: Variant = standby.get("order")
	var scoped: Variant = standby.get("extensions")
	if not order is Dictionary or not scoped is Dictionary or order.size() != ORDER_FIELDS.size():
		return false
	if not order.get("order_job_id") is String or order.order_job_id == active_id:
		return false
	for field in ORDER_FIELDS:
		if not order.has(field):
			return false
	for key in scoped:
		if key not in ORDER_EXTENSIONS or not _belongs_to(key, scoped[key], order.order_job_id):
			return false
	return true

static func _valid_key(value: Variant) -> bool:
	return (value is int or value is float) and is_finite(float(value)) and float(value) == floorf(float(value)) and value >= 0 and value <= 2147483647

static func use_extensions(destination: Dictionary, scoped: Dictionary) -> void:
	for key in ORDER_EXTENSIONS:
		destination.erase(key)
		if scoped.has(key):
			destination[key] = scoped[key]
