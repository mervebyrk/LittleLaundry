extends Control

const GameState = preload("res://scripts/game_state.gd")
const Responsive = preload("res://scripts/responsive_layout.gd")
const SaveData = preload("res://scripts/save_data.gd")
const FeedbackFX = preload("res://scripts/feedback_fx.gd")
const DragSource = preload("res://scripts/draggable_garment.gd")
const BasketTarget = preload("res://scripts/drop_basket.gd")
const FoldSwipePad = preload("res://scripts/swipe_pad.gd")
const BACKGROUND_TEXTURE = preload("res://assets/generated/laundry_room_background.png")
const COFFEE_SHIRT_TEXTURE = preload("res://assets/generated/white_shirt_coffee.png")
const CLEAN_WHITE_SHIRT_TEXTURE = preload("res://assets/generated/clean_white_shirt.png")
const SILK_BLOUSE_TEXTURE = preload("res://assets/generated/silk_blouse.png")
const TSHIRT_TEXTURE = preload("res://assets/generated/red_tshirt.png")
const WOOL_SWEATER_TEXTURE = preload("res://assets/generated/wool_sweater.png")
const JEANS_TEXTURE = preload("res://assets/generated/blue_jeans.png")
const BASKETS_TEXTURE = preload("res://assets/generated/laundry_baskets.png")
const WASHER_TEXTURE = preload("res://assets/generated/washing_machine.png")
const DRYING_RACK_TEXTURE = preload("res://assets/generated/drying_rack.png")
const FOLDING_TABLE_TEXTURE = preload("res://assets/generated/folding_table.png")
const CLEANING_PRODUCTS_TEXTURE = preload("res://assets/generated/cleaning_products_shelf.png")
const WINE_STAIN_TEXTURE = preload("res://assets/generated/stain_wine.png")
const GRASS_STAIN_TEXTURE = preload("res://assets/generated/stain_grass.png")
const OIL_STAIN_TEXTURE = preload("res://assets/generated/stain_oil.png")
const INK_STAIN_TEXTURE = preload("res://assets/generated/stain_ink.png")
const MUD_STAIN_TEXTURE = preload("res://assets/generated/stain_mud.png")
const SWEAT_STAIN_TEXTURE = preload("res://assets/generated/stain_sweat.png")
const RUST_STAIN_TEXTURE = preload("res://assets/generated/stain_rust.png")
const CARE_FOAM_TEXTURE = preload("res://assets/generated/care_foam.png")
const CARE_BRUSH_TEXTURE = preload("res://assets/generated/care_brush.png")
const CARE_RINSE_TEXTURE = preload("res://assets/generated/care_rinse.png")
const DELIVERY_BASKET_TEXTURE = preload("res://assets/generated/delivery_basket.png")

const CREAM := Color("#f7ecd8")
const PAPER := Color("#fffaf0")
const INK := Color("#4c4a43")
const MUTED := Color("#817c70")
const GREEN := Color("#667a57")
const GOLD := Color("#e5a936")
const WOOD := Color("#b9784d")
const RED := Color("#c85f52")

var game
var content: VBoxContainer
var feedback_label: Label
var coins_label: Label
var hearts_label: Label
var step_label: Label
var shell_margin: MarginContainer
var root_layout: VBoxContainer
var nav_buttons := {}
var active_view := "game"
var feedback_fx

func _ready() -> void:
	game = GameState.new()
	SaveData.load_from_disk(game)
	game.changed.connect(_render)
	game.save_requested.connect(_save_progress)
	game.feedback_event.connect(_on_feedback_event)
	feedback_fx = FeedbackFX.new()
	add_child(feedback_fx)
	_build_shell()
	_apply_responsive_layout()
	get_viewport().size_changed.connect(_apply_responsive_layout)
	_render()

