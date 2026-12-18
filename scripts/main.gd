extends Control

const NotebookPractice = preload("res://scripts/notebook_practice.gd")
var notebook_practice: RefCounted
var practice_demo_return := false
var paid_demo_return := false
var paid_lesson: RefCounted
var paid_sheet_open := false
var paid_was_running := false

const WorkFlowUi = preload("res://scripts/work_flow_ui.gd")
const GameState = preload("res://scripts/game_state.gd")
const Responsive = preload("res://scripts/responsive_layout.gd")
const Design = preload("res://scripts/design_tokens.gd")
const PaperArt = preload("res://scripts/paper_laundry_art.gd")
const SaveData = preload("res://scripts/save_data.gd")
const FeedbackFX = preload("res://scripts/feedback_fx.gd")
const EconomyRules = preload("res://scripts/economy_rules.gd")
const WashQueue = preload("res://scripts/wash_queue.gd")
const MonetizationService = preload("res://scripts/monetization_service.gd")
const ProgressionRules = preload("res://scripts/progression_rules.gd")
const CareHints = preload("res://scripts/care_hints.gd")
const AppSettings = preload("res://scripts/app_settings.gd")
const Localization = preload("res://scripts/localization.gd")
const NotificationService = preload("res://scripts/notification_service.gd")
const DevTools = preload("res://scripts/dev_tools.gd")
const StainCatalog = preload("res://scripts/stain_catalog.gd")
const UiIcon = preload("res://scripts/ui_icon.gd")
const SupplySortArt = preload("res://scripts/supply_sort_art.gd")
const DeliveryResultsUi = preload("res://scripts/delivery_results_ui.gd")
const WorkshopDecorUi = preload("res://scripts/workshop_decor_ui.gd")
const CatalogGoldUi = preload("res://scripts/catalog_gold_ui.gd")
const CustomerSmallJobArt = preload("res://scripts/customer_small_job_art.gd")
const RecoverySock = preload("res://scripts/recovery_sock.gd")
const SideJobControl = preload("res://scripts/side_job_control.gd")
const SideJobSurfaceArt = preload("res://scripts/side_job_surface_art.gd")
const SideJobFlight = preload("res://scripts/side_job_flight.gd")
const RoomBackdrop = preload("res://scripts/room_backdrop.gd")
const RewardQuoteUi = preload("res://scripts/reward_quote_ui.gd")
const OrderGoalUi = preload("res://scripts/order_goal_ui.gd")
const HomeRoom = preload("res://scripts/home_room.gd")
const StationArea = preload("res://scripts/station_area.gd")
const CareMotion = preload("res://scripts/care_motion.gd")
const FoldCloth = preload("res://scripts/fold_cloth.gd")
const RubSurface = preload("res://scripts/rub_surface.gd")
const FabricProbe = preload("res://scripts/fabric_probe.gd")
const StainDemo = preload("res://scripts/stain_demo.gd")
const UI_FONT = preload("res://assets/fonts/Nunito-Variable.ttf")
const STORYBOOK_PAPER_CARD: Texture2D = preload("res://assets/art/storybook/paper_card_v01.svg")
const TITLE_PAPER_BOTANICAL: Texture2D = preload("res://assets/art/storybook/paper_title_v01.svg")
const RESUME_PAPER_BOTANICAL: Texture2D = preload("res://assets/art/storybook/paper_nav_v01.svg")
const HOME_NAV_BOOK: Texture2D = preload("res://assets/art/home/nav_stain_book_v02.png")
const HOME_NAV_CABINET: Texture2D = preload("res://assets/art/home/nav_cabinet_v02.png")
const HOME_NAV_ROOM: Texture2D = preload("res://assets/art/home/nav_room_v02.png")
const DragSource = preload("res://scripts/draggable_garment.gd")
const BasketTarget = preload("res://scripts/drop_basket.gd")
const FoldSwipePad = preload("res://scripts/swipe_pad.gd")
const CLEAN_WHITE_SHIRT_TEXTURE = PaperArt.SHIRT
const SILK_BLOUSE_TEXTURE = PaperArt.SILK
const TSHIRT_TEXTURE = PaperArt.TSHIRT
const WOOL_SWEATER_TEXTURE = PaperArt.WOOL
const JEANS_TEXTURE = PaperArt.JEANS
const WASHER_TEXTURE = PaperArt.WASHER
const DELIVERY_BASKET_TEXTURE = PaperArt.BASKET

const CREAM := Design.CREAM
const PAPER := Design.PAPER
const INK := Design.INK
const MUTED := Design.MUTED
const GREEN := Design.GREEN_DARK
const GOLD := Design.GOLD
const WOOD := Design.WOOD
const RED := Design.RED
const TITLE_BG := Design.PLUM
const APPLY_GREEN := Design.GREEN_DARK
const SAGE_LIGHT := Design.SAGE_LIGHT
const ERROR_LIGHT := Design.ERROR_LIGHT
const HONEY_LIGHT := Design.HONEY_LIGHT
const TABLE_WOOD := Design.TABLE_WOOD
const TRAY_WOOD := Design.TRAY_WOOD
const TILE := Design.TILE
const TILE_EDGE := Design.TILE_EDGE
const CARD := Design.CARD
const FUTURE := Design.FUTURE

const PHASE_ORDER: Array[String] = [
	GameState.PHASE_FEEL,
	GameState.PHASE_FORMULA,
	GameState.PHASE_PREPARE,
	GameState.PHASE_SORT,
	GameState.PHASE_WASH,
	GameState.PHASE_DRY,
	GameState.PHASE_FOLD,
	GameState.PHASE_DELIVERY,
]
const PHASE_TITLES := {
	"feel": "Hisset",
	"formula": "Lekeyi Çıkar",
	"prepare": "Hazırla",
	"sort": "Renklerine Ayır",
	"wash": "Sırayla Yıka",
	"dry": "Kurut",
	"fold": "Katla",
	"delivery": "Teslim",
}
const ChapterMapUi = preload("res://scripts/chapter_map_ui.gd")
const NavigationUi = preload("res://scripts/navigation_ui.gd")
const VIEW_TITLES := {"workshop":"Atölye","chapters": "Bölümler", "home": "Little Laundry", "atlas": "Leke Kitabı", "closet": "Ürünler", "room": "Çamaşır Odası", "decor": "Dekor", "store": "Altın al", "settings": "Ayarlar", "dev": "Geliştirici alanı"}
const NAV_ORDER: Array[String] = ["home", "workshop", "atlas", "game", "closet", "room", "store"]
# Shell labels keep their Turkish source text; Godot's auto-translation swaps them live.
const NAV_LABELS := {"workshop":"Atölye", "home": "İşler", "game": "Sipariş", "atlas": "Kitap", "closet": "Dolap", "room": "Oda", "store": "Altın al"}
const STORE_SECTIONS := [
	["Altın", ["gold_250", "gold_700"]],
	["Can ve paketler", ["lives_full", "starter_bundle"]],
]
const MOCK_AD_SECONDS := 3
const FEEL_TEST_GESTURES := {
	"pinch": "Kıyafete basılı tut: parmakların kumaşı sıkar.",
	"water": "Kıyafete basılı tut: bir damla su düşer.",
	"palm": "Kıyafete biraz daha uzun basılı tut: avucun kumaşı hisseder.",
	"light": "Parmağını kıyafetin üstünde kaydır: ışık kumaşta gezinir.",
}
const GROUP_NAMES := {"white": "Beyazlar", "colored": "Renkliler", "dark": "Koyular"}
# How much of a stain is left after each formula step (mirrors the progress
# GameState gives: 25, 45, 70 and 100 percent).
const STAIN_LEFT_AFTER_STEP: Array[float] = [0.75, 0.55, 0.3, 0.0]

var game
var content: VBoxContainer
var feedback_panel: PanelContainer
var feedback_icon_holder: CenterContainer
var feedback_label: Label
var coins_label: Label
var life_sheet_open := false
var life_sheet_count := -1
var life_detail_timer: Label
var life_detail_progress: ProgressBar
var life_progress: ProgressBar
var life_clock: Control
var life_countdown: Label
var hearts_label: Label
var hearts_pill: Control
var title_label: Label
var back_button: Button
var product_help_button: Button
var portrait_product_tray := false
var journey_row: HBoxContainer
var page_layout: Dictionary = {}
var home_brand_slot: HBoxContainer
var nav_dock: PanelContainer
var nav_row: HBoxContainer
var shell_margin: MarginContainer
var root_layout: VBoxContainer
var work_area: BoxContainer
var nav_buttons := {}
var backdrop: Control
var task_dock: PanelContainer
var compact_scene: Control
var compact_scene_fit_pending := false
var product_page := -1
var task_actions: VBoxContainer
var home_title_card: PanelContainer
var help_button: Button
var help_overlay: Control
var help_card: PanelContainer
var help_scroll: ScrollContainer
var help_text: Label
var help_actions: HFlowContainer
var help_heading: Label
var current_help := ""
var last_screen_key := ""
var feedback_until := 0
var side_care_open := false
var countdowns: Array[Dictionary] = []
@export var preview_mode := false
var active_view := "home"
var feedback_fx
var care_motion: Node
var current_art: Control
var current_texture: Texture2D
var active_station: Control
var monetization
var runtime_timer: Timer
var settings
var notifications
@export var preview_language := "tr"
var settings_button: Button
var modal_overlay: Control
var modal_stack: VBoxContainer
var modal_scroll: ScrollContainer
# The recipe film (stain_demo.gd) and its captions. It opens by itself the
# first time a stain the player has never cleaned reaches the care table.
var demo_overlay: Control
var demo_card: PanelContainer
var demo_body: BoxContainer
var demo_view: Control
var demo_caption: Label
var demo_title: Label
var demo_intro: Label
var demo_chips: HBoxContainer
var demo_step_title: Label
var demo_step_why: Label
var demo_primary: Button
var demo_stain := {}
var demo_recipe: Array[Dictionary] = []
var demo_first_time := false
var recovery_sheet_open := false
var recovery_was_available := false
var small_job_motion_generation := -1
var demo_origin := ""
var demo_auto_key := ""
@export var auto_demo := true
var pending_ad_placement := ""
var pending_ad_id := ""
var mock_ad_ready_at := 0
var mock_ad_label: Label
var mock_ad_claim: Button
var pending_purchase := ""
var catalog_gold_target := {}
var catalog_gold_request := ""
var catalog_gold_result := ""
var store_focus_product := ""
var settings_origin := "home"
var book_origin := "home"
var store_origin := "workshop"
var chapter_button: Button
var selected_chapter := -1
var chapter_map_origin := "home"
var book_tab := "stains"
var selected_book_stain := ""
var book_filter := "all"
var book_variant := ""
var selected_closet_product := ""
var selected_care_card := ""
var room_tab := "stations"
# Hisset test the player picked and is about to do on the garment.
var feel_test := ""
# The developer area exists only in debug builds (editor runs, debug exports).
@export var dev_tools_enabled := false
var dev_button: Button
var dev_reset_armed := false
var dev_coin_input: LineEdit
var view_transitioning := false
var render_queued := false
var title_font: FontVariation
var bold_font: FontVariation
var display_font: SystemFont
# Hints escalate per decision: every miss or "one more hint" tap raises the level until the answer is shown.
var hint_key := ""
var hint_misses := 0
var prep_done: Array[String] = []
var action_generation := 0
var work_action_ready_at := 0
var app_input_suspended := false
var background_was_visible := true
var modal_generation := 0
var feedback_tone := "info"
var toned_feedback := ""

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	title_font = _font_weight(900)
	bold_font = _font_weight(800)
	display_font = SystemFont.new()
	display_font.font_names = PackedStringArray(["Georgia", "Noto Serif", "Times New Roman", "serif"])
	display_font.font_weight = 700
	var app_theme := Theme.new()
	app_theme.default_font = _font_weight(600)
	app_theme.default_font_size = 15
	theme = app_theme
	settings = AppSettings.new()
	if preview_mode:
		settings.language = preview_language
	else:
		settings.load_from_disk()
	Localization.set_language(settings.language)
	dev_tools_enabled = dev_tools_enabled and OS.is_debug_build()
	game = GameState.new()
	if not preview_mode:
		SaveData.load_from_disk(game)
	_apply_dev_boosts()
	game.changed.connect(_on_work_state_changed)
	game.changed.connect(_save_progress)
	game.feedback_event.connect(_on_feedback_event)
	game.life_lost.connect(_on_life_lost)
	feedback_fx = FeedbackFX.new()
	feedback_fx.sound_enabled = settings.sound_enabled
	feedback_fx.haptics_enabled = settings.haptics_enabled
	add_child(feedback_fx)
	care_motion = CareMotion.new()
	care_motion.duration_scale = 0.65 if settings.reduced_motion else 1.0
	care_motion.finished.connect(_queue_render)
	add_child(care_motion)
	monetization = MonetizationService.new()
	if dev_tools_enabled or preview_mode:
		monetization.enable_debug_mock()
	monetization.service_unavailable.connect(_on_monetization_unavailable)
	monetization.purchase_requested.connect(_on_purchase_requested)
	monetization.purchase_resolved.connect(_on_gold_purchase_resolved)
	monetization.rewarded_ad_requested.connect(_on_rewarded_ad_requested)
	add_child(monetization)
	notifications = NotificationService.new()
	notifications.persist = not preview_mode
	notifications.enabled = settings.notifications_enabled
	add_child(notifications)
	runtime_timer = Timer.new()
	runtime_timer.wait_time = 1.0
	runtime_timer.timeout.connect(_on_runtime_tick)
	add_child(runtime_timer)
	runtime_timer.start()
	_build_shell()
	_apply_responsive_layout()
	get_viewport().size_changed.connect(_apply_responsive_layout)
	_render()
	_on_app_foregrounded()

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

	var top_bar := HFlowContainer.new()
	top_bar.add_theme_constant_override("separation", 6)
	root_layout.add_child(top_bar)
	back_button = _button("", PAPER, INK)
	_style_button(back_button, PAPER, INK, INK, 19, 8)
	back_button.custom_minimum_size = Vector2.ONE * Design.TOUCH_MIN
	back_button.tooltip_text = "Çamaşırhaneye dön"
	_center_child(back_button, UiIcon.new("left", Color("#79503d"), 25))
	back_button.pressed.connect(_navigate_back)
	top_bar.add_child(back_button)
	title_label = _small_label("Little Laundry", 18, INK, true)
	_style_scene_label(title_label)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_label.clip_text = false
	title_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_label.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	var header_spacer := Control.new()
	header_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(header_spacer)
	product_help_button = _button("?", PAPER, INK)
	product_help_button.name = "TrayHelp"
	_style_button(product_help_button, PAPER, INK, INK, 19, 14)
	product_help_button.add_theme_font_override("font", display_font)
	product_help_button.add_theme_font_size_override("font_size", 27)
	product_help_button.pressed.connect(_show_help)
	top_bar.add_child(product_help_button)
	home_brand_slot = HBoxContainer.new()
	top_bar.add_child(home_brand_slot)
	top_bar.move_child(home_brand_slot, 1)
	root_layout.add_child(title_label)
	_build_life_badge(top_bar)
	coins_label = _stat_pill(top_bar, "coin", GOLD)
	settings_button = _button("", PAPER)
	settings_button.custom_minimum_size = Vector2.ONE * Design.TOUCH_MIN
	settings_button.tooltip_text = "Ayarlar"
	_center_child(settings_button, UiIcon.new("gear", INK, 22))
	settings_button.pressed.connect(_set_active_view.bind("settings"))
	top_bar.add_child(settings_button)

	chapter_button = _button("", CARD)
	chapter_button.name = "ChapterMapEntry"
	chapter_button.add_theme_font_size_override("font_size", 12)
	chapter_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	chapter_button.pressed.connect(_open_chapter_map)
	chapter_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_layout.add_child(chapter_button)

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
	scroll.resized.connect(_schedule_compact_scene_fit)
	content.minimum_size_changed.connect(_schedule_compact_scene_fit)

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
	task_dock.add_theme_stylebox_override("panel", _paper_panel_style(16, 14))
	work_area.add_child(task_dock)
	task_actions = VBoxContainer.new()
	task_actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	task_actions.add_theme_constant_override("separation", 10)
	task_dock.add_child(task_actions)

	# Rooms belong on the home screen, never beside a care decision.
	nav_dock = PanelContainer.new()
	nav_dock.add_theme_stylebox_override("panel", _paper_panel_style(7, 7))
	root_layout.add_child(nav_dock)
	nav_row = HBoxContainer.new()
	nav_row.add_theme_constant_override("separation", 6)
	nav_dock.add_child(nav_row)
	for view_id in NAV_ORDER:
		var nav_button := _button(NAV_LABELS[view_id], PAPER)
		nav_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		nav_button.pressed.connect(_navigate_tab.bind(view_id))
		nav_row.add_child(nav_button)
		nav_buttons[view_id] = nav_button
	_build_dev_button()
	_build_help_overlay()
	_build_modal_overlay()
	_build_demo_overlay()

# The developer entry floats on the right edge, outside the game layout, so the
# screens look the same with or without it. It exists only in debug builds and
# can be hidden from the developer area (and shown again from Settings).
func _build_dev_button() -> void:
	dev_button = _button("DEV", HONEY_LIGHT)
	dev_button.name = "DevButton"
	dev_button.custom_minimum_size = Vector2(30, 44)
	dev_button.add_theme_font_size_override("font_size", 10)
	dev_button.tooltip_text = "Geliştirici alanı"
	dev_button.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	dev_button.modulate.a = 0.85
	# A slim tab: small padding, rounded only on the screen side, growing leftwards.
	var edge := HONEY_LIGHT.darkened(0.2)
	for state in ["normal", "hover", "pressed"]:
		var tab := _panel_style(HONEY_LIGHT.darkened(0.06 if state == "pressed" else 0.0), 10, edge, 1, 3, 4)
		tab.corner_radius_top_right = 0
		tab.corner_radius_bottom_right = 0
		dev_button.add_theme_stylebox_override(state, tab)
	dev_button.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	dev_button.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	dev_button.grow_vertical = Control.GROW_DIRECTION_BOTH
	dev_button.offset_left = -30
	dev_button.offset_right = 0
	dev_button.offset_top = -22
	dev_button.offset_bottom = 22
	dev_button.pressed.connect(_set_active_view.bind("dev"))
	add_child(dev_button)

func _build_help_overlay() -> void:
	help_overlay = Control.new()
	help_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(help_overlay)
	var shade := ColorRect.new()
	shade.color = Design.SHEET_SHADE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	help_overlay.add_child(shade)
	# A readable column on wide screens; long help scrolls so the close button stays on screen.
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	help_overlay.add_child(center)
	help_card = PanelContainer.new()
	help_card.add_theme_stylebox_override("panel", _paper_panel_style(16, 14))
	center.add_child(help_card)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 16)
	help_card.add_child(stack)
	help_heading = _paper_heading("", 22, HORIZONTAL_ALIGNMENT_CENTER)
	stack.add_child(help_heading)
	help_scroll = ScrollContainer.new()
	help_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	stack.add_child(help_scroll)
	help_text = _wrapping_label("", 16, INK)
	help_scroll.add_child(help_text)
	help_actions = HFlowContainer.new()
	help_actions.alignment = FlowContainer.ALIGNMENT_CENTER
	stack.add_child(help_actions)
	var close := _paper_action(tr("Anladım, devam et"))
	close.name = "WorkHelpClose"
	close.pressed.connect(func() -> void: help_overlay.hide())
	stack.add_child(close)
	help_overlay.hide()

func _show_help() -> void:
	if app_input_suspended: return
	if care_motion.busy:
		return
	help_heading.text = tr("Küçük bir ipucu")
	_clear(help_actions)
	if active_view == "game" and game.phase != GameState.PHASE_DELIVERY:
		RewardQuoteUi.add_chip(self, help_actions)
	if portrait_product_tray:
		var book := _button(tr("Leke Kitabı"), PAPER)
		book.name = "WorkBook"
		book.pressed.connect(func() -> void:
			help_overlay.hide()
			_open_book_page()
		)
		help_actions.add_child(book)
		var replay := _button(tr("Tarifi izle"), PAPER)
		replay.name = "DemoReplay"
		replay.pressed.connect(func() -> void: _open_demo(game.current_stain(), false))
		help_actions.add_child(replay)
		var chapters := _button(tr("Bölümler"), PAPER)
		chapters.name = "HelpChapterMap"
		chapters.pressed.connect(func() -> void:
			help_overlay.hide()
			_open_chapter_map()
		)
		help_actions.add_child(chapters)
	help_text.text = current_help if not current_help.is_empty() else tr("Kıyafete bak ve alttaki yönergeyi izle. Her seferinde tek bir adım yaparsın.")
	if portrait_product_tray:
		var stain: Dictionary = game.current_stain()
		help_text.text = "%s · %s\n%s\n\n%s" % [
			tr(stain.garment_kind), tr(stain.name),
			tr("Kumaş: %s") % tr(StainCatalog.FABRICS[stain.fabric].name), help_text.text,
		]
	if active_view == "game" and game.phase != GameState.PHASE_DELIVERY:
		help_text.text += "\n\n" + _work_objective_text()
	help_scroll.scroll_vertical = 0
	_layout_help()
	help_overlay.show()

# The card starts at the tallest size that fits and shrinks to its text once
# the text has wrapped; it stays hidden for that one frame.
func _layout_help() -> void:
	var viewport_size := get_viewport_rect().size
	help_card.custom_minimum_size.x = minf(viewport_size.x - 32.0, 520.0)
	help_scroll.custom_minimum_size.y = _help_max_height()
	help_actions.custom_minimum_size.x = help_card.custom_minimum_size.x - 32.0
	help_overlay.modulate.a = 0.0
	_fit_help.call_deferred()

func _help_max_height() -> float:
	# Screen margins, card padding, title, close button and gaps.
	return maxf(56.0, get_viewport_rect().size.y - 210.0 - help_actions.get_combined_minimum_size().y)

func _fit_help() -> void:
	await get_tree().process_frame
	if help_overlay.visible:
		help_scroll.custom_minimum_size.y = minf(_help_max_height(), help_text.get_combined_minimum_size().y)
	help_overlay.modulate.a = 1.0

func _task(title: String, instruction: String, explanation := "") -> void:
	if game.phase == GameState.PHASE_FORMULA and title == tr("Lekeye uygula") and not game.selected_product.is_empty():
		title = tr(GameState.PRODUCTS[game.selected_product].name)
		if instruction == tr("Uygula'ya dokun · 1 doz."):
			instruction = ""
	current_help = explanation if not explanation.is_empty() else instruction
	if portrait_product_tray:
		help_button = product_help_button
		return
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	task_actions.add_child(row)
	var heading_size := 15 if page_layout.short_wide else (18 if get_viewport_rect().size.y < 700 else 20)
	var heading := _wrapping_label(title, heading_size, INK)
	heading.add_theme_font_override("font", display_font)
	heading.name = "WorkTaskTitle"
	row.add_child(heading)
	help_button = _button("?", CARD)
	help_button.custom_minimum_size = Vector2.ONE * _ui_size(Design.TOUCH_MIN)
	help_button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	help_button.tooltip_text = tr("Bu adım nasıl yapılır?")
	help_button.pressed.connect(_show_help)
	row.add_child(help_button)
	var narrow_feel: bool = get_viewport_rect().size.x <= 360.0 and game.phase == GameState.PHASE_FEEL
	var show_instruction: bool = (not page_layout.tight_landscape and not narrow_feel) or instruction == tr("Süre temsili; beklemeden dokunabilirsin.")
	if not instruction.is_empty() and not show_instruction:
		current_help = instruction if current_help == instruction else instruction + "\n\n" + current_help
	if not instruction.is_empty() and show_instruction:
		var line := _wrapping_label(instruction, 12 if get_viewport_rect().size.y < 700 else 14, MUTED)
		line.name = "WorkInstruction"
		task_actions.add_child(line)

func _paper_heading(caption: String, font_size: int, alignment := HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var heading := _wrapping_label(caption, font_size, INK)
	heading.add_theme_font_override("font", display_font)
	heading.horizontal_alignment = alignment
	return heading

func _paper_section(parent: Node, caption := "") -> VBoxContainer:
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _paper_panel_style(12, 10))
	parent.add_child(card)
	var body := VBoxContainer.new()
	body.add_theme_constant_override("separation", 6)
	card.add_child(body)
	if not caption.is_empty():
		body.add_child(_paper_heading(caption, 17))
	return body

func _paper_segment(caption: String, selected: bool) -> Button:
	var button := _button(caption, PAPER)
	var fill := Design.SELECTION_PAPER if selected else TILE
	var edge := Design.SELECTION_EDGE if selected else TILE_EDGE
	_style_button(button, fill, INK, edge, Design.RADIUS_CONTROL, 8)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.accessibility_description = tr("Seçili") if selected else ""
	return button

func _paper_action(caption: String) -> Button:
	var button := _button(caption, APPLY_GREEN, PAPER)
	_style_button(button, APPLY_GREEN, PAPER, Design.SAGE_EDGE, 28, 12)
	button.add_theme_font_override("font", display_font)
	button.add_theme_font_size_override("font_size", _ui_size(16))
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return button

func _primary(label: String, action: Callable) -> Button:
	var button := _button(label, APPLY_GREEN, Color.WHITE)
	button.name = "WorkPrimary"
	_style_button(button, Design.SAGE_BUTTON if portrait_product_tray else APPLY_GREEN, PAPER, Design.SAGE_EDGE, 32)
	button.add_theme_font_override("font", display_font)
	button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	button.custom_minimum_size.y = _ui_size(48 if page_layout.compact_height else 52)
	button.add_theme_font_size_override("font_size", _ui_size(16))
	button.pressed.connect(action)
	task_actions.add_child(button)
	return button

func _build_life_badge(parent: Control) -> void:
	var button := _button("",PAPER)
	hearts_pill = button
	button.name = "LifeStatus"
	for state in ["normal","hover","pressed"]:
		button.add_theme_stylebox_override(state,_panel_style(PAPER,18,TILE_EDGE,1,8,5))
	button.add_theme_stylebox_override("focus",_panel_style(Color.TRANSPARENT,18,GOLD,2,0,0))
	button.pressed.connect(_open_life_details)
	parent.add_child(button)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",8)
	button.add_child(row)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8
	row.offset_right = -8
	row.offset_top = 5
	row.offset_bottom = -5
	var heart := Control.new()
	heart.custom_minimum_size = Vector2(36,36)
	heart.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(heart)
	var icon := UiIcon.new("heart",RED,36)
	heart.add_child(icon)
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hearts_label = _small_label("",18,Color.WHITE,true)
	hearts_label.name = "LifeCount"
	hearts_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hearts_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	heart.add_child(hearts_label)
	hearts_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hearts_label.offset_top = 4
	hearts_label.offset_bottom = 4
	var info := VBoxContainer.new()
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_theme_constant_override("separation",3)
	row.add_child(info)
	var timing := HBoxContainer.new()
	timing.add_theme_constant_override("separation",4)
	info.add_child(timing)
	life_clock = UiIcon.new("timer",MUTED,14)
	life_clock.name = "LifeClock"
	timing.add_child(life_clock)
	life_countdown = _small_label("",14,INK,true)
	life_countdown.name = "LifeCountdown"
	timing.add_child(life_countdown)
	life_progress = ProgressBar.new()
	life_progress.name = "LifeRefillProgress"
	life_progress.custom_minimum_size.y = 3
	life_progress.show_percentage = false
	life_progress.max_value = EconomyRules.LIFE_REGEN_SECONDS
	life_progress.add_theme_stylebox_override("background",_panel_style(Color("#e9dfd8"),2,Color.TRANSPARENT,0,0,0))
	life_progress.add_theme_stylebox_override("fill",_panel_style(GREEN,2,Color.TRANSPARENT,0,0,0))
	info.add_child(life_progress)
	row.minimum_size_changed.connect(func() -> void:
		button.custom_minimum_size = row.get_combined_minimum_size()+Vector2(16,10)
		button.custom_minimum_size.y = maxf(50,button.custom_minimum_size.y))
	_ignore_mouse(row)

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
	if care_motion != null:
		care_motion.cancel()
	if OS.has_feature("mobile"):
		var window := get_window()
		var short_side := minf(window.size.x, window.size.y)
		var density := DisplayServer.screen_get_scale(window.current_screen)
		var scale_factor := clampf(density, 1.0, maxf(1.0, short_side / 320.0))
		if not is_equal_approx(window.content_scale_factor, scale_factor):
			window.content_scale_factor = scale_factor
	var viewport_size := get_viewport_rect().size
	var safe: Dictionary = Responsive.mobile_safe_insets(viewport_size)
	page_layout = Responsive.metrics(viewport_size, safe)
	theme.default_font_size = _ui_size(15)
	title_label.add_theme_font_size_override("font_size", _ui_size(15 if viewport_size.x < 360.0 else 18))
	_layout_shell()
	work_area.vertical = not page_layout.wide
	_layout_task_dock()
	task_dock.add_theme_stylebox_override("panel", _paper_panel_style(16, 10 if page_layout.compact_height else 14))
	task_actions.add_theme_constant_override("separation", 6 if page_layout.compact_height else 10)
	if demo_overlay != null and demo_overlay.visible:
		_layout_demo()
	if help_overlay != null and help_overlay.visible:
		_layout_help()
	if modal_overlay != null and modal_overlay.visible:
		_fit_modal_to_screen()
	if is_node_ready():
		_queue_render()

func _layout_shell() -> void:
	var viewport_size := get_viewport_rect().size
	var safe := Responsive.mobile_safe_insets(viewport_size)
	var gutter := roundi(page_layout.gutter)
	var vertical_gutter := roundi(page_layout.vertical_gutter)
	var bottom_gutter := vertical_gutter
	if portrait_product_tray:
		gutter = maxi(6, roundi(viewport_size.x * 0.018))
		vertical_gutter = maxi(8, roundi(viewport_size.y * 0.015))
		bottom_gutter = roundi(viewport_size.y * 0.026)
	shell_margin.add_theme_constant_override("margin_left", gutter + roundi(safe.left))
	shell_margin.add_theme_constant_override("margin_right", gutter + roundi(safe.right))
	shell_margin.add_theme_constant_override("margin_top", vertical_gutter + roundi(safe.top))
	shell_margin.add_theme_constant_override("margin_bottom", bottom_gutter + roundi(safe.bottom))
	var width: float = viewport_size.x - 2 * gutter - roundf(safe.left) - roundf(safe.right)
	root_layout.custom_minimum_size.x = width if portrait_product_tray else page_layout.content_width
	root_layout.add_theme_constant_override("separation", 3 if portrait_product_tray else (7 if page_layout.compact_height else 10))
	work_area.add_theme_constant_override("separation", 8 if portrait_product_tray else int(page_layout.work_gap))

func _uses_portrait_product_tray() -> bool:
	var viewport_size := get_viewport_rect().size
	if active_view != "game" or game.phase != GameState.PHASE_FORMULA or page_layout.wide or viewport_size.y < 540.0 or not game.save_warning.is_empty():
		return false
	if game.stain_step not in [GameState.STAIN_PRODUCT_ONE, GameState.STAIN_PRODUCT_TWO]:
		return false
	var stain: Dictionary = game.current_stain()
	var needed: String = stain.get("product_one" if game.stain_step == GameState.STAIN_PRODUCT_ONE else "product_two", "")
	if game.stock.get(needed, 0) <= 0 or game.formula_product_options().size() != 2:
		return false
	var quote: Dictionary = game.order_material_quote()
	for item in quote.items:
		if item.product_id == needed and int(item.missing) > 0:
			return false
	return true

func _layout_task_dock() -> void:
	task_dock.custom_minimum_size.x = page_layout.task_dock_width
	task_dock.size_flags_horizontal = Control.SIZE_FILL if page_layout.wide else Control.SIZE_EXPAND_FILL
	task_dock.size_flags_vertical = Control.SIZE_SHRINK_CENTER if page_layout.wide else Control.SIZE_FILL

func _schedule_compact_scene_fit() -> void:
	if compact_scene_fit_pending or not is_instance_valid(compact_scene) or not page_layout.compact_work:
		return
	compact_scene_fit_pending = true
	get_tree().process_frame.connect(_fit_compact_scene, CONNECT_ONE_SHOT)

func _fit_compact_scene() -> void:
	compact_scene_fit_pending = false
	if not is_instance_valid(compact_scene) or active_view != "game" or not page_layout.compact_work or care_motion.busy:
		return
	var viewport := content.get_parent() as ScrollContainer
	var scene_minimum := compact_scene.custom_minimum_size.y
	var other_height := content.get_combined_minimum_size().y - scene_minimum
	# Only shrink within this render. A fresh layout restores the art size.
	var fitted := maxf(52.0, floorf(viewport.size.y - other_height))
	if fitted < scene_minimum:
		compact_scene.custom_minimum_size.y = fitted

# Button handlers must not free their own button mid-signal, so game changes render on the next idle frame.
func _on_work_state_changed() -> void:
	# Invalidate before the deferred render, including changes from purchases,
	# clocks or loading which did not originate from a work control.
	action_generation += 1
	_queue_render()

func _queue_render() -> void:
	if care_motion != null and care_motion.busy:
		return
	if render_queued:
		return
	render_queued = true
	_flush_render.call_deferred()

func _flush_render() -> void:
	render_queued = false
	_render()

