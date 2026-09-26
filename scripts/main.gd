extends Control

const GameState = preload("res://scripts/game_state.gd")
const Responsive = preload("res://scripts/responsive_layout.gd")
const SaveData = preload("res://scripts/save_data.gd")
const FeedbackFX = preload("res://scripts/feedback_fx.gd")
const EconomyRules = preload("res://scripts/economy_rules.gd")
const MonetizationService = preload("res://scripts/monetization_service.gd")
const ProgressionRules = preload("res://scripts/progression_rules.gd")
const CareHints = preload("res://scripts/care_hints.gd")
const UiIcon = preload("res://scripts/ui_icon.gd")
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
const TITLE_BG := Color("#56624f")
const APPLY_GREEN := Color("#6e9b4e")
const SAGE_LIGHT := Color("#e4eed3")
const ERROR_LIGHT := Color("#f7e0da")
const HONEY_LIGHT := Color("#fbe7b8")
const TABLE_WOOD := Color("#dcae7e")
const TRAY_WOOD := Color("#a6714b")
const TILE := Color("#fcf1dc")
const TILE_EDGE := Color("#e3cba6")
const CARD := Color("#f6e4c6")
const FUTURE := Color("#eadcc4")

const PHASE_ORDER: Array[String] = [
	GameState.PHASE_FORMULA,
	GameState.PHASE_PREPARE,
	GameState.PHASE_SORT,
	GameState.PHASE_WASH,
	GameState.PHASE_DRY,
	GameState.PHASE_FOLD,
	GameState.PHASE_DELIVERY,
]
const PHASE_TITLES := {
	"formula": "Leke Formülü",
	"prepare": "Hazırla",
	"sort": "Renklerine Ayır",
	"wash": "Sırayla Yıka",
	"dry": "Kurut",
	"fold": "Katla",
	"delivery": "Teslim",
}
const VIEW_TITLES := {"home": "Little Laundry", "atlas": "Leke Atlası", "closet": "Temizlik Dolabı", "room": "Çamaşır Odası"}
const NAV_ORDER: Array[String] = ["home", "game", "atlas", "closet", "room"]
const NAV_LABELS := {"home": "Ana", "game": "Sipariş", "atlas": "Atlas", "closet": "Dolap", "room": "Oda"}
const GROUP_NAMES := {"white": "Beyazlar", "colored": "Renkliler", "dark": "Koyular"}
# Source-pixel crops of cleaning_products_shelf.png (1536×1024), one product each.
const PRODUCT_ICON_REGIONS := {
	"lemon": Rect2(184, 253, 207, 207),
	"salt": Rect2(392, 177, 246, 280),
	"vinegar": Rect2(622, 92, 258, 362),
	"baking_soda": Rect2(860, 147, 270, 307),
	"talc": Rect2(1140, 172, 246, 286),
	"liquid_soap": Rect2(141, 511, 252, 359),
	"alcohol": Rect2(396, 527, 209, 344),
	"gall_soap": Rect2(614, 596, 295, 276),
	"glycerin": Rect2(906, 533, 190, 338),
	"oxygen_bleach": Rect2(1097, 545, 307, 329),
}
# Thirds of laundry_baskets.png (2032×774).
const BASKET_REGIONS := {
	"white": Rect2(0, 0, 677, 774),
	"colored": Rect2(677, 0, 677, 774),
	"dark": Rect2(1354, 0, 678, 774),
}

var game
var content: VBoxContainer
var feedback_panel: PanelContainer
var feedback_icon_holder: CenterContainer
var feedback_label: Label
var coins_label: Label
var hearts_label: Label
var title_label: Label
var back_button: Button
var journey_row: HBoxContainer
var nav_row: HBoxContainer
var shell_margin: MarginContainer
var root_layout: VBoxContainer
var nav_buttons := {}
var active_view := "home"
var feedback_fx
var monetization
var runtime_timer: Timer
var view_transitioning := false
var render_queued := false
var title_font: FontVariation
var bold_font: FontVariation
var icon_cache := {}
# Hints escalate per decision: every miss or "one more hint" tap raises the level until the answer is shown.
var hint_key := ""
var hint_misses := 0
var prep_done: Array[String] = []
var feedback_tone := "info"
var toned_feedback := ""

func _ready() -> void:
	title_font = _font_weight(900)
	bold_font = _font_weight(800)
	var app_theme := Theme.new()
	app_theme.default_font = _font_weight(600)
	app_theme.default_font_size = 15
	theme = app_theme
	game = GameState.new()
	SaveData.load_from_disk(game)
	game.changed.connect(_queue_render)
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

# Nunito Variable's default instance is weight 200 (ExtraLight), which reads as washed out on the art.
func _font_weight(weight: int) -> FontVariation:
	var font := FontVariation.new()
	font.base_font = UI_FONT
	font.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("weight"): weight}
	return font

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

	root_layout = VBoxContainer.new()
	root_layout.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_layout.add_theme_constant_override("separation", 10)
	shell_margin.add_child(root_layout)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 8)
	root_layout.add_child(top_bar)
	back_button = Button.new()
	back_button.custom_minimum_size = Vector2(46, 46)
	back_button.tooltip_text = "Ana ekrana dön"
	_style_button(back_button, PAPER)
	_center_child(back_button, UiIcon.new("back", INK, 22))
	back_button.pressed.connect(_set_active_view.bind("home"))
	top_bar.add_child(back_button)
	var title_pill := PanelContainer.new()
	title_pill.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_pill.add_theme_stylebox_override("panel", _panel_style(TITLE_BG, 23, TITLE_BG.darkened(0.25), 2, 16, 8))
	top_bar.add_child(title_pill)
	title_label = Label.new()
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	title_label.clip_text = true
	title_label.add_theme_font_override("font", title_font)
	title_label.add_theme_font_size_override("font_size", 19)
	title_label.add_theme_color_override("font_color", PAPER)
	title_pill.add_child(title_label)
	hearts_label = _stat_pill(top_bar, "heart", RED)
	coins_label = _stat_pill(top_bar, "coin", GOLD)

	journey_row = HBoxContainer.new()
	journey_row.add_theme_constant_override("separation", 4)
	root_layout.add_child(journey_row)

	nav_row = HBoxContainer.new()
	nav_row.add_theme_constant_override("separation", 6)
	root_layout.add_child(nav_row)
	for view_id in NAV_ORDER:
		var nav_button := Button.new()
		nav_button.text = NAV_LABELS[view_id]
		nav_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav_button.pressed.connect(_set_active_view.bind(view_id))
		nav_row.add_child(nav_button)
		nav_buttons[view_id] = nav_button

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	root_layout.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	feedback_panel = PanelContainer.new()
	feedback_panel.custom_minimum_size = Vector2(0, 48)
	root_layout.add_child(feedback_panel)
	var feedback_row := HBoxContainer.new()
	feedback_row.add_theme_constant_override("separation", 10)
	feedback_panel.add_child(feedback_row)
	feedback_icon_holder = CenterContainer.new()
	feedback_icon_holder.custom_minimum_size = Vector2(24, 24)
	feedback_row.add_child(feedback_icon_holder)
	feedback_label = _wrapping_label("", 14, INK)
	feedback_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	feedback_row.add_child(feedback_label)

func _stat_pill(parent: Control, icon_kind: String, icon_color: Color) -> Label:
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", _panel_style(PAPER, 23, TILE_EDGE, 2, 10, 6))
	parent.add_child(pill)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	pill.add_child(row)
	row.add_child(UiIcon.new(icon_kind, icon_color, 17))
	var label := Label.new()
	label.add_theme_font_override("font", bold_font)
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", INK)
	row.add_child(label)
	return label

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
	root_layout.add_theme_constant_override("separation", 7 if layout.compact_height else 10)

# Button handlers must not free their own button mid-signal, so game changes render on the next idle frame.
func _queue_render() -> void:
	if render_queued:
		return
	render_queued = true
	_flush_render.call_deferred()

func _flush_render() -> void:
	render_queued = false
	_render()

func _render() -> void:
	if not _view_unlocked(active_view):
		active_view = "game"
	_sync_hint_state()
	_clear(content)
	coins_label.text = str(game.coins)
	hearts_label.text = "%d/%d" % [game.hearts, EconomyRules.MAX_LIVES]
	back_button.visible = active_view != "home"
	journey_row.visible = active_view == "game"
	feedback_panel.visible = active_view != "home"
	_render_nav()
	_render_feedback()
	if active_view != "game":
		title_label.text = VIEW_TITLES.get(active_view, "Little Laundry")
		match active_view:
			"home":
				_render_home()
			"atlas":
				_render_atlas()
			"closet":
				_render_closet()
			"room":
				_render_room()
		return
	title_label.text = PHASE_TITLES.get(game.phase, "Little Laundry")
	_render_journey()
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

func _clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