func _build_shell() -> void:
	var background := TextureRect.new()
	background.texture = BACKGROUND_TEXTURE
	background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var wash := ColorRect.new()
	wash.color = Color(1.0, 0.965, 0.89, 0.30)
	wash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(wash)

	shell_margin = MarginContainer.new()
	shell_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shell_margin)

	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shell_margin.add_child(center)

	root_layout = VBoxContainer.new()
	root_layout.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_layout.add_theme_constant_override("separation", 12)
	center.add_child(root_layout)

	var header := PanelContainer.new()
	header.add_theme_stylebox_override("panel", _panel_style(Color("#fff7e8"), 18, Color("#d8b98c")))
	root_layout.add_child(header)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 8)
	header.add_child(header_row)
	var brand := Label.new()
	brand.text = "Little Laundry"
	brand.add_theme_font_size_override("font_size", 22)
	brand.add_theme_color_override("font_color", GREEN)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(brand)
	coins_label = Label.new()
	header_row.add_child(coins_label)
	hearts_label = Label.new()
	header_row.add_child(hearts_label)

	var nav := HBoxContainer.new()
	nav.add_theme_constant_override("separation", 6)
	root_layout.add_child(nav)
	for view_id in ["game", "atlas", "closet"]:
		var names := {"game": "OYUN", "atlas": "LEKE ATLASI", "closet": "DOLAP"}
		var nav_button := Button.new()
		nav_button.text = names[view_id]
		nav_button.custom_minimum_size = Vector2(0, 38)
		nav_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav_button.pressed.connect(_set_active_view.bind(view_id))
		nav.add_child(nav_button)
		nav_buttons[view_id] = nav_button

	step_label = Label.new()
	step_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	step_label.add_theme_font_size_override("font_size", 13)
	step_label.add_theme_color_override("font_color", MUTED)
	root_layout.add_child(step_label)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_layout.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	feedback_label = Label.new()
	feedback_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_label.custom_minimum_size = Vector2(0, 52)
	feedback_label.add_theme_font_size_override("font_size", 14)
	feedback_label.add_theme_color_override("font_color", INK)
	feedback_label.add_theme_stylebox_override("normal", _panel_style(Color("#fff6dc"), 12, Color("#e1c991")))
	root_layout.add_child(feedback_label)

func _apply_responsive_layout() -> void:
	if shell_margin == null or root_layout == null:
		return
	var viewport_size := get_viewport_rect().size
	var layout: Dictionary = Responsive.metrics(viewport_size)
	var safe: Dictionary = Responsive.mobile_safe_insets(viewport_size)
	var gutter: int = roundi(layout.gutter)
	shell_margin.add_theme_constant_override("margin_left", gutter + roundi(safe.left))
	shell_margin.add_theme_constant_override("margin_right", gutter + roundi(safe.right))
	shell_margin.add_theme_constant_override("margin_top", gutter + roundi(safe.top))
	shell_margin.add_theme_constant_override("margin_bottom", gutter + roundi(safe.bottom))
	root_layout.custom_minimum_size.x = layout.content_width
	root_layout.add_theme_constant_override("separation", 8 if layout.compact_height else 12)

func _render() -> void:
	for child in content.get_children():
		child.queue_free()
	coins_label.text = "★ %d" % game.coins
	hearts_label.text = "♥ %d" % game.hearts
	feedback_label.text = game.feedback
	for view_id in nav_buttons:
		_style_button(nav_buttons[view_id], GOLD if view_id == active_view else Color("#ead2b0"))
		nav_buttons[view_id].custom_minimum_size.y = 38
	if active_view == "atlas":
		_render_atlas()
		return
	if active_view == "closet":
		_render_closet()
		return
	match game.phase:
		GameState.PHASE_FORMULA:
			_render_formula()
		GameState.PHASE_PREPARE:
			_render_prepare()
		GameState.PHASE_SORT:
			_render_sort()
		GameState.PHASE_WASH:
			_render_wash()
		GameState.PHASE_DRY:
			_render_dry()
		GameState.PHASE_FOLD:
			_render_fold()
		GameState.PHASE_DELIVERY:
			_render_delivery()

func _set_active_view(view_id: String) -> void:
	active_view = view_id
	match view_id:
		"atlas":
			game.feedback = "Keşfedilen formüller sonraki siparişlerde burada kalır."
		"closet":
			game.feedback = "Her üründen rafta en fazla iki paket bulunur."
		_:
			game.feedback = "Siparişe kaldığın yerden devam et."
	_render()

func _save_progress() -> void:
	SaveData.save_to_disk(game)

func _on_feedback_event(success: bool, intensity: String) -> void:
	feedback_fx.play(success, intensity, feedback_label, self)