func _render() -> void:
	if care_motion != null and care_motion.busy:
		return
	if not _view_unlocked(active_view):
		active_view = "game"
	action_generation += 1
	_sync_hint_state()
	if is_instance_valid(home_title_card):
		home_title_card.queue_free()
	home_title_card = null
	_clear(content)
	_clear(task_actions)
	compact_scene = null
	content.add_theme_constant_override("separation", 4 if active_view == "game" and page_layout.compact_work else 12)
	task_actions.alignment = BoxContainer.ALIGNMENT_BEGIN
	task_actions.add_theme_constant_override("separation", _ui_size(5 if page_layout.short_wide else (4 if get_viewport_rect().size.y < 450 else 9)))
	current_art = null
	current_texture = null
	active_station = null
	countdowns.clear()
	current_help = ""
	var screen_key: String = active_view + ":" + game.phase + ":" + str(game.stain_step)
	if screen_key != last_screen_key:
		(content.get_parent() as ScrollContainer).scroll_vertical = 0
		product_page = -1
		help_overlay.hide()
		last_screen_key = screen_key
	# The recipe film belongs to the screen that opened it.
	if demo_overlay.visible and (active_view != demo_origin or (active_view == "game" and game.phase != GameState.PHASE_FORMULA)):
		_close_demo()
	portrait_product_tray = _uses_portrait_product_tray()
	var work_scroll := content.get_parent() as ScrollContainer
	work_scroll.clip_contents = not portrait_product_tray
	_layout_shell()
	backdrop.room = "product_tray" if portrait_product_tray else (game.phase if active_view == "game" else active_view)
	if active_view == "game" and game.phase == GameState.PHASE_WASH and side_care_open and not game.current_side_stain().is_empty():
		backdrop.room = GameState.PHASE_FORMULA
	if game.phase != GameState.PHASE_WASH:
		side_care_open = false
	# The approved home composition starts directly below the status bar. Centering
	# its room inside the remaining scroll height pushed the logo halfway down the
	# window on tall phones and made the whole screen look vertically detached.
	content.alignment = BoxContainer.ALIGNMENT_CENTER if active_view == "game" and game.phase != GameState.PHASE_DELIVERY else BoxContainer.ALIGNMENT_BEGIN
	_layout_task_dock()
	task_dock.visible = active_view in ["home", "game"]
	if task_dock.visible:
		var compact_dock: bool = active_view == "game" and page_layout.compact_work
		task_dock.add_theme_stylebox_override("panel", _paper_panel_style(10 if compact_dock else 16, 6 if compact_dock else (8 if get_viewport_rect().size.y < 700 else 14)))
		task_dock.custom_minimum_size.y = 0
		if portrait_product_tray:
			var extent := get_viewport_rect().size
			task_dock.add_theme_stylebox_override("panel", _paper_panel_style(roundi(extent.x * 0.035), roundi(extent.y * 0.021)))
			task_actions.add_theme_constant_override("separation", maxi(9, roundi(extent.y * 0.020)))
	coins_label.text = str(game.coins)
	coins_label.accessibility_name = tr("%d altın") % game.coins
	_update_life_header()
	# Match the reference hierarchy on portrait home screens: life/status at the
	# left, currency and settings at the right, with breathing room in between.
	var top_bar := hearts_pill.get_parent()
	# Care uses compact progress in the status flow; other portrait views
	# retain the full chapter row. HFlow can wrap at larger accessibility sizes.
	var wide_header: bool = page_layout.wide
	var care_workspace: bool = active_view == "game" and game.phase in [GameState.PHASE_FEEL, GameState.PHASE_FORMULA, GameState.PHASE_PREPARE]
	var compact_header := active_view == "game" and not wide_header and get_viewport_rect().size.x <= 360.0
	var chapter_parent: Node = top_bar if active_view == "game" else root_layout
	if chapter_button.get_parent() != chapter_parent:
		chapter_button.reparent(chapter_parent, false)
		if chapter_parent == root_layout:
			root_layout.move_child(chapter_button, 2)
	chapter_button.size_flags_horizontal = Control.SIZE_FILL if wide_header else Control.SIZE_EXPAND_FILL
	chapter_button.custom_minimum_size.x = 64 if compact_header else (_ui_size(76) if care_workspace or wide_header else 0)
	chapter_button.autowrap_mode = TextServer.AUTOWRAP_OFF if compact_header or wide_header else TextServer.AUTOWRAP_WORD_SMART
	chapter_button.add_theme_font_size_override("font_size", _ui_size(12))
	for state in ["normal", "hover", "pressed", "disabled"]:
		var chapter_style := chapter_button.get_theme_stylebox(state)
		var inset := _ui_size(4 if compact_header else (10 if wide_header else 14))
		chapter_style.content_margin_left = inset
		chapter_style.content_margin_right = inset
	var portrait_home := active_view == "home" and not wide_header
	_clear(home_brand_slot)
	home_brand_slot.visible = active_view == "home" and wide_header
	top_bar.move_child(hearts_pill, 0 if portrait_home else 4)
	product_help_button.visible = portrait_product_tray
	product_help_button.tooltip_text = tr("Bu adım nasıl yapılır?")
	product_help_button.accessibility_name = product_help_button.tooltip_text
	var side := maxi(48, roundi(get_viewport_rect().size.x * 0.119)) if portrait_product_tray else _ui_size(48)
	back_button.custom_minimum_size = Vector2(side, maxi(48, side - 4))
	if wide_header:
		back_button.custom_minimum_size.y = side
	settings_button.custom_minimum_size = Vector2.ONE * _ui_size(48)
	product_help_button.custom_minimum_size = back_button.custom_minimum_size
	hearts_pill.visible = not portrait_product_tray
	coins_label.get_parent().get_parent().visible = not portrait_product_tray
	back_button.visible = active_view != "home"
	back_button.name = "ChapterAll" if active_view == "chapters" and selected_chapter >= 0 else "NavigationBack"
	back_button.tooltip_text = tr("Geri")
	back_button.accessibility_name = tr("Geri")
	settings_button.tooltip_text = tr("Ayarlar")
	settings_button.accessibility_name = tr("Ayarlar")
	settings_button.visible = active_view in NavigationUi.ROOTS or active_view in ["closet","room","store"]
	dev_button.visible = dev_tools_enabled and active_view not in ["home", "dev"] and not settings.dev_button_hidden
	if active_view != "dev":
		dev_reset_armed = false
	chapter_button.visible = active_view == "game" and game.phase != GameState.PHASE_DELIVERY and not portrait_product_tray
	var progress: Dictionary = game.chapter_summary(settings.language)
	chapter_button.accessibility_name = tr("Bölümler · %d · %d/%d") % [progress.index + 1, progress.completed, progress.total]
	chapter_button.text = "%d · %d/%d" % [progress.index + 1, progress.completed, progress.total] if active_view == "game" else chapter_button.accessibility_name
	title_label.visible = active_view not in ["home","game"] and not (active_view == "closet" and not selected_closet_product.is_empty())
	chapter_button.tooltip_text = tr("Bütün bölümleri ve hedefleri gör")
	journey_row.visible = active_view == "game" and not portrait_product_tray and game.phase != GameState.PHASE_DELIVERY and game.phase != GameState.PHASE_FOLD
	feedback_panel.visible = active_view != "home" and not (active_view == "game" and game.phase == GameState.PHASE_DELIVERY) and Time.get_ticks_msec() < feedback_until
	_render_nav()
	_render_feedback()
	if not game.save_warning.is_empty():
		var notice := PanelContainer.new()
		notice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		notice.add_theme_stylebox_override("panel", _panel_style(PAPER, 12, RED, 1, 10, 8))
		notice.add_child(_wrapping_label(tr(game.save_warning), 13, RED))
		if active_view == "home":
			task_actions.add_child(notice)
		else:
			content.add_child(notice)
	if active_view != "game":
		title_label.text = "" if active_view == "home" else tr(VIEW_TITLES.get(active_view, "Little Laundry"))
		match active_view:
			"home":
				_render_home()
			"workshop":
				NavigationUi.workshop(self)
			"chapters":
				ChapterMapUi.render(self)
			"atlas":
				_render_atlas()
			"closet":
				_render_closet()
			"room":
				_render_room()
			"decor":
				WorkshopDecorUi.render(self)
			"store":
				_render_store()
			"settings":
				_render_settings()
			"dev":
				_render_dev()
		_style_scene_text(content)
		return
	title_label.text = tr(PHASE_TITLES.get(game.phase, "Little Laundry"))
	_render_journey()
	match game.phase:
		GameState.PHASE_FEEL:
			_render_feel()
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
	_style_scene_text(content)
	_style_scene_text(journey_row)
	_schedule_compact_scene_fit()
	OrderGoalUi.show_offer(self)

func _clear(container: Node) -> void:
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

func _render_nav() -> void:
	NavigationUi.render(self)

func _navigate_tab(view_id: String) -> void:
	if modal_overlay.visible: return
	if view_id == "atlas": book_origin = "home"
	if view_id in NavigationUi.ROOTS: store_focus_product = ""
	_set_active_view(view_id)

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
	if not journey_row.visible:
		return
	var current := WorkFlowUi.stage(game.phase)
	var titles := [tr("Bakım"), tr("Makine"), tr("Teslim")]
	var label := _small_label(titles[current], 12, INK, true)
	label.name = "WorkStage_%d" % current
	journey_row.add_child(label)

func _set_active_view(view_id: String) -> void:
	if app_input_suspended: return
	if care_motion.busy or view_transitioning or not _view_unlocked(view_id):
		return
	if view_id == active_view:
		_queue_render()
		return
	if view_id == "settings": settings_origin = active_view
	if view_id == "store" and store_focus_product.is_empty(): store_origin = "workshop"
	view_transitioning = true
	var fade_out := create_tween()
	fade_out.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	fade_out.tween_property(content, "modulate:a", 0.0, Design.MOTION_QUICK * (0.6 if settings.reduced_motion else 1.0))
	fade_out.tween_callback(_finish_view_swap.bind(view_id))

func _open_chapter_map() -> void:
	chapter_map_origin = active_view if active_view in ["home", "game"] else "home"
	selected_chapter = -1
	_set_active_view("chapters")

func _select_chapter(index: int) -> void:
	selected_chapter = index
	(content.get_parent() as ScrollContainer).scroll_vertical = 0
	_queue_render()

func _navigate_back() -> void:
	if app_input_suspended: return
	if active_view == "game" and Time.get_ticks_msec() < work_action_ready_at: return
	if active_view == "chapters":
		if selected_chapter >= 0: _select_chapter(-1)
		else: _set_active_view(chapter_map_origin)
	elif active_view == "closet" and not selected_closet_product.is_empty():
		_select_closet_product("")
	elif active_view == "atlas" and not selected_book_stain.is_empty():
		_select_book_stain("")
	elif active_view == "atlas" and not selected_care_card.is_empty():
		_select_care_card("")
	elif active_view == "settings": _set_active_view(settings_origin)
	elif active_view == "atlas": _set_active_view(book_origin)
	elif active_view == "store": _set_active_view(store_origin)
	elif active_view in ["closet","room","decor"]: _set_active_view("workshop")
	else: _set_active_view("home")

func _finish_view_swap(view_id: String) -> void:
	active_view = view_id
	feedback_until = 0
	match view_id:
		"home":
			game.feedback = tr("Çamaşırhane hazır. Aktif siparişine istediğin zaman dönebilirsin.")
		"room":
			game.feedback = tr("Yeni alanlar açtıkça aynı anda daha çok iş yaparsın.")
		"atlas":
			game.feedback = tr("Öğrendiğin tarifler burada.")
		"closet":
			game.feedback = tr("Her üründen rafta en fazla %d paket bulunur.") % game.shelf_packs()
		"store":
			game.feedback = tr("Raflarını ve altınını buradan tamamlayabilirsin.")
		"settings":
			game.feedback = tr("Ayarlar bu cihazda saklanır.")
		"dev":
			game.feedback = "Geliştirici alanı: değişiklikler hemen uygulanır."
		_:
			game.feedback = tr("Siparişe kaldığın yerden devam et.")
	_render()
	content.modulate.a = 0.0
	var fade_in := create_tween()
	fade_in.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	fade_in.tween_property(content, "modulate:a", 1.0, Design.MOTION_STANDARD * (0.6 if settings.reduced_motion else 1.0))
	fade_in.tween_callback(func() -> void: view_transitioning = false)

func _view_unlocked(view_id: String) -> bool:
	if view_id in ["home","workshop","atlas","chapters","closet","decor","store"]:
		return true
	if view_id == "dev":
		return dev_tools_enabled
	if view_id == "store" and game.store_revealed:
		return true
	if game.permanent_unlocks.features.has(view_id):
		return true
	# The home tile opens with the first cleaned stain; the book button on the
	# care screen works from the very first order.
	return ProgressionRules.feature_unlocked(view_id, game.completed_orders, game.discovered_stains.size())

func _save_progress() -> void:
	if not preview_mode:
		var warning: String = game.save_warning
		SaveData.save_to_disk(game)
		if warning != game.save_warning:
			_queue_render()

func _on_feedback_event(success: bool, intensity: String) -> void:
	feedback_until = 0 if success else Time.get_ticks_msec() + 4500
	feedback_tone = "good" if success else "bad"
	toned_feedback = game.feedback
	if not success and active_view == "game":
		_sync_hint_state()
		hint_misses += 1
	if intensity == "celebrate" and care_motion.busy and current_art is FoldCloth:
		care_motion.finished.connect(func() -> void:
			if active_view != "game" or app_input_suspended:
				return
			_play_feedback(success, intensity, feedback_panel)
		, CONNECT_ONE_SHOT)
	else:
		_play_feedback(success, intensity, feedback_panel)
	_queue_render()

func _play_feedback(success: bool, intensity: String, target: Control = null) -> void:
	if app_input_suspended:
		return
	feedback_fx.reduced_motion = settings.reduced_motion
	feedback_fx.play(success, intensity, target, self)

# Losing a life should be felt: the heart counter flashes and shakes, and a
# small "-1" drops from it.
func _on_life_lost() -> void:
	if not is_instance_valid(hearts_pill) or not hearts_pill.is_inside_tree():
		return
	hearts_label.text = str(game.hearts)
	if settings.reduced_motion:
		return
	hearts_pill.pivot_offset = hearts_pill.size * 0.5
	hearts_pill.modulate = Color(1.0, 0.62, 0.56)
	var shake := create_tween()
	shake.tween_property(hearts_pill, "scale", Vector2.ONE * 1.22, 0.08)
	for swing in [0.16, -0.14, 0.09, -0.05]:
		shake.tween_property(hearts_pill, "rotation", swing, 0.06)
	shake.tween_property(hearts_pill, "rotation", 0.0, 0.06)
	shake.parallel().tween_property(hearts_pill, "scale", Vector2.ONE, 0.18)
	shake.parallel().tween_property(hearts_pill, "modulate", Color.WHITE, 0.5)
	var minus := HBoxContainer.new()
	minus.top_level = true
	minus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	minus.add_theme_constant_override("separation", 3)
	minus.add_child(UiIcon.new("heart", RED, 14))
	minus.add_child(_small_label("-1", 16, RED, true))
	add_child(minus)
	var start := hearts_pill.global_position + Vector2(hearts_pill.size.x * 0.3, hearts_pill.size.y + 2)
	minus.global_position = start
	var drop := create_tween().set_parallel()
	drop.tween_property(minus, "global_position:y", start.y + 30, 0.9).set_ease(Tween.EASE_OUT)
	drop.tween_property(minus, "modulate:a", 0.0, 0.9).set_delay(0.3)
	drop.chain().tween_callback(minus.queue_free)

func _update_life_header() -> void:
	hearts_label.text = str(game.hearts)
	hearts_label.accessibility_name = tr("Can: %d/%d") % [game.hearts,EconomyRules.MAX_LIVES]
	life_countdown.visible = true
	life_clock.visible = game.hearts < EconomyRules.MAX_LIVES
	life_progress.visible = life_clock.visible
	if game.hearts < EconomyRules.MAX_LIVES:
		var duration := _format_duration(game.seconds_until_next_life())
		life_countdown.text = duration
		life_countdown.accessibility_name = tr("Can yenilenmesi: %s") % duration
		life_progress.value = EconomyRules.LIFE_REGEN_SECONDS-game.seconds_until_next_life()
	else:
		life_countdown.text = tr("Dolu")
		life_countdown.accessibility_name = tr("Canların dolu")
	hearts_pill.accessibility_name = hearts_label.accessibility_name+" · "+life_countdown.accessibility_name

func _open_life_details() -> void:
	if app_input_suspended: return
	_open_modal(tr("Canlar")+" · %d/%d" % [game.hearts,EconomyRules.MAX_LIVES])
	life_sheet_open = true
	life_sheet_count = game.hearts
	life_detail_timer = null
	life_detail_progress = null
	var details := _paper_section(modal_stack)
	var hearts := HBoxContainer.new()
	hearts.name = "LifeDetailsHearts"
	hearts.alignment = BoxContainer.ALIGNMENT_CENTER
	hearts.add_theme_constant_override("separation",12)
	for index in range(EconomyRules.MAX_LIVES):
		var icon := UiIcon.new("heart",RED if index < game.hearts else Color("#d2c8c4"),28)
		icon.name = "LifeSlot_%d" % index
		hearts.add_child(icon)
	details.add_child(hearts)
	var status := _wrapping_label(tr("Canların dolu") if game.hearts == EconomyRules.MAX_LIVES else (tr("Oynamaya hazırsın.") if game.hearts > 0 else tr("Bir can geldiğinde devam edebilirsin.")),18,INK)
	status.name = "LifeDetailsStatus"
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	details.add_child(status)
	if game.hearts < EconomyRules.MAX_LIVES:
		var caption := _small_label(tr("Yenilenme"),13,MUTED,false)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		details.add_child(caption)
		life_detail_timer = _paper_heading("", 38, HORIZONTAL_ALIGNMENT_CENTER)
		life_detail_timer.name = "LifeDetailsTimer"
		details.add_child(life_detail_timer)
		life_detail_progress = _progress_bar(0.0, Design.GREEN)
		life_detail_progress.name = "LifeDetailsProgress"
		life_detail_progress.max_value = EconomyRules.LIFE_REGEN_SECONDS
		details.add_child(life_detail_progress)
		_update_life_details_clock()
	modal_stack.add_child(_wrapping_label(tr("Her 30 dakikada 1 can yenilenir."),13,MUTED))
	var close := _paper_action(tr("Tamam"))
	close.name = "LifeDetailsClose"
	close.pressed.connect(func() -> void: modal_overlay.hide())
	modal_stack.add_child(close)

func _update_life_details_clock() -> void:
	var seconds: int = game.seconds_until_next_life()
	life_detail_timer.text = _format_duration(seconds)
	life_detail_timer.accessibility_name = tr("Can yenilenmesi: %s") % life_detail_timer.text
	life_detail_progress.value = EconomyRules.LIFE_REGEN_SECONDS - seconds

func _on_runtime_tick() -> void:
	game.refresh_time()
	_update_life_header()
	if life_sheet_open and modal_overlay.visible:
		if life_sheet_count != game.hearts: _open_life_details()
		elif is_instance_valid(life_detail_timer):
			_update_life_details_clock()
	if paid_sheet_open and modal_overlay.visible and paid_was_running != game.paid_care_running():
		_open_paid_care()
	if recovery_sheet_open and modal_overlay.visible and recovery_was_available != game.recovery_available():
		_open_recovery_job()
	var now := int(Time.get_unix_time_from_system())
	for entry in countdowns:
		if is_instance_valid(entry.label):
			entry.label.text = entry.prefix + _format_duration(maxi(0, entry.ends_at - now))
	if Time.get_ticks_msec() >= feedback_until:
		feedback_panel.hide()
	if active_view == "store":
		var ad := content.find_child("GoldAdOffer", true, false) as Button
		if ad != null:
			ad.disabled = not game.can_claim_rewarded_ad("gold_reward")
	_update_mock_ad()

func _on_monetization_unavailable(message: String) -> void:
	if not catalog_gold_target.is_empty():
		_return_to_catalog_item(message)
		return
	game.feedback = message
	feedback_until = Time.get_ticks_msec() + 4500
	_queue_render()

# --- Home / resume ----------------------------------------------------------

func _render_home() -> void:
	var layout := page_layout
	var first := _order_is_untouched()
	var narrow_portrait: bool = not layout.wide and get_viewport_rect().size.x <= 360.0
	# Every home control belongs to a container. Room art is the only free layer;
	# actions never anchor into the independently scrolling illustration.
	var room := HomeRoom.new()
	room.name = "HomeRoom"
	room.custom_minimum_size.y = layout.home_room_height
	room.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	room.size_flags_vertical = Control.SIZE_EXPAND_FILL
	room.washing = game.phase == GameState.PHASE_WASH and not game.wash_queue.jobs_for_order(game.completed_orders).is_empty()
	room.cat_cushion = game.has_equipment("cat_cushion")
	room.decor_id = game.workshop_decor().placed
	room.motion_enabled = not settings.reduced_motion
	content.add_child(room)
	var title_card := PanelContainer.new()
	title_card.name = "HomeTitleCard"
	title_card.tooltip_text = tr("Biraz özen, biraz huzur.")
	if home_brand_slot.visible:
		title_card.add_theme_stylebox_override("panel", _paper_title_style(16, 4 if layout.tight_landscape else 6))
		home_brand_slot.add_child(title_card)
	else:
		title_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		title_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
		var title_width := 180.0 if layout.compact_height else 210.0
		title_card.offset_left = -title_width * 0.5
		title_card.offset_right = title_width * 0.5
		title_card.offset_top = 8
		title_card.add_theme_stylebox_override("panel", _paper_title_style(16, 10))
		room.add_child(title_card)
		title_card.resized.connect(room.queue_redraw)
	var title_stack := VBoxContainer.new()
	title_stack.add_theme_constant_override("separation", 0)
	title_card.add_child(title_stack)
	var brand := _small_label("Little Laundry", 17 if layout.tight_landscape else (22 if layout.compact_height else 26), TITLE_BG, true)
	brand.add_theme_font_override("font", display_font)
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_stack.add_child(brand)

	# A quiet, opaque surface keeps live text readable over the room illustration.
	task_dock.custom_minimum_size.y = 0
	task_dock.add_theme_stylebox_override("panel", _paper_panel_style(16, 8 if layout.short_wide or narrow_portrait else 14))
	task_actions.add_theme_constant_override("separation", 5 if layout.short_wide else (6 if narrow_portrait else 8))
	var waiting: bool = game.phase == GameState.PHASE_DELIVERY and game.hearts <= 0
	var heading_size := 14 if layout.short_wide else (15 if narrow_portrait else 17)
	var heading := _wrapping_label(tr("Canın yenileniyor") if waiting else (tr("İlk sepetin hazır") if first else _home_headline()), heading_size, TITLE_BG)
	heading.name = "HomeResumeHeading"
	heading.add_theme_font_override("font", display_font)
	var summary_parent: Node = content if layout.wide else task_actions
	if layout.short_wide:
		content.add_theme_constant_override("separation", 4)
		var summary_card := PanelContainer.new()
		summary_card.add_theme_stylebox_override("panel", _paper_panel_style(6 if layout.tight_landscape else 10, 4))
		content.add_child(summary_card)
		content.move_child(summary_card, room.get_index())
		var summary := VBoxContainer.new()
		summary.add_theme_constant_override("separation", 2)
		summary_card.add_child(summary)
		summary_parent = summary
	summary_parent.add_child(heading)
	var note := _home_order_status() if game.phase == GameState.PHASE_DELIVERY else RewardQuoteUi.summary(self)
	if game.phase == GameState.PHASE_WASH:
		note = _home_timing_text()
	if game.phase == GameState.PHASE_DELIVERY:
		note = tr("Bir can geldiğinde devam edebilirsin.") if waiting else tr("Sıradaki sepet hazır.")
	var status := _wrapping_label(note, 10 if layout.tight_landscape else (11 if layout.short_wide else 12), MUTED)
	status.name = "HomeResumeStatus"
	summary_parent.add_child(status)
	OrderGoalUi.add_summary(self, summary_parent)
	var start_label := tr("Can bekleniyor") if waiting else (tr("Oynamaya başla") if first else (tr("Kaldığın yerden devam et") if game.phase == GameState.PHASE_DELIVERY else tr("Devam et")))
	var start := _primary(start_label, _resume_from_home.bind(game.order_job_id,action_generation))
	start.disabled = waiting or game.save_blocked
	start.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	start.name = "HomeStart"
	var shortcuts := HBoxContainer.new()
	shortcuts.name = "HomeShortcuts"
	shortcuts.add_theme_constant_override("separation", 8)
	task_actions.add_child(shortcuts)
	var chapter: Dictionary = game.chapter_summary(settings.language)
	var chapter_cta := _button("", SAGE_LIGHT)
	chapter_cta.name = "HomeChapterCTA"
	chapter_cta.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var shortcut_height := _ui_size(48 if layout.short_wide else 60)
	chapter_cta.custom_minimum_size.y = shortcut_height
	_style_button(chapter_cta, SAGE_LIGHT, INK, Design.GREEN, 12)
	chapter_cta.tooltip_text = tr("Bütün bölümleri ve hedefleri gör")
	chapter_cta.pressed.connect(_open_chapter_map)
	shortcuts.add_child(chapter_cta)
	var chapter_row := HBoxContainer.new()
	chapter_row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	chapter_row.offset_left = 10
	chapter_row.offset_right = -10
	chapter_row.offset_top = 6
	chapter_row.offset_bottom = -6
	chapter_row.add_theme_constant_override("separation", 8)
	chapter_cta.add_child(chapter_row)
	chapter_row.add_child(UiIcon.new("star", TITLE_BG, 20))
	var chapter_copy := VBoxContainer.new()
	chapter_copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chapter_copy.alignment = BoxContainer.ALIGNMENT_CENTER
	chapter_copy.add_theme_constant_override("separation", 0)
	chapter_row.add_child(chapter_copy)
	var chapter_title := _wrapping_label(tr("Bölümler"), 16, TITLE_BG)
	chapter_title.autowrap_mode = TextServer.AUTOWRAP_WORD
	chapter_copy.add_child(chapter_title)
	chapter_copy.add_child(_wrapping_label("%d · %d/%d" % [chapter.index + 1, chapter.completed, chapter.total], 12, MUTED))
	_ignore_mouse(chapter_row)
	chapter_row.minimum_size_changed.connect(func() -> void:
		var chapter_word_width := chapter_title.get_theme_font("font").get_string_size(chapter_title.text,HORIZONTAL_ALIGNMENT_LEFT,-1,chapter_title.get_theme_font_size("font_size")).x
		chapter_cta.custom_minimum_size = Vector2(maxf(chapter_row.get_combined_minimum_size().x + 20,chapter_word_width + 48), maxf(shortcut_height, chapter_row.get_combined_minimum_size().y + 12))
		if layout.wide:
			chapter_cta.size_flags_stretch_ratio = chapter_cta.custom_minimum_size.x)
	if not game.order_material_quote().items.is_empty() or not game.upcoming_chapter_material_quote().is_empty():
		var materials := _button(tr("Stok"), PAPER)
		_style_button(materials, PAPER, INK, Color.TRANSPARENT, 14, 6)
		materials.accessibility_name = tr("Malzemeler")
		materials.name = "HomeMaterials"
		materials.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if layout.wide:
			materials.custom_minimum_size.x = _ui_size(64)
			materials.size_flags_stretch_ratio = materials.get_combined_minimum_size().x
		materials.disabled = game.save_blocked
		materials.tooltip_text = tr("Bu sepetin doz planını gör")
		materials.pressed.connect(_open_home_materials_plan)
		shortcuts.add_child(materials)

func _resume_from_home(job_id: String, generation: int) -> void:
	if app_input_suspended or game.save_blocked or active_view != "home" or view_transitioning or care_motion.busy or modal_overlay.visible or help_overlay.visible or demo_overlay.visible: return
	if game.order_job_id != job_id or action_generation != generation: return
	game.refresh_time()
	if game.phase == GameState.PHASE_DELIVERY and game.hearts <= 0: return
	action_generation += 1
	# A new chapter announcement still gets its own result screen once.
	# A previously acknowledged receipt must not be the home resume destination.
	if game.phase == GameState.PHASE_DELIVERY and game.pending_chapter_notice().is_empty() and game.save_extensions.get("life_wait_delivery_v1","") == job_id:
		if not game.reset(): return
		game.save_extensions.erase("life_wait_delivery_v1")
		game.save_requested.emit()
	_set_active_view("game")

func _open_home_materials_plan(show_upcoming: bool = false) -> void:
	if game.save_blocked: return
	_open_modal(tr("Sepet malzeme planı"))
	var upcoming: Dictionary = game.upcoming_chapter_material_quote(settings.language)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	var current := _paper_segment(tr("Bu iş"), not show_upcoming)
	current.name = "MaterialPlanCurrent"
	current.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	current.pressed.connect(_open_home_materials_plan.bind(false))
	tabs.add_child(current)
	var next := _paper_segment(tr("Bölüm planı"), show_upcoming)
	next.name = "MaterialPlanUpcoming"
	next.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	next.disabled = upcoming.is_empty()
	next.pressed.connect(_open_home_materials_plan.bind(true))
	tabs.add_child(next)
	modal_stack.add_child(tabs)
	if show_upcoming and not upcoming.is_empty():
		_render_upcoming_materials(upcoming)
		return
	var quote: Dictionary = game.order_material_quote()
	for item in quote.items:
		var product_id: String = item.product_id
		var product: Dictionary = GameState.PRODUCTS[product_id]
		var row := _material_plan_row(product_id)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.add_child(_paper_heading(tr(product.name), 15))
		copy.add_child(_wrapping_label(tr("Gereken: %d · Rafta: %d doz") % [item.needed, item.stock], 12, MUTED))
		row.add_child(copy)
		if int(item.missing) > 0:
			copy.add_child(_wrapping_label(tr("Eksik: %d doz · %d paket") % [item.missing, item.packs], 12, RED))
			var buy := _button(tr("%d altın") % int(product.price), HONEY_LIGHT)
			_style_button(buy, HONEY_LIGHT, INK, Color.TRANSPARENT, 14, 6)
			buy.accessibility_name = tr("Al · %d altın") % int(product.price)
			buy.tooltip_text = buy.accessibility_name
			buy.name = "MaterialPlanBuy_" + product_id
			buy.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			buy.custom_minimum_size.x = 74
			buy.disabled = game.save_blocked or not game.product_unlocked(product_id) or game.coins < int(product.price) or game.stock[product_id] + int(product.doses) > game.shelf_capacity(product_id)
			buy.pressed.connect(_buy_material_plan.bind(product_id,game.order_job_id,weakref(buy)))
			row.add_child(buy)
	if quote.items.is_empty():
		modal_stack.add_child(_wrapping_label(tr("Bu sepet için kalan malzeme gerekmiyor."), 14, MUTED))
	var total := _paper_heading(tr("Eksikleri tamamlama: %d altın") % int(quote.gold), 16)
	total.name = "MaterialPlanTotal"
	_paper_section(modal_stack).add_child(total)
	if game.coins < int(quote.gold):
		modal_stack.add_child(_wrapping_label(tr("Bakiye: %d · Gereken ek altın: %d") % [game.coins, int(quote.gold) - game.coins], 13, RED))
	if game.supply_sort_available(): modal_stack.add_child(_supply_sort_entry())
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	modal_stack.add_child(actions)
	var resume := _paper_action(tr("Devam et"))
	resume.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resume.name = "MaterialPlanPlay"
	resume.pressed.connect(func() -> void:
		modal_overlay.hide()
		_set_active_view("game"))
	var close := _button(tr("Kapat"), CARD)
	close.name = "MaterialPlanClose"
	close.pressed.connect(func() -> void: modal_overlay.hide())
	actions.add_child(close)
	actions.add_child(resume)

