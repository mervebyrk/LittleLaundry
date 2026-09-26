class_name LaundryProgressionRules
extends RefCounted

const STAGE_NAMES := [
	"İlk Gün · Rehberli",
	"Temel Bakım",
	"Çamaşırhane Yönetimi",
	"Ustalık",
]

static func stage_for(completed_orders: int) -> int:
	return clampi(completed_orders, 0, STAGE_NAMES.size() - 1)

static func stage_name(completed_orders: int) -> String:
	return STAGE_NAMES[stage_for(completed_orders)]

static func feature_unlocked(feature_id: String, completed_orders: int, discovered_count: int = 0) -> bool:
	match feature_id:
		"home":
			return true
		"game":
			return true
		"atlas":
			return discovered_count > 0
		"closet":
			return completed_orders >= 1
		"room", "side_care":
			return completed_orders >= 2
		"offers":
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

static func garment_count_for_tier(order_tier: int) -> int:
	match clampi(order_tier, 0, 2):
		0:
			return 1
		1:
			return 3
		_:
			return 5