func _garment_texture(garment_name: String) -> Texture2D:
	match garment_name:
		"Beyaz gömlek":
			return CLEAN_WHITE_SHIRT_TEXTURE
		"İpek bluz":
			return SILK_BLOUSE_TEXTURE
		"Tişört":
			return TSHIRT_TEXTURE
		"Yün kazak":
			return WOOL_SWEATER_TEXTURE
		"Kot":
			return JEANS_TEXTURE
	return null

func _clean_stain_garment_texture(garment_name: String) -> Texture2D:
	if garment_name in ["Beyaz gömlek", "Beyaz bluz", "Beyaz pamuk", "Gömlek"]:
		return CLEAN_WHITE_SHIRT_TEXTURE
	return _garment_texture(garment_name)

func _stain_garment_texture(stain: Dictionary) -> Texture2D:
	if stain.id == "coffee":
		return COFFEE_SHIRT_TEXTURE
	return _clean_stain_garment_texture(stain.garment)

func _stain_overlay_texture(stain_id: String) -> Texture2D:
	match stain_id:
		"wine":
			return WINE_STAIN_TEXTURE
		"grass":
			return GRASS_STAIN_TEXTURE
		"oil":
			return OIL_STAIN_TEXTURE
		"ink":
			return INK_STAIN_TEXTURE
		"mud":
			return MUD_STAIN_TEXTURE
		"sweat":
			return SWEAT_STAIN_TEXTURE
		"rust":
			return RUST_STAIN_TEXTURE
	return null

func _care_effect_texture(stain: Dictionary) -> Texture2D:
	var action_id := ""
	if game.stain_step == GameState.STAIN_ACTION_ONE:
		action_id = stain.action_one
	elif game.stain_step == GameState.STAIN_ACTION_TWO:
		action_id = stain.action_two
	match action_id:
		"brush":
			return CARE_BRUSH_TEXTURE
		"rinse", "soak", "hot_water":
			return CARE_RINSE_TEXTURE
		"dab", "rub", "soften", "paste":
			return CARE_FOAM_TEXTURE
	return null

func _render_atlas() -> void:
	step_label.text = "LEKE ATLASI"
	_title("Bakım formülleri", "%d / %d leke keşfedildi" % [game.discovered_stains.size(), GameState.STAIN_ATLAS.size()])
	for stain in GameState.STAIN_ATLAS:
		var unlocked: bool = game.discovered_stains.has(stain.id)
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _panel_style(Color("#fff8e9") if unlocked else Color("#ded8cc"), 12, Color("#c9bca7")))
		content.add_child(card)
		var row := VBoxContainer.new()
		card.add_child(row)
		var name := Label.new()
		name.text = stain.name if unlocked else "?  Kilitli leke"
		name.add_theme_font_size_override("font_size", 16)
		name.add_theme_color_override("font_color", INK if unlocked else MUTED)
		row.add_child(name)
		var formula := Label.new()
		formula.text = stain.formula if unlocked else "Deneyerek keşfet"
		formula.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		formula.add_theme_color_override("font_color", GREEN if unlocked else MUTED)
		row.add_child(formula)

func _render_closet() -> void:
	step_label.text = "TEMİZLİK DOLABI"
	_title("Ürün stokları", "Paket al; formül adımları birer doz harcar.")
	_scene_art(CLEANING_PRODUCTS_TEXTURE, 170)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	for product_id in GameState.PRODUCTS:
		var product: Dictionary = GameState.PRODUCTS[product_id]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _panel_style(product.color.lightened(0.25), 12, product.color.darkened(0.15)))
		grid.add_child(card)
		var stack := VBoxContainer.new()
		card.add_child(stack)
		var name := Label.new()
		name.text = product.name
		name.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name.add_theme_color_override("font_color", INK)
		stack.add_child(name)
		var max_doses: int = product.doses * 2
		var stock_label := Label.new()
		stock_label.text = "%d / %d doz" % [game.stock[product_id], max_doses]
		stock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stock_label.add_theme_color_override("font_color", MUTED)
		stack.add_child(stock_label)
		var buy := _button("%d ★  +%d doz" % [product.price, product.doses], GREEN)
		buy.custom_minimum_size.y = 42
		buy.disabled = game.coins < product.price or game.stock[product_id] + product.doses > max_doses
		buy.pressed.connect(game.buy_product.bind(product_id))
		stack.add_child(buy)

