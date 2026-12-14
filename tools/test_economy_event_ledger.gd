extends SceneTree

const Ledger = preload("res://scripts/economy_event_ledger.gd")

var checks := 0
var failures := 0

func expect(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)

func event(id: int, reference: int, kind: String, item: String, before: int, delta: int) -> Dictionary:
	return {
		"event_id": "%032x" % id,
		"reference_id": "%032x" % reference,
		"kind": kind,
		"item": item,
		"gold_before": before,
		"gold_after": before + delta,
		"gold_delta": delta,
	}

func _initialize() -> void:
	var ledger := Ledger.new(12)
	var events := [
		event(1, 201, "order_delivered", "", 12, 0),
		event(2, 201, "order_paid", "", 12, 30),
		event(3, 202, "offer_shown", "rewarded_ad", 42, 0),
		event(4, 202, "offer_intent", "rewarded_ad", 42, 0),
		event(5, 202, "offer_failed", "rewarded_ad", 42, 0),
		event(6, 203, "offer_shown", "rewarded_ad", 42, 0),
		event(7, 203, "offer_intent", "rewarded_ad", 42, 0),
		event(8, 203, "ad_granted", "rewarded_ad", 42, 8),
		event(9, 204, "offer_intent", "gold_250", 50, 0),
		event(10, 204, "offer_cancelled", "gold_250", 50, 0),
		event(11, 205, "offer_intent", "gold_250", 50, 0),
		event(12, 205, "iap_granted", "gold_250", 50, 250),
		event(13, 206, "stock_bought", "glycerin", 300, -30),
		event(14, 207, "capacity_bought", "drying", 270, -120),
		event(15, 208, "decor_previewed", "lavender_vase", 150, 0),
		event(16, 208, "decor_bought", "lavender_vase", 150, -18),
		event(17, 208, "decor_equipped", "lavender_vase", 132, 0),
		event(18, 208, "decor_used", "lavender_vase", 132, 0),
	]
	for entry in events:
		expect(ledger.record(entry) == Ledger.RecordResult.RECORDED, "Append " + str(entry.kind))
	expect(ledger.balance() == 12 + 30 + 8 + 250 - 30 - 120 - 18, "All sources and sinks reconcile to one wallet")
	var snapshot := ledger.to_dictionary()
	var json := JSON.stringify(snapshot, "\t")
	var restored := Ledger.restore(JSON.parse_string(json))
	expect(restored != null and restored.to_dictionary() == snapshot, "JSON round trip preserves events and balances")
	for index in [1, 7, 11, 12, 13, 15]:
		var repeat: Dictionary = events[index].duplicate()
		expect(restored.record(repeat) == Ledger.RecordResult.REPLAYED, "Identical callback after reload is replayed")
		repeat.event_id = "%032x" % (index + 30)
		expect(restored.record(repeat) == Ledger.RecordResult.REPLAYED, "A fresh event ID cannot repeat the same movement")
		repeat.gold_after += 1
		repeat.gold_delta += 1
		expect(restored.record(repeat) == Ledger.RecordResult.INVALID, "Changed terms for the same reference are rejected")
	expect(restored.to_dictionary() == snapshot, "Invalid and duplicate callbacks never change the ledger")

	var invalid := event(33, 301, "offer_cancelled", "gold_250", 132, 250)
	expect(ledger.record(invalid) == Ledger.RecordResult.INVALID, "Cancellation cannot credit gold")
	invalid = event(33, 301, "stock_bought", "lemon", 132, 1)
	expect(ledger.record(invalid) == Ledger.RecordResult.INVALID, "Spending cannot credit gold")
	invalid = event(33, 301, "decor_bought", "lavender_vase", 120, -18)
	expect(ledger.record(invalid) == Ledger.RecordResult.INVALID, "A discontinuous balance cannot be appended")
	invalid = event(33, 301, "offer_intent", "gold_250", 132, 0)
	invalid["display_name"] = "Fixture only"
	expect(ledger.record(invalid) == Ledger.RecordResult.INVALID, "Free-form fields are rejected")
	invalid.erase("display_name")
	invalid.reference_id = "real-person-identifier"
	expect(ledger.record(invalid) == Ledger.RecordResult.INVALID, "References must be opaque local IDs")
	invalid.reference_id = "%032x" % 301
	invalid.item = "name@example.invalid"
	expect(ledger.record(invalid) == Ledger.RecordResult.INVALID, "Free-form identifiers are rejected")
	var corrupt := snapshot.duplicate(true)
	corrupt.balance += 1
	expect(Ledger.restore(corrupt) == null, "Inconsistent JSON balance is rejected")
	corrupt = snapshot.duplicate(true)
	corrupt.events.append(events[11])
	expect(Ledger.restore(corrupt) == null, "A persisted replay is rejected")
	corrupt = snapshot.duplicate(true)
	corrupt.version = 1000
	expect(Ledger.restore(corrupt) == null, "A future ledger stays uninterpreted")
	corrupt = snapshot.duplicate(true)
	corrupt.opening_gold = -1
	expect(Ledger.restore(corrupt) == null, "Opening balances cannot be negative")

	for argument in OS.get_cmdline_user_args():
		if not argument.begins_with("--output="):
			continue
		var file := FileAccess.open(argument.trim_prefix("--output="), FileAccess.WRITE)
		expect(file != null, "Open local fixture output")
		if file != null:
			file.store_string(json)
			file.close()
	print("Economy event ledger: %d checks, %d failures" % [checks, failures])
	quit(1 if failures else 0)
