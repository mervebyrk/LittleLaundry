class_name LaundryEconomyRules
extends RefCounted

const MAX_LIVES := 5
const LIFE_REGEN_SECONDS := 30 * 60
const WASH_DURATION_SECONDS := 5 * 60
const BAD_DELIVERY_THRESHOLD := 60
const BASE_ORDER_PAYMENT := 60
const PERFECT_ORDER_BONUS := 10
const REWARDED_AD_COOLDOWN_SECONDS := 10 * 60
const SIDE_CARE_REWARD := 12

const STATION_LIMITS := {
	"machine": 3,
	"drying": 6,
	"folding": 4,
}

const STATION_UPGRADE_COSTS := {
	"machine": [300, 900],
	"drying": [120, 220, 360, 520],
	"folding": [180, 360, 700],
}

# Prices are intentionally absent. StoreKit / Play Billing returns localized prices.
const STORE_PRODUCTS := {
	"gold_250": {"kind": "coins", "amount": 250},
	"gold_700": {"kind": "coins", "amount": 700},
	"lives_full": {"kind": "lives", "amount": MAX_LIVES},
	"starter_bundle": {"kind": "bundle", "coins": 300, "lives": MAX_LIVES},
}

static func payment_for_quality(quality: int) -> int:
	var safe_quality := clampi(quality, 0, 100)
	if safe_quality < BAD_DELIVERY_THRESHOLD:
		return 0
	var payment := roundi(BASE_ORDER_PAYMENT * safe_quality / 100.0)
	if safe_quality == 100:
		payment += PERFECT_ORDER_BONUS
	return payment

static func upgrade_cost(station_id: String, current_slots: int) -> int:
	if not STATION_UPGRADE_COSTS.has(station_id):
		return -1
	var base_slots := 1 if station_id != "drying" else 2
	var cost_index := current_slots - base_slots
	var costs: Array = STATION_UPGRADE_COSTS[station_id]
	if cost_index < 0 or cost_index >= costs.size():
		return -1
	return int(costs[cost_index])

static func station_limit(station_id: String) -> int:
	return int(STATION_LIMITS.get(station_id, 0))

static func side_care_capacity(drying_slots: int, folding_slots: int) -> int:
	# Two starting work surfaces allow two side jobs. Every purchased hanger or
	# folding shelf adds one more staged customer garment to the active order.
	return maxi(2, drying_slots + folding_slots - 1)
