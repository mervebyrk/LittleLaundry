extends Control

const GameState = preload("res://scripts/game_state.gd")
const Responsive = preload("res://scripts/responsive_layout.gd")
const SaveData = preload("res://scripts/save_data.gd")
const FeedbackFX = preload("res://scripts/feedback_fx.gd")
const EconomyRules = preload("res://scripts/economy_rules.gd")
const MonetizationService = preload("res://scripts/monetization_service.gd")
const ProgressionRules = preload("res://scripts/progression_rules.gd")
const UI_FONT = preload("res://assets/fonts/Nunito-Variable.ttf")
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
var monetization
var runtime_timer: Timer
var view_transitioning := false

func _ready() -> void:
	var app_theme := Theme.new()
	app_theme.default_font = UI_FONT
	app_theme.default_font_size = 15
	theme = app_theme
	game = GameState.new()
	SaveData.load_from_disk(game)
	game.changed.connect(_render)
	game.changed.connect(_save_progress)
	game.feedback_event.connect(_on_feedback_event)
	feedback_fx = FeedbackFX.new()
	add_child(feedback_fx)
	monetization = MonetizationService.new()
	monetization.service_unavailable.connect(_on_monetization_unavailable)
	add_child(monetization)
	runtime_timer = Timer.new()
	runtime_timer.wait_time = 1.0
	runtime_timer.timeout.connect(_on_runtime_tick)
	add_child(runtime_timer)
	runtime_timer.start()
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
	for view_id in ["game", "room", "atlas", "closet"]:
		var names := {"game": "OYUN", "room": "ODA", "atlas": "ATLAS", "closet": "DOLAP"}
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
	if not _view_unlocked(active_view):
		active_view = "game"
	for child in content.get_children():
		child.queue_free()
	coins_label.text = "★ %d" % game.coins
	hearts_label.text = "♥ %d/%d" % [game.hearts, EconomyRules.MAX_LIVES]
	feedback_label.text = "%s\nSipariş kalitesi: %d / 100" % [game.feedback, game.order_quality] if game.phase != GameState.PHASE_DELIVERY else game.feedback
	for view_id in nav_buttons:
		nav_buttons[view_id].visible = _view_unlocked(view_id)
		_style_button(nav_buttons[view_id], GOLD if view_id == active_view else Color("#ead2b0"))
		nav_buttons[view_id].custom_minimum_size.y = 38
	if active_view == "atlas":
		_render_atlas()
		return
	if active_view == "closet":
		_render_closet()
		return
	if active_view == "room":
		_render_room()
		return
	_render_learning_guide()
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
	if view_transitioning or not _view_unlocked(view_id):
		return
	if view_id == active_view:
		_render()
		return
	view_transitioning = true
	var fade_out := create_tween()
	fade_out.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	fade_out.tween_property(content, "modulate:a", 0.0, 0.12)
	fade_out.tween_callback(_finish_view_swap.bind(view_id))

func _finish_view_swap(view_id: String) -> void:
	active_view = view_id
	match view_id:
		"room":
			game.feedback = "İstasyon kapasitesi aynı anda yapabileceğin işleri artırır."
		"atlas":
			game.feedback = "Keşfedilen formüller sonraki siparişlerde burada kalır."
		"closet":
			game.feedback = "Her üründen rafta en fazla iki paket bulunur."
		_:
			game.feedback = "Siparişe kaldığın yerden devam et."
	_render()
	content.modulate.a = 0.0
	var fade_in := create_tween()
	fade_in.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade_in.tween_property(content, "modulate:a", 1.0, 0.18)
	fade_in.tween_callback(func() -> void: view_transitioning = false)

func _view_unlocked(view_id: String) -> bool:
	return ProgressionRules.feature_unlocked(view_id, game.completed_orders, game.discovered_stains.size())

func _save_progress() -> void:
	SaveData.save_to_disk(game)

