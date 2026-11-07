extends RefCounted

# Presentation only. All ticks and lock states come from ChapterProgression.
static func render(ui) -> void:
	if ui.game.save_blocked:
		ui.content.add_child(ui._wrapping_label(ui.tr("İlerleme kaydı açılamadı. Dosya korunuyor; bölüm durumu gösterilmiyor."), 15, ui.RED))
		return
	var catalog: Array = ui.game.ChapterProgression.CHAPTERS
	if catalog.is_empty():
		ui.content.add_child(ui._wrapping_label(ui.tr("Henüz bölüm yok."), 15, ui.INK))
		return
	if ui.selected_chapter >= 0:
		_detail(ui, ui.selected_chapter)
		return
	ui._lead(ui.tr("Sipariş hedeflerini tamamla, sonraki bölüm açılsın."))
	if ui.game.chapters.summary().finished:
		ui.content.add_child(ui._wrapping_label(ui.tr("Bütün bölümler tamamlandı!"), 17, ui.GREEN))
	for index in range(catalog.size()):
		var progress: Dictionary = ui.game.chapters.chapter_summary(index, ui.settings.language)
		var card := _card(ui, ui.content, "ChapterCard_" + str(index))
		_heading(ui, card, progress)
		add_preview(ui, card, index)
		var inspect: Button = ui._button(ui.tr("Hedefleri gör"), ui.CARD)
		inspect.name = "ChapterInspect_" + str(index)
		inspect.pressed.connect(ui._select_chapter.bind(index))
		card.add_child(inspect)
	var back: Button = ui._button(ui.tr("Siparişe dön") if ui.chapter_map_origin == "game" else ui.tr("Çamaşırhaneye dön"), ui.PAPER)
	back.pressed.connect(ui._set_active_view.bind(ui.chapter_map_origin))
	ui.content.add_child(back)

static func _card(ui, parent: Node, node_name: String) -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.name = node_name
	panel.add_theme_stylebox_override("panel", ui._panel_style(ui.PAPER, 18, ui.TILE_EDGE, 1, 14, 12))
	parent.add_child(panel)
	var stack := VBoxContainer.new()
	stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 8)
	panel.add_child(stack)
	return stack

static func _heading(ui, stack: VBoxContainer, progress: Dictionary) -> void:
	var row := HBoxContainer.new()
	stack.add_child(row)
	row.add_child(ui.UiIcon.new({"completed": "check", "current": "ring", "locked": "lock"}[progress.state], ui.GREEN if progress.state == "completed" else ui.TITLE_BG, 22))
	row.add_child(ui._wrapping_label(ui.tr("Bölüm %d · %s") % [progress.index + 1, progress.title], 18, ui.INK))
	stack.add_child(ui._wrapping_label(ui.tr({"completed": "Tamamlandı", "current": "Mevcut bölüm", "locked": "Kilitli"}[progress.state]) + " · " + ui.tr("%d/%d hedef") % [progress.completed, progress.total], 14, ui.GREEN if progress.state == "completed" else ui.MUTED))
	if progress.state == "current":
		for objective in progress.objectives:
			if objective.completed < objective.required:
				stack.add_child(ui._wrapping_label(str(objective.text), 13, ui.INK))
				break

static func add_preview(ui, parent: VBoxContainer, index: int, finished: bool = false) -> void:
	if finished:
		parent.add_child(ui._wrapping_label(ui.tr("Açık içeriklerle tekrar sipariş yapabilirsin."), 14, ui.INK))
		return
	var chapter: Dictionary = ui.game.ChapterProgression.CHAPTERS[index]
	parent.add_child(ui._wrapping_label(ui.tr("Bu bölümün içerikleri"), 13, ui.MUTED))
	for id in chapter.garments:
		var garment: Dictionary = ui.StainCatalog.garment(id)
		_preview_row(ui, parent, ui._garment_texture(garment.name), ui.tr(garment.name))
	for key in chapter.recipes:
		var recipe: Dictionary = ui.StainCatalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
		_preview_row(ui, parent, ui._stain_overlay_texture(recipe.id), "%s · %s · %s" % [ui.tr(recipe.name), ui.tr(recipe.variant_label), ui.tr(ui.StainCatalog.FABRICS[recipe.fabric].name)])

