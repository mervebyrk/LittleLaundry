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
const RoomBackdrop = preload("res://scripts/room_backdrop.gd")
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
const INK := Color("#4a3d5c")
const MUTED := Color("#756b80")
const GREEN := Color("#3f7258")
const GOLD := Color("#e5a936")
const WOOD := Color("#b9784d")
const RED := Color("#c85f52")
const TITLE_BG := Color("#5b4a6e")
const APPLY_GREEN := Color("#5f9678")
const SAGE_LIGHT := Color("#dcebe1")
const ERROR_LIGHT := Color("#f7e0da")
const HONEY_LIGHT := Color("#fbe7b8")
const TABLE_WOOD := Color("#dcae7e")
const TRAY_WOOD := Color("#a6714b")
const TILE := Color("#fcf1dc")
const TILE_EDGE := Color("#e3cba6")
const CARD := Color("#f0e8f3")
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
var work_area: BoxContainer
var nav_buttons := {}
var backdrop: Control
var task_dock: PanelContainer
var task_actions: VBoxContainer
var help_button: Button
var help_overlay: Control
var help_text: Label
var current_help := ""
var last_screen_key := ""
var feedback_until := 0
var side_care_open := false
var countdowns: Array[Dictionary] = []
@export var preview_mode := false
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
	if not preview_mode:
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
	backdrop = RoomBackdrop.new()
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	shell_margin = MarginContainer.new()
	shell_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shell_margin)
	root_layout = VBoxContainer.new()
	root_layout.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	root_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_layout.add_theme_constant_override("separation", 10)
	shell_margin.add_child(root_layout)

	var top_bar := HBoxContainer.new()
	top_bar.add_theme_constant_override("separation", 6)
	root_layout.add_child(top_bar)
	back_button = _button("", TITLE_BG, PAPER)
	back_button.custom_minimum_size = Vector2(44, 44)
	back_button.tooltip_text = "Çamaşırhaneye dön"
	_center_child(back_button, UiIcon.new("back", PAPER, 20))
	back_button.pressed.connect(_set_active_view.bind("home"))
	top_bar.add_child(back_button)
	title_label = _small_label("Little Laundry", 18, INK, true)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_label.clip_text = true
	title_label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	top_bar.add_child(title_label)
	hearts_label = _stat_pill(top_bar, "heart", RED)
	coins_label = _stat_pill(top_bar, "coin", GOLD)

	journey_row = HBoxContainer.new()
	journey_row.alignment = BoxContainer.ALIGNMENT_CENTER
	journey_row.add_theme_constant_override("separation", 6)
	root_layout.add_child(journey_row)
	work_area = BoxContainer.new()
	work_area.vertical = true
	work_area.size_flags_vertical = Control.SIZE_EXPAND_FILL
	work_area.add_theme_constant_override("separation", 12)
	root_layout.add_child(work_area)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	work_area.add_child(scroll)
	content = VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	feedback_panel = PanelContainer.new()
	feedback_panel.custom_minimum_size.y = 40
	root_layout.add_child(feedback_panel)
	var feedback_row := HBoxContainer.new()
	feedback_row.add_theme_constant_override("separation", 8)
	feedback_panel.add_child(feedback_row)
	feedback_icon_holder = CenterContainer.new()
	feedback_row.add_child(feedback_icon_holder)
	feedback_label = _wrapping_label("", 13, INK)
	feedback_row.add_child(feedback_label)

	task_dock = PanelContainer.new()
	task_dock.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	task_dock.add_theme_stylebox_override("panel", _panel_style(PAPER, 24, Color("#d5c3d8"), 1, 16, 14))
	work_area.add_child(task_dock)
	task_actions = VBoxContainer.new()
	task_actions.add_theme_constant_override("separation", 10)
	task_dock.add_child(task_actions)

	# Rooms belong on the home screen, never beside a care decision.
	nav_row = HBoxContainer.new()
	nav_row.add_theme_constant_override("separation", 6)
	root_layout.add_child(nav_row)
	for view_id in NAV_ORDER:
		var nav_button := _button(NAV_LABELS[view_id], PAPER)
		nav_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav_button.pressed.connect(_set_active_view.bind(view_id))
		nav_row.add_child(nav_button)
		nav_buttons[view_id] = nav_button
	_build_help_overlay()