func _render_formula() -> void:
	var stain: Dictionary = game.current_stain()
	step_label.text = "1 / 7  •  LEKE ÇIKAR"
	_title("%s lekesini çıkar" % stain.name, "Ürünü ve kumaş hareketini doğru sırayla uygula.")
	var garment_texture: Texture2D = _stain_garment_texture(stain)
	var stain_opacity := clampf(1.0 - game.stain_progress / 100.0, 0.0, 1.0)
	_garment_card(stain.garment.to_upper(), stain.garment_color, stain.name.to_upper(), Color("#8b593d"), garment_texture, _stain_overlay_texture(stain.id), stain_opacity, _care_effect_texture(stain))

	var progress := ProgressBar.new()
	progress.value = game.stain_progress
	progress.show_percentage = false
	progress.custom_minimum_size = Vector2(0, 16)
	progress.add_theme_stylebox_override("background", _panel_style(Color("#e2d6c3"), 8))
	progress.add_theme_stylebox_override("fill", _panel_style(GOLD, 8))
	content.add_child(progress)
	var stage := Label.new()
	stage.text = _stain_stage_text()
	stage.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stage.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stage.add_theme_font_size_override("font_size", 16)
	stage.add_theme_color_override("font_color", INK)
	content.add_child(stage)

	if game.stain_step == GameState.STAIN_PRODUCT_ONE or game.stain_step == GameState.STAIN_PRODUCT_TWO:
		_render_product_picker()
	elif game.stain_step == GameState.STAIN_ACTION_ONE:
		_render_stain_action_picker(stain.action_one, 1)
	elif game.stain_step == GameState.STAIN_ACTION_TWO:
		_render_stain_action_picker(stain.action_two, stain.action_repeats)
	elif game.stain_step == GameState.STAIN_COMPLETE:
		var next := _button("TERS ÇEVİRMEYE GEÇ  →", WOOD)
		next.pressed.connect(game.continue_from_formula)
		content.add_child(next)

func _render_product_picker() -> void:
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	for product_id in GameState.PRODUCTS:
		var product: Dictionary = GameState.PRODUCTS[product_id]
		var selected: bool = game.selected_product == product_id
		var button := _button("%s  ·  %d doz" % [product.name, game.stock[product_id]], product.color if not selected else GOLD)
		button.pressed.connect(game.toggle_product.bind(product_id))
		grid.add_child(button)
	var apply := _button("ÜRÜNÜ UYGULA", GREEN)
	apply.disabled = game.selected_product.is_empty()
	apply.pressed.connect(game.apply_formula)
	content.add_child(apply)

func _stain_stage_text() -> String:
	var stain: Dictionary = game.current_stain()
	match game.stain_step:
		GameState.STAIN_PRODUCT_ONE:
			return "1. %s için ilk bakım ürününü seç" % stain.name
		GameState.STAIN_ACTION_ONE:
			return "2. İlk ürünün hareketini uygula"
		GameState.STAIN_PRODUCT_TWO:
			return "3. İkinci bakım ürününü seç"
		GameState.STAIN_ACTION_TWO:
			return "4. Lekeyi çıkaracak son hareketi uygula"
		_:
			return "Leke temizlendi"

func _render_stain_action_picker(expected: String, repeats: int) -> void:
	if repeats > 1:
		var count := Label.new()
		count.text = "Hareket  %d / %d" % [game.stain_action_count, repeats]
		count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count.add_theme_color_override("font_color", MUTED)
		content.add_child(count)
	var options: Array[String] = [expected]
	for candidate in ["dab", "rub", "soak", "brush", "paste", "rinse", "sprinkle", "hot_water", "soften", "squeeze", "sun"]:
		if candidate != expected and options.size() < 3:
			options.append(candidate)
	var offset := absi(hash(expected)) % options.size()
	for _rotation in range(offset):
		options.push_back(options.pop_front())
	for action_id in options:
		var action := _button(GameState.STAIN_ACTIONS[action_id], Color("#ead2b0"))
		action.pressed.connect(game.perform_stain_action.bind(action_id))
		content.add_child(action)

func _render_prepare() -> void:
	var stain: Dictionary = game.current_stain()
	step_label.text = "2 / 7  •  HAZIRLA"
	_title("Ters çevir", "Renkleri ve baskıları yıkama sırasında koru.")
	var garment_texture: Texture2D = _clean_stain_garment_texture(stain.garment)
	_garment_card(stain.garment.to_upper(), stain.garment_color, "ÖN YÜZ", Color("#9f8e79"), garment_texture)
	var note := Label.new()
	note.text = "↻  Kumaşı iç yüzü dışa gelecek şekilde çevir"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 16)
	note.add_theme_color_override("font_color", INK)
	content.add_child(note)
	var flip := _button("TERS ÇEVİR", GREEN)
	flip.pressed.connect(game.flip_garment)
	content.add_child(flip)

