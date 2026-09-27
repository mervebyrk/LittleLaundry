class_name LaundryProgressionRules
extends RefCounted

const EconomyRules = preload("res://scripts/economy_rules.gd")

# One ladder for onboarding and difficulty. The first three stages teach the
# loop; from Keşif on, the order generator raises difficulty instead.
const STAGE_NAMES := [
	"İlk Gün · Rehberli",
	"Temel Bakım",
	"Çamaşırhane Yönetimi",
	"Keşif",
	"Usta",
	"Uzman",
]
const STAGE_STARTS := [0, 1, 2, 3, 8, 15]
const STAGE_KESIF := 3
const STAGE_USTA := 4
const STAGE_UZMAN := 5

# Pieces per order and how many of them carry a stain (min, max).
const STAGE_PIECES := [1, 3, 5, 5, 5, 6]
const STAGE_STAINED := [[1, 1], [1, 1], [1, 1], [1, 1], [1, 2], [2, 3]]

# Learning orders run on a boosted machine: the player still sees a real
# countdown, but waits grow gradually before the full wash.
const LEARNING_WASH_SECONDS := [15, 45, 90]

static func stage_for(completed_orders: int) -> int:
	var stage := 0
	for index in range(STAGE_STARTS.size()):
		if completed_orders >= STAGE_STARTS[index]:
			stage = index
	return stage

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

# Learning orders check the fabric guess on the spot. From Keşif on the guess
# is only noted: the stain is then treated as that fabric, so a wrong guess can
# lead to a wrong formula (and a ruined garment).
static func fabric_guess_checked(completed_orders: int) -> bool:
	return stage_for(completed_orders) < STAGE_KESIF

static func product_choice_count(completed_orders: int) -> int:
	match stage_for(completed_orders):
		0:
			return 3
		1:
			return 6
		_:
			return 10

static func action_choice_count(completed_orders: int) -> int:
	return 4 if stage_for(completed_orders) >= STAGE_USTA else 3

# From Usta on, alcohol and lemon are offered on silk and wool as a real trap.
static func fabric_traps(completed_orders: int) -> bool:
	return stage_for(completed_orders) >= STAGE_USTA

static func hot_water_trap(completed_orders: int) -> bool:
	return stage_for(completed_orders) >= STAGE_UZMAN

static func pieces_for(completed_orders: int) -> int:
	return STAGE_PIECES[stage_for(completed_orders)]

static func stained_range(completed_orders: int) -> Array:
	return STAGE_STAINED[stage_for(completed_orders)]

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