func _render_nav() -> void:
	var unlocked_count := 0
	for view_id in NAV_ORDER:
		var button: Button = nav_buttons[view_id]
		button.visible = _view_unlocked(view_id)
		if button.visible:
			unlocked_count += 1
		var active: bool = view_id == active_view
		_style_button(button, TITLE_BG if active else PAPER, PAPER if active else INK, Color.TRANSPARENT, 17)
		button.custom_minimum_size.y = 36
		button.add_theme_font_size_override("font_size", 13)
	nav_row.visible = unlocked_count > 1

func _render_feedback() -> void:
	var tone := feedback_tone if game.feedback == toned_feedback else "info"
	var palette := {
		"good": [SAGE_LIGHT, Color("#a9c08f"), GREEN, "check"],
		"bad": [ERROR_LIGHT, Color("#e2a99e"), RED, "cross"],
		"info": [Color("#fff6dc"), Color("#e1c991"), GOLD, "hint"],
	}
	var colors: Array = palette[tone]
	feedback_panel.add_theme_stylebox_override("panel", _panel_style(colors[0], 16, colors[1], 2, 12, 8))
	_clear(feedback_icon_holder)
	feedback_icon_holder.add_child(UiIcon.new(colors[3], colors[2], 20))
	feedback_label.text = game.feedback

func _render_journey() -> void:
	_clear(journey_row)
	var current := PHASE_ORDER.find(game.phase)
	for index in range(PHASE_ORDER.size()):
		var segment := PanelContainer.new()
		segment.custom_minimum_size = Vector2(0, 8)
		segment.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		segment.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var color := GREEN if index < current else (GOLD if index == current else FUTURE)
		segment.add_theme_stylebox_override("panel", _panel_style(color, 4, Color.TRANSPARENT, 0, 0, 0))
		journey_row.add_child(segment)
	var quality := Label.new()
	quality.text = "  Kalite %d" % game.order_quality
	quality.add_theme_font_override("font", bold_font)
	quality.add_theme_font_size_override("font_size", 12)
	var quality_color := GREEN
	if game.order_quality < EconomyRules.BAD_DELIVERY_THRESHOLD:
		quality_color = RED
	elif game.order_quality < 80:
		quality_color = WOOD
	quality.add_theme_color_override("font_color", quality_color)
	journey_row.add_child(quality)

func _set_active_view(view_id: String) -> void:
	if view_transitioning or not _view_unlocked(view_id):
		return
	if view_id == active_view:
		_queue_render()
		return
	view_transitioning = true
	var fade_out := create_tween()
	fade_out.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	fade_out.tween_property(content, "modulate:a", 0.0, 0.12)
	fade_out.tween_callback(_finish_view_swap.bind(view_id))

func _finish_view_swap(view_id: String) -> void:
	active_view = view_id
	match view_id:
		"home":
			game.feedback = "Çamaşırhane hazır. Aktif siparişine istediğin zaman dönebilirsin."
		"room":
			game.feedback = "İstasyon kapasitesi aynı anda yapabileceğin işleri artırır."
		"atlas":
			game.feedback = "Keşfedilen formüller ve nedenleri burada kalır."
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
	feedback_tone = "good" if success else "bad"
	toned_feedback = game.feedback
	if not success and active_view == "game":
		_sync_hint_state()
		hint_misses += 1
	feedback_fx.play(success, intensity, feedback_panel, self)
	_queue_render()

func _on_runtime_tick() -> void:
	var state_changed: bool = game.refresh_time()
	if not state_changed and (game.phase == GameState.PHASE_WASH or active_view == "room" or active_view == "home"):
		_queue_render()

func _on_monetization_unavailable(message: String) -> void:
	game.feedback = message
	_queue_render()

# --- Home / resume ----------------------------------------------------------

