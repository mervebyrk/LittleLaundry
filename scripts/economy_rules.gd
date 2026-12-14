class_name LaundryEconomyRules
extends RefCounted

const MAX_LIVES := 5
const LIFE_REGEN_SECONDS := 30 * 60
# Lives can be lost for harsh products damaging silk/wool, a delicate load
# on the normal program, wrong fabric identification, hot water setting a stain,
# an unpaid delivery, and
# the existing announced wrong-drying rule. Harmless wrong products spend
# only their dose and quality, regardless of earlier teaching.
# At most this many lives go per order.
const MAX_LIVES_LOST_PER_ORDER := 2
const WASH_DURATION_SECONDS := 3 * 60
# Every delivery is accepted. Each piece pays its price times its care percent;
# an order whose average percent is below MIN_PAID_ORDER_PERCENT pays nothing.
const STAINED_PIECE_PRICE := 30
const CLEAN_PIECE_PRICE := 10
const MIN_PAID_ORDER_PERCENT := 20
# Care mistakes lower the percent of the piece they happen to.
const PENALTY_WRONG_PRODUCT := 5
const PENALTY_WRONG_MOVE := 8
const PENALTY_HOT_WATER := 12
const PENALTY_FABRIC_DAMAGE := 15
const PENALTY_WRONG_BASKET := 12
const PENALTY_WASH_ORDER := 15
const PENALTY_WRONG_PROGRAM := 18
const PENALTY_WRONG_DRYING := 10
const PENALTY_WRONG_FOLD := 5
# Two orders in a row below this quietly ease the next order.
const ASSIST_BELOW_PERCENT := 60
const REWARDED_AD_COOLDOWN_SECONDS := 10 * 60
const REWARDED_AD_GOLD := 8
# A product that runs out can be refilled with one dose per rewarded ad, this
# many times per local calendar day; after that the player is sent to the store.
const PRODUCT_AD_DAILY_LIMIT := 3
const SIDE_CARE_REWARD := 12
# A deliberately small, always-available provisional reward. It is earned only
# by three sock matches; it is not an ad or a substitute for an order.
const RECOVERY_SOCK_REWARD := 5
# Provisional payment for three correctly shelved clean items; balance follows #15.
const RECOVERY_SORT_REWARD := 5
const PENALTY_WRONG_FABRIC := 5

# One-time laundry room equipment.
# stain_drawer: shelves hold three packs instead of two.
# magnifier_lamp: once per order, read the care label instead of guessing the fabric.
# cat_cushion: decoration; a cat drops by in the laundry room.
const EQUIPMENT := {
	"stain_drawer": {"price": 250},
	"magnifier_lamp": {"price": 220},
	"cat_cushion": {"price": 70},
}
const WORKSHOP_DECOR := {
	"lavender_vase": {"name": "Lavanta vazosu", "price": 18},
	"gingham_linen": {"name": "Kareli örtü", "price": 28},
	"notions_basket": {"name": "Dikiş sepeti", "price": 42},
}
const SHELF_PACKS := 2
const SHELF_PACKS_WITH_DRAWER := 3

# The laundry owns one washing machine; two more are rented with gold, each on
# its own for a short while. A rental can be bought again every time it runs
# out, or extended while it runs until MACHINE_RENTAL_MAX_SECONDS are left. A
# load already inside a rented machine always finishes after the rental ends.
const OWNED_MACHINES := 1
const RENTED_MACHINES := 2
const MACHINE_RENTAL_PRICE := 40
const MACHINE_RENTAL_SECONDS := 30 * 60
const MACHINE_RENTAL_MAX_SECONDS := 60 * 60

const STATION_LIMITS := {
	"drying": 6,
	"folding": 4,
}

const STATION_UPGRADE_COSTS := {
	"drying": [120, 220, 360, 520],
	"folding": [180, 360, 700],
}

# Prices are intentionally absent. StoreKit / Play Billing returns localized prices.
const STORE_PRODUCTS := {
	"gold_250": {"kind": "coins", "amount": 250},
	"gold_700": {"kind": "coins", "amount": 700},
	"lives_full": {"kind": "lives", "amount": MAX_LIVES},
	"starter_bundle": {"kind": "bundle", "coins": 300, "lives": MAX_LIVES},
	# Each cleaning product is its own store item that fills that product's shelf.
	"shelf_lemon": {"kind": "product_shelf", "product_id": "lemon"},
	"shelf_salt": {"kind": "product_shelf", "product_id": "salt"},
	"shelf_vinegar": {"kind": "product_shelf", "product_id": "vinegar"},
	"shelf_baking_soda": {"kind": "product_shelf", "product_id": "baking_soda"},
	"shelf_talc": {"kind": "product_shelf", "product_id": "talc"},
	"shelf_liquid_soap": {"kind": "product_shelf", "product_id": "liquid_soap"},
	"shelf_alcohol": {"kind": "product_shelf", "product_id": "alcohol"},
	"shelf_gall_soap": {"kind": "product_shelf", "product_id": "gall_soap"},
	"shelf_glycerin": {"kind": "product_shelf", "product_id": "glycerin"},
	"shelf_oxygen_bleach": {"kind": "product_shelf", "product_id": "oxygen_bleach"},
}

const NEW_STORE_PRODUCTS: Array[String] = ["gold_250", "gold_700"]

static func shelf_store_id(product_id: String) -> String:
	return "shelf_" + product_id

static func local_day(unix_time: int) -> int:
	var bias_minutes := int(Time.get_time_zone_from_system().get("bias", 0))
	return floori((unix_time + bias_minutes * 60) / 86400.0)

static func piece_price(stained: bool) -> int:
	return STAINED_PIECE_PRICE if stained else CLEAN_PIECE_PRICE

static func piece_payment(price: int, percent: int) -> int:
	return roundi(price * clampi(percent, 0, 100) / 100.0)

static func average_percent(percents: Array) -> int:
	if percents.is_empty():
		return 100
	var total := 0
	for percent in percents:
		total += int(percent)
	return roundi(float(total) / percents.size())

static func order_payment(prices: Array, percents: Array) -> int:
	if average_percent(percents) < MIN_PAID_ORDER_PERCENT:
		return 0
	var total := 0
	for index in range(mini(prices.size(), percents.size())):
		total += piece_payment(int(prices[index]), int(percents[index]))
	return total

static func net_reward(gross: int, material_cost: float) -> float:
	return float(gross) - maxf(0.0, material_cost)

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