func _on_feedback_event(success: bool, intensity: String) -> void:
	feedback_fx.play(success, intensity, feedback_label, self)

func _on_runtime_tick() -> void:
	var state_changed: bool = game.refresh_time()
	if not state_changed and (game.phase == GameState.PHASE_WASH or active_view == "room"):
		_render()

func _on_monetization_unavailable(message: String) -> void:
	game.feedback = message
	_render()

func _render_learning_guide() -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(Color("#edf3df"), 14, Color("#b8c8a6"), 2))
	content.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 4)
	panel.add_child(stack)
	var level := Label.new()
	level.text = ProgressionRules.stage_name(game.completed_orders).to_upper()
	level.add_theme_font_size_override("font_size", 13)
	level.add_theme_color_override("font_color", GREEN)
	stack.add_child(level)
	var explanation := Label.new()
	explanation.text = _context_explanation()
	explanation.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	explanation.add_theme_color_override("font_color", INK)
	stack.add_child(explanation)

func _render_section_explanation(kicker: String, message: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(Color("#edf3df"), 12, Color("#b8c8a6")))
	content.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	var label := Label.new()
	label.text = kicker
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", GREEN)
	stack.add_child(label)
	var body := Label.new()
	body.text = message
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.add_theme_color_override("font_color", INK)
	stack.add_child(body)

func _context_explanation() -> String:
	var guided: bool = game.completed_orders == 0
	match game.phase:
		GameState.PHASE_FORMULA:
			var stain: Dictionary = game.current_stain()
			if guided:
				match game.stain_step:
					GameState.STAIN_PRODUCT_ONE:
						return "Önce lekeye bak: %s için başlangıç ürünü %s. Ürüne dokun, ardından Ürünü Uygula." % [stain.name, GameState.PRODUCTS[stain.product_one].name]
					GameState.STAIN_ACTION_ONE:
						return "Ürün lekeyi hazırladı. Şimdi kumaşa zarar vermeden “%s” hareketini uygula." % GameState.STAIN_ACTIONS[stain.action_one]
					GameState.STAIN_PRODUCT_TWO:
						return "İlk bakım tamam. Lekeyi çözmek için şimdi %s seç." % GameState.PRODUCTS[stain.product_two].name
					GameState.STAIN_ACTION_TWO:
						return "Son adım “%s”. Sayaç tamamlanana kadar aynı nazik hareketi tekrarla." % GameState.STAIN_ACTIONS[stain.action_two]
			return "Leke türünü ve kumaşı birlikte düşün. Yanlış ürün doz harcar; yanlış hareket kaliteyi düşürür. Atlas, öğrendiğin formülleri saklar."
		GameState.PHASE_PREPARE:
			return "Kıyafeti ters çevirmek dış yüzeyi, rengi ve baskıyı tambur sürtünmesinden korur. Bu siparişte düğmeye dokunman yeterli."
		GameState.PHASE_SORT:
			var garment: Dictionary = game.current_garment()
			if guided and not garment.is_empty():
				return "%s, %s sepetine gider. Parçayı sürükleyebilir veya doğru sepete dokunabilirsin." % [garment.name, _wash_group_name(garment.group)]
			return "Renk aktarımını önlemek için beyaz, renkli ve koyu parçaları ayır. Hassas etiketi olan parçalar da kendi renk grubunda kalır."
		GameState.PHASE_WASH:
			if guided and game.wash_index < GameState.WASH_ORDER.size():
				var group: String = GameState.WASH_ORDER[game.wash_index]
				return "Sıradaki yük %s. %s programını seç; her yük tam 5 dakika sürer." % [_wash_group_name(group), "Hassas" if GameState.WASH_PROGRAMS[group] == "delicate" else "Normal"]
			return "Açık renkten koyuya ilerle. Makine çalışırken başka bakım işleri yapabilir; ek makineyle yükleri eşzamanlı başlatabilirsin."
		GameState.PHASE_DRY:
			var garment: Dictionary = game.current_drying_garment()
			if guided and not garment.is_empty():
				return "%s için doğru yöntem: %s. Özellikle yün gibi ağır ve hassas kumaşlar düz kurutulur." % [garment.name, "Düz ser" if garment.dry_method == "flat" else "İpe as"]
			return "Bakım etiketini düşün: şeklini kaybedebilecek parçayı düz ser, dayanıklı parçayı ipe as."
		GameState.PHASE_FOLD:
			var garment: Dictionary = game.current_folding_garment()
			if guided and not garment.is_empty():
				return "Kat izini sırayla takip et. Şimdiki yön: %s. Sürükleme yerine alttaki erişilebilir düğmeleri de kullanabilirsin." % _direction_name(garment.fold[game.fold_step])
			return "Kenarları kat izlerine hizala. Yanlış yön ilerletmez ve sipariş kalitesini biraz düşürür."
		GameState.PHASE_DELIVERY:
			return "Teslim fişi kalite ile ödemeyi açıkça gösterir. 60 altı sipariş reddedilir ve yalnız bu durumda bir can kullanılır."
	return "Her yeni sistem, önce kısa bir açıklama ve sınırlı seçeneklerle tanıtılır."