func _build_help_overlay() -> void:
	help_overlay = Control.new()
	help_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(help_overlay)
	var shade := ColorRect.new()
	shade.color = Color(0.18, 0.12, 0.23, 0.48)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	help_overlay.add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 24)
	help_overlay.add_child(margin)
	var center := VBoxContainer.new()
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(center)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _panel_style(PAPER, 24, Color("#d5c3d8"), 2, 20, 20))
	center.add_child(card)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 16)
	card.add_child(stack)
	stack.add_child(_small_label("Nasıl oynanır?", 22, TITLE_BG, true))
	help_text = _wrapping_label("", 16, INK)
	stack.add_child(help_text)
	var close := _button("Anladım, devam et", APPLY_GREEN, Color.WHITE)
	close.pressed.connect(func() -> void: help_overlay.hide())
	stack.add_child(close)
	help_overlay.hide()

func _show_help() -> void:
	help_text.text = current_help if not current_help.is_empty() else "Kıyafete bak. Alttaki yönergeyi izle ve gösterilen araca dokun. Her seferinde tek bir bakım adımı yapacaksın."
	help_overlay.show()

func _task(title: String, instruction: String, explanation := "") -> void:
	current_help = explanation if not explanation.is_empty() else instruction
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	task_actions.add_child(row)
	var heading := _wrapping_label(title, 22, INK)
	heading.add_theme_font_override("font", title_font)
	row.add_child(heading)
	help_button = _button("?", CARD)
	help_button.custom_minimum_size = Vector2(44, 44)
	help_button.tooltip_text = "Bu adım nasıl yapılır?"
	help_button.pressed.connect(_show_help)
	row.add_child(help_button)
	if not instruction.is_empty():
		task_actions.add_child(_wrapping_label(instruction, 14, MUTED))

func _primary(label: String, action: Callable) -> Button:
	var button := _button(label, APPLY_GREEN, Color.WHITE)
	button.custom_minimum_size.y = 52
	button.add_theme_font_size_override("font_size", 16)
	button.pressed.connect(action)
	task_actions.add_child(button)
	return button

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
	work_area.vertical = not layout.wide
	task_dock.custom_minimum_size.x = 310 if layout.wide else 0
	task_dock.size_flags_horizontal = Control.SIZE_FILL if layout.wide else Control.SIZE_EXPAND_FILL
	task_dock.size_flags_vertical = Control.SIZE_SHRINK_CENTER if layout.wide else Control.SIZE_FILL
	task_dock.add_theme_stylebox_override("panel", _panel_style(PAPER, 24, Color("#d5c3d8"), 1, 16, 10 if layout.compact_height else 14))
	task_actions.add_theme_constant_override("separation", 6 if layout.compact_height else 10)
	if is_node_ready():
		_queue_render()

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
	_clear(task_actions)
	countdowns.clear()
	current_help = ""
	var screen_key: String = active_view + ":" + game.phase + ":" + str(game.stain_step)
	if screen_key != last_screen_key:
		(content.get_parent() as ScrollContainer).scroll_vertical = 0
		help_overlay.hide()
		last_screen_key = screen_key
	backdrop.room = game.phase if active_view == "game" else active_view
	if game.phase != GameState.PHASE_WASH:
		side_care_open = false
	content.alignment = BoxContainer.ALIGNMENT_CENTER if active_view in ["home", "game"] else BoxContainer.ALIGNMENT_BEGIN
	task_dock.visible = active_view in ["home", "game"]
	coins_label.text = str(game.coins)
	hearts_label.text = "%d/%d" % [game.hearts, EconomyRules.MAX_LIVES]
	back_button.visible = active_view != "home"
	journey_row.visible = active_view == "game"
	feedback_panel.visible = active_view != "home" and Time.get_ticks_msec() < feedback_until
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
		button.visible = view_id not in ["home", "game"] and _view_unlocked(view_id)
		if button.visible:
			unlocked_count += 1
		button.custom_minimum_size.y = 44
	nav_row.visible = active_view == "home" and unlocked_count > 0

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
		journey_row.add_child(UiIcon.new("dot" if index <= current else "ring", TITLE_BG if index == current else Color("#ac96b4"), 7))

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
	if not preview_mode:
		SaveData.save_to_disk(game)

func _on_feedback_event(success: bool, intensity: String) -> void:
	feedback_until = 0 if success else Time.get_ticks_msec() + 4500
	feedback_tone = "good" if success else "bad"
	toned_feedback = game.feedback
	if not success and active_view == "game":
		_sync_hint_state()
		hint_misses += 1
	feedback_fx.play(success, intensity, feedback_panel, self)
	_queue_render()

