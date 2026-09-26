class_name LaundryProgressionRules
extends RefCounted

const EconomyRules = preload("res://scripts/economy_rules.gd")

const STAGE_NAMES := [
	"İlk Gün · Rehberli",
	"Temel Bakım",
	"Çamaşırhane Yönetimi",
	"Ustalık",
]

# Learning orders run on a boosted machine: the player still sees a real
# countdown, but waits grow gradually before the full five-minute wash.
const LEARNING_WASH_SECONDS := [15, 45, 90]

static func stage_for(completed_orders: int) -> int:
	return clampi(completed_orders, 0, STAGE_NAMES.size() - 1)

static func stage_name(completed_orders: int) -> String:
	return String(TranslationServer.translate(STAGE_NAMES[stage_for(completed_orders)]))

static func feature_unlocked(feature_id: String, completed_orders: int, discovered_count: int = 0) -> bool:
	match feature_id:
		"home", "game", "settings":
			return true
		"atlas":
			return discovered_count > 0
		"closet":
			return completed_orders >= 1
		"room", "side_care":
			return completed_orders >= 2
		"offers", "store":
			return completed_orders >= 3
	return false

static func product_choice_count(completed_orders: int) -> int:
	match stage_for(completed_orders):
		0:
			return 3
		1:
			return 6
		_:
			return 10

static func wash_duration_seconds(completed_orders: int) -> int:
	if completed_orders >= 0 and completed_orders < LEARNING_WASH_SECONDS.size():
		return int(LEARNING_WASH_SECONDS[completed_orders])
	return EconomyRules.WASH_DURATION_SECONDS

static func wash_boosted(completed_orders: int) -> bool:
	return wash_duration_seconds(completed_orders) < EconomyRules.WASH_DURATION_SECONDS

static func duration_label(seconds: int) -> String:
	if seconds < 120:
		return String(TranslationServer.translate("%d sn")) % seconds
	return String(TranslationServer.translate("%d dk")) % roundi(seconds / 60.0)

static func garment_count_for_tier(order_tier: int) -> int:
	match clampi(order_tier, 0, 2):
		0:
			return 1
		1:
			return 3
		_:
			return 5