func _material_plan_row(product_id: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_paper_section(modal_stack).add_child(row)
	var art := _texture_rect(_product_icon(product_id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	art.custom_minimum_size = Vector2(31, 44)
	row.add_child(art)
	return row

# This is a preparation forecast, never a chapter entry charge or early shop.
func _render_upcoming_materials(quote: Dictionary) -> void:
	var title := _wrapping_label(tr("Bölüm %d · %s") % [int(quote.index) + 1, quote.title], 17, INK)
	title.name = "MaterialPlanFutureChapter"
	modal_stack.add_child(title)
	var total := _paper_heading(tr("Temel tarif bütçesi: %d altın") % int(quote.gold), 19)
	total.name = "MaterialPlanFutureTotal"
	_paper_section(modal_stack).add_child(total)
	modal_stack.add_child(_wrapping_label(tr("Giriş ücreti değil. Bölüm içi kazançlarla hazırlanabilirsin."), 12, MUTED))
	for item in quote.items:
		var row := _material_plan_row(str(item.product_id))
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.add_child(_paper_heading(tr(GameState.PRODUCTS[item.product_id].name), 15))
		copy.add_child(_wrapping_label(tr("Gereken %d · İş sonrası %d doz") % [item.needed, item.stock], 11, MUTED))
		row.add_child(copy)
		row.add_child(_wrapping_label(tr("%d paket · %d altın") % [item.packs, item.gold] if int(item.packs) > 0 else tr("Ek paket yok"), 12, INK))
	modal_stack.add_child(_wrapping_label(tr("Mevcut iş önce ayrılır; alınacak paketlerin fazlası hesaba katılır. Ek lekeler bu tahmine dahil değil."), 11, MUTED))
	var close := _button(tr("Kapat"), CARD)
	close.name = "MaterialPlanClose"
	close.pressed.connect(func() -> void: modal_overlay.hide())
	modal_stack.add_child(close)

func _buy_material_plan(product_id: String, expected_job_id: String = "", source: WeakRef = null) -> void:
	# A sheet from a replaced basket must not buy for a new customer or reopen it.
	if expected_job_id != game.order_job_id: return
	if not modal_overlay.visible or (source != null and not _live_purchase_source(source)): return
	if source != null: source.get_ref().disabled = true
	# An old queued button must not buy an unnecessary extra pack after refresh.
	var quote: Dictionary = game.order_material_quote()
	for item in quote.items:
		if str(item.product_id) == product_id and int(item.missing) > 0:
			game.buy_product(product_id, expected_job_id)
			break
	_open_home_materials_plan()

func _home_headline() -> String:
	if game.phase == GameState.PHASE_DELIVERY:
		return tr("Sipariş tamamlandı")
	if game.phase == GameState.PHASE_WASH:
		return tr("Yıkamaya devam")
	return tr("Kaldığın yerden devam")

func _home_order_status() -> String:
	var garment_total: int = game.active_garments().size()
	match game.phase:
		GameState.PHASE_FEEL:
			return tr("Kumaşı hisset · %d parçalık sepet") % garment_total
		GameState.PHASE_FORMULA:
			if game.order_stains.size() > 1:
				return tr("Leke %d / %d · %d%% temizlendi · %d parçalık sepet") % [game.stain_index + 1, game.order_stains.size(), game.stain_progress, garment_total]
			return tr("Leke bakımı · %d%% temizlendi · %d parçalık sepet") % [game.stain_progress, garment_total]
		GameState.PHASE_PREPARE:
			return tr("Leke çıktı · Giysiyi yıkamaya hazırlama sırası")
		GameState.PHASE_SORT:
			return tr("Renklerine ayırma · %d / %d parça yerleştirildi") % [game.garment_index, garment_total]
		GameState.PHASE_WASH:
			return tr("Yıkama · %d / %d yük başlatıldı") % [game.wash_index, game.active_wash_order().size()]
		GameState.PHASE_DRY:
			return tr("Kurutma · %d / %d parça tamamlandı") % [game.dry_index, garment_total]
		GameState.PHASE_FOLD:
			return tr("Katlama · %d / %d parça tamamlandı") % [game.fold_index, garment_total]
		GameState.PHASE_DELIVERY:
			return tr("Teslim edildi · %d altın kazanç") % game.last_payment
	return tr("Aktif sipariş")

func _home_timing_text() -> String:
	if game.phase == GameState.PHASE_WASH:
		for job in game.wash_queue.jobs_for_order(game.completed_orders):
			if job.status == "running":
				if ProgressionRules.wash_boosted(game.completed_orders):
					return tr("Makinen hızlı çalışıyor; yük birazdan biter.")
				return tr("Makinen çalışıyor; mola verebilirsin.")
		return tr("Sıradaki sepet makineyi bekliyor.")
	if game.hearts < EconomyRules.MAX_LIVES:
		return tr("Canların zamanla ücretsiz yenilenir.")
	return ""

# The home call to action is rendered directly in the task dock.

func _order_is_untouched() -> bool:
	return game.completed_orders == 0 and game.phase == GameState.PHASE_FEEL and game.stain_index == 0

# Room access is the compact home navigation, not a second dashboard.

func _sync_hint_state() -> void:
	var key := "%s|%d|%d|%d|%d|%d|%s|%d|%d|%d|%d" % [game.phase, game.stain_index, game.stain_step, game.stain_action_count, game.garment_index, game.wash_index, game.selected_wash_group, game.dry_index, game.fold_index, game.fold_step, game.completed_orders]
	if key != hint_key:
		hint_key = key
		hint_misses = 0
		feel_test = ""
	if game.phase == GameState.PHASE_PREPARE:
		prep_done = WorkFlowUi.restore_prepare(game, CareHints.prep_steps_for(game.current_stain().garment))
	else:
		prep_done.clear()

func _is_guided() -> bool:
	return game.completed_orders == 0

# A player who struggled with the last two orders quietly gets the nudge one miss earlier.
func _hint_level(revealed: bool) -> int:
	return CareHints.level_for(hint_misses + (1 if game.order_assist else 0), revealed)

func _render_formula() -> void:
	var stain: Dictionary = game.current_stain()
	# Only the guided first order highlights the answers. A stain the player
	# has never cleaned plays its free recipe demo once. The full recipe stays
	# available from the book without crowding the active garment and tools.
	var fresh: bool = game.is_new_stain()
	var level := _hint_level(_is_guided())
	var show_answer := level >= CareHints.LEVEL_REVEAL
	var named := show_answer or fresh
	var picking: bool = game.stain_step in [GameState.STAIN_PRODUCT_ONE, GameState.STAIN_PRODUCT_TWO]
	var complete: bool = game.stain_step == GameState.STAIN_COMPLETE
	var answer := _formula_answer_name(stain, game.stain_step)
	# The active garment keeps its room; full instructions live in free help.
	var art_height := _art_height()
	var art := _art_layer(_stain_garment_texture(stain), art_height, _stain_overlay_texture(stain.id), 1.0 - game.stain_progress / 100.0)
	current_art = art
	current_texture = _stain_garment_texture(stain)
	var action: String = stain.action_one if game.stain_step == GameState.STAIN_ACTION_ONE else stain.action_two
	_stage([], art)
	if not portrait_product_tray:
		_add_book_button(art)
		if fresh:
			_add_demo_button(art)
	if not portrait_product_tray:
		var heading := tr(stain.garment_kind) + " · " + tr(stain.name)
		if game.order_stains.size() > 1:
			heading = tr("Leke %d / %d") % [game.stain_index + 1, game.order_stains.size()] + " · " + heading
		var about := HFlowContainer.new()
		about.alignment = FlowContainer.ALIGNMENT_CENTER
		about.add_theme_constant_override("h_separation", 8)
		about.add_theme_constant_override("v_separation", 4)
		about.name = "WorkFabricCaption"
		content.add_child(about)
		about.add_child(_small_label(heading, 14, INK, false))
		about.add_child(_pill(tr("Kumaş: %s") % tr(StainCatalog.FABRICS[stain.fabric].name), CARD, INK, 12))
	if complete:
		_render_formula_complete(stain)
		return
	# Unnamed steps teach with the escalating clue; named ones say why it works.
	var clue := CareHints.formula_hint(stain, game.stain_step, level, answer)
	var why := CareHints.stain_step_why(stain, game.stain_step)
	var help := CareHints.formula_hint(stain, game.stain_step, CareHints.LEVEL_REVEAL, answer)
	if picking:
		var needed: String = stain.product_one if game.stain_step == GameState.STAIN_PRODUCT_ONE else stain.product_two
		var quote: Dictionary = game.order_material_quote()
		var stock_line := ""
		var package_line := ""
		for item in quote.items:
			if item.product_id == needed and item.missing > 0:
				var product: Dictionary = GameState.PRODUCTS[needed]
				stock_line = tr("Rafta %d doz · Gerekli %d") % [item.stock, item.needed]
				package_line = tr("Paket: %d doz · %d altın") % [product.doses, product.price]
				break
		var stock_help := stock_line + "\n" + package_line if not stock_line.is_empty() else ""
		if game.stock[needed] <= 0:
			var instruction := stock_line + " · " + (tr("Paket: %d doz") % GameState.PRODUCTS[needed].doses)
			_task(tr("%s bitti") % tr(GameState.PRODUCTS[needed].name), instruction, stock_help + "\n\n" + tr("Altınla paket alabilir veya raf işinden altın kazanabilirsin."))
			_render_restock_support(needed, quote)
			return
		var task_title: String = tr("Ürünler")
		var line: String = tr("1 uygulama · 1 doz") if named else clue
		if not game.selected_product.is_empty():
			task_title = tr("Lekeye uygula")
			line = tr("Uygula'ya dokun · 1 doz.")
		if not stock_line.is_empty():
			line = stock_line
			help += "\n\n" + stock_help
		_task(task_title, line, help + "\n\n" + why + "\n\n" + tr("Raftaki şişeye dokun, sonra Uygula'ya bas. Her uygulama 1 doz harcar."))
		_product_tray(needed, show_answer)
		if game.stain_step == GameState.STAIN_PRODUCT_ONE:
			_first_care_tip(art, "first_product_tip_seen_v1", tr("Ürün rafta, tarif Kitap’ta."))
		_maybe_rule_notice.call_deferred()
	else:
		var move_title: String = tr(CareHints.ACTION_NAMES[action]) if named else tr("Doğru hareketi seç")
		var move_line: String = tr("Giyside hareketi yap veya düğmeye dokun.") if named else clue
		if action in ["soften", "soak", "sprinkle"]:
			move_line = tr("Süre temsili; beklemeden dokunabilirsin.")
		_task(move_title, move_line, help + "\n\n" + why + "\n\n" + tr(CareHints.ACTION_NOTES.get(action, "")) + "\n\n" + tr("Hareketi seç. Tekrar gerekiyorsa kalan sayı düğmede yazar."))
		_action_choices(action, 1 if game.stain_step == GameState.STAIN_ACTION_ONE else stain.action_repeats, show_answer)
		if show_answer:
			var surface := RubSurface.new()
			surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			surface.activated.connect(_animate_care.bind(action, WorkFlowUi.action_context(self)))
			art.add_child(surface)
			_add_touch_cue(art)
	# Gesture surfaces fill the garment; keep free help controls above them
	# in input order as well as drawing order. Canvas z_index alone cannot do this.
	for control_name in ["WorkBook", "DemoReplay"]:
		var control := art.get_node_or_null(NodePath(control_name))
		if control != null: art.move_child(control, art.get_child_count() - 1)
	# A brand-new stain opens with its recipe film, once per stained piece.
	var first_step: bool = game.stain_progress == 0 and game.selected_product.is_empty()
	if fresh and auto_demo and first_step and game.pending_order_goal().is_empty():
		var key := "%d:%d:%d" % [game.order_seed, game.completed_orders, game.stain_index]
		if key != demo_auto_key:
			demo_auto_key = key
			_open_demo.call_deferred(stain, true)

# Commit the model once at the start, then keep the old visual alive until its
# movement ends. Backgrounding cannot lose a dose/order; repeat input cannot
# consume another one while the same garment is still animating.
func _run_motion(kind: String, operation: Callable, destination := Rect2(), action_id := "", finish_stack := false) -> void:
	if care_motion.busy or view_transitioning or active_view != "game":
		return
	if not is_instance_valid(current_art):
		operation.call()
		return
	care_motion.reduced_motion = settings.reduced_motion
	care_motion.play(kind, self, current_art, current_texture, destination, action_id, finish_stack)
	operation.call()

# All shipped work controls bind a nonempty context. Empty contexts preserve
# trusted internal tooling calls; they are never bound by a rendered control.
func _accept_work_action(context: Dictionary) -> bool:
	if context.is_empty(): return true
	if app_input_suspended or game.save_blocked or active_view != "game" or view_transitioning or care_motion.busy:
		return false
	if modal_overlay.visible or help_overlay.visible or demo_overlay.visible:
		return false
	if Time.get_ticks_msec() < work_action_ready_at: return false
	if context != WorkFlowUi.action_context(self): return false
	# A redraw may put a different button under the second physical tap.
	work_action_ready_at = Time.get_ticks_msec() + 100
	# Invalidate every sibling control before mutating the model. Even a wrong
	# choice which stays on the same step may be processed only once.
	action_generation += 1
	_queue_render()
	return true

func _perform_work_action(action: Callable, context: Dictionary) -> void:
	if _accept_work_action(context): action.call()

func _animate_product(context: Dictionary = {}) -> void:
	if not _accept_work_action(context): return
	if game.phase != GameState.PHASE_FORMULA or game.selected_product.is_empty():
		return
	var stain: Dictionary = game.current_stain()
	var expected: String = stain.product_one if game.stain_step == GameState.STAIN_PRODUCT_ONE else stain.product_two
	var product_id: String = game.selected_product
	_play_product_motion(product_id, expected, game.apply_formula, "ProductTile_" + product_id)
	_animate_stain_fade(stain.id, 1.0 - game.stain_progress / 100.0)

func _play_product_motion(product_id: String, expected: String, operation: Callable, origin_name: String) -> void:
	var tile := content.find_child(origin_name, true, false) as Control
	_run_motion("apply" if product_id == expected else "reject", operation, Rect2(), product_id)
	if care_motion.overlay != null:
		care_motion.overlay.tool_texture = _product_icon(product_id)
		care_motion.overlay.tool_color = GameState.PRODUCTS[product_id].color
		if is_instance_valid(tile):
			care_motion.overlay.tool_start = tile.get_global_rect().get_center() - global_position
			care_motion.overlay.has_tool_start = true

func _animate_care(action_id: String, context: Dictionary = {}) -> void:
	if not _accept_work_action(context): return
	if care_motion.busy or game.phase != GameState.PHASE_FORMULA or game.stain_step not in [GameState.STAIN_ACTION_ONE, GameState.STAIN_ACTION_TWO]:
		return
	var stain: Dictionary = game.current_stain()
	var expected: String = stain.action_one if game.stain_step == GameState.STAIN_ACTION_ONE else stain.action_two
	_play_care_motion(action_id, expected, game.perform_stain_action.bind(action_id))
	_animate_stain_fade(stain.id, 1.0 - game.stain_progress / 100.0)

func _play_care_motion(action_id: String, expected: String, operation: Callable) -> void:
	var kind := "rub" if action_id in ["rub", "brush"] else ("dab" if action_id == "dab" else "care")
	_run_motion(kind if action_id == expected else "reject", operation, Rect2(), action_id)

func _animate_stain_fade(stain_id: String, opacity: float) -> void:
	if not care_motion.busy or not is_instance_valid(current_art):
		return
	care_motion.overlay.stain_color = StainDemo.STAIN_COLORS.get(stain_id, Color("#826046"))
	var stain := current_art.get_node_or_null("StainOverlay") as TextureRect
	if stain != null:
		care_motion.fade_stain(stain, opacity)

func _animate_prepare(step_id: String, context: Dictionary = {}) -> void:
	if not _accept_work_action(context): return
	if game.phase != GameState.PHASE_PREPARE:
		return
	_run_motion("flip" if step_id == "flip" else "prepare", _complete_prep_step.bind(step_id), Rect2(), step_id)

func _animate_sort(group: String, source, context: Dictionary = {}) -> void:
	if not _accept_work_action(context): return
	var basket: Control = source.get_ref() if source is WeakRef else source
	if game.phase != GameState.PHASE_SORT or not is_instance_valid(basket):
		return
	var garment: Dictionary = game.current_garment()
	if garment.is_empty():
		return
	_run_motion("sort" if group == garment.group else "reject", game.sort_current.bind(group), basket.get_global_rect().grow(-20))

func _animate_dry(method: String, context: Dictionary = {}) -> void:
	if not _accept_work_action(context): return
	if game.phase != GameState.PHASE_DRY or not is_instance_valid(current_art):
		return
	var garment: Dictionary = game.current_drying_garment()
	if garment.is_empty():
		return
	var area := current_art.get_global_rect()
	var target := Rect2(area.position + area.size * Vector2(0.22, 0.12), area.size * Vector2(0.56, 0.76))
	if method == "flat":
		target = Rect2(area.position + area.size * Vector2(0.12, 0.68), area.size * Vector2(0.76, 0.25))
	if is_instance_valid(active_station):
		target = active_station.slot_rect(mini(active_station.completed.size(), active_station.capacity - 1))
		target.position += active_station.global_position
	var motion := "flat" if method == "flat" else "hang"
	_run_motion(motion if method == garment.dry_method else "reject", game.dry_current.bind(method), target)

func _animate_fold(direction: String, context: Dictionary = {}) -> void:
	if not _accept_work_action(context): return
	if care_motion.busy or game.phase != GameState.PHASE_FOLD:
		return
	var garment: Dictionary = game.current_folding_garment()
	if garment.is_empty():
		return
	var correct: bool = direction == garment.fold[game.fold_step]
	if correct and is_instance_valid(current_art):
		for cue in current_art.get_children():
			if cue is Control:
				cue.hide()
	_run_motion("fold" if correct else "reject", game.fold_current.bind(direction), Rect2(), "", game.fold_step == garment.fold.size() - 1)

func _make_tappable(art: Control, action: Callable) -> void:
	var target := Button.new()
	target.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	target.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	target.tooltip_text = tr("Kıyafete dokun")
	for state in ["normal", "hover", "pressed"]:
		target.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	target.add_theme_stylebox_override("focus", _panel_style(Color.TRANSPARENT, 20, TITLE_BG, 2, 0, 0))
	target.pressed.connect(action)
	art.add_child(target)

# These two starter cues only change their own dismissal flags.
func _first_care_tip(art: Control, key: String, copy: String, detail: Label = null) -> void:
	if not _is_guided():
		return
	current_help += "\n\n" + copy
	if game.save_extensions.get(key) == true:
		return
	var panel := PanelContainer.new()
	panel.name = "FirstCareTip"
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _panel_style(PAPER, 12, TILE_EDGE, 1, 8, 4))
	if page_layout.short_wide:
		content.add_child(panel)
	else:
		art.add_child(panel)
		panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		var inset := 56 if game.phase == GameState.PHASE_FORMULA else 6
		panel.offset_left = inset
		panel.offset_right = -inset
		panel.offset_bottom = -4
		panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	var row := HBoxContainer.new()
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(row)
	var lines := VBoxContainer.new()
	lines.alignment = BoxContainer.ALIGNMENT_CENTER
	lines.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lines.add_theme_constant_override("separation", 0)
	lines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(lines)
	var label := _wrapping_label(copy, 12, INK)
	label.name = "FirstCareTipCopy"
	lines.add_child(label)
	if page_layout.short_wide and detail != null:
		detail.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail.add_theme_font_size_override("font_size", _ui_size(12))
		detail.add_theme_color_override("font_color", MUTED)
		detail.reparent(lines, false)
	var skip := _button(tr("Atla"), CARD)
	skip.name = "FirstCareTipSkip"
	skip.accessibility_name = tr("İpucunu atla")
	skip.pressed.connect(_perform_work_action.bind(_dismiss_first_care_tip.bind(key), WorkFlowUi.action_context(self)))
	row.add_child(skip)

func _dismiss_first_care_tip(key: String) -> void:
	game.save_extensions[key] = true
	_save_progress()

func _select_care_product(product_id: String) -> void:
	if _is_guided() and game.stain_step == GameState.STAIN_PRODUCT_ONE:
		game.save_extensions["first_product_tip_seen_v1"] = true
	game.toggle_product(product_id)

func _add_touch_cue(art: Control) -> void:
	var cue := UiIcon.new("touch", Color.WHITE, 44)
	cue.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	cue.position += Vector2(34, 24)
	art.add_child(cue)

func _formula_answer_name(stain: Dictionary, step: int) -> String:
	match step:
		0:
			return tr(GameState.PRODUCTS[stain.product_one].name)
		1:
			return tr(CareHints.ACTION_NAMES[stain.action_one])
		2:
			return tr(GameState.PRODUCTS[stain.product_two].name)
		3:
			return tr(CareHints.ACTION_NAMES[stain.action_two])
	return ""

func _product_tray(needed_product: String, show_answer: bool) -> void:
	var products: Array[String] = game.formula_product_options()
	var compact: bool = page_layout.compact_work
	var row := HBoxContainer.new()
	row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 6 if compact else 8)
	if portrait_product_tray and show_answer and products.has("glycerin") and products.has("liquid_soap"):
		products = ["glycerin", "liquid_soap"]
	var columns := 2 if page_layout.tight_landscape else 3
	var pages := maxi(1, ceili(float(products.size()) / columns)) if compact else 1
	if product_page < 0:
		product_page = maxi(0, floori(float(products.find(game.selected_product)) / columns))
	product_page = clampi(product_page, 0, pages - 1)
	if portrait_product_tray:
		var inset := MarginContainer.new()
		var gutter := roundi(get_viewport_rect().size.x * 0.023)
		inset.add_theme_constant_override("margin_left", gutter)
		inset.add_theme_constant_override("margin_right", gutter)
		task_actions.add_child(inset)
		inset.add_child(row)
	elif compact:
		task_actions.add_child(row)
		products = products.slice(product_page * columns, (product_page + 1) * columns)
	else:
		var shelf := ScrollContainer.new()
		shelf.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		shelf.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		shelf.custom_minimum_size.y = _ui_size(116)
		task_actions.add_child(shelf)
		shelf.add_child(row)
		if products.size() > 3:
			current_help += "\n\n" + tr("Diğer ürünler için rafı yana kaydır.")
	for product_id in products:
		var tile := _product_tile(product_id, game.selected_product == product_id, show_answer and product_id == needed_product)
		var compact_height := 76 if page_layout.tight_landscape else (96 if page_layout.wide else 88)
		tile.custom_minimum_size = Vector2(Design.TOUCH_MIN, _ui_size(compact_height)) if compact else Vector2(76 if products.size() <= 3 else 86, _ui_size(102))
		if portrait_product_tray:
			var extent := get_viewport_rect().size
			tile.custom_minimum_size.y = roundf(extent.y * 0.181)
		row.add_child(tile)
	var selection_visible := products.has(game.selected_product)
	var label := tr("Uygula · 1 doz") if selection_visible else tr("Bir ürün seç")
	var apply := _primary(label, _animate_product.bind(WorkFlowUi.action_context(self)))
	apply.disabled = not selection_visible or game.stock.get(game.selected_product, 0) <= 0
	if portrait_product_tray:
		var extent := get_viewport_rect().size
		apply.custom_minimum_size.y = maxf(48.0, roundf(extent.y * 0.086))
		apply.add_theme_font_size_override("font_size", clampi(roundi(extent.x * 0.064), 17, 34))
		if show_answer and game.stain_index == 0 and game.stain_step == GameState.STAIN_PRODUCT_ONE and game.selected_product == needed_product and not settings.reduced_motion:
			_add_dose_gesture(apply)
	if pages > 1:
		var actions := HBoxContainer.new()
		actions.add_theme_constant_override("separation", 6)
		task_actions.add_child(actions)
		actions.add_child(_product_page_button(-1, pages))
		apply.reparent(actions)
		apply.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if page_layout.tight_landscape:
			apply.add_theme_font_size_override("font_size", _ui_size(14))
			for state in ["normal", "hover", "pressed", "disabled"]:
				var style := apply.get_theme_stylebox(state)
				style.content_margin_left = 6
				style.content_margin_right = 6
		actions.add_child(_product_page_button(1, pages))

func _add_dose_gesture(apply: Button) -> void:
	var hand := _texture_rect(PaperArt.GESTURE, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	hand.name = "DoseGesture"
	hand.z_index = 2
	hand.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apply.add_child(hand)
	var place := func() -> void:
		hand.size = Vector2.ONE * apply.size.y * 1.75
		hand.position = Vector2(apply.size.x * 0.735, apply.size.y * 0.22)
	apply.resized.connect(place)
	place.call_deferred()
	apply.pressed.connect(hand.hide)

func _illustrate_product_tile(tile: Button, product_id: String, stock: int) -> void:
	var icon := _texture_rect(_product_icon(product_id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	icon.name = "ProductPackageArt"
	icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	icon.offset_top = 2
	icon.offset_bottom = -18 if stock <= 1 else -2
	if stock <= 0:
		icon.self_modulate.a = 0.4
	tile.add_child(icon)

	var soap := product_id == "liquid_soap"
	var paper: Panel
	if soap:
		paper = Panel.new()
		paper.mouse_filter = Control.MOUSE_FILTER_IGNORE
		paper.add_theme_stylebox_override("panel", _panel_style(Color(PAPER, 0.93), 5, TILE_EDGE, 1, 0, 0))
		icon.add_child(paper)
	var caption := _paper_heading(tile.accessibility_name, 12, HORIZONTAL_ALIGNMENT_CENTER)
	caption.name = "ProductTileCaption"
	caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caption.autowrap_mode = TextServer.AUTOWRAP_OFF
	caption.clip_text = true
	caption.add_theme_constant_override("line_spacing", 0)
	icon.add_child(caption)
	var product_name := tile.accessibility_name
	var place := func() -> void:
		var bottle := FoldCloth.fit_rect(icon.texture.get_size(), Rect2(Vector2.ZERO, icon.size))
		if bottle.size.y <= 0.0:
			return
		# These boxes are measured on the transparent bottle illustrations.
		var field := Rect2(0.215, 0.61, 0.57, 0.26) if soap else Rect2(0.205, 0.514, 0.59, 0.15)
		var label_area := Rect2(bottle.position + bottle.size * field.position, bottle.size * field.size)
		if soap:
			paper.position = label_area.position
			paper.size = label_area.size
		var text_area := label_area.grow(-1.5)
		var font_size := clampi(roundi(bottle.size.y * 0.125), 9, 18)
		var text := product_name
		var split := text.rfind(" ")
		if soap and split > 0 and display_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x > text_area.size.x:
			text = text.substr(0, split) + "\n" + text.substr(split + 1)
		while font_size > 8 and not Rect2(Vector2.ZERO, text_area.size).encloses(
			Rect2(Vector2.ZERO, display_font.get_multiline_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size))
		):
			font_size -= 1
		caption.text = text
		caption.add_theme_font_size_override("font_size", font_size)
		caption.position = text_area.position
		caption.size = text_area.size
	icon.resized.connect(place)
	place.call_deferred()
	if stock <= 1:
		var dose := _small_label(tile.accessibility_description, 11, RED if stock <= 0 else INK, true)
		dose.name = "ProductTileStock"
		dose.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		dose.offset_top = -18
		dose.offset_bottom = -2
		dose.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(dose)

func _product_page_button(direction: int, pages: int) -> Button:
	var button := _button("", CARD)
	button.name = "ProductPagePrevious" if direction < 0 else "ProductPageNext"
	button.custom_minimum_size = Vector2.ONE * _ui_size(48)
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	button.accessibility_name = tr("Önceki ürünler") if direction < 0 else tr("Sonraki ürünler")
	button.tooltip_text = button.accessibility_name + " · %d/%d" % [product_page + 1, pages]
	var target := product_page + direction
	button.disabled = target < 0 or target >= pages
	_center_child(button, UiIcon.new("left" if direction < 0 else "right", MUTED if button.disabled else INK, _ui_size(17)))
	button.pressed.connect(_perform_work_action.bind(_set_product_page.bind(target), WorkFlowUi.action_context(self)))
	return button

func _set_product_page(page: int) -> void:
	product_page = page
	_queue_render()

func _product_tile(product_id: String, selected: bool, recommended: bool, apply_directly := Callable()) -> Button:
	var product: Dictionary = GameState.PRODUCTS[product_id]
	var stock: int = game.stock[product_id]
	var product_name := tr(product.name)
	var remaining := tr("1 doz") if stock == 1 else tr("%d doz") % stock
	var tile := Button.new()
	tile.name = "ProductTile_" + product_id
	tile.custom_minimum_size = Vector2(0, 102)
	tile.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tile.tooltip_text = "%s · %s\n%s" % [product_name, remaining, tr(CareHints.PRODUCT_NOTES.get(product_id, ""))]
	var border := TILE_EDGE
	var border_width := 1
	if selected:
		border = Design.SELECTION_EDGE
		border_width = 2
	elif recommended:
		border = APPLY_GREEN
		border_width = 2
	var background := Design.SELECTION_PAPER if selected else (Design.SAGE_LIGHT if product_id == "liquid_soap" else TILE)
	var radius := clampi(roundi(get_viewport_rect().size.x * 0.052), 15, 28)
	tile.add_theme_stylebox_override("normal", _panel_style(background, radius, border, border_width, 4, 4))
	tile.add_theme_stylebox_override("hover", _panel_style(background.lightened(0.08), radius, border.darkened(0.08), maxi(border_width, 2), 4, 4))
	tile.add_theme_stylebox_override("pressed", _panel_style(background.darkened(0.05), radius, Design.SELECTION_EDGE, 2, 4, 4))
	tile.add_theme_stylebox_override("focus", _focus_ring(radius))
	if selected:
		var mark := Panel.new()
		mark.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		mark.offset_left = -27
		mark.offset_right = 0
		mark.offset_top = -4
		mark.offset_bottom = 23
		mark.add_theme_stylebox_override("panel", _panel_style(Design.SELECTION_INK, 30, PAPER, 2, 0, 0))
		mark.z_index = 1
		_center_child(mark, UiIcon.new("check", PAPER, 20))
		_ignore_mouse(mark)
		tile.add_child(mark)
	tile.accessibility_name = product_name
	tile.accessibility_description = tr("BİTTİ") if stock <= 0 else remaining
	if not apply_directly.is_valid() and portrait_product_tray and product_id in ["glycerin", "liquid_soap"]:
		_illustrate_product_tile(tile, product_id, stock)
	else:
		var body := BoxContainer.new()
		body.vertical = not page_layout.tight_landscape
		body.alignment = BoxContainer.ALIGNMENT_CENTER
		body.add_theme_constant_override("separation", 1 if body.vertical else 4)
		body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		body.offset_left = 5
		body.offset_right = -5
		body.offset_top = 5 if body.vertical else 12
		body.offset_bottom = -5
		tile.add_child(body)
		var icon := _texture_rect(_product_icon(product_id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		var copy: BoxContainer = body
		if body.vertical:
			icon.custom_minimum_size.y = 24 if page_layout.compact_work or apply_directly.is_valid() else 36
			icon.size_flags_vertical = Control.SIZE_EXPAND_FILL
		else:
			icon.custom_minimum_size = Vector2(29, 44)
			copy = VBoxContainer.new()
			copy.alignment = BoxContainer.ALIGNMENT_CENTER
			copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			copy.add_theme_constant_override("separation", 1)
		if stock <= 0:
			icon.modulate.a = 0.43
		body.add_child(icon)
		if copy != body:
			body.add_child(copy)
		var name_size := 13 if page_layout.compact_work or apply_directly.is_valid() else 14
		var name_label := _paper_heading(product_name, name_size, HORIZONTAL_ALIGNMENT_CENTER)
		name_label.name = "ProductTileCaption"
		if not body.vertical:
			name_label.autowrap_mode = TextServer.AUTOWRAP_WORD
		copy.add_child(name_label)
		var dose_color := RED if stock <= 0 else (INK if stock == 1 else Design.GREEN_DARK)
		var dose := _small_label(tile.accessibility_description, 11, dose_color, false)
		dose.name = "ProductTileStock"
		copy.add_child(dose)
		_ignore_mouse(body)
	if apply_directly.is_valid():
		tile.pressed.connect(apply_directly)
		tile.add_theme_stylebox_override("disabled", _panel_style(TILE.darkened(0.08), radius, TILE_EDGE, 1, 4, 4))
	else:
		tile.pressed.connect(_perform_work_action.bind(_select_care_product.bind(product_id), WorkFlowUi.action_context(self)))
	return tile

# Missing supplies: earned gold or optional provider rewards; no free-dose fallback.
func _render_restock_support(needed_product: String, quote: Dictionary) -> void:
	var needed: Dictionary = GameState.PRODUCTS[needed_product]
	var compact: bool = page_layout.compact_work
	if int(quote.gold) > 0:
		var missing: Array[String] = []
		for item in quote.items:
			if int(item.missing) > 0:
				missing.append("%s × %d" % [tr(GameState.PRODUCTS[str(item.product_id)].name), int(item.missing)])
		var material_text := tr("Bu sipariş için eksik: %s\nTam paketlerle: %d altın") % [", ".join(missing), int(quote.gold)]
		if compact:
			current_help += "\n\n" + material_text
		else:
			var summary := _wrapping_label(material_text, 12, MUTED)
			summary.name = "OrderMaterialQuote"
			task_actions.add_child(summary)
	var actions: BoxContainer = task_actions
	if compact:
		actions = HBoxContainer.new()
		actions.add_theme_constant_override("separation", 6)
		task_actions.add_child(actions)
	var support := _button(tr("%s al · %d altın") % [tr(needed.name), needed.price], HONEY_LIGHT)
	support.name = "RestockBuy_" + needed_product
	support.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	support.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	support.disabled = game.save_blocked or game.coins < int(needed.price) or not game.product_unlocked(needed_product) or game.stock[needed_product] + int(needed.doses) > game.shelf_capacity(needed_product)
	support.pressed.connect(_buy_product_from_ui.bind(needed_product, game.order_job_id, weakref(support)))
	actions.add_child(support)
	var gold_store := _button(tr("Altın al"),CARD)
	gold_store.name = "RestockGold"
	gold_store.pressed.connect(_open_store_for.bind(needed_product))
	actions.add_child(gold_store)
	if game.supply_sort_available(): task_actions.add_child(_supply_sort_entry())

func _action_choices(expected: String, repeats: int, show_answer: bool) -> void:
	if show_answer:
		var label: String = tr(CareHints.ACTION_NAMES[expected])
		if repeats > 1:
			label += " · %d / %d" % [game.stain_action_count + 1, repeats]
		_primary(label, _animate_care.bind(expected, WorkFlowUi.action_context(self)))
		return
	# Two columns of moves, each with its icon, so a recipe's icon can be matched.
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	task_actions.add_child(grid)
	for action_id in game.formula_action_options():
		var choice := _action_button(action_id)
		choice.pressed.connect(_animate_care.bind(action_id, WorkFlowUi.action_context(self)))
		grid.add_child(choice)

func _action_button(action_id: String) -> Button:
	var button := Button.new()
	button.name = "Move_" + action_id
	button.accessibility_name = tr(CareHints.ACTION_NAMES[action_id])
	button.accessibility_description = tr(CareHints.ACTION_NOTES.get(action_id, ""))
	button.tooltip_text = button.accessibility_name
	var height := _ui_size(48 if page_layout.short_wide else 54)
	button.custom_minimum_size = Vector2(Design.TOUCH_MIN, height)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(button, TILE, INK, TILE_EDGE, Design.RADIUS_CONTROL, 6)
	var row := HBoxContainer.new()
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = 8
	row.offset_right = -6
	row.add_theme_constant_override("separation", 6)
	button.add_child(row)
	var badge := Panel.new()
	badge.custom_minimum_size = Vector2(_ui_size(28), _ui_size(30))
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge.add_theme_stylebox_override("panel", _panel_style(SAGE_LIGHT, 9, Color.TRANSPARENT, 0, 0, 0))
	_center_child(badge, UiIcon.new(CareHints.ACTION_ICONS.get(action_id, "timer"), Design.GREEN_DARK, _ui_size(18)))
	row.add_child(badge)
	var label := _small_label(button.accessibility_name, 13, INK, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(label)
	_fit_button_height(button, row, height, _ui_size(10))
	_ignore_mouse(row)
	return button

func _render_formula_complete(stain: Dictionary) -> void:
	_task(tr("Leke çıktı!"), tr("Şimdi kıyafeti yıkamaya hazırlayalım."), CareHints.principle_for(stain) + "\n\n" + tr("Bu tarif artık Leke Kitabı'nda."))
	_primary(tr("Hazırla"), _perform_work_action.bind(game.continue_from_formula, WorkFlowUi.action_context(self)))

func _render_prepare() -> void:
	var stain: Dictionary = game.current_stain()
	var steps: Array[String] = CareHints.prep_steps_for(stain.garment)
	var current := mini(prep_done.size(), steps.size() - 1)
	var step_id: String = steps[current]
	var info: Dictionary = CareHints.PREP_STEPS[step_id]
	var art := _art_layer(_clean_stain_garment_texture(stain.garment), _art_height())
	current_art = art
	current_texture = _clean_stain_garment_texture(stain.garment)
	_stage([], art)
	_make_tappable(art, _animate_prepare.bind(step_id, WorkFlowUi.action_context(self)))
	_add_touch_cue(art)
	var done_text := tr("Hazırlık · %d / %d") % [current + 1, steps.size()]
	_task(done_text, "", tr("Kıyafete ya da düğmeye dokun.") + "\n\n" + tr(info.why))
	_primary(tr(info.title), _animate_prepare.bind(step_id, WorkFlowUi.action_context(self)))

func _complete_prep_step(step_id: String) -> void:
	if game.phase != GameState.PHASE_PREPARE: return
	var steps := CareHints.prep_steps_for(game.current_stain().garment)
	if step_id != steps[mini(prep_done.size(), steps.size() - 1)]: return
	if step_id == "flip":
		_play_feedback(true, "complete", feedback_panel)
		game.flip_garment()
		return
	if not prep_done.has(step_id):
		prep_done.append(step_id)
	WorkFlowUi.save_prepare(game, prep_done)
	game.feedback = tr("%s: tamam.") % tr(CareHints.PREP_STEPS[step_id].title)
	feedback_tone = "good"
	toned_feedback = game.feedback
	_play_feedback(true, "light", feedback_panel)
	game.changed.emit()

func _render_sort() -> void:
	var garment: Dictionary = game.current_garment()
	if garment.is_empty():
		return
	var guided := _hint_level(_is_guided()) >= CareHints.LEVEL_REVEAL
	var texture := _garment_texture(garment.name)
	var drag: Button = DragSource.new()
	drag.payload = {"kind": "garment", "index": game.garment_index, "context": WorkFlowUi.action_context(self)}
	drag.preview_texture = texture
	drag.custom_minimum_size = Vector2(0, _art_height())
	for state in ["normal", "hover", "pressed", "focus", "disabled"]:
		drag.add_theme_stylebox_override(state, StyleBoxEmpty.new())
	var art := _texture_rect(texture, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	drag.add_child(art)
	current_art = drag
	current_texture = texture
	_stage([], _station_surface(drag, "sort"))
	content.add_child(_small_label("%s · %d / %d" % [tr(garment.name), game.garment_index + 1, game.active_garments().size()], 14, INK, false))
	_task(tr("Rengine göre ayır"), tr("Kıyafeti sepete sürükle veya sepete dokun."), CareHints.garment_hint(garment.name, "sort", CareHints.LEVEL_REVEAL, tr("%s sepetine koy") % tr(GROUP_NAMES[garment.group])))
	var baskets := HBoxContainer.new()
	baskets.add_theme_constant_override("separation", 8)
	task_actions.add_child(baskets)
	for group in GameState.WASH_ORDER:
		var basket = BasketTarget.new()
		basket.group_id = group
		basket.expected_payload = drag.payload.duplicate(true)
		basket.text = tr({"white":"Beyaz", "colored":"Renkli", "dark":"Koyu"}[group])
		basket.tooltip_text = tr(GROUP_NAMES[group])
		basket.accessibility_name = tr(GROUP_NAMES[group])
		basket.autowrap_mode = TextServer.AUTOWRAP_WORD
		basket.icon = _basket_icon(group)
		basket.expand_icon = true
		basket.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		basket.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
		basket.custom_minimum_size = Vector2(Design.TOUCH_MIN, _ui_size(64 if page_layout.short_wide else (70 if page_layout.compact_work else 104)))
		basket.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_style_button(basket, CARD, INK, APPLY_GREEN if guided and group == garment.group else Color.TRANSPARENT, 14, 6 if page_layout.compact_work else 14)
		basket.add_theme_font_size_override("font_size", _ui_size(13))
		basket.garment_dropped.connect(_animate_sort.bind(weakref(basket), WorkFlowUi.action_context(self)))
		basket.pressed.connect(_animate_sort.bind(group, weakref(basket), WorkFlowUi.action_context(self)))
		baskets.add_child(basket)

func _render_wash() -> void:
	if game.current_side_stain().is_empty(): side_care_open = false
	var now := int(Time.get_unix_time_from_system())
	var available: int = game.wash_queue.available_slots(now)
	var jobs: Array[Dictionary] = game.wash_queue.jobs_for_order(game.completed_orders)
	var wash_order: Array[String] = game.active_wash_order()
	if side_care_open and not game.current_side_stain().is_empty():
		var ready := _wash_ready_for_drying(now)
		_task(tr("Yük hazır") if ready else tr("Yıkanıyor…"), "")
		help_button.hide()
		_render_side_care()
		var controls := HBoxContainer.new()
		controls.add_theme_constant_override("separation", 6)
		task_actions.add_child(controls)
		var cancel := _button(tr("HIZLI İŞİ BIRAK"), CARD)
		cancel.name = "LegacySideCancel"
		cancel.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		cancel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cancel.pressed.connect(_perform_work_action.bind(game.cancel_side_care, WorkFlowUi.action_context(self)))
		controls.add_child(cancel)
		var washer := _paper_action(tr("Makineye dön"))
		washer.name = "LegacySideReturnToWasher"
		washer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		washer.pressed.connect(_perform_work_action.bind(_toggle_side_care, WorkFlowUi.action_context(self)))
		controls.add_child(washer)
		return
	_render_machine_area(jobs, now)
	if game.paid_care_running(now) and (game.paid_care_job().get("status") == "accepted" or (ProgressionRules.feature_unlocked("side_care",game.completed_orders) and not game.cleaned_variants.is_empty())):
		var paid := _button(tr("Bakım işi"),CARD)
		paid.name = "PaidCareEntry"
		paid.pressed.connect(_open_paid_care)
		content.add_child(paid)
	_wash_timer(jobs, now)
	if game.wash_index < wash_order.size() and available > 0:
		var next_group: String = wash_order[game.wash_index]
		if game.selected_wash_group.is_empty():
			_task(tr("Sıradaki sepeti seç"), tr("Açıktan koyuya: beyazlar, renkliler, koyular."), CareHints.wash_hint(next_group, CareHints.LEVEL_REVEAL, tr("%s ile devam et") % tr(GROUP_NAMES[next_group])))
			var loads := HBoxContainer.new()
			loads.add_theme_constant_override("separation", 6)
			task_actions.add_child(loads)
			for index in range(game.wash_index, wash_order.size()):
				var group: String = wash_order[index]
				var button := _button(tr(GROUP_NAMES[group]), CARD, INK)
				button.icon = _basket_icon(group)
				button.expand_icon = true
				button.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
				button.vertical_icon_alignment = VERTICAL_ALIGNMENT_TOP
				button.custom_minimum_size.y = _ui_size(64 if page_layout.compact_work else 90)
				button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				button.pressed.connect(_wash_choice.bind(weakref(loads), game.select_wash_group.bind(group), WorkFlowUi.action_context(self)))
				loads.add_child(button)
		else:
			var program: String = game.load_program(game.selected_wash_group)
			var duration := ProgressionRules.duration_label(ProgressionRules.wash_duration_seconds(game.completed_orders))
			var group_name: String = tr(GROUP_NAMES[game.selected_wash_group])
			var instruction: String = tr("%s · Her yük %s yıkanır.") % [group_name, duration]
			if ProgressionRules.wash_boosted(game.completed_orders):
				instruction = tr("%s · İlk siparişlere özel: yük %s içinde biter.") % [group_name, duration]
			if _is_guided():
				instruction = tr("Pamuklu yük için Normal seç. Yük %s içinde biter.") % duration
			_task(tr("Yıkama programını seç"), instruction, CareHints.program_hint(game.delicate_names_in(game.selected_wash_group), CareHints.LEVEL_REVEAL, tr("Hassas") if program == "delicate" else tr("Normal")))
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			task_actions.add_child(row)
			for program_id in ["normal", "delicate"]:
				var button := _choice_card(tr("Normal") if program_id == "normal" else tr("Hassas"), tr("Pamuk, kot") if program_id == "normal" else tr("İpek, yün"), CARD, false)
				button.pressed.connect(_wash_choice.bind(weakref(row), game.run_wash_program.bind(program_id), WorkFlowUi.action_context(self)))
				row.add_child(button)
	else:
		# All loads are clean but a side job is still open: say so instead of "washing".
		if _wash_ready_for_drying(now) and not game.current_side_stain().is_empty():
			_task(tr("Yük hazır"), tr("Yan işe kaldığın adımdan dönebilirsin."))
			_primary(tr("Yan işi bırak ve kurutmaya geç"), _perform_work_action.bind(_continue_to_drying, WorkFlowUi.action_context(self)))
			var resume := _button(tr("Yan işe dön"), CARD)
			resume.name = "LegacySideCareResume"
			resume.pressed.connect(_perform_work_action.bind(_toggle_side_care, WorkFlowUi.action_context(self)))
			task_actions.add_child(resume)
			return
		if ProgressionRules.wash_boosted(game.completed_orders):
			var boosted := ProgressionRules.duration_label(ProgressionRules.wash_duration_seconds(game.completed_orders))
			_task(tr("Yıkanıyor…"), tr("Mola verebilirsin; oyun kapalıyken de yıkanır."), tr("İlk siparişlerde makine hızlı çalışır; bu yük %s sürer. Sonra her yük %s sürer ve oyun kapalıyken de yıkanır. Yıkama bitince sıradaki sepeti seç; hepsi bitince kurutmaya geçersin.") % [boosted, _full_wash_label()])
		else:
			_task(tr("Yıkanıyor…"), tr("Mola verebilirsin; oyun kapalıyken de yıkanır."), tr("Her yük %s sürer. Yıkama bitince sıradaki sepeti seç; hepsi bitince kurutmaya geçersin.") % _full_wash_label())
		if game.recovery_available(now):
			task_actions.add_child(_recovery_entry())
		if not game.current_side_stain().is_empty():
			var resume := _primary(tr("Kayıtlı leke işine dön"), _perform_work_action.bind(_toggle_side_care, WorkFlowUi.action_context(self)))
			resume.name = "LegacySideCareResume"
		else:
			_primary(tr("Çamaşırhaneye dön"), _perform_work_action.bind(_set_active_view.bind("home"), WorkFlowUi.action_context(self)))
		if game.wash_index < wash_order.size():
			_machine_rental_offer(now)

func _wash_ready_for_drying(now: int) -> bool:
	var loads: int = game.active_wash_order().size()
	return game.phase == GameState.PHASE_WASH and game.wash_index == loads and game.wash_queue.order_is_ready(game.completed_orders, loads, now)

func _continue_to_drying() -> void:
	var now := int(Time.get_unix_time_from_system())
	if not _wash_ready_for_drying(now):
		return
	# Side jobs remain optional; leaving one grants no reward or dose refund.
	game.cancel_side_care()
	side_care_open = false
	game.refresh_time(now)
	_queue_render()

# One decision per screen: after a tap the choices stop taking input until the
# screen redraws, so a quick double tap cannot count twice.
func _wash_choice(source, action: Callable, context: Dictionary = {}) -> void:
	if not _accept_work_action(context): return
	var choices: Control = source.get_ref() if source is WeakRef else source
	if not is_instance_valid(choices): return
	_ignore_mouse(choices)
	action.call()
	_queue_render()

func _full_wash_label() -> String:
	return ProgressionRules.duration_label(EconomyRules.WASH_DURATION_SECONDS)

# Loads are waiting and every usable machine is busy: the next machine can be
# rented for a short while. The room sells every rental and its extensions.
func _machine_rental_offer(now: int) -> void:
	if not ProgressionRules.feature_unlocked("room", game.completed_orders) or ProgressionRules.wash_boosted(game.completed_orders):
		return
	var slot: int = game.wash_queue.free_rental_slot(now)
	if slot < 0 or game.coins < EconomyRules.MACHINE_RENTAL_PRICE:
		return
	var rent := _button(tr("%d. makineyi kirala · %d dk · %d altın") % [game.rented_machine_number(slot), roundi(EconomyRules.MACHINE_RENTAL_SECONDS / 60.0), EconomyRules.MACHINE_RENTAL_PRICE], HONEY_LIGHT)
	rent.name = "RentMachine"
	rent.pressed.connect(game.rent_machine.bind(slot))
	task_actions.add_child(rent)

func _toggle_side_care() -> void:
	if game.phase != GameState.PHASE_WASH or game.current_side_stain().is_empty(): return
	side_care_open = not side_care_open
	_queue_render()

func _render_machine_area(jobs: Array[Dictionary], now: int) -> void:
	var machines := HBoxContainer.new()
	machines.name = "MachineArea"
	machines.add_theme_constant_override("separation", 8)
	content.add_child(machines)
	var visible: Array[int] = game.wash_queue.visible_machines(now)
	var assignments: Array[Dictionary] = StationArea.machine_assignments(jobs, WashQueue.MACHINES)
	var extent := get_viewport_rect().size
	var wide := extent.x > extent.y
	var inline_details: bool = (wide or page_layout.compact_work) and visible.size() == 1
	var station_height := clampf(extent.y * 0.33, 100, 138) if wide or inline_details else _art_height() - 58
	for index in visible:
		var job: Dictionary = assignments[index]
		var busy: bool = not job.is_empty() and job.status == "running" and int(job.finishes_at) > now
		var station_row := BoxContainer.new()
		station_row.vertical = not inline_details
		station_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		station_row.add_theme_constant_override("separation", 8)
		machines.add_child(station_row)
		var art := StationArea.new()
		art.kind = "machine"
		art.running = busy
		art.motion_enabled = not settings.reduced_motion
		art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		art.custom_minimum_size.y = maxf(78, minf(station_height, (content.size.x / visible.size() - 8) * 1.2))
		station_row.add_child(art)
		if visible.size() == 1:
			compact_scene = art

		var details := VBoxContainer.new()
		details.name = "MachineDetails"
		details.alignment = BoxContainer.ALIGNMENT_CENTER
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		station_row.add_child(details)
		details.add_child(_small_label(tr("Makine %d") % (index + 1), 12, INK, true))
		var state := tr("Boş") if job.is_empty() else tr(GROUP_NAMES.get(job.group, ""))
		details.add_child(_small_label(state, 12, MUTED, false))
		if not page_layout.compact_work or not job.is_empty():
			var status := _small_label(_format_duration(int(job.finishes_at) - now) if busy else (tr("Hazır") if not job.is_empty() else "—"), 13, GREEN, true)
			details.add_child(status)
			if busy:
				countdowns.append({"label": status, "ends_at": int(job.finishes_at), "prefix": ""})
		if WashQueue.is_rented_machine(index):
			var rental := _rental_pill(WashQueue.rental_slot(index), now)
			rental.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			details.add_child(rental)

# A rented machine's time left; after the rental ends it only finishes its load.
func _rental_pill(slot: int, now: int) -> PanelContainer:
	if not game.wash_queue.rental_active(slot, now):
		return _pill(tr("Kiralık · son yük"), HONEY_LIGHT, Color("#8a5a1c"), 11)
	var prefix := tr("Kiralık") + " · "
	var ends_at: int = game.wash_queue.rental_ends_at[slot]
	var pill := _pill(prefix + _format_duration(ends_at - now), HONEY_LIGHT, Color("#8a5a1c"), 11)
	countdowns.append({"label": pill.get_child(0), "ends_at": ends_at, "prefix": prefix})
	return pill

func _wash_timer(order_jobs: Array[Dictionary], now: int) -> void:
	var summary := tr("%d / %d yük başlatıldı") % [game.wash_index, game.active_wash_order().size()]
	if page_layout.compact_work:
		if game.active_wash_order().size() > 1:
			var loads := _button(tr("Yükler") + " · %d/%d" % [game.wash_index, game.active_wash_order().size()], CARD)
			loads.name = "WashLoadOverview"
			loads.accessibility_name = summary
			loads.pressed.connect(_open_wash_loads)
			content.add_child(loads)
		return
	content.add_child(_small_label(summary, 13, MUTED, false))
	_wash_queue_row(content, order_jobs)
	for job in order_jobs:
		if job.status != "running":
			continue
		if ProgressionRules.wash_boosted(game.completed_orders):
			var boost := _pill(tr("Hızlı yıkama · normalde %s") % _full_wash_label(), HONEY_LIGHT, Color("#8a5a1c"), 12)
			boost.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			content.add_child(boost)
		break

func _open_wash_loads() -> void:
	_open_modal(tr("Yükler"))
	_wash_queue_row(modal_stack, game.wash_queue.jobs_for_order(game.completed_orders))
	var close := _button(tr("Kapat"), APPLY_GREEN, Color.WHITE)
	close.pressed.connect(modal_overlay.hide)
	modal_stack.add_child(close)
	close.name = "WashLoadsClose"
	var illustration := _paper_section(modal_stack)
	var machine := _texture_rect(PaperArt.WASHER, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	machine.custom_minimum_size.y = 72 if get_viewport_rect().size.y < 450.0 else 92
	illustration.add_child(machine)
	modal_stack.move_child(illustration.get_parent(), 1)

func _legacy_stain_opacity() -> float:
	var stain: Dictionary = game.current_side_stain()
	if stain.is_empty():
		return 0.0
	var step: int = game.side_task_step
	if step == GameState.STAIN_PRODUCT_ONE or (step == GameState.STAIN_PRODUCT_TWO and stain.product_one.is_empty()):
		return 1.0
	var opacity := STAIN_LEFT_AFTER_STEP[step - 1]
	if step == GameState.STAIN_ACTION_TWO:
		opacity *= 1.0 - float(game.side_task_action_count) / maxi(1, int(stain.action_repeats))
	return opacity

func _animate_legacy_side(choice: String, product: bool, context: Dictionary) -> void:
	if not _accept_work_action(context): return
	if game.phase != GameState.PHASE_WASH or not side_care_open:
		return
	var stain: Dictionary = game.current_side_stain()
	if stain.is_empty():
		return
	var step: int = game.side_task_step
	if product and step in [GameState.STAIN_PRODUCT_ONE, GameState.STAIN_PRODUCT_TWO]:
		var expected: String = stain.product_one if step == GameState.STAIN_PRODUCT_ONE else stain.product_two
		_play_product_motion(choice, expected, game.apply_side_product.bind(choice), "LegacySideProduct_" + choice)
	elif not product and step in [GameState.STAIN_ACTION_ONE, GameState.STAIN_ACTION_TWO]:
		var expected: String = stain.action_one if step == GameState.STAIN_ACTION_ONE else stain.action_two
		_play_care_motion(choice, expected, game.perform_side_action.bind(choice))
	_animate_stain_fade(stain.id, _legacy_stain_opacity())

func _render_side_care() -> void:
	var stain: Dictionary = game.current_side_stain()
	if stain.is_empty():
		return
	current_texture = _stain_garment_texture(stain)
	var height := clampf(get_viewport_rect().size.y * 0.27, 130.0, 210.0) if not page_layout.wide else minf(210, _art_height())
	current_art = _art_layer(current_texture, height, _stain_overlay_texture(stain.id), _legacy_stain_opacity())
	content.add_child(_station_surface(current_art, "care"))
	var stack := _paper_section(content)
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation", 8)
	stack.add_child(heading)
	var fabric := _paper_heading(tr("%s · %s lekesi") % [tr(stain.garment), tr(stain.name)], 17)
	fabric.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(fabric)
	var help := _button("", PAPER)
	help.name = "LegacySideRecipe"
	help.custom_minimum_size = Vector2.ONE * Design.TOUCH_MIN
	help.accessibility_name = tr("Tarifi ücretsiz aç")
	help.tooltip_text = help.accessibility_name
	var book := UiIcon.new("book", INK, 22)
	_center_child(help, book)
	_ignore_mouse(book)
	help.pressed.connect(_open_recipe_help.bind(stain))
	heading.add_child(help)
	var work_choices := task_actions if page_layout.wide else stack
	var picking: bool = game.side_task_step in [GameState.STAIN_PRODUCT_ONE, GameState.STAIN_PRODUCT_TWO]
	var context := WorkFlowUi.action_context(self)
	if picking:
		var tray := HBoxContainer.new()
		tray.add_theme_constant_override("separation", 6)
		work_choices.add_child(tray)
		for product_id in game.side_product_options():
			var choice := _product_tile(product_id, false, false, _animate_legacy_side.bind(product_id, true, context))
			choice.name = "LegacySideProduct_" + product_id
			choice.custom_minimum_size.y = 84
			choice.disabled = game.stock[product_id] <= 0
			tray.add_child(choice)
	else:
		var moves := GridContainer.new()
		moves.columns = 2 if get_viewport_rect().size.x < 480.0 else 3
		moves.add_theme_constant_override("h_separation", 6)
		moves.add_theme_constant_override("v_separation", 6)
		work_choices.add_child(moves)
		for action_id in game.side_action_options():
			var action := _action_button(action_id)
			action.name = "LegacySideAction_" + action_id
			action.pressed.connect(_animate_legacy_side.bind(action_id, false, context))
			moves.add_child(action)

func _render_dry() -> void:
	var garment: Dictionary = game.current_drying_garment()
	if garment.is_empty():
		return
	current_texture = _garment_texture(garment.name)
	current_art = _art_layer(current_texture, _art_height())
	_stage([], current_art)
	content.add_child(_small_label("%s · %d / %d" % [tr(garment.name), game.dry_index + 1, game.active_garments().size()], 14, INK, false))
	var answer := tr(StainCatalog.DRY_NAMES[garment.dry_method])
	_task(tr("Nasıl kurutalım?"), tr("Beyaz pamuk gömleği güneşte as.") if _is_guided() else tr("Kumaşa uygun yere dokun."), CareHints.garment_hint(garment.name, "dry", CareHints.LEVEL_REVEAL, answer))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	task_actions.add_child(row)
	var colors := {"sun": Color("#fbecc4"), "shade": Color("#e2eef3"), "flat": CARD}
	for method in StainCatalog.DRY_METHODS:
		var card := _icon_choice(tr(StainCatalog.DRY_NAMES[method]), method, colors[method])
		card.name = "WorkDry_" + method
		card.pressed.connect(_animate_dry.bind(method, WorkFlowUi.action_context(self)))
		row.add_child(card)
	_maybe_rule_notice.call_deferred()

# Product teaching explains dose/quality and fabric damage. The existing
# drying life rule is still announced before it can take effect.
# Showing the card changes nothing, so it returns until it is acknowledged.
func _maybe_rule_notice() -> void:
	if active_view != "game" or care_motion.busy or view_transitioning or demo_overlay.visible or modal_overlay.visible:
		return
	var rule := ""
	if game.phase == GameState.PHASE_FORMULA and game.stain_step in [GameState.STAIN_PRODUCT_ONE, GameState.STAIN_PRODUCT_TWO]:
		rule = "product"
	elif game.phase == GameState.PHASE_DRY:
		rule = "drying"
	if rule.is_empty() or game.announced_rules.has(rule):
		return
	_open_modal(tr("ÜRÜN SEÇİMİ") if rule == "product" else tr("CANINI KORU"))
	var icon := CenterContainer.new()
	icon.add_child(UiIcon.new("heart", RED, 40))
	modal_stack.add_child(icon)
	var title_text := tr("Yanlış ürün doz ve kalite kaybettirir") if rule == "product" else tr("Yanlış kurutma can götürür")
	var body_text := tr("Lekeye uygun olmayan ürün 1 doz harcar ve kaliteyi düşürür; can eksiltmez. İpek veya yüne zarar veren sert ürünler ise can kaybettirebilir.")
	var tip_text := tr("Emin değilsen önce Leke Kitabı'na bak; bakmak ücretsiz.")
	if rule == "drying":
		body_text = tr("Yanlış yerde kuruyan kıyafet bozulur: renkliler güneşte solar, yün asılınca uzar, beyaz gömlek güneş görmezse sararır. Bu siparişte yanlış seçersen sadece uyarırız; sonraki siparişlerde her yanlış kurutma 1 can götürür.")
		tip_text = tr("Kararsız kalırsan ? düğmesine dokun.")
	var title := _wrapping_label(title_text, 21, INK)
	title.name = "RuleNoticeTitle"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_override("font", title_font)
	modal_stack.add_child(title)
	var body := _wrapping_label(body_text, 15, INK)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	modal_stack.add_child(body)
	var tip := _wrapping_label(tip_text, 13, MUTED)
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	modal_stack.add_child(tip)
	var close := _button(tr("Anladım"), APPLY_GREEN, Color.WHITE)
	close.pressed.connect(_acknowledge_rule.bind(rule))
	modal_stack.add_child(close)

func _acknowledge_rule(rule: String) -> void:
	modal_overlay.hide()
	game.announce_rule(rule)
	_save_progress()

func _render_fold() -> void:
	var garment: Dictionary = game.current_folding_garment()
	if garment.is_empty():
		return
	var sequence: Array = garment.fold
	var direction: String = sequence[game.fold_step]
	var pad = FoldSwipePad.new()
	var pad_style: StyleBox = StyleBoxEmpty.new()
	if not RoomBackdrop.shows_worktop(get_viewport_rect().size, backdrop.room):
		pad_style = _panel_style(Color("#ffe4bc"), 24, Color("#9e6749"), 2, 5, 5)
	pad.add_theme_stylebox_override("panel", pad_style)
	pad.swiped.connect(_animate_fold.bind(WorkFlowUi.action_context(self)))
	content.add_child(pad)
	var art := FoldCloth.new()
	art.texture = _garment_texture(garment.name)
	art.sequence = sequence
	art.garment_id = garment.id
	art.reduced_motion = settings.reduced_motion
	art.completed_folds = game.fold_step
	var height := _art_height()
	if not page_layout.short_wide:
		height = clampf(page_layout.content_height * 0.58, 180.0, 425.0)
	art.custom_minimum_size = Vector2(0, height)
	current_art = art
	current_texture = art.texture
	compact_scene = _station_surface(art, "fold")
	pad.add_child(compact_scene)
	_ignore_mouse(art)
	var fold_count := tr("Kat %d / %d") % [game.fold_step + 1, sequence.size()]
	var direction_name: String = tr({"left": "Sola katla", "right": "Sağa katla", "up": "Yukarı katla", "down": "Aşağı katla"}[direction])
	var fold_help := CareHints.fold_tip(garment.name) + "\n\n" + tr("Kaydırmak yerine alttaki düğmeye de dokunabilirsin.")
	var instruction := tr("Kıyafetin üzerinde ok yönünde kaydır.")
	_task(fold_count, "", instruction + "\n\n" + fold_help)
	_primary(direction_name, _animate_fold.bind(direction, WorkFlowUi.action_context(self)))

func _render_delivery() -> void:
	DeliveryResultsUi.render(self)

func _continue_delivery(expected_job_id: String, context: Dictionary = {}) -> void:
	if app_input_suspended or not _accept_work_action(context): return
	if active_view != "game" or modal_overlay.visible or game.phase != GameState.PHASE_DELIVERY or game.order_job_id != expected_job_id: return
	if game.save_blocked: return
	if not game.pending_chapter_notice().is_empty(): game.acknowledge_chapter_notice()
	if game.hearts > 0:
		game.reset()
	else:
		game.refresh_time()
		_set_active_view("home")

func _receipt_row(left: String, right: String, right_color: Color) -> HBoxContainer:
	var row := HBoxContainer.new()
	var left_label := _wrapping_label(left, 14, MUTED)
	left_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	left_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(left_label)
	row.add_child(_small_label(right, 14, right_color, true))
	return row

# --- Other views -------------------------------------------------------------

# --- Stain book -----------------------------------------------------------------

# The stain book has three tabs: stain pages, the care notebook and the traps.
func _render_atlas() -> void:
	if not selected_book_stain.is_empty():
		_render_stain_pages()
		return
	if not selected_care_card.is_empty():
		_render_care_cards()
		return
	var tabs := HFlowContainer.new()
	tabs.add_theme_constant_override("separation", 6)
	content.add_child(tabs)
	for tab in ["stains", "cards", "traps"]:
		var selected: bool = tab == book_tab
		var button := _button(tr({"stains": "Lekeler", "cards": "Bakım Defteri", "traps": "Tuzaklar"}[tab]), APPLY_GREEN if selected else PAPER, Color.WHITE if selected else INK)
		button.name = "BookTab_" + tab
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = Design.TOUCH_MIN
		button.add_theme_font_size_override("font_size", 13)
		button.pressed.connect(_set_book_tab.bind(tab))
		tabs.add_child(button)
	match book_tab:
		"cards":
			_render_care_cards()
		"traps":
			_render_traps()
		_:
			_render_stain_pages()

func _set_book_tab(tab: String) -> void:
	book_tab = tab
	selected_book_stain = ""
	selected_care_card = ""
	_queue_render()

func _open_book_tab(tab: String) -> void:
	book_origin = active_view if active_view in ["closet","room","game"] else "home"
	book_tab = tab
	selected_book_stain = ""
	selected_care_card = ""
	_set_active_view("atlas")

# Chapter access grants teaching immediately; discovery is a separate badge.
func _recipe_access(key: String) -> bool:
	return game.chapters.eligible_content().recipes.has(key)

func _recipe_chapter(key: String) -> int:
	for index in range(game.ChapterProgression.CHAPTERS.size()):
		if game.ChapterProgression.CHAPTERS[index].recipes.has(key): return index
	return -1

func _recipe_status(key: String) -> String:
	if not _recipe_access(key): return tr("Kilitli")
	if key == GameState.MASTERY_RECIPE:
		if game.recipe_delivery_count(key) == GameState.MASTERY_DELIVERIES:
			return tr("Teslim ustalığı")
	elif game.recipe_success_count(key) >= 3:
		return tr("Ustalaşıldı · 3 başarılı temizlik")
	if game.cleaned_variants.has(key): return tr("Temizlendi")
	if game.seen_stains.has(key): return tr("Görüldü · Öğreniliyor")
	return tr("Yeni · Henüz karşılaşılmadı")

func _render_stain_pages() -> void:
	if not selected_book_stain.is_empty():
		var key := selected_book_stain
		var back := _button(tr("Tüm lekeler"), CARD)
		back.pressed.connect(_select_book_stain.bind(""))
		content.add_child(back)
		if _recipe_access(key):
			content.add_child(_book_page(key.get_slice(":", 0), key.get_slice(":", 1)))
			var resume := _button(tr("Siparişe dön"), APPLY_GREEN, Color.WHITE)
			resume.pressed.connect(_set_active_view.bind("game"))
			content.add_child(resume)
		return
	var progress: Dictionary = game.chapter_summary(settings.language)
	var definitions: Array = game.ChapterProgression.CHAPTERS[progress.index].objectives
	for index in range(progress.objectives.size()):
		var objective: Dictionary = progress.objectives[index]
		var key: String = definitions[index].get("recipe", "")
		if objective.completed < objective.required and not key.is_empty() and _recipe_access(key):
			var goal := _choice_card(tr("Hedefin tarifini aç"), str(objective.text), PAPER, false)
			goal.pressed.connect(_select_book_stain.bind(key))
			content.add_child(goal)
			break
	var filters := HBoxContainer.new()
	content.add_child(filters)
	for id in ["all", "open", "new"]:
		var filter := _button(tr({"all": "Hepsi", "open": "Açık", "new": "Yeni"}[id]), CARD)
		filter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		filter.pressed.connect(func() -> void: book_filter = id; _queue_render())
		filters.add_child(filter)
	var variants := OptionButton.new()
	variants.custom_minimum_size.y = Design.TOUCH_MIN
	variants.add_item(tr("Bütün varyantlar"))
	var keys: Array[String] = [""]
	for base in GameState.STAIN_ATLAS:
		for option in base.variants:
			var key := StainCatalog.variant_key(base.id, option.id)
			keys.append(key)
			variants.add_item(tr(base.name) + " · " + tr(StainCatalog.variant(base.id, option.id).variant_label))
			if key == book_variant: variants.selected = keys.size() - 1
	variants.item_selected.connect(func(index: int) -> void: book_variant = keys[index]; _queue_render())
	content.add_child(variants)
	for entry in GameState.STAIN_ATLAS:
		for option in entry.variants:
			var key := StainCatalog.variant_key(entry.id, option.id)
			var recipe := StainCatalog.variant(entry.id, option.id)
			if not book_variant.is_empty() and book_variant != key: continue
			if book_filter == "open" and not _recipe_access(key): continue
			if book_filter == "new" and (not _recipe_access(key) or game.seen_stains.has(key)): continue
			var title := "%s · %s" % [tr(entry.name), tr(recipe.variant_label)]
			var accessible := _recipe_access(key)
			var note := _recipe_status(key) + " · " + tr(recipe.garment)
			if not accessible:
				var chapter := _recipe_chapter(key)
				note = tr("Henüz yayınlanmadı") if chapter < 0 else tr("Bölüm %d ile açılır") % (chapter + 1)
			var icon := UiIcon.new("book" if accessible else "lock", TITLE_BG if accessible else MUTED, 24)
			var page := _choice_card(title, note, PAPER, false, icon)
			page.name = "Recipe_" + key.replace(":", "_")
			if accessible:
				page.pressed.connect(_select_book_stain.bind(key))
			else:
				var index := _recipe_chapter(key)
				page.disabled = true
				var reason := tr("Henüz yayınlanmadı") if index < 0 else tr("Bölüm %d ile açılır") % (index + 1)
				page.tooltip_text = reason
				page.accessibility_name = title + " · " + reason
			content.add_child(page)

func _select_book_stain(stain_id: String) -> void:
	selected_book_stain = stain_id
	(content.get_parent() as ScrollContainer).scroll_vertical = 0
	_queue_render()

# One page per stain: every variant the player has met, as a numbered recipe
# with why each step works, what to avoid and a button that plays it.
# only_variant limits the page to one variant; brief drops the intro line.
func _book_page(stain_id: String, only_variant: String, brief := false) -> PanelContainer:
	var base: Dictionary = StainCatalog.stain(stain_id)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _paper_panel_style(14, 12))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	card.add_child(stack)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 8)
	stack.add_child(header)
	var name_label := _wrapping_label(tr(base.name), 23, INK)
	name_label.add_theme_font_override("font", display_font)
	name_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(name_label)
	if not only_variant.is_empty():
		var preview := StainCatalog.variant(stain_id, only_variant)
		if not preview.is_empty():
			var cloth := _art_layer(_stain_garment_texture(preview), 64, _stain_overlay_texture(stain_id))
			cloth.custom_minimum_size.x = 72
			cloth.name = "RecipeGarment"
			header.add_child(cloth)
	for option in base.variants:
		var key := StainCatalog.variant_key(stain_id, option.id)
		if (not only_variant.is_empty() and option.id != only_variant) or (only_variant.is_empty() and not _recipe_access(key)):
			continue
		var stain := StainCatalog.variant(stain_id, option.id)
		var tag := _wrapping_label("%s · %s · %s" % [tr(stain.variant_label), tr(stain.garment), tr(StainCatalog.FABRICS[stain.fabric].name)], 12, INK)
		stack.add_child(tag)
		if key == GameState.MASTERY_RECIPE:
			var progress: int = game.recipe_delivery_count(key)
			var earned := progress == GameState.MASTERY_DELIVERIES
			if not earned:
				stack.add_child(_wrapping_label(_recipe_status(key), 12, GREEN))
			var mastery := _wrapping_label(tr("Teslim ustalığı · %d/%d") % [progress, GameState.MASTERY_DELIVERIES], 13, GREEN if earned else INK)
			mastery.name = "RecipeDeliveryMastery"
			stack.add_child(mastery)
		else:
			stack.add_child(_wrapping_label(_recipe_status(key), 12, GREEN))
			stack.add_child(_wrapping_label(tr("Ustalık: aynı varyantta 3 başarılı temizlik · %d/3") % mini(3, game.recipe_success_count(key)), 12, MUTED))
		if not brief:
			stack.add_child(_wrapping_label(CareHints.principle_for(stain), 13, INK))
		stack.add_child(_recipe_rows(stain))
		for product_id in [stain.product_one, stain.product_two]:
			if product_id.is_empty(): continue
			var product: Dictionary = GameState.PRODUCTS[product_id]
			var link := _button(tr("Ürün: %s · %d doz · %d altın") % [tr(product.name), game.stock[product_id], product.price], SAGE_LIGHT)
			link.icon = _product_icon(product_id)
			link.expand_icon = true
			link.add_theme_constant_override("icon_max_width", 27)
			link.name = "RecipeProduct_" + product_id
			link.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			link.pressed.connect(_open_recipe_product.bind(product_id))
			stack.add_child(link)
		var caution := HBoxContainer.new()
		caution.add_theme_constant_override("separation", 6)
		caution.add_child(UiIcon.new("cross", RED, 14))
		caution.add_child(_wrapping_label(tr(stain.warning), 13, RED))
		stack.add_child(caution)
		var watch := _button(tr("Nasıl yapıldığını izle"), CARD)
		watch.name = "WatchRecipe_" + option.id
		watch.pressed.connect(_open_demo.bind(stain, false))
		stack.add_child(watch)
		if _recipe_access(key):
			var practice := _button(tr("Ücretsiz dene"), APPLY_GREEN, Color.WHITE)
			practice.name = "PracticeRecipe_" + key.replace(":", "_")
			practice.pressed.connect(_start_notebook_practice.bind(key))
			stack.add_child(practice)
	return card

# Notebook practice is independent of live orders, stock and discovery evidence.
func _start_notebook_practice(key: String) -> void:
	if app_input_suspended or not _recipe_access(key): return
	notebook_practice = NotebookPractice.begin(key, game.chapters.eligible_content().recipes)
	_render_notebook_practice()

func _render_notebook_practice() -> void:
	_render_care_lesson(notebook_practice,false)

func _render_care_lesson(lesson: RefCounted, paid: bool) -> void:
	if lesson == null: return
	_open_modal(tr("Bakım işi") if paid else tr("Ücretsiz pratik"), false, paid)
	if paid:
		paid_sheet_open = true
		paid_was_running = game.paid_care_running()
		var caption := modal_stack.get_child(0) as Label
		modal_stack.remove_child(caption)
		var header := HBoxContainer.new()
		header.add_theme_constant_override("separation", 8)
		modal_stack.add_child(header)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		caption.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		caption.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		header.add_child(caption)
		header.add_child(_side_job_reward(int(game.paid_care_job().gross), get_viewport_rect().size.y < 450, "PaidCareReward"))
	modal_stack.add_theme_constant_override("separation", 8)
	var generation := modal_generation
	var session := lesson
	var stain: Dictionary = session.recipe
	var heading := HBoxContainer.new()
	heading.add_theme_constant_override("separation",8)
	var title := _wrapping_label(tr(stain.name) + " · " + tr(stain.variant_label), 16, INK)
	title.name = "PracticeTitle"
	title.add_theme_font_override("font", display_font)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	var count := _small_label("%d/%d" % [mini(session.cursor+1,session.moves.size()),session.moves.size()],13,MUTED,true)
	count.name = "PracticeProgress"
	heading.add_child(count)
	modal_stack.add_child(heading)
	var compact: bool = get_viewport_rect().size.y < 450
	var body: BoxContainer = HBoxContainer.new() if compact else VBoxContainer.new()
	body.add_theme_constant_override("separation",10)
	modal_stack.add_child(body)
	var surface := StainDemo.new()
	surface.name = "PracticeGarment"
	surface.workshop = paid
	surface.custom_minimum_size = Vector2(140 if compact else 0,(134 if paid else 120) if compact or get_viewport_rect().size.y < 650 else 180)
	surface.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	surface.garment_texture = _stain_garment_texture(stain)
	surface.stain_texture = _stain_overlay_texture(stain.id)
	surface.stain_color = StainDemo.STAIN_COLORS.get(stain.id,Color("#7a4a22"))
	# Use the existing garment film renderer, but advance only on a deliberate tap.
	for index in range(session.moves.size()):
		var move: Dictionary = session.moves[index]
		var frame := {"kind":move.kind,"id":move.id,"opacity":1.0-float(index+1)/session.moves.size()}
		if move.kind == "product":
			frame.texture = _product_icon(move.id)
			frame.color = GameState.PRODUCTS[move.id].color
		surface.steps.append(frame)
	var stage: SideJobControl
	if paid and not session.completed():
		stage = _job_control()
		stage.name = "PaidCareStage"
		stage.focus_mode = Control.FOCUS_NONE
		stage.custom_minimum_size = surface.custom_minimum_size
		stage.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stage.accessibility_name = tr("Giyside çalış")
		for state in ["normal", "hover", "pressed"]:
			stage.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		body.add_child(stage)
		stage.add_child(surface)
		surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		surface.mouse_filter = Control.MOUSE_FILTER_IGNORE
	else:
		body.add_child(surface)
	surface.seek(session.cursor * StainDemo.STEP_SECONDS)
	var teaching := VBoxContainer.new()
	teaching.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	teaching.alignment = BoxContainer.ALIGNMENT_CENTER
	teaching.add_theme_constant_override("separation",8)
	body.add_child(teaching)
	if session.completed():
		var done := _wrapping_label(tr("İş tamamlandı!") if paid else tr("Pratik tamamlandı!"),20,GREEN)
		done.name = "PracticeCompleted"
		teaching.add_child(done)
		if paid:
			teaching.add_child(_small_label("+%d %s" % [game.paid_care_job().gross,tr("altın")],20,GREEN,true))
		var again := _button(tr("Yeni iş") if paid else tr("Tekrar dene"),APPLY_GREEN,Color.WHITE)
		if paid: again.disabled = not game.paid_care_running() or game.paid_care_count(game.order_job_id)+game.side_tasks_completed >= game.side_care_limit()
		if paid and again.disabled:
			teaching.add_child(_wrapping_label(tr("Bu siparişin bakım hakkı doldu."),13,MUTED))
		again.name = "PracticeAgain"
		again.pressed.connect(func() -> void:
			if not _practice_live(session,generation,paid): return
			if paid:
				game.next_paid_care(str(session.get_meta("job_id")))
				_open_paid_care()
			else: _start_notebook_practice(StainCatalog.variant_key(stain.id,stain.variant)))
		teaching.add_child(again)
	else:
		var move: Dictionary = session.current()
		var directions := {"soften":"Lekeyi yumuşat.","dab":"Lekeye tampon yap.","rub":"Lekeyi nazikçe ov.","rinse":"Lekeyi durula.","sprinkle":"Tozu lekenin üzerine serp.","soak":"Kumaşı suya bastır.","brush":"Kuruyan lekeyi fırçala.","paste":"Lekeye macun sür.","sun":"Kumaşı güneşe bırak.","squeeze":"Lekeye limon sık."}
		var instruction: String = tr("Lekeye %s uygula.") % tr(GameState.PRODUCTS[move.id].name) if move.kind == "product" else tr(directions.get(move.id,CareHints.ACTION_NAMES[move.id]))
		var prompt := _wrapping_label(instruction,18,INK)
		prompt.name = "PracticeInstruction"
		teaching.add_child(prompt)
		if move.kind == "product" and not paid:
			var tool := HBoxContainer.new()
			tool.add_theme_constant_override("separation",8)
			tool.add_child(_recipe_icon(move,32))
			var label := _wrapping_label(tr(GameState.PRODUCTS[move.id].name),14,INK)
			label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			tool.add_child(label)
			teaching.add_child(tool)
		var action_name: String = tr(CareHints.ACTION_NAMES.get(move.id,""))
		var apply := _button(tr("Uygula") if move.kind == "product" else action_name,APPLY_GREEN,Color.WHITE)
		apply.name = "PracticeApply"
		var commit := _practice_apply.bind(session, generation, session.cursor, weakref(apply), weakref(surface), paid)
		apply.pressed.connect(commit)
		if stage != null:
			var on_cloth := _practice_apply.bind(session, generation, session.cursor, weakref(apply), weakref(surface), paid, true)
			if move.kind == "product":
				var context := {"kind": "paid_care", "id": session.get_meta("job_id"), "step": session.cursor, "generation": generation}
				stage.drop_context = context
				var stage_ref: WeakRef = weakref(stage)
				var surface_ref: WeakRef = weakref(surface)
				stage.dropped.connect(func(_choice: String) -> void:
					var live_stage := stage_ref.get_ref() as SideJobControl
					var live_surface := surface_ref.get_ref() as StainDemo
					if live_stage != null and live_surface != null:
						live_surface.product_origin = live_stage.drop_position
						on_cloth.call())
				var tool := _job_control()
				tool.name = "PaidCareTool"
				tool.focus_mode = Control.FOCUS_NONE
				tool.custom_minimum_size.y = 54
				tool.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				tool.custom_minimum_size.x = 76
				tool.accessibility_name = tr(GameState.PRODUCTS[move.id].name)
				tool.mouse_default_cursor_shape = Control.CURSOR_DRAG
				tool.drag_context = context
				tool.drag_art = func() -> Control: return _texture_rect(_product_icon(move.id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
				var icon := _texture_rect(_product_icon(move.id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
				icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tool.add_child(icon)
				teaching.add_child(tool)
			else:
				stage.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				stage.stroke_axis = Vector2.DOWN if move.id in ["dab", "rinse", "soak"] else Vector2.RIGHT
				stage.stroke_finished.connect(on_cloth)
				var stage_ref: WeakRef = weakref(stage)
				stage.pressed.connect(func() -> void:
					var live_stage := stage_ref.get_ref() as SideJobControl
					if live_stage != null and not live_stage.suppress_tap:
						commit.call())
		teaching.add_child(apply)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation",8)
	if not session.completed():
		var watch := _button(tr("Göster"),CARD)
		watch.name = "PracticeWatch"
		watch.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if paid: watch.add_theme_font_size_override("font_size",13)
		watch.pressed.connect(func() -> void:
			if not _practice_live(session,generation,paid): return
			practice_demo_return = not paid
			paid_demo_return = paid
			_open_demo(stain,false))
		footer.add_child(watch)
		if paid:
			var cancel := _button(tr("İptal"),CARD)
			cancel.add_theme_font_size_override("font_size",13)
			cancel.name = "PaidCareCancel"
			cancel.pressed.connect(_confirm_paid_cancel.bind(str(session.get_meta("job_id")),generation))
			footer.add_child(cancel)
	var close := _button(tr("Kapat"),CARD)
	close.name = "PracticeClose"
	close.accessibility_name = tr("Deftere dön")
	if paid: close.add_theme_font_size_override("font_size",13)
	close.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	close.pressed.connect(func() -> void:
		if not _practice_live(session,generation,paid): return
		if paid: paid_lesson = null
		else: notebook_practice = null
		modal_overlay.hide())
	footer.add_child(close)
	modal_stack.add_child(footer)

func _practice_live(session: RefCounted, generation: int, paid: bool = false) -> bool:
	if app_input_suspended or not modal_overlay.visible or demo_overlay.visible or generation != modal_generation: return false
	return paid_lesson == session and game.paid_care_job().get("id") == str(session.get_meta("job_id","")) if paid else notebook_practice == session

func _practice_apply(session: RefCounted, generation: int, cursor: int, source: WeakRef, surface_ref: WeakRef, paid: bool = false, on_cloth := false) -> void:
	if not _practice_live(session,generation,paid) or session.cursor != cursor: return
	var button = source.get_ref()
	var surface = surface_ref.get_ref()
	if not is_instance_valid(button) or button.disabled or not is_instance_valid(surface): return
	button.disabled = true
	if settings.reduced_motion:
		_finish_practice_step(session,generation,cursor,paid)
		return
	var animation: Tween = surface.create_tween()
	var begin := cursor * StainDemo.STEP_SECONDS
	if paid and session.current().kind == "product":
		var tool := modal_stack.find_child("PaidCareTool", true, false) as Control
		if tool != null:
			if not on_cloth:
				var to_surface: Transform2D = surface.get_global_transform().affine_inverse()
				surface.product_origin = to_surface * tool.get_global_rect().get_center()
			tool.modulate.a = 0.42
	animation.tween_method(surface.seek, begin, (cursor + 1) * StainDemo.STEP_SECONDS - 0.01, 0.65)
	animation.tween_callback(_finish_practice_step.bind(session,generation,cursor,paid))

func _finish_practice_step(session: RefCounted, generation: int, cursor: int, paid: bool = false) -> void:
	if not _practice_live(session,generation,paid) or session.cursor != cursor: return
	var move: Dictionary = session.current()
	var cue := "apply" if move.kind == "product" else "light"
	if paid:
		if game.advance_paid_care(str(session.get_meta("job_id")), cursor):
			_play_feedback(true, "complete" if game.paid_care_job().status == "completed" else cue)
		_open_paid_care()
	elif session.attempt(move.kind, move.id, cursor):
		_play_feedback(true, "complete" if session.cursor == session.moves.size() else cue)
		_render_notebook_practice()

func _open_paid_care() -> void:
	game.begin_paid_care()
	var job: Dictionary = game.paid_care_job()
	paid_lesson = null
	if job.get("status") == "offered" and job.get("order_id") != game.order_job_id: job = {}
	if job.get("status") in ["accepted","completed"]:
		var lesson = NotebookPractice.begin(job.recipe,[job.recipe])
		lesson.cursor = job.cursor
		lesson.set_meta("job_id",job.id)
		if job.status == "completed" or (game.paid_care_running() and (lesson.current().kind != "product" or game.paid_care_materials().gold == 0)):
			paid_lesson = lesson
			_render_care_lesson(lesson,true)
			return
	_open_modal(tr("Bakım işi"), false, true)
	paid_sheet_open = true
	paid_was_running = game.paid_care_running()
	var ready_to_dry: bool = job.get("status") == "accepted" and game.phase == GameState.PHASE_DRY
	if ready_to_dry:
		var ready := _wrapping_label(tr("Yük hazır"), 18, INK)
		ready.name = "PaidCareLoadReady"
		modal_stack.add_child(ready)
	if job.is_empty():
		modal_stack.add_child(_wrapping_label(tr("Şimdilik yeni bakım işi yok."),16,INK))
	else:
		var recipe: Dictionary = StainCatalog.variant(job.recipe.get_slice(":",0),job.recipe.get_slice(":",1))
		modal_stack.add_child(_wrapping_label(str(job.customer)+" · "+tr(recipe.name)+" · "+tr(recipe.variant_label),17,INK))
		if job.status in ["offered","accepted"]:
			modal_stack.add_child(_small_label(tr("Ödeme: %d altın") % job.gross,20,GREEN,true))
		if job.status == "offered":
			var reason := tr("Önce açık küçük işi bitir.")
			if not game.paid_care_running(): reason = tr("Bakım için bir makine başlat.")
			elif game.paid_care_materials().gold > 0: reason = tr("Malzeme eksik.")
			elif game.paid_care_count(game.order_job_id)+game.side_tasks_completed >= game.side_care_limit(): reason = tr("Bu siparişin bakım hakkı doldu.")
			modal_stack.add_child(_wrapping_label(reason,16,INK))
		elif job.status == "accepted":
			modal_stack.add_child(_wrapping_label(tr("İşin saklandı. Sonraki yıkamada devam edebilirsin.") if not game.paid_care_running() else tr("Malzeme eksik."),16,INK))
			var abandon := _button(tr("İşi bırak"),CARD)
			abandon.name = "PaidCareCancel"
			abandon.pressed.connect(_confirm_paid_cancel.bind(str(job.id),modal_generation))
			modal_stack.add_child(abandon)
		else:
			modal_stack.add_child(_wrapping_label(tr("Teklif kapandı."),16,INK))
			var next := _button(tr("Yeni iş"),APPLY_GREEN,Color.WHITE)
			next.name = "PaidCareNext"
			next.pressed.connect(_paid_care_decision.bind(str(job.id),"next",modal_generation))
			modal_stack.add_child(next)
	_render_paid_care_restock(job)
	var close := _button(tr("Kurutmaya dön"), APPLY_GREEN, Color.WHITE) if ready_to_dry else _button(tr("Kapat"), CARD)
	close.name = "PaidCareClose"
	close.pressed.connect(func() -> void: modal_overlay.hide())
	modal_stack.add_child(close)

func _render_paid_care_restock(job: Dictionary) -> void:
	if job.is_empty(): return
	var quote: Dictionary = game.paid_care_recovery_quote()
	if quote.is_empty(): return
	modal_stack.add_theme_constant_override("separation",8)
	for item in quote.items:
		if int(item.missing) <= 0: continue
		var id: String = item.product_id
		var product: Dictionary = GameState.PRODUCTS[id]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation",8)
		row.add_child(_recipe_icon({"kind":"product","id":id},28))
		var label := _wrapping_label(tr(product.name)+" · "+tr("%d doz") % product.doses,13,INK)
		label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(label)
		var buy := _button(tr("Al · %d altın") % product.price,HONEY_LIGHT)
		buy.name = "PaidCareBuy_"+id
		buy.disabled = game.save_blocked or game.coins < product.price or not game.product_unlocked(id) or game.stock[id]+product.doses > game.shelf_capacity(id)
		buy.pressed.connect(_buy_paid_care_material.bind(id,str(job.id),game.order_job_id,weakref(buy),modal_generation))
		row.add_child(buy)
		modal_stack.add_child(row)
	if game.supply_sort_available():
		var earn := _button(tr("Altın kazan"),APPLY_GREEN,Color.WHITE)
		earn.name = "PaidCareEarn"
		earn.pressed.connect(_recover_paid_care.bind(str(job.id),modal_generation))
		modal_stack.add_child(earn)

func _buy_paid_care_material(product_id: String, paid_id: String, main_id: String, source: WeakRef, generation: int) -> void:
	if not _modal_action_live(generation) or not _live_purchase_source(source): return
	if game.order_job_id != main_id or game.paid_care_job().get("id") != paid_id: return
	var quote: Dictionary = game.paid_care_recovery_quote()
	var needed := false
	for item in quote.get("items",[]):
		if item.product_id == product_id and int(item.missing) > 0: needed = true
	if not needed: return
	source.get_ref().disabled = true
	game.buy_product(product_id,main_id)
	_open_paid_care()

func _recover_paid_care(paid_id: String, generation: int) -> void:
	if not _modal_action_live(generation) or game.paid_care_job().get("id") != paid_id: return
	if not game.supply_sort_available(): return
	if game.supply_sort_job().get("status") != "active": game.start_supply_sort()
	_open_supply_sort(false,paid_id)

func _return_from_supply_sort(paid_id: String, generation: int) -> void:
	if not _modal_action_live(generation): return
	var job: Dictionary = game.paid_care_job()
	if not paid_id.is_empty() and job.get("id") == paid_id and job.get("status") in ["offered","accepted"]:
		_open_paid_care()
	else: _open_home_materials_plan()

func _paid_care_decision(id: String, action: String, generation: int) -> void:
	if app_input_suspended or not modal_overlay.visible or generation != modal_generation: return
	match action:
		"accept": game.accept_paid_care(id)
		"decline": game.decline_paid_care(id)
		"next": game.next_paid_care(id)
	_open_paid_care()

func _confirm_paid_cancel(id: String, source_generation: int) -> void:
	if source_generation != modal_generation or not modal_overlay.visible: return
	if app_input_suspended or game.paid_care_job().get("id") != id or game.paid_care_job().get("status") != "accepted": return
	_open_modal(tr("İşi bırak"))
	modal_stack.add_child(_wrapping_label(tr("Bırakırsan harcanan dozlar geri gelmez."),16,INK))
	var confirm := _button(tr("İşi bırak"),Color("#c96461"),Color.WHITE)
	confirm.name = "PaidCareConfirmCancel"
	var generation := modal_generation
	confirm.pressed.connect(func() -> void:
		if app_input_suspended or generation != modal_generation or not modal_overlay.visible: return
		game.cancel_paid_care(id)
		_open_paid_care())
	modal_stack.add_child(confirm)
	var back := _button(tr("Geri"),CARD)
	back.pressed.connect(_open_paid_care)
	modal_stack.add_child(back)

# Product details are read-only until the player explicitly buys a gold package.
func _live_purchase_source(source: WeakRef) -> bool:
	var button = source.get_ref()
	return not app_input_suspended and is_instance_valid(button) and button is BaseButton and button.is_visible_in_tree() and not button.disabled

func _buy_product_from_ui(product_id: String, expected_job_id: String, source: WeakRef, refresh_recipe: bool = false) -> void:
	if game.save_blocked or expected_job_id != game.order_job_id or not _live_purchase_source(source): return
	# Debounce the old widget; a new displayed quote can sell another full pack.
	source.get_ref().disabled = true
	game.buy_product(product_id, expected_job_id)
	if refresh_recipe: _open_recipe_product(product_id)

func _open_recipe_product(product_id: String) -> void:
	_open_modal(tr(GameState.PRODUCTS[product_id].name))
	var details := _product_sheet_details(product_id)
	var product: Dictionary = GameState.PRODUCTS[product_id]
	var unlocked: bool = game.chapters.eligible_content().products.has(product_id)
	details.add_child(_paper_heading(tr("%d / %d doz") % [game.stock[product_id], game.shelf_capacity(product_id)], 16, HORIZONTAL_ALIGNMENT_CENTER))
	if unlocked:
		var buy := _paper_action(tr("%d doz al · %d altın") % [product.doses, product.price])
		buy.name = "RecipeProductBuy_" + product_id
		buy.disabled = game.save_blocked or game.coins < product.price or game.stock[product_id] + product.doses > game.shelf_capacity(product_id) or not game.product_unlocked(product_id)
		buy.pressed.connect(_buy_product_from_ui.bind(product_id, game.order_job_id, weakref(buy), true))
		modal_stack.add_child(buy)
		if game.coins < product.price:
			modal_stack.add_child(_wrapping_label(tr("Altın için sipariş tamamla."), 13, MUTED))
		elif game.stock[product_id] + product.doses > game.shelf_capacity(product_id):
			modal_stack.add_child(_wrapping_label(tr("Raf dolu; önce mevcut dozları kullan."), 13, MUTED))
	else:
		modal_stack.add_child(_wrapping_label(tr("İlgili bölümde açılır."), 13, MUTED))
	var close := _button(tr("Kitabı kapat"), CARD)
	close.pressed.connect(func() -> void: modal_overlay.hide())
	modal_stack.add_child(close)

# The recipe as numbered rows: the product or move icon, its name and why.
func _recipe_rows(stain: Dictionary) -> VBoxContainer:
	var rows := VBoxContainer.new()
	rows.add_theme_constant_override("separation", 6)
	var recipe := CareHints.recipe(stain)
	for index in range(recipe.size()):
		var entry: Dictionary = recipe[index]
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		rows.add_child(row)
		var number := _small_label(str(index + 1), 12, PAPER, true)
		var badge := PanelContainer.new()
		badge.add_theme_stylebox_override("panel", _panel_style(TITLE_BG, 11, Color.TRANSPARENT, 0, 7, 2))
		badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		badge.add_child(number)
		row.add_child(badge)
		row.add_child(_recipe_icon(entry, 30))
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.add_theme_constant_override("separation", 0)
		row.add_child(copy)
		var title := _wrapping_label(_recipe_step_name(stain, entry), 14, INK)
		title.add_theme_font_override("font", bold_font)
		copy.add_child(title)
		copy.add_child(_wrapping_label(CareHints.stain_step_why(stain, entry.step), 12, MUTED))
	return rows

# A compact left-to-right recipe for the care screen: done steps are ticked,
# the current one is outlined in gold.
func _recipe_strip(stain: Dictionary, current_step: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.name = "RecipeStrip"
	panel.add_theme_stylebox_override("panel", _panel_style(Color("#fffaf0"), 14, TILE_EDGE, 1, 6, 6))
	# Short screens keep only the icons; the task title names the current step.
	panel.add_child(_recipe_chips(stain, current_step, not Responsive.metrics(get_viewport_rect().size).compact_height))
	return panel

func _recipe_chips(stain: Dictionary, current_step: int, named := true) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var recipe := CareHints.recipe(stain)
	for index in range(recipe.size()):
		var entry: Dictionary = recipe[index]
		if index > 0:
			var arrow := CenterContainer.new()
			arrow.custom_minimum_size = Vector2(12, 0)
			arrow.add_child(UiIcon.new("right", Color("#ac96b4"), 13))
			row.add_child(arrow)
		var state := "next"
		if int(entry.step) < current_step:
			state = "done"
		elif int(entry.step) == current_step:
			state = "now"
		row.add_child(_recipe_chip(stain, entry, state, named))
	_ignore_mouse(row)
	return row

func _recipe_chip(stain: Dictionary, entry: Dictionary, state: String, named: bool) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	chip.accessibility_name = _recipe_step_name(stain, entry)
	var looks := {"done": [SAGE_LIGHT, Color("#a9c08f"), 1], "now": [Design.SELECTION_PAPER, Design.SELECTION_EDGE, 2], "next": [TILE, TILE_EDGE, 1]}
	var look: Array = looks[state]
	chip.add_theme_stylebox_override("panel", _panel_style(look[0], 12, look[1], look[2], 3, 5))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 2)
	chip.add_child(stack)
	var icon := CenterContainer.new()
	icon.add_child(_recipe_icon(entry, 26))
	stack.add_child(icon)
	if named:
		var label := _small_label(_recipe_step_name(stain, entry), 10 if get_viewport_rect().size.x < 360.0 else 11, INK if state != "next" else MUTED, true)
		label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		stack.add_child(label)
	if state == "done":
		var tick := Control.new()
		tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
		chip.add_child(tick)
		var check := UiIcon.new("check", GREEN, 14)
		check.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		check.position += Vector2(-3, 3)
		tick.add_child(check)
	return chip

func _recipe_icon(entry: Dictionary, extent: float) -> Control:
	if entry.kind == "product":
		var icon := _texture_rect(_product_icon(entry.id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		icon.custom_minimum_size = Vector2(extent, extent)
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		return icon
	return UiIcon.new(CareHints.ACTION_ICONS.get(entry.id, "timer"), TITLE_BG, extent * 0.82)

func _recipe_step_name(stain: Dictionary, entry: Dictionary) -> String:
	if entry.kind == "product":
		return tr(GameState.PRODUCTS[entry.id].name) + " · " + tr("1 doz")
	var label: String = tr(CareHints.ACTION_NAMES[entry.id])
	if int(entry.step) == GameState.STAIN_ACTION_TWO and int(stain.action_repeats) > 1:
		label += " ×%d" % int(stain.action_repeats)
	return label

# The book sits on the garment scene, so the tool dock keeps its height on short screens.
func _add_book_button(art: Control) -> void:
	var book := _button("", PAPER)
	book.name = "WorkBook"
	book.custom_minimum_size = Vector2(48, 48)
	book.tooltip_text = tr("Leke Kitabı")
	book.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	book.offset_left = -52
	book.offset_right = -4
	book.offset_top = 4
	book.offset_bottom = 52
	_center_child(book, UiIcon.new("book", TITLE_BG, 22))
	book.pressed.connect(_open_book_page)
	art.add_child(book)

# A new stain can replay its recipe film from the garment's top left corner.
func _add_demo_button(art: Control) -> void:
	var replay := _button("", PAPER)
	replay.name = "DemoReplay"
	replay.custom_minimum_size = Vector2(48, 48)
	replay.tooltip_text = tr("Tarifi izle")
	replay.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	replay.offset_left = 4
	replay.offset_right = 52
	replay.offset_top = 4
	replay.offset_bottom = 52
	_center_child(replay, UiIcon.new("play", TITLE_BG, 20))
	replay.pressed.connect(func() -> void: _open_demo(game.current_stain(), false))
	art.add_child(replay)

# Reading the book is free: it never lowers a piece's percent.
func _open_book_page() -> void:
	_open_recipe_help(game.current_stain())

func _open_recipe_help(stain: Dictionary) -> void:
	_open_modal(tr("LEKE KİTABI"))
	modal_stack.add_child(_book_page(stain.id, stain.variant, Responsive.metrics(get_viewport_rect().size).compact_height))
	var close := _button(tr("Kitabı kapat"), APPLY_GREEN, Color.WHITE)
	close.pressed.connect(func() -> void: modal_overlay.hide())
	modal_stack.add_child(close)

func _render_closet() -> void:
	if not selected_closet_product.is_empty() and _unlocked_product_ids().has(selected_closet_product):
		_render_product_detail(selected_closet_product)
		return
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	content.add_child(grid)
	for product_id in _unlocked_product_ids():
		var product: Dictionary = GameState.PRODUCTS[product_id]
		var card := PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card.add_theme_stylebox_override("panel", _paper_panel_style(9, 9))
		grid.add_child(card)
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", 4)
		card.add_child(stack)
		var icon := _texture_rect(_product_icon(product_id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		icon.custom_minimum_size = Vector2(0, 64)
		stack.add_child(icon)
		var name_label := _paper_heading(tr(product.name), 15, HORIZONTAL_ALIGNMENT_CENTER)
		stack.add_child(name_label)
		var max_doses: int = game.shelf_capacity(product_id)
		var stock: int = game.stock[product_id]
		stack.add_child(_small_label(tr("BİTTİ") if stock <= 0 else tr("%d / %d doz") % [stock, max_doses], 12, RED if stock <= 0 else Design.GREEN_DARK, false))
		var inspect := _button(tr("İncele"), CARD)
		inspect.accessibility_name = tr(product.name) + " · " + tr("İncele")
		inspect.name = "ClosetInspect_" + product_id
		inspect.pressed.connect(_select_closet_product.bind(product_id))
		stack.add_child(inspect)

func _select_closet_product(product_id: String) -> void:
	selected_closet_product = product_id
	(content.get_parent() as ScrollContainer).scroll_vertical = 0
	_queue_render()

func _render_product_detail(product_id: String) -> void:
	var product: Dictionary = GameState.PRODUCTS[product_id]
	var max_doses: int = game.shelf_capacity(product_id)
	var stock: int = game.stock[product_id]
	var detail_parent: Node = content
	if get_viewport_rect().size.x > get_viewport_rect().size.y:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		content.add_child(row)
		detail_parent = row
		var art := _art_layer(_product_icon(product_id), 110)
		art.custom_minimum_size.x = 110
		art.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(art)
	else:
		_stage([], _art_layer(_product_icon(product_id), 110))
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _paper_panel_style(14, 12))
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	detail_parent.add_child(card)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	card.add_child(stack)
	var heading := HBoxContainer.new()
	var title := _paper_heading(tr(product.name), 20)
	title.name = "ProductTitle_" + product_id
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	heading.add_child(title)
	var info := _button("i", CARD)
	info.custom_minimum_size = Vector2.ONE * Design.TOUCH_MIN
	info.name = "ProductInfo_" + product_id
	info.accessibility_name = tr("Ürün bilgisi")
	info.pressed.connect(_open_product_information.bind(product_id, weakref(info)))
	heading.add_child(info)
	stack.add_child(heading)
	stack.add_child(_small_label(tr("BİTTİ") if stock <= 0 else tr("%d / %d doz") % [stock, max_doses], 13, RED if stock <= 0 else Design.GREEN_DARK, true))
	if product_id in StainCatalog.HARSH_PRODUCTS:
		var warning := _wrapping_label(tr("İpekte ve yünde kullanma!"), 13, RED)
		warning.name = "ProductWarning_" + product_id
		stack.add_child(warning)
	var buy := _button("", APPLY_GREEN, Color.WHITE)
	buy.accessibility_name = tr("%d doz al · %d altın") % [product.doses, product.price]
	var price := HBoxContainer.new()
	price.add_theme_constant_override("separation",8)
	price.add_child(UiIcon.new("bottle", Color.WHITE, 17))
	price.add_child(_small_label(tr("%d doz") % product.doses, 14, Color.WHITE, true))
	price.add_child(UiIcon.new("coin", GOLD, 17))
	price.add_child(_small_label(str(product.price),16,Color.WHITE,true))
	_ignore_mouse(price)
	_center_child(buy,price)
	buy.name = "ClosetBuy_" + product_id
	buy.disabled = game.save_blocked or game.coins < product.price or stock + product.doses > max_doses or not game.product_unlocked(product_id)
	buy.pressed.connect(_buy_product_from_ui.bind(product_id, game.order_job_id, weakref(buy)))
	stack.add_child(buy)
	if stock + product.doses > max_doses:
		stack.add_child(_small_label(tr("Raf dolu"), 13, MUTED, false))
	elif game.coins < product.price:
		stack.add_child(_small_label(tr("%d altın eksik") % (product.price - game.coins), 13, RED, false))
	CatalogGoldUi.add_link(self, stack, "product", product_id, tr(product.name))

func _open_product_information(product_id: String, source: WeakRef) -> void:
	if not _live_purchase_source(source): return
	_open_modal(tr(GameState.PRODUCTS[product_id].name), true)
	var details := _product_sheet_details(product_id)
	var used_in := _stains_using(product_id)
	if not used_in.is_empty():
		details.add_child(_wrapping_label(tr("Tariflerde: %s") % ", ".join(used_in), 13, MUTED))
	var close := _paper_action(tr("Kapat"))
	close.name = "ProductInfoClose"
	close.pressed.connect(func() -> void: modal_overlay.hide())
	modal_stack.add_child(close)

func _product_sheet_details(product_id: String) -> VBoxContainer:
	var details := _paper_section(modal_stack)
	var art := _texture_rect(_product_icon(product_id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	art.custom_minimum_size.y = 82 if get_viewport_rect().size.y < 450.0 else 122
	details.add_child(art)
	details.add_child(_wrapping_label(tr(CareHints.PRODUCT_NOTES.get(product_id, "")), 14, INK))
	return details

func _unlocked_product_ids() -> Array[String]:
	return game.chapters.eligible_content().products

func _render_room() -> void:
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 8)
	content.add_child(tabs)
	for tab in ["stations", "equipment"]:
		var selected: bool = room_tab == tab
		var button := _paper_segment(tr("İstasyonlar") if tab == "stations" else tr("Ekipman"), selected)
		button.name = "RoomTab_" + tab
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.pressed.connect(_set_room_tab.bind(tab))
		tabs.add_child(button)
	if room_tab == "equipment":
		_render_equipment()
		return
	_render_machine_rental()
	var station_data := {
		"drying": ["Askı alanı", "Beklerken bir ek bakım işi al.", preload("res://assets/art/paper_laundry/drying_rack.webp")],
		"folding": ["Katlama rafı", "Beklerken bir ek bakım işi al.", preload("res://assets/art/paper_laundry/folding_shelf.webp")],
	}
	for station_id in ["drying", "folding"]:
		var info: Array = station_data[station_id]
		var cost := EconomyRules.upgrade_cost(station_id, game.station_slots(station_id))
		var upgrade := _button(tr("Tümü açıldı") if cost < 0 else tr("Alan aç · %d altın") % cost, HONEY_LIGHT)
		upgrade.disabled = cost < 0 or game.coins < cost
		upgrade.pressed.connect(game.upgrade_station.bind(station_id))
		_station_card(tr(info[0]), info[2], [_wrapping_label(tr("%d açık · %s") % [game.station_slots(station_id), tr(info[1])], 13, MUTED)], upgrade)
# One machine is owned; each of the others is rented on its own for a short
# while and can be rented again or extended as often as the player likes.
func _render_machine_rental() -> void:
	var now := int(Time.get_unix_time_from_system())
	var minutes := roundi(EconomyRules.MACHINE_RENTAL_SECONDS / 60.0)
	var rows := VBoxContainer.new()
	rows.name = "MachineRentals"
	rows.add_theme_constant_override("separation", 8)
	for slot in range(EconomyRules.RENTED_MACHINES):
		var renting: bool = game.wash_queue.rental_active(slot, now)
		var row := BoxContainer.new()
		row.vertical = get_viewport_rect().size.x < 320
		row.add_theme_constant_override("separation", 8)
		var slot_card := PanelContainer.new()
		slot_card.add_theme_stylebox_override("panel", _panel_style(TILE, 14, TILE_EDGE, 1, 8, 6))
		rows.add_child(slot_card)
		slot_card.add_child(row)
		var info := VBoxContainer.new()
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(info)
		var machine_name := _paper_heading(tr("Makine %d") % game.rented_machine_number(slot), 16)
		machine_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		info.add_child(machine_name)
		var state := _rental_pill(slot, now) if renting else _pill(tr("Kiralık değil"), CARD, MUTED, 11)
		state.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		info.add_child(state)
		var label := tr("Uzat · +%d dk · %d altın") if renting else tr("Kirala · %d dk · %d altın")
		var rent := _paper_action(label % [minutes, EconomyRules.MACHINE_RENTAL_PRICE])
		rent.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rent.size_flags_horizontal = Control.SIZE_FILL
		rent.custom_minimum_size.x = 123
		rent.add_theme_font_size_override("font_size", 14)
		rent.name = "RentMachine%d" % game.rented_machine_number(slot)
		rent.disabled = not game.can_rent_machine(slot, now) or game.coins < EconomyRules.MACHINE_RENTAL_PRICE
		rent.pressed.connect(game.rent_machine.bind(slot))
		row.add_child(rent)
	var summary := tr("Bir makine senin. Kiraladığın her makine bir yük daha yıkar.")
	_station_card(tr("Çamaşır makineleri"), WASHER_TEXTURE, [_wrapping_label(summary, 13, MUTED)], rows)

# A room card: art, a bold title with its details beside it, and one action.
func _station_card(title_text: String, texture: Texture2D, details: Array, action: Control) -> void:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _paper_panel_style(14, 12))
	content.add_child(card)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	card.add_child(stack)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	stack.add_child(row)
	var art := _texture_rect(texture, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	art.custom_minimum_size = Vector2(64, 64)
	row.add_child(art)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(copy)
	var title := _paper_heading(title_text, 18)
	copy.add_child(title)
	for detail in details:
		copy.add_child(detail)
	stack.add_child(action)

func _set_room_tab(tab: String) -> void:
	room_tab = tab
	(content.get_parent() as ScrollContainer).scroll_vertical = 0
	_queue_render()

# --- Hisset, care notebook and traps ----------------------------------------------

# Hisset: touching the garment reveals three touch cues; the player then names
# the fabric. The magnifier lamp can read the care label once per order.
# Hisset (only for a fabric the player has not named yet): pick up to two of
# the four tests, do each gesture on the garment, read how the cloth answers,
# then name the fabric. A wrong name costs a life.
func _render_feel() -> void:
	var stain: Dictionary = game.current_stain()
	var art := _art_layer(_stain_garment_texture(stain), _art_height(), _stain_overlay_texture(stain.id), 1.0)
	current_art = art
	current_texture = _stain_garment_texture(stain)
	var stage := _stage([], art)
	var heading := tr(stain.garment_kind) + " · " + tr("%d test hakkı") % game.fabric_tests_left()
	if game.order_stains.size() > 1:
		heading = tr("Leke %d / %d") % [game.stain_index + 1, game.order_stains.size()] + " · " + heading
	var status := _small_label(heading, 14, INK, false)
	content.add_child(status)
	var guided := _is_guided()
	var tested: bool = not game.fabric_tests.is_empty()
	var tests_left: int = game.fabric_tests_left()
	var tests: Container
	if page_layout.wide:
		tests = HBoxContainer.new()
		tests.add_theme_constant_override("separation", _ui_size(6))
	else:
		var grid := GridContainer.new()
		grid.columns = 4
		grid.add_theme_constant_override("h_separation", 6)
		tests = grid
	content.add_child(tests)
	if page_layout.compact_work:
		content.move_child(tests, stage.get_parent().get_index())
	for test_id in StainCatalog.FABRIC_TESTS:
		# The guided first order points at the first test.
		var nudge: bool = guided and not tested and feel_test.is_empty() and test_id == StainCatalog.FABRIC_TESTS[0]
		var button := _feel_test_button(test_id, nudge)
		# Out of tests: the ones not chosen are locked for this garment.
		button.disabled = tests_left == 0 and not game.fabric_tests.has(test_id)
		tests.add_child(button)
	if not feel_test.is_empty():
		var probe := FabricProbe.new()
		probe.test_id = feel_test
		probe.fabric_trait = game.fabric_trait(feel_test)
		probe.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		probe.performed.connect(_on_fabric_tested.bind(WorkFlowUi.action_context(self)))
		art.add_child(probe)
		_add_touch_cue(art)
	var instruction := tr("Bir test seç ve giyside dene.")
	if not feel_test.is_empty():
		instruction = tr("Giyside dene veya Testi uygula düğmesine dokun.")
	elif tests_left == 0:
		instruction = tr("Testler bitti. Bulduklarına göre kumaşı seç; yanlışı 1 can götürür.")
	elif tested:
		instruction = tr("Kumaşı seç veya bir test daha yap.")
	var explanation := tr("Sık: pamuk ve ipek ince, yün ve kot kalın.\nSu damlat: pamuk ve kot emer; ipek ve yünde boncuklanır.\nAvuçla: ipek serin, yün sıcak, pamuk ve kot ılık.\nIşığa tut: yalnız ipek parlar.") + "\n\n" + tr("Her yeni kumaşta 2 test hakkın var; hangilerini seçeceğin sana kalmış. Doğru bildiğin kumaş bir daha sorulmaz, yanlış tahmin 1 can götürür.") + "\n\n" + tr("Kumaşı bilmek önemli: ipekte ve yünde alkol ya da limon kullanma.")
	if not feel_test.is_empty(): explanation += "\n\n" + tr(FEEL_TEST_GESTURES[feel_test])
	_task(tr("Kumaşı hisset"), instruction, explanation)
	if not tested and feel_test.is_empty():
		_first_care_tip(art, "first_fabric_tip_seen_v1", tr("Test seç, giyside dene."), status)
	if not feel_test.is_empty():
		# A tap consumes exactly the same test as the gesture, never guesses fabric.
		var apply := _primary(tr("Testi uygula"), _on_fabric_tested.bind(feel_test, WorkFlowUi.action_context(self)))
		apply.name = "FeelTestApply"
		return
	if game.can_use_lamp():
		var lamp := _button(tr("Büyüteçli lamba · etiketi oku"), HONEY_LIGHT)
		lamp.pressed.connect(_perform_work_action.bind(game.use_lamp, WorkFlowUi.action_context(self)))
		task_actions.add_child(lamp)
	var revealed := _hint_level(guided) >= CareHints.LEVEL_REVEAL
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	task_actions.add_child(grid)
	for fabric_id in game.fabric_options():
		var option := _button(tr(StainCatalog.FABRICS[fabric_id].name), CARD)
		option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if revealed and tested and fabric_id == stain.fabric:
			_style_button(option, CARD, INK, APPLY_GREEN)
		option.disabled = not tested
		option.pressed.connect(_perform_work_action.bind(game.identify_fabric.bind(fabric_id), WorkFlowUi.action_context(self)))
		grid.add_child(option)

# One Hisset test: its name, then "?" or how the cloth answered.
func _feel_test_button(test_id: String, nudge: bool) -> Button:
	var done: bool = game.fabric_tests.has(test_id)
	var button := Button.new()
	button.name = "FeelTest_" + test_id
	button.custom_minimum_size = Vector2(0, 58)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var border := Color.TRANSPARENT
	if feel_test == test_id:
		border = GOLD
	elif nudge:
		border = APPLY_GREEN
	_style_button(button, SAGE_LIGHT if done else CARD, INK, border)
	var height := _ui_size(48 if page_layout.compact_height else 52)
	button.custom_minimum_size.y = height
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 0)
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	button.add_child(stack)
	var title := _small_label(tr(StainCatalog.FABRIC_TEST_NAMES[test_id]), 11 if page_layout.tight_landscape else 12, INK, true)
	title.name = "FabricTestCaption"
	button.accessibility_name = title.text
	if page_layout.wide:
		stack.offset_left = 4
		stack.offset_right = -4
		var font := title.get_theme_font("font")
		var text_width := font.get_string_size(title.text, HORIZONTAL_ALIGNMENT_LEFT, -1, title.get_theme_font_size("font_size")).x
		button.size_flags_stretch_ratio = maxf(Design.TOUCH_MIN, text_width + 12)
		title.autowrap_mode = TextServer.AUTOWRAP_WORD
	elif page_layout.compact_work:
		title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	else:
		title.clip_text = true
	stack.add_child(title)
	var answer := _small_label(tr(game.fabric_trait(test_id)) if done else "?", 13, GREEN if done else MUTED, done)
	if page_layout.wide:
		answer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(answer)
	_fit_button_height(button, stack, height, 8)
	_ignore_mouse(stack)
	button.pressed.connect(_select_feel_test.bind(test_id, WorkFlowUi.action_context(self)))
	return button

func _select_feel_test(test_id: String, context: Dictionary = {}) -> void:
	if not _accept_work_action(context): return
	if game.fabric_tests.has(test_id) or game.fabric_tests_left() == 0:
		return
	feel_test = "" if feel_test == test_id else test_id
	if _is_guided() and game.save_extensions.get("first_fabric_tip_seen_v1") != true:
		_dismiss_first_care_tip("first_fabric_tip_seen_v1")
	_queue_render()

func _on_fabric_tested(test_id: String, context: Dictionary = {}) -> void:
	if not _accept_work_action(context): return
	feel_test = ""
	game.perform_fabric_test(test_id)

# A tall choice with the icon above its label, so three fit side by side on phones.
func _icon_choice(title_text: String, icon_kind: String, color: Color) -> Button:
	var button := Button.new()
	var short_wide: bool = page_layout.short_wide
	var height := _ui_size(62 if short_wide else 80)
	button.custom_minimum_size = Vector2(Design.TOUCH_MIN, height)
	button.accessibility_name = title_text
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_style_button(button, color, INK)
	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.add_theme_constant_override("separation", 4)
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.offset_left = 4
	stack.offset_right = -4
	stack.offset_top = 4
	stack.offset_bottom = -4
	button.add_child(stack)
	var icon := CenterContainer.new()
	icon.add_child(UiIcon.new(icon_kind, TITLE_BG, _ui_size(21 if short_wide else 28)))
	stack.add_child(icon)
	var label := _small_label(title_text, 13, INK, true)
	label.name = "ChoiceCaption"
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(label)
	_fit_button_height(button, stack, height, 8)
	_ignore_mouse(stack)
	return button

# One status per load. The live timer sits beside its machine.
func _wash_queue_row(parent: Control, order_jobs: Array[Dictionary]) -> void:
	var queue := HFlowContainer.new()
	queue.alignment = FlowContainer.ALIGNMENT_CENTER
	queue.add_theme_constant_override("h_separation", 6)
	queue.add_theme_constant_override("v_separation", 6)
	parent.add_child(queue)
	var order: Array[String] = game.active_wash_order()
	for index in range(order.size()):
		var group: String = order[index]
		var job := {}
		for candidate in order_jobs:
			if candidate.group == group:
				job = candidate
		var prefix := "%d · %s · " % [index + 1, tr(GROUP_NAMES[group])]
		if job.is_empty():
			queue.add_child(_pill(prefix + (tr("seçildi") if group == game.selected_wash_group else tr("sırada")), CARD, MUTED, 12))
		elif job.status == "running":
			queue.add_child(_pill(prefix + tr("Yıkanıyor…"), HONEY_LIGHT, INK, 12))
		else:
			queue.add_child(_pill(prefix + tr("bitti"), SAGE_LIGHT, GREEN, 12))

func _receipt_piece_row(title_text: String, status: String, value: String, value_color: Color) -> BoxContainer:
	var row := BoxContainer.new()
	row.vertical = get_viewport_rect().size.x < 360
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.add_theme_constant_override("separation", 0)
	row.add_child(copy)
	# The name and status wrap so a long status never pushes the page past a small screen.
	copy.add_child(_wrapping_label(title_text, 14, INK))
	copy.add_child(_wrapping_label(status, 11, MUTED))
	var price := _wrapping_label(value, 13, value_color)
	price.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	price.add_theme_font_override("font",bold_font)
	price.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(price)
	return row

# Names of the stains whose (met) formulas use this product.
func _stains_using(product_id: String) -> Array[String]:
	var names: Array[String] = []
	for key in game.seen_stains:
		var stain: Dictionary = StainCatalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
		if product_id in [stain.product_one, stain.product_two] and not names.has(tr(stain.name)):
			names.append(tr(stain.name))
	return names

func _render_equipment() -> void:
	var compact: bool = page_layout.short_wide and get_viewport_rect().size.x >= 540
	var details := {
		"stain_drawer": ["Leke çekmecesi", "Her üründen rafta 3 paket durur.", HOME_NAV_CABINET],
		"magnifier_lamp": ["Büyüteçli lamba", "Her siparişte bir kez kumaşı etiketten okursun.", PaperArt.MAGNIFIER],
		"cat_cushion": ["Kedi minderi", "Süs · kedi arada uğrar.", preload("res://assets/art/home/cat_cushion_v01.png")],
	}
	for equipment_id in ["stain_drawer", "magnifier_lamp", "cat_cushion"]:
		var info: Array = details[equipment_id]
		var owned: bool = game.has_equipment(equipment_id)
		var price := int(EconomyRules.EQUIPMENT[equipment_id].price)
		var card := _paper_section(content)
		var panel := card.get_parent() as PanelContainer
		panel.name = "EquipmentCard_" + equipment_id
		if compact:
			panel.add_theme_stylebox_override("panel", _paper_panel_style(10, 6))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		card.add_child(row)
		var art := _texture_rect(info[2], TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		art.custom_minimum_size = Vector2(40, 40) if compact else Vector2(56, 54)
		row.add_child(art)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_child(copy)
		copy.add_child(_paper_heading(tr(info[0]), 16 if compact else 17))
		copy.add_child(_wrapping_label(tr(info[1]), 12, MUTED))
		if owned:
			var status := _pill(tr("Odada"), SAGE_LIGHT, GREEN, 13)
			status.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			card.add_child(status)
		else:
			var actions: BoxContainer = card
			if compact:
				actions = HBoxContainer.new()
				actions.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				actions.add_theme_constant_override("separation", 6)
				row.add_child(actions)
			var buy := _paper_action(tr("Al · %d altın") % price)
			buy.name = "EquipmentBuy_" + equipment_id
			buy.disabled = game.save_blocked or game.coins < price
			buy.pressed.connect(game.buy_equipment.bind(equipment_id))
			if compact:
				buy.autowrap_mode = TextServer.AUTOWRAP_OFF
				buy.add_theme_font_size_override("font_size", 13)
				buy.custom_minimum_size.y = 48
			actions.add_child(buy)
			CatalogGoldUi.add_link(self, actions, "equipment", equipment_id, tr(info[0]))

func _render_care_cards() -> void:
	if not selected_care_card.is_empty():
		var back := _button(tr("Tüm kartlar"), CARD)
		back.pressed.connect(_select_care_card.bind(""))
		content.add_child(back)
	for garment in StainCatalog.GARMENTS:
		if not selected_care_card.is_empty() and garment.id != selected_care_card:
			continue
		var data: Dictionary = StainCatalog.CARE_CARDS[garment.id]
		if selected_care_card.is_empty() and game.chapters.eligible_content().garments.has(garment.id):
			var thumbnail := _texture_rect(_garment_texture(garment.name), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
			thumbnail.custom_minimum_size = Vector2(48, 56)
			var open := _choice_card(tr(garment.name), tr("Bakım kartını aç"), PAPER, false, thumbnail)
			open.name = "CareCard_" + garment.id
			open.pressed.connect(_select_care_card.bind(garment.id))
			content.add_child(open)
			continue
		var card := PanelContainer.new()
		content.add_child(card)
		if not game.chapters.eligible_content().garments.has(garment.id):
			card.add_theme_stylebox_override("panel", _panel_style(Color("#e8e1d4"), 16, TILE_EDGE, 2, 14, 12))
			var closed := HBoxContainer.new()
			closed.add_theme_constant_override("separation", 10)
			card.add_child(closed)
			closed.add_child(UiIcon.new("lock", MUTED, 20))
			closed.add_child(_wrapping_label(tr(garment.name) + " · " + tr("Bakım bilgisi ilgili bölümle açılır."), 13, MUTED))
			continue
		card.add_theme_stylebox_override("panel", _paper_panel_style(14, 12))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		card.add_child(row)
		var art := _texture_rect(_garment_texture(garment.name), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		art.custom_minimum_size = Vector2(64, 64)
		row.add_child(art)
		var stack := VBoxContainer.new()
		stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stack.add_theme_constant_override("separation", 3)
		row.add_child(stack)
		var heading: String = tr(data.title) if data.title == garment.name else "%s · %s" % [tr(data.title), tr(garment.name)]
		var title := _wrapping_label(heading, 15, INK)
		title.add_theme_font_override("font", bold_font)
		stack.add_child(title)
		if game.care_cards.has(garment.id):
			stack.add_child(_wrapping_label(tr("Kusursuz teslim başarısı"), 12, GREEN))
		for index in range(data.rules.size()):
			stack.add_child(_wrapping_label("%d. %s" % [index + 1, tr(data.rules[index])], 13, INK))
		stack.add_child(_wrapping_label(tr("Sık hata: %s") % tr(data.miss), 12, RED))

func _select_care_card(garment_id: String) -> void:
	selected_care_card = garment_id if game.chapters.eligible_content().garments.has(garment_id) else ""
	(content.get_parent() as ScrollContainer).scroll_vertical = 0
	_queue_render()

func _render_traps() -> void:
	var alert := _paper_section(content)
	var lead := HBoxContainer.new()
	lead.add_theme_constant_override("separation", 8)
	alert.add_child(lead)
	lead.add_child(UiIcon.new("heart", RED, 23))
	lead.add_child(_wrapping_label(tr("Hatalar ücreti azaltır. Hasar, sipariş başına en fazla %d can götürür.") % EconomyRules.MAX_LIVES_LOST_PER_ORDER, 14, INK))
	var penalties := {
		"fabric_guess": EconomyRules.PENALTY_WRONG_FABRIC,
		"delivery": EconomyRules.MIN_PAID_ORDER_PERCENT,
		"fabric": EconomyRules.PENALTY_FABRIC_DAMAGE,
		"hot_water": EconomyRules.PENALTY_HOT_WATER,
		"move": EconomyRules.PENALTY_WRONG_MOVE,
		"wash_order": EconomyRules.PENALTY_WASH_ORDER,
		"program": EconomyRules.PENALTY_WRONG_PROGRAM,
		"drying": EconomyRules.PENALTY_WRONG_DRYING,
		"product": EconomyRules.PENALTY_WRONG_PRODUCT,
	}
	var symbols := {
		"fabric": "bottle", "hot_water": "drop", "product": "bottle",
		"move": "rub", "wash_order": "washer", "program": "washer",
		"drying": "hang", "fabric_guess": "touch", "delivery": "coin",
	}
	for trap in StainCatalog.TRAPS:
		var stack := _paper_section(content)
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		stack.add_child(row)
		var marker := PanelContainer.new()
		marker.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		marker.add_theme_stylebox_override("panel", _panel_style(ERROR_LIGHT, 14, Color.TRANSPARENT, 0, 7, 7))
		marker.add_child(UiIcon.new(symbols[trap.penalty], TITLE_BG, 22))
		row.add_child(marker)
		var copy := VBoxContainer.new()
		copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		copy.add_theme_constant_override("separation", 4)
		row.add_child(copy)
		copy.add_child(_paper_heading(tr(trap.title), 16))
		copy.add_child(_wrapping_label(tr(trap.result) % penalties[trap.penalty], 13, MUTED))

# --- Store ---------------------------------------------------------------------

func _open_store_for(product_id: String) -> void:
	store_origin = "game" if active_view == "game" else "workshop"
	game.reveal_store()
	store_focus_product = product_id
	_set_active_view("store")

func _return_to_order() -> void:
	store_focus_product = ""
	_set_active_view("game")

func _render_store() -> void:
	if not store_focus_product.is_empty():
		var back := _button(tr("Siparişe dön"), CARD)
		back.name = "StoreReturnToOrder"
		back.pressed.connect(_return_to_order)
		content.add_child(back)
	var info := _paper_section(content)
	info.add_child(_wrapping_label(tr("Ürünler altınla alınır. Burada yalnız altın paketleri bulunur."), 14, INK))
	if monetization.mock_mode:
		info.add_child(_wrapping_label(tr("Test mağazası: gerçek ödeme alınmaz."), 13, MUTED))
	elif not monetization.store_available:
		info.add_child(_wrapping_label(tr("Mağaza şu an kullanılamıyor."), 13, MUTED))
	if monetization.rewarded_ads_available:
		var ad := _paper_segment(tr("Reklam izle · +%d altın") % EconomyRules.REWARDED_AD_GOLD, false)
		ad.name = "GoldAdOffer"
		ad.disabled = not game.can_claim_rewarded_ad("gold_reward")
		ad.pressed.connect(_request_gold_ad.bind(weakref(ad)))
		info.add_child(ad)
	var offers := HBoxContainer.new()
	offers.add_theme_constant_override("separation", 8)
	content.add_child(offers)
	for store_id in MonetizationService.NEW_PURCHASE_IDS:
		_render_gold_offer(offers, store_id)

func _store_product_card(product_id: String) -> PanelContainer:
	var product: Dictionary = GameState.PRODUCTS[product_id]
	var store_id := EconomyRules.shelf_store_id(product_id)
	var focused := product_id == store_focus_product
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.add_theme_stylebox_override("panel", _panel_style(PAPER, 16, APPLY_GREEN if focused else TILE_EDGE, 4 if focused else 2, 10, 10))
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 4)
	card.add_child(stack)
	if focused:
		var tag := _pill(tr("Siparişin için gerekli"), APPLY_GREEN, Color.WHITE, 11)
		tag.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		stack.add_child(tag)
	var icon := _texture_rect(_product_icon(product_id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	icon.custom_minimum_size = Vector2(0, 56)
	stack.add_child(icon)
	var name_label := _wrapping_label(tr(product.name), 14, INK)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.add_theme_font_override("font", bold_font)
	stack.add_child(name_label)
	var missing: int = game.shelf_capacity(product_id) - int(game.stock[product_id])
	stack.add_child(_small_label(tr("Raf dolu") if missing <= 0 else tr("Rafı doldur · +%d doz") % missing, 12, MUTED if missing <= 0 else GREEN, false))
	var buy := _button(monetization.price_text(store_id), HONEY_LIGHT)
	buy.custom_minimum_size.y = Design.TOUCH_MIN
	buy.add_theme_font_size_override("font_size", 13)
	buy.disabled = not game.store_purchasable(store_id)
	buy.pressed.connect(monetization.request_purchase.bind(store_id))
	stack.add_child(buy)
	return card

func _render_gold_offer(parent: Node, store_id: String, quote: Dictionary = {}) -> void:
	var contextual := not quote.is_empty()
	var generation := modal_generation if contextual else -1
	var card := _paper_section(parent)
	if contextual:
		card.add_theme_constant_override("separation", 4)
	card.add_child(_gold_pack_art(store_id, (28 if page_layout.short_wide else 50) if contextual else 72))
	var title := _paper_heading(_store_item_name(store_id), 17 if contextual else 21, HORIZONTAL_ALIGNMENT_CENTER)
	card.add_child(title)
	if contextual:
		var missing_after := maxi(0, int(quote.missing) - int(EconomyRules.STORE_PRODUCTS[store_id].amount))
		var fit := _wrapping_label(tr("Hedefe yeter") if missing_after == 0 else tr("%d altın eksik kalır") % missing_after,
			12, GREEN if missing_after == 0 else MUTED)
		fit.name = "CatalogGoldFit_" + store_id
		fit.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card.add_child(fit)
	var priced: String = monetization.price_text(store_id).strip_edges()
	var text := tr("Fiyat bekleniyor") if priced.is_empty() else priced
	if monetization.mock_mode and not contextual:
		text = tr("Test işlemi")
	var buy := _paper_action(text)
	buy.name = "GoldOffer_" + store_id
	buy.accessibility_name = title.text + " · " + text
	if contextual:
		_style_button(buy, APPLY_GREEN, PAPER, Design.SAGE_EDGE, 18, 6)
		buy.add_theme_font_size_override("font_size", 14)
		buy.custom_minimum_size.y = 48
		if monetization.mock_mode:
			buy.accessibility_description = tr("Test fiyatları · Gerçek ödeme alınmaz.")
	buy.disabled = not monetization.store_available or priced.is_empty() or not game.store_purchasable(store_id) or not monetization.purchase_request().is_empty()
	buy.pressed.connect(_request_gold_pack.bind(store_id, weakref(buy), generation))
	card.add_child(buy)

func _request_gold_pack(store_id: String, source: WeakRef, generation: int) -> void:
	if not _live_purchase_source(source) or game.save_blocked:
		return
	if generation >= 0:
		if not _modal_action_live(generation) or catalog_gold_target.is_empty():
			return
		var quote: Dictionary = game.workshop_item_quote(catalog_gold_target.kind, catalog_gold_target.id)
		if quote.is_empty() or quote.missing <= 0:
			_return_to_catalog_item()
			return
	elif active_view != "store" or modal_overlay.visible:
		return
	if monetization.request_purchase(store_id) and not monetization.mock_mode and generation < 0:
		_queue_render()

func _gold_pack_art(store_id: String, height: float) -> TextureRect:
	var art := _texture_rect(PaperArt.GOLD_PACKS[store_id], TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	art.custom_minimum_size.y = height
	return art

func _store_item_name(store_id: String) -> String:
	return tr("%d altın") % EconomyRules.STORE_PRODUCTS[store_id].amount

func _open_catalog_gold(kind: String, id: String, item_title: String, source: WeakRef, generation: int) -> void:
	if view_transitioning or not catalog_gold_target.is_empty() or not _live_purchase_source(source):
		return
	match kind:
		"product":
			if active_view != "closet" or selected_closet_product != id or modal_overlay.visible: return
		"equipment":
			if active_view != "room" or room_tab != "equipment" or modal_overlay.visible: return
		"decor":
			if active_view != "decor" or not _modal_action_live(generation): return
	var quote: Dictionary = game.workshop_item_quote(kind, id)
	if quote.is_empty() or quote.missing <= 0:
		return
	catalog_gold_target = {"kind": kind, "id": id, "title": item_title}
	feedback_until = 0
	feedback_panel.hide()
	CatalogGoldUi.render(self, quote)

func _close_catalog_gold(generation: int) -> void:
	if _modal_action_live(generation) and not catalog_gold_target.is_empty():
		_return_to_catalog_item()

func _return_to_catalog_item(error := "") -> void:
	var target := catalog_gold_target
	catalog_gold_target = {}
	catalog_gold_request = ""
	catalog_gold_result = ""
	pending_purchase = ""
	modal_overlay.hide()
	feedback_until = 0
	feedback_panel.hide()
	# The catalog view remains underneath checkout. Only the decor preview
	# needs to be rebuilt because its panel is also a modal.
	if target.get("kind") == "decor" and active_view == "decor":
		WorkshopDecorUi.open_preview(self, target.id, error)
	elif not error.is_empty():
		game.feedback = error
		_show_notice("bad")
	else:
		_queue_render()
	if target.get("kind") == "equipment":
		_show_returned_equipment.call_deferred(str(target.id))

func _show_returned_equipment(id: String) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if active_view != "room" or room_tab != "equipment" or modal_overlay.visible:
		return
	var scroll := content.get_parent() as ScrollContainer
	var card := content.find_child("EquipmentCard_" + id, true, false) as Control
	var purchase := content.find_child("EquipmentBuy_" + id, true, false) as Control
	if is_instance_valid(card) and card.size.y <= scroll.size.y:
		scroll.ensure_control_visible(card)
	elif is_instance_valid(purchase):
		scroll.ensure_control_visible(purchase)

func _unhandled_input(event: InputEvent) -> void:
	if not catalog_gold_target.is_empty() and modal_overlay.visible and event.is_action_pressed("ui_cancel"):
		_close_catalog_gold(modal_generation)
		get_viewport().set_input_as_handled()

# --- Settings ------------------------------------------------------------------

func _render_settings() -> void:
	if bool(game.migration_info.get("legacy_access", false)):
		var legacy := _paper_section(content)
		legacy.add_child(_wrapping_label(tr("Eski içerik hakların korundu. Bölüm hedefleri zorunlu değil."), 13, INK))
		var mode := _button(tr("Bölüm hedeflerini takip et") if game.legacy_free_play else tr("Eski içeriklerle serbest oyna"), PAPER)
		mode.name = "LegacyPlayMode"
		mode.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		mode.tooltip_text = tr("Seçimin sonraki siparişlerde geçerli; açık sepet değişmez.")
		mode.pressed.connect(game.set_legacy_free_play.bind(not game.legacy_free_play))
		legacy.add_child(mode)
	var language_card := _paper_section(content, "Dil · Language")
	var languages := HBoxContainer.new()
	languages.add_theme_constant_override("separation", 8)
	language_card.add_child(languages)
	for code in AppSettings.LANGUAGES:
		var selected: bool = settings.language == code
		# Language names stay in their own language.
		var option := _paper_segment({"tr": "Türkçe", "en": "English"}[code], selected)
		option.name = "SettingsLanguage_" + code
		option.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		option.pressed.connect(_set_language.bind(code))
		languages.add_child(option)
	var audio := _paper_section(content, tr("Ses ve titreşim"))
	audio.add_child(_setting_control(tr("Ses efektleri"), "", settings.sound_enabled, "sound"))
	audio.add_child(_setting_control(tr("Titreşim"), tr("Telefonlarda hafif dokunsal geri bildirim."), settings.haptics_enabled, "haptics"))
	var motion := _paper_section(content)
	motion.add_child(_setting_control(tr("Hareketi azalt"), tr("Ortam hareketlerini durdurur ve geçişleri kısaltır."), settings.reduced_motion, "reduced_motion"))
	var reminders := _paper_section(content)
	reminders.add_child(_setting_control(tr("Bildirim al"), tr("Yıkama bittiğinde ve canların dolduğunda."), settings.notifications_enabled, "notifications"))
	if dev_tools_enabled:
		# Developer copy stays Turkish and is kept out of the translation table.
		var dev_title := _section_title("Geliştirici")
		dev_title.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		content.add_child(dev_title)
		var dev_row := _toggle_row("DEV düğmesi", "Yalnız geliştirme sürümünde görünür; sağ kenardaki sekmeyi gösterir.", not settings.dev_button_hidden, "dev_button")
		_keep_untranslated(dev_row)
		content.add_child(dev_row)

# A panel (not a button card) so long notes grow the row instead of overflowing it.
func _toggle_row(title_text: String, note_text: String, enabled: bool, setting_id: String) -> PanelContainer:
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _paper_panel_style(12, 8))
	card.add_child(_setting_control(title_text, note_text, enabled, setting_id))
	return card

func _setting_control(title_text: String, note_text: String, enabled: bool, setting_id: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var copy := VBoxContainer.new()
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copy.add_theme_constant_override("separation", 2)
	row.add_child(copy)
	var title := _wrapping_label(title_text, 15, INK)
	title.add_theme_font_override("font", bold_font)
	copy.add_child(title)
	if not note_text.is_empty():
		copy.add_child(_wrapping_label(note_text, 12, MUTED))
	var toggle := _paper_segment(tr("Açık") if enabled else tr("Kapalı"), enabled)
	toggle.name = "SettingsToggle_" + setting_id
	toggle.accessibility_name = title_text + " · " + toggle.text
	toggle.size_flags_horizontal = Control.SIZE_FILL
	toggle.custom_minimum_size.x = 72
	toggle.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	toggle.pressed.connect(_set_setting.bind(setting_id, not enabled))
	row.add_child(toggle)
	return row

func _set_setting(setting_id: String, enabled: bool) -> void:
	match setting_id:
		"sound":
			settings.sound_enabled = enabled
			feedback_fx.sound_enabled = enabled
		"haptics":
			settings.haptics_enabled = enabled
			feedback_fx.haptics_enabled = enabled
		"reduced_motion":
			settings.reduced_motion = enabled
			care_motion.duration_scale = 0.65 if enabled else 1.0
		"notifications":
			# A device plugin would ask for notification permission here.
			settings.notifications_enabled = enabled
			notifications.enabled = enabled
			if not enabled:
				notifications.cancel_all()
		"dev_fast_wash":
			settings.dev_fast_wash = enabled
		"dev_skip_ads":
			settings.dev_skip_ads = enabled
		"dev_infinite_lives":
			settings.dev_infinite_lives = enabled
		"dev_infinite_stock":
			settings.dev_infinite_stock = enabled
		"dev_button":
			settings.dev_button_hidden = not enabled
			dev_button.visible = dev_tools_enabled and active_view not in ["home", "dev"] and enabled
	_apply_dev_boosts()
	_save_settings()
	_queue_render()

func _set_language(code: String) -> void:
	if code == settings.language:
		return
	settings.language = code
	Localization.set_language(code)
	_save_settings()
	game.feedback = tr("Dil değiştirildi.")
	_queue_render()

func _save_settings() -> void:
	if not preview_mode:
		settings.save_to_disk()

func _section_title(text: String) -> Label:
	var label := _small_label(text, 15, TITLE_BG, true)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	return label

# --- Developer area (debug builds only) --------------------------------------

func _apply_dev_boosts() -> void:
	if not dev_tools_enabled:
		DevTools.apply_boosts(game, false, false, false)
		return
	DevTools.apply_boosts(game, settings.dev_fast_wash, settings.dev_infinite_lives, settings.dev_infinite_stock)

# Developer copy stays Turkish and is kept out of the translation table.
func _render_dev() -> void:
	var panel := VBoxContainer.new()
	panel.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	panel.add_theme_constant_override("separation", 10)
	content.add_child(panel)
	var now := int(Time.get_unix_time_from_system())
	panel.add_child(_wrapping_label("Yalnız geliştirme sürümünde görünür; yayın sürümünde bu alan yoktur. Güçlendirmeler bu cihazda saklanır.", 13, MUTED))
	var back := _button("Siparişe dön", CARD)
	back.pressed.connect(_set_active_view.bind("game"))
	panel.add_child(back)
	var hide_button := _button("DEV düğmesini gizle", CARD)
	hide_button.name = "HideDevButton"
	hide_button.pressed.connect(_hide_dev_button)
	panel.add_child(hide_button)
	panel.add_child(_wrapping_label("Geri açmak için: Ayarlar → Geliştirici → DEV düğmesi.", 12, MUTED))

	panel.add_child(_section_title("Altın · şu an %d" % game.coins))
	var coin_row := HBoxContainer.new()
	coin_row.add_theme_constant_override("separation", 6)
	panel.add_child(coin_row)
	for amount in [100, 1000, 10000]:
		var add := _button("+%d" % amount, HONEY_LIGHT)
		add.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		add.pressed.connect(func() -> void: DevTools.add_coins(game, amount))
		coin_row.add_child(add)
	var custom_row := HBoxContainer.new()
	custom_row.add_theme_constant_override("separation", 6)
	panel.add_child(custom_row)
	dev_coin_input = LineEdit.new()
	dev_coin_input.placeholder_text = "Miktar (ör. 2500 veya -500)"
	dev_coin_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	dev_coin_input.custom_minimum_size.y = 50
	dev_coin_input.virtual_keyboard_type = LineEdit.KEYBOARD_TYPE_NUMBER
	dev_coin_input.add_theme_stylebox_override("normal", _panel_style(PAPER, 14, TILE_EDGE, 2, 12, 8))
	dev_coin_input.add_theme_stylebox_override("focus", _panel_style(PAPER, 14, GOLD, 2, 12, 8))
	dev_coin_input.add_theme_color_override("font_color", INK)
	dev_coin_input.add_theme_color_override("font_placeholder_color", MUTED)
	dev_coin_input.text_submitted.connect(func(_text: String) -> void: _dev_add_custom_coins())
	custom_row.add_child(dev_coin_input)
	var custom_add := _button("Ekle", APPLY_GREEN, Color.WHITE)
	custom_add.pressed.connect(_dev_add_custom_coins)
	custom_row.add_child(custom_add)

	panel.add_child(_section_title("Güçlendirmeler"))
	panel.add_child(_toggle_row("Hızlı yıkama", "Her yük %d sn yıkanır (yeni başlayan yükler)." % DevTools.FAST_WASH_SECONDS, settings.dev_fast_wash, "dev_fast_wash"))
	panel.add_child(_toggle_row("Reklamları atla", "Test reklamı beklenmeden ödül verilir.", settings.dev_skip_ads, "dev_skip_ads"))
	panel.add_child(_toggle_row("Sınırsız can", "Reddedilen teslimat can götürmez.", settings.dev_infinite_lives, "dev_infinite_lives"))
	panel.add_child(_toggle_row("Ürünler bitmez", "Formül ve yan işler doz harcamaz.", settings.dev_infinite_stock, "dev_infinite_stock"))

	panel.add_child(_section_title("Hızlı işlemler"))
	var actions := GridContainer.new()
	actions.columns = 2
	actions.add_theme_constant_override("h_separation", 6)
	actions.add_theme_constant_override("v_separation", 6)
	panel.add_child(actions)
	var quick := [
		["Canları doldur", func() -> void: DevTools.refill_lives(game)],
		["Tüm rafları doldur", func() -> void: DevTools.fill_all_shelves(game)],
		["Yıkamayı bitir", func() -> void: DevTools.finish_washes(game, int(Time.get_unix_time_from_system()))],
		["Reklam haklarını yenile", func() -> void: DevTools.reset_product_ads(game)],
		["İstasyon + ekipman", func() -> void: DevTools.max_stations(game, int(Time.get_unix_time_from_system()))],
		["Kitabı tamamen aç", func() -> void: DevTools.discover_all_stains(game)],
	]
	for entry in quick:
		var action := _button(entry[0], CARD)
		action.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		action.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		action.add_theme_font_size_override("font_size", 13)
		action.pressed.connect(entry[1])
		actions.add_child(action)

	panel.add_child(_section_title("Bölüme atla"))
	panel.add_child(_wrapping_label("Seçilen bölümde yeni bir sipariş başlar; açık sipariş silinir.", 12, MUTED))
	var stages := GridContainer.new()
	stages.columns = 2
	stages.add_theme_constant_override("h_separation", 6)
	stages.add_theme_constant_override("v_separation", 6)
	panel.add_child(stages)
	var current_stage: int = game.chapters.current_index()
	for stage in range(game.ChapterProgression.CHAPTERS.size()):
		var selected := stage == current_stage
		var option := _button(game.ChapterProgression.CHAPTERS[stage].get(settings.language, game.ChapterProgression.CHAPTERS[stage].tr), APPLY_GREEN if selected else PAPER, Color.WHITE if selected else INK)
		option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		option.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		option.add_theme_font_size_override("font_size", 12)
		option.pressed.connect(func() -> void: DevTools.jump_to_stage(game, stage))
		stages.add_child(option)

	panel.add_child(_section_title("Bölüm hedefini tamamla"))
	for objective in game.chapter_summary(settings.language).objectives:
		var complete := _button(str(objective.text), PAPER)
		complete.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		complete.disabled = objective.completed >= objective.required
		complete.pressed.connect(DevTools.complete_chapter_objective.bind(game, str(objective.id)))
		panel.add_child(complete)

	panel.add_child(_section_title("Durum"))
	panel.add_child(_wrapping_label("Tamamlanan sipariş: %d · Aşama: %s\nBugünkü ürün reklamı hakkı: %d / %d · Mağaza %s\nMağaza ve reklamlar test modunda; gerçek ödeme ve reklam ağı yok." % [
		game.completed_orders, game.chapter_summary(settings.language).title,
		game.product_ads_left(now), EconomyRules.PRODUCT_AD_DAILY_LIMIT,
		"açık" if _view_unlocked("store") else "kilitli"], 13, INK))

	panel.add_child(_section_title("Bildirimler (test)"))
	var lines: Array[String] = []
	for entry in notifications.pending:
		lines.append("Bekliyor · %d sn sonra · %s" % [maxi(0, int(entry.fire_at) - now), entry.title])
	for entry in notifications.delivered_log:
		lines.append("Gösterildi · %s: %s" % [entry.title, entry.body])
	panel.add_child(_wrapping_label("\n".join(lines) if not lines.is_empty() else "Bekleyen ya da gösterilen bildirim yok. Oyundan çıkınca planlanır, dönünce zamanı gelenler burada listelenir.", 13, INK))
	var plan := _button("Şimdi planla (çıkış gibi)", CARD)
	plan.pressed.connect(func() -> void:
		notifications.schedule_for_game(game, int(Time.get_unix_time_from_system()))
		_queue_render())
	panel.add_child(plan)

	panel.add_child(_section_title("Kayıt"))
	var reset := _button("Emin misin? Tekrar dokun: ilerleme silinir" if dev_reset_armed else "İlerlemeyi sıfırla", ERROR_LIGHT if dev_reset_armed else CARD)
	reset.pressed.connect(_dev_reset_progress)
	panel.add_child(reset)

func _hide_dev_button() -> void:
	settings.dev_button_hidden = true
	_save_settings()
	_set_active_view("home")

func _keep_untranslated(node: Node) -> void:
	node.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	for child in node.get_children():
		_keep_untranslated(child)

func _dev_add_custom_coins() -> void:
	if dev_coin_input == null or not dev_coin_input.text.strip_edges().is_valid_int():
		game.feedback = "Geçerli bir tam sayı gir."
		_show_notice("bad")
		return
	DevTools.add_coins(game, int(dev_coin_input.text.strip_edges()))

func _dev_reset_progress() -> void:
	if not dev_reset_armed:
		dev_reset_armed = true
		_queue_render()
		return
	dev_reset_armed = false
	notifications.cancel_all()
	DevTools.reset_progress(game)

# --- Mock store sheet and rewarded ad ----------------------------------------

func _build_modal_overlay() -> void:
	modal_overlay = Control.new()
	# Home branding sits at z=2; sheets must cover it and keep tabs readable.
	modal_overlay.z_index = 3
	modal_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(modal_overlay)
	var shade := ColorRect.new()
	shade.color = Design.SHEET_SHADE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_overlay.add_child(shade)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for edge in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + edge, 24)
	modal_overlay.add_child(margin)
	var center := VBoxContainer.new()
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(center)
	var card := PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	card.add_theme_stylebox_override("panel", _paper_panel_style(20, 20))
	center.add_child(card)
	modal_scroll = ScrollContainer.new()
	modal_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	card.add_child(modal_scroll)
	modal_stack = VBoxContainer.new()
	modal_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	modal_stack.add_theme_constant_override("separation", 14)
	modal_scroll.add_child(modal_stack)
	modal_overlay.hide()

func _open_modal(caption: String, reserve_scrollbar := false, work_sheet := false) -> void:
	var card := modal_scroll.get_parent() as PanelContainer
	card.add_theme_stylebox_override("panel", _paper_panel_style(20, 20))
	life_sheet_open = false
	modal_generation += 1
	# Long wrapping receipts must keep the same text width when the scrollbar
	# appears. Reserving its width avoids repeated container-size oscillation.
	modal_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_RESERVE if reserve_scrollbar else ScrollContainer.SCROLL_MODE_AUTO
	recovery_sheet_open = false
	paid_sheet_open = false
	_clear(modal_stack)
	modal_stack.add_theme_constant_override("separation", 14)
	help_overlay.hide()
	modal_scroll.scroll_vertical = 0
	var compact := get_viewport_rect().size.y < 450.0
	var heading := _paper_heading(caption, (15 if compact else 17) if work_sheet else (18 if compact else 22), HORIZONTAL_ALIGNMENT_CENTER)
	heading.name = "SheetTitle"
	modal_stack.add_child(heading)
	modal_overlay.visible = not app_input_suspended
	_fit_modal_to_screen()

# Every sheet starts at the tallest size that fits and shrinks to its content
# once the text has wrapped (hidden for that one frame); a sheet taller than
# the screen scrolls, so its buttons are never cut off.
func _fit_modal_to_screen() -> void:
	var card := modal_scroll.get_parent() as PanelContainer
	card.custom_minimum_size.x = minf(get_viewport_rect().size.x - 48.0, _ui_size(580))
	modal_scroll.custom_minimum_size.y = _modal_max_height()
	modal_overlay.modulate.a = 0.0
	_fit_modal.call_deferred()

func _modal_max_height() -> float:
	var card := modal_scroll.get_parent() as PanelContainer
	var padding := card.get_theme_stylebox("panel").get_minimum_size().y
	return maxf(120.0, get_viewport_rect().size.y - 48.0 - padding)

func _fit_modal() -> void:
	await get_tree().process_frame
	if modal_overlay.visible:
		modal_scroll.custom_minimum_size.y = minf(_modal_max_height(), modal_stack.get_combined_minimum_size().y)
	modal_overlay.modulate.a = 1.0

# --- Recipe film -------------------------------------------------------------

func _build_demo_overlay() -> void:
	demo_overlay = Control.new()
	demo_overlay.name = "DemoOverlay"
	demo_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(demo_overlay)
	var shade := ColorRect.new()
	shade.color = Design.SHEET_SHADE
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	demo_overlay.add_child(shade)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	demo_overlay.add_child(center)
	demo_card = PanelContainer.new()
	demo_card.add_theme_stylebox_override("panel", _paper_panel_style(16, 14))
	center.add_child(demo_card)
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 8)
	demo_card.add_child(stack)
	demo_caption = _small_label("", 12, MUTED, true)
	stack.add_child(demo_caption)
	demo_title = _paper_heading("", 22, HORIZONTAL_ALIGNMENT_CENTER)
	stack.add_child(demo_title)
	demo_intro = _wrapping_label("", 13, INK)
	demo_intro.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(demo_intro)
	demo_body = BoxContainer.new()
	demo_body.add_theme_constant_override("separation", 12)
	stack.add_child(demo_body)
	demo_view = StainDemo.new()
	demo_view.name = "StainDemo"
	demo_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	demo_view.step_started.connect(_on_demo_step)
	demo_view.finished.connect(_on_demo_finished)
	demo_body.add_child(demo_view)
	var side := VBoxContainer.new()
	side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	side.add_theme_constant_override("separation", 6)
	demo_body.add_child(side)
	demo_chips = HBoxContainer.new()
	side.add_child(demo_chips)
	demo_step_title = _paper_heading("", 16, HORIZONTAL_ALIGNMENT_CENTER)
	side.add_child(demo_step_title)
	demo_step_why = _wrapping_label("", 13, MUTED)
	demo_step_why.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	demo_step_why.custom_minimum_size.y = 36
	side.add_child(demo_step_why)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 8)
	stack.add_child(buttons)
	var replay := _button("Tekrar izle", CARD)
	replay.name = "DemoAgain"
	replay.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	replay.pressed.connect(func() -> void: demo_view.play())
	buttons.add_child(replay)
	demo_primary = _paper_action("")
	demo_primary.name = "DemoClose"
	demo_primary.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	demo_primary.pressed.connect(_close_demo)
	buttons.add_child(demo_primary)
	demo_overlay.hide()

# Plays a stain's recipe. first_time marks the automatic opening for a stain
# the player has never cleaned; the replay button and the book pass false.
func _open_demo(stain: Dictionary, first_time: bool) -> void:
	if app_input_suspended: return
	if stain.is_empty() or care_motion.busy:
		return
	if first_time and (active_view != "game" or game.phase != GameState.PHASE_FORMULA):
		return
	help_overlay.hide()
	modal_overlay.hide()
	demo_stain = stain
	demo_first_time = first_time
	demo_origin = active_view
	demo_recipe = CareHints.recipe(stain)
	var film: Array[Dictionary] = []
	for entry in demo_recipe:
		var step := {"kind": entry.kind, "id": entry.id, "opacity": STAIN_LEFT_AFTER_STEP[int(entry.step)]}
		if entry.kind == "product":
			step.texture = _product_icon(entry.id)
			step.color = GameState.PRODUCTS[entry.id].color
		film.append(step)
	demo_view.garment_texture = _stain_garment_texture(stain)
	demo_view.stain_texture = _stain_overlay_texture(stain.id)
	demo_view.stain_color = StainDemo.STAIN_COLORS.get(stain.id, Color("#7a4a22"))
	demo_view.steps = film
	demo_caption.text = tr("YENİ LEKE · ÖNCE BİR İZLE") if first_time else tr("TARİFİ İZLE")
	demo_title.text = "%s · %s" % [tr(stain.name), tr(stain.variant_label)]
	demo_intro.text = tr("İzle, sonra sen dene.") if first_time else CareHints.principle_for(stain)
	demo_step_why.visible = not first_time
	demo_primary.text = tr("Şimdi sen dene") if first_time else tr("Tamam")
	demo_overlay.show()
	_layout_demo()
	demo_view.play()

func _close_demo() -> void:
	demo_view.stop()
	demo_overlay.hide()
	if paid_demo_return:
		paid_demo_return = false
		_open_paid_care()
		return
	if practice_demo_return:
		practice_demo_return = false
		_render_notebook_practice()
		return
	_maybe_rule_notice()

# Portrait phones stack the film above its captions; wide screens put them side by side.
func _layout_demo() -> void:
	var viewport_size := get_viewport_rect().size
	var layout: Dictionary = Responsive.metrics(viewport_size)
	var wide: bool = layout.wide
	demo_card.custom_minimum_size.x = minf(viewport_size.x - 32.0, 760.0 if wide else 480.0)
	demo_body.vertical = not wide
	demo_intro.visible = not layout.compact_height
	var film_height := clampf(viewport_size.y * 0.33, 120.0, 270.0)
	if wide:
		film_height = clampf(viewport_size.y - 245.0, 120.0, 260.0)
	demo_view.custom_minimum_size = Vector2(minf(320.0, demo_card.custom_minimum_size.x * 0.45) if wide else 0.0, film_height)
	_on_demo_step(maxi(0, demo_view.current_step()))

func _on_demo_step(index: int) -> void:
	if demo_recipe.is_empty():
		return
	index = clampi(index, 0, demo_recipe.size() - 1)
	var entry: Dictionary = demo_recipe[index]
	_fill_demo_chips(int(entry.step))
	demo_step_title.text = "%d / %d · %s" % [index + 1, demo_recipe.size(), _recipe_step_name(demo_stain, entry)]
	demo_step_why.text = CareHints.stain_step_why(demo_stain, int(entry.step))

func _on_demo_finished() -> void:
	_fill_demo_chips(GameState.STAIN_COMPLETE)
	demo_step_title.text = tr("Leke çıktı!")
	demo_step_why.text = tr("Sıra sende! Aynı adımları sırayla yap.") if demo_first_time else tr("Bu sırayla yaparsan leke çıkar.")

func _fill_demo_chips(current_step: int) -> void:
	_clear(demo_chips)
	var chips := _recipe_chips(demo_stain, current_step, false)
	chips.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	demo_chips.add_child(chips)

func _on_purchase_requested(store_id: String) -> void:
	if store_id not in MonetizationService.NEW_PURCHASE_IDS or game.save_blocked or app_input_suspended: return
	if not monetization.mock_mode:
		if not catalog_gold_target.is_empty():
			catalog_gold_request = str(monetization.purchase_request().get("id", ""))
			CatalogGoldUi.wait_for_checkout(self)
		return
	if not pending_purchase.is_empty() and modal_overlay.visible:
		return
	pending_purchase = store_id
	_open_modal(tr("TEST SATIN ALMA"))
	if page_layout.short_wide:
		var card := modal_scroll.get_parent() as PanelContainer
		card.add_theme_stylebox_override("panel", _paper_panel_style(16, 12))
		_fit_modal_to_screen()
	modal_stack.add_theme_constant_override("separation", 8)
	var offer := _paper_section(modal_stack)
	offer.add_child(_gold_pack_art(store_id, 40 if page_layout.short_wide else 74))
	offer.add_child(_paper_heading(_store_item_name(store_id), 24, HORIZONTAL_ALIGNMENT_CENTER))
	offer.add_child(_paper_heading(monetization.price_text(store_id), 18, HORIZONTAL_ALIGNMENT_CENTER))
	modal_stack.add_child(_wrapping_label(tr("Test modu: gerçek ödeme alınmaz."), 13, MUTED))
	var confirm := _paper_action(tr("Satın al"))
	confirm.name = "GoldPurchaseConfirm"
	confirm.custom_minimum_size.y = 48
	confirm.pressed.connect(_finish_mock_purchase.bind(true, modal_generation))
	var cancel := _paper_segment(tr("Vazgeç"), false)
	cancel.name = "GoldPurchaseCancel"
	cancel.custom_minimum_size.y = 48
	cancel.pressed.connect(_finish_mock_purchase.bind(false, modal_generation))
	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 8)
	modal_stack.add_child(actions)
	confirm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.add_child(confirm)
	actions.add_child(cancel)

func _finish_mock_purchase(confirmed: bool, generation := -1) -> void:
	if generation >= 0 and not _modal_action_live(generation):
		return
	var store_id := pending_purchase
	pending_purchase = ""
	var contextual := not catalog_gold_target.is_empty()
	var granted: bool = confirmed and not store_id.is_empty() and monetization.complete_mock_purchase(game, store_id)
	if contextual:
		_return_to_catalog_item(tr("Altın yüklenemedi.") if confirmed and not granted else "")
	else:
		modal_overlay.hide()
	if granted:
		_play_feedback(true, "complete", feedback_panel)
		if not contextual:
			_show_notice("good")

func _on_gold_purchase_resolved(request_id: String, outcome: String) -> void:
	if not catalog_gold_target.is_empty() and catalog_gold_request == request_id:
		if app_input_suspended:
			catalog_gold_result = outcome
		else:
			_return_to_catalog_item(tr("Altın yüklenemedi.") if outcome == "failed" else "")
	elif outcome == "failed":
		_on_monetization_unavailable(tr("Altın yüklenemedi."))
	else:
		_queue_render()

func _request_gold_ad(source: WeakRef) -> void:
	if active_view == "store" and not modal_overlay.visible and _live_purchase_source(source) and game.can_claim_rewarded_ad("gold_reward"):
		monetization.request_rewarded_ad("gold_reward")

func _on_rewarded_ad_requested(placement_id: String) -> void:
	if not monetization.mock_mode or not game.can_claim_rewarded_ad(placement_id):
		return
	pending_ad_placement = placement_id
	pending_ad_id = "mock-" + Crypto.new().generate_random_bytes(16).hex_encode()
	if dev_tools_enabled and settings.dev_skip_ads:
		mock_ad_ready_at = 0
		_finish_mock_ad(true)
		return
	mock_ad_ready_at = Time.get_ticks_msec() + MOCK_AD_SECONDS * 1000
	_open_modal(tr("TEST REKLAMI"))
	modal_stack.add_child(_paper_heading(tr("+%d altın") % EconomyRules.REWARDED_AD_GOLD, 24, HORIZONTAL_ALIGNMENT_CENTER))
	mock_ad_label = _small_label("", 22, TITLE_BG, true)
	modal_stack.add_child(mock_ad_label)
	mock_ad_claim = _button(tr("Ödülü al"), APPLY_GREEN, Color.WHITE)
	mock_ad_claim.name = "GoldAdClaim"
	mock_ad_claim.pressed.connect(_finish_mock_ad.bind(true, modal_generation))
	modal_stack.add_child(mock_ad_claim)
	var close := _button(tr("Kapat · ödülsüz"), CARD)
	close.name = "GoldAdClose"
	close.pressed.connect(_finish_mock_ad.bind(false, modal_generation))
	modal_stack.add_child(close)
	_update_mock_ad()
	get_tree().create_timer(MOCK_AD_SECONDS).timeout.connect(_update_mock_ad)

func _update_mock_ad() -> void:
	if pending_ad_placement.is_empty() or not is_instance_valid(mock_ad_label):
		return
	var remaining := maxi(0, ceili((mock_ad_ready_at - Time.get_ticks_msec()) / 1000.0))
	mock_ad_label.text = tr("Reklam bitiyor: %d sn") % remaining if remaining > 0 else tr("Reklam tamamlandı")
	mock_ad_claim.disabled = remaining > 0

func _finish_mock_ad(rewarded: bool, generation := -1) -> void:
	if generation >= 0 and not _modal_action_live(generation):
		return
	var placement := pending_ad_placement
	var completion_id := pending_ad_id
	pending_ad_placement = ""
	pending_ad_id = ""
	modal_overlay.hide()
	if placement.is_empty():
		return
	# Like a real ad callback, closing early never grants the reward.
	if rewarded and Time.get_ticks_msec() >= mock_ad_ready_at:
		if monetization.complete_mock_ad(game, placement, int(Time.get_unix_time_from_system()), completion_id):
			_show_notice("good")
		return
	game.feedback = tr("Reklam yarıda kapandı; ödül verilmedi.")
	_show_notice("bad")

func _show_notice(tone: String, duration_ms := 3500) -> void:
	feedback_tone = tone
	toned_feedback = game.feedback
	feedback_until = Time.get_ticks_msec() + duration_ms
	_queue_render()

# --- Notifications -------------------------------------------------------------

func _notification(what: int) -> void:
	if game == null or notifications == null or preview_mode:
		return
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_CLOSE_REQUEST:
			_on_app_backgrounded()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			_on_app_foregrounded()

func _cancel_pending_interactions(node: Node) -> void:
	if node.has_method("cancel_interaction"): node.call("cancel_interaction")
	for child in node.get_children(): _cancel_pending_interactions(child)

func _on_app_backgrounded() -> void:
	if app_input_suspended: return
	app_input_suspended = true
	notebook_practice = null
	paid_lesson = null
	paid_sheet_open = false
	paid_demo_return = false
	practice_demo_return = false
	pending_ad_placement = ""
	pending_ad_id = ""
	pending_purchase = ""
	background_was_visible = visible
	action_generation += 1
	modal_generation += 1
	feel_test = ""
	if is_instance_valid(content): _cancel_pending_interactions(content)
	if care_motion != null: care_motion.cancel()
	# Hide and detach old sources: late purchases cannot become live again on
	# the first foreground frame before the deferred render has run.
	hide()
	for panel in [help_overlay, modal_overlay, demo_overlay]:
		if is_instance_valid(panel): panel.hide()
	if is_instance_valid(demo_view): demo_view.stop()
	recovery_sheet_open = false
	for container in [content, task_actions, modal_stack]:
		if is_instance_valid(container): _clear(container)
	_save_progress()
	notifications.schedule_for_game(game, int(Time.get_unix_time_from_system()))

func _on_app_foregrounded() -> void:
	if app_input_suspended: visible = background_was_visible
	app_input_suspended = false
	action_generation += 1
	modal_generation += 1
	game.refresh_time()
	if not preview_mode: notifications.deliver_due(int(Time.get_unix_time_from_system()))
	if not catalog_gold_target.is_empty():
		if not catalog_gold_result.is_empty():
			_return_to_catalog_item(tr("Altın yüklenemedi.") if catalog_gold_result == "failed" else "")
		elif not catalog_gold_request.is_empty():
			CatalogGoldUi.wait_for_checkout(self)
		else:
			_return_to_catalog_item()
	_queue_render()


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
	if active_view == "game" and game.phase in [GameState.PHASE_FEEL, GameState.PHASE_FORMULA, GameState.PHASE_PREPARE, GameState.PHASE_DRY]:
		compact_scene = _station_surface(art, "dry" if game.phase == GameState.PHASE_DRY else "care")
	else:
		compact_scene = art
	stack.add_child(compact_scene)
	if portrait_product_tray:
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		compact_scene.custom_minimum_size.y = 0.0
		compact_scene.size_flags_vertical = Control.SIZE_EXPAND_FILL
	return stack

func _station_surface(art: Control, kind: String) -> Control:
	var station := StationArea.new()
	station.name = "WorkStation"
	station.kind = kind
	station.full_worktop = RoomBackdrop.shows_worktop(get_viewport_rect().size, backdrop.room)
	station.close_up = portrait_product_tray
	station.capacity = game.drying_slots if kind == "dry" else (game.folding_slots if kind == "fold" else 1)
	station.equipment.assign(game.equipment)
	station.lamp_used = game.lamp_used
	station.custom_minimum_size.y = art.custom_minimum_size.y
	art.custom_minimum_size.y = 0
	station.garment = art
	station.add_child(art)
	var done: int = game.dry_index if kind == "dry" else (game.fold_index if kind == "fold" else 0)
	var garments: Array[Dictionary] = game.active_garments()
	for index in range(maxi(0, done - station.capacity), done):
		station.completed.append(_garment_texture(garments[index].name))
	if kind == "care" and game.can_use_lamp():
		var lamp := Button.new()
		lamp.name = "StationLamp"
		lamp.tooltip_text = tr("Büyüteçli lamba · etiketi oku")
		lamp.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		for state in ["normal", "hover", "pressed"]:
			lamp.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		lamp.add_theme_stylebox_override("focus", _panel_style(Color.TRANSPARENT, 8, TITLE_BG, 2, 0, 0))
		lamp.pressed.connect(_perform_work_action.bind(game.use_lamp, WorkFlowUi.action_context(self)))
		station.lamp_target = lamp
		station.add_child(lamp)
	active_station = station
	return station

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
	if texture != null and active_view == "game" and RoomBackdrop.shows_worktop(get_viewport_rect().size, backdrop.room):
		var shadow := _texture_rect(texture, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		shadow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		shadow.offset_left = 3
		shadow.offset_right = 3
		shadow.offset_top = 6
		shadow.offset_bottom = 6
		shadow.modulate = Color(0.27, 0.14, 0.085, 0.31)
		layer.add_child(shadow)
	for layer_texture in [texture, overlay, effect]:
		if layer_texture == null:
			continue
		if layer_texture == overlay and overlay_opacity <= 0.0:
			continue
		var art := _texture_rect(layer_texture, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		if layer_texture == overlay:
			art.name = "StainOverlay"
			art.modulate.a = overlay_opacity
			art.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			# Position stains against the fitted cloth, not the entire wide scene.
			var place_stain := func() -> void:
				if not is_instance_valid(layer) or not is_instance_valid(art):
					return
				var fitted := FoldCloth.fit_rect(texture.get_size(), Rect2(Vector2.ZERO, layer.size))
				var spot := PaperArt.stain_rect(fitted, texture, overlay)
				art.position = spot.position
				art.size = spot.size
			layer.resized.connect(place_stain)
			place_stain.call_deferred()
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

func _choice_card(title_text: String, note_text: String, color: Color, recommended: bool, icon: Control = null) -> Button:
	var card := Button.new()
	var height := _ui_size(54 if page_layout.get("short_wide", false) and icon == null else 76)
	card.custom_minimum_size = Vector2(Design.TOUCH_MIN, height)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.accessibility_name = title_text
	_style_button(card, color, INK, APPLY_GREEN if recommended else Color.TRANSPARENT)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	row.offset_left = _ui_size(10 if page_layout.get("short_wide", false) else 14)
	row.offset_right = -row.offset_left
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
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(title)
	if not note_text.is_empty():
		var note := _wrapping_label(note_text, 12, MUTED)
		stack.add_child(note)
	if recommended:
		var pill := _pill(tr("ÖNERİLEN"), APPLY_GREEN, Color.WHITE, 11)
		pill.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(pill)
	if icon == null:
		_fit_button_height(card, row, height, 12)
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

func _style_scene_label(label: Label) -> void:
	# Use the existing semantic ink colors with extra contrast over the art.
	label.add_theme_color_override("font_color", label.get_theme_color("font_color").darkened(0.34))
	label.add_theme_color_override("font_outline_color", Design.PAPER)
	label.add_theme_constant_override("outline_size", 3)

func _style_scene_text(node: Control) -> void:
	if node is Label:
		_style_scene_label(node)
		return
	if node is BaseButton:
		return
	if node is PanelContainer or node is Panel:
		var surface := node.get_theme_stylebox("panel")
		if surface is StyleBoxFlat:
			if surface.draw_center and surface.bg_color.a > 0.0:
				return
		elif not surface is StyleBoxEmpty:
			return
	for child in node.get_children():
		if child is Control:
			_style_scene_text(child)

func _small_label(text: String, font_size: int, color: Color, bold: bool) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", _ui_size(font_size))
	label.add_theme_color_override("font_color", color)
	if bold:
		label.add_theme_font_override("font", bold_font)
	return label

func _wrapping_label(text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.add_theme_font_size_override("font_size", _ui_size(font_size))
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
	return PaperArt.PRODUCTS.get(product_id)

func _basket_icon(group: String) -> Texture2D:
	return PaperArt.BASKETS.get(group)

func _art_height() -> float:
	var usable_height: float = page_layout.content_height
	if page_layout.wide:
		var available_width: float = page_layout.content_width - page_layout.task_dock_width - page_layout.work_gap
		var fraction := 0.31 if page_layout.short_wide and game.phase == GameState.PHASE_FEEL else 0.53
		return clampf(minf(usable_height * fraction, available_width * 0.68), 88.0, 400.0)
	var extra_height := usable_height - 544.0
	if active_view == "game" and not page_layout.wide and game.phase in [GameState.PHASE_FEEL, GameState.PHASE_PREPARE, GameState.PHASE_SORT, GameState.PHASE_DRY]:
		return clampf(160.0 + extra_height * 0.58, 98.0, 390.0)
	if active_view == "game" and game.phase == GameState.PHASE_FORMULA:
		if game.stain_step in [GameState.STAIN_PRODUCT_ONE, GameState.STAIN_PRODUCT_TWO]:
			return clampf(164.0 + extra_height * 0.49, 122.0, 380.0)
		if game.stain_step in [GameState.STAIN_ACTION_ONE, GameState.STAIN_ACTION_TWO]:
			return clampf(182.0 + extra_height * 0.65, 124.0, 390.0)
	return clampf(112.0 + extra_height * 0.71, 88.0, 330.0)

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

# The stain remains separate from the piece so it can fade during an action.
func _stain_overlay_texture(stain_id: String) -> Texture2D:
	return PaperArt.STAINS.get(stain_id)

func _format_duration(total_seconds: int) -> String:
	var safe_seconds := maxi(0, total_seconds)
	return "%02d:%02d" % [floori(safe_seconds / 60.0), safe_seconds % 60]

func _button(label: String, color: Color, text_color := INK) -> Button:
	var button := Button.new()
	button.text = label
	_style_button(button, color, text_color)
	return button

func _ui_size(base: float) -> int:
	return roundi(base * float(page_layout.get("ui_scale", 1.0)))

func _fit_button_height(button: Button, body: Control, minimum_height: float, padding: float) -> void:
	var fit := func() -> void:
		button.custom_minimum_size.y = maxf(minimum_height, body.get_combined_minimum_size().y + padding)
	body.minimum_size_changed.connect(fit)
	fit.call_deferred()

func _style_button(button: Button, color: Color, text_color := INK, border := Color.TRANSPARENT, radius := 18, margin_x := 14) -> void:
	button.custom_minimum_size = button.custom_minimum_size.max(Vector2.ONE * _ui_size(Design.TOUCH_MIN))
	button.add_theme_font_override("font", bold_font)
	button.add_theme_font_size_override("font_size", _ui_size(14))
	for state in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color", "font_hover_pressed_color"]:
		button.add_theme_color_override(state, text_color)
	button.add_theme_color_override("font_disabled_color", MUTED)
	var border_width := 3 if border.a > 0.0 else 2
	var edge := border if border.a > 0.0 else Design.INK
	var short_wide: bool = page_layout.get("short_wide", false)
	var horizontal := _ui_size(mini(margin_x, 10) if short_wide else margin_x)
	var vertical := _ui_size(8 if short_wide else 12)
	button.add_theme_stylebox_override("normal", _panel_style(color, radius, edge, border_width, horizontal, vertical))
	button.add_theme_stylebox_override("hover", _panel_style(color.lightened(0.08), radius, edge.darkened(0.08), maxi(border_width, 2), horizontal, vertical))
	button.add_theme_stylebox_override("pressed", _panel_style(color.darkened(0.08), radius, edge.darkened(0.15), maxi(border_width, 2), horizontal, vertical))
	button.add_theme_stylebox_override("disabled", _panel_style(Color("#e3dbcd"), radius, Color("#cfc5b5"), 1, horizontal, vertical))
	button.add_theme_stylebox_override("focus", _focus_ring(radius))

func _focus_ring(radius: int) -> StyleBoxFlat:
	var ring := StyleBoxFlat.new()
	ring.bg_color = Color.TRANSPARENT
	ring.border_color = Design.PLUM
	ring.set_border_width_all(3)
	ring.set_corner_radius_all(radius)
	ring.expand_margin_left = 2
	ring.expand_margin_right = 2
	ring.expand_margin_top = 2
	ring.expand_margin_bottom = 2
	return ring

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

func _paper_panel_style(margin_x := 18, margin_y := 12) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = STORYBOOK_PAPER_CARD
	for side in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		style.set_texture_margin(side, 23)
	style.content_margin_left = _ui_size(margin_x)
	style.content_margin_right = _ui_size(margin_x)
	style.content_margin_top = _ui_size(margin_y)
	style.content_margin_bottom = _ui_size(margin_y)
	return style

func _paper_title_style(margin_x := 18, margin_y := 12) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = TITLE_PAPER_BOTANICAL
	style.content_margin_left = margin_x
	style.content_margin_right = margin_x
	style.content_margin_top = margin_y
	style.content_margin_bottom = margin_y
	return style

func _resume_paper_style(margin_left := 54, margin_right := 16, margin_y := 12) -> StyleBoxTexture:
	var style := StyleBoxTexture.new()
	style.texture = RESUME_PAPER_BOTANICAL
	style.expand_margin_top = 6
	style.expand_margin_bottom = 6
	style.content_margin_left = margin_left
	style.content_margin_right = margin_right
	style.content_margin_top = margin_y
	style.content_margin_bottom = margin_y
	return style

func _work_objective_text() -> String:
	var progress: Dictionary = game.chapter_summary(settings.language)
	if progress.finished: return tr("Tüm hedefler tamamlandı")
	for objective in progress.objectives:
		if objective.completed < objective.required: return str(objective.text)
	return tr("Tüm hedefler tamamlandı")

func _chapter_progress_text() -> String:
	var progress: Dictionary = game.chapter_summary(settings.language)
	var text := tr("Bölüm %d · %s · %d/%d hedef") % [progress.index + 1, progress.title, progress.completed, progress.total]
	if progress.finished:
		return text + " · " + tr("Tüm hedefler tamamlandı")
	for objective in progress.objectives:
		if objective.completed < objective.required:
			return text + "\n" + str(objective.text)
	return text

# A small independent sheet; closing it preserves both this job and the main order.
func _small_reward_amount(kind: String) -> int:
	var quote: Dictionary = game.small_reward_quote(kind)
	return int(quote.maximum_gross) if not quote.is_empty() else game.RewardRules.flat_reward(kind)

func _recovery_entry() -> Button:
	var entry := _button(tr("Küçük müşteri işi · +%d altın") % _small_reward_amount("socks"), HONEY_LIGHT)
	entry.name = "RecoveryEntry"
	entry.disabled = not game.recovery_available()
	entry.pressed.connect(_perform_work_action.bind(_open_recovery_job, WorkFlowUi.action_context(self)))
	return entry

func _open_recovery_job(mismatch: bool = false) -> void:
	if app_input_suspended: return
	game.ensure_customer_offer()
	var offer: Dictionary = game.customer_offer()
	var kind: String = str(offer.get("kind","socks"))
	_open_modal(_customer_job_title(kind), false, true)
	recovery_sheet_open = true
	recovery_was_available = game.recovery_available()
	modal_stack.add_theme_constant_override("separation", 6 if get_viewport_rect().size.y < 450 else 10)
	var task: Dictionary = game.recovery_job() if kind == "socks" else game.customer_small_job()
	var active: bool = task.get("status") == "active"
	var completed: bool = offer.get("status") == "completed"
	var declined: bool = offer.get("status") == "declined"
	var amount: int = int(offer.get("reward", _small_reward_amount("socks")))
	var compact: bool=get_viewport_rect().size.y<450
	var summary := HBoxContainer.new()
	summary.add_theme_constant_override("separation",6)
	modal_stack.add_child(summary)
	if not offer.is_empty():
		var customer := _wrapping_label(str(offer.customer),14,INK)
		customer.name = "CustomerOfferName"
		customer.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		summary.add_child(customer)
	var reward := _side_job_reward(amount, compact)
	summary.add_child(reward)
	if compact and kind == "buttons" and (active or completed):
		summary.add_child(_job_progress(int(task.step), game.SmallJob.total(kind)))
	if completed and kind == "buttons":
		_render_sewing_finish(task, offer, compact)
	elif not recovery_was_available:
		var stopped := tr("Makine bitti. İşin sonraki yıkama için saklandı.") if active else tr("Teklif sonraki yıkama için saklandı.")
		if completed: stopped = tr("İş tamamlandı. Altının eklendi.")
		elif declined: stopped = tr("Teklif reddedildi.")
		modal_stack.add_child(_wrapping_label(stopped, 15, INK))
	elif active and kind != "socks":
		_render_customer_small_job(task,mismatch)
	elif active:
		var work_parent: BoxContainer=HBoxContainer.new() if compact else VBoxContainer.new()
		work_parent.add_theme_constant_override("separation",12)
		modal_stack.add_child(work_parent)
		var target_column := VBoxContainer.new()
		target_column.add_theme_constant_override("separation", 2 if compact else 4)
		work_parent.add_child(target_column)
		if not compact:target_column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		var target := HBoxContainer.new()
		target.alignment = BoxContainer.ALIGNMENT_CENTER
		target_column.add_child(target)
		var sock_id: String = game.recovery_sock_id()
		var context := _job_drag_context(task, "socks")
		var sample := RecoverySock.new(sock_id)
		sample.name = "SockTargetArt"
		sample.custom_minimum_size = Vector2(_ui_size(54 if compact else 68), _ui_size(62 if compact else 78))
		var pair := _job_surface(SAGE_LIGHT, SideJobSurfaceArt.Finish.CLOTH)
		target.add_child(pair)
		var pair_row := HBoxContainer.new()
		pair_row.add_theme_constant_override("separation", 4)
		pair.add_child(pair_row)
		pair_row.add_child(sample)
		var drop := _job_control()
		drop.custom_minimum_size = sample.custom_minimum_size
		drop.drop_context = context
		drop.focus_mode = Control.FOCUS_NONE
		drop.accessibility_name = tr("Çorap yuvası")
		drop.dropped.connect(func(value: String) -> void:
			_match_recovery_sock(str(task.id), int(task.step), value, int(context.generation), true))
		drop.add_theme_stylebox_override("normal", _panel_style(Color(Color("#f7eedc"), 0.78), 12, Design.SELECTION_EDGE, 1, 0, 0))
		drop.add_theme_stylebox_override("hover", _panel_style(Color(Design.SELECTION_PAPER, 0.86), 12, Design.SELECTION_EDGE, 2, 0, 0))
		var slot := RecoverySock.new(sock_id)
		slot.name = "SockPairSlot"
		slot.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		slot.modulate.a = 0.17
		drop.add_child(slot)
		pair_row.add_child(drop)
		var tip := _wrapping_label(tr("Eşini sürükle veya dokun."), 13, INK)
		tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		target_column.add_child(tip)
		var progress := _job_progress(int(task.step), 3)
		# Keep the pair, its instruction and the return action in sight on short windows.
		if compact:
			summary.add_child(progress)
		else:
			target_column.add_child(progress)
		var surface := _job_surface(SAGE_LIGHT, SideJobSurfaceArt.Finish.WOOD)
		surface.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		work_parent.add_child(surface)
		var options := HBoxContainer.new()
		options.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		options.add_theme_constant_override("separation",8)
		surface.add_child(options)
		for option_id in game.recovery_sock_options():
			var sock_name := tr(str(RecoverySock.definition(option_id).name))
			var choice := _job_control()
			choice.drag_context = context
			choice.drag_choice = str(option_id)
			choice.drag_art = func() -> Control: return RecoverySock.new(option_id)
			choice.mouse_default_cursor_shape = Control.CURSOR_DRAG
			choice.name = "RecoveryChoice_" + str(option_id)
			choice.tooltip_text = sock_name
			choice.accessibility_name = sock_name
			choice.custom_minimum_size = Vector2(Design.TOUCH_MIN, _ui_size(80 if compact else 88))
			choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var body := VBoxContainer.new()
			body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			body.offset_left = 4
			body.offset_right = -4
			body.offset_top = 4
			body.offset_bottom = -4
			var image := RecoverySock.new(option_id)
			image.name="RecoverySockArt"
			image.size_flags_vertical = Control.SIZE_EXPAND_FILL
			body.add_child(image)
			var name_label := _wrapping_label(sock_name, 11, INK)
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			body.add_child(name_label)
			choice.add_child(body)
			_ignore_mouse(body)
			choice.pressed.connect(_match_recovery_sock.bind(str(task.id), int(task.step), option_id, modal_generation))
			options.add_child(choice)
		if mismatch:
			modal_stack.add_child(_wrapping_label(tr("Desenleri karşılaştır, yeniden dene."), 13, RED))
	else:
		var text := tr("İş tamamlandı. Altının eklendi.") if completed else (tr("Teklif reddedildi.") if declined else _customer_job_instruction(kind))
		modal_stack.add_child(_wrapping_label(text, 15, INK))
		if not offer.is_empty():
			var generation := modal_generation
			var start := _button(tr("Yeni teklif") if completed or declined else tr("İşi al"), APPLY_GREEN, Color.WHITE)
			start.name = "RecoveryNext" if completed or declined else "RecoveryStart"
			start.disabled = game.save_blocked or game.paid_care_job().get("status") == "accepted"
			start.pressed.connect(_customer_offer_action.bind(str(offer.id),"next" if completed or declined else "accept",generation))
			var decision_row := HBoxContainer.new()
			decision_row.add_theme_constant_override("separation",8)
			modal_stack.add_child(decision_row)
			start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			decision_row.add_child(start)
			if offer.get("status") == "offered":
				var reject := _button(tr("Reddet"),CARD)
				reject.name = "CustomerOfferDecline"
				reject.pressed.connect(_customer_offer_action.bind(str(offer.id),"decline",generation))
				reject.size_flags_horizontal = Control.SIZE_FILL if page_layout.wide else Control.SIZE_EXPAND_FILL
				decision_row.add_child(reject)
	var back := _button(tr("İşe dön"), CARD)
	back.name = "RecoveryBack"
	if page_layout.wide:
		back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(func() -> void:
		recovery_sheet_open = false
		modal_overlay.hide())
	modal_stack.add_child(back)

func _customer_job_title(kind: String) -> String:
	match kind:
		"packing": return tr("PAKETLE")
		"buttons": return tr("DÜĞME DİK")
		"ironing": return tr("ÜTÜLE")
	return tr("KÜÇÜK İŞ · ÇORAP EŞLE")

func _customer_job_instruction(kind: String) -> String:
	match kind:
		"packing": return tr("3 parçayı doğru pakete yerleştir.")
		"buttons": return tr("Düğmeyi seç, 3 noktayı sırayla dik.")
		"ironing": return tr("3 kırışıklığı sırayla düzelt.")
	return tr("3 çifti eşle. Malzeme ve can gerekmez.")

func _customer_choice_name(choice: String) -> String:
	match choice:
		"shirt": return tr("Tişört")
		"trousers": return tr("Pantolon")
		"towel": return tr("Havlu")
		"two_holes": return tr("2 delik")
		"four_holes": return tr("4 delik")
		"shank": return tr("Halkalı")
	if choice.begins_with("point_"): return tr("%d. nokta") % int(choice.get_slice("_",1))
	return tr("%d. kırışıklık") % (int(choice.get_slice("_",1))+1)

func _job_control() -> SideJobControl:
	var button := SideJobControl.new()
	_style_button(button, Design.TILE, INK, Design.BORDER, 16, 5)
	return button

func _job_drag_context(task: Dictionary, kind: String) -> Dictionary:
	return {"kind": kind, "id": task.id, "step": task.step, "generation": modal_generation}

func _job_surface(color: Color, material: int = -1) -> PanelContainer:
	var frame := PanelContainer.new()
	frame.add_theme_stylebox_override("panel", _panel_style(color, 14, TILE_EDGE, 1, 6, 5))
	if material >= 0:
		# Children of a PanelContainer share its padded rectangle.
		var art := SideJobSurfaceArt.new()
		art.finish_kind = material
		frame.add_child(art)
	return frame

func _side_job_reward(amount: int, compact: bool, label_name := "CustomerOfferReward") -> PanelContainer:
	var badge := PanelContainer.new()
	badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	badge.add_theme_stylebox_override("panel", _panel_style(SAGE_LIGHT, 16, Color("#bbc4a3"), 1, 7, 2))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	badge.add_child(row)
	row.add_child(UiIcon.new("coin", GOLD, 17 if compact else 20))
	var label := _small_label(tr("+%d altın") % amount, 16 if compact else 20, GREEN, true)
	label.add_theme_font_override("font", display_font)
	label.name = label_name
	row.add_child(label)
	return badge

func _job_stamp(layer: Node2D, at: Vector2, title: String) -> Panel:
	var stamp := Panel.new()
	stamp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stamp.size = Vector2(36, 36)
	stamp.pivot_offset = stamp.size * 0.5
	stamp.accessibility_name = title
	stamp.add_theme_stylebox_override("panel", _panel_style(APPLY_GREEN, 18, PAPER, 2, 0, 0))
	layer.add_child(stamp)
	stamp.global_position = at - stamp.size * 0.5
	_center_child(stamp, UiIcon.new("check", PAPER, 18))
	stamp.modulate.a = 0.0
	return stamp

func _show_job_stamp(tween: Tween, stamp: Control, still: bool) -> void:
	if still:
		stamp.modulate.a = 1.0
		tween.tween_interval(0.12)
		return
	stamp.scale = Vector2.ONE * 0.86
	tween.tween_property(stamp, "modulate:a", 1.0, 0.09)
	tween.parallel().tween_property(stamp, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(0.09)

func _job_progress(completed: int, total: int) -> HBoxContainer:
	var progress := HBoxContainer.new()
	progress.alignment = BoxContainer.ALIGNMENT_CENTER
	progress.add_theme_constant_override("separation", 5)
	for index in range(total):
		var segment := Panel.new()
		segment.custom_minimum_size = Vector2(15, 4)
		segment.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var color := GREEN if index < completed else (Design.SELECTION_EDGE if index == completed else TILE_EDGE)
		segment.add_theme_stylebox_override("panel", _panel_style(color, 3, Color.TRANSPARENT, 0, 0, 0))
		segment.mouse_filter = Control.MOUSE_FILTER_IGNORE
		progress.add_child(segment)
	progress.add_child(_small_label("%d/%d" % [completed, total], 12, MUTED, true))
	return progress

func _render_customer_small_job(task: Dictionary, mismatch: bool) -> void:
	var compact: bool = get_viewport_rect().size.y < 450
	var sewing: bool = task.kind == "buttons"
	var instruction := tr("Ütüyü kırışığın üzerinde kaydır.") if task.kind=="ironing" else _customer_job_instruction(str(task.kind))
	if task.kind == "packing":
		instruction = tr("Giysiyi paketine taşı.")
	if sewing:
		instruction = tr("4 delikli düğmeyi seç.") if int(task.step) == 0 else (tr("İpi çekip düğümü sık.") if int(task.step) == 3 else tr("İpi işaretli deliklerden geçir."))
	var tip := _wrapping_label(instruction, 14 if sewing and compact else 16, INK)
	tip.name = "SmallJobInstruction"
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if not sewing or not compact:
		modal_stack.add_child(tip)
	if sewing and int(task.step) > 0:
		if compact:
			var deck := HBoxContainer.new()
			deck.add_theme_constant_override("separation", 8)
			modal_stack.add_child(deck)
			_render_direct_small_work(task, false, true, deck)
			var notes := VBoxContainer.new()
			notes.custom_minimum_size.x = 100
			notes.alignment = BoxContainer.ALIGNMENT_CENTER
			deck.add_child(notes)
			notes.add_child(tip)
			if mismatch:
				notes.add_child(_wrapping_label(tr("Sırayla ilerle."), 12, RED))
		else:
			_render_direct_small_work(task, mismatch, false, modal_stack)
		return
	if task.kind == "ironing":
		_render_direct_small_work(task, mismatch, compact, modal_stack)
		return
	var image := CustomerSmallJobArt.new(task)
	image.name = "SmallJobArt"
	image.custom_minimum_size = Vector2(_ui_size(120 if compact else 100), _ui_size(108 if compact else 138))
	var piece: Control = image
	var context := _job_drag_context(task, str(task.kind))
	if task.kind == "packing":
		var source := _job_control()
		source.name = "PackingDrag"
		source.focus_mode = Control.FOCUS_NONE
		source.custom_minimum_size = image.custom_minimum_size
		source.drag_context = context
		source.drag_art = func() -> Control:
			var preview := CustomerSmallJobArt.new(task)
			preview.garment_only = true
			return preview
		source.accessibility_name = _customer_choice_name(game.SmallJob.target(task))
		source.mouse_default_cursor_shape = Control.CURSOR_DRAG
		for state in ["normal", "hover", "pressed"]:
			source.add_theme_stylebox_override(state, StyleBoxEmpty.new())
		source.add_child(image)
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		piece = source
	var choices_parent: VBoxContainer = modal_stack
	if compact:
		var deck := HBoxContainer.new()
		deck.add_theme_constant_override("separation", 12)
		modal_stack.add_child(deck)
		deck.add_child(piece)
		choices_parent = VBoxContainer.new()
		choices_parent.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		deck.add_child(choices_parent)
		if sewing:
			choices_parent.alignment = BoxContainer.ALIGNMENT_CENTER
			choices_parent.add_child(tip)
	else:
		modal_stack.add_child(piece)
	if task.kind == "packing":
		choices_parent.add_child(_job_progress(int(task.step), game.SmallJob.total(str(task.kind))))
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation",6)
	var tray := _job_surface(SAGE_LIGHT)
	choices_parent.add_child(tray)
	tray.add_child(row)
	for option in game.SmallJob.options(task):
		var label := _customer_choice_name(str(option))
		var button := _job_control()
		button.name = "SmallJobChoice_"+str(option)
		button.custom_minimum_size = Vector2(Design.TOUCH_MIN, _ui_size(76 if compact else 92))
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.accessibility_name = label
		var body := VBoxContainer.new()
		body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		body.offset_left=4
		body.offset_right=-4
		body.offset_top=4
		body.offset_bottom=-4
		var art := CustomerSmallJobArt.new(task, str(option))
		art.name = "SmallJobParcelArt"
		art.custom_minimum_size = Vector2(0, 32)
		art.size_flags_vertical = Control.SIZE_EXPAND_FILL
		body.add_child(art)
		var caption := _wrapping_label(label, 12, INK)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		body.add_child(caption)
		button.add_child(body)
		_fit_button_height(button, body, button.custom_minimum_size.y, 8)
		_ignore_mouse(body)
		var commit := _customer_small_job_action.bind(str(task.id), int(task.step), str(option), modal_generation)
		button.pressed.connect(commit)
		if task.kind == "packing":
			button.drop_context = context
			button.dropped.connect(func(_choice: String) -> void:
				_customer_small_job_action(str(task.id), int(task.step), str(option), int(context.generation), true))
		row.add_child(button)
	if sewing and not compact:
		modal_stack.add_child(_job_progress(0, game.SmallJob.total("buttons")))
	if mismatch: modal_stack.add_child(_wrapping_label(tr("Giysiyi karşılaştır, yeniden dene.") if task.kind == "packing" else tr("İşareti karşılaştır, yeniden dene."),13,RED))

func _customer_small_job_action(job_id: String, step: int, choice: String, generation: int, placed := false) -> void:
	if not _modal_action_live(generation) or small_job_motion_generation==generation: return
	var before: Dictionary=game.customer_small_job()
	var matched: bool = game.perform_customer_small_job(job_id,step,choice)
	if matched:
		small_job_motion_generation=generation
		if before.get("kind")=="packing":_animate_packing_selection(before, choice, generation, placed)
		else:_animate_small_work(before,generation)
	else:_open_recovery_job(true)

func _render_direct_small_work(task: Dictionary, mismatch: bool, compact: bool, parent: Container) -> void:
	var surface:=Control.new()
	surface.name="SmallJobSurface"
	var sewing: bool = task.kind == "buttons"
	var height := 120 if get_viewport_rect().size.y <= 340.0 or not sewing else 128
	surface.custom_minimum_size = Vector2(0, _ui_size(height if compact else (232 if sewing else 210)))
	surface.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(surface)
	var art:=CustomerSmallJobArt.new(task)
	art.name="SmallJobArt"
	surface.add_child(art)
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for index in range(3):
		var option: String=("point_%d"%(index+1)) if task.kind=="buttons" else ("zone_%d"%index)
		var completed: bool=index<(int(task.step)-1 if task.kind=="buttons" else int(task.step))
		var current: bool = option == game.SmallJob.target(task)
		var target := _job_control()
		target.name = "SmallJobChoice_" + option
		var touch_size := Vector2.ONE * _ui_size(48)
		target.custom_minimum_size = touch_size
		target.size = touch_size
		target.accessibility_name = _customer_choice_name(option)
		var commit := _customer_small_job_action.bind(str(task.id), int(task.step), option, modal_generation)
		if current:
			target.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			target.stroke_axis = Vector2.DOWN if task.kind == "buttons" else Vector2.RIGHT
			target.stroke_finished.connect(commit)
			if not settings.reduced_motion:
				target.stroke_preview.connect(func(amount: float) -> void: art.work_progress = amount)
		for state in ["normal", "disabled", "focus", "hover", "pressed"]:
			var focused: bool = state == "focus"
			var hint: bool = current and state in ["hover", "pressed"]
			var edge := GREEN if focused else Color.TRANSPARENT
			target.add_theme_stylebox_override(state, _panel_style(Color(GREEN, 0.10) if hint else Color.TRANSPARENT, 14, edge, 2 if focused else 0, 0, 0))
		target.disabled = completed
		surface.add_child(target)
		var place := func() -> void:
			if is_instance_valid(target):
				target.position = art.work_point(index) - touch_size * 0.5
				if task.kind == "ironing":
					target.position -= Vector2(12, 6)
		art.resized.connect(place)
		place.call_deferred()
		var target_ref: WeakRef = weakref(target)
		target.pressed.connect(func() -> void:
			var live_target := target_ref.get_ref() as SideJobControl
			if live_target != null and not live_target.suppress_tap:
				commit.call())
	if not sewing:
		modal_stack.add_child(_job_progress(int(task.step), 3))
	elif not compact:
		modal_stack.add_child(_job_progress(int(task.step), game.SmallJob.total("buttons")))
	if mismatch:
		modal_stack.add_child(_wrapping_label(tr("Sırayla ilerle."), 13, RED))

func _render_sewing_finish(task: Dictionary, offer: Dictionary, compact: bool) -> void:
	var work := BoxContainer.new()
	work.vertical = not compact
	work.add_theme_constant_override("separation", 8)
	modal_stack.add_child(work)
	var art := CustomerSmallJobArt.new(task)
	art.name = "SmallJobArt"
	art.custom_minimum_size = Vector2(0, _ui_size(106 if compact else 188))
	art.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	work.add_child(art)
	var notes := VBoxContainer.new()
	notes.custom_minimum_size.x = 118 if compact else 0
	notes.alignment = BoxContainer.ALIGNMENT_CENTER
	work.add_child(notes)
	var caption := _paper_heading(tr("Düğme sağlam."), 16, HORIZONTAL_ALIGNMENT_CENTER)
	notes.add_child(caption)
	if not compact:
		notes.add_child(_job_progress(int(task.step), game.SmallJob.total("buttons")))
	if recovery_was_available:
		var next := _paper_action(tr("Yeni teklif"))
		next.name = "RecoveryNext"
		next.disabled = game.save_blocked or game.paid_care_job().get("status") == "accepted"
		next.pressed.connect(_customer_offer_action.bind(str(offer.id), "next", modal_generation))
		notes.add_child(next)

func _lock_small_job_choices(task: Dictionary) -> void:
	for option in game.SmallJob.options(task):
		var control: Button=modal_stack.find_child("SmallJobChoice_"+str(option),true,false)
		if control!=null:control.disabled=true

func _animate_small_work(task: Dictionary, generation: int) -> void:
	var art=modal_stack.find_child("SmallJobArt",true,false)
	if art==null:
		_open_recovery_job()
		return
	_lock_small_job_choices(task)
	var layer:=Node2D.new()
	layer.name="SmallJobMotion"
	layer.z_index = 10
	layer.set_meta("kind",str(task.kind))
	layer.set_meta("reduced_motion",settings.reduced_motion)
	modal_stack.add_child(layer)
	var tween: Tween=layer.create_tween()
	if settings.reduced_motion:
		art.work_progress=1.0
		tween.tween_interval(0.12)
	elif task.kind == "buttons" and int(task.step) == 0:
		_move_button_to_fabric(task, art, layer, tween)
	else:
		var sewing: bool = task.kind == "buttons"
		var duration := (0.82 if int(task.step) == 3 else 0.76) if sewing else 0.98
		var curve := Tween.TRANS_LINEAR if sewing else Tween.TRANS_SINE
		tween.tween_property(art, "work_progress", 1.0, duration * (1.0 - art.work_progress)).set_trans(curve).set_ease(Tween.EASE_IN_OUT)
		tween.tween_interval(0.12)
	tween.tween_callback(func() -> void:
		if _modal_action_live(generation) and small_job_motion_generation==generation:_open_recovery_job()
		if is_instance_valid(layer):layer.queue_free())

func _move_button_to_fabric(task: Dictionary, fabric: Control, layer: Node2D, tween: Tween) -> void:
	var choice := modal_stack.find_child("SmallJobChoice_four_holes", true, false)
	var source := choice.find_child("SmallJobParcelArt", true, false) as Control if choice != null else null
	if source == null:
		fabric.work_progress = 1.0
		tween.tween_interval(0.12)
		return
	var start: Rect2 = source.sewing_button_global_rect()
	var button := CustomerSmallJobArt.new(task, "four_holes")
	button.button_only = true
	var carrier := SideJobFlight.new(button, Vector2.ONE * 72.0)
	carrier.name = "SewingButtonFlight"
	layer.add_child(carrier)
	source.piece_visible = false
	var fly := func(progress: float) -> void:
		carrier.place(start, fabric.sewing_button_global_rect(), progress, 17.0, 0.20)
	fly.call(0.0)
	tween.tween_method(fly, 0.0, 1.0, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_callback(func() -> void:
		fly.call(1.0)
		carrier.hide()
		fabric.work_progress = 1.0)
	tween.tween_interval(0.10)

func _animate_packing_selection(task: Dictionary, choice: String, generation: int, placed := false) -> void:
	var source = modal_stack.find_child("SmallJobArt",true,false)
	var button: Control=modal_stack.find_child("SmallJobChoice_"+choice,true,false)
	var parcel = button.find_child("SmallJobParcelArt",true,false) if button!=null else null
	if source==null or parcel==null:
		_open_recovery_job()
		return
	var start: Rect2=source.packing_garment_global_rect()
	var finish: Rect2=parcel.get_global_rect()
	for option in game.SmallJob.options(task):
		var candidate: Button=modal_stack.find_child("SmallJobChoice_"+str(option),true,false)
		if candidate!=null:candidate.disabled=true
	button.accessibility_name=tr("Paketleniyor…")
	# Node2D is ignored by VBox layout. Clearing the sheet frees this node and
	# its bound tween along with the parcel; no tween can address freed controls.
	var layer:=Node2D.new()
	layer.name="PackingMotion"
	layer.z_index=30
	layer.set_meta("reduced_motion",settings.reduced_motion)
	modal_stack.add_child(layer)
	var check := _job_stamp(layer, finish.position + Vector2(finish.size.x - 6, 5), tr("Paket hazır"))
	check.name = "PackingReady"
	var tween := layer.create_tween()
	source.piece_visible = false
	if settings.reduced_motion:
		parcel.parcel_has_contents = true
		parcel.packing_progress = 1.0
	elif placed:
		parcel.parcel_has_contents = true
		tween.tween_property(parcel, "packing_progress", 1.0, 0.34).set_trans(Tween.TRANS_SINE)
	else:
		var garment := CustomerSmallJobArt.new(task)
		garment.name = "PackingFlight"
		garment.garment_only = true
		var carrier := SideJobFlight.new(garment, Vector2(80, 80))
		carrier.name = "PackingCarrier"
		layer.add_child(carrier)
		# The frame moves from the worktop to the sleeve without a change
		# of position or scale when the visible garment changes owner.
		var transfer := func(weight: float) -> void:
			carrier.place(start, parcel.packing_garment_global_rect(), weight, 0.0, 0.0)
		transfer.call(0.0)
		layer.set_meta("flight_start_rect", garment.get_global_rect())
		tween.tween_method(transfer, 0.0, 1.0, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tween.tween_callback(func() -> void:
			layer.set_meta("flight_landing_rect", garment.get_global_rect())
			layer.set_meta("parcel_landing_rect", parcel.packing_garment_global_rect())
			carrier.hide()
			parcel.parcel_has_contents = true)
		tween.tween_property(parcel, "packing_progress", 1.0, 0.34).set_trans(Tween.TRANS_SINE)
	_show_job_stamp(tween, check, settings.reduced_motion)
	tween.chain().tween_callback(func() -> void:
		if _modal_action_live(generation) and small_job_motion_generation==generation:_open_recovery_job()
		if is_instance_valid(layer):layer.queue_free())

func _customer_offer_action(offer_id: String, action: String, generation: int) -> void:
	if not _modal_action_live(generation): return
	match action:
		"accept": game.accept_customer_offer(offer_id)
		"decline": game.decline_customer_offer(offer_id)
		"next": game.next_customer_offer(offer_id)
	_open_recovery_job()

func _modal_action_live(generation: int) -> bool:
	return not app_input_suspended and modal_overlay.visible and generation == modal_generation

func _match_recovery_sock(job_id: String, step: int, sock_id: String, generation: int, placed := false) -> void:
	if not _modal_action_live(generation) or small_job_motion_generation==generation:return
	var matched: bool=game.match_recovery_sock(job_id,step,sock_id)
	if not matched:
		_open_recovery_job(true)
		return
	small_job_motion_generation=generation
	var button=modal_stack.find_child("RecoveryChoice_"+sock_id,true,false)
	var source=button.find_child("RecoverySockArt",true,false) if button!=null else null
	var slot=modal_stack.find_child("SockPairSlot",true,false)
	if source==null or slot==null:
		_open_recovery_job()
		return
	# The model has already advanced, so lock the displayed old choices too.
	for node in modal_stack.find_children("RecoveryChoice_*","Button",true,false):node.disabled=true
	var layer:=Node2D.new()
	layer.name="SmallJobMotion"
	layer.set_meta("kind","socks")
	layer.set_meta("reduced_motion",settings.reduced_motion)
	modal_stack.add_child(layer)
	var stamp := _job_stamp(layer, slot.get_global_rect().position + Vector2(slot.size.x - 4, 4), tr("Eşleşti"))
	var tween := layer.create_tween()
	source.modulate.a = 0.0
	if settings.reduced_motion or placed:
		slot.modulate.a = 1.0
	else:
		var start: Rect2 = source.rendered_frame_global_rect()
		var moving := RecoverySock.new(sock_id)
		moving.name = "SmallJobFlight"
		var carrier := SideJobFlight.new(moving, Vector2(64, 76))
		layer.add_child(carrier)
		var transfer := func(weight: float) -> void:
			carrier.place(start, slot.rendered_frame_global_rect(), weight, 13.0, 0.13)
		transfer.call(0.0)
		layer.set_meta("flight_start_rect", moving.get_global_rect())
		tween.tween_method(transfer, 0.0, 1.0, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
		tween.tween_callback(func() -> void:
			layer.set_meta("flight_landing_rect", moving.get_global_rect())
			layer.set_meta("target_landing_rect", slot.rendered_frame_global_rect())
			carrier.hide()
			slot.modulate.a = 1.0)
	_show_job_stamp(tween, stamp, settings.reduced_motion)
	tween.tween_callback(func() -> void:
		if _modal_action_live(generation) and small_job_motion_generation==generation:_open_recovery_job()
		if is_instance_valid(layer):layer.queue_free())

func _supply_sort_entry() -> Button:
	var entry := _button(tr("Raf düzenle · +%d altın") % _small_reward_amount("supply_sort"), HONEY_LIGHT)
	entry.name = "SupplySortEntry"
	entry.pressed.connect(_open_supply_sort)
	return entry

func _open_supply_sort(mismatch: bool = false, return_paid_id: String = "", missed_shelf := "") -> void:
	if app_input_suspended: return
	if game.paid_care_job().get("id") != return_paid_id or game.paid_care_job().get("status") not in ["offered","accepted"]: return_paid_id = ""
	_open_modal(tr("RAF DÜZENLE"), false, true)
	var compact := get_viewport_rect().size.y < 450
	modal_stack.add_theme_constant_override("separation", 7 if compact else 10)
	var job: Dictionary = game.supply_sort_job()
	var active: bool = job.get("status") == "active"
	var completed: bool = job.get("status") == "completed"
	var footer: Container = modal_stack
	var reward_row := HBoxContainer.new()
	reward_row.alignment = BoxContainer.ALIGNMENT_CENTER
	reward_row.add_theme_constant_override("separation", 12)
	var amount: int = job.reward if completed else _small_reward_amount("supply_sort")
	reward_row.add_child(_side_job_reward(amount, compact))
	if active or completed:
		reward_row.add_child(_job_progress(int(job.step), 3))
	if completed and compact:
		reward_row.add_child(_small_label(tr("Üç parça da yerinde."), 13, INK, true))
	modal_stack.add_child(reward_row)
	if active and game.supply_sort_available():
		var item: String = game.supply_sort_item()
		var context := _job_drag_context(job, "shelf")
		var tip := _wrapping_label(tr("Şekle bak, yeniden dene.") if mismatch else tr("Parçayı sürükle veya rafa dokun."), 14, RED if mismatch else INK)
		tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		modal_stack.add_child(tip)
		var work := BoxContainer.new()
		work.vertical = not page_layout.wide
		work.add_theme_constant_override("separation", 10)
		modal_stack.add_child(work)
		var source := _job_control()
		source.name = "ShelfDrag"
		source.focus_mode = Control.FOCUS_NONE
		source.custom_minimum_size = Vector2(_ui_size(116 if compact else 142), _ui_size(84 if compact else 114))
		source.drag_context = context
		source.drag_art = func() -> Control: return SupplySortArt.new(item)
		source.accessibility_name = _customer_choice_name(item)
		source.mouse_default_cursor_shape = Control.CURSOR_DRAG
		source.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		source.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var image := SupplySortArt.new(item)
		image.name = "ShelfSourceArt"
		var worktop := SideJobSurfaceArt.new()
		source.add_child(worktop)
		worktop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		source.add_child(image)
		image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		work.add_child(source)
		_render_supply_rack(work, job, context, return_paid_id, missed_shelf)
	else:
		if completed:
			_render_supply_rack(modal_stack, job, {}, return_paid_id)
		if not completed or not compact:
			var note := _wrapping_label(tr("Üç parça da yerinde.") if completed else tr("3 temiz parçayı ayır. Malzeme ve can harcanmaz."), 15, INK)
			note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			modal_stack.add_child(note)
		if completed and compact:
			var actions := HBoxContainer.new()
			actions.add_theme_constant_override("separation", 8)
			modal_stack.add_child(actions)
			footer = actions
		if game.supply_sort_available():
			var start := _button(tr("Yeni küçük iş") if completed else tr("Başla"),APPLY_GREEN,Color.WHITE)
			start.name = "SupplySortStart"
			var generation := modal_generation
			start.pressed.connect(func() -> void:
				if not _modal_action_live(generation): return
				game.start_supply_sort()
				_open_supply_sort(false,return_paid_id))
			start.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			footer.add_child(start)
	var back := _button(tr("Bakım işine dön") if not return_paid_id.is_empty() else tr("Malzemelere dön"), CARD)
	back.name = "SupplySortBack"
	if page_layout.wide:
		back.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	back.pressed.connect(_return_from_supply_sort.bind(return_paid_id,modal_generation))
	footer.add_child(back)

func _render_supply_rack(parent: Container, job: Dictionary, context: Dictionary, return_paid_id: String, missed_shelf := "") -> void:
	var placed: Array[String] = game.supply_sort_placed_items()
	var compact := get_viewport_rect().size.y < 450
	var deck := _job_surface(Color("#c89e79"), SideJobSurfaceArt.Finish.WOOD)
	deck.name = "SupplyRack"
	deck.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(deck)
	var shelves := HBoxContainer.new()
	shelves.add_theme_constant_override("separation", 3)
	deck.add_child(shelves)
	var names := {"shirt": "Üstler", "towel": "Havlular", "trousers": "Pantolonlar"}
	for kind: String in names:
		var filled := placed.has(kind)
		var choice := _job_control()
		choice.name = "SupplySortChoice_" + kind
		choice.accessibility_name = tr(names[kind])
		if filled:
			choice.accessibility_description = tr("Yerleşti")
		choice.custom_minimum_size = Vector2(Design.TOUCH_MIN, _ui_size(84 if compact else 103))
		choice.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var surface := SAGE_LIGHT if filled else (ERROR_LIGHT if kind == missed_shelf else PAPER)
		_style_button(choice, surface, INK, Design.BORDER, 10, 4)
		choice.add_theme_stylebox_override("disabled", choice.get_theme_stylebox("normal"))
		var body := VBoxContainer.new()
		body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		body.offset_left = 3
		body.offset_right = -3
		body.offset_top = 3
		body.offset_bottom = -3
		body.add_theme_constant_override("separation", 3)
		var art := SupplySortArt.new(kind)
		art.name = "ShelfTargetArt"
		art.on_shelf = true
		art.occupied = filled
		art.custom_minimum_size = Vector2(0, 38)
		art.size_flags_vertical = Control.SIZE_EXPAND_FILL
		body.add_child(art)
		var caption := _wrapping_label(tr(names[kind]), 11, INK)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.add_theme_font_override("font", bold_font)
		body.add_child(caption)
		choice.add_child(body)
		_ignore_mouse(body)
		_fit_button_height(choice, body, choice.custom_minimum_size.y, 6)
		choice.disabled = filled or context.is_empty()
		if not choice.disabled:
			choice.drop_context = context
			choice.pressed.connect(_shelve_supply.bind(str(job.id), int(job.step), kind, modal_generation, return_paid_id))
			choice.dropped.connect(func(_choice: String) -> void:
				_shelve_supply(str(job.id), int(job.step), kind, int(context.generation), return_paid_id, choice.drop_global_position))
		shelves.add_child(choice)

func _shelve_supply(job_id: String, step: int, shelf: String, generation: int, return_paid_id: String = "", release_at: Variant = null) -> void:
	if not _modal_action_live(generation) or small_job_motion_generation == generation:
		return
	if not game.shelve_supply_item(job_id, step, shelf):
		_open_supply_sort(true, return_paid_id, shelf)
		return
	var source := modal_stack.find_child("ShelfSourceArt", true, false) as SupplySortArt
	var choice := modal_stack.find_child("SupplySortChoice_" + shelf, true, false) as Button
	var target := choice.find_child("ShelfTargetArt", true, false) as SupplySortArt if choice != null else null
	if source == null or target == null:
		_open_supply_sort(false, return_paid_id)
		return
	small_job_motion_generation = generation
	for button in modal_stack.find_children("SupplySortChoice_*", "Button", true, false):
		button.disabled = true
	(source.get_parent() as Button).disabled = true
	choice.accessibility_description = tr("Yerleşti")
	var layer := Node2D.new()
	layer.name = "SmallJobMotion"
	layer.z_index = 10
	modal_stack.add_child(layer)
	source.piece_visible = false
	var tween := layer.create_tween()
	if settings.reduced_motion:
		target.occupied = true
		tween.tween_interval(0.12)
	else:
		var released := release_at is Vector2
		var start := SupplySortArt.drag_piece_rect(shelf, release_at) if released else source.garment_global_rect()
		var texture := SupplySortArt.texture_for(shelf)
		var garment := _texture_rect(texture, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		var carrier := SideJobFlight.new(garment, texture.get_size())
		carrier.name = "ShelfFlight"
		layer.add_child(carrier)
		var transfer := func(weight: float) -> void:
			carrier.place(start, target.garment_global_rect(), weight, 4.0 if released else 17.0, 0.05 if released else 0.11)
		transfer.call(0.0)
		tween.tween_method(transfer, 0.0, 1.0, 0.18 if released else 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT if released else Tween.EASE_IN_OUT)
		tween.tween_callback(func() -> void:
			transfer.call(1.0)
			carrier.hide()
			target.settle = 0.0
			target.occupied = true)
		tween.tween_property(target, "settle", 1.0, 0.20).set_trans(Tween.TRANS_SINE)
		tween.tween_interval(0.10)

	tween.tween_callback(func() -> void:
		if _modal_action_live(generation) and small_job_motion_generation == generation:
			_open_supply_sort(false, return_paid_id)
			var next := modal_stack.find_child("ShelfSourceArt", true, false) as Control
			if next != null and not settings.reduced_motion:
				next.modulate.a = 0.45
				next.create_tween().tween_property(next, "modulate:a", 1.0, 0.18)
		if is_instance_valid(layer):
			layer.queue_free())

func _open_order_economy(expected_job_id: String = "") -> void:
	if active_view != "game" or game.phase != GameState.PHASE_DELIVERY or (not expected_job_id.is_empty() and expected_job_id != game.order_job_id): return
	var result: Dictionary = game.order_reward_result()
	var quote: Dictionary = game.order_reward_quote()
	var goal: Dictionary = game.order_goal_result()
	var bonus := int(goal.get("paid_bonus", 0))
	_open_modal(tr("Fiş"),true)
	var total := _paper_section(modal_stack)
	total.add_child(_wrapping_label(tr("%s · %d parça") % [game.order_customer,game.receipt().size()], 14, MUTED))
	var paid := HBoxContainer.new()
	paid.alignment = BoxContainer.ALIGNMENT_CENTER
	paid.add_theme_constant_override("separation", 8)
	total.add_child(paid)
	paid.add_child(UiIcon.new("coin", GOLD, 24))
	var amount := _small_label(tr("%d altın") % (game.last_payment + bonus), 28, INK, true)
	amount.name = "ReceiptPaidAmount"
	amount.add_theme_font_override("font", display_font)
	amount.accessibility_name = tr("Ödenen") + " · " + amount.text
	paid.add_child(amount)
	if not goal.is_empty():
		total.add_child(_receipt_row(tr("Temel ödeme"), tr("%d altın") % game.last_payment, INK))
		OrderGoalUi.add_result(self, total, goal)
	var pieces := _paper_section(modal_stack)
	for piece in game.receipt():
		var status: String = tr(piece.stain) if piece.stained else tr("Temiz geldi")
		if not piece.wrong_guess.is_empty():
			status += " · " + tr("Kumaş hatası")
		elif piece.percent < 100: status += " · " + tr("bakım hatası")
		var amount_text: String = "%%%d" % piece.percent
		var row := _receipt_piece_row(tr(piece.name), status, amount_text, INK)
		pieces.add_child(row)
		var art := _texture_rect(_garment_texture(str(piece.name)), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		art.custom_minimum_size = Vector2(40, 42)
		row.vertical = false
		row.add_theme_constant_override("separation", 8)
		row.add_child(art)
		row.move_child(art, 0)
	var percent: int = EconomyRules.average_percent(result.percents) if not result.is_empty() else game.order_percent()
	if game.receipt().size() > 1:
		modal_stack.add_child(_receipt_row(tr("Sipariş temizliği"),"%%%d" % percent,INK))
	var full: int = game.full_price()
	if quote.source == "accepted":
		if full > game.last_payment:
			var quoted_row := _receipt_row(tr("Tam ücret"),tr("%d altın") % full,MUTED)
			quoted_row.name = "ReceiptQuotedMaximum"
			modal_stack.add_child(quoted_row)
			modal_stack.add_child(_receipt_row(tr("Kesinti"),tr("-%d altın") % (full-game.last_payment),MUTED))
	else:
		var legacy := _wrapping_label(tr("Eski kayıt · teklif bilinmiyor."),13,MUTED)
		legacy.name = "ReceiptQuoteLegacy"
		modal_stack.add_child(legacy)
	if game.last_payment <= 0:
		modal_stack.add_child(_wrapping_label(tr("Ödeme için en az %%%d temizlik gerekir.") % int(quote.minimum_percent),13,MUTED))
	if game.order_lives_lost > 0: modal_stack.add_child(_receipt_row(tr("Kaybedilen can"),str(game.order_lives_lost),RED))
	if not game.new_care_cards.is_empty():
		var titles: Array[String] = []
		for id in game.new_care_cards: titles.append(tr(StainCatalog.CARE_CARDS[id].title))
		modal_stack.add_child(_wrapping_label(tr("Yeni kart: %s") % ", ".join(titles),13,GREEN))
	var objectives: Array[Dictionary] = game.delivery_objectives(settings.language)
	if not objectives.is_empty():
		modal_stack.add_child(_wrapping_label(tr("Hedefler"),16,INK))
		for objective in objectives:
			var title := str(objective.text)
			for chapter in GameState.ChapterProgression.CHAPTERS:
				for definition in chapter.objectives:
					if definition.id == objective.id: title = ChapterMapUi._short_objective(self,definition)
			var row := _receipt_row(title,"%d/%d" % [objective.completed,objective.required],GREEN)
			row.name = "ReceiptObjective_" + str(objective.id)
			modal_stack.add_child(row)
	var receipt: Dictionary = result if not result.is_empty() else game.order_economy_receipt()
	if not receipt.is_empty() and receipt.get("known",false):
		var cost: String = "%.2f" % float(receipt.cost)
		var net_gold := float(receipt.net) + bonus
		var net: String = "%.2f" % net_gold
		if settings.language == "tr":
			cost = cost.replace(".",",")
			net = net.replace(".",",")
		var cost_row := _receipt_row(tr("Malzeme değeri"),tr("%s altın") % cost,MUTED)
		cost_row.name = "ReceiptMaterialCost"
		modal_stack.add_child(cost_row)
		var net_row := _receipt_row(tr("Net kazanç"),tr("%s altın") % net,MUTED if net_gold >= 0 else RED)
		net_row.name = "ReceiptNet"
		modal_stack.add_child(net_row)
		modal_stack.add_child(_wrapping_label(tr("Bilgi amaçlı; tekrar kesilmez."),12,MUTED))
	else:
		var unknown := _wrapping_label(tr("Malzeme geçmişi yok; net bilinmiyor."),14,MUTED)
		unknown.name = "ReceiptEconomyUnknown"
		modal_stack.add_child(unknown)
	var close := _paper_action(tr("Kapat"))
	close.name = "ReceiptEconomyClose"
	close.pressed.connect(func() -> void: modal_overlay.hide())
	modal_stack.add_child(close)