static func _preview_row(ui, parent: VBoxContainer, texture: Texture2D, text: String) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	parent.add_child(row)
	var art: TextureRect = ui._texture_rect(texture, TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	art.custom_minimum_size = Vector2(34, 34)
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	row.add_child(art)
	row.add_child(ui._wrapping_label(text, 13, ui.INK))

static func _detail(ui, index: int) -> void:
	var progress: Dictionary = ui.game.chapters.chapter_summary(index, ui.settings.language)
	if progress.is_empty():
		ui.content.add_child(ui._wrapping_label(ui.tr("Bölüm bilgisi okunamadı."), 15, ui.RED))
		return
	var back: Button = ui._button(ui.tr("Bütün bölümler"), ui.CARD)
	back.name = "ChapterAll"
	back.pressed.connect(ui._select_chapter.bind(-1))
	ui.content.add_child(back)
	_heading(ui, ui.content, progress)
	if progress.state == "locked":
		ui.content.add_child(ui._wrapping_label(ui.tr("Açmak için önceki bölümlerin kalan hedeflerini tamamla:"), 14, ui.INK))
		for prerequisite in range(index):
			var required: Dictionary = ui.game.chapters.chapter_summary(prerequisite, ui.settings.language)
			for objective in required.objectives:
				if objective.completed < objective.required:
					ui.content.add_child(ui._wrapping_label("%s · %s" % [required.title, objective.text], 13, ui.MUTED))
	if progress.total == 0:
		ui.content.add_child(ui._wrapping_label(ui.tr("Bu bölümde zorunlu hedef yok."), 14, ui.MUTED))
	var definitions: Array = ui.game.ChapterProgression.CHAPTERS[index].objectives
	for offset in range(progress.objectives.size()):
		var objective: Dictionary = progress.objectives[offset]
		var definition: Dictionary = definitions[offset]
		var stack := _card(ui, ui.content, "ChapterGoal_" + objective.id)
		var row := HBoxContainer.new()
		stack.add_child(row)
		var complete: bool = objective.completed >= objective.required
		row.add_child(ui.UiIcon.new("check" if complete else "ring", ui.GREEN if complete else ui.MUTED, 20))
		row.add_child(ui._wrapping_label(str(objective.text), 16, ui.INK))
		var state: String = ui.tr("Tamamlandı") if complete else ui.tr("Kalan")
		stack.add_child(ui._wrapping_label(state + " · " + ui.tr("%d/%d teslim") % [objective.completed, objective.required], 13, ui.GREEN if complete else ui.MUTED))
		_conditions(ui, stack, definition)
		if progress.state == "current" and not complete:
			_action(ui, stack, definition)
	add_preview(ui, ui.content, index)

static func _conditions(ui, stack: VBoxContainer, objective: Dictionary) -> void:
	stack.add_child(ui._wrapping_label(ui.tr("Bakımı tamamla, yıka, kurut, katla ve siparişi teslim et."), 13, ui.MUTED))
	var key: String = objective.get("recipe", "")
	if not key.is_empty():
		var recipe: Dictionary = ui.StainCatalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
		stack.add_child(ui._wrapping_label("%s · %s · %s · %s" % [ui.tr(recipe.name), ui.tr(recipe.variant_label), ui.tr(recipe.garment), ui.tr(ui.StainCatalog.FABRICS[recipe.fabric].name)], 14, ui.INK))
		if ui._recipe_access(key):
			var help: Button = ui._button(ui.tr("Tarifi ücretsiz aç"), ui.CARD)
			help.pressed.connect(ui._open_recipe_help.bind(recipe))
			stack.add_child(help)
		for product_id in [recipe.product_one, recipe.product_two]:
			if product_id.is_empty(): continue
			var product: Dictionary = ui.GameState.PRODUCTS[product_id]
			var product_button: Button = ui._button(ui.tr("Ürün: %s · %d doz · %d altın") % [ui.tr(product.name), ui.game.stock[product_id], product.price], ui.CARD)
			product_button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			product_button.pressed.connect(ui._open_recipe_product.bind(product_id))
			stack.add_child(product_button)
	if objective.has("group"):
		stack.add_child(ui._wrapping_label(ui.tr("Ayırma: %s") % ui.tr(ui.GROUP_NAMES[objective.group]), 14, ui.INK))
	if objective.has("program"):
		stack.add_child(ui._wrapping_label(ui.tr("Program: %s") % ui.tr("Hassas" if objective.program == "delicate" else "Normal"), 14, ui.INK))
	if objective.has("dry_method"):
		stack.add_child(ui._wrapping_label(ui.tr("Kurutma: %s") % ui.tr(ui.StainCatalog.DRY_NAMES[objective.dry_method]), 14, ui.INK))
	if objective.has("min_fabrics"):
		stack.add_child(ui._wrapping_label(ui.tr("En az %d farklı kumaşı aynı siparişte teslim et.") % objective.min_fabrics, 14, ui.INK))

static func _action(ui, stack: VBoxContainer, objective: Dictionary) -> void:
	if ui.game.order_garments.is_empty():
		stack.add_child(ui._wrapping_label(ui.tr("Uygun aktif sipariş yok. İşler ekranından kontrol et."), 14, ui.MUTED))
		return
	if ui.game.phase == ui.GameState.PHASE_DELIVERY:
		stack.add_child(ui._wrapping_label(ui.tr("Bu sipariş teslim edildi. Sıradaki hedef siparişi için fişe dön."), 13, ui.MUTED))
	elif ui.game.order_objective_id != objective.id:
		stack.add_child(ui._wrapping_label(ui.tr("Önce aktif siparişini bitir. Kalan hedefler için uygun siparişler sırayla gelir."), 13, ui.MUTED))
	else:
		stack.add_child(ui._wrapping_label(ui.tr("Aktif sipariş bu hedefin içeriğini taşır; tamamlanınca teslimde sayılır."), 13, ui.MUTED))
	var go: Button = ui._button(ui.tr("Bu siparişe git") if ui.game.order_objective_id == objective.id else ui.tr("Aktif siparişe dön"), ui.APPLY_GREEN, Color.WHITE)
	go.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	go.name = "ChapterGo_" + objective.id
	go.pressed.connect(ui._set_active_view.bind("game"))
	stack.add_child(go)