func _step_text(number: int, label: String) -> String:
	return "ADIM %d  •  %s" % [number, label] if game.completed_orders == 0 else "%d / 7  •  %s" % [number, label]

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
	_title("Bakım formülleri", "%d formül öğrenildi" % game.discovered_stains.size())
	_render_section_explanation("NASIL ÇALIŞIR?", "Bir lekeyi başarıyla temizlediğinde formülü burada kalıcı olarak açılır. Henüz karşılaşmadığın lekeler açıklanmaz.")
	var mystery_shown := false
	for stain in GameState.STAIN_ATLAS:
		var unlocked: bool = game.discovered_stains.has(stain.id)
		if not unlocked and (mystery_shown or game.completed_orders >= 3):
			if game.completed_orders < 3:
				continue
		if not unlocked:
			mystery_shown = true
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
	_render_section_explanation("YENİ SİSTEM", "Her uygulama bir doz tüketir. Yalnız öğrendiğin ve sıradaki siparişte karşılaşacağın ürünler burada görünür; rafta ürün başına iki paket saklanabilir.")
	_scene_art(CLEANING_PRODUCTS_TEXTURE, 170)
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	for product_id in _unlocked_product_ids():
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

func _unlocked_product_ids() -> Array[String]:
	if game.completed_orders >= 3:
		var all_products: Array[String] = []
		for product_id in GameState.PRODUCTS:
			all_products.append(product_id)
		return all_products
	var result: Array[String] = []
	var visible_stain_count := mini(GameState.STAIN_ATLAS.size(), game.completed_orders + 1)
	for index in range(visible_stain_count):
		var stain: Dictionary = GameState.STAIN_ATLAS[index]
		for product_id in [stain.product_one, stain.product_two]:
			if not result.has(product_id):
				result.append(product_id)
	return result

