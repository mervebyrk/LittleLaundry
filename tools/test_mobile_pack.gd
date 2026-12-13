extends SceneTree
# Run this external script with --main-pack from /tmp: no host project overlay.
var checks := 0
var failures := 0
var main: Control
func require(ok: bool, message: String) -> void:
	checks += 1
	if not ok: failures += 1; push_error(message)
	else: print("PASS: "+message)
func _initialize() -> void:
	_run.call_deferred()
func settle() -> void:
	await create_timer(0.4).timeout
	for _i in range(4): await process_frame
func capture(name: String) -> void:
	await process_frame
	RenderingServer.force_draw(false)
	var result := root.get_texture().get_image().save_png("/tmp/ll-mobile-pack-"+name+".png")
	require(result == OK,"Packed viewport screenshot: "+name)
func _run() -> void:
	require(int(ProjectSettings.get_setting("display/window/handheld/orientation")) == 1,"Mobile QA uses the portrait design orientation")
	require(not DirAccess.dir_exists_absolute("res://tools"),"Test harness excluded from pack")
	require(not DirAccess.dir_exists_absolute("res://docs"),"Research and screenshots excluded from pack")
	require(not DirAccess.dir_exists_absolute("res://addons"),"Editor addons excluded from pack")
	require(ResourceLoader.exists("res://scenes/Main.tscn"),"Shipped Main scene is present")
	require(ResourceLoader.exists("res://assets/art/home/nav_cabinet_v02.png"),"Imported UI artwork resolves from pack")
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	root.content_scale_size = Vector2i(390,844)
	root.size = Vector2i(390,844)
	main = load("res://scenes/Main.tscn").instantiate()
	main.preview_mode = true # Never load/save the desktop player's real progress.
	main.preview_language = "tr"
	main.dev_tools_enabled = false
	root.add_child(main)
	await settle()
	require(main.active_view == "home" and main.game.coins == 12,"Packed game boots a separate fresh preview")
	await capture("portrait")
	var button: Button = main.find_child("HomeStart",true,false)
	require(button != null and button.is_visible_in_tree(),"Packed home has a visible Start action")
	if button != null:
		var point: Vector2 = button.get_global_rect().get_center()
		var motion := InputEventMouseMotion.new()
		motion.position = point; motion.global_position = point; root.push_input(motion,true)
		await process_frame
		for pressed in [true,false]:
			var click := InputEventMouseButton.new()
			click.position = point; click.global_position = point
			click.button_index = MOUSE_BUTTON_LEFT; click.pressed = pressed
			root.push_input(click,true)
			await create_timer(0.1).timeout
	await settle()
	require(main.active_view == "game" and main.game.phase == "feel","Real pointer starts packed main order")
	var job: String = main.game.order_job_id
	root.content_scale_size = Vector2i(844,390)
	root.size = Vector2i(844,390)
	await settle()
	require(main.game.order_job_id == job and main.game.coins == 12,"Packed resized preview preserves order and gold")
	require(Rect2(Vector2.ZERO,Vector2(844,390)).grow(1).encloses(main.root_layout.get_global_rect()),"Packed landscape layout fits viewport")
	await capture("landscape")
	print("Mobile pack UI: %d checks, %d failures" % [checks,failures])
	quit(1 if failures else 0)
