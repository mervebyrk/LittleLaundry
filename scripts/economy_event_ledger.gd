class_name LaundryEconomyEventLedger
extends RefCounted

enum RecordResult { RECORDED, REPLAYED, INVALID }

const VERSION := 1
# JSON numbers must remain exact after decoding in Godot.
const MAX_EXACT_GOLD := 9007199254740991
const DIRECTIONS := {
	"order_delivered": 0,
	"order_paid": 1,
	"ad_granted": 1,
	"iap_granted": 1,
	"stock_bought": -1,
	"capacity_bought": -1,
	"decor_bought": -1,
	"offer_shown": 0,
	"offer_intent": 0,
	"offer_cancelled": 0,
	"offer_failed": 0,
	"decor_previewed": 0,
	"decor_equipped": 0,
	"decor_used": 0,
}

var _opening_gold: int
var _balance: int
var _events: Array[Dictionary] = []
var _by_event: Dictionary = {}
var _gold_by_reference: Dictionary = {}

func _init(opening_gold: int = 0) -> void:
	assert(_valid_gold(opening_gold), "Opening gold must be a nonnegative, exact integer.")
	_opening_gold = opening_gold
	_balance = opening_gold

func balance() -> int:
	return _balance

func record(raw: Dictionary) -> RecordResult:
	var event := _decode_event(raw)
	if event.is_empty():
		return RecordResult.INVALID
	if _by_event.has(event.event_id):
		return RecordResult.REPLAYED if _by_event[event.event_id] == event else RecordResult.INVALID
	if event.gold_delta != 0 and _gold_by_reference.has(event.reference_id):
		var original: Dictionary = _gold_by_reference[event.reference_id]
		event.event_id = original.event_id
		return RecordResult.REPLAYED if original == event else RecordResult.INVALID
	if event.gold_before != _balance:
		return RecordResult.INVALID
	_events.append(event)
	_by_event[event.event_id] = event
	if event.gold_delta != 0:
		_gold_by_reference[event.reference_id] = event
	_balance = event.gold_after
	return RecordResult.RECORDED

func to_dictionary() -> Dictionary:
	return {
		"version": VERSION,
		"opening_gold": _opening_gold,
		"balance": _balance,
		"events": _events.duplicate(true),
	}

static func restore(raw: Variant) -> LaundryEconomyEventLedger:
	if not raw is Dictionary or raw.size() != 4 or raw.get("version") != VERSION:
		return null
	if not _valid_gold(raw.get("opening_gold")) or not _valid_gold(raw.get("balance")) or not raw.get("events") is Array:
		return null
	var ledger := new(int(raw.opening_gold))
	for event in raw.events:
		if not event is Dictionary or ledger.record(event) != RecordResult.RECORDED:
			return null
	return ledger if ledger.balance() == int(raw.balance) else null

static func _decode_event(raw: Dictionary) -> Dictionary:
	if raw.size() != 7:
		return {}
	var kind: Variant = raw.get("kind")
	if not kind is String or not DIRECTIONS.has(kind) or not _opaque_id(raw.get("event_id")) or not _opaque_id(raw.get("reference_id")):
		return {}
	var item: Variant = raw.get("item")
	if not item is String or item.length() > 48:
		return {}
	for character in item:
		if not character in "abcdefghijklmnopqrstuvwxyz0123456789_":
			return {}
	if not _valid_gold(raw.get("gold_before")) or not _valid_gold(raw.get("gold_after")):
		return {}
	var before := int(raw.gold_before)
	var after := int(raw.gold_after)
	var delta := after - before
	if not _valid_integer(raw.get("gold_delta")) or raw.gold_delta != delta or signi(delta) != DIRECTIONS[kind]:
		return {}
	return {
		"event_id": raw.event_id,
		"reference_id": raw.reference_id,
		"kind": kind,
		"item": item,
		"gold_before": before,
		"gold_after": after,
		"gold_delta": delta,
	}

static func _valid_integer(value: Variant) -> bool:
	if not value is int and not value is float:
		return false
	var number := float(value)
	return is_finite(number) and absf(number) <= MAX_EXACT_GOLD and number == floorf(number)

static func _valid_gold(value: Variant) -> bool:
	return _valid_integer(value) and value >= 0

static func _opaque_id(value: Variant) -> bool:
	if not value is String or value.length() != 32:
		return false
	for character in value:
		if not character in "0123456789abcdef":
			return false
	return true