func _render_room() -> void:
	step_label.text = "ÇAMAŞIR ODASI"
	_title("İstasyonlarını geliştir", "Altın biriktir; bekleme süresini değil aynı anda iş kapasiteni büyüt.")
	_render_section_explanation("YENİ SİSTEM", "Makine yükseltmesi yükleri aynı anda çalıştırır. Askı ve raflar, yıkama sürerken alabileceğin ek bakım işlerini artırır. Önce ihtiyacın olan kapasiteyi seç.")
	var now := int(Time.get_unix_time_from_system())
	if game.hearts < EconomyRules.MAX_LIVES:
		var life_timer := Label.new()
		life_timer.text = "Sonraki ücretsiz can: %s" % _format_duration(game.seconds_until_next_life(now))
		life_timer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		life_timer.add_theme_color_override("font_color", RED)
		content.add_child(life_timer)

	var station_data := {
		"machine": {"title": "Çamaşır makineleri", "detail": "Aynı anda yıkanabilen yük"},
		"drying": {"title": "Askı alanları", "detail": "Her ek askı, beklerken +1 müşteri bakım işi açar"},
		"folding": {"title": "Katlama rafları", "detail": "Her ek raf, beklerken +1 müşteri bakım işi açar"},
	}
	for station_id in ["machine", "drying", "folding"]:
		var station: Dictionary = station_data[station_id]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _panel_style(Color("#fff8e9"), 14, Color("#d8b98c")))
		content.add_child(card)
		var stack := VBoxContainer.new()
		card.add_child(stack)
		var station_title := Label.new()
		station_title.text = "%s  •  %d / %d" % [station.title, game.station_slots(station_id), EconomyRules.station_limit(station_id)]
		station_title.add_theme_font_size_override("font_size", 17)
		station_title.add_theme_color_override("font_color", INK)
		stack.add_child(station_title)
		var detail := Label.new()
		detail.text = station.detail
		detail.add_theme_color_override("font_color", MUTED)
		stack.add_child(detail)
		var cost := EconomyRules.upgrade_cost(station_id, game.station_slots(station_id))
		var upgrade := _button("EN YÜKSEK SEVİYE" if cost < 0 else "%d ★  YÜKSELT" % cost, GOLD)
		upgrade.disabled = cost < 0 or game.coins < cost
		upgrade.pressed.connect(game.upgrade_station.bind(station_id))
		stack.add_child(upgrade)

	var jobs_title := Label.new()
	jobs_title.text = "Makine durumu"
	jobs_title.add_theme_font_size_override("font_size", 18)
	jobs_title.add_theme_color_override("font_color", INK)
	content.add_child(jobs_title)
	var order_jobs: Array[Dictionary] = game.wash_queue.jobs_for_order(game.completed_orders)
	if order_jobs.is_empty():
		var empty := Label.new()
		empty.text = "Şu anda çalışan yük yok."
		empty.add_theme_color_override("font_color", MUTED)
		content.add_child(empty)
	else:
		for job in order_jobs:
			var job_label := Label.new()
			job_label.text = "%s • %s" % [_wash_group_name(job.group), "Hazır" if job.status == "ready" else _format_duration(game.wash_queue.remaining_seconds(job, now))]
			job_label.add_theme_stylebox_override("normal", _panel_style(Color("#edf3df"), 10, Color("#bac9a7")))
			job_label.add_theme_color_override("font_color", GREEN)
			content.add_child(job_label)
	if not ProgressionRules.feature_unlocked("offers", game.completed_orders):
		var future := Label.new()
		future.text = "İsteğe bağlı reklam ve mağaza destekleri, 3 sipariş tamamlandıktan sonra açıklanır."
		future.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		future.add_theme_color_override("font_color", MUTED)
		content.add_child(future)
		return

	var monetization_note := Label.new()
	monetization_note.text = "Her siparişte ürün veya can desteğinden yalnız biri seçilebilir. Ödül yalnız tamamlanmış reklam callback'i sonrası verilir; zorunlu reklam kullanılmaz."
	monetization_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	monetization_note.add_theme_color_override("font_color", MUTED)
	content.add_child(monetization_note)
	var offers := HBoxContainer.new()
	offers.add_theme_constant_override("separation", 8)
	content.add_child(offers)
	var life_ad := _button("REKLAMLA +1 CAN", Color("#d9a3a0"))
	if game.support_reward_claimed:
		life_ad.text = "DESTEK BU SİPARİŞTE KULLANILDI"
	life_ad.disabled = not monetization.rewarded_ads_available or not game.can_claim_rewarded_ad("life_refill", now)
	life_ad.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	life_ad.pressed.connect(monetization.request_rewarded_ad.bind("life_refill"))
	offers.add_child(life_ad)

	var shop_title := Label.new()
	shop_title.text = "İsteğe bağlı mağaza teklifleri"
	shop_title.add_theme_font_size_override("font_size", 18)
	shop_title.add_theme_color_override("font_color", INK)
	content.add_child(shop_title)
	var offer_names := {
		"gold_250": "250 ALTIN",
		"gold_700": "700 ALTIN",
		"lives_full": "CANLARI DOLDUR",
		"starter_bundle": "BAŞLANGIÇ PAKETİ",
	}
	for product_id in offer_names:
		var store_offer := _button("%s  •  %s" % [offer_names[product_id], "MAĞAZAYI AÇ" if monetization.store_available else "SAĞLAYICI BEKLENİYOR"], GOLD)
		store_offer.disabled = not monetization.store_available
		store_offer.pressed.connect(monetization.request_purchase.bind(product_id))
		content.add_child(store_offer)