func _render_sort() -> void:
	step_label.text = "3 / 7  •  RENKLERİNE AYIR"
	_title("Doğru sepete koy", "İpek ve yün kendi renk grubuna, file torbayla gider.")
	var garment: Dictionary = game.current_garment()
	_garment_card(garment.name.to_upper(), garment.color, "HASSAS" if garment.delicate else "GÜNLÜK", GOLD if garment.delicate else GREEN, _garment_texture(garment.name))
	var count := Label.new()
	count.text = "%d / %d parça" % [game.garment_index + 1, GameState.GARMENTS.size()]
	count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count.add_theme_color_override("font_color", MUTED)
	content.add_child(count)
	var drag_source: Button = DragSource.new()
	drag_source.text = "↕  PARÇAYI TUT VE SEPETE SÜRÜKLE"
	drag_source.payload = {"kind": "garment", "index": game.garment_index}
	drag_source.custom_minimum_size = Vector2(0, 46)
	_style_button(drag_source, Color("#f2d69c"))
	content.add_child(drag_source)
	var basket_art := TextureRect.new()
	basket_art.texture = BASKETS_TEXTURE
	basket_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	basket_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	basket_art.custom_minimum_size = Vector2(0, 125)
	basket_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(basket_art)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	content.add_child(row)
	for group in ["white", "colored", "dark"]:
		var titles := {"white": "Beyazlar", "colored": "Renkliler", "dark": "Koyular"}
		var colors := {"white": Color("#ede8dc"), "colored": Color("#d98d8a"), "dark": Color("#69625e")}
		var button = BasketTarget.new()
		button.text = titles[group]
		button.group_id = group
		button.garment_dropped.connect(game.sort_current)
		_style_button(button, colors[group])
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(game.sort_current.bind(group))
		row.add_child(button)

func _render_wash() -> void:
	step_label.text = "4 / 7  •  SIRAYLA YIKA"
	_title("Yükü ve programı seç", "Açıktan koyuya ilerle; hassas parçaları koru.")
	var washer := TextureRect.new()
	washer.texture = WASHER_TEXTURE
	washer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	washer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	washer.custom_minimum_size = Vector2(0, 235)
	washer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(washer)
	var washer_text := Label.new()
	washer_text.text = "%d / 3 yük tamamlandı" % game.wash_index
	washer_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	washer_text.add_theme_font_size_override("font_size", 16)
	washer_text.add_theme_color_override("font_color", INK)
	content.add_child(washer_text)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 7)
	content.add_child(row)
	var names := {"white": "Beyazlar", "colored": "Renkliler", "dark": "Koyular"}
	var colors := {"white": Color("#ede8dc"), "colored": Color("#d98d8a"), "dark": Color("#69625e")}
	for index in range(GameState.WASH_ORDER.size()):
		var group: String = GameState.WASH_ORDER[index]
		var label: String = "✓ " + names[group] if index < game.wash_index else names[group]
		var button := _button(label, colors[group])
		button.disabled = index < game.wash_index or not game.selected_wash_group.is_empty()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(game.select_wash_group.bind(group))
		row.add_child(button)
	if not game.selected_wash_group.is_empty():
		var program_title := Label.new()
		program_title.text = "Program seç"
		program_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		program_title.add_theme_font_size_override("font_size", 18)
		program_title.add_theme_color_override("font_color", INK)
		content.add_child(program_title)
		var programs := HBoxContainer.new()
		programs.add_theme_constant_override("separation", 8)
		content.add_child(programs)
		var normal := _button("NORMAL", Color("#9dbed8"))
		normal.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		normal.pressed.connect(game.run_wash_program.bind("normal"))
		programs.add_child(normal)
		var delicate := _button("HASSAS", Color("#d9a3a0"))
		delicate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		delicate.pressed.connect(game.run_wash_program.bind("delicate"))
		programs.add_child(delicate)

