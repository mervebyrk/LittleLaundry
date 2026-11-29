class_name LaundryRewardRules
extends RefCounted

const CURRENT_BALANCE_VERSION := 1
# Historical versions are immutable. Add a new entry for future balance changes;
# never rewrite v1. These are the existing fees, not a new economy proposal.
const SMALL_JOBS_BALANCE_VERSION := 2
const CATALOGS := {
	1: {"stained":30,"clean":10,"minimum_percent":20,"socks":5,"supply_sort":5},
	2: {"stained":30,"clean":10,"minimum_percent":20,"socks":5,"supply_sort":5,"packing":5,"buttons":5,"ironing":5},
}

static func quote(job_id: String, kind: String, stained: Array = [], balance_version: int = CURRENT_BALANCE_VERSION, source: String = "accepted", catalogs: Dictionary = CATALOGS) -> Dictionary:
	if job_id.is_empty() or not catalogs.has(balance_version) or source not in ["accepted","legacy_estimate"]: return {}
	var rule: Dictionary = catalogs[balance_version]
	var prices: Array[int] = []
	var maximum := 0
	if kind == "main":
		if stained.is_empty(): return {}
		for flag in stained:
			if not flag is bool: return {}
			var price := int(rule.stained if flag else rule.clean)
			prices.append(price)
			maximum += price
	elif kind in ["socks","supply_sort","packing","buttons","ironing"] and rule.has(kind): maximum = int(rule[kind])
	else: return {}
	return {"version":1,"job_id":job_id,"kind":kind,"balance_version":balance_version,"prices":prices,
		"maximum_gross":maximum,"bonus":0,"minimum_percent":int(rule.minimum_percent) if kind == "main" else 0,
		"quality_policy":"per_piece_round" if kind == "main" else "completion","source":source}

static func validate_quote(raw: Variant, job_id: String, kind: String, stained: Array = [], catalogs: Dictionary = CATALOGS) -> Dictionary:
	if not raw is Dictionary: return {}
	var version: Variant = raw.get("balance_version")
	if (not version is int and not version is float) or not is_finite(float(version)) or float(version) != floorf(float(version)) or float(version) < 1 or float(version) > 2147483647: return {}
	var expected := quote(job_id,kind,stained,int(version),str(raw.get("source","")),catalogs)
	return expected if not expected.is_empty() and _same_value(raw,expected) else {}

static func settle(accepted: Dictionary, percents: Array = []) -> Dictionary:
	if accepted.is_empty(): return {}
	var quality: Array[int] = []
	var payments: Array[int] = []
	var gross := 0
	if accepted.kind == "main":
		if percents.size() != accepted.prices.size(): return {}
		var total := 0
		for percent in percents:
			if (not percent is int and not percent is float) or not is_finite(float(percent)) or float(percent) != floorf(float(percent)) or percent < 0 or percent > 100: return {}
			quality.append(int(percent))
			total += int(percent)
		var paid: bool = roundi(float(total)/quality.size()) >= int(accepted.minimum_percent)
		for index in range(quality.size()):
			var amount := roundi(int(accepted.prices[index])*quality[index]/100.0) if paid else 0
			payments.append(amount)
			gross += amount
	else: gross = int(accepted.maximum_gross)
	return {"version":1,"job_id":accepted.job_id,"kind":accepted.kind,"balance_version":accepted.balance_version,
		"maximum_gross":accepted.maximum_gross,"bonus":0,"gross":gross,"quality_loss":int(accepted.maximum_gross)-gross,
		"percents":quality,"payments":payments}

static func validate_result(raw: Variant, accepted: Dictionary, actual_paid: int) -> Dictionary:
	if not raw is Dictionary or not raw.get("percents") is Array: return {}
	var expected := settle(accepted,raw.percents)
	return expected if not expected.is_empty() and _same_value(raw,expected) and int(expected.gross) == actual_paid else {}

static func flat_reward(kind: String, balance_version: int = CURRENT_BALANCE_VERSION) -> int:
	return int(CATALOGS[balance_version].get(kind,-1)) if CATALOGS.has(balance_version) else -1

static func saved_balance_version(value: Variant) -> int:
	if (not value is int and not value is float) or not is_finite(float(value)) or float(value) != floorf(float(value)) or float(value) < 1 or float(value) > 2147483647: return -1
	return int(value) if CATALOGS.has(int(value)) else -1

# JSON reads numeric arrays as floats. Compare validated numeric values and
# return the canonical snapshot, rather than rejecting a legitimate old quote.
static func _same_value(actual: Variant, expected: Variant) -> bool:
	if expected is int:
		return (actual is int or actual is float) and is_finite(float(actual)) and float(actual) == float(expected)
	if expected is Array:
		if not actual is Array or actual.size() != expected.size(): return false
		for index in range(expected.size()):
			if not _same_value(actual[index],expected[index]): return false
		return true
	if expected is Dictionary:
		if not actual is Dictionary or actual.size() != expected.size(): return false
		for key in expected:
			if not actual.has(key) or not _same_value(actual[key],expected[key]): return false
		return true
	return typeof(actual) == typeof(expected) and actual == expected
