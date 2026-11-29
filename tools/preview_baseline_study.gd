extends SceneTree
const Fixture = preload("res://tools/baseline_study_fixture.gd")

func _initialize() -> void:
	_launch.call_deferred()

func _launch() -> void:
	var folder := ""
	var arm := ""
	var language := "tr"
	var reduced := false
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--study-folder="): folder = argument.trim_prefix("--study-folder=")
		elif argument.begins_with("--arm="): arm = argument.trim_prefix("--arm=")
		elif argument.begins_with("--lang="): language = argument.trim_prefix("--lang=")
		elif argument == "--reduced-motion": reduced = true
	if not folder.is_absolute_path() or arm not in ["M", "A", "B"] or language not in ["tr", "en"]:
		push_error("Use tools/launch_baseline_study.py; an isolated study folder and M/A/B arm are required.")
		quit(2)
		return
	var path := folder.path_join("progress.json")
	if FileAccess.file_exists(path):
		push_error("Study save already exists; use a fresh session ID. Existing evidence was preserved.")
		quit(2)
		return
	DirAccess.make_dir_recursive_absolute(folder)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390, 844)
	root.size = Vector2i(390, 844)
	var main := Fixture.create(root, path, language, reduced, arm)
	root.title = "Little Laundry - insan ölçümü / fixture / " + arm
	await create_timer(0.8).timeout
	# Start at the washer, before the actual entry action. No automatic completion,
	# accelerated input, timing result, or participant observation is generated.
	var metadata := {"fixture_version": "baseline-main-v1" if arm == "M" else "baseline-v1", "arm": arm,
		"starting_gold": main.game.coins, "starting_stock": main.game.stock.duplicate(),
		"prelearned_recipes": main.game.cleaned_variants.duplicate(), "washer_seconds_override": 0 if arm == "M" else 600,
		"language": language, "reduced_motion": reduced, "human_results": false}
	metadata["products"] = {}
	for product_id in main.game.PRODUCTS:
		var product: Dictionary = main.game.PRODUCTS[product_id]
		metadata.products[product_id] = {"package_price": product.price, "package_doses": product.doses}
	metadata["order_seed"] = main.game.order_seed
	var file := FileAccess.open(folder.path_join("fixture.json"), FileAccess.WRITE)
	if file == null:
		push_error("Cannot write fixture metadata.")
		quit(2)
		return
	file.store_string(JSON.stringify(metadata, "  "))
	print("STUDY READY: arm=%s; real player inputs required; isolated save=%s" % [arm, path])
