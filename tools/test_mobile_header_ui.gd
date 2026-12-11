extends "res://tools/test_gold_materials_ui.gd"
var inspected := 0
func enlarge() -> void:
	for node in nodes(main):
		if node is Label or node is Button:
			if not node.has_meta("header_base_font"): node.set_meta("header_base_font",node.get_theme_font_size("font_size"))
			node.add_theme_font_size_override("font_size",ceili(int(node.get_meta("header_base_font"))*1.35))
	await wait_ui(0.15)
func header_fits(view: String) -> void:
	inspected += 1
	var viewport := Rect2(Vector2.ZERO,main.get_viewport_rect().size).grow(1)
	require(viewport.encloses(main.root_layout.get_global_rect()),"Whole large-text shell fits: "+view)
	require(main.coins_label.text == "99999","Wallet keeps the full exact amount: "+view)
	require(main.coins_label.accessibility_name == main.tr("%d altın") % 99999,"Wallet exposes its exact unit to accessibility")
	if main.back_button.visible: require(main.back_button.accessibility_name == main.tr("Geri"),"Back control has its actual navigation meaning")
	var controls: Array[Control] = []
	for item in [main.hearts_pill, main.coins_label.get_parent().get_parent(), main.product_help_button]:
		if item.visible: controls.append(item)
	if main.back_button.visible: controls.append(main.back_button)
	if main.settings_button.visible: controls.append(main.settings_button)
	if main.chapter_button.visible: controls.append(main.chapter_button)
	for control in controls:
		require(viewport.encloses(control.get_global_rect()),"Header target/status visible: "+view)
	for a in range(controls.size()):
		for b in range(a+1,controls.size()): require(not controls[a].get_global_rect().intersects(controls[b].get_global_rect()),"Header controls never overlap: "+view)
	if main.title_label.visible and not main.title_label.text.is_empty():
		var font: Font = main.title_label.get_theme_font("font")
		var full_width: float = font.get_string_size(main.title_label.text,HORIZONTAL_ALIGNMENT_LEFT,-1,main.title_label.get_theme_font_size("font_size")).x
		require(main.title_label.size.x + 1 >= minf(full_width,main.root_layout.size.x),"Screen heading is fully readable: "+view)
	for node in nodes(main):
		if node is Button and str(node.name).begins_with("BookTab_"):
			require(viewport.encloses(node.get_global_rect()),"Whole-word book tab fits: "+str(node.name))
	var chapter_entry = main.find_child("HomeChapterCTA",true,false)
	if chapter_entry != null:
		for node in nodes(chapter_entry):
			if node is Label:
				require(chapter_entry.get_global_rect().grow(1).encloses(node.get_global_rect()),"Whole-word chapter text stays inside its target")
				require(node.size.x+1 >= node.get_theme_font("font").get_string_size(node.text,HORIZONTAL_ALIGNMENT_LEFT,-1,node.get_theme_font_size("font_size")).x,"Chapter shortcut has room for the full word")
	for node in nodes(main):
		if node is Button and node.is_visible_in_tree():
			require(node.size.x >= main.Design.TOUCH_MIN and node.size.y >= main.Design.TOUCH_MIN,"Visible button keeps a 48px touch target: "+str(node.name))
		if node is Button and node.is_visible_in_tree() and not node.disabled and not node.text.is_empty():
			var foreground: Color = node.get_theme_color("font_color")
			if foreground.is_equal_approx(Color.WHITE):
				for state in ["normal","hover","pressed"]:
					var style := node.get_theme_stylebox(state) as StyleBoxFlat
					if style != null:
						require(contrast(foreground,style.bg_color) >= 4.5,"White button text remains readable in "+state+": "+str(node.name))
	if main.nav_row.visible:
		for key in ["home","workshop","atlas"]:
			require(viewport.encloses(main.nav_buttons[key].get_global_rect()),"Large navigation target fits: "+key)
			require(main.nav_buttons[key].accessibility_name == main.tr({"home":"İşler","workshop":"Atölye","atlas":"Kitap"}[key]),"Icon tab has its readable accessibility name: "+key)
func _run() -> void:
	output = "/tmp/ll-mobile-header-ui"
	DirAccess.make_dir_recursive_absolute(output)
	root.content_scale_aspect = Window.CONTENT_SCALE_ASPECT_IGNORE
	var smoke := "--smoke" in OS.get_cmdline_user_args()
	var extents := [Vector2i(320,568)] if smoke else [Vector2i(320,568),Vector2i(390,844),Vector2i(844,390),Vector2i(768,1024)]
	for extent in extents:
		root.content_scale_size = extent
		root.size = extent
		for language in (["en"] if smoke else ["tr","en"]):
			await create_scene(language)
			# Visual fixture for existing equipment screen; no chapter or reward is earned.
			main.game.completed_orders = 3
			main.game.coins = 99999
			main.settings.reduced_motion = language == "en"
			var job: String = main.game.order_job_id
			var chapters: Dictionary = main.game.chapters.to_dictionary()
			for view in (["workshop","atlas","chapters","closet"] if smoke else ["home","workshop","atlas","chapters","closet","room","settings"]):
				main.active_view = view
				main._queue_render()
				await wait_ui(0.15)
				await enlarge()
				header_fits(view)
				if extent.x == 320: await capture(language+"-large-"+view)
			# Native tab input after the layout fixtures proves hit areas stay live.
			main.active_view = "home"
			main._queue_render()
			await wait_ui(0.15)
			await enlarge()
			for target in ["workshop","atlas","home"]:
				await tap("Nav_"+target)
				await enlarge()
				require(main.active_view == target,"Native tab opens its actual view: "+target)
			require(main.game.order_job_id == job and main.game.coins == 99999 and main.game.chapters.to_dictionary() == chapters,"Navigation preserves actual order, gold and chapter goals")
			main.queue_free()
			await process_frame
	print("Mobile header UI: %d checks, %d failures, %d views" % [checks,failures,inspected])
	quit(1 if failures else 0)

func luminance(color: Color) -> float:
	var linear := color.srgb_to_linear()
	return 0.2126*linear.r + 0.7152*linear.g + 0.0722*linear.b
func contrast(a: Color,b: Color) -> float:
	var first := luminance(a)
	var second := luminance(b)
	return (maxf(first,second)+0.05)/(minf(first,second)+0.05)
