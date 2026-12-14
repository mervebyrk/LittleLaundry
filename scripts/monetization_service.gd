class_name LaundryMonetizationService
extends Node

# The debug game can enable mock store and ad controls.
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

# Placeholder prices. A real store returns localized prices at runtime.
const MOCK_PRICES := {
	"gold_250": {"tr": "39,99 TL", "en": "$0.99"},
	"gold_700": {"tr": "89,99 TL", "en": "$2.49"},
}

const NEW_PURCHASE_IDS = EconomyRules.NEW_STORE_PRODUCTS
var localized_prices: Dictionary = {}
var mock_mode := false
var store_available := false
var rewarded_ads_available := false

func enable_debug_mock() -> void:
	if OS.is_debug_build():
		mock_mode = true
		store_available = true
		rewarded_ads_available = true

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
	if placement_id != "gold_reward":
		return false
	if not rewarded_ads_available:
		service_unavailable.emit(tr("Reklam şu an yüklenemedi. Biraz sonra tekrar dene."))
		return false
	rewarded_ad_requested.emit(placement_id)
	return true

# Mock stand-ins for the platform callbacks; they never run outside mock mode.
func complete_mock_purchase(game, product_id: String) -> bool:
	if not mock_mode or not OS.is_debug_build() or product_id not in NEW_PURCHASE_IDS:
		return false
	return fulfill_verified_purchase(game, product_id, "mock-" + Crypto.new().generate_random_bytes(16).hex_encode())

func complete_mock_ad(game, placement_id: String, now: int, completion_id: String) -> bool:
	if not mock_mode or not OS.is_debug_build():
		return false
	return fulfill_rewarded_ad(game, placement_id, now, completion_id)

# Platform adapters must call these only after a verified store transaction or
# a completed rewarded-ad callback. UI code never grants rewards directly.
func fulfill_verified_purchase(game, product_id: String, transaction_id: String) -> bool:
	return game.grant_verified_purchase(product_id, transaction_id)

func fulfill_rewarded_ad(game, placement_id: String, now: int, completion_id: String) -> bool:
	return game.grant_rewarded_ad(placement_id, now, completion_id)