func _render_home() -> void:
	var stain: Dictionary = game.current_stain()
	var hero := PanelContainer.new()
	hero.add_theme_stylebox_override("panel", _panel_style(Color("#f3dfbd"), 26, WOOD, 2, 18, 16))
	content.add_child(hero)
	var hero_stack := VBoxContainer.new()
	hero_stack.add_theme_constant_override("separation", 7)
	hero.add_child(hero_stack)
	var stage_name := _small_label(ProgressionRules.stage_name(game.completed_orders).to_upper(), 12, GREEN, true)
	stage_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hero_stack.add_child(stage_name)
	var greeting := _small_label(_home_headline(), 25, TITLE_BG, true)
	greeting.add_theme_font_override("font", title_font)
	greeting.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	hero_stack.add_child(greeting)
	var subtitle := _wrapping_label(_home_subtitle(stain), 14, INK)
	hero_stack.add_child(subtitle)
	var hero_art := _texture_rect(_home_art_texture(), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	hero_art.custom_minimum_size = Vector2(0, 150 if get_viewport_rect().size.y < 760.0 else 190)
	hero_stack.add_child(hero_art)

	var order_card := PanelContainer.new()
	order_card.add_theme_stylebox_override("panel", _panel_style(PAPER, 20, TILE_EDGE, 2, 16, 14))
	content.add_child(order_card)
	var order_stack := VBoxContainer.new()
	order_stack.add_theme_constant_override("separation", 8)
	order_card.add_child(order_stack)
	var order_header := HBoxContainer.new()
	order_header.add_theme_constant_override("separation", 8)
	order_stack.add_child(order_header)
	var order_number: int = game.completed_orders if game.phase == GameState.PHASE_DELIVERY and game.last_delivery_accepted else game.completed_orders + 1
	var order_title := _small_label("SİPARİŞ %02d" % maxi(1, order_number), 13, WOOD, true)
	order_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	order_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	order_header.add_child(order_title)
	order_header.add_child(_pill(PHASE_TITLES.get(game.phase, "Sipariş"), HONEY_LIGHT, Color("#8a5a1c"), 12))
	var status := _wrapping_label(_home_order_status(), 14, INK)
	order_stack.add_child(status)
	var progress_row := HBoxContainer.new()
	progress_row.add_theme_constant_override("separation", 8)
	order_stack.add_child(progress_row)
	progress_row.add_child(_progress_bar(_home_order_progress(), GREEN))
	progress_row.add_child(_small_label("Kalite %d" % game.order_quality, 12, _quality_color(), true))
	var timing := _home_timing_text()
	if not timing.is_empty():
		var timer_row := HBoxContainer.new()
		timer_row.add_theme_constant_override("separation", 7)
		order_stack.add_child(timer_row)
		timer_row.add_child(UiIcon.new("timer", GOLD, 19))
		var timer_label := _small_label(timing, 13, MUTED, true)
		timer_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		timer_row.add_child(timer_label)

	var continue_button := _button(_home_continue_label(), APPLY_GREEN, PAPER)
	continue_button.custom_minimum_size.y = 58
	continue_button.add_theme_font_size_override("font_size", 16)
	continue_button.pressed.connect(_set_active_view.bind("game"))
	content.add_child(continue_button)

	_render_home_rooms()
	_render_home_goal()

func _home_headline() -> String:
	if game.phase == GameState.PHASE_DELIVERY:
		return "Sipariş teslimata hazır"
	if _order_is_untouched():
		return "Sakin bir bakım günü"
	if game.phase == GameState.PHASE_WASH:
		return "Makineler çalışıyor"
	return "Kaldığın yer hazır"

func _home_subtitle(stain: Dictionary) -> String:
	if _order_is_untouched():
		return "%s lekeli %s ile başlayacaksın. İlk adım kısa bir açıklamayla açılır." % [stain.name, stain.garment]
	if game.phase == GameState.PHASE_DELIVERY:
		return "Kalite fişini incele, kazancını gör ve sonraki müşteriye hazırlan."
	return "%s siparişinde %s adımından devam edebilirsin." % [stain.name, PHASE_TITLES.get(game.phase, "bakım")]

func _home_order_status() -> String:
	var garment_total: int = game.active_garments().size()
	match game.phase:
		GameState.PHASE_FORMULA:
			return "Leke bakımı · %d%% temizlendi · %d parçalık sepet" % [game.stain_progress, garment_total]
		GameState.PHASE_PREPARE:
			return "Leke çıktı · Giysiyi yıkamaya hazırlama sırası"
		GameState.PHASE_SORT:
			return "Renklerine ayırma · %d / %d parça yerleştirildi" % [game.garment_index, garment_total]
		GameState.PHASE_WASH:
			return "Yıkama · %d / %d yük başlatıldı" % [game.wash_index, game.active_wash_order().size()]
		GameState.PHASE_DRY:
			return "Kurutma · %d / %d parça tamamlandı" % [game.dry_index, garment_total]
		GameState.PHASE_FOLD:
			return "Katlama · %d / %d parça tamamlandı" % [game.fold_index, garment_total]
		GameState.PHASE_DELIVERY:
			return "Kabul edildi · %d altın kazanç" % game.last_payment if game.last_delivery_accepted else "Kalite kontrolünden dönmüş sepet · Tekrar hazırlanmalı"
	return "Aktif sipariş"

func _home_order_progress() -> float:
	var phase_index := maxi(0, PHASE_ORDER.find(game.phase))
	var phase_fraction := 0.0
	match game.phase:
		GameState.PHASE_FORMULA:
			phase_fraction = game.stain_progress / 100.0
		GameState.PHASE_SORT:
			phase_fraction = float(game.garment_index) / maxf(1.0, game.active_garments().size())
		GameState.PHASE_WASH:
			phase_fraction = float(game.wash_index) / maxf(1.0, game.active_wash_order().size())
		GameState.PHASE_DRY:
			phase_fraction = float(game.dry_index) / maxf(1.0, game.active_garments().size())
		GameState.PHASE_FOLD:
			phase_fraction = float(game.fold_index) / maxf(1.0, game.active_garments().size())
		GameState.PHASE_DELIVERY:
			phase_fraction = 1.0
	return clampf((phase_index + phase_fraction) / float(PHASE_ORDER.size()), 0.0, 1.0) * 100.0

func _home_timing_text() -> String:
	var now := int(Time.get_unix_time_from_system())
	if game.phase == GameState.PHASE_WASH:
		var soonest := -1
		for job in game.wash_queue.jobs_for_order(game.completed_orders):
			if job.status == "running":
				var remaining: int = game.wash_queue.remaining_seconds(job, now)
				soonest = remaining if soonest < 0 else mini(soonest, remaining)
		if soonest >= 0:
			return "Sıradaki yük %s sonra hazır" % _format_duration(soonest)
		return "Başlatılan yükler hazır; sıradaki adıma geçebilirsin"
	if game.hearts < EconomyRules.MAX_LIVES:
		return "Sonraki ücretsiz can: %s" % _format_duration(game.seconds_until_next_life(now))
	return ""

func _home_art_texture() -> Texture2D:
	match game.phase:
		GameState.PHASE_WASH:
			return WASHER_TEXTURE
		GameState.PHASE_DELIVERY:
			return DELIVERY_BASKET_TEXTURE
		GameState.PHASE_SORT:
			var sorting: Dictionary = game.current_garment()
			if not sorting.is_empty():
				return _garment_texture(sorting.name)
		GameState.PHASE_DRY:
			var drying: Dictionary = game.current_drying_garment()
			if not drying.is_empty():
				return _garment_texture(drying.name)
		GameState.PHASE_FOLD:
			var folding: Dictionary = game.current_folding_garment()
			if not folding.is_empty():
				return _garment_texture(folding.name)
	return _stain_garment_texture(game.current_stain())

func _home_continue_label() -> String:
	if _order_is_untouched():
		return "İLK SİPARİŞE BAŞLA  ›"
	if game.phase == GameState.PHASE_DELIVERY:
		return "TESLİM FİŞİNİ AÇ  ›"
	return "SİPARİŞE DEVAM ET  ›"

func _order_is_untouched() -> bool:
	return game.completed_orders == 0 and game.phase == GameState.PHASE_FORMULA and game.stain_progress == 0 and game.stain_step == GameState.STAIN_PRODUCT_ONE

func _render_home_rooms() -> void:
	var unlocked: Array[String] = []
	for view_id in ["atlas", "closet", "room"]:
		if _view_unlocked(view_id):
			unlocked.append(view_id)
	if unlocked.is_empty():
		return
	var title := _small_label("ÇAMAŞIRHANE ODALARI", 13, GREEN, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	content.add_child(title)
	var grid := GridContainer.new()
	grid.columns = 1 if get_viewport_rect().size.x < 390.0 else 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	var room_copy := {
		"atlas": ["Leke Atlası", "%d formül kayıtlı" % game.discovered_stains.size(), "hint", SAGE_LIGHT],
		"closet": ["Temizlik Dolabı", "Ürün stoklarını tamamla", "star", HONEY_LIGHT],
		"room": ["Çamaşır Odası", "Makineleri ve alanları geliştir", "timer", Color("#dbe8f0")],
	}
	for view_id in unlocked:
		var info: Array = room_copy[view_id]
		var card := _choice_card(info[0], info[1], info[3], false, UiIcon.new(info[2], TITLE_BG, 24))
		card.custom_minimum_size.y = 82
		card.pressed.connect(_set_active_view.bind(view_id))
		grid.add_child(card)

func _render_home_goal() -> void:
	var message := ""
	match game.completed_orders:
		0:
			message = "İlk siparişi tamamla: Temizlik Dolabı açılacak."
		1:
			message = "Bir sipariş daha tamamla: Çamaşır Odası ve hızlı işler açılacak."
		2:
			message = "Ustalığa yaklaş: tam ürün kataloğu ve isteğe bağlı teklifler açılacak."
		_:
			message = "Bugünün hedefi: kaliteyi 100'de tutup kusursuz teslimat bonusunu kazan."
	_render_section_explanation("SIRADAKİ HEDEF", message)

func _quality_color() -> Color:
	if game.order_quality < EconomyRules.BAD_DELIVERY_THRESHOLD:
		return RED
	if game.order_quality < 80:
		return WOOD
	return GREEN

# --- Hints -----------------------------------------------------------------

func _sync_hint_state() -> void:
	var key := "%s|%d|%d|%d|%d|%s|%d|%d|%d|%d" % [game.phase, game.stain_step, game.stain_action_count, game.garment_index, game.wash_index, game.selected_wash_group, game.dry_index, game.fold_index, game.fold_step, game.completed_orders]
	if key != hint_key:
		hint_key = key
		hint_misses = 0
	if game.phase != GameState.PHASE_PREPARE:
		prep_done.clear()

func _is_guided() -> bool:
	return game.completed_orders == 0

func _hint_level(revealed: bool) -> int:
	return CareHints.level_for(hint_misses, revealed)

func _more_hint() -> void:
	hint_misses += 1
	_queue_render()

func _coach(parent: Control, text: String, level: int, can_escalate: bool, kicker := "") -> void:
	var bubble := PanelContainer.new()
	bubble.add_theme_stylebox_override("panel", _panel_style(PAPER, 18, Color("#e6d2ab"), 2, 14, 10))
	parent.add_child(bubble)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	bubble.add_child(row)
	var icon := UiIcon.new("hint", GOLD, 22)
	icon.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(icon)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 2)
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(stack)
	var heading := Label.new()
	var headings := ["İPUCU", "İPUCU · DAHA YAKIN", "DOĞRU YÖNTEM"]
	heading.text = kicker if not kicker.is_empty() else headings[clampi(level, 0, headings.size() - 1)]
	heading.add_theme_font_override("font", bold_font)
	heading.add_theme_font_size_override("font_size", 12)
	heading.add_theme_color_override("font_color", GREEN)
	stack.add_child(heading)
	stack.add_child(_wrapping_label(text, 14, INK))
	if can_escalate and level < CareHints.LEVEL_REVEAL:
		var more := Button.new()
		more.text = "Bir ipucu daha  ›"
		more.alignment = HORIZONTAL_ALIGNMENT_LEFT
		more.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		more.add_theme_font_override("font", bold_font)
		more.add_theme_font_size_override("font_size", 13)
		for state in ["font_color", "font_hover_color", "font_pressed_color"]:
			more.add_theme_color_override(state, WOOD)
		for state in ["normal", "hover", "pressed", "focus"]:
			more.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		more.pressed.connect(_more_hint)
		stack.add_child(more)

# --- Order steps -------------------------------------------------------------

func _render_formula() -> void:
	var stain: Dictionary = game.current_stain()
	var known: bool = game.discovered_stains.has(stain.id)
	var revealed: bool = _is_guided() or known
	var labels: Array = []
	for step in range(4):
		labels.append(_formula_answer_name(stain, step) if revealed or step < game.stain_step else ("Ürün ?" if step % 2 == 0 else "Hareket ?"))
	_stepper(labels, game.stain_step)

	var stain_opacity := clampf(1.0 - game.stain_progress / 100.0, 0.0, 1.0)
	var picking_product: bool = game.stain_step == GameState.STAIN_PRODUCT_ONE or game.stain_step == GameState.STAIN_PRODUCT_TWO
	var many_products: bool = ProgressionRules.product_choice_count(game.completed_orders) > _grid_columns()
	var art_height := _art_height() * (0.72 if picking_product and many_products else 1.0)
	var art := _art_layer(_stain_garment_texture(stain), art_height, _stain_overlay_texture(stain.id), stain_opacity, _care_effect_texture(stain))
	var stage := _stage([["%s lekesi" % stain.name, Color("#8b593d"), PAPER], [stain.garment, PAPER, INK]], art)
	var level := _hint_level(revealed)
	if game.stain_step != GameState.STAIN_COMPLETE:
		var kicker := "REHBER" if _is_guided() else ("ATLAS FORMÜLÜ" if known else "")
		_coach(stage, CareHints.formula_hint(stain, game.stain_step, level, _formula_answer_name(stain, game.stain_step)), level, not revealed, kicker)
	_progress_row(game.stain_progress)

	var show_answer := level >= CareHints.LEVEL_REVEAL
	match game.stain_step:
		GameState.STAIN_PRODUCT_ONE:
			_product_tray(stain.product_one, show_answer)
		GameState.STAIN_PRODUCT_TWO:
			_product_tray(stain.product_two, show_answer)
		GameState.STAIN_ACTION_ONE:
			_action_choices(stain.action_one, 1, show_answer)
		GameState.STAIN_ACTION_TWO:
			_action_choices(stain.action_two, stain.action_repeats, show_answer)
		GameState.STAIN_COMPLETE:
			_render_formula_complete(stain)

func _formula_answer_name(stain: Dictionary, step: int) -> String:
	match step:
		0:
			return GameState.PRODUCTS[stain.product_one].name
		1:
			return CareHints.ACTION_NAMES[stain.action_one]
		2:
			return GameState.PRODUCTS[stain.product_two].name
		3:
			return CareHints.ACTION_NAMES[stain.action_two]
	return ""

func _product_tray(needed_product: String, show_answer: bool) -> void:
	var tray := PanelContainer.new()
	tray.add_theme_stylebox_override("panel", _panel_style(TRAY_WOOD, 22, Color("#8a5a3b"), 2, 10, 10))
	content.add_child(tray)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 10)
	tray.add_child(stack)
	var grid := GridContainer.new()
	grid.columns = _grid_columns()
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	stack.add_child(grid)
	for product_id in _visible_product_ids(needed_product):
		grid.add_child(_product_tile(product_id, game.selected_product == product_id, show_answer and product_id == needed_product))
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	stack.add_child(footer)
	var note_text := "Bir ürüne dokun; ne işe yaradığını burada gör."
	if not game.selected_product.is_empty():
		note_text = "%s: %s" % [GameState.PRODUCTS[game.selected_product].name, CareHints.PRODUCT_NOTES.get(game.selected_product, "")]
	var note := _wrapping_label(note_text, 13, PAPER)
	note.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	footer.add_child(note)
	var apply := Button.new()
	apply.text = "UYGULA"
	_style_button(apply, APPLY_GREEN, Color.WHITE)
	apply.custom_minimum_size = Vector2(112, 52)
	apply.add_theme_font_size_override("font_size", 16)
	apply.disabled = game.selected_product.is_empty()
	apply.pressed.connect(game.apply_formula)
	footer.add_child(apply)
	_render_restock_support(needed_product)

