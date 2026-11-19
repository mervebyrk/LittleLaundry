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
	var grid := GridContainer.new()
	grid.columns = 3 if ui.get_viewport_rect().size.x >= 700 else 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui.content.add_child(grid)
	if ui.game.chapters.summary().finished:
		ui.content.add_child(ui._wrapping_label(ui.tr("Bütün bölümler tamamlandı!"), 17, ui.GREEN))
	for index in range(catalog.size()):
		_chapter_tile(ui, grid, ui.game.chapters.chapter_summary(index, ui.settings.language))
	var back: Button = ui._button(ui.tr("Siparişe dön") if ui.chapter_map_origin == "game" else ui.tr("Çamaşırhaneye dön"), ui.PAPER)
	back.pressed.connect(ui._set_active_view.bind(ui.chapter_map_origin))
	ui.content.add_child(back)

static func _chapter_tile(ui, grid: GridContainer, progress: Dictionary) -> void:
	var holder := PanelContainer.new()
	holder.name = "ChapterCard_" + str(progress.index)
	holder.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	holder.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	grid.add_child(holder)
	var tile: Button = ui._button("", ui.PAPER)
	tile.name = "ChapterInspect_" + str(progress.index)
	ui._style_button(tile, ui.PAPER, ui.INK, ui.GOLD if progress.state == "current" else Color.TRANSPARENT, 18)
	tile.custom_minimum_size.y = 185
	tile.pressed.connect(ui._select_chapter.bind(progress.index))
	tile.tooltip_text = progress.title + " · " + ui.tr("Hedefleri gör")
	holder.add_child(tile)
	var stack := VBoxContainer.new()
	stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	stack.offset_left = 9
	stack.offset_right = -9
	stack.offset_top = 8
	stack.offset_bottom = -8
	stack.add_theme_constant_override("separation", 4)
	tile.add_child(stack)
	var number := HBoxContainer.new()
	number.add_child(ui.UiIcon.new({"completed": "check", "current": "ring", "locked": "lock"}[progress.state], ui.GREEN if progress.state == "completed" else ui.TITLE_BG, 16))
	number.add_child(ui._small_label(str(progress.index + 1), 16, ui.TITLE_BG, true))
	stack.add_child(number)
	var chapter: Dictionary = ui.game.ChapterProgression.CHAPTERS[progress.index]
	var garment_id: String = chapter.garments[0] if not chapter.garments.is_empty() else ui.StainCatalog.variant(chapter.recipes[0].get_slice(":", 0), chapter.recipes[0].get_slice(":", 1)).garment_type
	var garment: Dictionary = ui.StainCatalog.garment(garment_id)
	var art: TextureRect = ui._texture_rect(ui._garment_texture(garment.name), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
	art.custom_minimum_size.y = 64
	art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	if progress.state == "locked": art.modulate.a = 0.6
	var art_back := PanelContainer.new()
	art_back.add_theme_stylebox_override("panel", ui._panel_style(ui.CARD, 14, Color.TRANSPARENT, 0, 8, 4))
	art_back.add_child(art)
	stack.add_child(art_back)
	var title: Label = ui._wrapping_label(progress.title, 16, ui.INK)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.custom_minimum_size.y = 38
	stack.add_child(title)
	var status: Label = ui._wrapping_label(ui.tr({"completed": "Tamamlandı", "current": "Mevcut bölüm", "locked": "Kilitli"}[progress.state]) + " · %d/%d" % [progress.completed, progress.total], 11, ui.MUTED)
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stack.add_child(status)
	ui._ignore_mouse(stack)
	stack.minimum_size_changed.connect(func() -> void: tile.custom_minimum_size.y = maxf(185, stack.get_combined_minimum_size().y + 16))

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
	row.add_child(ui._small_label(str(progress.index + 1), 20, ui.TITLE_BG, true))
	row.add_child(ui._wrapping_label(progress.title, 18, ui.INK))
	stack.add_child(ui._wrapping_label(ui.tr({"completed": "Tamamlandı", "current": "Mevcut bölüm", "locked": "Kilitli"}[progress.state]) + " · " + ui.tr("%d/%d hedef") % [progress.completed, progress.total], 14, ui.GREEN if progress.state == "completed" else ui.MUTED))

static func _short_objective(ui, objective: Dictionary) -> String:
	var key: String = objective.get("recipe", "")
	if not key.is_empty():
		var recipe: Dictionary = ui.StainCatalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
		var parts: Array[String] = []
		for value in [ui.tr(recipe.name), ui.tr(recipe.variant_label), ui.tr(ui.StainCatalog.FABRICS[recipe.fabric].name)]:
			if not parts.has(value): parts.append(value)
		return " · ".join(parts)
	if objective.has("group"): return ui.tr(ui.GROUP_NAMES[objective.group])
	if objective.has("program"): return ui.tr("Hassas") + " · " + ui.tr(ui.StainCatalog.DRY_NAMES[objective.dry_method])
	if objective.has("dry_method"): return ui.tr(ui.StainCatalog.DRY_NAMES[objective.dry_method])
	if objective.has("min_fabrics"): return ui.tr("%d farklı kumaş") % objective.min_fabrics
	return str(objective.get(ui.settings.language, objective.get("text", objective.get("tr", ""))))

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
		var previous: Dictionary = ui.game.ChapterProgression.CHAPTERS[index - 1]
		ui.content.add_child(ui._wrapping_label(ui.tr("Önce Bölüm %d · %s") % [index, previous.get(ui.settings.language, previous.tr)], 13, ui.MUTED))
		var missing := 0
		for prerequisite in range(index):
			for objective in ui.game.chapters.chapter_summary(prerequisite, ui.settings.language).objectives:
				if objective.completed < objective.required: missing += objective.required - objective.completed
		ui.content.add_child(ui._wrapping_label(ui.tr("Eksik hedef: %d") % missing, 13, ui.MUTED))
	if progress.total == 0:
		ui.content.add_child(ui._wrapping_label(ui.tr("Bu bölümde zorunlu hedef yok."), 14, ui.MUTED))
	var definitions: Array = ui.game.ChapterProgression.CHAPTERS[index].objectives
	var next_objective: Dictionary = {}
	ui.content.add_child(ui._wrapping_label(ui.tr("Hedefler teslimde tamamlanır."), 13, ui.MUTED))
	for offset in range(progress.objectives.size()):
		var objective: Dictionary = progress.objectives[offset]
		var definition: Dictionary = definitions[offset]
		var complete: bool = objective.completed >= objective.required
		var row := HBoxContainer.new()
		row.name = "ChapterGoal_" + objective.id
		row.add_theme_constant_override("separation", 8)
		ui.content.add_child(row)
		row.add_child(ui.UiIcon.new("check" if complete else "ring", ui.GREEN if complete else ui.TITLE_BG, 18))
		row.add_child(ui._wrapping_label(_short_objective(ui, definition), 15, ui.INK))
		row.add_child(ui._small_label("%d/%d" % [objective.completed, objective.required], 12, ui.MUTED, true))
		if definition.has("recipe") and ui._recipe_access(str(definition.recipe)):
			var recipe: Dictionary = ui.StainCatalog.variant(str(definition.recipe).get_slice(":", 0), str(definition.recipe).get_slice(":", 1))
			var help: Button = ui._button(ui.tr("Tarif"), ui.CARD)
			help.name = "ChapterRecipe_" + objective.id
			help.tooltip_text = ui.tr("Tarifi göster")
			help.pressed.connect(ui._open_recipe_help.bind(recipe))
			row.add_child(help)
		ui.content.add_child(HSeparator.new())
		if progress.state == "current" and not complete and next_objective.is_empty():
			next_objective = definition
	if not next_objective.is_empty():
		_action(ui, ui.content, next_objective)
	var contents := VBoxContainer.new()
	contents.name = "ChapterContentPreview"
	ui.content.add_child(contents)
	contents.add_child(ui._wrapping_label(ui.tr("Bu bölümün içerikleri"), 13, ui.MUTED))
	var strip := HBoxContainer.new()
	strip.add_theme_constant_override("separation", 8)
	contents.add_child(strip)
	var chapter: Dictionary = ui.game.ChapterProgression.CHAPTERS[index]
	for id in chapter.garments:
		var garment: Dictionary = ui.StainCatalog.garment(id)
		var art: TextureRect = ui._texture_rect(ui._garment_texture(garment.name), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.custom_minimum_size = Vector2(42, 42)
		art.tooltip_text = ui.tr(garment.name)
		strip.add_child(art)
	for key in chapter.recipes:
		var recipe: Dictionary = ui.StainCatalog.variant(key.get_slice(":", 0), key.get_slice(":", 1))
		var art: TextureRect = ui._texture_rect(ui._stain_overlay_texture(recipe.id), TextureRect.STRETCH_KEEP_ASPECT_CENTERED)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.custom_minimum_size = Vector2(32, 32)
		art.tooltip_text = ui.tr(recipe.name) + " · " + ui.tr(recipe.variant_label)
		strip.add_child(art)

static func _action(ui, stack: VBoxContainer, objective: Dictionary) -> void:
	if ui.game.order_garments.is_empty():
		stack.add_child(ui._wrapping_label(ui.tr("Uygun aktif sipariş yok. İşler ekranından kontrol et."), 14, ui.MUTED))
		return
	if ui.game.phase == ui.GameState.PHASE_DELIVERY:
		stack.add_child(ui._wrapping_label(ui.tr("Sıradaki sipariş için fişe dön."), 13, ui.MUTED))
	elif ui.game.order_objective_id != objective.id:
		stack.add_child(ui._wrapping_label(ui.tr("Önce açık siparişini bitir."), 13, ui.MUTED))
	var go: Button = ui._button(ui.tr("Bu siparişe git") if ui.game.order_objective_id == objective.id else ui.tr("Siparişe dön"), ui.APPLY_GREEN, Color.WHITE)
	go.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	go.name = "ChapterGo_" + objective.id
	go.pressed.connect(ui._set_active_view.bind("game"))
	stack.add_child(go)
