class_name LaundryMonetizationService
extends Node

# Store and rewarded ads run in mock mode until platform plugins are connected.
# The UI shows a test purchase sheet / test ad and then calls complete_mock_*.
# Real adapters replace those two calls with:
# - Android: GodotGooglePlayBilling singleton (startConnection, queryProductDetails,
#   purchase, consumePurchase; price in one_time_purchase_offer_details_list[0].formatted_price)
# - iOS: InAppStore singleton (request_product_info, purchase, pop_pending_event,
#   finish_transaction; prices in localized_prices)
# - Ads: godot-admob Admob node (load_rewarded_ad, show_rewarded_ad,
#   rewarded_ad_user_earned_reward signal)
# and only then call fulfill_verified_purchase / fulfill_rewarded_ad.

signal purchase_requested(product_id: String)
signal rewarded_ad_requested(placement_id: String)
signal service_unavailable(message: String)

const EconomyRules = preload("res://scripts/economy_rules.gd")
const GameStateRules = preload("res://scripts/game_state.gd")

# Placeholder prices. A real store returns localized prices at runtime.
const MOCK_PRICES := {
	"gold_250": {"tr": "39,99 TL", "en": "$0.99"},
	"gold_700": {"tr": "89,99 TL", "en": "$2.49"},
	"lives_full": {"tr": "24,99 TL", "en": "$0.69"},
	"starter_bundle": {"tr": "59,99 TL", "en": "$1.49"},
	"shelf_lemon": {"tr": "14,99 TL", "en": "$0.39"},
	"shelf_salt": {"tr": "14,99 TL", "en": "$0.39"},
	"shelf_vinegar": {"tr": "19,99 TL", "en": "$0.49"},
	"shelf_baking_soda": {"tr": "19,99 TL", "en": "$0.49"},
	"shelf_talc": {"tr": "19,99 TL", "en": "$0.49"},
	"shelf_liquid_soap": {"tr": "24,99 TL", "en": "$0.69"},
	"shelf_alcohol": {"tr": "24,99 TL", "en": "$0.69"},
	"shelf_gall_soap": {"tr": "29,99 TL", "en": "$0.79"},
	"shelf_glycerin": {"tr": "29,99 TL", "en": "$0.79"},
	"shelf_oxygen_bleach": {"tr": "34,99 TL", "en": "$0.89"},
}

const NEW_PURCHASE_IDS: Array[String] = ["gold_250","gold_700"]
var localized_prices: Dictionary = {}
var mock_mode := true
var store_available := true
var rewarded_ads_available := true
var _mock_transactions := 0

func price_text(product_id: String) -> String:
	if not mock_mode: return str(localized_prices.get(product_id,""))
	var prices: Dictionary = MOCK_PRICES.get(product_id, {})
	var language := "en" if TranslationServer.get_locale().begins_with("en") else "tr"
	return str(prices.get(language, ""))

func request_purchase(product_id: String) -> bool:
	if product_id not in NEW_PURCHASE_IDS:
		return false
	if not store_available:
		service_unavailable.emit(tr("Mağaza şu an kullanılamıyor."))
		return false
	purchase_requested.emit(product_id)
	return true

func request_rewarded_ad(placement_id: String) -> bool:
	if placement_id != "life_refill" and not placement_id.begins_with("product_refill:"):
		return false
	if placement_id.begins_with("product_refill:") and not GameStateRules.PRODUCTS.has(placement_id.trim_prefix("product_refill:")):
		return false
	if not rewarded_ads_available:
		service_unavailable.emit(tr("Reklam şu an yüklenemedi. Biraz sonra tekrar dene."))
		return false
	rewarded_ad_requested.emit(placement_id)
	return true

# Mock stand-ins for the platform callbacks; they never run outside mock mode.
func complete_mock_purchase(game, product_id: String) -> bool:
	if not mock_mode:
		return false
	_mock_transactions += 1
	return fulfill_verified_purchase(game, product_id, "mock-%d-%d" % [Time.get_ticks_usec(), _mock_transactions])

func complete_mock_ad(game, placement_id: String, now: int) -> bool:
	if not mock_mode:
		return false
	return fulfill_rewarded_ad(game, placement_id, now)

# Platform adapters must call these only after a verified store transaction or
# a completed rewarded-ad callback. UI code never grants rewards directly.
func fulfill_verified_purchase(game, product_id: String, transaction_id: String) -> bool:
	return game.grant_verified_purchase(product_id, transaction_id)

func fulfill_rewarded_ad(game, placement_id: String, now: int) -> bool:
	return game.grant_rewarded_ad(placement_id, now)