func _product_tile(product_id: String, selected: bool, recommended: bool) -> Button:
	var product: Dictionary = GameState.PRODUCTS[product_id]
	var stock: int = game.stock[product_id]
	var tile := Button.new()
	tile.custom_minimum_size = Vector2(0, 102)
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tile.tooltip_text = CareHints.PRODUCT_NOTES.get(product_id, "")
	var border := TILE_EDGE
	var border_width := 1
	if selected:
		border = GOLD
		border_width = 4
	elif recommended:
		border = APPLY_GREEN
		border_width = 4
	var background := Color("#fff8e6") if selected else TILE
	tile.add_theme_stylebox_override("normal", _panel_style(background, 14, border, border_width, 4, 4))
	tile.add_theme_stylebox_override("hover", _panel_style(background.lightened(0.3), 14, border.darkened(0.08), maxi(border_width, 2), 4, 4))
	tile.add_theme_stylebox_override("pressed", _panel_style(background.darkened(0.05), 14, GOLD, 4, 4, 4))
	tile.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	var body := VBoxContainer.new()
	body.alignment = BoxContainer.ALIGNMENT_CENTER
	body.add_theme_constant_override("separation", 1)
	body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	body.offset_left = 5
	body.offset_right = -5
	body.offset_top = 6
	body.offset_bottom = -5
	tile.add_child(body)
	var icon := TextureRect.new()
	icon.texture = _product_icon(product_id)
	icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.custom_minimum_size = Vector2(0, 52)
	icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
	if stock <= 0:
		icon.modulate = Color(1, 1, 1, 0.4)
	body.add_child(icon)
	var name_label := _small_label(product.name, 12, INK, true)
	name_label.clip_text = true
	name_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	body.add_child(name_label)
	var dose_color := GREEN
	if stock <= 0:
		dose_color = RED
	elif stock == 1:
		dose_color = Color("#c77d2e")
	body.add_child(_small_label("BİTTİ" if stock <= 0 else "%d doz" % stock, 11, dose_color, false))
	_ignore_mouse(body)
	tile.pressed.connect(game.toggle_product.bind(product_id))
	return tile

func _render_restock_support(needed_product: String) -> void:
	var needed: Dictionary = GameState.PRODUCTS[needed_product]
	if game.stock[needed_product] > 0:
		return
	if not game.support_reward_claimed:
		var product_placement := "product_refill:" + needed_product
		var rewarded_product := _button("REKLAM İZLE  ·  +1 DOZ %s" % needed.name, Color("#9dbed8"))
		rewarded_product.disabled = not monetization.rewarded_ads_available or not game.can_claim_rewarded_ad(product_placement)
		rewarded_product.pressed.connect(monetization.request_rewarded_ad.bind(product_placement))
		content.add_child(rewarded_product)
		if not monetization.rewarded_ads_available:
			content.add_child(_wrapping_label("Ödüllü reklam sağlayıcısı bağlandığında bu destek kullanılabilir.", 13, MUTED))
	else:
		content.add_child(_wrapping_label("Bu siparişteki tek ürün/can reklam desteği kullanıldı.", 13, MUTED))
	if not monetization.rewarded_ads_available and game.coins < int(needed.price) and not game.emergency_refill_used:
		var emergency := _button("ÇEVRİMDIŞI ACİL YARDIM  ·  +1 DOZ", HONEY_LIGHT)
		emergency.pressed.connect(game.claim_emergency_dose.bind(needed_product))
		content.add_child(emergency)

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

func _action_choices(expected: String, repeats: int, show_answer: bool) -> void:
	if repeats > 1:
		_repeat_meter(game.stain_action_count, repeats)
	var options: Array[String] = [expected]
	for candidate in ["dab", "rub", "soak", "brush", "paste", "rinse", "sprinkle", "hot_water", "soften", "squeeze", "sun"]:
		if candidate != expected and options.size() < 3:
			options.append(candidate)
	var offset := absi(hash(expected)) % options.size()
	for _rotation in range(offset):
		options.push_back(options.pop_front())
	for action_id in options:
		var card := _choice_card(GameState.STAIN_ACTIONS[action_id], CareHints.ACTION_NOTES.get(action_id, ""), CARD, show_answer and action_id == expected)
		card.pressed.connect(game.perform_stain_action.bind(action_id))
		content.add_child(card)

func _repeat_meter(done: int, total: int) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	content.add_child(row)
	row.add_child(_small_label("Aynı hareketi tekrarla", 13, INK, true))
	for index in range(total):
		row.add_child(UiIcon.new("dot" if index < done else "ring", GREEN if index < done else MUTED, 14))

func _render_formula_complete(stain: Dictionary) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _panel_style(PAPER, 20, Color("#a9c08f"), 2, 16, 14))
	content.add_child(card)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	card.add_child(stack)
	var title := _small_label("%s lekesi çıktı!" % stain.name, 20, GREEN, true)
	title.add_theme_font_override("font", title_font)
	stack.add_child(title)
	stack.add_child(_formula_flow(stain))
	stack.add_child(_small_label("Neden işe yaradı?", 13, INK, true))
	stack.add_child(_wrapping_label(CareHints.stain_principle(stain.id), 14, INK))
	var next := _button("HAZIRLIĞA GEÇ  ›", WOOD, PAPER)
	next.pressed.connect(game.continue_from_formula)
	content.add_child(next)

func _render_prepare() -> void:
	var stain: Dictionary = game.current_stain()
	var steps: Array[String] = CareHints.prep_steps_for(stain.garment)
	var titles: Array = []
	for step_id in steps:
		titles.append(CareHints.PREP_STEPS[step_id].title)
	var current := mini(prep_done.size(), steps.size() - 1)
	_stepper(titles, current)
	var art := _art_layer(_clean_stain_garment_texture(stain.garment), _art_height())
	var stage := _stage([[stain.garment, PAPER, INK], ["Leke çıktı", SAGE_LIGHT, GREEN]], art)
	_coach(stage, "Hazırlık, yıkamada oluşacak hasarı baştan önler: önce cepler ve kapamalar, en son ters çevirme.", 0, false, "HAZIRLIK")
	for index in range(steps.size()):
		var step_id: String = steps[index]
		var info: Dictionary = CareHints.PREP_STEPS[step_id]
		var done := index < current
		var icon: Control = UiIcon.new("check", GREEN, 22) if done else null
		var card := _choice_card(info.title, info.why, SAGE_LIGHT if done else CARD, index == current and _is_guided(), icon)
		card.disabled = index != current
		if done:
			card.add_theme_stylebox_override("disabled", _panel_style(SAGE_LIGHT, 14, Color("#a9c08f"), 2))
		card.pressed.connect(_complete_prep_step.bind(step_id))
		content.add_child(card)