func _on_runtime_tick() -> void:
	game.refresh_time()
	var now := int(Time.get_unix_time_from_system())
	for entry in countdowns:
		if is_instance_valid(entry.label):
			entry.label.text = entry.prefix + _format_duration(maxi(0, entry.ends_at - now))
	if Time.get_ticks_msec() >= feedback_until:
		feedback_panel.hide()

func _on_monetization_unavailable(message: String) -> void:
	game.feedback = message
	feedback_until = Time.get_ticks_msec() + 4500
	_queue_render()

# --- Home / resume ----------------------------------------------------------

func _render_home() -> void:
	var first := _order_is_untouched()
	var greeting := _wrapping_label("Biraz özen,\nbiraz huzur." if first else "Hoş geldin.", 30, TITLE_BG)
	greeting.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	greeting.add_theme_font_override("font", title_font)
	content.add_child(greeting)
	var subtitle := _wrapping_label("Her kıyafet küçük bir bakım hikâyesi." if first else _home_order_status(), 15, INK)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(subtitle)
	var art := _art_layer(DELIVERY_BASKET_TEXTURE if first else _home_art_texture(), _art_height())
	content.add_child(art)
	var timing := _home_timing_text()
	if not timing.is_empty():
		content.add_child(_small_label(timing, 13, INK, false))
	_task("İlk kıyafetin seni bekliyor" if first else _home_headline(),
		"Önce kahve lekesini çıkaracağız. Her adımda sana eşlik edeceğiz." if first else "Siparişin kaydedildi. Kaldığın adımdan devam edebilirsin.",
		"Önce lekeyi çıkar, kıyafeti hazırla ve rengine göre ayır. Ardından yıka, kurut ve katla. Her ekranda yalnız o anki işin araçları görünür. Açılan odalara bu ekrandan ulaşabilirsin.")
	_primary("Başla" if first else ("Fişi aç" if game.phase == GameState.PHASE_DELIVERY else "Devam et"), _set_active_view.bind("game"))

func _home_headline() -> String:
	if game.phase == GameState.PHASE_DELIVERY:
		return "Sipariş tamamlandı" if game.last_delivery_accepted else "Yeniden hazırlayalım"
	if game.phase == GameState.PHASE_WASH:
		return "Yıkamaya devam"
	return "Kaldığın yerden devam"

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

func _home_timing_text() -> String:
	if game.phase == GameState.PHASE_WASH:
		for job in game.wash_queue.jobs_for_order(game.completed_orders):
			if job.status == "running":
				if ProgressionRules.wash_boosted(game.completed_orders):
					return "Makinen hızlandırılmış çalışıyor; yük birazdan biter."
				return "Makinen çalışıyor; mola verebilirsin."
		return "Sıradaki sepet makineyi bekliyor."
	if game.hearts < EconomyRules.MAX_LIVES:
		return "Canların zamanla ücretsiz yenilenir."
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

# The home call to action is rendered directly in the task dock.

func _order_is_untouched() -> bool:
	return game.completed_orders == 0 and game.phase == GameState.PHASE_FORMULA and game.stain_progress == 0 and game.stain_step == GameState.STAIN_PRODUCT_ONE

# Room access is the compact home navigation, not a second dashboard.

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