func _render_formula() -> void:
	var stain: Dictionary = game.current_stain()
	step_label.text = _step_text(1, "LEKE ÇIKAR")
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
	var stain: Dictionary = game.current_stain()
	var needed_product: String = stain.product_one if game.stain_step == GameState.STAIN_PRODUCT_ONE else stain.product_two
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	for product_id in _visible_product_ids(needed_product):
		var product: Dictionary = GameState.PRODUCTS[product_id]
		var selected: bool = game.selected_product == product_id
		var button := _button("%s  ·  %d doz" % [product.name, game.stock[product_id]], product.color if not selected else GOLD)
		button.pressed.connect(game.toggle_product.bind(product_id))
		grid.add_child(button)
	var needed: Dictionary = GameState.PRODUCTS[needed_product]
	if game.stock[needed_product] <= 0:
		if not game.support_reward_claimed:
			var product_placement := "product_refill:" + needed_product
			var rewarded_product := _button("REKLAM İZLE  •  +1 DOZ\n%s" % needed.name, Color("#9dbed8"))
			rewarded_product.disabled = not monetization.rewarded_ads_available or not game.can_claim_rewarded_ad(product_placement)
			rewarded_product.pressed.connect(monetization.request_rewarded_ad.bind(product_placement))
			content.add_child(rewarded_product)
			if not monetization.rewarded_ads_available:
				var provider_note := Label.new()
				provider_note.text = "Ödüllü reklam sağlayıcısı bağlandığında bu destek kullanılabilir."
				provider_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				provider_note.add_theme_color_override("font_color", MUTED)
				content.add_child(provider_note)
		else:
			var used := Label.new()
			used.text = "Bu siparişteki tek ürün/can reklam desteği kullanıldı."
			used.add_theme_color_override("font_color", MUTED)
			content.add_child(used)
		if not monetization.rewarded_ads_available and game.coins < int(needed.price) and not game.emergency_refill_used:
			var emergency := _button("ÇEVRİMDIŞI ACİL YARDIM  •  +1 DOZ", Color("#f4df9c"))
			emergency.pressed.connect(game.claim_emergency_dose.bind(needed_product))
			content.add_child(emergency)
	var apply := _button("ÜRÜNÜ UYGULA", GREEN)
	apply.disabled = game.selected_product.is_empty()
	apply.pressed.connect(game.apply_formula)
	content.add_child(apply)