func _render_dry() -> void:
	step_label.text = "5 / 7  •  KURUT"
	_title("Doğru yöntemle kurut", "Kumaşın formunu koruyacak yöntemi seç.")
	_scene_art(DRYING_RACK_TEXTURE, 140)
	var garment: Dictionary = game.current_drying_garment()
	_garment_card(garment.name.to_upper(), garment.color, "HASSAS" if garment.delicate else "TEMİZ", GOLD if garment.delicate else GREEN, _garment_texture(garment.name))
	var progress := Label.new()
	progress.text = "%d / %d parça asıldı" % [game.dry_index, GameState.GARMENTS.size()]
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress.add_theme_color_override("font_color", MUTED)
	content.add_child(progress)
	var methods := HBoxContainer.new()
	methods.add_theme_constant_override("separation", 8)
	content.add_child(methods)
	var hang := _button("İPE AS", GREEN)
	hang.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hang.pressed.connect(game.dry_current.bind("hang"))
	methods.add_child(hang)
	var flat := _button("DÜZ SER", Color("#9dbed8"))
	flat.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	flat.pressed.connect(game.dry_current.bind("flat"))
	methods.add_child(flat)

func _render_fold() -> void:
	step_label.text = "6 / 7  •  KATLA"
	_title("Kat izlerini takip et", "Parmağını doğru yönlere sırayla sürükle.")
	_scene_art(FOLDING_TABLE_TEXTURE, 140)
	var garment: Dictionary = game.current_folding_garment()
	_garment_card(garment.name.to_upper(), garment.color, "KURU", GREEN, _garment_texture(garment.name))
	var progress := Label.new()
	progress.text = "%d / %d parça  •  %d / 3 kat" % [game.fold_index, GameState.GARMENTS.size(), game.fold_step]
	progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	progress.add_theme_color_override("font_color", MUTED)
	content.add_child(progress)
	var swipe_pad = FoldSwipePad.new()
	swipe_pad.custom_minimum_size = Vector2(0, 130)
	swipe_pad.add_theme_stylebox_override("panel", _panel_style(Color("#f6dfba"), 18, Color("#c18a5b"), 2))
	swipe_pad.swiped.connect(game.fold_current)
	content.add_child(swipe_pad)
	var accessibility := Label.new()
	accessibility.text = "Dokunma alternatifi"
	accessibility.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	accessibility.add_theme_color_override("font_color", MUTED)
	content.add_child(accessibility)
	var directions := HBoxContainer.new()
	directions.add_theme_constant_override("separation", 8)
	content.add_child(directions)
	for direction in ["left", "up", "right"]:
		var labels := {"left": "← SOL", "up": "↑ YUKARI", "right": "SAĞ →"}
		var button := _button(labels[direction], WOOD)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(game.fold_current.bind(direction))
		directions.add_child(button)

func _render_delivery() -> void:
	step_label.text = "7 / 7  •  TESLİM VE ÖDEME"
	_title("Sepet hazır!", "Temiz kıyafetler, mutlu hikâyeler.")
	_object_art(DELIVERY_BASKET_TEXTURE, 210)
	var receipt := PanelContainer.new()
	receipt.add_theme_stylebox_override("panel", _panel_style(PAPER, 10, Color("#c9bca7")))
	content.add_child(receipt)
	var receipt_text := Label.new()
	receipt_text.text = "TESLİM FİŞİ\n\nLekesi çıkan parça      20 altın\nTemiz gelen 4 parça     40 altın\n────────────────────\nTOPLAM                   60 altın"
	receipt_text.add_theme_font_size_override("font_size", 16)
	receipt_text.add_theme_color_override("font_color", INK)
	receipt.add_child(receipt_text)
	var earned := Label.new()
	earned.text = "+60 ★"
	earned.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	earned.add_theme_font_size_override("font_size", 36)
	earned.add_theme_color_override("font_color", GOLD)
	content.add_child(earned)
	var replay := _button("YENİ SEPET", GREEN)
	replay.pressed.connect(game.reset)
	content.add_child(replay)

func _title(title_text: String, subtitle: String) -> void:
	var title := Label.new()
	title.text = title_text
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 27)
	title.add_theme_color_override("font_color", INK)
	content.add_child(title)
	var sub := Label.new()
	sub.text = subtitle
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.add_theme_font_size_override("font_size", 14)
	sub.add_theme_color_override("font_color", MUTED)
	content.add_child(sub)

