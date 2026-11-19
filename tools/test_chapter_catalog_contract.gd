extends SceneTree
const Chapters = preload("res://scripts/chapter_progression.gd")
var checks := 0
var failures := 0
func check(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		push_error(message)
func invalid_change(chapter: int, field: String, value: Variant, objective: int = -1) -> void:
	var catalog: Array = Chapters.CHAPTERS.duplicate(true)
	if objective < 0: catalog[chapter][field] = value
	else: catalog[chapter].objectives[objective][field] = value
	check(not Chapters.validation_errors(catalog).is_empty(),"Reject invalid catalog field: " + field)
func _init() -> void:
	check(Chapters.validation_errors().is_empty(),"Shipped six-chapter catalog is reachable")
	check(not Chapters.validation_errors([]).is_empty(),"Reject empty catalog")
	check(not Chapters.validation_errors([null]).is_empty(),"Reject malformed chapter")
	invalid_change(0,"id","")
	invalid_change(1,"id","first_customer")
	invalid_change(1,"previous","")
	invalid_change(2,"order",5)
	invalid_change(0,"theme","")
	invalid_change(0,"en","")
	invalid_change(0,"products",["glycerin"])
	invalid_change(0,"products",["imaginary_product"])
	invalid_change(0,"garments",[])
	invalid_change(0,"garments",["towel"])
	invalid_change(0,"recipes",["coffee:dried:typo"])
	invalid_change(0,"products","glycerin")
	invalid_change(0,"objectives",[])
	invalid_change(0,"objectives",[null])
	invalid_change(0,"required_equipment",["cat_cushion"])
	invalid_change(0,"job_types",["socks"])
	invalid_change(0,"job_type","socks",0)
	invalid_change(0,"event","accepted",0)
	invalid_change(0,"step","wash",0)
	invalid_change(0,"count_policy","gold",0)
	invalid_change(0,"count",0,0)
	invalid_change(0,"count",1.5,0)
	invalid_change(0,"count","1",0)
	invalid_change(0,"tr","",0)
	invalid_change(0,"id","first_customer",0)
	invalid_change(0,"variant","dried",0) # Variant is encoded in canonical recipe ID.
	invalid_change(0,"garment","silk_blouse",0)
	invalid_change(0,"program","delicate",0)
	invalid_change(0,"dry_method","shade",0)
	invalid_change(0,"group","colored",0)
	invalid_change(0,"recipe","oil:cotton",0)
	invalid_change(4,"min_fabrics",5,2)
	invalid_change(4,"min_fabrics",-1,2)
	invalid_change(4,"min_fabrics","3",2)
	for chapter in Chapters.CHAPTERS:
		check(chapter.job_types == ["main"] and chapter.required_equipment.is_empty(),"First-release goals need no paid upgrade or side type")
		for goal in chapter.objectives:
			check(goal.count == 1 and goal.event == "delivered" and goal.step == "delivery" and goal.job_type == "main", "Goal completion policy is explicit")
	var progress := Chapters.new()
	var receipt := {"job_id":"same-id","kind":"main","status":"delivered","step":"wash","pieces":[{"recipe":"coffee:dried","garment":"white_shirt"}]}
	check(not progress.record_delivery(receipt) and progress.current_index() == 0,"Premature wash event cannot unlock")
	receipt.step = "delivery"
	check(progress.record_delivery(receipt) and progress.current_index() == 1,"Final delivery with same ID still counts after premature event")
	check(not progress.record_delivery(receipt),"Replay does not cascade into next chapter")
	check(not Chapters.matches_objective(Chapters.CHAPTERS[0].objectives[0],[null]),"Malformed piece fails without crash")
	var before: Dictionary = progress.to_dictionary()
	var restored := Chapters.new()
	check(restored.apply_dictionary(JSON.parse_string(JSON.stringify(before))),"Catalog metadata does not require a save migration")
	check(restored.summary() == progress.summary(),"Existing counters remain compatible")
	print("Chapter catalog contract: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
