class_name LaundryMonetizationService
extends Node

signal purchase_requested(product_id: String)
signal rewarded_ad_requested(placement_id: String)
signal service_unavailable(message: String)

const EconomyRules = preload("res://scripts/economy_rules.gd")
const GameStateRules = preload("res://scripts/game_state.gd")

var store_available := false
var rewarded_ads_available := false

func request_purchase(product_id: String) -> bool:
	if not EconomyRules.STORE_PRODUCTS.has(product_id):
		return false
	if not store_available:
		service_unavailable.emit("Mağaza bağlantısı henüz yapılandırılmadı.")
		return false
	purchase_requested.emit(product_id)
	return true

func request_rewarded_ad(placement_id: String) -> bool:
	if placement_id != "life_refill" and not placement_id.begins_with("product_refill:"):
		return false
	if placement_id.begins_with("product_refill:") and not GameStateRules.PRODUCTS.has(placement_id.trim_prefix("product_refill:")):
		return false
	if not rewarded_ads_available:
		service_unavailable.emit("Ödüllü reklam servisi henüz yapılandırılmadı.")
		return false
	rewarded_ad_requested.emit(placement_id)
	return true

# Platform adapters must call these only after a verified store transaction or
# a completed rewarded-ad callback. UI code never grants rewards directly.
func fulfill_verified_purchase(game, product_id: String, transaction_id: String) -> bool:
	return game.grant_verified_purchase(product_id, transaction_id)

func fulfill_rewarded_ad(game, placement_id: String, now: int) -> bool:
	return game.grant_rewarded_ad(placement_id, now)