func _render_formula() -> void:
	var stain: Dictionary = game.current_stain()
	var revealed: bool = _is_guided() or game.discovered_stains.has(stain.id)
	var level := _hint_level(revealed)
	var show_answer := level >= CareHints.LEVEL_REVEAL
	var picking: bool = game.stain_step in [GameState.STAIN_PRODUCT_ONE, GameState.STAIN_PRODUCT_TWO]
	var complete: bool = game.stain_step == GameState.STAIN_COMPLETE
	var answer := _formula_answer_name(stain, game.stain_step)
	var art := _art_layer(_stain_garment_texture(stain), _art_height(), _stain_overlay_texture(stain.id), 1.0 - game.stain_progress / 100.0)
	var action: String = stain.action_one if game.stain_step == GameState.STAIN_ACTION_ONE else stain.action_two
	_stage([], art)
	content.add_child(_small_label(stain.garment + " · " + stain.name, 14, INK, false))
	_progress_row(game.stain_progress)
	if complete:
		_render_formula_complete(stain)
		return
	var instruction := CareHints.formula_hint(stain, game.stain_step, level, answer)
	var explanation := CareHints.formula_hint(stain, game.stain_step, CareHints.LEVEL_REVEAL, answer)
	if picking:
		var needed: String = stain.product_one if game.stain_step == GameState.STAIN_PRODUCT_ONE else stain.product_two
		if game.stock[needed] <= 0:
			_task(GameState.PRODUCTS[needed].name + " bitti", "Devam etmek için ürününü tamamla.", "Bir paket alabilir veya varsa tek kullanımlık destekten yararlanabilirsin.")
			_render_restock_support(needed)
			return
		var short_instruction := "Şişeye dokun, sonra lekeye uygula." if show_answer else "Ürünü seç. Yardım için ? düğmesine dokun."
		var task_title: String = "Ürünü seç" if not show_answer else answer + " kullan"
		if not game.selected_product.is_empty():
			task_title = "Lekeye uygula"
			short_instruction = "Seçilen: " + GameState.PRODUCTS[game.selected_product].name
		_task(task_title, short_instruction, explanation + "\n\nŞişeye dokun, ardından Uygula düğmesine bas. Bir uygulama bir doz harcar.")
		_product_tray(needed, show_answer)
	else:
		_task("Şimdi lekeyle ilgilen", CareHints.ACTION_NOTES.get(action, "") if show_answer else "Bir hareket seç. Yardım için ? düğmesine dokun.", explanation + "\n\nHareket düğmesine dokun. Tekrar gerekiyorsa kalan sayı düğmede görünür.")
		_action_choices(action, 1 if game.stain_step == GameState.STAIN_ACTION_ONE else stain.action_repeats, show_answer)
		if show_answer:
			_make_tappable(art, game.perform_stain_action.bind(action))
			_add_touch_cue(art)

func _make_tappable(art: Control, action: Callable) -> void:
	var target := Button.new()
	target.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	target.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	target.tooltip_text = "Kıyafete dokun"
	for state in ["normal", "hover", "pressed"]:
		target.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	target.add_theme_stylebox_override("focus", _panel_style(Color.TRANSPARENT, 20, TITLE_BG, 2, 0, 0))
	target.pressed.connect(action)
	art.add_child(target)

func _add_touch_cue(art: Control) -> void:
	var cue := UiIcon.new("touch", Color.WHITE, 44)
	cue.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cue.position += Vector2(34, 24)
	art.add_child(cue)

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
	var shelf := ScrollContainer.new()
	shelf.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	shelf.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shelf.custom_minimum_size.y = 98 if get_viewport_rect().size.y < 700 else 116
	task_actions.add_child(shelf)
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 8)
	shelf.add_child(row)
	var products := _visible_product_ids(needed_product)
	for product_id in products:
		var tile := _product_tile(product_id, game.selected_product == product_id, show_answer and product_id == needed_product)
		tile.custom_minimum_size.x = 76 if products.size() <= 3 else 86
		tile.custom_minimum_size.y = 86 if get_viewport_rect().size.y < 700 else 102
		row.add_child(tile)
	if products.size() > 3:
		current_help += "\n\nDiğer ürünler için rafı yana kaydır."
	var label := "Bir ürün seç"
	if not game.selected_product.is_empty():
		label = "Uygula · 1 doz"
	var apply := _primary(label, game.apply_formula)
	apply.disabled = game.selected_product.is_empty() or game.stock.get(game.selected_product, 0) <= 0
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
	icon.custom_minimum_size = Vector2(0, 40 if get_viewport_rect().size.y < 700 else 52)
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
	var support := _button("%s al · %d altın" % [needed.name, needed.price], HONEY_LIGHT)
	support.disabled = game.coins < int(needed.price)
	support.pressed.connect(game.buy_product.bind(needed_product))
	task_actions.add_child(support)
	var placement := "product_refill:" + needed_product
	if monetization.rewarded_ads_available and game.can_claim_rewarded_ad(placement):
		var ad := _button("Reklam izle · 1 doz destek", CARD)
		ad.pressed.connect(monetization.request_rewarded_ad.bind(placement))
		task_actions.add_child(ad)
	elif not monetization.rewarded_ads_available and game.coins < int(needed.price) and not game.emergency_refill_used:
		var emergency := _button("Ücretsiz yardım · 1 doz", CARD)
		emergency.pressed.connect(game.claim_emergency_dose.bind(needed_product))
		task_actions.add_child(emergency)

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
	if show_answer:
		var label: String = CareHints.ACTION_NAMES[expected]
		if repeats > 1:
			label += " · %d / %d" % [game.stain_action_count + 1, repeats]
		_primary(label, game.perform_stain_action.bind(expected))
		return
	var options: Array[String] = [expected]
	for candidate in ["dab", "rub", "soak", "brush", "rinse"]:
		if candidate != expected and options.size() < 3:
			options.append(candidate)
	var offset := absi(hash(expected)) % options.size()
	for _rotation in range(offset):
		options.push_back(options.pop_front())
	for action_id in options:
		var choice := _button(CareHints.ACTION_NAMES[action_id], CARD)
		choice.pressed.connect(game.perform_stain_action.bind(action_id))
		task_actions.add_child(choice)