func _visible_product_ids(needed_product: String) -> Array[String]:
	var result: Array[String] = [needed_product]
	for product_id in GameState.PRODUCTS:
		if product_id != needed_product:
			result.append(product_id)
		if result.size() >= ProgressionRules.product_choice_count(game.completed_orders):
			break
	var target_slot := absi(hash(game.current_stain().id + str(game.stain_step))) % result.size()
	var swap := result[target_slot]
	result[target_slot] = result[0]
	result[0] = swap
	return result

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
	step_label.text = _step_text(2, "HAZIRLA")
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
	step_label.text = _step_text(3, "RENKLERİNE AYIR")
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
	step_label.text = _step_text(4, "SIRAYLA YIKA")
	_title("Yükü ve programı seç", "Açıktan koyuya ilerle; hassas parçaları koru.")
	var washer := TextureRect.new()
	washer.texture = WASHER_TEXTURE
	washer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	washer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	washer.custom_minimum_size = Vector2(0, 235)
	washer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(washer)
	var now := int(Time.get_unix_time_from_system())
	var available_machines: int = game.wash_queue.available_slots(now)
	var washer_text := Label.new()
	washer_text.text = "%d / 3 yük başlatıldı  •  %d / %d makine boş" % [game.wash_index, available_machines, game.machine_slots]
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
		button.disabled = index < game.wash_index or not game.selected_wash_group.is_empty() or available_machines <= 0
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
	var order_jobs: Array[Dictionary] = game.wash_queue.jobs_for_order(game.completed_orders)
	for job in order_jobs:
		var status := Label.new()
		status.text = "%s: %s" % [_wash_group_name(job.group), "Hazır" if job.status == "ready" else _format_duration(game.wash_queue.remaining_seconds(job, now))]
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status.add_theme_color_override("font_color", GREEN if job.status == "ready" else MUTED)
		content.add_child(status)
	if ProgressionRules.feature_unlocked("side_care", game.completed_orders):
		_render_side_care(now)
	if ProgressionRules.feature_unlocked("room", game.completed_orders) and (available_machines <= 0 or game.wash_index == GameState.WASH_ORDER.size()):
		var room := _button("ÇAMAŞIR ODASINI AÇ", WOOD)
		room.pressed.connect(_set_active_view.bind("room"))
		content.add_child(room)

func _render_side_care(now: int) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(Color("#fff5df"), 14, Color("#dfbf83")))
	content.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	panel.add_child(stack)
	var heading := Label.new()
	heading.text = "BEKLERKEN HIZLI BAKIM  •  %d / %d" % [game.side_tasks_completed, game.side_care_limit()]
	heading.add_theme_font_size_override("font_size", 17)
	heading.add_theme_color_override("font_color", INK)
	stack.add_child(heading)
	var stain: Dictionary = game.current_side_stain()
	if stain.is_empty():
		var info := Label.new()
		info.text = "Makine çalışırken başka bir müşterinin lekeli parçasını temizleyip %d altın kazan." % EconomyRules.SIDE_CARE_REWARD
		info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		info.add_theme_color_override("font_color", MUTED)
		stack.add_child(info)
		var take_job := _button("HIZLI LEKE İŞİ AL", GREEN)
		take_job.disabled = not game.can_start_side_care(now)
		take_job.pressed.connect(game.start_side_care.bind(now))
		stack.add_child(take_job)
		return
	var task := Label.new()
	task.text = "%s • %s\n%s" % [stain.garment, stain.name, stain.warning]
	task.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	task.add_theme_color_override("font_color", INK)
	stack.add_child(task)
	var choices := GridContainer.new()
	choices.columns = 1 if get_viewport_rect().size.x < 480.0 else 3
	choices.add_theme_constant_override("h_separation", 6)
	choices.add_theme_constant_override("v_separation", 6)
	stack.add_child(choices)
	if game.side_task_step == GameState.STAIN_PRODUCT_ONE or game.side_task_step == GameState.STAIN_PRODUCT_TWO:
		for product_id in game.side_product_options():
			var product: Dictionary = GameState.PRODUCTS[product_id]
			var choice := _button("%s\n%d doz" % [product.name, game.stock[product_id]], product.color)
			choice.disabled = game.stock[product_id] <= 0
			choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			choice.pressed.connect(game.apply_side_product.bind(product_id, now))
			choices.add_child(choice)
	else:
		for action_id in game.side_action_options():
			var action := _button(GameState.STAIN_ACTIONS[action_id], Color("#9dbed8"))
			action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			action.pressed.connect(game.perform_side_action.bind(action_id, now))
			choices.add_child(action)
	var cancel := _button("HIZLI İŞİ BIRAK", Color("#ead2b0"))
	cancel.pressed.connect(game.cancel_side_care)
	stack.add_child(cancel)