func _garment_card(title_text: String, garment_color: Color, badge: String, badge_color: Color, texture: Texture2D = null, stain_overlay: Texture2D = null, stain_opacity: float = 1.0, care_effect: Texture2D = null) -> void:
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(0, 225)
	card.add_theme_stylebox_override("panel", _panel_style(Color("#ead2b0"), 20, Color("#c18a5b"), 2))
	content.add_child(card)
	var center := CenterContainer.new()
	card.add_child(center)
	var stack := VBoxContainer.new()
	stack.custom_minimum_size = Vector2(230, 0)
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_child(stack)
	var label := Label.new()
	label.text = title_text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 17)
	label.add_theme_color_override("font_color", INK)
	if texture != null:
		var art_layer := Control.new()
		art_layer.custom_minimum_size = Vector2(230, 150)
		stack.add_child(art_layer)
		var art := TextureRect.new()
		art.texture = texture
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art_layer.add_child(art)
		if stain_overlay != null and stain_opacity > 0.0:
			var stain_art := TextureRect.new()
			stain_art.texture = stain_overlay
			stain_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			stain_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			stain_art.modulate.a = stain_opacity
			stain_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
			stain_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			art_layer.add_child(stain_art)
		if care_effect != null:
			var effect_art := TextureRect.new()
			effect_art.texture = care_effect
			effect_art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			effect_art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			effect_art.modulate.a = 0.78
			effect_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
			effect_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			art_layer.add_child(effect_art)
		stack.add_child(label)
	else:
		var garment := PanelContainer.new()
		garment.custom_minimum_size = Vector2(180, 105)
		garment.add_theme_stylebox_override("panel", _panel_style(garment_color, 28, garment_color.darkened(0.2), 2))
		stack.add_child(garment)
		garment.add_child(label)
	var badge_label := Label.new()
	badge_label.text = badge
	badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge_label.add_theme_font_size_override("font_size", 13)
	badge_label.add_theme_color_override("font_color", badge_color)
	stack.add_child(badge_label)

func _scene_art(texture: Texture2D, minimum_height: float) -> void:
	var frame := PanelContainer.new()
	var available_width := maxf(260.0, root_layout.custom_minimum_size.x)
	var frame_width := minf(420.0, available_width)
	frame.custom_minimum_size = Vector2(frame_width, maxf(minimum_height, frame_width / 1.5))
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.clip_contents = true
	frame.add_theme_stylebox_override("panel", _panel_style(Color("#ead2b0"), 18, Color("#c18a5b"), 2))
	content.add_child(frame)
	var art := TextureRect.new()
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(art)

func _object_art(texture: Texture2D, minimum_height: float) -> void:
	var frame := PanelContainer.new()
	var available_width := maxf(260.0, root_layout.custom_minimum_size.x)
	var frame_width := minf(360.0, available_width)
	frame.custom_minimum_size = Vector2(frame_width, minimum_height)
	frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	frame.clip_contents = true
	frame.add_theme_stylebox_override("panel", _panel_style(Color("#f6dfba"), 18, Color("#c18a5b"), 2))
	content.add_child(frame)
	var art := TextureRect.new()
	art.texture = texture
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(art)

func _button(label: String, color: Color) -> Button:
	var button := Button.new()
	button.text = label
	_style_button(button, color)
	return button

func _style_button(button: Button, color: Color) -> void:
	button.custom_minimum_size = Vector2(0, 50)
	button.add_theme_font_size_override("font_size", 14)
	button.add_theme_color_override("font_color", INK)
	button.add_theme_color_override("font_hover_color", INK)
	button.add_theme_color_override("font_pressed_color", INK)
	button.add_theme_stylebox_override("normal", _panel_style(color, 12, color.darkened(0.2)))
	button.add_theme_stylebox_override("hover", _panel_style(color.lightened(0.08), 12, color.darkened(0.25), 2))
	button.add_theme_stylebox_override("pressed", _panel_style(color.darkened(0.08), 12, color.darkened(0.25), 2))
	button.add_theme_stylebox_override("disabled", _panel_style(Color("#d7d0c4"), 12, Color("#b9b0a3")))

func _panel_style(color: Color, radius: int, border_color := Color.TRANSPARENT, border_width := 0) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.border_color = border_color
	style.border_width_left = border_width
	style.border_width_top = border_width
	style.border_width_right = border_width
	style.border_width_bottom = border_width
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	return style