func _complete_prep_step(step_id: String) -> void:
	if step_id == "flip":
		feedback_fx.play(true, "complete", feedback_panel, self)
		game.flip_garment()
		return
	if not prep_done.has(step_id):
		prep_done.append(step_id)
	game.feedback = "%s: tamam." % CareHints.PREP_STEPS[step_id].title
	feedback_tone = "good"
	toned_feedback = game.feedback
	feedback_fx.play(true, "light", feedback_panel, self)
	_queue_render()

func _render_sort() -> void:
	var garment: Dictionary = game.current_garment()
	if garment.is_empty():
		return
	var level := _hint_level(_is_guided())
	var show_answer := level >= CareHints.LEVEL_REVEAL
	var baskets := HBoxContainer.new()
	baskets.add_theme_constant_override("separation", 8)
	content.add_child(baskets)
	for group in GameState.WASH_ORDER:
		var basket = BasketTarget.new()
		basket.group_id = group
		basket.text = "%s · %d" % [GROUP_NAMES[group], game.sorted[group].size()]
		basket.icon = _basket_icon(group)
		basket.expand_icon = true
		basket.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		basket.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		basket.custom_minimum_size = Vector2(0, 116)
		basket.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(basket, PAPER, INK, APPLY_GREEN if show_answer and group == garment.group else Color.TRANSPARENT)
		basket.add_theme_font_size_override("font_size", 13)
		basket.garment_dropped.connect(game.sort_current)
		basket.pressed.connect(game.sort_current.bind(group))
		baskets.add_child(basket)

	var badges: Array = [[garment.name, PAPER, INK]]
	badges.append(["Hassas · file torba", HONEY_LIGHT, Color("#8a5a1c")] if garment.delicate else ["Günlük", SAGE_LIGHT, GREEN])
	var texture := _garment_texture(garment.name)
	var drag: Button = DragSource.new()
	drag.payload = {"kind": "garment", "index": game.garment_index}
	drag.preview_texture = texture
	drag.custom_minimum_size = Vector2(0, _art_height() * 0.9)
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		drag.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var art := _texture_rect(texture, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	drag.add_child(art)
	var stage := _stage(badges, drag)
	var caption := _small_label("Parçayı sepete sürükle ya da sepete dokun", 12, INK, false)
	stage.add_child(caption)
	var answer := "%s sepetine koy" % GROUP_NAMES[garment.group]
	_coach(stage, CareHints.garment_hint(garment.name, "sort", level, answer), level, not _is_guided(), "REHBER" if _is_guided() else "")
	_garment_strip(game.garment_index)

func _render_wash() -> void:
	var now := int(Time.get_unix_time_from_system())
	var available_machines: int = game.wash_queue.available_slots(now)
	var order_jobs: Array[Dictionary] = game.wash_queue.jobs_for_order(game.completed_orders)
	_wash_timer(order_jobs, now)
	var washer := _texture_rect(WASHER_TEXTURE, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	washer.custom_minimum_size = Vector2(0, _art_height() * 0.8)
	content.add_child(washer)

	var loads := HBoxContainer.new()
	loads.add_theme_constant_override("separation", 4)
	content.add_child(loads)
	var wash_order: Array[String] = game.active_wash_order()
	for index in range(wash_order.size()):
		var group: String = wash_order[index]
		if index > 0:
			loads.add_child(UiIcon.new("right", MUTED, 14))
		var status := "Bekliyor"
		var background := PAPER
		for job in order_jobs:
			if job.group == group:
				status = "Hazır" if job.status == "ready" else _format_duration(game.wash_queue.remaining_seconds(job, now))
				background = SAGE_LIGHT
		if game.selected_wash_group == group:
			status = "Seçildi"
			background = HONEY_LIGHT
		var load_button := Button.new()
		load_button.text = "%s\n%s" % [GROUP_NAMES[group], status]
		load_button.icon = _basket_icon(group)
		load_button.expand_icon = true
		load_button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		load_button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		load_button.custom_minimum_size = Vector2(0, 112)
		load_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(load_button, background)
		load_button.add_theme_font_size_override("font_size", 12)
		load_button.disabled = index < game.wash_index or not game.selected_wash_group.is_empty() or available_machines <= 0
		if index < game.wash_index:
			load_button.add_theme_stylebox_override("disabled", _panel_style(SAGE_LIGHT, 14, Color("#a9c08f"), 2))
		elif game.selected_wash_group == group:
			load_button.add_theme_stylebox_override("disabled", _panel_style(HONEY_LIGHT, 14, GOLD, 3))
			load_button.add_theme_color_override("font_disabled_color", INK)
		load_button.pressed.connect(game.select_wash_group.bind(group))
		loads.add_child(load_button)

	var level := _hint_level(_is_guided())
	var show_answer := level >= CareHints.LEVEL_REVEAL
	var hint_holder := VBoxContainer.new()
	content.add_child(hint_holder)
	if game.wash_index < wash_order.size():
		var next_group: String = wash_order[game.wash_index]
		if not game.selected_wash_group.is_empty():
			var program: String = GameState.WASH_PROGRAMS[game.selected_wash_group]
			var program_name := "HASSAS" if program == "delicate" else "NORMAL"
			_coach(hint_holder, CareHints.wash_hint(game.selected_wash_group, true, level, "%s programını seç" % program_name), level, not _is_guided(), "REHBER" if _is_guided() else "")
			for program_id in ["normal", "delicate"]:
				var card := _choice_card("NORMAL" if program_id == "normal" else "HASSAS", CareHints.PROGRAM_NOTES[program_id], Color("#dbe8f0") if program_id == "normal" else Color("#f3dcd8"), show_answer and program_id == program)
				card.pressed.connect(game.run_wash_program.bind(program_id))
				content.add_child(card)
		elif available_machines <= 0:
			_coach(hint_holder, "Tüm makineler çalışıyor. Bir yük bitince sıradakini başlat; Çamaşır Odası'ndan makine ekleyebilirsin.", 0, false, "BEKLEME")
		else:
			_coach(hint_holder, CareHints.wash_hint(next_group, false, level, "Sıradaki yük: %s" % GROUP_NAMES[next_group]), level, not _is_guided(), "REHBER" if _is_guided() else "")
	else:
		var waiting := "Tüm yükler makinede. Yıkama bitince kurutmaya geçilir."
		if ProgressionRules.feature_unlocked("side_care", game.completed_orders):
			waiting += " Beklerken aşağıdan hızlı leke işi alabilirsin."
		_coach(hint_holder, waiting, 0, false, "BEKLEME")
	if ProgressionRules.feature_unlocked("side_care", game.completed_orders):
		_render_side_care(now)
	if ProgressionRules.feature_unlocked("room", game.completed_orders) and (available_machines <= 0 or game.wash_index == wash_order.size()):
		var room := _button("ÇAMAŞIR ODASINI AÇ", WOOD, PAPER)
		room.pressed.connect(_set_active_view.bind("room"))
		content.add_child(room)

func _wash_timer(order_jobs: Array[Dictionary], now: int) -> void:
	if order_jobs.is_empty():
		return
	var soonest := -1
	for job in order_jobs:
		if job.status == "running":
			var remaining: int = game.wash_queue.remaining_seconds(job, now)
			soonest = remaining if soonest < 0 else mini(soonest, remaining)
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", _panel_style(PAPER, 20, TILE_EDGE, 2, 14, 8))
	content.add_child(pill)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	pill.add_child(row)
	row.add_child(UiIcon.new("timer", INK, 20))
	var time_label := _small_label("Yük hazır" if soonest < 0 else _format_duration(soonest), 16, INK, true)
	row.add_child(time_label)
	var bar := _progress_bar(100.0 if soonest < 0 else 100.0 * (1.0 - float(soonest) / EconomyRules.WASH_DURATION_SECONDS), APPLY_GREEN)
	row.add_child(bar)

func _render_side_care(now: int) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(Color("#fff5df"), 16, Color("#dfbf83"), 2))
	content.add_child(panel)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	panel.add_child(stack)
	stack.add_child(_small_label("BEKLERKEN HIZLI BAKIM  ·  %d / %d" % [game.side_tasks_completed, game.side_care_limit()], 15, INK, true))
	var stain: Dictionary = game.current_side_stain()
	if stain.is_empty():
		stack.add_child(_wrapping_label("Makine çalışırken başka bir müşterinin lekeli parçasını temizleyip %d altın kazan." % EconomyRules.SIDE_CARE_REWARD, 13, MUTED))
		var take_job := _button("HIZLI LEKE İŞİ AL", APPLY_GREEN, Color.WHITE)
		take_job.disabled = not game.can_start_side_care(now)
		take_job.pressed.connect(game.start_side_care.bind(now))
		stack.add_child(take_job)
		return
	stack.add_child(_wrapping_label("%s · %s lekesi" % [stain.garment, stain.name], 14, INK))
	stack.add_child(_wrapping_label(CareHints.stain_principle(stain.id), 13, MUTED))
	var choices := GridContainer.new()
	choices.columns = 1 if get_viewport_rect().size.x < 480.0 else 3
	choices.add_theme_constant_override("h_separation", 6)
	choices.add_theme_constant_override("v_separation", 6)
	stack.add_child(choices)
	if game.side_task_step == GameState.STAIN_PRODUCT_ONE or game.side_task_step == GameState.STAIN_PRODUCT_TWO:
		for product_id in game.side_product_options():
			var product: Dictionary = GameState.PRODUCTS[product_id]
			var icon := _texture_rect(_product_icon(product_id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
			icon.custom_minimum_size = Vector2(40, 40)
			var choice := _choice_card("%s · %d doz" % [product.name, game.stock[product_id]], CareHints.PRODUCT_NOTES.get(product_id, ""), TILE, false, icon)
			choice.disabled = game.stock[product_id] <= 0
			choice.pressed.connect(game.apply_side_product.bind(product_id, now))
			choices.add_child(choice)
	else:
		for action_id in game.side_action_options():
			var action := _choice_card(GameState.STAIN_ACTIONS[action_id], CareHints.ACTION_NOTES.get(action_id, ""), Color("#dbe8f0"), false)
			action.pressed.connect(game.perform_side_action.bind(action_id, now))
			choices.add_child(action)
	var cancel := _button("HIZLI İŞİ BIRAK", CARD)
	cancel.pressed.connect(game.cancel_side_care)
	stack.add_child(cancel)

func _render_dry() -> void:
	var garment: Dictionary = game.current_drying_garment()
	if garment.is_empty():
		return
	var level := _hint_level(_is_guided())
	var show_answer := level >= CareHints.LEVEL_REVEAL
	_garment_strip(game.dry_index)
	var badges: Array = [[garment.name, PAPER, INK]]
	if garment.delicate:
		badges.append(["Hassas", HONEY_LIGHT, Color("#8a5a1c")])
	var stage := _stage(badges, _art_layer(_garment_texture(garment.name), _art_height()))
	var answer := "Düz ser" if garment.dry_method == "flat" else "İpe as"
	_coach(stage, CareHints.garment_hint(garment.name, "dry", level, answer), level, not _is_guided(), "REHBER" if _is_guided() else "")
	for method in ["hang", "flat"]:
		var card := _choice_card("İPE AS" if method == "hang" else "DÜZ SER", CareHints.DRY_NOTES[method], Color("#dbe8f0") if method == "hang" else CARD, show_answer and method == garment.dry_method, UiIcon.new(method, Color("#7fa4c1") if method == "hang" else WOOD, 38))
		card.pressed.connect(game.dry_current.bind(method))
		content.add_child(card)

func _render_fold() -> void:
	var garment: Dictionary = game.current_folding_garment()
	if garment.is_empty():
		return
	var sequence: Array = garment.fold
	_garment_strip(game.fold_index)
	var chips := HBoxContainer.new()
	chips.alignment = BoxContainer.ALIGNMENT_CENTER
	chips.add_theme_constant_override("separation", 8)
	content.add_child(chips)
	for index in range(sequence.size()):
		var done: bool = index < game.fold_step
		var now_step: bool = index == game.fold_step
		var chip := PanelContainer.new()
		chip.add_theme_stylebox_override("panel", _panel_style(SAGE_LIGHT if done else (HONEY_LIGHT if now_step else PAPER), 16, GREEN if done else (GOLD if now_step else TILE_EDGE), 2, 12, 6))
		chips.add_child(chip)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		chip.add_child(row)
		row.add_child(_small_label(str(index + 1), 13, INK, true))
		row.add_child(UiIcon.new("check" if done else sequence[index], GREEN if done else INK, 18))

	var pad = FoldSwipePad.new()
	pad.add_theme_stylebox_override("panel", _panel_style(TABLE_WOOD, 24, WOOD, 2, 12, 12))
	pad.swiped.connect(game.fold_current)
	content.add_child(pad)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	pad.add_child(stack)
	stack.add_child(_badge_row([[garment.name, PAPER, INK], ["Kat %d / %d" % [game.fold_step + 1, sequence.size()], SAGE_LIGHT, GREEN]]))
	var art := _art_layer(_garment_texture(garment.name), _art_height())
	var arrow_holder := CenterContainer.new()
	arrow_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	arrow_holder.add_child(UiIcon.new(sequence[game.fold_step], Color(GOLD, 0.92), 76))
	art.add_child(arrow_holder)
	stack.add_child(art)
	stack.add_child(_small_label("Parmağını ok yönünde kaydır", 13, INK, true))
	_ignore_mouse(stack)
	_coach(content, CareHints.fold_tip(garment.name), 0, false, "KATLAMA YÖNTEMİ")

	content.add_child(_small_label("Kaydıramıyorsan dokunarak katla", 12, MUTED, false))
	var directions := HBoxContainer.new()
	directions.add_theme_constant_override("separation", 8)
	content.add_child(directions)
	for direction in ["left", "up", "right"]:
		var button := Button.new()
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.tooltip_text = {"left": "Sola katla", "up": "Yukarı katla", "right": "Sağa katla"}[direction]
		_style_button(button, CARD)
		button.custom_minimum_size.y = 46
		_center_child(button, UiIcon.new(direction, INK, 22))
		button.pressed.connect(game.fold_current.bind(direction))
		directions.add_child(button)

func _render_delivery() -> void:
	var basket := _texture_rect(DELIVERY_BASKET_TEXTURE, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	basket.custom_minimum_size = Vector2(0, _art_height() * 0.8)
	content.add_child(basket)
	var receipt := PanelContainer.new()
	receipt.add_theme_stylebox_override("panel", _panel_style(PAPER, 16, TILE_EDGE, 2, 18, 14))
	content.add_child(receipt)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	receipt.add_child(rows)
	var heading := _small_label("Teslim fişi" if game.last_delivery_accepted else "Kalite kontrolü", 20, INK, true)
	heading.add_theme_font_override("font", title_font)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	rows.add_child(heading)
	rows.add_child(_receipt_row("Sipariş kalitesi", "%d / 100" % game.order_quality, INK))
	if game.last_delivery_accepted:
		rows.add_child(_receipt_row("Temel ödeme", "%d altın" % EconomyRules.BASE_ORDER_PAYMENT, INK))
		var adjustment: int = game.last_payment - EconomyRules.BASE_ORDER_PAYMENT
		rows.add_child(_receipt_row("Kalite düzenlemesi", "%+d altın" % adjustment, GREEN if adjustment >= 0 else RED))
		rows.add_child(HSeparator.new())
		var total := HBoxContainer.new()
		total.add_theme_constant_override("separation", 8)
		rows.add_child(total)
		var total_label := _small_label("Ödenen", 18, INK, true)
		total_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		total_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		total.add_child(total_label)
		total.add_child(UiIcon.new("coin", GOLD, 26))
		var amount := _small_label("+%d" % game.last_payment, 30, GOLD.darkened(0.15), true)
		amount.add_theme_font_override("font", title_font)
		total.add_child(amount)
	else:
		rows.add_child(_receipt_row("Kabul sınırı", "%d / 100" % EconomyRules.BAD_DELIVERY_THRESHOLD, INK))
		rows.add_child(HSeparator.new())
		rows.add_child(_receipt_row("Sepet geri çevrildi", "1 can kullanıldı", RED))

	var stain := _delivered_stain()
	var learned := PanelContainer.new()
	learned.add_theme_stylebox_override("panel", _panel_style(SAGE_LIGHT, 16, Color("#a9c08f"), 2, 16, 12))
	content.add_child(learned)
	var learned_stack := VBoxContainer.new()
	learned_stack.add_theme_constant_override("separation", 6)
	learned.add_child(learned_stack)
	var learned_title := _small_label("Bu siparişte öğrendiğin", 15, GREEN, true)
	learned_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	learned_stack.add_child(learned_title)
	learned_stack.add_child(_formula_flow(stain))
	learned_stack.add_child(_wrapping_label(CareHints.stain_principle(stain.id), 13, INK))
	if game.order_mistakes > 0:
		learned_stack.add_child(_wrapping_label("%d hatalı hamle kaliteyi düşürdü. Emin olmadığında “Bir ipucu daha” iste; ipucu kaliteden bir şey götürmez." % game.order_mistakes, 13, WOOD))

	if game.hearts <= 0:
		content.add_child(_small_label("Yeni sipariş için can yenilenmesi: %s" % _format_duration(game.seconds_until_next_life()), 14, RED, true))
	if game.hearts < EconomyRules.MAX_LIVES and not game.support_reward_claimed:
		var life_support := _button("REKLAM İZLE  ·  +1 CAN", Color("#d9a3a0"))
		life_support.disabled = not monetization.rewarded_ads_available or not game.can_claim_rewarded_ad("life_refill")
		life_support.pressed.connect(monetization.request_rewarded_ad.bind("life_refill"))
		content.add_child(life_support)
		if not monetization.rewarded_ads_available:
			content.add_child(_wrapping_label("Ödüllü reklam sağlayıcısı henüz bağlı değil; ücretsiz can sayacı çalışmaya devam eder.", 13, MUTED))
	var replay := _button("SONRAKİ SEPET  ›" if game.last_delivery_accepted else "SİPARİŞİ TEKRARLA", APPLY_GREEN, Color.WHITE)
	replay.disabled = game.hearts <= 0
	replay.pressed.connect(game.reset)
	content.add_child(replay)

func _delivered_stain() -> Dictionary:
	if game.last_delivery_accepted and game.completed_orders > 0:
		return GameState.STAIN_ATLAS[(game.completed_orders - 1) % GameState.STAIN_ATLAS.size()]
	return game.current_stain()

func _receipt_row(left: String, right: String, right_color: Color) -> HBoxContainer:
	var row := HBoxContainer.new()
	var left_label := _small_label(left, 14, MUTED, false)
	left_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	left_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left_label)
	row.add_child(_small_label(right, 14, right_color, true))
	return row

# --- Other views -------------------------------------------------------------

func _render_atlas() -> void:
	_lead("Her formül iki adım: önce doğru ürün, sonra doğru hareket. Çözdüğün lekelerin formülü ve nedeni burada kalır.")
	var mystery_shown := false
	for stain in GameState.STAIN_ATLAS:
		var unlocked: bool = game.discovered_stains.has(stain.id)
		if not unlocked and (mystery_shown or game.completed_orders >= 3):
			if game.completed_orders < 3:
				continue
		if not unlocked:
			mystery_shown = true
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _panel_style(PAPER if unlocked else Color("#e8e1d4"), 16, TILE_EDGE, 2, 14, 12))
		content.add_child(card)
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", 6)
		card.add_child(stack)
		var header := HBoxContainer.new()
		header.add_theme_constant_override("separation", 8)
		stack.add_child(header)
		var name_label := _small_label(stain.name if unlocked else "Kilitli leke", 17, INK if unlocked else MUTED, true)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header.add_child(name_label)
		if not unlocked:
			stack.add_child(_wrapping_label("Deneyerek keşfet. İpuçları ilk hatadan sonra netleşir.", 13, MUTED))
			continue
		header.add_child(_pill(stain.garment, CARD, INK, 12))
		stack.add_child(_wrapping_label(CareHints.stain_principle(stain.id), 13, INK))
		stack.add_child(_formula_flow(stain))
		stack.add_child(_wrapping_label("Dikkat: %s" % stain.warning, 13, RED))

func _render_closet() -> void:
	_lead("Her formül adımı bir doz harcar. Ne işe yaradığını bildiğin ürünü al; rafta ürün başına en fazla iki paket durur.")
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	for product_id in _unlocked_product_ids():
		var product: Dictionary = GameState.PRODUCTS[product_id]
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _panel_style(PAPER, 16, TILE_EDGE, 2, 10, 10))
		grid.add_child(card)
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", 4)
		card.add_child(stack)
		var icon := _texture_rect(_product_icon(product_id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		icon.custom_minimum_size = Vector2(0, 64)
		stack.add_child(icon)
		stack.add_child(_small_label(product.name, 14, INK, true))
		var max_doses: int = product.doses * 2
		var stock: int = game.stock[product_id]
		stack.add_child(_small_label("BİTTİ" if stock <= 0 else "%d / %d doz" % [stock, max_doses], 12, RED if stock <= 0 else GREEN, false))
		var note := _wrapping_label(CareHints.PRODUCT_NOTES.get(product_id, ""), 12, MUTED)
		note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stack.add_child(note)
		var buy := _button("%d altın · +%d doz" % [product.price, product.doses], GOLD)
		buy.custom_minimum_size.y = 42
		buy.add_theme_font_size_override("font_size", 13)
		buy.disabled = game.coins < product.price or stock + product.doses > max_doses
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
	_lead("Altın biriktir; bekleme süresini değil, aynı anda yapabileceğin işi büyüt.")
	_render_section_explanation("YENİ SİSTEM", "Makine yükseltmesi yükleri aynı anda çalıştırır. Askı ve raflar, yıkama sürerken alabileceğin ek bakım işlerini artırır. Önce ihtiyacın olan kapasiteyi seç.")
	var now := int(Time.get_unix_time_from_system())
	if game.hearts < EconomyRules.MAX_LIVES:
		content.add_child(_small_label("Sonraki ücretsiz can: %s" % _format_duration(game.seconds_until_next_life(now)), 14, RED, true))

	var station_data := {
		"machine": {"title": "Çamaşır makineleri", "detail": "Aynı anda yıkanabilen yük"},
		"drying": {"title": "Askı alanları", "detail": "Her ek askı, beklerken +1 müşteri bakım işi açar"},
		"folding": {"title": "Katlama rafları", "detail": "Her ek raf, beklerken +1 müşteri bakım işi açar"},
	}
	for station_id in ["machine", "drying", "folding"]:
		var station: Dictionary = station_data[station_id]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _panel_style(PAPER, 16, TILE_EDGE, 2))
		content.add_child(card)
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", 6)
		card.add_child(stack)
		var station_title := _small_label("%s  ·  %d / %d" % [station.title, game.station_slots(station_id), EconomyRules.station_limit(station_id)], 16, INK, true)
		station_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		stack.add_child(station_title)
		stack.add_child(_wrapping_label(station.detail, 13, MUTED))
		var cost := EconomyRules.upgrade_cost(station_id, game.station_slots(station_id))
		var upgrade := _button("EN YÜKSEK SEVİYE" if cost < 0 else "%d altın  ·  YÜKSELT" % cost, GOLD)
		upgrade.disabled = cost < 0 or game.coins < cost
		upgrade.pressed.connect(game.upgrade_station.bind(station_id))
		stack.add_child(upgrade)

	var jobs_title := _small_label("Makine durumu", 17, INK, true)
	jobs_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	content.add_child(jobs_title)
	var order_jobs: Array[Dictionary] = game.wash_queue.jobs_for_order(game.completed_orders)
	if order_jobs.is_empty():
		content.add_child(_wrapping_label("Şu anda çalışan yük yok.", 13, MUTED))
	else:
		for job in order_jobs:
			var job_label := Label.new()
			job_label.text = "%s · %s" % [_wash_group_name(job.group), "Hazır" if job.status == "ready" else _format_duration(game.wash_queue.remaining_seconds(job, now))]
			job_label.add_theme_stylebox_override("normal", _panel_style(SAGE_LIGHT, 10, Color("#bac9a7"), 1))
			job_label.add_theme_color_override("font_color", GREEN)
			content.add_child(job_label)
	if not ProgressionRules.feature_unlocked("offers", game.completed_orders):
		content.add_child(_wrapping_label("İsteğe bağlı reklam ve mağaza destekleri, 3 sipariş tamamlandıktan sonra açıklanır.", 13, MUTED))
		return

	content.add_child(_wrapping_label("Her siparişte ürün veya can desteğinden yalnız biri seçilebilir. Ödül yalnız tamamlanmış reklam callback'i sonrası verilir; zorunlu reklam kullanılmaz.", 13, MUTED))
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

	var shop_title := _small_label("İsteğe bağlı mağaza teklifleri", 17, INK, true)
	shop_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	content.add_child(shop_title)
	var offer_names := {
		"gold_250": "250 ALTIN",
		"gold_700": "700 ALTIN",
		"lives_full": "CANLARI DOLDUR",
		"starter_bundle": "BAŞLANGIÇ PAKETİ",
	}
	for product_id in offer_names:
		var store_offer := _button("%s  ·  %s" % [offer_names[product_id], "MAĞAZAYI AÇ" if monetization.store_available else "SAĞLAYICI BEKLENİYOR"], GOLD)
		store_offer.disabled = not monetization.store_available
		store_offer.pressed.connect(monetization.request_purchase.bind(product_id))
		content.add_child(store_offer)

# --- Building blocks ---------------------------------------------------------

func _stage(badges: Array, art: Control) -> VBoxContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _panel_style(TABLE_WOOD, 24, WOOD, 2, 12, 12))
	content.add_child(card)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	card.add_child(stack)
	if not badges.is_empty():
		stack.add_child(_badge_row(badges))
	stack.add_child(art)
	return stack

func _badge_row(badges: Array) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	for badge in badges:
		row.add_child(_pill(badge[0], badge[1], badge[2], 12))
	return row

func _art_layer(texture: Texture2D, height: float, overlay: Texture2D = null, overlay_opacity := 1.0, effect: Texture2D = null) -> Control:
	var layer := Control.new()
	layer.custom_minimum_size = Vector2(0, height)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for layer_texture in [texture, overlay, effect]:
		if layer_texture == null:
			continue
		if layer_texture == overlay and overlay_opacity <= 0.0:
			continue
		var art := _texture_rect(layer_texture, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if layer_texture == overlay:
			art.modulate.a = overlay_opacity
		elif layer_texture == effect:
			art.modulate.a = 0.78
		layer.add_child(art)
	return layer

func _stepper(labels: Array, current: int) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	content.add_child(row)
	for index in range(labels.size()):
		var done := index < current
		var now_step := index == current
		var chip := PanelContainer.new()
		chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var background := SAGE_LIGHT if done else (HONEY_LIGHT if now_step else PAPER)
		var border := Color("#a9c08f") if done else (GOLD if now_step else TILE_EDGE)
		chip.add_theme_stylebox_override("panel", _panel_style(background, 14, border, 2, 8, 6))
		row.add_child(chip)
		var inner := HBoxContainer.new()
		inner.add_theme_constant_override("separation", 5)
		chip.add_child(inner)
		if done:
			inner.add_child(UiIcon.new("check", GREEN, 14))
		else:
			inner.add_child(_small_label(str(index + 1), 13, WOOD if now_step else MUTED, true))
		var label := _small_label(str(labels[index]), 12, INK if done or now_step else MUTED, now_step)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		label.clip_text = true
		label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		inner.add_child(label)

func _progress_row(value: int) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	content.add_child(row)
	row.add_child(_progress_bar(value, Color("#f2c14e")))
	row.add_child(_small_label("%d%%" % value, 13, INK, true))
	row.add_child(UiIcon.new("star", GOLD if value >= 100 else Color("#d9c7a5"), 22))

func _progress_bar(value: float, fill: Color) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.value = value
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 16)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	bar.add_theme_stylebox_override("background", _panel_style(Color("#eadbc3"), 8, Color("#d8c19c"), 1, 0, 0))
	bar.add_theme_stylebox_override("fill", _panel_style(fill, 8, Color.TRANSPARENT, 0, 0, 0))
	return bar

func _formula_flow(stain: Dictionary) -> HFlowContainer:
	var flow := HFlowContainer.new()
	flow.add_theme_constant_override("h_separation", 6)
	flow.add_theme_constant_override("v_separation", 6)
	for step in range(4):
		if step > 0:
			var arrow := CenterContainer.new()
			arrow.custom_minimum_size = Vector2(14, 26)
			arrow.add_child(UiIcon.new("right", MUTED, 12))
			flow.add_child(arrow)
		var is_product := step % 2 == 0
		flow.add_child(_pill(_formula_answer_name(stain, step), SAGE_LIGHT if is_product else HONEY_LIGHT, GREEN if is_product else Color("#8a5a1c"), 12))
	return flow

func _garment_strip(current_index: int) -> void:
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	content.add_child(row)
	var garments: Array[Dictionary] = game.active_garments()
	for index in range(garments.size()):
		var garment: Dictionary = garments[index]
		var done := index < current_index
		var now_step := index == current_index
		var frame := PanelContainer.new()
		frame.custom_minimum_size = Vector2(54, 54)
		frame.tooltip_text = garment.name
		frame.add_theme_stylebox_override("panel", _panel_style(SAGE_LIGHT if done else PAPER, 12, GOLD if now_step else (Color("#a9c08f") if done else TILE_EDGE), 3 if now_step else 1, 3, 3))
		row.add_child(frame)
		var holder := Control.new()
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frame.add_child(holder)
		var art := _texture_rect(_garment_texture(garment.name), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if done:
			art.modulate.a = 0.45
		holder.add_child(art)
		if done:
			var check_holder := CenterContainer.new()
			check_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			check_holder.add_child(UiIcon.new("check", GREEN, 22))
			holder.add_child(check_holder)

func _choice_card(title_text: String, note_text: String, color: Color, recommended: bool, icon: Control = null) -> Button:
	var card := Button.new()
	card.custom_minimum_size = Vector2(0, 76)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(card, color, INK, APPLY_GREEN if recommended else Color.TRANSPARENT)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 14
	row.offset_right = -12
	row.offset_top = 6
	row.offset_bottom = -6
	card.add_child(row)
	if icon != null:
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(icon)
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 1)
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(stack)
	var title := _small_label(title_text, 15, INK, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	stack.add_child(title)
	if not note_text.is_empty():
		var note := _wrapping_label(note_text, 12, MUTED)
		stack.add_child(note)
	if recommended:
		var pill := _pill("ÖNERİLEN", APPLY_GREEN, Color.WHITE, 11)
		pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(pill)
	_ignore_mouse(row)
	return card

func _pill(text: String, background: Color, foreground: Color, font_size := 12) -> PanelContainer:
	var pill := PanelContainer.new()
	pill.add_theme_stylebox_override("panel", _panel_style(background, 13, background.darkened(0.12), 1, 10, 4))
	var label := _small_label(text, font_size, foreground, true)
	pill.add_child(label)
	return pill

func _lead(text: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(PAPER, 16, TILE_EDGE, 2, 14, 10))
	content.add_child(panel)
	panel.add_child(_wrapping_label(text, 14, INK))

func _render_section_explanation(kicker: String, message: String) -> void:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style(SAGE_LIGHT, 14, Color("#b8c8a6"), 2))
	content.add_child(panel)
	var stack := VBoxContainer.new()
	panel.add_child(stack)
	var label := _small_label(kicker, 12, GREEN, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	stack.add_child(label)
	stack.add_child(_wrapping_label(message, 14, INK))

func _small_label(text: String, font_size: int, color: Color, bold: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if bold:
		label.add_theme_font_override("font", bold_font)
	return label

func _wrapping_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _texture_rect(texture: Texture2D, stretch: TextureRect.StretchMode) -> TextureRect:
	var rect := TextureRect.new()
	rect.texture = texture
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = stretch
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return rect

func _center_child(parent: Control, child: Control) -> void:
	var holder := CenterContainer.new()
	holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(child)
	parent.add_child(holder)

func _ignore_mouse(node: Node) -> void:
	if node is Control:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_ignore_mouse(child)

func _product_icon(product_id: String) -> Texture2D:
	return _atlas_icon("product:" + product_id, CLEANING_PRODUCTS_TEXTURE, PRODUCT_ICON_REGIONS.get(product_id, Rect2()))

func _basket_icon(group: String) -> Texture2D:
	return _atlas_icon("basket:" + group, BASKETS_TEXTURE, BASKET_REGIONS.get(group, Rect2()))

func _atlas_icon(key: String, source: Texture2D, region: Rect2) -> Texture2D:
	if region.size == Vector2.ZERO:
		return null
	if not icon_cache.has(key):
		var atlas := AtlasTexture.new()
		atlas.atlas = source
		atlas.region = region
		icon_cache[key] = atlas
	return icon_cache[key]

func _grid_columns() -> int:
	var tray_width: float = root_layout.custom_minimum_size.x - 20.0
	return clampi(floori((tray_width + 8.0) / 86.0), 3, 5)

func _art_height() -> float:
	var height := get_viewport_rect().size.y
	if height < 700.0:
		return 150.0
	if height < 820.0:
		return 185.0
	return 215.0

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
	return _clean_stain_garment_texture(stain.garment)

# The coffee art is a whole stained shirt drawn on the clean shirt's silhouette, so it fades as one layer.
func _stain_overlay_texture(stain_id: String) -> Texture2D:
	match stain_id:
		"coffee":
			return COFFEE_SHIRT_TEXTURE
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

func _format_duration(total_seconds: int) -> String:
	var safe_seconds := maxi(0, total_seconds)
	return "%02d:%02d" % [floori(safe_seconds / 60.0), safe_seconds % 60]

func _wash_group_name(group: String) -> String:
	return GROUP_NAMES.get(group, group)

func _button(label: String, color: Color, text_color := INK) -> Button:
	var button := Button.new()
	button.text = label
	_style_button(button, color, text_color)
	return button

func _style_button(button: Button, color: Color, text_color := INK, border := Color.TRANSPARENT, radius := 14) -> void:
	if button.custom_minimum_size.y < 50.0:
		button.custom_minimum_size.y = 50.0
	button.add_theme_font_override("font", bold_font)
	button.add_theme_font_size_override("font_size", 14)
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(state, text_color)
	button.add_theme_color_override("font_disabled_color", MUTED)
	var border_width := 3 if border.a > 0.0 else 0
	var edge := border if border.a > 0.0 else color.darkened(0.2)
	button.add_theme_stylebox_override("normal", _panel_style(color, radius, edge, border_width))
	button.add_theme_stylebox_override("hover", _panel_style(color.lightened(0.08), radius, edge.darkened(0.08), maxi(border_width, 2)))
	button.add_theme_stylebox_override("pressed", _panel_style(color.darkened(0.08), radius, edge.darkened(0.15), maxi(border_width, 2)))
	button.add_theme_stylebox_override("disabled", _panel_style(Color("#e3dbcd"), radius, Color("#cfc5b5"), 1))
	button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())

func _panel_style(color: Color, radius: int, border_color := Color.TRANSPARENT, border_width := 0, margin_x := 14, margin_y := 12) -> StyleBoxFlat:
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
	style.content_margin_left = margin_x
	style.content_margin_right = margin_x
	style.content_margin_top = margin_y
	style.content_margin_bottom = margin_y
	style.anti_aliasing = true
	return style
