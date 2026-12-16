extends RefCounted

const SAVE_KEY := "regular_customer_v1"
const CUSTOMER_ID := "deniz"
const CUSTOMER_NAME := "Deniz"
const CHAPTER := "colored_basket"
const FIRST_OBJECTIVE := "oil_delivery"
const RETURN_OBJECTIVE := "wine_delivery"
const FIRST_NOTE := "En sevdiğim tişörte yağ damladı. Onu yeniden giymek istiyorum."
const RETURN_CLEAN_NOTE := "Tişörtümü yine giyiyorum. Bu kez gömleğime şarap döküldü."
const RETURN_NOTE := "Tişörtüm için teşekkür ederim. Bu gömleğin lekesine de bakabilir misin?"

static func first_visit(job_id: String) -> Dictionary:
	return {"version": 1, "customer_id": CUSTOMER_ID, "first_job_id": job_id,
		"first_quality": -1, "return_job_id": ""}

static func read(raw: Variant) -> Dictionary:
	if not raw is Dictionary or raw.get("version") != 1 or raw.get("customer_id") != CUSTOMER_ID:
		return {}
	if not _valid_job(raw.get("first_job_id")) or not raw.get("return_job_id") is String:
		return {}
	var quality: Variant = raw.get("first_quality")
	if not (quality is int or quality is float) or quality < -1 or quality > 100 or quality != floorf(float(quality)):
		return {}
	var return_job: String = raw.return_job_id
	if not return_job.is_empty() and (quality < 0 or not _valid_job(return_job) or return_job == raw.first_job_id):
		return {}
	return {"version": 1, "customer_id": CUSTOMER_ID, "first_job_id": raw.first_job_id,
		"first_quality": int(quality), "return_job_id": return_job}

static func visit(story: Dictionary, objective_id: String, job_id: String) -> int:
	if story.is_empty():
		return 0
	if objective_id == FIRST_OBJECTIVE and story.first_job_id == job_id:
		return 1
	if objective_id == RETURN_OBJECTIVE and story.return_job_id == job_id:
		return 2
	return 0

static func note(visit_number: int, quality: int) -> String:
	if visit_number == 1:
		return FIRST_NOTE
	return RETURN_CLEAN_NOTE if quality >= 95 else RETURN_NOTE

static func _valid_job(id: Variant) -> bool:
	return id is String and id.length() == 32 and id.is_valid_hex_number(false)