func _render_dry() -> void:
	step_label.text = _step_text(5, "KURUT")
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
	step_label.text = _step_text(6, "KATLA")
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
	step_label.text = _step_text(7, "TESLİM VE ÖDEME")
	_title("Sepet hazır!", "Temiz kıyafetler, mutlu hikâyeler.")
	_object_art(DELIVERY_BASKET_TEXTURE, 210)
	var receipt := PanelContainer.new()
	receipt.add_theme_stylebox_override("panel", _panel_style(PAPER, 10, Color("#c9bca7")))
	content.add_child(receipt)
	var receipt_text := Label.new()
	if game.last_delivery_accepted:
		receipt_text.text = "TESLİM FİŞİ\n\nSipariş kalitesi        %d / 100\nTemel ödeme              %d altın\nKalite düzenlemesi       %s\n────────────────────\nTOPLAM                   %d altın" % [game.order_quality, EconomyRules.BASE_ORDER_PAYMENT, "+10 altın" if game.order_quality == 100 else "uygulandı", game.last_payment]
	else:
		receipt_text.text = "KALİTE KONTROLÜ\n\nSipariş kalitesi        %d / 100\nKabul sınırı             %d / 100\n────────────────────\nSEPET GERİ ÇEVRİLDİ\n1 can kullanıldı" % [game.order_quality, EconomyRules.BAD_DELIVERY_THRESHOLD]
	receipt_text.add_theme_font_size_override("font_size", 16)
	receipt_text.add_theme_color_override("font_color", INK)
	receipt.add_child(receipt_text)
	var earned := Label.new()
	earned.text = "+%d ★" % game.last_payment if game.last_delivery_accepted else "YENİDEN HAZIRLA"
	earned.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	earned.add_theme_font_size_override("font_size", 36)
	earned.add_theme_color_override("font_color", GOLD)
	content.add_child(earned)
	if game.hearts <= 0:
		var wait := Label.new()
		wait.text = "Yeni sipariş için can yenilenmesi: %s" % _format_duration(game.seconds_until_next_life())
		wait.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wait.add_theme_color_override("font_color", RED)
		content.add_child(wait)
	if game.hearts < EconomyRules.MAX_LIVES and not game.support_reward_claimed:
		var life_support := _button("REKLAM İZLE  •  +1 CAN", Color("#d9a3a0"))
		life_support.disabled = not monetization.rewarded_ads_available or not game.can_claim_rewarded_ad("life_refill")
		life_support.pressed.connect(monetization.request_rewarded_ad.bind("life_refill"))
		content.add_child(life_support)
		if not monetization.rewarded_ads_available:
			var ad_note := Label.new()
			ad_note.text = "Ödüllü reklam sağlayıcısı henüz bağlı değil; ücretsiz can sayacı çalışmaya devam eder."
			ad_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			ad_note.add_theme_color_override("font_color", MUTED)
			content.add_child(ad_note)
	var replay := _button("YENİ SEPET" if game.last_delivery_accepted else "SİPARİŞİ TEKRARLA", GREEN)
	replay.disabled = game.hearts <= 0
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

func _format_duration(total_seconds: int) -> String:
	var safe_seconds := maxi(0, total_seconds)
	return "%02d:%02d" % [floori(safe_seconds / 60.0), safe_seconds % 60]

func _wash_group_name(group: String) -> String:
	return {"white": "Beyazlar", "colored": "Renkliler", "dark": "Koyular"}.get(group, group)

func _direction_name(direction: String) -> String:
	return {"left": "sola", "right": "sağa", "up": "yukarı", "down": "aşağı"}.get(direction, direction)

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