func _render_formula_complete(stain: Dictionary) -> void:
	_task("Leke çıktı!", "Şimdi kıyafeti yıkamaya hazırlayalım.", CareHints.stain_principle(stain.id) + "\n\nBu formül Leke Atlası'na kaydedildi.")
	_primary("Hazırla", game.continue_from_formula)

func _render_prepare() -> void:
	var stain: Dictionary = game.current_stain()
	var steps: Array[String] = CareHints.prep_steps_for(stain.garment)
	var current := mini(prep_done.size(), steps.size() - 1)
	var step_id: String = steps[current]
	var info: Dictionary = CareHints.PREP_STEPS[step_id]
	var art := _art_layer(_clean_stain_garment_texture(stain.garment), _art_height())
	_stage([], art)
	_make_tappable(art, _complete_prep_step.bind(step_id))
	_add_touch_cue(art)
	var done_text := "Hazırlık · %d / %d" % [current + 1, steps.size()]
	content.add_child(_small_label(done_text, 13, MUTED, false))
	_task(info.title, "Kıyafete veya aşağıdaki düğmeye dokun.", info.why)
	_primary(info.title, _complete_prep_step.bind(step_id))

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
	var guided := _hint_level(_is_guided()) >= CareHints.LEVEL_REVEAL
	var texture := _garment_texture(garment.name)
	var drag: Button = DragSource.new()
	drag.payload = {"kind": "garment", "index": game.garment_index}
	drag.preview_texture = texture
	drag.custom_minimum_size = Vector2(0, _art_height())
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		drag.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var art := _texture_rect(texture, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	drag.add_child(art)
	_stage([], drag)
	content.add_child(_small_label("%s · %d / %d" % [garment.name, game.garment_index + 1, game.active_garments().size()], 14, INK, false))
	_task("Rengine göre ayır", "Kıyafeti sepete sürükle veya sepete dokun.", CareHints.garment_hint(garment.name, "sort", CareHints.LEVEL_REVEAL, "%s sepetine koy" % GROUP_NAMES[garment.group]))
	var baskets := HBoxContainer.new()
	baskets.add_theme_constant_override("separation", 8)
	task_actions.add_child(baskets)
	for group in GameState.WASH_ORDER:
		var basket = BasketTarget.new()
		basket.group_id = group
		basket.text = GROUP_NAMES[group]
		basket.icon = _basket_icon(group)
		basket.expand_icon = true
		basket.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		basket.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		basket.custom_minimum_size = Vector2(0, 112)
		basket.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(basket, CARD, INK, APPLY_GREEN if guided and group == garment.group else Color.TRANSPARENT)
		basket.add_theme_font_size_override("font_size", 13)
		basket.garment_dropped.connect(game.sort_current)
		basket.pressed.connect(game.sort_current.bind(group))
		baskets.add_child(basket)

func _render_wash() -> void:
	var now := int(Time.get_unix_time_from_system())
	var available: int = game.wash_queue.available_slots(now)
	var jobs: Array[Dictionary] = game.wash_queue.jobs_for_order(game.completed_orders)
	var wash_order: Array[String] = game.active_wash_order()
	if side_care_open and ProgressionRules.feature_unlocked("side_care", game.completed_orders):
		_render_side_care(now)
		_task("Makinen çalışmaya devam ediyor", "Bu küçük iş bitince yıkamaya dönebilirsin.")
		_primary("Makineye dön", _toggle_side_care)
		return
	_stage([], _art_layer(WASHER_TEXTURE, _art_height()))
	_wash_timer(jobs, now)
	if game.wash_index < wash_order.size() and available > 0:
		var next_group: String = wash_order[game.wash_index]
		if game.selected_wash_group.is_empty():
			_task("Sıradaki sepeti seç", "Açıktan koyuya: beyazlar, renkliler, koyular.", CareHints.wash_hint(next_group, false, CareHints.LEVEL_REVEAL, GROUP_NAMES[next_group] + " ile devam et"))
			var loads := HBoxContainer.new()
			loads.add_theme_constant_override("separation", 6)
			task_actions.add_child(loads)
			for index in range(game.wash_index, wash_order.size()):
				var group: String = wash_order[index]
				var button := _button(GROUP_NAMES[group], CARD, INK)
				button.icon = _basket_icon(group)
				button.expand_icon = true
				button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
				button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
				button.custom_minimum_size.y = 96
				button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				button.pressed.connect(game.select_wash_group.bind(group))
				loads.add_child(button)
		else:
			var program: String = GameState.WASH_PROGRAMS[game.selected_wash_group]
			var duration := ProgressionRules.duration_label(ProgressionRules.wash_duration_seconds(game.completed_orders))
			var instruction: String = GROUP_NAMES[game.selected_wash_group] + " · Her yük %s yıkanır." % duration
			if ProgressionRules.wash_boosted(game.completed_orders):
				instruction = GROUP_NAMES[game.selected_wash_group] + " · Öğrenme hızlandırması: %s (normalde 5 dk)." % duration
			if _is_guided():
				instruction = "Bu pamuklu yük için Normal seç. Hızlandırılmış süre: %s." % duration
			_task("Yıkama programını seç", instruction, CareHints.wash_hint(game.selected_wash_group, true, CareHints.LEVEL_REVEAL, "Hassas" if program == "delicate" else "Normal"))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			task_actions.add_child(row)
			for program_id in ["normal", "delicate"]:
				var button := _choice_card("Normal" if program_id == "normal" else "Hassas", "Pamuk, kot" if program_id == "normal" else "İpek, yün", CARD, false)
				button.pressed.connect(game.run_wash_program.bind(program_id))
				row.add_child(button)
	else:
		if ProgressionRules.wash_boosted(game.completed_orders):
			var boosted := ProgressionRules.duration_label(ProgressionRules.wash_duration_seconds(game.completed_orders))
			_task("Yıkanıyor…", "Öğrenme hızlandırması açık: yük %s içinde biter." % boosted, "İlk siparişlerde makine hızlandırılmış çalışır; bu yük %s sürer. Öğrenme bitince her yük 5 dakika yıkanır ve süre oyun kapalıyken de ilerler. Yıkama tamamlanınca sıradaki sepeti seçersin; tüm sepetler bitince kurutmaya geçilir." % boosted)
		else:
			_task("Yıkanıyor…", "Bu sırada mola verebilirsin. Süre, oyun kapalıyken de ilerler.", "Her yük 5 dakika sürer. Yıkama tamamlanınca sıradaki sepeti seçersin; tüm sepetler bitince kurutmaya geçilir.")
		if ProgressionRules.feature_unlocked("side_care", game.completed_orders) and (game.can_start_side_care(now) or not game.current_side_stain().is_empty()):
			_primary("Beklerken leke işi yap", _toggle_side_care)
		else:
			_primary("Çamaşırhaneye dön", _set_active_view.bind("home"))

func _toggle_side_care() -> void:
	side_care_open = not side_care_open
	_queue_render()

func _wash_timer(order_jobs: Array[Dictionary], now: int) -> void:
	var summary := "%d / %d yük başlatıldı" % [game.wash_index, game.active_wash_order().size()]
	content.add_child(_small_label(summary, 13, MUTED, false))
	for job in order_jobs:
		if job.status != "running":
			continue
		var remaining: int = game.wash_queue.remaining_seconds(job, now)
		var label := _small_label(_format_duration(remaining), 30, TITLE_BG, true)
		content.add_child(label)
		countdowns.append({"label": label, "ends_at": now + remaining, "prefix": ""})
		if ProgressionRules.wash_boosted(game.completed_orders):
			var boost := _pill("Öğrenme hızlandırması · normalde 5 dk", HONEY_LIGHT, Color("#8a5a1c"), 12)
			boost.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			content.add_child(boost)
		break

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
	_stage([], _art_layer(_garment_texture(garment.name), _art_height()))
	content.add_child(_small_label("%s · %d / %d" % [garment.name, game.dry_index + 1, game.active_garments().size()], 14, INK, false))
	var answer := "Düz ser" if garment.dry_method == "flat" else "İpe as"
	_task("Nasıl kurutalım?", "Pamuk gömleği ipe asarak kurut." if _is_guided() else "Kumaşa uygun yere dokun.", CareHints.garment_hint(garment.name, "dry", CareHints.LEVEL_REVEAL, answer))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	task_actions.add_child(row)
	for method in ["hang", "flat"]:
		var card := _choice_card("İpe as" if method == "hang" else "Düz ser", "", Color("#e2eef3") if method == "hang" else CARD, false, UiIcon.new(method, TITLE_BG, 30))
		card.pressed.connect(game.dry_current.bind(method))
		row.add_child(card)

func _render_fold() -> void:
	var garment: Dictionary = game.current_folding_garment()
	if garment.is_empty():
		return
	var sequence: Array = garment.fold
	var direction: String = sequence[game.fold_step]
	var pad = FoldSwipePad.new()
	pad.add_theme_stylebox_override("panel", _panel_style(Color("#e7c7a6"), 24, Color("#c99a6e"), 2, 8, 8))
	pad.swiped.connect(game.fold_current)
	content.add_child(pad)
	var art := _art_layer(_garment_texture(garment.name), _art_height())
	pad.add_child(art)
	var arrow_holder := CenterContainer.new()
	arrow_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	arrow_holder.add_child(UiIcon.new(direction, TITLE_BG, 64))
	art.add_child(arrow_holder)
	_ignore_mouse(art)
	content.add_child(_small_label("Kat %d / %d" % [game.fold_step + 1, sequence.size()], 14, INK, false))
	var direction_name: String = {"left": "Sola katla", "right": "Sağa katla", "up": "Yukarı katla", "down": "Aşağı katla"}[direction]
	_task(direction_name, "Kıyafetin üzerinde ok yönünde kaydır.", CareHints.fold_tip(garment.name) + "\n\nKaydırmak yerine alttaki düğmeye de dokunabilirsin.")
	_primary(direction_name, game.fold_current.bind(direction))

func _render_delivery() -> void:
	_stage([], _art_layer(DELIVERY_BASKET_TEXTURE, _art_height() * 0.75))
	var receipt := PanelContainer.new()
	receipt.add_theme_stylebox_override("panel", _panel_style(PAPER, 18, Color("#d5c3d8"), 1, 18, 14))
	content.add_child(receipt)
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 8)
	receipt.add_child(rows)
	rows.add_child(_receipt_row("Sipariş kalitesi", "%d / 100" % game.order_quality, INK))
	if game.last_delivery_accepted:
		rows.add_child(_receipt_row("Ödeme", "%d altın" % game.last_payment, GREEN))
	else:
		rows.add_child(_wrapping_label("Bu sepet biraz daha özen istiyor. Yeniden hazırlayabilirsin.", 14, INK))
	var stain := _delivered_stain()
	_task("Eline sağlık!" if game.last_delivery_accepted else "Bir daha deneyelim",
		"Kazancın altınlarına eklendi." if game.last_delivery_accepted else "Düşük kaliteli teslimatta 1 can kullanılır.",
		CareHints.stain_principle(stain.id) + "\n\nKaliteyi korumak için emin olmadığında ? düğmesine dokun. Yardım almak kaliteyi düşürmez.")
	var replay := _primary("Yeni sipariş" if game.last_delivery_accepted else "Yeniden hazırla", game.reset)
	replay.disabled = game.hearts <= 0
	if game.hearts <= 0:
		var timer := _small_label("", 13, MUTED, false)
		task_actions.add_child(timer)
		var remaining: int = game.seconds_until_next_life()
		timer.text = "Ücretsiz can: " + _format_duration(remaining)
		countdowns.append({"label": timer, "ends_at": int(Time.get_unix_time_from_system()) + remaining, "prefix": "Ücretsiz can: "})
	if monetization.rewarded_ads_available and game.can_claim_rewarded_ad("life_refill"):
		var support := _button("Reklam izle · +1 can", CARD)
		support.pressed.connect(monetization.request_rewarded_ad.bind("life_refill"))
		task_actions.add_child(support)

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
	_lead("Biten ürününü seç, rafını tamamla.")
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
		var name_label := _wrapping_label(product.name, 14, INK)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.add_theme_font_override("font", bold_font)
		stack.add_child(name_label)
		var max_doses: int = product.doses * 2
		var stock: int = game.stock[product_id]
		stack.add_child(_small_label("BİTTİ" if stock <= 0 else "%d / %d doz" % [stock, max_doses], 12, RED if stock <= 0 else GREEN, false))
		card.tooltip_text = CareHints.PRODUCT_NOTES.get(product_id, "")
		stack.add_child(_small_label("Paket: %d doz" % product.doses, 12, MUTED, false))
		var buy := _button("Al · %d altın" % product.price, HONEY_LIGHT)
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
	_lead("Altınınla çamaşırhanende yeni alanlar aç.")
	var station_data := {
		"machine": ["Çamaşır makinesi", "Aynı anda bir yük daha yıka.", WASHER_TEXTURE],
		"drying": ["Askı alanı", "Beklerken bir ek bakım işi al.", preload("res://assets/generated/drying_rack.png")],
		"folding": ["Katlama rafı", "Beklerken bir ek bakım işi al.", preload("res://assets/generated/folding_table.png")],
	}
	for station_id in ["machine", "drying", "folding"]:
		var info: Array = station_data[station_id]
		var card := PanelContainer.new()
		card.add_theme_stylebox_override("panel", _panel_style(PAPER, 20, Color("#d5c3d8"), 1, 14, 12))
		content.add_child(card)
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", 8)
		card.add_child(stack)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		stack.add_child(row)
		var art := _texture_rect(info[2], TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		art.custom_minimum_size = Vector2(64, 64)
		row.add_child(art)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(copy)
		var title := _wrapping_label(info[0], 16, INK)
		title.add_theme_font_override("font", bold_font)
		copy.add_child(title)
		copy.add_child(_wrapping_label("%d açık · %s" % [game.station_slots(station_id), info[1]], 13, MUTED))
		var cost := EconomyRules.upgrade_cost(station_id, game.station_slots(station_id))
		var upgrade := _button("Tümü açıldı" if cost < 0 else "Alan aç · %d altın" % cost, HONEY_LIGHT)
		upgrade.disabled = cost < 0 or game.coins < cost
		upgrade.pressed.connect(game.upgrade_station.bind(station_id))
		stack.add_child(upgrade)
	if not ProgressionRules.feature_unlocked("offers", game.completed_orders):
		return
	if monetization.rewarded_ads_available and game.can_claim_rewarded_ad("life_refill"):
		var life_ad := _button("Reklam izle · +1 can", CARD)
		life_ad.pressed.connect(monetization.request_rewarded_ad.bind("life_refill"))
		content.add_child(life_ad)
	if not monetization.store_available:
		return
	# Only available, functioning offers belong in the player's room.
	for product_id in ["gold_250", "gold_700", "lives_full", "starter_bundle"]:
		var offer_names := {"gold_250": "250 altın", "gold_700": "700 altın", "lives_full": "Canları doldur", "starter_bundle": "Başlangıç paketi"}
		var offer := _button(offer_names[product_id] + " · Teklifi gör", CARD)
		offer.pressed.connect(monetization.request_purchase.bind(product_id))
		content.add_child(offer)

# --- Building blocks ---------------------------------------------------------

func _stage(badges: Array, art: Control) -> VBoxContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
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
			if overlay != COFFEE_SHIRT_TEXTURE:
				art.anchor_left = 0.38
				art.anchor_right = 0.67
				art.anchor_top = 0.40
				art.anchor_bottom = 0.72
		elif layer_texture == effect:
			art.modulate.a = 0.78
		layer.add_child(art)
	return layer

func _progress_row(value: int) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	content.add_child(row)
	row.add_child(_progress_bar(value, Color("#f2c14e")))
	row.add_child(_small_label("%d%%" % value, 13, INK, true))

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

func _art_height() -> float:
	var height := get_viewport_rect().size.y
	if height < 700.0:
		return 140.0
	if height < 820.0:
		return 240.0
	return 310.0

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

func _format_duration(total_seconds: int) -> String:
	var safe_seconds := maxi(0, total_seconds)
	return "%02d:%02d" % [floori(safe_seconds / 60.0), safe_seconds % 60]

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
