# PlayerRoom.gd — комната игрока (личный кабинет).
# v186: ЧЁРНОЕ СУКНО + ЗОЛОТО. Подложки — матовая ткань без узора и бликов
#   (VelvetTheme.cloth), кнопки/вкладки/скроллбары — золото, тёплое свечение
#   плиток, кнопка копий — чёрный диск с двойным золотым кольцом.
#   Тема строится один раз (refresh_room идемпотентен), геометрия, отступы,
#   content margins и ВСЯ логика сохранены.
#   Полоса опыта читается через Card.set_xp_fraction (тонкая полоска 96x3),
#   декоративные карты не слушают ввод/кадры, видимость плиток и веер копий
#   присваиваются только при реальном изменении.
# v171: панель коллекции 1256px + резерв 34px справа — веер не выходит за рамку.
# v152: свечение плитки при наведении. v150: отложенная сборка UI.
# v149/v148/v146: анимация улучшения без пауз, клик — пропуск.
# v147: кэши поиска/mtime. v81: бейдж «ГЛАВНАЯ КАРТА» только у раскрытой карты.
# v79: popup z=500; сборка без диалога лимита. v77/v74: стопки осколков, 10% провал.
# v73: предзагрузка DragVisual/star. v66: экран загрузки = панель энергии.
# v64: общий правый угол карты и веера; плитка 216px; призраки z=4096.
# v43: TAB-отступы по всему проекту.
extends Control

const DRAG_VISUAL_SCRIPT: Script = preload("res://Scripts/DragVisual.gd")
const STAR_TEXTURE: Texture2D = preload("res://assets/CardIcons/star.png")
const PackOpeningZoneScript := preload("res://Scripts/PackOpeningZone.gd")
const PackItemScript := preload("res://Scripts/PackItem.gd")
const UiStyle := preload("res://Scripts/UiStyle.gd")
const FragmentsFXScript := preload("res://Scripts/CardFragmentsFX.gd")
const VelvetTheme := preload("res://Scripts/VelvetTheme.gd")

signal closed

var cards_grid: HFlowContainer
var cards_scroll: ScrollContainer
var _cards: Array[CardData] = []
var _data_by_key: Dictionary = {}
var _tile_data_by_key: Dictionary = {}
var _level_by_key: Dictionary = {}
var _loading_generation: int = 0
var _ui_built := false
var _tile_cards: Dictionary = {}
var _cover_sig_memo: Dictionary = {}
var _design_sig_memo: Dictionary = {}
var _cover_flush_frame := 0
var _tile_panels: Dictionary = {}
var _frag_grid: HFlowContainer = null
var _frag_group_built := false
var _frag_scroll: ScrollContainer = null
var _frag_tile_cards: Dictionary = {}
var _frag_tile_panels: Dictionary = {}
var _frag_empty_label: Label = null
var _selected_key := ""
var _counter_label: Label
var _empty_label: Label
var _heading_label: Label = null
var _search_reset_button: Button = null
var _tabs: TabContainer = null
var _packs_box: VBoxContainer
var _pack_overlay_root: Control = null
var _pack_overlay_active := false

const BENCH_CARD_SIZE := Vector2(200.0, 280.0)
const PEEK_CARD_SCALE := 1.0

var _bench_single: CardData = null
var _bench_single_level: int = 1
var _bench_pair: Array[CardData] = []
var _bench_pair_levels: Array[int] = []
var _bench_single_uid: int = 0
var _bench_pair_uids: Array[int] = []
var _sacrifice_mode := false
var _forecast_tile_key := ""
var _forecast_bench_slot := ""
var _bench_single_mode := false
var _bench_assembly: CardData = null
var _bench_assembly_level: int = 1
var _bench_assembly_staged: int = 0
var _bench_assembly_extra: Array[Dictionary] = []
var _bench_assembly_universal_kinds: Dictionary = {}
var _bench_mod_kind := ""
var _bench_pack_rarity := -1
var _bench_pack_amount := 1
var _bench_pack_layer: Control = null
var _bench_pack_visual: TextureRect = null
var _bench_assembly_layer: Control = null
var _bench_assembly_pieces_holder: Control = null
var _bench_drag_sources: Dictionary = {}
var _bench_status_label: Label = null
var _bench_zone: PanelContainer = null
var _bench_cards_layer: Control = null
var _bench_hint_label: Label = null
var _bench_actions_holder: Control = null
var _bench_lilac_card: Card = null
var _bench_blue_cards: Array[Card] = []
var _bench_actions_bar: HFlowContainer = null
var _bench_tokens: Array = []
# v196: плитки, у которых торцы веера ещё строятся по шагам (см. _build_pending_tile_peeks)
var _pending_peek_tiles: Array = []
var _bench_flash_tween: Tween = null
var _fx_layer: Control = null
var _search_field: LineEdit = null
var _search_query := ""
var _search_empty_label: Label = null
var _bbucks_value: Label
var _silver_value: Label
var _gold_value: Label
var _material_value: Label
var _actions_popup: Control = null
var _popup_card: CardData = null
var _popup_card_level: int = 0
var _resource_display_pending: Dictionary = {}
var _popup_preview_card: Card = null
var _popup_covers_section: VBoxContainer
var _popup_covers_box: VBoxContainer
var _popup_reset_cover_button: Button
var _popup_copy_uid: int = 0
var _expanded_card_keys: Array[String] = []
var _expand_busy := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# v150: в кадре клика строится ТОЛЬКО экран загрузки.
	_show_loading_overlay()
	if not Global.card_inventory_changed.is_connected(_on_inventory_changed):
		Global.card_inventory_changed.connect(_on_inventory_changed)
	if not Global.card_main_copy_changed.is_connected(_on_main_copy_changed):
		Global.card_main_copy_changed.connect(_on_main_copy_changed)
	call_deferred("_build_ui_deferred")

func _build_ui_deferred() -> void:
	# v196: сборка кабинета разбита на ЭТАПЫ с кадром между ними. Раньше ВЕСЬ интерфейс
	# (фон, шапка, вкладки, панель действий с токенами модификаторов, проход темы) строился
	# в ОДНОМ кадре — экран загрузки замирал на первом кадре. Теперь: (1) фон + шапка +
	# валюты, (2) левая зона (вкладки/каталог), (3) панель действий, (4) проход темы и
	# запуск сборки инвентаря. Экран загрузки показан с кадра клика (_ready) и живёт до
	# конца сборки инвентаря (_loading_finish). Порядок построения и содержимое не менялись.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	# Этап 1: фон, шапка, валюты.
	theme = UiStyle.make_theme()
	var bg := ColorRect.new()
	bg.color = UiStyle.COLOR_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.z_index = -10
	UiStyle.add_standard_background(bg)
	add_child(bg)
	UiStyle.add_lamp(self, true, 340.0, 0.05)
	var margins := MarginContainer.new()
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margins.add_theme_constant_override("margin_" + side, 20)
	add_child(margins)
	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 12)
	margins.add_child(layout)
	# --- Шапка: закрытие / название / валюты ---
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	layout.add_child(header)
	var close := Button.new()
	close.text = LocX.t("close")
	close.custom_minimum_size = Vector2(120, 44)
	close.pressed.connect(_close)
	header.add_child(close)
	var title := Label.new()
	title.text = LocX.t("player_room")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_heading(title, 26)
	header.add_child(title)
	var resources_box := HBoxContainer.new()
	resources_box.add_theme_constant_override("separation", 24)
	header.add_child(resources_box)
	resources_box.add_child(_make_currency_chip(UiStyle.make_bbucks_icon(UiStyle.CURRENCY_ICON_SIZE)))
	resources_box.add_child(_make_currency_chip(UiStyle.make_silver_icon(UiStyle.CURRENCY_ICON_SIZE)))
	resources_box.add_child(_make_currency_chip(UiStyle.make_gold_icon(UiStyle.CURRENCY_ICON_SIZE)))
	resources_box.add_child(_make_currency_chip(UiStyle.make_material_icon(UiStyle.CURRENCY_ICON_SIZE)))
	await get_tree().process_frame
	if not is_inside_tree():
		return
	# Этап 2: левая сторона (вкладки) + правая колонка.
	var columns := HBoxContainer.new()
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 18)
	layout.add_child(columns)
	_build_left_area(columns)
	await get_tree().process_frame
	if not is_inside_tree():
		return
	# Этап 3: панель действий (токены модификаторов с иконками).
	_build_action_area(columns)
	await get_tree().process_frame
	if not is_inside_tree():
		return
	# Этап 4: проход темы и запуск сборки инвентаря.
	Global.register_ui_screen(self, "player_room", bg)
	_refresh_resources()
	_refresh_packs_list()
	_ui_built = true
	call_deferred("_start_deferred_inventory_load")
	ThemeManager.register_refresh(_refresh_screen_theme)
	ThemeManager.apply(self)
	# v186: чёрное сукно + золото поверх построенного интерфейса.
	_apply_velvet_room_theme()
	call_deferred("_maybe_show_menu_dialogue")

func _maybe_show_menu_dialogue() -> void:
	var dialogue_lines: Array = Global.take_menu_dialogues("room")
	if dialogue_lines.is_empty():
		return
	MenuDialogueOverlay.show_over(self, dialogue_lines)

func _refresh_screen_theme() -> void:
	ThemeManager.apply(self)
	_apply_velvet_room_theme()
	if is_instance_valid(_actions_popup) and _popup_card != null:
		_refresh_actions_popup()
		_velvet_style_popup()

# --- Шапка: чипы валют ---
func _make_currency_chip(icon: Control) -> HBoxContainer:
	var chip := HBoxContainer.new()
	chip.add_theme_constant_override("separation", 6)
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.add_child(icon)
	var value := Label.new()
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	value.add_theme_font_size_override("font_size", 16)
	value.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip.add_child(value)
	if _bbucks_value == null:
		_bbucks_value = value
	elif _silver_value == null:
		_silver_value = value
	elif _gold_value == null:
		_gold_value = value
	else:
		_material_value = value
	return chip

func _refresh_resources() -> void:
	if is_instance_valid(_bbucks_value):
		_bbucks_value.text = str(int(_resource_display_pending.get("bbucks", Global.player_bbucks)))
	if is_instance_valid(_silver_value):
		_silver_value.text = str(int(_resource_display_pending.get("silver", Global.player_silver)))
	if is_instance_valid(_gold_value):
		_gold_value.text = str(int(_resource_display_pending.get("gold", Global.player_gold)))
	if is_instance_valid(_material_value):
		_material_value.text = str(int(_resource_display_pending.get("matter", Global.player_material)))

func _begin_resource_coin_flight(kind: String, amount: int) -> Dictionary:
	var target: Control = null
	var current_value := 0
	match kind:
		"bbucks":
			target = _bbucks_value
			current_value = Global.player_bbucks
		"silver":
			target = _silver_value
			current_value = Global.player_silver
		"gold":
			target = _gold_value
			current_value = Global.player_gold
		"matter":
			target = _material_value
			current_value = Global.player_material
	if target == null or amount <= 0:
		return {}
	var old_value := maxi(0, current_value - amount)
	_resource_display_pending[kind] = old_value
	_refresh_resources()
	var total_coins := clampi(amount, 1, 10)
	var tick := func(arrived_count: int) -> void:
		if arrived_count >= total_coins:
			_resource_display_pending.erase(kind)
			_refresh_resources()
			return
		var shown := old_value + int(round(float(amount) * float(arrived_count) / float(total_coins)))
		_resource_display_pending[kind] = shown
		_refresh_resources()
	return {"target": target, "tick": tick}

# v194: очередь завершения обновления инвентаря — _finish_inventory_refresh только
# ставит флаг; тело выполняется ОДИН раз за кадр (call_deferred): несколько обновлений
# за кадр завершаются одним пересчётом счётчиков/фильтра/выделения.
var _finish_inventory_refresh_queued := false

func _finish_inventory_refresh() -> void:
	if _finish_inventory_refresh_queued:
		return
	_finish_inventory_refresh_queued = true
	call_deferred("_do_finish_inventory_refresh")

func _do_finish_inventory_refresh() -> void:
	_finish_inventory_refresh_queued = false
	_loading_report("final", 0.95)
	_refresh_counter()
	_apply_search_filter()
	_apply_selection_highlight()
	_refresh_resources()
	_loading_finish()

# --- Экран загрузки: буквально панель энергии боя ---
var _loading_layer: CanvasLayer = null
var _loading_overlay: Control = null
var _loading_panel: Panel = null
var _loading_cell_labels: Array = []
var _loading_progress: float = 0.0
var _loading_reported := {}

func _show_loading_overlay() -> void:
	if is_instance_valid(_loading_overlay):
		return
	_loading_reported.clear()
	_loading_layer = CanvasLayer.new()
	_loading_layer.layer = 90
	add_child(_loading_layer)
	var overlay := Panel.new()
	overlay.set_meta("tm_skip", true)
	overlay.name = "LoadingOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := StyleBoxFlat.new()
	bg.bg_color = ThemeManager.c("bg")
	bg.border_color = ThemeManager.c("line")
	bg.set_border_width_all(0)
	overlay.add_theme_stylebox_override("panel", bg)
	_loading_layer.add_child(overlay)
	_loading_overlay = overlay
	var energy_config: Dictionary = Global.energy_bar_config
	var bar_size: Vector2 = energy_config.get("size", Vector2(300, 50))
	var bar_panel := Panel.new()
	var energy_style := StyleBoxFlat.new()
	energy_style.bg_color = energy_config.get("bg_color", Color.BLACK)
	energy_style.border_color = energy_config.get("border_color", Color.WHITE)
	energy_style.set_border_width_all(int(energy_config.get("border_width", 2)))
	energy_style.set_corner_radius_all(4)
	bar_panel.add_theme_stylebox_override("panel", energy_style)
	bar_panel.set_meta("tm_skip", true)
	overlay.add_child(bar_panel)
	_loading_panel = bar_panel
	var config_position: Vector2 = energy_config.get("position", Vector2(500, 650))
	var bar_x := get_viewport_rect().size.x - bar_size.x - 16.0
	var max_bar_x := maxf(4.0, get_viewport_rect().size.x - bar_size.x - 4.0)
	bar_panel.position = Vector2(clampf(bar_x, 4.0, max_bar_x), config_position.y)
	bar_panel.size = bar_size
	bar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar_panel.clip_contents = true
	_loading_cell_labels.clear()
	var cells: Array = energy_config.get("cells", [])
	if not cells.is_empty():
		var slot_width := bar_size.x / float(cells.size())
		for cell_index in range(cells.size()):
			var cell: Dictionary = cells[cell_index]
			var letter := Label.new()
			letter.text = LocX.t(str(cell.get("text", "?")))
			letter.position = Vector2(slot_width * cell_index, 0) + Vector2(cell.get("offset", Vector2.ZERO))
			letter.size = Vector2(slot_width, bar_size.y)
			letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			letter.add_theme_font_size_override("font_size", int(cell.get("font_size", 24)))
			letter.add_theme_color_override("font_color", cell.get("empty", Color(0.3, 0.3, 0.3, 1)))
			letter.add_theme_color_override("font_outline_color", Color.BLACK)
			letter.add_theme_constant_override("outline_size", 4)
			letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
			letter.set_meta("tm_skip", true)
			var font_path: String = cell.get("font_path", "")
			if not font_path.is_empty():
				var cell_font := Global.make_typography_font(font_path, false)
				if cell_font != null:
					letter.add_theme_font_override("font", cell_font)
			bar_panel.add_child(letter)
			_loading_cell_labels.append({
				"label": letter,
				"empty": cell.get("empty", Color(0.3, 0.3, 0.3, 1)),
				"full": cell.get("full", Color.WHITE)
			})
	_set_loading_progress(0.04)

func _set_loading_progress(value: float) -> void:
	_loading_progress = clampf(value, 0.0, 1.0)
	if not is_instance_valid(_loading_overlay):
		return
	var lit_count := int(round(_loading_progress * float(_loading_cell_labels.size())))
	for letter_index in range(_loading_cell_labels.size()):
		var letter_entry: Dictionary = _loading_cell_labels[letter_index]
		var letter_label: Label = letter_entry.get("label")
		if is_instance_valid(letter_label):
			letter_label.add_theme_color_override("font_color", letter_entry.get("full", Color.WHITE) if letter_index < lit_count else letter_entry.get("empty", Color(0.3, 0.3, 0.3, 1)))

func _loading_report(stage: String, value: float) -> void:
	if not is_instance_valid(_loading_overlay):
		return
	if _loading_reported.has(stage):
		return
	_loading_reported[stage] = true
	_set_loading_progress(value)

func _loading_finish() -> void:
	if not is_instance_valid(_loading_overlay):
		return
	# v196: прогрев шредера, обложек коллекции и осколков вынесен из кадра финиша в
	# call_deferred — раньше три тяжёлых primes стояли в кадре закрытия экрана загрузки.
	call_deferred("_loading_finish_warmup")
	_set_loading_progress(1.0)
	var overlay := _loading_overlay
	var layer := _loading_layer
	_loading_layer = null
	_loading_overlay = null
	_loading_panel = null
	_loading_cell_labels.clear()
	var tween := create_tween()
	tween.tween_interval(0.06)
	tween.tween_property(overlay, "modulate:a", 0.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func() -> void:
		if is_instance_valid(layer):
			layer.queue_free()
		if is_instance_valid(overlay):
			overlay.queue_free()
	)

# v196: отложенный прогрев после закрытия экрана загрузки (см. _loading_finish).
func _loading_finish_warmup() -> void:
	if not is_inside_tree():
		return
	Global.prime_shred_result_queue()
	CardDatabase.prime_collection_cover_warmup()
	var queued_fragments: Array = Global.get_shred_queue_fragments()
	if not queued_fragments.is_empty():
		FragmentsFXScript.start_cover_warmup(queued_fragments)

func _process(_delta: float) -> void:
	FragmentsFXScript.poll_preloads()
	# Подстановка обложек из фонового прогрева (~10 раз в сек, не каждый кадр).
	_cover_flush_frame += 1
	if _cover_flush_frame % 6 == 0:
		Card.flush_pending_covers()

func _refresh_counter() -> void:
	if not is_instance_valid(_counter_label):
		return
	match _current_left_tab():
		1:
			var total_fragments := 0
			for key in _frag_tile_panels.keys():
				var data: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
				if data != null:
					total_fragments += Global.get_card_fragment_count(data)
			total_fragments = maxi(0, total_fragments - _bench_total_staged())
			_counter_label.text = LocX.t("fragments_d") % total_fragments
		2:
			var total_packs := 0
			for rarity in range(3):
				total_packs += Global.get_player_pack_count(rarity)
			_counter_label.text = LocX.t("packs_d") % total_packs
		_:
			_counter_label.text = LocX.t("cards_d") % _tile_panels.size()

# --- Левая сторона: три вкладки ---
func _build_left_area(parent: Control) -> void:
	var left_panel := PanelContainer.new()
	left_panel.custom_minimum_size = Vector2(1256, 0)
	left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.size_flags_stretch_ratio = 1.35
	var left_style := ThemeManager.panel_style(14)
	left_style.set_meta("tm_managed", true)
	left_style.border_color = Color(0.93, 0.62, 0.28)
	left_style.set_border_width_all(2)
	left_style.content_margin_left = 12.0
	left_style.content_margin_top = 10.0
	left_style.content_margin_right = 12.0
	left_style.content_margin_bottom = 12.0
	left_panel.add_theme_stylebox_override("panel", left_style)
	parent.add_child(left_panel)
	var left_box := VBoxContainer.new()
	left_box.add_theme_constant_override("separation", 8)
	left_panel.add_child(left_box)
	var toolbar := HBoxContainer.new()
	toolbar.add_theme_constant_override("separation", 12)
	left_box.add_child(toolbar)
	_heading_label = Label.new()
	_heading_label.text = LocX.t("card_collection")
	UiStyle.style_heading(_heading_label, 20)
	toolbar.add_child(_heading_label)
	_counter_label = Label.new()
	UiStyle.style_muted(_counter_label, 14)
	_counter_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	toolbar.add_child(_counter_label)
	var toolbar_spacer := Control.new()
	toolbar_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	toolbar_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toolbar.add_child(toolbar_spacer)
	_search_field = LineEdit.new()
	_search_field.placeholder_text = LocX.t("search_by_name")
	_search_field.custom_minimum_size = Vector2(240, 38)
	_search_field.clear_button_enabled = true
	_search_field.text_changed.connect(_on_search_text_changed)
	toolbar.add_child(_search_field)
	_search_reset_button = Button.new()
	_search_reset_button.text = LocX.t("reset")
	_search_reset_button.custom_minimum_size = Vector2(84, 38)
	_search_reset_button.focus_mode = Control.FOCUS_NONE
	_search_reset_button.pressed.connect(_on_search_reset_pressed)
	toolbar.add_child(_search_reset_button)
	_tabs = TabContainer.new()
	_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_box.add_child(_tabs)
	_tabs.tab_changed.connect(_on_left_tab_changed)
	_build_cards_tab(_tabs)
	_build_fragments_tab(_tabs)
	_build_packs_tab(_tabs)
	_tabs.set_tab_title(0, LocX.t("cards"))
	_tabs.set_tab_title(1, LocX.t("fragments"))
	_tabs.set_tab_title(2, LocX.t("packs"))

func _build_cards_tab(tabs: TabContainer) -> void:
	var page := VBoxContainer.new()
	page.name = "CardsTab"
	page.add_theme_constant_override("separation", 8)
	tabs.add_child(page)
	_empty_label = Label.new()
	_empty_label.text = LocX.t("the_inventory_is_empty_for_now_cards_can_be_obtained_from_packs")
	_empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_empty_label.custom_minimum_size = Vector2(480, 60)
	_empty_label.visible = false
	page.add_child(_empty_label)
	_search_empty_label = Label.new()
	_search_empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_search_empty_label.visible = false
	UiStyle.style_muted(_search_empty_label, 14)
	page.add_child(_search_empty_label)
	cards_scroll = ScrollContainer.new()
	cards_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(cards_scroll)
	var cards_grid_margin := MarginContainer.new()
	cards_grid_margin.add_theme_constant_override("margin_top", 14)
	cards_grid_margin.add_theme_constant_override("margin_bottom", 14)
	# v171: резерв 34px справа — веер копий не заходит за рамку.
	cards_grid_margin.add_theme_constant_override("margin_right", 34)
	cards_grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_scroll.add_child(cards_grid_margin)
	cards_grid = HFlowContainer.new()
	cards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_grid.add_theme_constant_override("h_separation", 28)
	cards_grid.add_theme_constant_override("v_separation", 16)
	cards_grid_margin.add_child(cards_grid)
	cards_scroll.gui_input.connect(_on_empty_area_input.bind("cards_scroll"))
	cards_grid.gui_input.connect(_on_empty_area_input.bind("cards_grid"))

func _build_fragments_tab(tabs: TabContainer) -> void:
	var page := VBoxContainer.new()
	page.name = "FragmentsTab"
	page.add_theme_constant_override("separation", 8)
	tabs.add_child(page)
	_frag_empty_label = Label.new()
	_frag_empty_label.text = LocX.t("no_fragments_yet")
	_frag_empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_frag_empty_label.visible = false
	UiStyle.style_muted(_frag_empty_label, 14)
	page.add_child(_frag_empty_label)
	_frag_scroll = ScrollContainer.new()
	_frag_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_frag_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_frag_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(_frag_scroll)
	_frag_grid = HFlowContainer.new()
	_frag_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_frag_grid.add_theme_constant_override("h_separation", 28)
	_frag_grid.add_theme_constant_override("v_separation", 16)
	var frag_grid_margin := MarginContainer.new()
	frag_grid_margin.add_theme_constant_override("margin_top", 14)
	frag_grid_margin.add_theme_constant_override("margin_bottom", 14)
	frag_grid_margin.add_theme_constant_override("margin_right", 34)
	frag_grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_frag_scroll.add_child(frag_grid_margin)
	frag_grid_margin.add_child(_frag_grid)

func _build_packs_tab(tabs: TabContainer) -> void:
	var page := VBoxContainer.new()
	page.name = "PacksTab"
	page.add_theme_constant_override("separation", 8)
	tabs.add_child(page)
	var packs_scroll := ScrollContainer.new()
	packs_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	packs_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	packs_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	page.add_child(packs_scroll)
	_packs_box = VBoxContainer.new()
	_packs_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_packs_box.add_theme_constant_override("separation", 10)
	packs_scroll.add_child(_packs_box)

func _current_left_tab() -> int:
	if is_instance_valid(_tabs):
		return _tabs.current_tab
	return 0

func _ensure_fragment_group_built() -> void:
	if _frag_group_built or not is_inside_tree():
		return
	_frag_group_built = true
	_begin_tile_sig_pass()
	var generation := _loading_generation
	var ordered := _current_ordered_keys()
	var group_plan: Dictionary = _plan_tile_group(_frag_tile_panels, _frag_tile_cards, _frag_grid, ordered, true)
	var created := 0
	for task in group_plan["tasks"]:
		if not is_inside_tree() or generation != _loading_generation:
			return
		_create_planned_tile(task, group_plan["tiles"], group_plan["visuals"], _frag_grid)
		created += 1
		if created % 6 == 0:
			await get_tree().process_frame
	_order_tile_group(group_plan["tiles"], _frag_grid, group_plan["present"])
	_apply_search_filter()
	_apply_selection_highlight()
	_refresh_counter()

func _on_left_tab_changed(index: int) -> void:
	AudioManager.play_sfx("click")
	if index == 1:
		_ensure_fragment_group_built()
	_collapse_all_expanded(true)
	if is_instance_valid(_heading_label):
		match index:
			1:
				_heading_label.text = LocX.t("fragments")
			2:
				_heading_label.text = LocX.t("available_packs")
			_:
				_heading_label.text = LocX.t("card_collection")
	var search_visible := index != 2
	if is_instance_valid(_search_field):
		_search_field.visible = search_visible
	if is_instance_valid(_search_reset_button):
		_search_reset_button.visible = search_visible
	if index == 2:
		_refresh_packs_list()
	_refresh_counter()

# --- Правая сторона: панель действий + зона модификаторов ---
func _build_action_area(parent: Control) -> void:
	var bench_panel := PanelContainer.new()
	bench_panel.custom_minimum_size = Vector2(436, 0)
	bench_panel.size_flags_stretch_ratio = 1.0
	bench_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bench_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var bench_style := ThemeManager.panel_style(14)
	bench_style.set_meta("tm_managed", true)
	bench_style.border_color = Color(0.55, 0.85, 0.55)
	bench_style.set_border_width_all(2)
	bench_panel.add_theme_stylebox_override("panel", bench_style)
	parent.add_child(bench_panel)
	var bench_box := VBoxContainer.new()
	bench_box.add_theme_constant_override("separation", 10)
	bench_panel.add_child(bench_box)
	_bench_zone = BenchDropZone.new()
	_bench_zone.room = self
	_bench_zone.custom_minimum_size = Vector2(0, 320)
	_bench_zone.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_bench_zone.size_flags_stretch_ratio = 2.0
	var zone_style := ThemeManager.panel_style(12)
	zone_style.set_meta("tm_managed", true)
	zone_style.border_color = Color(0.62, 0.62, 0.68)
	zone_style.set_border_width_all(2)
	zone_style.content_margin_left = 12.0
	zone_style.content_margin_top = 12.0
	zone_style.content_margin_right = 12.0
	zone_style.content_margin_bottom = 12.0
	_bench_zone.add_theme_stylebox_override("panel", zone_style)
	_bench_zone.gui_input.connect(_on_empty_area_input.bind("bench"))
	bench_box.add_child(_bench_zone)
	var zone_root := Control.new()
	zone_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	zone_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bench_zone.add_child(zone_root)
	_bench_cards_layer = Control.new()
	_bench_cards_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bench_cards_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	zone_root.add_child(_bench_cards_layer)
	_bench_lilac_card = _make_bench_card()
	_bench_cards_layer.add_child(_bench_lilac_card)
	_bench_lilac_card.double_clicked.connect(_bench_clear)
	for blue_index in 2:
		var blue_card := _make_bench_card()
		_bench_cards_layer.add_child(blue_card)
		blue_card.double_clicked.connect(_bench_clear)
		_bench_blue_cards.append(blue_card)
	_bench_pack_layer = Control.new()
	_bench_pack_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bench_pack_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bench_pack_layer.visible = false
	zone_root.add_child(_bench_pack_layer)
	var pack_center := CenterContainer.new()
	pack_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pack_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pack_center.offset_bottom = -64.0
	_bench_pack_layer.add_child(pack_center)
	_bench_pack_visual = TextureRect.new()
	_bench_pack_visual.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bench_pack_visual.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_bench_pack_visual.custom_minimum_size = Vector2(262.0, 366.0)
	_bench_pack_visual.size = Vector2(262.0, 366.0)
	_bench_pack_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pack_center.add_child(_bench_pack_visual)
	_bench_assembly_layer = Control.new()
	_bench_assembly_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bench_assembly_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bench_assembly_layer.visible = false
	zone_root.add_child(_bench_assembly_layer)
	var pieces_center := CenterContainer.new()
	pieces_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pieces_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pieces_center.offset_bottom = -64.0
	_bench_assembly_layer.add_child(pieces_center)
	_bench_assembly_pieces_holder = Control.new()
	_bench_assembly_pieces_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bench_assembly_pieces_holder.custom_minimum_size = BENCH_CARD_SIZE
	_bench_assembly_pieces_holder.size = BENCH_CARD_SIZE
	pieces_center.add_child(_bench_assembly_pieces_holder)
	for drag_kind in ["single", "pair_0", "pair_1", "assembly", "pack"]:
		var drag_source := BenchDragSource.new()
		drag_source.room = self
		drag_source.source_kind = drag_kind
		drag_source.drop_zone = _bench_zone
		drag_source.visible = false
		zone_root.add_child(drag_source)
		_bench_drag_sources[drag_kind] = drag_source
		drag_source.mouse_entered.connect(_on_bench_source_hover.bind(drag_kind, true))
		drag_source.mouse_exited.connect(_on_bench_source_hover.bind(drag_kind, false))
		drag_source.gui_input.connect(_on_bench_source_input.bind(drag_kind))
	_bench_hint_label = Label.new()
	_bench_hint_label.text = LocX.t("action_panel")
	_bench_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_bench_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiStyle.style_muted(_bench_hint_label, 18)
	_bench_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bench_hint_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bench_cards_layer.add_child(_bench_hint_label)
	_bench_status_label = Label.new()
	_bench_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_bench_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_muted(_bench_status_label, 12)
	_bench_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bench_status_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_bench_status_label.offset_top = -168.0
	_bench_status_label.offset_bottom = -132.0
	_bench_status_label.visible = false
	_bench_cards_layer.add_child(_bench_status_label)
	_bench_zone.gui_input.connect(_on_bench_zone_input)
	_bench_zone.resized.connect(_bench_layout_cards)
	_bench_actions_holder = CenterContainer.new()
	_bench_actions_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bench_actions_holder.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_bench_actions_holder.offset_top = -124.0
	_bench_actions_holder.offset_bottom = -10.0
	_bench_actions_holder.visible = false
	zone_root.add_child(_bench_actions_holder)
	_bench_actions_bar = HFlowContainer.new()
	_bench_actions_bar.alignment = FlowContainer.ALIGNMENT_CENTER
	_bench_actions_bar.add_theme_constant_override("separation", 10)
	_bench_actions_bar.add_theme_constant_override("v_separation", 6)
	_bench_actions_holder.add_child(_bench_actions_bar)
	var mods_panel := PanelContainer.new()
	mods_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	mods_panel.size_flags_stretch_ratio = 1.0
	var mods_style := ThemeManager.panel_style(12)
	mods_style.set_meta("tm_managed", true)
	mods_style.border_color = Color(0.9, 0.78, 0.3)
	mods_style.set_border_width_all(2)
	mods_style.content_margin_left = 10.0
	mods_style.content_margin_top = 10.0
	mods_style.content_margin_right = 10.0
	mods_style.content_margin_bottom = 10.0
	mods_panel.add_theme_stylebox_override("panel", mods_style)
	bench_box.add_child(mods_panel)
	var mods_box := VBoxContainer.new()
	mods_box.add_theme_constant_override("separation", 8)
	mods_panel.add_child(mods_box)
	var tokens_flow := HFlowContainer.new()
	tokens_flow.add_theme_constant_override("h_separation", 10)
	tokens_flow.add_theme_constant_override("v_separation", 8)
	mods_box.add_child(tokens_flow)
	tokens_flow.add_child(_make_bench_mod_token("defense_front", LocX.t("front_defense"), Color(0.62, 0.86, 0.94)))
	tokens_flow.add_child(_make_bench_mod_token("defense_back", LocX.t("back_defense"), Color(0.94, 0.55, 0.45)))
	tokens_flow.add_child(_make_bench_mod_token("attack", LocX.t("ataka"), Color(0.93, 0.55, 0.35)))
	tokens_flow.add_child(_make_bench_mod_token("xp", LocX.t("smotri_i_uchis"), Color(0.85, 0.68, 0.32)))
	tokens_flow.add_child(_make_bench_frag_token("frag_common", LocX.t("univ_fragment"), Global.UNIVERSAL_FRAGMENT_LEVEL_COLORS["frag_common"]))
	tokens_flow.add_child(_make_bench_frag_token("frag_silver", LocX.t("silver_univ_frag"), Global.UNIVERSAL_FRAGMENT_LEVEL_COLORS["frag_silver"]))
	tokens_flow.add_child(_make_bench_frag_token("frag_gold", LocX.t("gold_univ_frag"), Global.UNIVERSAL_FRAGMENT_LEVEL_COLORS["frag_gold"]))
	_fx_layer = Control.new()
	_fx_layer.name = "BenchFlightLayer"
	_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fx_layer.z_index = 100
	_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_fx_layer)
	_refresh_bench()
	call_deferred("_bench_layout_cards")

func _make_bench_card() -> Card:
	var card := Card.new()
	card.hide_price_and_energy = true
	card.price_panel_background_enabled = false
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# v186: декоративная карта не слушает кадры и ввод.
	card.set_process(false)
	card.set_physics_process(false)
	card.set_process_input(false)
	card.set_display_size(BENCH_CARD_SIZE)
	card.visible = false
	return card

func _bench_layout_cards() -> void:
	if not is_instance_valid(_bench_cards_layer):
		return
	var field_size: Vector2 = _bench_cards_layer.size
	if field_size.x <= 0.0 or field_size.y <= 0.0:
		return
	var card_size := BENCH_CARD_SIZE
	var center := Vector2(field_size.x * 0.5, maxf((field_size.y - 72.0) * 0.5, card_size.y * 0.5 + 6.0))
	if is_instance_valid(_bench_lilac_card):
		_bench_lilac_card.set_display_size(card_size)
		_bench_lilac_card.position = center - card_size * 0.5
	var pair_step := card_size.x + 24.0
	for slot_index in 2:
		var slot_card: Card = _bench_blue_cards[slot_index]
		if not is_instance_valid(slot_card):
			continue
		slot_card.set_display_size(card_size)
		var side := -1.0 if slot_index == 0 else 1.0
		slot_card.position = Vector2(center.x + side * pair_step * 0.5 - card_size.x * 0.5, center.y - card_size.y * 0.5)
	_set_bench_drag_source_rect("single", Rect2(center - card_size * 0.5, card_size))
	for slot_index in 2:
		var slot_card_2: Card = _bench_blue_cards[slot_index]
		if is_instance_valid(slot_card_2):
			_set_bench_drag_source_rect("pair_%d" % slot_index, Rect2(slot_card_2.position, card_size))
	var center_rect := Rect2(center - card_size * 0.5, card_size)
	_set_bench_drag_source_rect("pack", center_rect)
	_set_bench_drag_source_rect("assembly", center_rect)

# --- Вкладка «ПАКИ» ---
func _refresh_packs_list() -> void:
	if not is_instance_valid(_packs_box):
		return
	for child in _packs_box.get_children():
		child.queue_free()
	var any_pack := false
	for rarity in range(3):
		var count := Global.get_player_pack_count(rarity)
		if count <= 0:
			continue
		any_pack = true
		var pack_item: PackItemScript = PackItemScript.new()
		pack_item.setup(rarity, count)
		pack_item.open_requested.connect(_on_pack_item_open_requested)
		_packs_box.add_child(pack_item)
	if not any_pack:
		var empty_label := Label.new()
		empty_label.text = LocX.t("no_packs_yet_nbuy_packs_in_the_shop_they_will_appear_here")
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_label.custom_minimum_size = Vector2(260, 70)
		empty_label.add_theme_color_override("font_color", UiStyle.COLOR_MUTED)
		_packs_box.add_child(empty_label)
	_refresh_counter()

func _on_pack_item_open_requested(rarity: int, amount: int, from_global: Vector2) -> void:
	_open_pack_direct(rarity, amount, from_global)

func _open_pack_direct(rarity: int, amount: int = 1, from_global: Vector2 = Vector2.ZERO) -> void:
	if _pack_overlay_active:
		return
	var consumed := Global.consume_player_packs(rarity, amount)
	if consumed <= 0:
		return
	_refresh_packs_list()
	var rewards: Array[CardData] = []
	for pack_index in range(consumed):
		var pack_rewards: Array[CardData] = Global.open_card_pack(rarity)
		rewards.append_array(pack_rewards)
	if not is_inside_tree():
		return
	if rewards.is_empty():
		Global.add_player_pack(rarity, consumed)
		_refresh_packs_list()
		var empty_dialog := AcceptDialog.new()
		empty_dialog.theme = UiStyle.make_theme()
		empty_dialog.title = LocX.t("empty_pack")
		empty_dialog.dialog_text = LocX.t("the_catalog_has_no_cards_for_this_pack_yet_the_pack_has_been_ret")
		empty_dialog.ok_button_text = LocX.t("ok")
		add_child(empty_dialog)
		empty_dialog.popup_centered(Vector2i(460, 150))
		return
	_pack_overlay_active = true
	_show_pack_opening_overlay(rarity, rewards, from_global, consumed)

func _show_pack_opening_overlay(rarity: int, rewards: Array[CardData], from_global: Vector2, consumed: int) -> void:
	var overlay := Control.new()
	overlay.name = "PackOpeningOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var zone := PackOpeningZoneScript.new()
	zone.overlay_mode = true
	overlay.add_child(zone)
	add_child(overlay)
	_pack_overlay_root = overlay
	zone.opening_finished.connect(_on_pack_overlay_finished)
	await get_tree().process_frame
	if not is_instance_valid(zone) or not is_inside_tree():
		return
	zone.begin_opening(rarity, rewards, from_global, consumed)

func _on_pack_overlay_finished(_rarity: int) -> void:
	_pack_overlay_active = false
	if is_instance_valid(_pack_overlay_root):
		_pack_overlay_root.queue_free()
	_pack_overlay_root = null
	_sync_inventory()
	_refresh_packs_list()

# --- Живой разностный список плиток в двух группах ---
func _sync_inventory() -> void:
	_loading_generation += 1
	var generation := _loading_generation
	_begin_tile_sig_pass()
	var catalog: Array[CardData] = CardDatabase.get_player_cards(true)
	if not is_inside_tree() or generation != _loading_generation:
		return
	_cards = catalog
	_rebuild_data_index()
	_loading_report("catalog", 0.45)
	var ordered := _current_ordered_keys()
	_sync_tile_group(_tile_panels, _tile_cards, cards_grid, ordered, false)
	if _frag_group_built:
		_sync_tile_group(_frag_tile_panels, _frag_tile_cards, _frag_grid, ordered, true)
	_loading_report("tiles", 0.85)
	if is_instance_valid(_empty_label):
		_empty_label.visible = _tile_panels.is_empty()
	_finish_inventory_refresh()
	_apply_bench_tile_visibility()
	_apply_selection_highlight()

func _tile_key_for(card_data: CardData, copy_uid: int = 0) -> String:
	if card_data == null:
		return ""
	var base_key := card_data.get_progress_key()
	return base_key if int(copy_uid) <= 0 else "%s#C%d" % [base_key, int(copy_uid)]

func _tile_copy_uid_for(key: String) -> int:
	var text := str(key)
	if text.contains("#C"):
		return maxi(0, text.get_slice("#C", 1).to_int())
	return 0

func _copy_number_by_uid(card_data: CardData, copy_uid: int) -> int:
	if card_data == null:
		return 1
	var number := 0
	for copy_record in Global.get_card_copy_records(card_data):
		number += 1
		if int((copy_record as Dictionary).get("uid", 0)) == int(copy_uid):
			return number
	return maxi(1, number)

func _tile_visible_in_group(card_data: CardData, _copy_uid: int, fragment_mode: bool) -> bool:
	if card_data == null:
		return false
	if fragment_mode:
		return Global.get_card_fragment_count(card_data) > 0
	return Global.get_owned_card_count(card_data) > 0

func _display_copy_uid_for(card_data: CardData) -> int:
	if card_data == null:
		return 0
	var preferred_uid := Global.get_main_copy_uid(card_data)
	if preferred_uid > 0:
		for copy_record in Global.get_card_copy_records(card_data):
			if int((copy_record as Dictionary).get("uid", 0)) == preferred_uid:
				return preferred_uid
	var display_uid := 0
	var best_level := -1
	for copy_record in Global.get_card_copy_records(card_data):
		var copy_uid := int((copy_record as Dictionary).get("uid", 0))
		var copy_level := clampi(int((copy_record as Dictionary).get("level", 1)), 1, 3)
		if copy_uid > 0 and (display_uid <= 0 or copy_level > best_level):
			display_uid = copy_uid
			best_level = copy_level
	return display_uid

func _sync_tile_group(tiles: Dictionary, visuals: Dictionary, grid: HFlowContainer, ordered: Array[String], fragment_mode: bool) -> void:
	var plan := _plan_tile_group(tiles, visuals, grid, ordered, fragment_mode)
	for task in plan["tasks"]:
		_create_planned_tile(task, tiles, visuals, grid)
	_order_tile_group(tiles, grid, plan["present"])

func _plan_tile_group(tiles: Dictionary, visuals: Dictionary, _grid: HFlowContainer, ordered: Array[String], fragment_mode: bool) -> Dictionary:
	for key in tiles.keys():
		var data: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
		var keep: bool = ordered.has(str(data.get_progress_key())) if data != null else false
		keep = keep and _tile_visible_in_group(data, _tile_copy_uid_for(str(key)), fragment_mode)
		keep = keep and (fragment_mode or _tile_copy_uid_for(str(key)) == _display_copy_uid_for(data) or (_expanded_card_keys.has(data.get_progress_key()) and not Global.get_card_copy_record(data, _tile_copy_uid_for(str(key))).is_empty()))
		if not keep:
			var stale_tile: Variant = tiles.get(str(key))
			if stale_tile is Control and is_instance_valid(stale_tile):
				(stale_tile as Control).queue_free()
			tiles.erase(str(key))
			visuals.erase(str(key))
			_tile_data_by_key.erase(str(key))
			_level_by_key.erase(str(key))
	var present: Array[String] = []
	var tasks: Array = []
	for base_key in ordered:
		var card_data: CardData = _data_by_key.get(base_key)
		if card_data == null:
			continue
		var copy_uids: Array[int] = []
		if fragment_mode:
			if _tile_visible_in_group(card_data, 0, true):
				copy_uids.append(0)
		else:
			var display_uid := _display_copy_uid_for(card_data)
			if display_uid > 0 and _tile_visible_in_group(card_data, display_uid, false):
				copy_uids.append(display_uid)
				if _expanded_card_keys.has(card_data.get_progress_key()):
					for copy_record in Global.get_card_copy_records(card_data):
						var copy_uid_v := int((copy_record as Dictionary).get("uid", 0))
						if copy_uid_v > 0 and not copy_uids.has(copy_uid_v):
							copy_uids.append(copy_uid_v)
		for copy_uid in copy_uids:
			var tile_key := _tile_key_for(card_data, copy_uid)
			present.append(tile_key)
			var tile: Control = tiles.get(tile_key)
			if is_instance_valid(tile):
				_update_tile_content(tile, card_data, copy_uid, fragment_mode)
			else:
				tasks.append({"data": card_data, "copy_uid": copy_uid, "fragment": fragment_mode, "key": tile_key})
	return {"tasks": tasks, "present": present, "tiles": tiles, "visuals": visuals}

func _create_planned_tile(task: Dictionary, tiles: Dictionary, visuals: Dictionary, grid: HFlowContainer) -> void:
	var new_tile := _make_inventory_tile(task["data"], int(task["copy_uid"]), bool(task["fragment"]), true)   # v196: торцы веера — отложенно
	tiles[str(task["key"])] = new_tile
	visuals[str(task["key"])] = new_tile.visual_card
	grid.add_child(new_tile)
	if new_tile.has_meta("v196_pending_peeks"):
		_pending_peek_tiles.append(new_tile)   # v196

func _start_deferred_inventory_load() -> void:
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_loading_report("ui", 0.15)
	await _sync_inventory_chunked()

func _sync_inventory_chunked() -> void:
	_loading_generation += 1
	var generation := _loading_generation
	_pending_peek_tiles.clear()   # v196
	_begin_tile_sig_pass()
	var catalog: Array[CardData] = CardDatabase.get_player_cards(true)
	if not is_inside_tree() or generation != _loading_generation:
		return
	_cards = catalog
	_rebuild_data_index()
	_loading_report("catalog", 0.45)
	var ordered := _current_ordered_keys()
	var frame_started_msec := float(Time.get_ticks_msec())   # v196: см. tile_frame_budget
	var group_plans: Array = [
		_plan_tile_group(_tile_panels, _tile_cards, cards_grid, ordered, false),
	]
	if _frag_group_built:
		group_plans.append(_plan_tile_group(_frag_tile_panels, _frag_tile_cards, _frag_grid, ordered, true))
	var total_tasks := 0
	for group_plan in group_plans:
		total_tasks += (group_plan["tasks"] as Array).size()
	CardDatabase.prime_collection_cover_warmup()
	var created_tasks := 0
	# v196: бюджет кадра снижен до 8 мс (и при экране загрузки тоже); отсчёт кадра ведётся
	# ДО планирования, чтобы полные Card.setup торцов веера из _plan_tile_group тоже
	# считались в бюджет кадра.
	var tile_frame_budget := 8.0
	for group_index in range(group_plans.size()):
		var group_plan: Dictionary = group_plans[group_index]
		var group_grid: HFlowContainer = cards_grid if group_index == 0 else _frag_grid
		for task in group_plan["tasks"]:
			if generation != _loading_generation or not is_inside_tree():
				return
			# v196: сначала добираем торцы веера уже созданных плиток — по одной карте за шаг, в бюджете кадра
			while not _pending_peek_tiles.is_empty() and float(Time.get_ticks_msec()) - frame_started_msec < tile_frame_budget:
				_build_pending_tile_peeks()
			if not _pending_peek_tiles.is_empty() and float(Time.get_ticks_msec()) - frame_started_msec >= tile_frame_budget:
				# v196: кадр уже потрачен на торцы — новая плитка в следующем кадре
				await get_tree().process_frame
				frame_started_msec = float(Time.get_ticks_msec())
			_create_planned_tile(task, group_plan["tiles"], group_plan["visuals"], group_grid)
			created_tasks += 1
			if float(Time.get_ticks_msec()) - frame_started_msec >= tile_frame_budget:
				_loading_report("tiles", 0.45 + 0.4 * float(created_tasks) / maxf(1.0, float(maxi(1, total_tasks))))
				await get_tree().process_frame
				frame_started_msec = float(Time.get_ticks_msec())
		_order_tile_group(group_plan["tiles"], group_grid, group_plan["present"])
	# v196: торцы веера последних плиток — в бюджете кадра, до закрытия экрана загрузки
	while not _pending_peek_tiles.is_empty():
		if generation != _loading_generation or not is_inside_tree():
			return
		_build_pending_tile_peeks()
		if float(Time.get_ticks_msec()) - frame_started_msec >= tile_frame_budget:
			await get_tree().process_frame
			frame_started_msec = float(Time.get_ticks_msec())
	if is_instance_valid(_empty_label):
		_empty_label.visible = _tile_panels.is_empty()
	_finish_inventory_refresh()
	_apply_selection_highlight()

func _order_tile_group(tiles: Dictionary, grid: HFlowContainer, present: Array[String]) -> void:
	# v196: move_child — только если фактический индекс плитки отличается от целевого.
	# Устаревшие плитки (queue_free в _plan_tile_group / _sync_card_tiles) до конца кадра
	# остаются детьми контейнера и сдвигали индексы: каждая из них вызывала перенос всех
	# следующих плиток (O(n²) пересортировок контейнера). Теперь они сразу отсоединяются
	# от контейнера (само удаление узла — как раньше, в конце кадра), а живые плитки не
	# трогаются, пока их порядок верен.
	for child in grid.get_children():
		if child is Control and (child as Control).is_queued_for_deletion():
			grid.remove_child(child)
	var index := 0
	for key in present:
		var tile: Variant = tiles.get(key)
		if tile is Control and is_instance_valid(tile):
			if (tile as Control).get_index() != index:
				grid.move_child(tile as Control, index)
			index += 1

func _rebuild_data_index() -> void:
	_data_by_key.clear()
	for card_data in _cards:
		if card_data == null:
			continue
		_data_by_key[card_data.get_progress_key()] = card_data

func _current_ordered_keys() -> Array[String]:
	var ordered: Array[String] = []
	var seen: Dictionary = {}
	for card_data in _cards:
		if card_data == null or card_data.is_team_special or card_data.defense > 0:
			continue
		if Global.get_owned_card_count(card_data) <= 0 and Global.get_card_fragment_count(card_data) <= 0:
			continue
		var key := card_data.get_progress_key()
		if not seen.has(key):
			seen[key] = true
			ordered.append(key)
	return ordered

func _on_inventory_changed(card_id: String) -> void:
	if not is_inside_tree():
		return
	if not _ui_built:
		return
	var data: CardData = _data_by_key.get(card_id)
	if data == null:
		data = _find_card_by_key(card_id)
	if data == null:
		return
	_sync_card_tiles(data, false)
	_sync_card_tiles(data, true)
	if is_instance_valid(_empty_label):
		_empty_label.visible = _tile_panels.is_empty()
	_finish_inventory_refresh()

func _group_ordered_keys(tiles: Dictionary) -> Array[String]:
	var present: Array[String] = []
	for card_data in _cards:
		if card_data == null:
			continue
		var key_variants: Array[String] = [_tile_key_for(card_data, 0), _tile_key_for(card_data, _display_copy_uid_for(card_data))]
		if _expanded_card_keys.has(card_data.get_progress_key()):
			for copy_record in Global.get_card_copy_records(card_data):
				key_variants.append(_tile_key_for(card_data, int((copy_record as Dictionary).get("uid", 0))))
		for key_variant in key_variants:
			var key := str(key_variant)
			if tiles.has(key) and not present.has(key):
				present.append(key)
	return present

func _find_card_by_key(key: String) -> CardData:
	if key.is_empty():
		return null
	for card_data in _cards:
		if card_data != null and card_data.get_progress_key() == key:
			return card_data
	var fresh_catalog: Array[CardData] = CardDatabase.get_player_cards(true)
	if not fresh_catalog.is_empty():
		_cards = fresh_catalog
		_rebuild_data_index()
		for card_data in _cards:
			if card_data != null and card_data.get_progress_key() == key:
				return card_data
	return null

# v196: аура плитки каталога (GradientTexture2D 240×320) — ОБЩАЯ статическая текстура
# по ключу «редкость|fragment_mode». Раньше градиент и текстура создавались на КАЖДУЮ
# плитку (сотни текстур при сборке каталога). Узел TileAura остаётся своей у каждой плитки
# (свечение наведения меняет modulate узла, а не текстуру).
static var _tile_aura_cache: Dictionary = {}

static func _shared_tile_aura_texture(rarity: int, fragment_mode: bool) -> Texture2D:
	var key := "%d|%s" % [rarity, str(fragment_mode)]
	var cached: Texture2D = _tile_aura_cache.get(key)
	if cached != null:
		return cached
	var tile_aura_gradient := Gradient.new()
	tile_aura_gradient.set_color(0, Color(UiStyle.rarity_color(rarity), 0.30) if not fragment_mode else Color(0.72, 0.76, 0.86, 0.20))
	tile_aura_gradient.set_color(1, Color(UiStyle.rarity_color(rarity), 0.0) if not fragment_mode else Color(0.72, 0.76, 0.86, 0.0))
	var tile_aura_texture := GradientTexture2D.new()
	tile_aura_texture.gradient = tile_aura_gradient
	tile_aura_texture.fill = GradientTexture2D.FILL_RADIAL
	tile_aura_texture.fill_from = Vector2(0.5, 0.42)
	tile_aura_texture.fill_to = Vector2(0.5, 1.1)
	tile_aura_texture.width = 240
	tile_aura_texture.height = 320
	_tile_aura_cache[key] = tile_aura_texture
	return tile_aura_texture
func _make_inventory_tile(card_data: CardData, copy_uid: int = 0, fragment_mode := false, defer_peeks := false) -> CollectionTile:
	var key := _tile_key_for(card_data, copy_uid)
	var tile := CollectionTile.new()
	tile.room = self
	tile.tile_key = key
	tile.fragment_mode = fragment_mode
	_tile_data_by_key[key] = card_data
	var copy_level := _card_level_by_key(key)
	_level_by_key[key] = clampi(copy_level, 1, 3)
	tile.custom_minimum_size = Vector2(216, 352)
	tile.mouse_filter = Control.MOUSE_FILTER_STOP
	tile.set_meta("progress_key", key)
	tile.set_meta("title_lower", LocX.t(card_data.title).to_lower())
	var tile_style := StyleBoxFlat.new()
	tile_style.bg_color = Color(1.0, 1.0, 1.0, 0.0)
	tile_style.border_color = Color(1.0, 1.0, 1.0, 0.0)
	tile_style.set_border_width_all(1)
	tile_style.set_corner_radius_all(10)
	tile_style.set_content_margin_all(6)
	tile.add_theme_stylebox_override("panel", tile_style)
	tile.set_meta("tile_style", tile_style)
	tile.mouse_entered.connect(_on_tile_hover.bind(tile, true))
	tile.mouse_exited.connect(_on_tile_hover.bind(tile, false))
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 4)
	tile.add_child(content)
	var visual := Card.new()
	visual.hide_price_and_energy = true
	# Обложка не расшифровывается в кадре создания — подставится из прогрева.
	visual.defer_cover_decode = true
	var is_group_tile := fragment_mode or int(copy_uid) <= 0 or int(copy_uid) == _display_copy_uid_for(card_data)
	if int(copy_uid) > 0 and not is_group_tile:
		visual.set_meta("copy_uid", int(copy_uid))
	# v196: повторный setup основной карты убран: _update_tile_content в конце
	# _make_inventory_tile сам делает полный setup (с прогрессом и модификаторами) —
	# раньше карта собиралась дважды на каждую плитку.
	visual.set_process(false)
	visual.set_physics_process(false)
	visual.set_process_input(false)
	visual.price_panel_background_enabled = false
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_force_mouse_ignore_recursive(visual)
	var card_holder := Control.new()
	card_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_holder.custom_minimum_size = Vector2(200, 300)
	card_holder.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	var tile_aura := TextureRect.new()
	tile_aura.texture = _shared_tile_aura_texture(card_data.rarity, fragment_mode)   # v196: ОДНА текстура ауры на «редкость|fragment_mode»
	tile_aura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tile_aura.stretch_mode = TextureRect.STRETCH_SCALE
	tile_aura.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tile_aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tile_aura.name = "TileAura"
	card_holder.add_child(tile_aura)
	# Торцы веера создаются лениво в _update_tile_content (см. _ensure_peek_nodes).
	tile.set_meta("peek_nodes", [])
	tile.set_meta("card_holder", card_holder)
	visual.position = Vector2.ZERO
	card_holder.add_child(visual)
	content.add_child(card_holder)
	tile.visual_card = visual
	var main_badge := Label.new()
	main_badge.text = LocX.t("main_card")
	main_badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	main_badge.add_theme_font_size_override("font_size", 12)
	main_badge.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
	main_badge.add_theme_color_override("font_outline_color", Color(0.08, 0.07, 0.05))
	main_badge.add_theme_constant_override("outline_size", 4)
	main_badge.size = Vector2(200, 20)
	main_badge.position = Vector2(0, 2)
	main_badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	main_badge.visible = false
	card_holder.add_child(main_badge)
	tile.set_meta("main_badge", main_badge)
	if not fragment_mode and is_group_tile:
		var expand_btn := Control.new()
		expand_btn.name = "ExpandCopiesButton"
		expand_btn.position = Vector2(170, 318)
		expand_btn.size = Vector2(44, 44)
		expand_btn.mouse_filter = Control.MOUSE_FILTER_STOP
		expand_btn.mouse_entered.connect(_on_expand_btn_hover.bind(expand_btn, true))
		expand_btn.mouse_exited.connect(_on_expand_btn_hover.bind(expand_btn, false))
		expand_btn.draw.connect(_draw_expand_button.bind(expand_btn, card_data.get_progress_key()))
		expand_btn.gui_input.connect(_on_expand_button_input.bind(card_data.get_progress_key()))
		expand_btn.visible = Global.get_owned_card_count(card_data) >= 2
		card_holder.add_child(expand_btn)
		tile.set_meta("expand_btn", expand_btn)
	if fragment_mode:
		visual.visible = false
		var frag_pieces_holder := Control.new()
		frag_pieces_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		frag_pieces_holder.name = "FragPiecesHolder"
		frag_pieces_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		card_holder.add_child(frag_pieces_holder)
		tile.set_meta("frag_pieces_holder", frag_pieces_holder)
	var name_label := Label.new()
	name_label.text = LocX.t(card_data.title)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 14)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(name_label)
	var count_label := Label.new()
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(count_label)
	var rarity_label := Label.new()
	rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rarity_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(rarity_label)
	tile.set_meta("count_label", count_label)
	tile.set_meta("rarity_label", rarity_label)
	tile.gui_input.connect(_on_tile_input.bind(key, fragment_mode, tile))
	_update_tile_content(tile, card_data, copy_uid, fragment_mode, defer_peeks)
	return tile

func _update_tile_content(tile: Control, card_data: CardData, copy_uid: int = 0, fragment_mode := false, defer_peeks := false) -> void:
	var copy_level := _card_level_by_key(_tile_key_for(card_data, copy_uid))
	var fragments := Global.get_card_fragment_count(card_data)
	var content_sig := _tile_content_signature(card_data, int(copy_uid), bool(fragment_mode))
	if not content_sig.is_empty() and str(tile.get_meta("v69_content_sig", "")) == content_sig:
		return
	tile.set_meta("v69_content_sig", content_sig)
	var count_label: Label = tile.get_meta("count_label")
	if fragment_mode:
		count_label.text = LocX.t("fragments_d") % fragments
		if tile.has_meta("frag_pieces_holder"):
			var pieces_holder_v: Variant = tile.get_meta("frag_pieces_holder")
			if pieces_holder_v is Control and is_instance_valid(pieces_holder_v):
				var pieces_holder := pieces_holder_v as Control
				for old_piece in pieces_holder.get_children():
					old_piece.queue_free()
				if fragments > 0:
					var piece_stack := _make_fragment_pieces_stack(card_data, fragments)
					if piece_stack != null:
						var holder_box := Vector2(200.0, 300.0)
						var fit_scale: float = 1.0
						if piece_stack.size.y > holder_box.y:
							fit_scale = holder_box.y / piece_stack.size.y
						piece_stack.scale = Vector2(fit_scale, fit_scale)
						piece_stack.position = Vector2((holder_box.x - piece_stack.size.x * fit_scale) * 0.5 + 7.0 * fit_scale, holder_box.y - piece_stack.size.y * fit_scale)
						pieces_holder.add_child(piece_stack)
		if tile.visual_card != null and is_instance_valid(tile.visual_card):
			tile.visual_card.visible = false
	else:
		if int(copy_uid) > 0 and not tile.has_meta("expand_btn"):
			var copy_rec_v: Dictionary = Global.get_card_copy_record(card_data, int(copy_uid))
			count_label.text = LocX.t("level_d_d_xp") % [clampi(int(copy_rec_v.get("level", 1)), 1, 3), maxi(0, int(copy_rec_v.get("xp", 0)))]
		else:
			count_label.text = LocX.t("copies_d_level_d") % [Global.get_owned_card_count(card_data), clampi(copy_level, 1, 3)]
			if tile.has_meta("peek_nodes"):
				var peek_extras: Array = [] if _expanded_card_keys.has(card_data.get_progress_key()) else _peek_extra_records(card_data)
				var peek_is_group := int(copy_uid) <= 0 or int(copy_uid) == _display_copy_uid_for(card_data)
				var peek_nodes: Array = tile.get_meta("peek_nodes")
				if peek_is_group and not peek_extras.is_empty():
					peek_nodes = _ensure_peek_nodes(tile, mini(4, peek_extras.size()))
				if peek_is_group and not peek_extras.is_empty() and defer_peeks:
					# v196: при ПЕРВИЧНОЙ сборке каталога торцы веера строятся позже, по одной карте за шаг
					# (_build_pending_tile_peeks): плитка с четырьмя торцами — это пять полных Card.setup
					# (~25 мс в одном кадре), теперь кадр остаётся в бюджете 8 мс.
					for peek_node in peek_nodes:
						if peek_node is Control and is_instance_valid(peek_node):
							(peek_node as Control).visible = false
					tile.set_meta("v196_pending_peeks", {"card_data": card_data, "extras": peek_extras.duplicate(), "next": 0})
					_apply_peek_stack_geometry(tile, false)
				else:
					if tile.has_meta("v196_pending_peeks"):
						tile.remove_meta("v196_pending_peeks")   # v196: торцы собраны сразу — отложенная сборка не нужна
					var peek_shown := 0
					for peek_node in peek_nodes:
						if not (peek_node is Control and is_instance_valid(peek_node)):
							continue
						var peek_visible := peek_shown < peek_extras.size()
						(peek_node as Control).visible = peek_visible
						if peek_visible:
							_configure_peek_card(peek_node as Control, card_data, peek_extras[peek_shown])
							peek_shown += 1
					_apply_peek_stack_geometry(tile, false)
		if tile.has_meta("expand_btn"):
			var expand_node: Variant = tile.get_meta("expand_btn", null)
			if expand_node is Control and is_instance_valid(expand_node):
				(expand_node as Control).visible = Global.get_owned_card_count(card_data) >= 2 and _tile_key_is_main(str(tile.get_meta("progress_key")))
	var rarity_label: Label = tile.get_meta("rarity_label")
	rarity_label.text = Global.get_rarity_name(card_data.rarity)
	UiStyle.style_rarity_label(rarity_label, card_data.rarity, 12)
	var visual_card: Card = tile.visual_card
	if visual_card != null and is_instance_valid(visual_card) and not fragment_mode:
		if int(copy_uid) > 0 and not tile.has_meta("expand_btn"):
			visual_card.set_meta("copy_uid", int(copy_uid))
			visual_card.remove_meta("xp_copy_uid")
		else:
			visual_card.remove_meta("copy_uid")
			var group_xp_uid := _display_copy_uid_for(card_data)
			if group_xp_uid > 0:
				visual_card.set_meta("xp_copy_uid", group_xp_uid)
			else:
				visual_card.remove_meta("xp_copy_uid")
		visual_card.setup(card_data, true, false, false, clampi(copy_level, 1, 3))
		_force_mouse_ignore_recursive(visual_card)
		visual_card._refresh_progress_ui()
		visual_card.set_collection_battle_mods(Global.get_card_battle_modifiers(card_data, int(copy_uid)))
	var shading_owned := 0 if fragment_mode else 1
	FragmentsFXScript.apply_ownership_shading(visual_card, shading_owned, fragments if fragment_mode else 0)

# v196: полная настройка одного торца веера (вынесено из _update_tile_content, чтобы
# отложенная сборка _build_pending_tile_peeks делала ровно то же самое).
func _configure_peek_card(peek_control: Control, card_data: CardData, peek_record: Dictionary) -> void:
	var peek_card_node: Variant = null
	if peek_control.get_child_count() > 0:
		peek_card_node = peek_control.get_child(peek_control.get_child_count() - 1)
	if peek_card_node is Card and is_instance_valid(peek_card_node):
		(peek_card_node as Card).set_meta("copy_uid", int(peek_record.get("uid", 0)))
		(peek_card_node as Card).setup(card_data, false, false, false, clampi(int(peek_record.get("level", 1)), 1, 3))
		(peek_card_node as Card).hide_price_and_energy = true
		(peek_card_node as Card).price_panel_background_enabled = false
		(peek_card_node as Card).mouse_filter = Control.MOUSE_FILTER_IGNORE
		_force_mouse_ignore_recursive(peek_card_node as Node)
		(peek_card_node as Card).size = Card.CARD_SIZE
		(peek_card_node as Card).set_process(false)
		(peek_card_node as Card).set_process_input(false)
		(peek_card_node as Card).modulate = Color(1.0, 1.0, 1.0, 0.92)

# v196: отложенная сборка торцов веера при первичной сборке каталога — по ОДНОЙ карте торца
# за вызов (полный Card.setup торца ~4-5 мс; раньше плитка с четырьмя торцами собиралась
# целиком в одном кадре). Очередь _pending_peek_tiles заполняется в _create_planned_tile;
# вызывается из _sync_inventory_chunked в бюджете кадра. Возвращает true, если шаг выполнен.
func _build_pending_tile_peeks() -> bool:
	while not _pending_peek_tiles.is_empty():
		var tile: Variant = _pending_peek_tiles[0]
		if not (tile is Control) or not is_instance_valid(tile) or not tile.has_meta("v196_pending_peeks"):
			_pending_peek_tiles.pop_front()
			continue
		var pending: Dictionary = (tile as Control).get_meta("v196_pending_peeks", {})
		var peek_nodes: Array = (tile as Control).get_meta("peek_nodes", [])
		var extras: Array = pending.get("extras", [])
		var next: int = int(pending.get("next", 0))
		if next >= mini(4, extras.size()) or next >= peek_nodes.size():
			(tile as Control).remove_meta("v196_pending_peeks")
			_pending_peek_tiles.pop_front()
			_apply_peek_stack_geometry(tile as Control, false)
			continue
		var peek_control: Variant = peek_nodes[next]
		if peek_control is Control and is_instance_valid(peek_control):
			_configure_peek_card(peek_control as Control, pending.get("card_data"), extras[next])
			(peek_control as Control).visible = true
		pending["next"] = next + 1
		(tile as Control).set_meta("v196_pending_peeks", pending)
		if int(pending["next"]) >= mini(4, extras.size()):
			(tile as Control).remove_meta("v196_pending_peeks")
			_pending_peek_tiles.pop_front()
		_apply_peek_stack_geometry(tile as Control, false)
		return true
	return false

# --- Сигнатура плитки (пропуск полных пересборок) ---
# Мемоизация сигнатур на время ОДНОГО прохода синхронизации: путь обложки и
# mtime запрашиваются у диска один раз на карту, а не на каждую плитку/торец.
func _begin_tile_sig_pass() -> void:
	_cover_sig_memo.clear()
	_design_sig_memo.clear()

# Торцы веера создаются ТОЛЬКО когда есть что показать (лениво), в порядке
# отрисовки как раньше: peek0 поверх peek1 и т.д., все под основной картой.
func _ensure_peek_nodes(tile: Control, needed: int) -> Array:
	var nodes: Array = tile.get_meta("peek_nodes", [])
	if nodes.size() >= needed:
		return nodes
	var holder_value: Variant = tile.get_meta("card_holder", null)
	var visual_value: Variant = tile.get("visual_card")
	if not (holder_value is Control) or not is_instance_valid(holder_value) or not (visual_value is Control) or not is_instance_valid(visual_value):
		return nodes
	var holder := holder_value as Control
	var visual := visual_value as Control
	while nodes.size() < needed:
		var peek_root := Control.new()
		peek_root.size = Card.CARD_SIZE
		peek_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
		peek_root.visible = false
		peek_root.pivot_offset = peek_root.size
		peek_root.scale = Vector2(PEEK_CARD_SCALE, PEEK_CARD_SCALE)
		var peek_card := Card.new()
		peek_card.hide_price_and_energy = true
		peek_card.price_panel_background_enabled = false
		peek_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		peek_card.size = Card.CARD_SIZE
		peek_card.modulate = Color(1.0, 1.0, 1.0, 0.92)
		peek_card.defer_cover_decode = true
		_force_mouse_ignore_recursive(peek_card)
		peek_card.set_process(false)
		peek_card.set_physics_process(false)
		peek_card.set_process_input(false)
		peek_root.add_child(peek_card)
		holder.add_child(peek_root)
		holder.move_child(peek_root, maxi(0, visual.get_index() - nodes.size()))
		nodes.append(peek_root)
	tile.set_meta("peek_nodes", nodes)
	return nodes

func _tile_design_sig_for(card_data: CardData, copy_uid: int, level: int) -> String:
	if card_data == null:
		return ""
	var memo_key := "%s|%d|%d" % [card_data.get_progress_key(), int(copy_uid), int(level)]
	if _design_sig_memo.has(memo_key):
		return str(_design_sig_memo[memo_key])
	var variant_id := ""
	if int(copy_uid) > 0:
		variant_id = str(Global.get_card_copy_design_override(card_data, int(copy_uid))).strip_edges()
	if variant_id.is_empty():
		variant_id = str(Global.get_card_design_override(card_data, clampi(level, 1, 3))).strip_edges()
	if variant_id.is_empty() and level >= 2:
		variant_id = str(card_data.level_3_design_variant).strip_edges()
	if variant_id.is_empty():
		variant_id = str(card_data.level_2_design_variant).strip_edges()
	if variant_id.is_empty():
		variant_id = str(card_data.design_variant).strip_edges()
	if variant_id.is_empty():
		variant_id = str(Global.get_card_design_variant())
	_design_sig_memo[memo_key] = variant_id
	return variant_id

func _tile_cover_sig_for(card_data: CardData, copy_uid: int, level: int) -> String:
	var memo_key := "%s|%d|%d" % [card_data.get_progress_key(), int(copy_uid), int(level)]
	if _cover_sig_memo.has(memo_key):
		return str(_cover_sig_memo[memo_key])
	var cover_path := CardDatabase.get_card_auto_cover_path(card_data, clampi(level, 1, 3), true, maxi(0, int(copy_uid)))
	var cover_mtime := CardDatabase.cached_cover_mtime(cover_path)
	var sig := cover_path + "#" + str(cover_mtime)
	_cover_sig_memo[memo_key] = sig
	return sig

func _tile_content_signature(card_data: CardData, copy_uid: int, fragment_mode: bool) -> String:
	if card_data == null:
		return ""
	if fragment_mode:
		return "|".join(PackedStringArray(["frag", str(card_data.get_progress_key()), str(Global.get_card_fragment_count(card_data))]))
	var copy_level := _card_level_by_key(_tile_key_for(card_data, copy_uid))
	var parts: Array[String] = [
		str(card_data.get_progress_key()),
		str(copy_uid),
		str(copy_level),
		"0",
		str(Global.get_owned_card_count(card_data)),
		str(Global.get_card_fragment_count(card_data)),
		str(_display_copy_uid_for(card_data)),
		str(int(Global.get_card_copy_record(card_data, _display_copy_uid_for(card_data)).get("xp", 0))),
		"1" if _expanded_card_keys.has(card_data.get_progress_key()) else "0",
		_tile_cover_sig_for(card_data, int(copy_uid), copy_level),
		_tile_design_sig_for(card_data, int(copy_uid), copy_level),
		str(hash(Global.get_card_battle_modifiers(card_data, int(copy_uid)))),
		str(Global.get_rarity_name(card_data.rarity)),
	]
	if int(copy_uid) > 0:
		var copy_record := Global.get_card_copy_record(card_data, int(copy_uid))
		parts.append(str(int(copy_record.get("xp", 0))))
	for peek_record in _peek_extra_records(card_data):
		var peek_uid := int((peek_record as Dictionary).get("uid", 0))
		var peek_level := clampi(int((peek_record as Dictionary).get("level", 1)), 1, 3)
		parts.append("%d:%d:%s:%s" % [peek_uid, peek_level, _tile_design_sig_for(card_data, peek_uid, peek_level), _tile_cover_sig_for(card_data, peek_uid, peek_level)])
	return "|".join(PackedStringArray(parts))

func _on_tile_hover(tile: Control, hovered: bool) -> void:
	tile.set_meta("hovered", hovered)
	_refresh_tile_style(tile)
	_set_tile_glow(tile, hovered)

# v186: тёплое золотое свечение ауры плитки.
func _set_tile_glow(tile: Control, hovered: bool) -> void:
	if not is_instance_valid(tile):
		return
	var aura_variant: Variant = tile.find_child("TileAura", true, false)
	if not (aura_variant is Control) or not is_instance_valid(aura_variant as Control):
		return
	var aura: Control = aura_variant as Control
	var old_tween: Variant = tile.get_meta("glow_tween") if tile.has_meta("glow_tween") else null
	if old_tween is Tween and (old_tween as Tween).is_valid():
		(old_tween as Tween).kill()
	var glow_tween := create_tween()
	glow_tween.tween_property(aura, "modulate", Color(1.70, 1.48, 1.02, 1.0) if hovered else Color.WHITE, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tile.set_meta("glow_tween", glow_tween)

# v186: подсветка плитки тёплым золотом, имя — шампанское/золото. Рамок нет.
func _refresh_tile_style(tile: Control) -> void:
	if not is_instance_valid(tile):
		return
	var style: Variant = tile.get_meta("tile_style")
	if not (style is StyleBoxFlat):
		return
	var selected := str(tile.get_meta("progress_key", "")) == _selected_key
	var hovered := bool(tile.get_meta("hovered", false))
	var box := style as StyleBoxFlat
	tile.z_index = 3 if (selected or hovered) else 0
	if selected:
		box.bg_color = Color(1.0, 0.86, 0.48, 0.085)
	elif hovered:
		box.bg_color = Color(1.0, 0.88, 0.58, 0.045)
	else:
		box.bg_color = Color(1.0, 1.0, 1.0, 0.0)
	box.border_color = Color(1.0, 1.0, 1.0, 0.0)
	box.set_border_width_all(0)
	if tile.get_child_count() > 0:
		var content: Variant = tile.get_child(0)
		if content is VBoxContainer and (content as VBoxContainer).get_child_count() >= 2:
			var name_label: Variant = (content as VBoxContainer).get_child(1)
			if name_label is Label and is_instance_valid(name_label):
				(name_label as Label).add_theme_color_override("font_color", Color(1.0, 0.88, 0.55) if selected else Color(0.94, 0.90, 0.80))
	_apply_peek_stack_geometry(tile, true)

func _apply_selection_highlight() -> void:
	for fragment_pass in 2:
		var tiles: Dictionary = _frag_tile_panels if fragment_pass == 1 else _tile_panels
		for key in tiles.keys():
			var tile: Variant = tiles[key]
			if tile is Control and is_instance_valid(tile):
				_refresh_tile_style(tile as Control)
				var badge_card: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
				var show_badge: bool = fragment_pass == 0 and _tile_key_is_main(str(key)) and badge_card != null and _expanded_card_keys.has(badge_card.get_progress_key())
				if (tile as Control).has_meta("main_badge"):
					var badge: Variant = (tile as Control).get_meta("main_badge")
					if badge is Label and is_instance_valid(badge):
						(badge as Label).visible = show_badge

func _on_tile_input(event: InputEvent, tile_key: String, fragment_mode := false, _tile_node: Control = null) -> void:
	var card_data: CardData = _card_data_by_key(tile_key)
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			if event.shift_pressed:
				Global.add_card_fragments(card_data, 1)
				AudioManager.play_sfx("click")
				return
			AudioManager.play_sfx("click")
			_selected_key = tile_key
			_apply_selection_highlight()
			var popup_copy_uid := _tile_copy_uid_for(str(tile_key))
			if _tile_key_is_main(str(tile_key)):
				popup_copy_uid = 0
			_open_actions_popup(card_data, clampi(int(_level_by_key.get(tile_key, 1)), 1, 3), popup_copy_uid)
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.double_click:
				var tile_uid := _tile_copy_uid_for(str(tile_key))
				if tile_uid > 0:
					_bench_drop_copy_uid(card_data.get_progress_key(), tile_uid, _tile_global_rect(str(tile_key)))
				else:
					_bench_send_from_tile(tile_key, fragment_mode, event.shift_pressed)
				return
			if event.shift_pressed:
				_add_test_experience(card_data, _tile_copy_uid_for(tile_key))
			else:
				AudioManager.play_sfx("click")
				_selected_key = tile_key
				_apply_selection_highlight()

func _on_empty_area_input(event: InputEvent, _source: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _selected_key != "":
			_selected_key = ""
			_apply_selection_highlight()

func _add_test_experience(card_data: CardData, copy_uid: int = 0) -> void:
	var result: Dictionary = Global.add_card_test_experience(card_data, 100, copy_uid)
	AudioManager.play_sfx("click")
	_bench_flash_status(LocX.t("d_opyta_kopiya_d_d_ur") % [int(result.get("gained", 0)), _copy_number_by_uid(card_data, copy_uid), int(result.get("level", 1))])

# --- Всплывающее меню действий по карте (ПКМ) ---
func _open_actions_popup(card_data: CardData, tile_level: int = 0, copy_uid: int = 0) -> void:
	_close_actions_popup()
	_popup_copy_uid = copy_uid
	if card_data == null:
		return
	_popup_card = card_data
	_popup_card_level = clampi(int(tile_level), 0, 3)
	var popup_root := Control.new()
	popup_root.name = "CardActionsPopup"
	popup_root.z_index = 500
	popup_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	popup_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	popup_root.theme = UiStyle.make_theme()
	var dimmer := ColorRect.new()
	dimmer.color = Color(0.0, 0.0, 0.0, 0.62)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	dimmer.gui_input.connect(_on_popup_dimmer_input)
	popup_root.add_child(dimmer)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(780, 0)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	var panel_style := UiStyle.panel_style(UiStyle.COLOR_PANEL_2, 14, UiStyle.COLOR_LINE_STRONG)
	panel.add_theme_stylebox_override("panel", panel_style)
	popup_root.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 18)
	panel.add_child(margin)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 20)
	margin.add_child(body)
	var card_side := VBoxContainer.new()
	card_side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	body.add_child(card_side)
	_popup_preview_card = Card.new()
	_popup_preview_card.level_stars_enabled = false
	_popup_preview_card.hide_price_and_energy = true
	_popup_preview_card.price_panel_background_enabled = false
	_popup_preview_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_side.add_child(_popup_preview_card)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.custom_minimum_size = Vector2(430.0, 380.0)
	body.add_child(scroll)
	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 10)
	scroll.add_child(content)
	var title := Label.new()
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title.add_theme_font_size_override("font_size", 24)
	UiStyle.style_heading(title, 24)
	var title_row := HBoxContainer.new()
	title_row.add_theme_constant_override("separation", 8)
	content.add_child(title_row)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(title)
	popup_root.set_meta("title_label", title)
	_popup_covers_section = VBoxContainer.new()
	_popup_covers_section.add_theme_constant_override("separation", 6)
	_popup_covers_section.visible = false
	content.add_child(_popup_covers_section)
	var rarity_label := Label.new()
	content.add_child(rarity_label)
	popup_root.set_meta("rarity_label", rarity_label)
	var make_main_button := Button.new()
	make_main_button.text = LocX.t("make_main")
	make_main_button.focus_mode = Control.FOCUS_NONE
	make_main_button.pressed.connect(_make_popup_copy_main)
	make_main_button.visible = false
	content.add_child(make_main_button)
	popup_root.set_meta("make_main_button", make_main_button)
	var details_box := VBoxContainer.new()
	details_box.add_theme_constant_override("separation", 2)
	content.add_child(details_box)
	popup_root.set_meta("details_box", details_box)
	var scheme_option := OptionButton.new()
	scheme_option.custom_minimum_size = Vector2(170, 34)
	var current_override := ""
	if int(_popup_copy_uid) > 0:
		current_override = Global.get_card_copy_design_override(_popup_card, int(_popup_copy_uid))
	else:
		current_override = Global.get_card_design_override(_popup_card, clampi(_popup_card_level, 1, 3))
	scheme_option.add_item(LocX.t("scheme_default"))
	var scheme_index := 0
	var selected_scheme_index := 0
	for variant_id in UiStyle.card_design_variant_order():
		scheme_index += 1
		scheme_option.add_item(LocX.t(str(UiStyle.get_card_design_variant(str(variant_id)).get("name", str(variant_id)))))
		scheme_option.set_item_metadata(scheme_index, str(variant_id))
		if str(variant_id) == current_override:
			selected_scheme_index = scheme_index
	scheme_option.selected = selected_scheme_index
	scheme_option.item_selected.connect(func(choice_index: int) -> void:
		AudioManager.play_sfx("click")
		var chosen_id := str(scheme_option.get_item_metadata(choice_index)) if choice_index > 0 else ""
		if int(_popup_copy_uid) > 0:
			Global.set_card_copy_design_override(_popup_card, int(_popup_copy_uid), chosen_id)
		else:
			Global.set_card_design_override(_popup_card, clampi(_popup_card_level, 1, 3), chosen_id)
		_sync_inventory()
		_refresh_actions_popup()
	)
	title_row.add_child(scheme_option)
	var covers_toggle := Button.new()
	covers_toggle.text = LocX.t("cover_btn")
	covers_toggle.custom_minimum_size = Vector2(120, 34)
	covers_toggle.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		if is_instance_valid(_popup_covers_section):
			_popup_covers_section.visible = not _popup_covers_section.visible
			if _popup_covers_section.visible:
				_refresh_popup_covers()
	)
	title_row.add_child(covers_toggle)
	var covers_scroll := ScrollContainer.new()
	covers_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	covers_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	covers_scroll.custom_minimum_size = Vector2(0.0, 190.0)
	_popup_covers_section.add_child(covers_scroll)
	var covers_box := VBoxContainer.new()
	covers_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	covers_box.add_theme_constant_override("separation", 6)
	covers_scroll.add_child(covers_box)
	_popup_covers_box = covers_box
	_popup_reset_cover_button = Button.new()
	_popup_reset_cover_button.text = LocX.t("reset_cover_choice")
	_popup_reset_cover_button.pressed.connect(_reset_cover_selection)
	_popup_covers_section.add_child(_popup_reset_cover_button)
	var close_button := Button.new()
	close_button.text = LocX.t("close")
	close_button.pressed.connect(_close_actions_popup)
	content.add_child(close_button)
	add_child(popup_root)
	_actions_popup = popup_root
	_refresh_actions_popup()
	_velvet_style_popup()

func _on_popup_dimmer_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_close_actions_popup()

func _close_actions_popup() -> void:
	if _popup_card != null:
		_refresh_tile_art()
	_popup_card = null
	_popup_card_level = 0
	if is_instance_valid(_actions_popup):
		_actions_popup.queue_free()
	_actions_popup = null

func _refresh_actions_popup() -> void:
	if not is_instance_valid(_actions_popup) or _popup_card == null:
		return
	if is_instance_valid(_popup_preview_card):
		if int(_popup_copy_uid) > 0:
			_popup_preview_card.set_meta("copy_uid", int(_popup_copy_uid))
		else:
			_popup_preview_card.remove_meta("copy_uid")
		_popup_preview_card.setup(_popup_card, false, false, false, _popup_level_for_display())
		_popup_preview_card.set_display_size(Vector2(280.0, 392.0))
		_popup_preview_card.set_collection_battle_mods(Global.get_card_battle_modifiers(_popup_card, int(_popup_copy_uid)))
	_refresh_popup_make_main()
	var title: Label = _actions_popup.get_meta("title_label")
	title.text = LocX.t(_popup_card.title)
	var rarity_label: Label = _actions_popup.get_meta("rarity_label")
	rarity_label.text = Global.get_rarity_name(_popup_card.rarity)
	UiStyle.style_rarity_label(rarity_label, _popup_card.rarity, 15)
	_refresh_popup_details()
	_refresh_resources()
	if is_instance_valid(_popup_covers_section) and _popup_covers_section.visible:
		_refresh_popup_covers()

func _popup_level_for_display() -> int:
	if _popup_card == null:
		return 1
	if _popup_card_level > 0:
		return clampi(_popup_card_level, 1, 3)
	return clampi(Global.get_card_display_level(_popup_card), 1, 3)

func _theme_hex(color_value: Color) -> String:
	return "#%02x%02x%02x" % [roundi(clampf(color_value.r, 0.0, 1.0) * 255.0), roundi(clampf(color_value.g, 0.0, 1.0) * 255.0), roundi(clampf(color_value.b, 0.0, 1.0) * 255.0)]

func _refresh_popup_details() -> void:
	if not is_instance_valid(_actions_popup) or _popup_card == null:
		return
	if not _actions_popup.has_meta("details_box"):
		return
	var box: Variant = _actions_popup.get_meta("details_box")
	if not (box is VBoxContainer and is_instance_valid(box)):
		return
	var details_box := box as VBoxContainer
	for child in details_box.get_children():
		details_box.remove_child(child)
		child.queue_free()
	var card := _popup_card
	var level := _popup_level_for_display()
	var xp_line := ""
	if card.defense <= 0:
		var progress_info := Global.get_card_progress(card)
		var xp_now := maxi(0, int(progress_info.get("current_level_xp", 0)))
		var xp_need := maxi(1, int(progress_info.get("next_level_xp", 1)))
		xp_line = LocX.t("xp_d_d_d_to_the_next_level") % [xp_now, xp_now, xp_need] if level < 3 else LocX.t("max_level_xp_d") % xp_now
	var perk_lines: Array[String] = []
	for trait_value in card.card_traits:
		var trait_id := int(trait_value)
		if CardData.HIDDEN_PARAM_TRAITS.has(trait_id):
			continue
		perk_lines.append(LocX.trait_info(trait_id))
	var description := LocX.t(card.description)
	description = description.replace("[", "[lb]").replace("]", "[rb]")
	var accent_hex := _theme_hex(VelvetTheme.GOLD)
	var muted_hex := _theme_hex(VelvetTheme.MUTED)
	var text_hex := _theme_hex(VelvetTheme.CHAMPAGNE)
	var bb := Global.build_card_info_bbcode(card, card.defense, card.def_top, card.def_front, card.def_back, card.cost, card.price, Global.get_rarity_name(card.rarity), xp_line, perk_lines, description, accent_hex, muted_hex, text_hex, false)
	var info_label := RichTextLabel.new()
	info_label.bbcode_enabled = true
	info_label.fit_content = true
	info_label.scroll_active = false
	info_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info_label.add_theme_font_size_override("normal_font_size", 13)
	info_label.add_theme_font_size_override("bold_font_size", 13)
	info_label.add_theme_color_override("default_color", VelvetTheme.CHAMPAGNE)
	info_label.text = bb
	details_box.add_child(info_label)

# --- Выбор обложки карты ---
func _refresh_popup_covers() -> void:
	if not is_instance_valid(_popup_covers_box):
		return
	for child in _popup_covers_box.get_children():
		child.queue_free()
	if not is_instance_valid(_popup_reset_cover_button):
		return
	if _popup_card == null:
		_popup_reset_cover_button.disabled = true
		return
	var card_level := _popup_level_for_display()
	var cover_directory := CardDatabase.get_card_cover_directory(_popup_card)
	var selected_relative := ""
	if int(_popup_copy_uid) > 0:
		selected_relative = Global.get_card_copy_cover(_popup_card, int(_popup_copy_uid))
		if selected_relative.is_empty():
			selected_relative = Global.get_selected_card_cover(_popup_card)
	var auto_cover_path := CardDatabase.get_card_auto_cover_path(_popup_card, card_level, true, int(_popup_copy_uid))
	var any_cover := false
	if not cover_directory.is_empty():
		for level in range(card_level, 0, -1):
			var level_paths: Array[String] = CardDatabase.get_card_level_cover_paths(_popup_card, level)
			if level_paths.is_empty():
				continue
			any_cover = true
			var level_label := Label.new()
			level_label.text = LocX.t("level_d_2") % level
			level_label.add_theme_font_size_override("font_size", 13)
			_popup_covers_box.add_child(level_label)
			var flow := HFlowContainer.new()
			flow.add_theme_constant_override("h_separation", 8)
			flow.add_theme_constant_override("v_separation", 8)
			_popup_covers_box.add_child(flow)
			for cover_path in level_paths:
				var relative_path := "%d/%s" % [level, cover_path.get_file()]
				flow.add_child(_make_cover_button(cover_path, relative_path, selected_relative, auto_cover_path))
	if not any_cover:
		var empty_label := Label.new()
		empty_label.text = LocX.t("no_covers_found_put_images_into_subfolders_1_2_or_3")
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UiStyle.style_muted(empty_label, 13)
		_popup_covers_box.add_child(empty_label)
	if int(_popup_copy_uid) > 0:
		_popup_reset_cover_button.disabled = Global.get_card_copy_cover(_popup_card, int(_popup_copy_uid)).is_empty()
	else:
		_popup_reset_cover_button.disabled = selected_relative.is_empty()

func _make_cover_button(cover_path: String, relative_path: String, selected_relative: String, auto_cover_path: String) -> Button:
	var cover_button := Button.new()
	cover_button.custom_minimum_size = Vector2(104.0, 146.0)
	cover_button.tooltip_text = cover_path.get_file()
	var cover_texture := CardDatabase.load_cover_texture(cover_path)
	if cover_texture != null:
		cover_button.icon = cover_texture
		cover_button.expand_icon = true
		cover_button.flat = false
	else:
		cover_button.text = cover_path.get_file()
	var border_color: Color = VelvetTheme.GOLD_DEEP
	var border_width := 1
	if relative_path == selected_relative:
		border_color = VelvetTheme.GOLD_HI
		border_width = 2
	elif cover_path == auto_cover_path:
		border_color = VelvetTheme.GOLD
	for style_name in ["normal", "hover", "pressed", "focus"]:
		var style := StyleBoxFlat.new()
		style.bg_color = VelvetTheme.ONYX
		style.set_border_width_all(border_width)
		style.border_color = border_color
		style.set_corner_radius_all(6)
		style.content_margin_left = 4.0
		style.content_margin_right = 4.0
		style.content_margin_top = 4.0
		style.content_margin_bottom = 4.0
		if style_name == "hover":
			style.bg_color = VelvetTheme.VELVET_MID
		cover_button.add_theme_stylebox_override(style_name, style)
	cover_button.mouse_entered.connect(func() -> void:
		_preview_cover_in_popup(relative_path)
	)
	cover_button.mouse_exited.connect(func() -> void:
		_preview_cover_in_popup("")
	)
	cover_button.pressed.connect(func():
		AudioManager.play_sfx("click")
		_on_cover_selected(relative_path)
	)
	return cover_button

func _preview_cover_in_popup(relative_path: String) -> void:
	if _popup_card == null or not is_instance_valid(_popup_preview_card):
		return
	var art_rect: TextureRect = _popup_preview_card.art_texture_rect
	if not is_instance_valid(art_rect):
		return
	if Global.card_art_hidden:
		_popup_preview_card._update_card_art()
		return
	var candidate := str(relative_path).strip_edges()
	var texture: Texture2D = null
	if not candidate.is_empty():
		var cover_directory := CardDatabase.get_card_cover_directory(_popup_card)
		if not cover_directory.is_empty():
			texture = CardDatabase.load_cover_texture(cover_directory.path_join(candidate))
	if texture != null:
		art_rect.texture = texture
	else:
		_popup_preview_card._update_card_art()

func _on_cover_selected(relative_path: String) -> void:
	if _popup_card == null:
		return
	if int(_popup_copy_uid) > 0:
		Global.set_card_copy_cover(_popup_card, int(_popup_copy_uid), relative_path)
	else:
		Global.set_selected_card_cover(_popup_card, relative_path)
	_refresh_popup_covers()
	_preview_cover_in_popup(relative_path)

func _reset_cover_selection() -> void:
	if _popup_card == null:
		return
	if int(_popup_copy_uid) > 0:
		Global.set_card_copy_cover(_popup_card, int(_popup_copy_uid), "")
	else:
		Global.clear_selected_card_cover(_popup_card)
	_refresh_popup_covers()
	_preview_cover_in_popup("")

func _refresh_tile_art() -> void:
	if _popup_card == null:
		return
	var base_key := _popup_card.get_progress_key()
	for visuals in [_tile_cards, _frag_tile_cards]:
		for tile_key in visuals.keys():
			if str(tile_key).get_slice("#L", 0).get_slice("#C", 0) != base_key:
				continue
			var tile_card: Variant = visuals.get(tile_key)
			if tile_card is Card and is_instance_valid(tile_card):
				(tile_card as Card)._update_card_art()
	for panel_key in _tile_panels.keys():
		if str(panel_key).get_slice("#L", 0).get_slice("#C", 0) != base_key:
			continue
		var panel_tile: Variant = _tile_panels.get(panel_key)
		if not (panel_tile is Control and is_instance_valid(panel_tile)) or not (panel_tile as Control).has_meta("peek_nodes"):
			continue
		for peek_node in ((panel_tile as Control).get_meta("peek_nodes") as Array):
			if not (peek_node is Control and is_instance_valid(peek_node)):
				continue
			var peek_root := peek_node as Control
			if peek_root.get_child_count() <= 0:
				continue
			var peek_card: Variant = peek_root.get_child(peek_root.get_child_count() - 1)
			if peek_card is Card and is_instance_valid(peek_card):
				(peek_card as Card)._update_card_art()

func _on_craft_animation_finished() -> void:
	_refresh_resources()
	_sync_inventory()

# --- Полёт монеток награды ---
func _make_flight_coin(kind: String) -> Control:
	var coin_size := 26.0
	var coin: Control = null
	match kind:
		"bbucks":
			coin = UiStyle.make_bbucks_icon(coin_size)
		"silver":
			coin = UiStyle.make_silver_icon(coin_size)
		"gold":
			coin = UiStyle.make_gold_icon(coin_size)
		_:
			coin = UiStyle.make_material_icon(coin_size)
	coin.size = Vector2(coin_size, coin_size)
	coin.pivot_offset = coin.size * 0.5
	coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	coin.z_index = 60
	return coin

func _launch_coin_flight(kind: String, amount: int, target: Control, origin_rect: Rect2, tick: Callable) -> void:
	if not is_instance_valid(target) or amount <= 0:
		return
	var total_coins := clampi(amount, 1, 10)
	var flight_layer := Control.new()
	flight_layer.name = "ResourceCoinFlight"
	flight_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flight_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(flight_layer)
	var origin := origin_rect.get_center()
	var target_center := target.get_global_rect().get_center()
	flight_layer.set_meta("arrived", 0)
	for coin_index in range(total_coins):
		var coin := _make_flight_coin(kind)
		flight_layer.add_child(coin)
		coin.position = origin + Vector2(randf_range(-34.0, 34.0), randf_range(-20.0, 20.0))
		coin.scale = Vector2.ONE * 0.4
		coin.modulate.a = 0.0
		var delay := 0.05 + coin_index * 0.09
		var coin_tween := coin.create_tween()
		coin_tween.tween_interval(delay)
		coin_tween.tween_property(coin, "modulate:a", 1.0, 0.08)
		coin_tween.parallel().tween_property(coin, "scale", Vector2.ONE, 0.12)
		coin_tween.tween_property(coin, "position", target_center + Vector2(randf_range(-8.0, 8.0), randf_range(-8.0, 8.0)), 0.5).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		coin_tween.tween_callback(func() -> void:
			var arrived := int(flight_layer.get_meta("arrived", 0)) + 1
			flight_layer.set_meta("arrived", arrived)
			tick.call(arrived)
			coin.queue_free()
			if arrived >= total_coins and is_instance_valid(flight_layer):
				flight_layer.queue_free()
		)

func _close() -> void:
	_close_actions_popup()
	Card.flush_pending_covers(0)
	if Global.card_inventory_changed.is_connected(_on_inventory_changed):
		Global.card_inventory_changed.disconnect(_on_inventory_changed)
	closed.emit()
	queue_free()

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		_clear_drag_forecast()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		var viewport := get_viewport()
		if _pack_overlay_active:
			if viewport != null:
				viewport.set_input_as_handled()
			return
		if is_instance_valid(_actions_popup):
			_close_actions_popup()
			if viewport != null:
				viewport.set_input_as_handled()
			return
		if not _expanded_card_keys.is_empty():
			_collapse_all_expanded(false)
			if viewport != null:
				viewport.set_input_as_handled()
			return
		_close()
		if viewport != null:
			viewport.set_input_as_handled()

# =====================================================================
# ПАНЕЛЬ ДЕЙСТВИЙ
# =====================================================================
func _make_drag_preview_wrapper(visual: Control, grab_point: Vector2, cache_key: String = "") -> Control:
	var wrapper := Control.new()
	wrapper.set_script(DRAG_VISUAL_SCRIPT)
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrapper.clip_contents = false
	wrapper.z_index = 4096
	var visual_size := visual.size
	if visual_size.x < 1.0 or visual_size.y < 1.0:
		visual_size = Vector2(200, 280)
		visual.size = visual_size
	wrapper.custom_minimum_size = visual_size
	wrapper.size = visual_size
	var clamped := grab_point.clamp(Vector2.ZERO, visual_size)
	visual.position = -clamped
	visual.pivot_offset = clamped
	wrapper.visual_node = visual
	wrapper.add_child(visual)
	# v196: призрак из кэша — после переноса возвращается в кэш, а не освобождается с превью.
	if not cache_key.is_empty():
		wrapper.rehome_callback = Callable(self, "_rehome_bench_ghost").bind(cache_key)   # visual_node придёт аргументом вызова
	return wrapper

class CollectionTile extends PanelContainer:
	var room: Node = null
	var tile_key := ""
	var visual_card: Card = null
	var fragment_mode := false

	func _get_drag_data(at_position: Vector2) -> Variant:
		if room == null:
			return null
		var card_data: CardData = room.call("_card_data_by_key", tile_key)
		if card_data == null:
			return null
		if fragment_mode:
			return _get_fragment_drag_data(card_data, at_position)
		var drag_copy_uid: Variant = room.call("_tile_copy_uid_for", tile_key)
		if int(drag_copy_uid) > 0:
			var copy_record: Dictionary = Global.get_card_copy_record(card_data, int(drag_copy_uid))
			var copy_level := clampi(int(copy_record.get("level", 1)), 1, 3)
			var copy_ghost: Card = room.call("_make_bench_ghost_card", card_data, Vector2(200, 280), copy_level, int(drag_copy_uid), true)   # v196: из кэша призраков
			if copy_ghost != null:
				var copy_offset := Vector2.ZERO
				if is_instance_valid(visual_card) and visual_card.size.x > 1.0:
					copy_offset = visual_card.get_global_rect().position - get_global_rect().position
				var copy_grab := (at_position - copy_offset).clamp(Vector2.ZERO, copy_ghost.size)
				copy_ghost.modulate = Color(1, 1, 1, 0.55)
				set_drag_preview(room.call("_make_drag_preview_wrapper", copy_ghost, copy_grab, room.call("_bench_ghost_cache_key", card_data, int(drag_copy_uid), copy_level, Vector2(200, 280))))
			else:
				set_drag_preview(_empty_drag_preview())
			if is_instance_valid(visual_card):
				visual_card.modulate = Color(1, 1, 1, 0.5)
			return {"type": "room_copy", "progress_key": str(card_data.get_progress_key()), "copy_uid": int(drag_copy_uid), "source_key": tile_key}
		var ghost: Card = room.call("_make_bench_ghost_card", card_data, room.BENCH_CARD_SIZE, 0, 0, true)   # v196: из кэша призраков
		if ghost != null:
			var drag_size := Vector2(200, 280)
			var card_offset := Vector2.ZERO
			if is_instance_valid(visual_card) and visual_card.size.x > 1.0:
				drag_size = visual_card.size
				card_offset = visual_card.get_global_rect().position - get_global_rect().position
			ghost.set_display_size(drag_size)
			ghost.modulate = Color(1, 1, 1, 0.55)
			var grab_point := (at_position - card_offset).clamp(Vector2.ZERO, drag_size)
			set_drag_preview(room.call("_make_drag_preview_wrapper", ghost, grab_point, room.call("_bench_ghost_cache_key", card_data, 0, 0, room.BENCH_CARD_SIZE)))
		else:
			set_drag_preview(_empty_drag_preview())
		if is_instance_valid(visual_card):
			visual_card.modulate = Color(1, 1, 1, 0.5)
		return {"type": "room_card", "progress_key": tile_key, "source_key": tile_key}

	func _empty_drag_preview() -> Control:
		var preview := Control.new()
		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return preview

	func _get_fragment_drag_data(card_data: CardData, at_position: Vector2) -> Variant:
		var fragments := Global.get_card_fragment_count(card_data)
		if fragments <= 0:
			return null
		var take := 1
		if Input.is_key_pressed(KEY_SHIFT):
			take = maxi(1, fragments - int(room.call("_bench_staged_count_for", card_data)))
		var band_offset := int(room.call("_bench_total_staged")) + int(room.call("_bench_universals_total"))
		var stack: Control = room.call("_make_fragment_drag_ghost", card_data, take, band_offset)
		if stack == null:
			return null
		var card_offset := Vector2.ZERO
		var card_size := Vector2(200, 280)
		if is_instance_valid(visual_card) and visual_card.size.x > 1.0:
			card_size = visual_card.size
			card_offset = visual_card.get_global_rect().position - get_global_rect().position
		var grab_point := (at_position - card_offset + (card_size - stack.size) * 0.5).clamp(Vector2.ZERO, stack.size)
		set_drag_preview(room.call("_make_drag_preview_wrapper", stack, grab_point))
		if is_instance_valid(visual_card):
			visual_card.modulate = Color(1, 1, 1, 0.5)
		return {"type": "room_frags", "progress_key": tile_key, "count": take}

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		if room == null or not (data is Dictionary):
			return false
		var payload_kind := str((data as Dictionary).get("type", ""))
		if payload_kind == "bench_mod" or payload_kind == "bench_frag":
			room.call("_preview_modifier_on_tile", tile_key, str((data as Dictionary).get("kind", "")))
		if payload_kind == "room_copy":
			return str(tile_key).split("#C")[0] == str((data as Dictionary).get("progress_key", ""))
		return payload_kind == "bench_mod" or payload_kind == "bench_frag" or payload_kind == "bench_take_card" or payload_kind == "bench_take_frags" or payload_kind == "bench_take_pack"

	func _drop_data(_at_position: Vector2, data: Variant) -> void:
		if room == null or not (data is Dictionary):
			return
		var payload := data as Dictionary
		match str(payload.get("type", "")):
			"bench_mod":
				room.call("_apply_modifier_to_collection_card", str(payload.get("kind", "")), tile_key)
			"bench_frag":
				room.call("_apply_universal_fragment_to_collection", str(payload.get("kind", "")), tile_key)
			"bench_take_card":
				room.call("_bench_return_card_to_collection", str(payload.get("slot", "")))
			"bench_take_frags":
				room.call("_bench_return_fragments_to_collection")
			"bench_take_pack":
				room.call("_bench_return_pack_to_collection")
			"room_copy":
				if str(payload.get("source_key", "")) == str(tile_key):
					return
				room.call("_make_copy_main", str(payload.get("progress_key", "")), int(payload.get("copy_uid", 0)))

	func _notification(what: int) -> void:
		if what == NOTIFICATION_DRAG_END and is_instance_valid(visual_card):
			visual_card.modulate = Color(1, 1, 1, 1.0)

class BenchDropZone extends PanelContainer:
	var room: Node = null

	func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
		if room == null or not (data is Dictionary):
			return false
		var payload := data as Dictionary
		if payload.has("pack_rarity"):
			return not bool(room.call("_bench_overlay_busy"))
		var payload_kind := str(payload.get("type", ""))
		if payload_kind == "bench_mod" or payload_kind == "bench_frag":
			room.call("_preview_modifier_on_bench", _at_position, str(payload.get("kind", "")))
		if payload_kind == "room_card" or payload_kind == "room_frags" or payload_kind == "room_copy":
			return not bool(room.call("_bench_overlay_busy"))
		if payload_kind == "bench_mod":
			return bool(room.call("_bench_has_card"))
		if payload_kind == "bench_frag":
			return bool(room.call("_bench_in_assembly")) or bool(room.call("_bench_has_card"))
		return false

	func _drop_data(_at_position: Vector2, data: Variant) -> void:
		if room == null or not (data is Dictionary):
			return
		var payload := data as Dictionary
		if payload.has("pack_rarity"):
			room.call("_bench_stage_pack", int(payload["pack_rarity"]), maxi(1, int(payload.get("pack_amount", 1))))
			return
		match str(payload.get("type", "")):
			"room_card":
				room.call("_bench_drop_card", str(payload.get("progress_key", "")))
			"room_copy":
				room.call("_bench_drop_copy_uid", str(payload.get("progress_key", "")), int(payload.get("copy_uid", 0)))
			"room_frags":
				room.call("_bench_drop_fragments", str(payload.get("progress_key", "")), maxi(0, int(payload.get("count", 0))))
			"bench_mod":
				room.call("_bench_apply_modifier_direct", str(payload.get("kind", "")), _at_position)
			"bench_frag":
				if bool(room.call("_bench_in_assembly")):
					room.call("_bench_add_universal", str(payload.get("kind", "")))
				else:
					room.call("_bench_add_universal_to_card", str(payload.get("kind", "")), _at_position)

class BenchDragSource extends Control:
	var room: Node = null
	var source_kind := ""
	var drop_zone: Control = null

	func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
		if drop_zone == null or room == null:
			return false
		return bool(drop_zone._can_drop_data((global_position + at_position) - drop_zone.global_position, data))

	func _drop_data(at_position: Vector2, data: Variant) -> void:
		if drop_zone == null or room == null:
			return
		drop_zone._drop_data((global_position + at_position) - drop_zone.global_position, data)

	func _get_drag_data(_at_position: Vector2) -> Variant:
		if room == null:
			return null
		if bool(room.get("_sacrifice_mode")):
			return null
		var preview: Control = null
		match source_kind:
			"single":
				var single_data: CardData = room.get("_bench_single")
				if single_data == null:
					return null
				var single_level: int = room.get("_bench_single_level")
				var ghost_card: Card = room.call("_make_bench_ghost_card", single_data, room.BENCH_CARD_SIZE, single_level, 0, true)   # v196: из кэша призраков
				if ghost_card == null:
					return null
				ghost_card.modulate = Color(1, 1, 1, 0.6)
				preview = room.call("_make_drag_preview_wrapper", ghost_card, ghost_card.size * 0.5, room.call("_bench_ghost_cache_key", single_data, 0, single_level, room.BENCH_CARD_SIZE))
			"pair_0", "pair_1":
				var pair_index := 0 if source_kind == "pair_0" else 1
				var pair_cards: Array[CardData] = room.get("_bench_pair")
				if pair_cards.size() < 2:
					return null
				var pair_levels: Array[int] = room.get("_bench_pair_levels")
				var pair_level := pair_levels[pair_index] if pair_index < pair_levels.size() else 1
				var pair_ghost: Card = room.call("_make_bench_ghost_card", pair_cards[pair_index], room.BENCH_CARD_SIZE, pair_level, 0, true)   # v196: из кэша призраков
				if pair_ghost == null:
					return null
				pair_ghost.modulate = Color(1, 1, 1, 0.6)
				preview = room.call("_make_drag_preview_wrapper", pair_ghost, pair_ghost.size * 0.5, room.call("_bench_ghost_cache_key", pair_cards[pair_index], 0, pair_level, room.BENCH_CARD_SIZE))
			"assembly":
				var assembly_data: CardData = room.get("_bench_assembly")
				if assembly_data == null:
					return null
				var assembly_count: int = mini(5, int(room.call("_bench_total_staged")) + int(room.call("_bench_universals_total")))
				var pieces_ghost: Control = room.call("_make_fragment_drag_ghost", assembly_data, assembly_count)
				if pieces_ghost == null:
					return null
				preview = room.call("_make_drag_preview_wrapper", pieces_ghost, pieces_ghost.size * 0.5)
			"pack":
				var pack_rarity: int = room.get("_bench_pack_rarity")
				if pack_rarity < 0:
					return null
				var pack_texture: Texture2D = CardDatabase.load_card_pack_texture(pack_rarity)
				if pack_texture != null:
					var pack_ghost := TextureRect.new()
					pack_ghost.texture = pack_texture
					pack_ghost.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
					pack_ghost.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
					pack_ghost.size = Vector2(217, 303)
					pack_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
					pack_ghost.modulate = Color(1, 1, 1, 0.6)
					preview = room.call("_make_drag_preview_wrapper", pack_ghost, pack_ghost.size * 0.5)
				else:
					preview = Control.new()
					preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_:
				return null
		set_drag_preview(preview)
		match source_kind:
			"single", "pair_0", "pair_1":
				return {"type": "bench_take_card", "slot": source_kind}
			"assembly":
				return {"type": "bench_take_frags"}
			"pack":
				return {"type": "bench_take_pack"}
		return null

class BenchModToken extends Button:
	var room: Node = null
	var token_kind := ""
	var token_caption := ""
	var token_accent := Color(0.88, 0.72, 0.38)
	var count_label: Label = null
	var is_fragment := false

	func _ready() -> void:
		focus_mode = Control.FOCUS_NONE
		text = ""
		for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
			add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
		var box := VBoxContainer.new()
		var fragment_icon: Control = null
		var icon_texture: Texture2D = _load_modifier_icon(token_kind)
		if Global.UNIVERSAL_FRAGMENT_KINDS.has(token_kind) and icon_texture == null:
			fragment_icon = UiStyle.make_fragment_shape_icon(token_accent, Vector2(140.0, 64.0))
		custom_minimum_size = Vector2(132, 132)
		if fragment_icon != null:
			fragment_icon.custom_minimum_size = Vector2(0, 64)
			fragment_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			fragment_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_child(fragment_icon)
		elif icon_texture != null:
			var icon_rect := TextureRect.new()
			icon_rect.texture = icon_texture
			icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			icon_rect.custom_minimum_size = Vector2(80, 80)
			icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			var item_aura: Control = UiStyle.wrap_item_icon_with_aura(icon_rect, Vector2(100, 100), Color(0.85, 0.80, 0.66))
			item_aura.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			item_aura.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			box.add_child(item_aura)
		box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.add_theme_constant_override("separation", 2)
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(box)
		var title_label := Label.new()
		title_label.text = token_caption
		title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title_label.add_theme_font_size_override("font_size", 12)
		title_label.add_theme_color_override("font_color", token_accent)
		title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(title_label)
		count_label = Label.new()
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count_label.add_theme_font_size_override("font_size", 11)
		count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.add_child(count_label)
		refresh_count()

	func _get_drag_data(_at_position: Vector2) -> Variant:
		if room == null:
			return null
		if Global.get_card_modifier_item_count(token_kind) <= 0:
			return null
		if not is_fragment and not Global.CARD_APPLY_MODIFIER_KINDS.has(token_kind) and token_kind != "xp":
			return null
		var preview := Control.new()
		preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview.z_index = 4096
		var ghost_icon := TextureRect.new()
		var ghost_texture: Texture2D = _load_modifier_icon(token_kind)
		if ghost_texture == null:
			var ghost_shape := UiStyle.make_fragment_shape_icon(token_accent, Vector2(120.0, 56.0))
			ghost_shape.position = Vector2(-60, -28)
			ghost_shape.mouse_filter = Control.MOUSE_FILTER_IGNORE
			preview.add_child(ghost_shape)
		else:
			ghost_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ghost_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ghost_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
			ghost_icon.texture = ghost_texture
			ghost_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			ghost_icon.custom_minimum_size = Vector2(128, 128)
			ghost_icon.size = Vector2(128, 128)
			ghost_icon.position = Vector2(-64, -64)
			preview.add_child(ghost_icon)
		set_drag_preview(preview)
		if is_fragment:
			return {"type": "bench_frag", "kind": token_kind}
		return {"type": "bench_mod", "kind": token_kind}

	func _gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.double_click:
			accept_event()
			if room == null:
				return
			if is_fragment:
				room.call("_bench_add_universal", token_kind)
			elif Global.CARD_APPLY_MODIFIER_KINDS.has(token_kind):
				room.call("_bench_arm_modifier", token_kind)

	func refresh_count() -> void:
		var staged_count := 0
		if is_fragment and room != null:
			staged_count = int(room.call("_bench_staged_universal_count", token_kind))
		var amount := maxi(0, Global.get_card_modifier_item_count(token_kind) - staged_count)
		if is_instance_valid(count_label):
			count_label.text = LocX.t("in_stock_d") % amount
		modulate = Color(1, 1, 1, 1.0 if amount > 0 else 0.45)
		visible = amount > 0 or staged_count > 0

		# v196: статический кэш текстур иконок модификаторов по виду: раньше на каждый токен
		# (их семь) и на каждый призрак переноса заново шли ResourceLoader.exists + load +
		# генерация мипмапов (CardDatabase.texture_with_mipmaps_always). Отсутствующая иконка
		# тоже запоминается (null), чтобы не спрашивать ресурсную систему повторно.
	static var _modifier_icon_cache: Dictionary = {}

	func _load_modifier_icon(kind: String) -> Texture2D:
		if _modifier_icon_cache.has(kind):
			return _modifier_icon_cache[kind]
		var icon_path := "res://assets/Pics/Modifiers/%s/icon.png" % kind
		var icon_texture: Texture2D = null
		if ResourceLoader.exists(icon_path, "Texture2D"):
			icon_texture = CardDatabase.texture_with_mipmaps_always(load(icon_path) as Texture2D)
		elif kind == "defense_back" or kind == "defense_front":
			var fallback_path := "res://assets/Pics/Modifiers/defense/icon.png"
			if ResourceLoader.exists(fallback_path, "Texture2D"):
				icon_texture = CardDatabase.texture_with_mipmaps_always(load(fallback_path) as Texture2D)
		_modifier_icon_cache[kind] = icon_texture
		return icon_texture

const _BENCH_BUY_TITLES: Dictionary = {
	"defense_front": "front_defense_boost",
	"defense_back": "back_defense_boost",
	"attack": "usilenie_ataki",
	"xp": "smotri_i_uchis",
	"frag_common": "universal_card_fragments_common",
	"frag_silver": "universal_card_fragments_silver",
	"frag_gold": "universal_card_fragments_gold",
}

func _card_data_by_key(key: String) -> CardData:
	if key.is_empty():
		return null
	if _tile_data_by_key.has(key):
		return _tile_data_by_key[key]
	var base_key := str(key).split("#C")[0]
	if _data_by_key.has(base_key):
		return _data_by_key[base_key]
	return _data_by_key.get(key)

func _card_level_by_key(key: String) -> int:
	var uid := _tile_copy_uid_for(str(key))
	if uid <= 0:
		return 1
	var card_data: CardData = _card_data_by_key(str(key))
	if card_data == null:
		return 1
	var copy_record: Dictionary = Global.get_card_copy_record(card_data, uid)
	if copy_record.is_empty():
		return 1
	return clampi(int(copy_record.get("level", 1)), 1, 3)

func _make_bench_ghost_card(card_data: CardData, display_size: Vector2 = BENCH_CARD_SIZE, level: int = 0, copy_uid: int = 0, cached: bool = false) -> Card:
	# v196: КЭШ призрака — static _bench_ghost_cache по ключу «progress_key|uid|level|size».
	# Призрак строится (полный Card.setup) ОДИН раз и переиспользуется: раньше на каждый
	# драг карты он строился заново и тащил за собой шейдеры, глянец и маску. Из кэша
	# берут только пути переноса (cached = true); анимации перелёта получают собственные
	# копии (они освобождаются после анимации). При смене копии/уровня/размера ключ другой.
	var cache_key := _bench_ghost_cache_key(card_data, copy_uid, level, display_size) if cached else ""
	if not cache_key.is_empty():
		var cached_ghost: Card = _bench_ghost_cache.get(cache_key)
		if cached_ghost != null:
			_bench_ghost_cache.erase(cache_key)
			_bench_ghost_order.erase(cache_key)
			if is_instance_valid(cached_ghost):
				cached_ghost.modulate = Color(1, 1, 1, 1)
				cached_ghost.set_display_size(display_size)
				return cached_ghost
	var ghost := Card.new()
	ghost.ghost_mode = true   # v196: облегчённый призрак — без глянца панелей, шейдеров звёзд и clip-маски арта
	ghost.hide_price_and_energy = true
	ghost.price_panel_background_enabled = false
	ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost.setup(card_data, false, false, false, clampi(level, 1, 3) if level > 0 else 0)
	ghost.set_process(false)
	ghost.set_physics_process(false)
	ghost.set_process_input(false)
	var ghost_art: TextureRect = ghost.art_texture_rect
	if is_instance_valid(ghost_art) and ghost_art.texture == null:
		var ghost_level := clampi(level, 1, 3) if level > 0 else clampi(Global.get_card_display_level(card_data), 1, 3)
		var ghost_texture: Texture2D = null
		var ghost_cover_path := CardDatabase.get_card_auto_cover_path(card_data, ghost_level)
		if not ghost_cover_path.is_empty():
			ghost_texture = CardDatabase.load_cover_texture(ghost_cover_path)
		if ghost_texture == null and not card_data.image_path.strip_edges().is_empty():
			ghost_texture = CardDatabase.load_cover_texture(card_data.image_path)
		if ghost_texture == null:
			ghost_texture = CardDatabase.get_card_back_texture()
		if ghost_texture != null:
			ghost_art.texture = ghost_texture
	_force_mouse_ignore_recursive(ghost)
	ghost.set_display_size(display_size)
	return ghost

# v196: ключ кэша призраков — «progress_key|uid|level|size».
func _bench_ghost_cache_key(card_data: CardData, copy_uid: int, level: int, display_size: Vector2) -> String:
	if card_data == null:
		return ""
	# level == 0 означает «текущий отображаемый уровень» — в ключ входит его фактическое значение,
	# чтобы после повышения уровня карты призрак построился заново, а не брался из кэша.
	var effective_level := level if level > 0 else clampi(Global.get_card_display_level(card_data), 1, 3)
	return "%s|%d|%d|%s" % [str(card_data.get_progress_key()), copy_uid, effective_level, "%.0fx%.0f" % [display_size.x, display_size.y]]

# v196: призрак после переноса возвращается в кэш (вызовется из обёртки DragVisual в конце
# драга: Godot удаляет превью переноса вместе с дочерними узлами, поэтому призрак заранее
# отсоединяется от обёртки и переезжает в держатель вне дерева). Предел — BENCH_GHOST_CACHE_LIMIT
# записей, самая старая запись освобождается.
static var _bench_ghost_cache: Dictionary = {}
static var _bench_ghost_order: Array[String] = []
static var _bench_ghost_holder: Node = null
const BENCH_GHOST_CACHE_LIMIT := 24

func _rehome_bench_ghost(ghost: Card, cache_key: String) -> void:
	_bench_ghost_cache_put(ghost, cache_key)

static func _bench_ghost_cache_put(ghost: Card, cache_key: String) -> void:
	if cache_key.is_empty() or ghost == null or not is_instance_valid(ghost):
		return
	if _bench_ghost_holder == null or not is_instance_valid(_bench_ghost_holder):
		_bench_ghost_holder = Node.new()
		_bench_ghost_cache.clear()
		_bench_ghost_order.clear()
	if ghost.get_parent() != null:
		ghost.get_parent().remove_child(ghost)
	ghost.modulate = Color(1, 1, 1, 1)
	ghost.visible = true
	_bench_ghost_holder.add_child(ghost)
	_bench_ghost_cache[cache_key] = ghost
	_bench_ghost_order.append(cache_key)
	while _bench_ghost_order.size() > BENCH_GHOST_CACHE_LIMIT:
		var oldest_key: String = _bench_ghost_order.pop_front()
		var oldest: Card = _bench_ghost_cache.get(oldest_key)
		_bench_ghost_cache.erase(oldest_key)
		if oldest != null and is_instance_valid(oldest):
			oldest.queue_free()

func _force_mouse_ignore_recursive(node: Node) -> void:
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_force_mouse_ignore_recursive(child)

func _make_bench_mod_token(kind: String, caption: String, accent: Color) -> BenchModToken:
	var token := BenchModToken.new()
	token.room = self
	token.token_kind = kind
	token.token_caption = caption
	token.token_accent = accent
	token.is_fragment = false
	token.set_meta("mod_kind", kind)
	_bench_tokens.append(token)
	return token

func _make_bench_frag_token(kind: String, caption: String, accent: Color) -> BenchModToken:
	var token := BenchModToken.new()
	token.room = self
	token.token_kind = kind
	token.token_caption = caption
	token.token_accent = accent
	token.is_fragment = true
	token.set_meta("mod_kind", kind)
	_bench_tokens.append(token)
	return token

func _make_fragment_pieces_stack(card_data: CardData, count: int, band_offset := 0) -> Control:
	var cards: Array = []
	for piece_index in range(clampi(count, 0, 5)):
		cards.append(card_data)
	return _make_fragment_pieces_stack_multi(cards, band_offset)

func _make_fragment_pieces_stack_multi(cards: Array, band_offset := 0) -> Control:
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var piece_size := Vector2(200, 280)
	var gap := 6.0
	var side_offset := 7.0
	var visible_bands := clampi(cards.size(), 0, 5)
	var stack_height := piece_size.y + gap * float(maxi(0, visible_bands - 1))
	holder.custom_minimum_size = Vector2(piece_size.x + side_offset * 2.0, stack_height)
	holder.size = holder.custom_minimum_size
	if visible_bands <= 0:
		return holder
	var design: Dictionary = UiStyle.get_card_design_variant(Global.get_card_design_variant())
	var frame_fill: Color = design.get("frame_fill", Color(0.94, 0.94, 0.95))
	var frame_border: Color = design.get("frame_border", Color(0.48, 0.49, 0.52))
	for band_index in range(visible_bands):
		var band_card: CardData = null
		if band_index < cards.size() and (cards[band_index] is CardData):
			band_card = cards[band_index] as CardData
		if band_card == null:
			for lookup_card in cards:
				if lookup_card is CardData:
					band_card = lookup_card as CardData
					break
		if band_card == null:
			break
		var band_slot := mini(band_index + maxi(0, band_offset), 4)
		var piece_offset := Vector2(
			side_offset if band_index % 2 == 0 else -side_offset,
			float(visible_bands - 1 - band_index) * gap
		)
		var cover_path := CardDatabase.get_card_auto_cover_path(band_card, 1, true)
		var cover: Texture2D = null
		if not cover_path.is_empty():
			cover = CardDatabase.load_cover_texture(cover_path)
		var fallback := UiStyle.rarity_color(band_card.rarity)
		var fill_art := FragmentsFXScript.ShardArt.new()
		fill_art.position = piece_offset
		fill_art.set_band(band_slot, piece_size, 26.0, frame_fill)
		fill_art.set_cover(null)
		fill_art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(fill_art)
		var art := FragmentsFXScript.ShardArt.new()
		art.position = piece_offset
		art.set_band(band_slot, piece_size, 26.0, fallback)
		art.set_cover(cover)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(art)
		var outline := FragmentsFXScript.ShardOutline.new()
		outline.position = piece_offset
		outline.outline_points = FragmentsFXScript.ShadeGeometry.band_polygon_points(piece_size, band_slot, 26.0)
		outline.outline_color = Color(frame_border.r, frame_border.g, frame_border.b, 0.9)
		outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(outline)
	return holder

func _make_fragment_drag_ghost(card_data: CardData, count: int, band_offset := 0) -> Control:
	var pieces := _make_fragment_pieces_stack(card_data, mini(maxi(1, count), 5), band_offset)
	var ghost_wrap := Control.new()
	ghost_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ghost_wrap.add_child(pieces)
	ghost_wrap.size = pieces.size
	return ghost_wrap

func _on_bench_zone_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.double_click:
		if _bench_pack_rarity >= 0:
			_bench_cancel_staged_pack()
		elif _bench_has_card():
			_bench_clear()

# --- Состояние панели действий ---
func _set_bench_drag_source_rect(kind: String, rect: Rect2) -> void:
	var source: Variant = _bench_drag_sources.get(kind)
	if source is Control and is_instance_valid(source):
		(source as Control).position = rect.position
		(source as Control).size = rect.size

func _set_bench_drag_source_active(kind: String, active: bool) -> void:
	var source: Variant = _bench_drag_sources.get(kind)
	if source is Control and is_instance_valid(source):
		(source as Control).visible = active

func _bench_has_card() -> bool:
	return _bench_single != null or _bench_pair.size() >= 2 or _bench_assembly != null

func _bench_overlay_busy() -> bool:
	return _pack_overlay_active

func _bench_stage_pack(rarity: int, amount: int) -> void:
	if _bench_overlay_busy():
		return
	if _bench_has_card():
		_bench_flash_status(LocX.t("first_remove_the_cards_from_the_panel_double_click"))
		return
	if Global.get_player_pack_count(rarity) <= 0:
		return
	_bench_pack_rarity = clampi(rarity, 0, 2)
	_bench_pack_amount = maxi(1, amount)
	AudioManager.play_sfx("card_select")
	_refresh_bench()

func _bench_cancel_staged_pack() -> void:
	_bench_pack_rarity = -1
	_bench_pack_amount = 1
	_refresh_bench()

func _bench_open_staged_pack() -> void:
	if _bench_pack_rarity < 0:
		return
	var rarity := _bench_pack_rarity
	var amount := _bench_pack_amount
	var from_global := get_viewport_rect().size * 0.5
	if is_instance_valid(_bench_pack_visual):
		from_global = _bench_pack_visual.get_global_rect().get_center()
	_bench_pack_rarity = -1
	_bench_pack_amount = 1
	_refresh_bench()
	_open_pack_direct(rarity, amount, from_global)

func _bench_in_assembly() -> bool:
	return _bench_assembly != null

func _bench_dismantle_fragment_pressed() -> void:
	if _bench_assembly == null:
		return
	if not Global.dismantle_fragment(_bench_assembly):
		_bench_flash_status(LocX.t("this_card_has_no_fragments"))
		return
	AudioManager.play_sfx("fragment")
	_refresh_bench()
	_refresh_resources()

func _bench_sell_fragment_pressed() -> void:
	if _bench_assembly == null:
		return
	var payout := Global.sell_card_fragment(_bench_assembly)
	if payout <= 0:
		_bench_flash_status(LocX.t("this_card_has_no_fragments"))
		return
	AudioManager.play_sfx("sell")
	var currency_kind := Global.get_card_sale_currency_kind(_bench_assembly)
	var origin := _bench_assembly_layer.get_global_rect() if is_instance_valid(_bench_assembly_layer) else _bench_lilac_card.get_global_rect()
	var flight := _begin_resource_coin_flight(currency_kind, payout)
	if flight.is_empty():
		_refresh_resources()
	else:
		_launch_coin_flight(currency_kind, payout, flight["target"], origin, flight["tick"])
	_refresh_bench()

func _bench_return_card_to_collection(slot: String) -> void:
	match slot:
		"pair_0", "pair_1":
			if _bench_pair.size() < 2:
				return
			var keep_index := 1 if slot == "pair_0" else 0
			var kept_card: CardData = _bench_pair[keep_index]
			var kept_level := _bench_pair_levels[keep_index] if keep_index < _bench_pair_levels.size() else 1
			var kept_uid := int(_bench_pair_uids[keep_index]) if keep_index < _bench_pair_uids.size() else 0
			_bench_pair.clear()
			_bench_pair_levels.clear()
			_bench_pair_uids.clear()
			_bench_single = kept_card
			_bench_single_level = kept_level
			_bench_single_uid = kept_uid
			_bench_single_mode = true
			_refresh_bench()
			_bench_flash_status(LocX.t("the_card_has_been_returned_to_the_collection"))
		_:
			if _bench_single == null:
				return
			_bench_clear()
			_bench_flash_status(LocX.t("the_card_has_been_returned_to_the_collection"))

func _bench_return_fragments_to_collection() -> void:
	if _bench_assembly == null:
		return
	_bench_clear()
	_bench_flash_status(LocX.t("assembly_cancelled_the_fragments_remain_in_the_collection"))

func _bench_return_pack_to_collection() -> void:
	if _bench_pack_rarity < 0:
		return
	_bench_cancel_staged_pack()
	_bench_flash_status(LocX.t("the_pack_has_been_returned_to_the_collection"))

func _bench_clear() -> void:
	_bench_single = null
	_bench_single_level = 1
	_bench_single_uid = 0
	_bench_pair.clear()
	_bench_pair_levels.clear()
	_bench_pair_uids.clear()
	_bench_single_mode = false
	_sacrifice_mode = false
	_bench_assembly = null
	_bench_assembly_level = 1
	_bench_assembly_staged = 0
	_bench_assembly_extra.clear()
	_bench_assembly_universal_kinds.clear()
	_bench_mod_kind = ""
	_refresh_bench()
	_sync_inventory()

func _bench_uid_from_tile_key(card_data: CardData, level: int, key: String, exclude: Array[int]) -> int:
	var tile_uid := _tile_copy_uid_for(str(key))
	if tile_uid > 0 and not exclude.has(tile_uid) and not _bench_uid_busy(card_data, tile_uid):
		var tile_record := Global.get_card_copy_record(card_data, tile_uid)
		if not tile_record.is_empty() and clampi(int(tile_record.get("level", 1)), 1, 3) == clampi(int(level), 1, 3):
			return tile_uid
	return _bench_pick_copy_uid(card_data, level, exclude)

func _bench_pick_copy_uid(card_data: CardData, level: int, exclude: Array[int]) -> int:
	var busy := {}
	busy[_bench_single_uid] = true
	for uid in _bench_pair_uids:
		busy[int(uid)] = true
	for extra_uid in exclude:
		busy[int(extra_uid)] = true
	var fallback_uid := 0
	for copy_record in Global.get_card_copy_records(card_data):
		if not (copy_record is Dictionary):
			continue
		var uid := int((copy_record as Dictionary).get("uid", 0))
		if clampi(int((copy_record as Dictionary).get("level", 1)), 1, 3) != clampi(int(level), 1, 3):
			continue
		if fallback_uid <= 0:
			fallback_uid = uid
		if not busy.has(uid):
			return uid
	return fallback_uid

func _bench_uid_busy(card_data: CardData, copy_uid: int) -> bool:
	if card_data == null or copy_uid <= 0:
		return false
	var base_key := card_data.get_progress_key()
	if _bench_single != null and _bench_single_uid > 0 and _bench_single.get_progress_key() == base_key and _bench_single_uid == copy_uid:
		return true
	for slot_index in 2:
		if slot_index >= _bench_pair.size() or slot_index >= _bench_pair_uids.size():
			continue
		var pair_card: CardData = _bench_pair[slot_index]
		if pair_card != null and int(_bench_pair_uids[slot_index]) == copy_uid and pair_card.get_progress_key() == base_key:
			return true
	return false

func _bench_drop_copy_uid(progress_key: String, copy_uid: int, from_rect: Rect2 = Rect2()) -> void:
	if copy_uid <= 0:
		return
	var card_data: CardData = _card_data_by_key(str(progress_key))
	if card_data == null:
		return
	if _bench_pack_rarity >= 0:
		_bench_flash_status(LocX.t("a_pack_is_on_the_panel_open_it_or_remove_it_first"))
		return
	if _bench_assembly != null:
		_bench_flash_status(LocX.t("a_fragment_assembly_is_in_progress_the_card_cannot_be_placed_cle"))
		return
	var copy_record := Global.get_card_copy_record(card_data, int(copy_uid))
	if copy_record.is_empty():
		return
	if _bench_uid_busy(card_data, int(copy_uid)):
		_bench_flash_status(LocX.t("this_copy_is_already_on_the_table"))
		return
	var level := clampi(int(copy_record.get("level", 1)), 1, 3)
	var same_entity: bool = _bench_single != null and _bench_single.get_progress_key() == card_data.get_progress_key()
	if _bench_pair.size() >= 2:
		if _bench_pair[0].get_progress_key() == card_data.get_progress_key():
			_bench_flash_status(LocX.t("na_stole_uzhe_dve_takie_karty_uluchshite_ih_ili_uberite"))
			return
		_bench_pair.clear()
		_bench_pair_levels.clear()
		_bench_pair_uids.clear()
		_bench_single = card_data
		_bench_single_level = level
		_bench_single_uid = int(copy_uid)
		_bench_single_mode = true
		_refresh_bench()
		_on_inventory_changed(card_data.get_progress_key())
		_bench_fly_card(card_data, from_rect, _bench_lilac_card, level)
		return
	if same_entity:
		var first_card := _bench_single
		var first_level := _bench_single_level
		var first_uid := _bench_single_uid
		_bench_single = null
		_bench_single_level = 1
		_bench_single_uid = 0
		_bench_single_mode = false
		_bench_pair.clear()
		_bench_pair_levels.clear()
		_bench_pair_uids.clear()
		_bench_pair.append(first_card)
		_bench_pair_levels.append(first_level)
		_bench_pair_uids.append(first_uid)
		_bench_pair.append(card_data)
		_bench_pair_levels.append(level)
		_bench_pair_uids.append(int(copy_uid))
		_refresh_bench()
		_on_inventory_changed(card_data.get_progress_key())
		_bench_fly_card(first_card, _bench_lilac_card.get_global_rect(), _bench_blue_cards[0], first_level)
		_bench_fly_card(card_data, from_rect, _bench_blue_cards[1], level)
		return
	_bench_single = card_data
	_bench_single_level = level
	_bench_single_uid = int(copy_uid)
	_bench_single_mode = true
	_refresh_bench()
	_on_inventory_changed(card_data.get_progress_key())
	_bench_fly_card(card_data, from_rect, _bench_lilac_card, level)

func _bench_hit_slot(local_point: Vector2) -> String:
	if local_point.x >= 1e8 or not is_instance_valid(_bench_zone):
		return ""
	var global_point := _bench_zone.global_position + local_point
	if _bench_single != null and is_instance_valid(_bench_lilac_card) and _bench_lilac_card.visible and _bench_lilac_card.get_global_rect().has_point(global_point):
		return "single"
	for slot_index in 2:
		var slot_card: Card = _bench_blue_cards[slot_index]
		if _bench_pair.size() == 2 and is_instance_valid(slot_card) and slot_card.visible and slot_card.get_global_rect().has_point(global_point):
			return "pair_%d" % slot_index
	return ""

func _bench_card_for_slot(slot: String) -> CardData:
	match slot:
		"single":
			return _bench_single
		"pair_0", "pair_1":
			var slot_index := 0 if slot == "pair_0" else 1
			return _bench_pair[slot_index] if slot_index < _bench_pair.size() else null
		_:
			return null

func _bench_uid_for_slot(slot: String) -> int:
	if slot == "single":
		return _bench_single_uid
	if slot == "pair_0" or slot == "pair_1":
		var slot_index := 0 if slot == "pair_0" else 1
		return int(_bench_pair_uids[slot_index]) if slot_index < _bench_pair_uids.size() else 0
	if _bench_single != null:
		return _bench_single_uid
	if _bench_pair.size() > 0 and _bench_pair_uids.size() > 0:
		return int(_bench_pair_uids[0])
	return 0

func _bench_visual_for_slot(slot: String) -> Card:
	match slot:
		"single":
			return _bench_lilac_card
		"pair_0", "pair_1":
			var slot_index := 0 if slot == "pair_0" else 1
			return _bench_blue_cards[slot_index] if slot_index < _bench_blue_cards.size() else null
		_:
			return null

# --- Зелёный предпросмотр модификатора при переносе ---
func _clear_drag_forecast() -> void:
	if not _forecast_tile_key.is_empty():
		var tile_card: Variant = _tile_cards.get(_forecast_tile_key)
		if tile_card is Card and is_instance_valid(tile_card):
			(tile_card as Card).clear_battle_forecast()
			(tile_card as Card)._refresh_progress_ui()
		_forecast_tile_key = ""
	if not _forecast_bench_slot.is_empty():
		var bench_card: Card = _bench_visual_for_slot(_forecast_bench_slot)
		if bench_card != null and is_instance_valid(bench_card):
			bench_card.clear_battle_forecast()
			bench_card._refresh_progress_ui()
		_forecast_bench_slot = ""

func _modifier_forecast_values(card_data: CardData, kind: String, copy_uid: int = 0) -> Dictionary:
	var values := {}
	if card_data == null:
		return values
	var mods := Global.get_card_battle_modifiers(card_data, copy_uid)
	match str(kind):
		"defense_front":
			values["front"] = int(card_data.def_front) + int(mods.get("defense_front", 0)) + 1
		"defense_back":
			values["back"] = int(card_data.def_back) + int(mods.get("defense_back", 0)) + 1
		"attack":
			values["attack"] = int(card_data.attack) + int(mods.get("attack", 0)) + 1
	return values

func _preview_modifier_on_tile(tile_key: String, kind: String) -> void:
	if _forecast_tile_key == str(tile_key) and not str(kind).is_empty():
		return
	_clear_drag_forecast()
	var card_data: CardData = _card_data_by_key(tile_key)
	var visual: Variant = _tile_cards.get(tile_key)
	if card_data == null or not (visual is Card) or not is_instance_valid(visual):
		return
	var tile_card := visual as Card
	if str(kind) == "xp":
		if _preview_xp_on_card_visual(tile_card, card_data, _tile_copy_uid_for(tile_key)):
			_forecast_tile_key = str(tile_key)
		return
	var values := _modifier_forecast_values(card_data, str(kind), _tile_copy_uid_for(tile_key))
	if values.is_empty():
		return
	tile_card.set_battle_forecast(values, [])
	_forecast_tile_key = str(tile_key)

func _preview_modifier_on_bench(at_position: Vector2, kind: String) -> void:
	var slot := _bench_hit_slot(at_position)
	if slot.is_empty():
		_clear_drag_forecast()
		return
	if _forecast_bench_slot == slot and not str(kind).is_empty():
		return
	_clear_drag_forecast()
	var target: CardData = _bench_card_for_slot(slot)
	var visual_card: Card = _bench_visual_for_slot(slot)
	if target == null or visual_card == null or not is_instance_valid(visual_card):
		return
	if str(kind) == "xp":
		if _preview_xp_on_card_visual(visual_card, target, _bench_uid_for_slot(slot)):
			_forecast_bench_slot = slot
		return
	var values := _modifier_forecast_values(target, str(kind), _bench_uid_for_slot(slot))
	if values.is_empty():
		return
	visual_card.set_battle_forecast(values, [])
	_forecast_bench_slot = slot

# v186: шкала опыта заполняется через Card.set_xp_fraction (тонкая полоска).
func _preview_xp_on_card_visual(visual_card: Card, card_data: CardData, copy_uid: int) -> bool:
	if visual_card == null or not is_instance_valid(visual_card) or card_data == null:
		return false
	if int(copy_uid) <= 0:
		return false
	var progress := Global.get_card_copy_progress(card_data, int(copy_uid))
	if progress.is_empty() or int(progress.get("level", 1)) >= 3:
		return false
	var current_xp := maxi(0, int(progress.get("xp", 0)))
	var threshold := maxi(1, int(progress.get("next_level_xp", 1)))
	var gain := maxi(10, roundi(float(threshold) * Global.CARD_XP_ITEM_SHARE))
	var expected := current_xp + gain
	if is_instance_valid(visual_card.xp_bar_fill):
		visual_card.xp_bar_fill.color = Color(0.30, 0.95, 0.35)
		_set_card_xp_fraction(visual_card, float(expected) / float(threshold))
	if is_instance_valid(visual_card.xp_bar):
		visual_card.xp_bar.tooltip_text = LocX.t("posle_smotri_i_uchis_d_d_opyta_d") % [expected, threshold, gain]
		return true
	return false

# Единая точка записи заполнения шкалы: новый Card — через set_xp_fraction,
# старый — прямым размером по фактической ширине полоски.
func _set_card_xp_fraction(card: Card, fraction: float) -> void:
	if card == null or not is_instance_valid(card):
		return
	if card.has_method("set_xp_fraction"):
		card.call("set_xp_fraction", fraction)
		return
	if is_instance_valid(card.xp_bar) and is_instance_valid(card.xp_bar_fill):
		var inner_width := maxf(0.0, card.xp_bar.size.x - 2.0)
		var inner_height := maxf(1.0, card.xp_bar.size.y - 2.0)
		card.xp_bar_fill.size = Vector2(inner_width * clampf(fraction, 0.0, 1.0), inner_height)

func _apply_bench_tile_visibility() -> void:
	for tiles in [_tile_panels, _frag_tile_panels]:
		if not (tiles is Dictionary):
			continue
		for key in (tiles as Dictionary).keys():
			var tile_variant: Variant = (tiles as Dictionary)[key]
			if not (tile_variant is Control and is_instance_valid(tile_variant)):
				continue
			var tile := tile_variant as Control
			var tile_data: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
			var matches: bool = _search_query.is_empty() or _tile_matches_search(tile, tile_data)
			var tile_copy_uid := _tile_copy_uid_for(str(key))
			var dimmed: bool = tile_data != null and tile_copy_uid > 0 and _bench_uid_busy(tile_data, tile_copy_uid)
			if tile.visible != matches:
				tile.visible = matches
			var want := Color(1.0, 1.0, 1.0, 0.45) if dimmed else Color.WHITE
			if tile.modulate != want:
				tile.modulate = want

func _on_bench_source_hover(kind: String, hovered: bool) -> void:
	if not _sacrifice_mode:
		return
	if kind != "pair_0" and kind != "pair_1":
		return
	_sacrifice_preview(0 if kind == "pair_0" else 1, hovered)

func _on_bench_source_input(event: InputEvent, kind: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _sacrifice_mode and (kind == "pair_0" or kind == "pair_1"):
			_sacrifice_confirm(0 if kind == "pair_0" else 1)

func _bench_sacrifice_pressed() -> void:
	if _bench_pair.size() < 2:
		return
	_sacrifice_mode = true
	_refresh_bench()
	_bench_flash_status(LocX.t("vyberite_kartu_kotoruyu_hotite_ostavit_vtoraya_unichtozhitsya_i"))

func _sacrifice_preview(slot_index: int, hovered: bool) -> void:
	if _bench_pair.size() < 2 or _bench_pair_uids.size() < 2:
		return
	var lost_index := 1 - slot_index
	var kept_card: Card = _bench_blue_cards[slot_index]
	var lost_card: Card = _bench_blue_cards[lost_index]
	if not is_instance_valid(kept_card) or not is_instance_valid(lost_card):
		return
	if hovered:
		var preview := Global.preview_sacrifice_experience(_bench_pair[slot_index], int(_bench_pair_uids[slot_index]), int(_bench_pair_uids[lost_index]))
		lost_card.modulate = Color(0.32, 0.32, 0.36)
		kept_card.modulate = Color(1.12, 1.12, 1.02)
		if bool(preview.get("ok", false)) and is_instance_valid(kept_card.xp_bar_fill):
			kept_card.xp_bar_fill.color = Color(0.30, 0.95, 0.35)
			_set_card_xp_fraction(kept_card, float(preview.get("progress", 0.0)))
			var base_xp := maxi(0, int(Global.get_card_copy_record(_bench_pair[slot_index], int(_bench_pair_uids[slot_index])).get("xp", 0)))
			var bonus := maxi(0, int(preview.get("xp", 0)) - base_xp)
			kept_card.xp_bar.tooltip_text = LocX.t("posle_zhertvy_d_d_opyta_d_ot_unichtozhaemoy") % [int(preview.get("xp", 0)), int(preview.get("next_level_xp", 1)), bonus]
	else:
		_sacrifice_reset_visuals()

func _sacrifice_reset_visuals() -> void:
	for slot_index in 2:
		var slot_card: Card = _bench_blue_cards[slot_index]
		if is_instance_valid(slot_card):
			slot_card.modulate = Color.WHITE
			slot_card._refresh_progress_ui()

func _sacrifice_confirm(slot_index: int) -> void:
	if _bench_pair.size() < 2 or _bench_pair_uids.size() < 2:
		return
	var lost_index := 1 - slot_index
	var kept_data: CardData = _bench_pair[slot_index]
	var kept_uid := int(_bench_pair_uids[slot_index])
	var lost_uid := int(_bench_pair_uids[lost_index])
	var result := Global.sacrifice_card_copy_for_experience(kept_data, kept_uid, lost_uid)
	if not bool(result.get("ok", false)):
		_bench_flash_status(LocX.t("zhertva_ne_udalas_s") % str(result.get("reason", "")))
		_sacrifice_cancel()
		return
	_sacrifice_mode = false
	var kept_level := _bench_pair_levels[slot_index] if slot_index < _bench_pair_levels.size() else 1
	_bench_pair.clear()
	_bench_pair_levels.clear()
	_bench_pair_uids.clear()
	_bench_single = kept_data
	_bench_single_level = clampi(int(kept_level), 1, 3)
	_bench_single_uid = kept_uid
	_bench_single_mode = true
	_refresh_bench()
	_bench_flash_status(LocX.t("karta_unichtozhena_d_opyta_ostavsheysya_kopii") % int(result.get("gained", 0)))

func _sacrifice_cancel() -> void:
	_sacrifice_mode = false
	_sacrifice_reset_visuals()
	_refresh_bench()

func _bench_flash_status(message: String) -> void:
	if not is_instance_valid(_bench_status_label):
		return
	_bench_status_label.text = message
	_bench_status_label.visible = true
	_bench_status_label.modulate.a = 1.0
	if is_instance_valid(_bench_flash_tween):
		_bench_flash_tween.kill()
	_bench_flash_tween = create_tween()
	_bench_flash_tween.tween_interval(2.4)
	_bench_flash_tween.tween_property(_bench_status_label, "modulate:a", 0.0, 0.4)
	_bench_flash_tween.tween_callback(func() -> void: _bench_status_label.visible = false)

func _apply_modifier_to_collection_card(kind: String, key: String) -> void:
	var card_data: CardData = _card_data_by_key(key)
	if card_data == null:
		return
	if str(kind) == "xp":
		if Global.get_card_modifier_item_count("xp") <= 0:
			_bench_flash_status(LocX.t("takih_znachkov_net_v_zapase_kupite_v_magazine"))
			return
		var xp_copy_uid := _tile_copy_uid_for(key)
		var xp_drop := Global.grant_xp_item_to_copy(card_data, xp_copy_uid)
		if bool(xp_drop.get("ok", false)):
			_bench_flash_status(LocX.t("smotri_i_uchis_d_opyta_kopii") % int(xp_drop.get("gained", 0)))
			var tile_visual_xp: Variant = _tile_cards.get(key)
			if tile_visual_xp is Card and is_instance_valid(tile_visual_xp):
				_bench_pop_slot(tile_visual_xp as Card)
		else:
			_bench_flash_status(LocX.t("predmet_ne_udalos_primenit_etoy_kopii"))
		return
	if not Global.CARD_APPLY_MODIFIER_KINDS.has(str(kind)):
		_bench_flash_status(LocX.t("etot_znachok_nelzya_polozhit_na_kartu_v_kollektsii"))
		return
	if Global.get_card_copy_count_at(card_data, _card_level_by_key(key)) <= 0:
		_bench_flash_status(LocX.t("modifiers_go_onto_a_card_not_onto_a_fragment_assembly"))
		return
	if Global.get_card_modifier_item_count(kind) <= 0:
		_bench_flash_status(LocX.t("takih_znachkov_net_v_zapase_kupite_v_magazine"))
		return
	if str(kind) == "defense_back" and int(card_data.def_back) <= 0:
		_bench_flash_status(LocX.t("u_karty_net_zadney_zaschity_etot_modifikator_ey_ne_podhodit"))
		return
	if str(kind) == "defense_front" and int(card_data.def_front) <= 0:
		_bench_flash_status(LocX.t("u_karty_net_peredney_zaschity_etot_modifikator_ey_ne_podhodit"))
		return
	if str(kind) == "attack" and int(card_data.attack) <= 0:
		_bench_flash_status(LocX.t("u_karty_net_ataki_etot_modifikator_ey_ne_podhodit"))
		return
	if Global.add_card_battle_modifier(card_data, kind, _tile_copy_uid_for(key)):
		Global.play_card_modifier_apply_sound(kind, "defense")
		_bench_flash_status(LocX.t("modifier_applied_to_the_card_in_the_collection"))
		_refresh_bench()
		var tile_visual: Variant = _tile_cards.get(key)
		if tile_visual is Card and is_instance_valid(tile_visual):
			(tile_visual as Card).set_collection_battle_mods(Global.get_card_battle_modifiers(card_data, _tile_copy_uid_for(key)))
			_bench_pop_slot(tile_visual as Card)

func _on_search_text_changed(new_text: String) -> void:
	_search_query = new_text.strip_edges().to_lower()
	_apply_search_filter()

func _on_search_reset_pressed() -> void:
	if is_instance_valid(_search_field):
		_search_field.text = ""
	_search_query = ""
	_apply_search_filter()

func _apply_search_filter() -> void:
	var searching := not _search_query.is_empty()
	var matched_cards := _filter_tile_group(_tile_panels)
	if is_instance_valid(_search_empty_label):
		_search_empty_label.visible = searching and matched_cards == 0 and _tile_panels.size() > 0
		if _search_empty_label.visible:
			_search_empty_label.text = LocX.t("nothing_found_for_s") % _search_query
	var matched_fragments := _filter_tile_group(_frag_tile_panels)
	if is_instance_valid(_frag_empty_label):
		if searching:
			_frag_empty_label.text = LocX.t("nothing_found_for_s") % _search_query
			_frag_empty_label.visible = matched_fragments == 0 and _frag_tile_panels.size() > 0
		else:
			_frag_empty_label.text = LocX.t("no_fragments_yet")
			_frag_empty_label.visible = _frag_tile_panels.is_empty()

func _tile_matches_search(tile: Control, card_data: CardData) -> bool:
	if card_data == null:
		return false
	var lowered := str(tile.get_meta("title_lower", "")) if tile != null else ""
	if not lowered.is_empty():
		return lowered.contains(_search_query)
	return LocX.t(card_data.title).to_lower().contains(_search_query)

func _filter_tile_group(tiles: Dictionary) -> int:
	var matched := 0
	for key in tiles.keys():
		var tile: Variant = tiles.get(key)
		if not (tile is Control and is_instance_valid(tile)):
			continue
		var card_data: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
		var matches: bool = _search_query.is_empty() or _tile_matches_search(tile as Control, card_data)
		if (tile as Control).visible != matches:
			(tile as Control).visible = matches
		if matches:
			matched += 1
	return matched

func _tile_global_rect(tile_key: String) -> Rect2:
	for tiles in [_tile_panels, _frag_tile_panels]:
		var tile: Variant = tiles.get(str(tile_key))
		if tile is Control and is_instance_valid(tile):
			return (tile as Control).get_global_rect()
	return Rect2(get_global_rect().size * 0.5, Vector2.ZERO)

func _bench_send_from_tile(tile_key: String, force_assembly := false, take_all := false) -> void:
	var card_data: CardData = _card_data_by_key(tile_key)
	if card_data == null:
		return
	var level := _card_level_by_key(tile_key)
	if Global.get_card_copy_count_at(card_data, level) <= 0:
		if Global.get_card_fragment_count(card_data) > 0:
			_bench_drop_fragments(tile_key, 0 if take_all else 1)
			return
		_bench_flash_status(LocX.t("the_card_is_not_owned_and_there_are_no_fragments_nothing_to_asse"))
		return
	if force_assembly and Global.get_card_fragment_count(card_data) > 0:
		_bench_drop_fragments(tile_key, 0 if take_all else 1)
		return
	_bench_drop_card(tile_key, _tile_global_rect(tile_key))

func _bench_drop_card(key: String, from_rect: Rect2 = Rect2()) -> void:
	var card_data: CardData = _card_data_by_key(key)
	if card_data == null:
		return
	var level := _card_level_by_key(key)
	if _bench_pack_rarity >= 0:
		_bench_flash_status(LocX.t("a_pack_is_on_the_panel_open_it_or_remove_it_first"))
		return
	if Global.get_card_copy_count_at(card_data, level) <= 0:
		if Global.get_card_fragment_count(card_data) > 0:
			_bench_drop_fragments(key, 0)
		else:
			_bench_flash_status(LocX.t("the_card_is_not_owned_and_there_are_no_fragments_nothing_to_asse"))
		return
	if _bench_assembly != null:
		_bench_flash_status(LocX.t("a_fragment_assembly_is_in_progress_the_card_cannot_be_placed_cle"))
		return
	var same_entity: bool = _bench_single != null and _bench_single.get_progress_key() == card_data.get_progress_key()
	if _bench_pair.size() >= 2:
		if _bench_pair[0].get_progress_key() == card_data.get_progress_key():
			_bench_flash_status(LocX.t("na_stole_uzhe_dve_takie_karty_uluchshite_ih_ili_uberite"))
		else:
			for replaced_pair_card in _bench_pair:
				if replaced_pair_card != null:
					_on_inventory_changed(replaced_pair_card.get_progress_key())
			_bench_pair.clear()
			_bench_pair_levels.clear()
			_bench_pair_uids.clear()
			_bench_single = card_data
			_bench_single_level = level
			_bench_single_uid = _bench_uid_from_tile_key(card_data, level, key, [])
			_bench_single_mode = true
			_refresh_bench()
			_on_inventory_changed(card_data.get_progress_key())
			_bench_fly_card(card_data, from_rect, _bench_lilac_card, level)
		return
	if same_entity:
		var first_card := _bench_single
		var first_level := _bench_single_level
		var first_uid := _bench_single_uid
		_bench_single = null
		_bench_single_level = 1
		_bench_single_uid = 0
		_bench_single_mode = false
		_bench_pair.clear()
		_bench_pair_levels.clear()
		_bench_pair_uids.clear()
		_bench_pair.append(first_card)
		_bench_pair_levels.append(first_level)
		_bench_pair_uids.append(first_uid)
		_bench_pair.append(card_data)
		_bench_pair_levels.append(level)
		_bench_pair_uids.append(_bench_uid_from_tile_key(card_data, level, key, [first_uid]))
		_refresh_bench()
		_on_inventory_changed(card_data.get_progress_key())
		_bench_fly_card(first_card, _bench_lilac_card.get_global_rect(), _bench_blue_cards[0], first_level)
		_bench_fly_card(card_data, from_rect, _bench_blue_cards[1], level)
		return
	if _bench_single != null and _bench_single.get_progress_key() != card_data.get_progress_key():
		_on_inventory_changed(_bench_single.get_progress_key())
	_bench_single = card_data
	_bench_single_level = level
	_bench_single_uid = _bench_uid_from_tile_key(card_data, level, key, [])
	_bench_single_mode = true
	_refresh_bench()
	_on_inventory_changed(card_data.get_progress_key())
	_bench_fly_card(card_data, from_rect, _bench_lilac_card, level)

# --- Стопки осколков на столе ---
func _bench_assembly_piles() -> Array[Dictionary]:
	var piles: Array[Dictionary] = []
	if _bench_assembly != null and _bench_assembly_staged > 0:
		piles.append({"card": _bench_assembly, "count": _bench_assembly_staged})
	for extra_pile in _bench_assembly_extra:
		var pile_card: CardData = (extra_pile as Dictionary).get("card", null)
		var pile_count := maxi(0, int((extra_pile as Dictionary).get("count", 0)))
		if pile_card != null and pile_count > 0:
			piles.append({"card": pile_card, "count": pile_count})
	return piles

func _bench_total_staged() -> int:
	var total := _bench_assembly_staged
	for extra_pile in _bench_assembly_extra:
		total += maxi(0, int((extra_pile as Dictionary).get("count", 0)))
	return total

func _bench_universals_total() -> int:
	var total := 0
	for universal_kind in _bench_assembly_universal_kinds.keys():
		total += maxi(0, int(_bench_assembly_universal_kinds[universal_kind]))
	return total

func _bench_staged_universal_count(kind: String) -> int:
	return maxi(0, int(_bench_assembly_universal_kinds.get(str(kind), 0)))

func _bench_staged_count_for(card_data: CardData) -> int:
	if card_data == null:
		return 0
	if _bench_assembly != null and card_data.get_progress_key() == _bench_assembly.get_progress_key():
		return _bench_assembly_staged
	for extra_pile in _bench_assembly_extra:
		var pile_card: CardData = (extra_pile as Dictionary).get("card", null)
		if pile_card != null and pile_card.get_progress_key() == card_data.get_progress_key():
			return maxi(0, int((extra_pile as Dictionary).get("count", 0)))
	return 0

func _bench_drop_fragments(key: String, count: int = 0) -> void:
	var card_data: CardData = _card_data_by_key(key)
	if card_data == null:
		return
	if _bench_pack_rarity >= 0:
		_bench_flash_status(LocX.t("a_pack_is_on_the_panel_open_it_or_remove_it_first"))
		return
	var desk_ordinal := _bench_total_staged() + _bench_universals_total()
	var staged_here := _bench_staged_count_for(card_data)
	var available := Global.get_card_fragment_count(card_data) - staged_here
	var want := count if count > 0 else available
	want = mini(maxi(0, want), maxi(0, available))
	var room_left := 5 - _bench_total_staged() - _bench_universals_total()
	if room_left <= 0:
		_bench_flash_status(LocX.t("there_are_enough_fragments_already_press_assemble"))
		return
	want = mini(want, room_left)
	if want <= 0:
		_bench_flash_status(LocX.t("this_card_has_no_fragments"))
		return
	var from_rect := _tile_global_rect(key)
	var switched := false
	if _bench_assembly == null:
		_bench_assembly = card_data
		_bench_assembly_staged = want
	elif card_data.get_progress_key() == _bench_assembly.get_progress_key():
		_bench_assembly_staged += want
	else:
		if not _bench_assembly_universal_kinds.is_empty():
			_bench_assembly_universal_kinds.clear()
			_bench_flash_status(LocX.t("universals_not_in_mixed_assembly"))
		var merged := false
		for extra_pile in _bench_assembly_extra:
			var pile_card: CardData = (extra_pile as Dictionary).get("card", null)
			if pile_card != null and pile_card.get_progress_key() == card_data.get_progress_key():
				extra_pile["count"] = int(extra_pile.get("count", 0)) + want
				merged = true
				break
		if not merged:
			_bench_assembly_extra.append({"card": card_data, "count": want})
		switched = true
	_refresh_bench()
	_bench_fly_fragments(card_data, from_rect, want, desk_ordinal)
	if switched:
		_bench_flash_status(LocX.t("assembly_switched_to_another_card"))

func _bench_fly_fragments(card_data: CardData, from_rect: Rect2 = Rect2(), count: int = 0, band_offset: int = 0) -> void:
	if not is_instance_valid(_fx_layer) or card_data == null:
		return
	var fragments := count if count > 0 else mini(5, Global.get_card_fragment_count(card_data))
	if fragments <= 0:
		return
	var stack: Control = _make_fragment_drag_ghost(card_data, fragments, band_offset)
	if stack == null:
		return
	var target_center := _bench_assembly_pieces_holder.get_global_rect().get_center() if is_instance_valid(_bench_assembly_pieces_holder) else _bench_lilac_card.get_global_rect().get_center()
	if is_instance_valid(_bench_assembly_layer):
		_bench_assembly_layer.visible = false
	_fx_layer.add_child(stack)
	var fx_to_local := _fx_layer.get_global_transform().affine_inverse()
	var start_point := from_rect.get_center() if from_rect.size != Vector2.ZERO else target_center
	var local_start: Vector2 = fx_to_local * start_point - stack.size * 0.5
	var local_end: Vector2 = fx_to_local * target_center - stack.size * 0.5
	stack.position = local_start
	stack.modulate.a = 0.0
	stack.pivot_offset = stack.size * 0.5
	stack.scale = Vector2(0.8, 0.8)
	var flight := stack.create_tween()
	flight.set_parallel(true)
	flight.tween_property(stack, "modulate:a", 0.95, 0.14)
	flight.tween_property(stack, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	flight.tween_property(stack, "position", local_end, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	flight.chain().tween_callback(func() -> void:
		stack.queue_free()
		if _bench_assembly != null and is_instance_valid(_bench_assembly_layer):
			_bench_assembly_layer.visible = true
			if is_instance_valid(_bench_assembly_pieces_holder):
				_bench_assembly_pieces_holder.pivot_offset = _bench_assembly_pieces_holder.size * 0.5
				_bench_assembly_pieces_holder.scale = Vector2(0.92, 0.92)
				var pop := create_tween()
				pop.tween_property(_bench_assembly_pieces_holder, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	)

# --- Анимации переноса ---
func _bench_fly_card(card_data: CardData, from_rect: Rect2, to_slot: Control, level: int = 0) -> void:
	if not is_instance_valid(_fx_layer) or card_data == null or not is_instance_valid(to_slot):
		return
	var to_rect: Rect2 = to_slot.get_global_rect()
	var ghost := _make_bench_ghost_card(card_data, BENCH_CARD_SIZE, level)
	if ghost == null:
		return
	to_slot.set_meta("bench_flight_pending", true)
	to_slot.visible = false
	_fx_layer.add_child(ghost)
	var fx_to_local := _fx_layer.get_global_transform().affine_inverse()
	var start_point := from_rect.get_center() if from_rect.size != Vector2.ZERO else to_rect.get_center()
	var end_point := to_rect.get_center()
	var local_start: Vector2 = fx_to_local * start_point - ghost.size * 0.5
	var local_end: Vector2 = fx_to_local * end_point - ghost.size * 0.5
	ghost.position = local_start
	ghost.modulate.a = 0.0
	ghost.pivot_offset = ghost.size * 0.5
	ghost.scale = Vector2(0.8, 0.8)
	var flight := ghost.create_tween()
	flight.set_parallel(true)
	flight.tween_property(ghost, "modulate:a", 0.95, 0.14)
	flight.tween_property(ghost, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	flight.tween_property(ghost, "position", local_end, 0.34).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	flight.chain().tween_callback(func() -> void:
		if is_instance_valid(to_slot) and to_slot.has_meta("bench_flight_pending"):
			to_slot.remove_meta("bench_flight_pending")
			to_slot.visible = true
			_bench_pop_slot(to_slot)
	)
	flight.chain().tween_property(ghost, "modulate:a", 0.0, 0.14)
	flight.chain().tween_callback(ghost.queue_free)

func _bench_pop_slot(slot_card: Card) -> void:
	if not is_instance_valid(slot_card):
		return
	slot_card.pivot_offset = slot_card.size * 0.5
	slot_card.scale = Vector2(0.9, 0.9)
	var pop := slot_card.create_tween()
	pop.tween_property(slot_card, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _bench_arm_modifier(kind: String) -> void:
	if _bench_assembly != null:
		_bench_flash_status(LocX.t("modifiers_go_onto_a_card_not_onto_a_fragment_assembly"))
		return
	if _bench_pack_rarity >= 0:
		_bench_flash_status(LocX.t("a_pack_is_on_the_panel_open_it_or_remove_it_first"))
		return
	if not _bench_has_card():
		_bench_flash_status(LocX.t("first_place_a_card_on_the_action_panel"))
		return
	if Global.get_card_modifier_item_count(kind) <= 0:
		_bench_flash_status(LocX.t("no_such_icons_in_stock_buy_them_in_the_shop_or_here"))
		return
	_bench_mod_kind = kind
	AudioManager.play_sfx("card_select")
	_refresh_bench()

func _bench_add_universal(kind: String) -> void:
	if _bench_assembly == null:
		_bench_flash_status(LocX.t("a_universal_fragment_goes_onto_the_lilac_assembly_square_drag_th"))
		return
	if not _bench_assembly_extra.is_empty():
		_bench_flash_status(LocX.t("universals_not_in_mixed_assembly"))
		return
	var safe_kind := str(kind)
	if not Global.can_use_universal_fragment(safe_kind, _bench_assembly):
		_bench_flash_status(LocX.t("this_universal_fragment_does_not_fit_the_card_s_rarity"))
		return
	if Global.get_card_modifier_item_count(safe_kind) <= 0:
		return
	if _bench_total_staged() + _bench_universals_total() >= 5:
		_bench_flash_status(LocX.t("there_are_enough_fragments_already_press_assemble"))
		return
	_bench_assembly_universal_kinds[safe_kind] = maxi(0, int(_bench_assembly_universal_kinds.get(safe_kind, 0))) + 1
	AudioManager.play_sfx("fragment")
	_refresh_bench()

func _bench_target_card() -> CardData:
	if _bench_single != null:
		return _bench_single
	if _bench_pair.size() > 0:
		return _bench_pair[0]
	return null

func _bench_apply_modifier_direct(kind: String, at_position: Vector2 = Vector2(1e9, 1e9)) -> void:
	var slot := _bench_hit_slot(at_position)
	var target := _bench_card_for_slot(slot)
	var target_uid := _bench_uid_for_slot(slot)
	if target == null:
		target = _bench_target_card()
		target_uid = _bench_uid_for_slot("")
	if target == null:
		_bench_arm_modifier(kind)
		return
	if Global.get_card_modifier_item_count(str(kind)) <= 0:
		_bench_flash_status(LocX.t("takih_znachkov_net_v_zapase_kupite_v_magazine"))
		return
	if str(kind) == "xp":
		var xp_result := Global.grant_xp_item_to_copy(target, target_uid)
		if bool(xp_result.get("ok", false)):
			_bench_flash_status(LocX.t("smotri_i_uchis_d_opyta_etoy_kopii") % int(xp_result.get("gained", 0)))
			_bench_pop_bench_visuals()
		else:
			match str(xp_result.get("reason", "")):
				"no_item":
					_bench_flash_status(LocX.t("takih_znachkov_net_v_zapase_kupite_v_magazine"))
				"hp_card":
					_bench_flash_status(LocX.t("kartam_s_zaschitoy_hp_opyt_ne_nachislyaetsya"))
				"max_level":
					_bench_flash_status(LocX.t("eta_kopiya_uzhe_maksimalnogo_urovnya"))
				_:
					_bench_flash_status(LocX.t("predmet_ne_udalos_primenit"))
		return
	if not Global.CARD_APPLY_MODIFIER_KINDS.has(str(kind)):
		_bench_flash_status(LocX.t("etot_znachok_nelzya_polozhit_na_kartu"))
		return
	if Global.add_card_battle_modifier(target, str(kind), int(target_uid)):
		Global.play_card_modifier_apply_sound(str(kind), "defense")
		_bench_flash_status(LocX.t("modifikator_nalozhen_na_kartu_na_stole"))
		_refresh_bench()
		_bench_pop_bench_visuals()
	else:
		if str(kind) == "defense_back" and int(target.def_back) <= 0:
			_bench_flash_status(LocX.t("u_karty_net_zadney_zaschity_etot_modifikator_ey_ne_podhodit"))
		elif str(kind) == "defense_front" and int(target.def_front) <= 0:
			_bench_flash_status(LocX.t("u_karty_net_peredney_zaschity_etot_modifikator_ey_ne_podhodit"))
		elif str(kind) == "attack" and int(target.attack) <= 0:
			_bench_flash_status(LocX.t("u_karty_net_ataki_etot_modifikator_ey_ne_podhodit"))
		else:
			_bench_flash_status(LocX.t("u_karty_uzhe_maksimum_takih_modifikatorov_d") % Global.CARD_MODIFIER_LIMIT)

func _bench_add_universal_to_card(kind: String, at_position: Vector2 = Vector2(1e9, 1e9)) -> void:
	var target := _bench_card_for_slot(_bench_hit_slot(at_position))
	if target == null:
		target = _bench_target_card()
	if target == null:
		return
	if not Global.can_use_universal_fragment(str(kind), target):
		_bench_flash_status(LocX.t("eta_karta_slishkom_redkaya_dlya_takogo_fragmenta"))
		return
	if Global.get_card_modifier_item_count(str(kind)) <= 0:
		_bench_flash_status(LocX.t("takih_fragmentov_net_v_zapase_kupite_v_magazine"))
		return
	if Global.consume_universal_fragment(str(kind)):
		Global.add_card_fragments(target, 1)
		AudioManager.play_sfx("click")
		_bench_flash_status(LocX.t("universalnyy_fragment_dobavlen_karte_d_5") % Global.get_card_fragment_count(target))
		_bench_pop_bench_visuals()
		_refresh_bench()

func _apply_universal_fragment_to_collection(kind: String, key: String) -> void:
	var card_data: CardData = _card_data_by_key(key)
	if card_data == null:
		return
	if not Global.can_use_universal_fragment(str(kind), card_data):
		_bench_flash_status(LocX.t("eta_karta_slishkom_redkaya_dlya_takogo_fragmenta"))
		return
	if Global.get_card_modifier_item_count(str(kind)) <= 0:
		_bench_flash_status(LocX.t("takih_fragmentov_net_v_zapase_kupite_v_magazine"))
		return
	if Global.consume_universal_fragment(str(kind)):
		Global.add_card_fragments(card_data, 1)
		AudioManager.play_sfx("click")
		_bench_flash_status(LocX.t("universalnyy_fragment_dobavlen_karte_d_5") % Global.get_card_fragment_count(card_data))
		_refresh_bench()
		var tile_visual: Variant = _tile_cards.get(key)
		if tile_visual is Card and is_instance_valid(tile_visual):
			_bench_pop_slot(tile_visual as Card)

func _bench_pop_bench_visuals() -> void:
	for slot in [_bench_lilac_card, _bench_blue_cards[0], _bench_blue_cards[1]]:
		if slot != null and is_instance_valid(slot):
			_bench_pop_slot(slot)

func _bench_dismantle_pressed() -> void:
	var target := _bench_single
	if target == null:
		return
	if not Global.dismantle_card(target, _bench_single_level):
		return
	var matter_gain := roundi(float(Global.get_card_material_cost(target)) * 0.5)
	var origin := _bench_lilac_card.get_global_rect()
	_bench_clear()
	AudioManager.play_sfx("dismantle")
	var flight := _begin_resource_coin_flight("matter", matter_gain)
	if flight.is_empty():
		_refresh_resources()
	else:
		_launch_coin_flight("matter", matter_gain, flight["target"], origin, flight["tick"])

func _bench_sell_pressed() -> void:
	var target := _bench_single
	if target == null:
		return
	var payout := Global.sell_card_for_currency(target, _bench_single_level)
	if payout <= 0:
		return
	var currency_kind := Global.get_card_sale_currency_kind(target)
	var origin := _bench_lilac_card.get_global_rect()
	_bench_clear()
	AudioManager.play_sfx("sell")
	var flight := _begin_resource_coin_flight(currency_kind, payout)
	if flight.is_empty():
		_refresh_resources()
	else:
		_launch_coin_flight(currency_kind, payout, flight["target"], origin, flight["tick"])

func _bench_shred_pressed() -> void:
	var target := _bench_single
	if target == null:
		return
	var target_level := _bench_single_level
	if Global.get_card_copy_count_at(target, target_level) <= 0:
		return
	if not Global.remove_card_copy(target, target_level):
		return
	var fragments := Global.take_shred_result(target)
	var bench_warmup: Array = [target]
	for bench_fragment in fragments:
		bench_warmup.append(bench_fragment)
	FragmentsFXScript.start_cover_warmup(bench_warmup)
	get_tree().create_timer(0.2).timeout.connect(func() -> void:
		if not is_inside_tree():
			return
		var refreshed_queue: Array = Global.get_shred_queue_fragments()
		if not refreshed_queue.is_empty():
			FragmentsFXScript.start_cover_warmup(refreshed_queue)
	)
	var origin := _bench_lilac_card.get_global_rect()
	_bench_clear()
	_refresh_resources()
	FragmentsFXScript.preload_shred_covers(target, fragments)
	_fly_object_to_center(target, origin, func() -> void:
		var fx: FragmentsFXScript = FragmentsFXScript.new()
		add_child(fx)
		fx.play_shred(target, fragments)
	, target_level)
	_sync_inventory()

func _fly_object_to_center(card_data: CardData, from_rect: Rect2, on_arrived: Callable, level: int = 0) -> void:
	if card_data == null or not is_inside_tree():
		on_arrived.call()
		return
	var ghost := _make_bench_ghost_card(card_data, Vector2(210.0, 294.0), level)
	if ghost == null or not is_instance_valid(_fx_layer):
		on_arrived.call()
		return
	_fx_layer.add_child(ghost)
	var fx_to_local := _fx_layer.get_global_transform().affine_inverse()
	var screen_center := get_viewport_rect().size * 0.5
	var start_point := from_rect.get_center() if from_rect.size != Vector2.ZERO else screen_center
	var local_start: Vector2 = fx_to_local * start_point - ghost.size * 0.5
	var local_end: Vector2 = fx_to_local * screen_center - ghost.size * 0.5
	ghost.position = local_start
	ghost.modulate.a = 0.0
	ghost.pivot_offset = ghost.size * 0.5
	ghost.scale = Vector2(0.8, 0.8)
	var flight := ghost.create_tween()
	flight.set_parallel(true)
	flight.tween_property(ghost, "modulate:a", 1.0, 0.12)
	flight.tween_property(ghost, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	flight.tween_property(ghost, "position", local_end, 0.38).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	flight.chain().tween_callback(func() -> void:
		ghost.queue_free()
		on_arrived.call()
	)

func _bench_upgrade_pressed() -> void:
	if is_instance_valid(_merge_overlay_ref):
		return
	if _bench_pair.size() < 2:
		return
	var target := _bench_pair[0]
	var pair_level := _bench_pair_levels[0] if _bench_pair_levels.size() > 0 else 1
	var is_boost := pair_level >= 3
	var check := Global.can_boost_card_with_copy(target) if is_boost else Global.can_upgrade_card_with_copy(target, pair_level)
	if not bool(check.get("ok", false)):
		return
	var origin_a := _bench_blue_cards[0].get_global_rect() if is_instance_valid(_bench_blue_cards[0]) else Rect2()
	var origin_b := _bench_blue_cards[1].get_global_rect() if is_instance_valid(_bench_blue_cards[1]) else Rect2()
	for upgrade_slot in _bench_blue_cards:
		if is_instance_valid(upgrade_slot):
			upgrade_slot.remove_meta("bench_flight_pending")
			upgrade_slot.visible = false
	await _play_merge_animation(target, origin_a, origin_b, pair_level, is_boost)
	_bench_clear()

func _bench_modify_pressed() -> void:
	if _bench_mod_kind.is_empty():
		return
	var target := _bench_target_card()
	if target != null and Global.add_card_battle_modifier(target, _bench_mod_kind, int(_bench_uid_for_slot(""))):
		Global.play_card_modifier_apply_sound(_bench_mod_kind, "defense")
	_bench_mod_kind = ""
	_refresh_bench()

func _bench_upgrade_hint(check: Dictionary) -> String:
	match str(check.get("reason", "")):
		"need_xp":
			return LocX.t("the_card_has_not_gained_enough_experience_for_the_next_level_yet")
		"need_copy":
			return LocX.t("a_second_copy_of_this_card_is_required")
		"need_gold":
			return LocX.t("not_enough_b_bucks")
		"need_material":
			return LocX.t("not_enough_matter")
	return LocX.t("two_identical_cards_on_the_blue_squares_ready_to_upgrade")

func _bench_assemble_pressed() -> void:
	if _bench_assembly == null:
		return
	var piles: Array[Dictionary] = _bench_assembly_piles()
	var real_total := 0
	for pile in piles:
		real_total += maxi(0, int((pile as Dictionary).get("count", 0)))
	var total := real_total + _bench_universals_total()
	if total < 5:
		_bench_flash_status(LocX.t("dlya_sborki_nuzhno_5_fragmentov_seychas_d") % total)
		return
	var origin := _bench_assembly_layer.get_global_rect() if is_instance_valid(_bench_assembly_layer) else _bench_lilac_card.get_global_rect()
	if randf() < 0.10:
		for pile in piles:
			var pile_card: CardData = (pile as Dictionary).get("card", null)
			if pile_card != null:
				Global.spend_card_fragments(pile_card, maxi(0, int((pile as Dictionary).get("count", 0))))
		for universal_kind in _bench_assembly_universal_kinds.keys():
			var spend_count := maxi(0, int(_bench_assembly_universal_kinds[universal_kind]))
			while spend_count > 0:
				Global.consume_universal_fragment(str(universal_kind))
				spend_count -= 1
		_bench_assembly_failure_fx(origin)
		_bench_clear()
		_refresh_resources()
		_bench_flash_status(LocX.t("assembly_failed_all_shards_destroyed"))
		return
	var target: CardData = null
	if piles.size() > 1:
		var total_votes := 0
		for pile in piles:
			total_votes += maxi(0, int((pile as Dictionary).get("count", 0)))
		var roll := randi() % maxi(1, total_votes)
		for pile in piles:
			roll -= maxi(0, int((pile as Dictionary).get("count", 0)))
			if roll < 0:
				target = (pile as Dictionary).get("card", null)
				break
		if target == null:
			target = (piles[0] as Dictionary).get("card", null)
	else:
		target = _bench_assembly
	if target == null:
		return
	var material_cost := Global.get_card_material_cost(target)
	if Global.player_material < material_cost:
		_bench_flash_status(LocX.t("not_enough_matter_for_assembly_d_m") % material_cost)
		return
	var missing := 5 - real_total
	if missing > 0 and Global.count_universal_fragments_for_card(target) < missing:
		_bench_flash_status(LocX.t("there_were_not_enough_suitable_universal_fragments"))
		return
	for pile in piles:
		var spend_card: CardData = (pile as Dictionary).get("card", null)
		if spend_card != null and not Global.spend_card_fragments(spend_card, maxi(0, int((pile as Dictionary).get("count", 0)))):
			for refund_pile in piles:
				if refund_pile == pile:
					break
				var refund_card: CardData = (refund_pile as Dictionary).get("card", null)
				if refund_card != null:
					Global.add_card_fragments(refund_card, maxi(0, int((refund_pile as Dictionary).get("count", 0))))
			_bench_flash_status(LocX.t("this_card_has_no_fragments"))
			return
	if missing > 0:
		Global.consume_universal_fragments_for_card(target, missing)
	Global.grant_assembled_card(target)
	_bench_clear()
	_refresh_resources()
	FragmentsFXScript.preload_shred_covers(target, [])
	_fly_object_to_center(target, origin, func() -> void:
		var fx: FragmentsFXScript = FragmentsFXScript.new()
		add_child(fx)
		fx.finished.connect(_on_craft_animation_finished)
		fx.play_assemble(target)
	, 1)

func _bench_assembly_failure_fx(origin: Rect2) -> void:
	if not is_instance_valid(_fx_layer) or origin.size == Vector2.ZERO or _bench_assembly == null:
		return
	var pieces_count := mini(5, _bench_total_staged() + _bench_universals_total())
	if pieces_count <= 0:
		return
	var stack: Control = _make_fragment_drag_ghost(_bench_assembly, pieces_count)
	if stack == null:
		return
	var fx_to_local := _fx_layer.get_global_transform().affine_inverse()
	stack.position = fx_to_local * origin.get_center() - stack.size * 0.5
	stack.modulate = Color(1.0, 0.45, 0.4, 0.95)
	stack.pivot_offset = stack.size * 0.5
	_fx_layer.add_child(stack)
	AudioManager.play_sfx("fragment")
	var fall := stack.create_tween()
	fall.set_parallel(true)
	fall.tween_property(stack, "rotation", 0.18, 0.9).set_trans(Tween.TRANS_SINE)
	fall.tween_property(stack, "position:y", stack.position.y + 190.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.tween_property(stack, "modulate:a", 0.0, 0.9).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	fall.chain().tween_callback(stack.queue_free)

# --- Отрисовка панели действий и строки кнопок ---
func _refresh_bench() -> void:
	_refresh_counter()
	for token in _bench_tokens:
		if is_instance_valid(token) and token.has_method("refresh_count"):
			token.refresh_count()
	var has_single: bool = _bench_single != null
	var has_pair: bool = _bench_pair.size() >= 2
	var assembling: bool = _bench_assembly != null
	var has_any := has_single or has_pair or assembling
	var pending_pack := _bench_pack_rarity >= 0
	if is_instance_valid(_bench_pack_layer):
		_bench_pack_layer.visible = pending_pack
		if pending_pack and is_instance_valid(_bench_pack_visual):
			_bench_pack_visual.texture = CardDatabase.load_card_pack_texture(_bench_pack_rarity)
	if is_instance_valid(_bench_assembly_layer):
		_bench_assembly_layer.visible = assembling and not pending_pack
		if assembling and is_instance_valid(_bench_assembly_pieces_holder):
			for old_piece in _bench_assembly_pieces_holder.get_children():
				old_piece.queue_free()
			var seq_cards: Array = []
			var primary_count := _bench_assembly_staged + _bench_universals_total()
			if primary_count > 0 and _bench_assembly != null:
				for fill_idx in range(mini(primary_count, 5)):
					seq_cards.append(_bench_assembly)
			for extra_pile in _bench_assembly_extra:
				var pile_card: CardData = (extra_pile as Dictionary).get("card", null)
				var pile_count := maxi(0, int((extra_pile as Dictionary).get("count", 0)))
				if pile_card != null and pile_count > 0:
					for fill_idx in range(mini(pile_count, 5 - seq_cards.size())):
						seq_cards.append(pile_card)
			if not seq_cards.is_empty():
				var bench_stack := _make_fragment_pieces_stack_multi(seq_cards)
				bench_stack.position = Vector2(maxf(0.0, (_bench_assembly_pieces_holder.size.x - bench_stack.size.x) * 0.5), _bench_assembly_pieces_holder.size.y - bench_stack.size.y)
				_bench_assembly_pieces_holder.add_child(bench_stack)
	if is_instance_valid(_bench_lilac_card):
		if assembling:
			_bench_lilac_card.visible = false
		elif has_single:
			if _bench_single_uid > 0:
				_bench_lilac_card.set_meta("copy_uid", _bench_single_uid)
			else:
				_bench_lilac_card.remove_meta("copy_uid")
			_bench_lilac_card.setup(_bench_single, false, false, false, clampi(_bench_single_level, 1, 3))
			_bench_lilac_card.set_collection_battle_mods(Global.get_card_battle_modifiers(_bench_single, int(_bench_single_uid)))
			_force_mouse_ignore_recursive(_bench_lilac_card)
			_bench_lilac_card.set_display_size(BENCH_CARD_SIZE)
			_bench_lilac_card.modulate = Color.WHITE
			FragmentsFXScript.apply_ownership_shading(_bench_lilac_card, 1, 0)
			_bench_lilac_card.visible = not pending_pack
		else:
			FragmentsFXScript.apply_ownership_shading(_bench_lilac_card, 1, 0)
			_bench_lilac_card.visible = false
		if _bench_lilac_card.visible:
			_bench_lilac_card.remove_meta("bench_flight_pending")
	for slot_index in 2:
		var slot_card: Card = _bench_blue_cards[slot_index]
		if not is_instance_valid(slot_card):
			continue
		if has_pair:
			var pair_slot_level := _bench_pair_levels[slot_index] if slot_index < _bench_pair_levels.size() else 1
			var pair_slot_uid := int(_bench_pair_uids[slot_index]) if slot_index < _bench_pair_uids.size() else 0
			if pair_slot_uid > 0:
				slot_card.set_meta("copy_uid", pair_slot_uid)
			else:
				slot_card.remove_meta("copy_uid")
			slot_card.setup(_bench_pair[slot_index], false, false, false, clampi(pair_slot_level, 1, 3))
			slot_card.set_collection_battle_mods(Global.get_card_battle_modifiers(_bench_pair[slot_index], pair_slot_uid))
			_force_mouse_ignore_recursive(slot_card)
			slot_card.set_display_size(BENCH_CARD_SIZE)
			slot_card.modulate = Color.WHITE
			slot_card.visible = not pending_pack
			if slot_card.visible:
				slot_card.remove_meta("bench_flight_pending")
		else:
			slot_card.visible = false
	_set_bench_drag_source_active("single", has_single and not pending_pack)
	_set_bench_drag_source_active("pair_0", has_pair and not pending_pack)
	_set_bench_drag_source_active("pair_1", has_pair and not pending_pack)
	_set_bench_drag_source_active("assembly", assembling and not pending_pack)
	_set_bench_drag_source_active("pack", pending_pack)
	_apply_bench_tile_visibility()
	_bench_layout_cards()
	if is_instance_valid(_bench_hint_label):
		_bench_hint_label.visible = not has_any and not pending_pack
	if is_instance_valid(_bench_actions_holder):
		_bench_actions_holder.visible = has_any or pending_pack
	if is_instance_valid(_bench_actions_bar):
		for child in _bench_actions_bar.get_children():
			child.queue_free()
		if pending_pack:
			var open_button := Button.new()
			if _bench_pack_amount > 1:
				open_button.text = LocX.t("open_d") % _bench_pack_amount
			else:
				open_button.text = LocX.t("open")
			open_button.custom_minimum_size = Vector2(190, 46)
			open_button.add_theme_font_size_override("font_size", 16)
			open_button.pressed.connect(_bench_open_staged_pack)
			_bench_actions_bar.add_child(open_button)
			var pack_clear_button := Button.new()
			pack_clear_button.text = LocX.t("remove")
			pack_clear_button.custom_minimum_size = Vector2(110, 46)
			pack_clear_button.pressed.connect(_bench_cancel_staged_pack)
			_bench_actions_bar.add_child(pack_clear_button)
			return
		if _sacrifice_mode:
			var hint_label := Label.new()
			hint_label.text = LocX.t("vyberite_kartu_kotoruyu_ostavit_navedite_predprosmotr_opyta")
			hint_label.add_theme_font_size_override("font_size", 15)
			_bench_actions_bar.add_child(hint_label)
			var cancel_button := Button.new()
			cancel_button.text = LocX.t("cancel")
			cancel_button.custom_minimum_size = Vector2(120, 46)
			cancel_button.pressed.connect(_sacrifice_cancel)
			_bench_actions_bar.add_child(cancel_button)
			return
		if has_pair:
			var sacrifice_button := Button.new()
			sacrifice_button.text = LocX.t("bust_opyta")
			sacrifice_button.custom_minimum_size = Vector2(170, 46)
			sacrifice_button.add_theme_font_size_override("font_size", 16)
			sacrifice_button.tooltip_text = LocX.t("odna_karta_unichtozhaetsya_i_otdaet_ves_svoy_opyt_vtoroy_vyberit")
			sacrifice_button.pressed.connect(_bench_sacrifice_pressed)
			_bench_actions_bar.add_child(sacrifice_button)
			var upgrade_button := Button.new()
			var pair_check_level := _bench_pair_levels[0] if _bench_pair_levels.size() > 0 else 1
			var is_boost := pair_check_level >= 3
			upgrade_button.text = LocX.t("boost_card") if is_boost else LocX.t("upgrade")
			upgrade_button.custom_minimum_size = Vector2(190, 46)
			upgrade_button.add_theme_font_size_override("font_size", 16)
			var check := Global.can_boost_card_with_copy(_bench_pair[0]) if is_boost else Global.can_upgrade_card_with_copy(_bench_pair[0], pair_check_level)
			upgrade_button.disabled = not bool(check.get("ok", false))
			upgrade_button.tooltip_text = LocX.t("boost_two_level3_hint") if is_boost else _bench_upgrade_hint(check)
			upgrade_button.pressed.connect(_bench_upgrade_pressed)
			if not is_boost and bool(check.get("ok", false)):
				CardDatabase.prime_card_level_cover_warmup(_bench_pair[0], mini(3, pair_check_level + 1))
			_bench_actions_bar.add_child(upgrade_button)
		if has_single:
			var dismantle_value := roundi(float(Global.get_card_material_cost(_bench_single)) * 0.5)
			var dismantle_button := Button.new()
			dismantle_button.text = LocX.t("dissolve_d_m") % dismantle_value
			dismantle_button.custom_minimum_size = Vector2(170, 46)
			dismantle_button.pressed.connect(_bench_dismantle_pressed)
			_bench_actions_bar.add_child(dismantle_button)
			var sell_value := maxi(1, roundi(float(maxi(0, _bench_single.price)) * 0.5))
			var sell_button := Button.new()
			sell_button.text = LocX.t("sell_d") % sell_value
			sell_button.tooltip_text = LocX.t("silver_cards_sell_for_silver_gold_ones_for_gold_common_ones_for")
			sell_button.custom_minimum_size = Vector2(140, 46)
			sell_button.pressed.connect(_bench_sell_pressed)
			_bench_actions_bar.add_child(sell_button)
			var shred_button := Button.new()
			shred_button.text = LocX.t("to_fragments_5")
			shred_button.tooltip_text = LocX.t("razrezat_kopiyu_na_5_fragmentov_sluchaynyh_kart_shansy_kak_u_pak")
			shred_button.custom_minimum_size = Vector2(160, 46)
			shred_button.pressed.connect(_bench_shred_pressed)
			_bench_actions_bar.add_child(shred_button)
		if assembling:
			var bench_fragments: int = Global.get_card_fragment_count(_bench_assembly)
			if bench_fragments > 0:
				var frag_dismantle_value := roundi(float(Global.get_fragment_material_value(_bench_assembly)) * 0.5)
				var frag_dismantle_button := Button.new()
				frag_dismantle_button.text = LocX.t("dismantle_fragment_d_m") % frag_dismantle_value
				frag_dismantle_button.custom_minimum_size = Vector2(200, 46)
				frag_dismantle_button.pressed.connect(_bench_dismantle_fragment_pressed)
				_bench_actions_bar.add_child(frag_dismantle_button)
				var frag_sell_value := maxi(1, roundi(float(Global.get_fragment_material_value(_bench_assembly)) * 0.5))
				var frag_sell_button := Button.new()
				frag_sell_button.text = LocX.t("sell_fragment_d") % frag_sell_value
				frag_sell_button.custom_minimum_size = Vector2(190, 46)
				frag_sell_button.pressed.connect(_bench_sell_fragment_pressed)
				_bench_actions_bar.add_child(frag_sell_button)
			var assemble_button := Button.new()
			assemble_button.custom_minimum_size = Vector2(210, 46)
			assemble_button.add_theme_font_size_override("font_size", 16)
			assemble_button.disabled = false
			if _bench_assembly_extra.is_empty():
				var material_cost: int = Global.get_card_material_cost(_bench_assembly)
				assemble_button.text = LocX.t("obedinit_d_m") % material_cost
				assemble_button.tooltip_text = LocX.t("sobrat_kartu_iz_5_fragmentov_stoimost_sborki_d_m") % material_cost
			else:
				assemble_button.text = LocX.t("obedinit")
				assemble_button.tooltip_text = LocX.t("mixed_assembly_hint")
			assemble_button.pressed.connect(_bench_assemble_pressed)
			_bench_actions_bar.add_child(assemble_button)
		if not _bench_mod_kind.is_empty() and (has_single or has_pair):
			var modify_button := Button.new()
			modify_button.text = LocX.t("modify_s") % LocX.t(str(_BENCH_BUY_TITLES.get(_bench_mod_kind, _bench_mod_kind)))
			modify_button.custom_minimum_size = Vector2(230, 46)
			modify_button.add_theme_font_size_override("font_size", 15)
			modify_button.pressed.connect(_bench_modify_pressed)
			_bench_actions_bar.add_child(modify_button)
		if has_single or has_pair or assembling:
			var clear_button := Button.new()
			clear_button.text = LocX.t("remove")
			clear_button.custom_minimum_size = Vector2(110, 46)
			clear_button.pressed.connect(_bench_clear)
			_bench_actions_bar.add_child(clear_button)

# --- Анимация слияния со страховками и пропуском по клику ---
var _merge_overlay_ref: Control = null
var _merge_finished := false
var _merge_generation: int = 0
var _merge_skip_requested := false

func _force_finish_merge() -> void:
	if _merge_finished:
		return
	_merge_finished = true
	if is_instance_valid(_merge_overlay_ref):
		_merge_overlay_ref.queue_free()
	_merge_overlay_ref = null
	_bench_clear()
	_refresh_resources()
	_sync_inventory()

func _await_tween_safe(tween: Tween, max_wait: float = 3.0) -> bool:
	if not is_instance_valid(tween):
		return false
	var finished := [false]
	var callback := func() -> void:
		finished[0] = true
	tween.finished.connect(callback, CONNECT_ONE_SHOT)
	var frames_left := maxi(12, int(max_wait * 60.0) + 30)
	while not finished[0] and frames_left > 0:
		if _merge_skip_requested:
			tween.kill()
			return false
		frames_left -= 1
		await get_tree().process_frame
		if not is_inside_tree():
			return false
	return bool(finished[0])

func _abort_merge_visuals(overlay: Control) -> void:
	if is_instance_valid(overlay):
		overlay.queue_free()
	if _merge_overlay_ref == overlay:
		_merge_overlay_ref = null
		_merge_finished = true

func _play_merge_animation(card_data: CardData, origin_a: Rect2 = Rect2(), origin_b: Rect2 = Rect2(), level: int = 0, boost_only: bool = false) -> void:
	if not is_inside_tree():
		return
	var old_level := clampi(int(level), 1, 3) if level > 0 else clampi(int(Global.get_card_progress(card_data).get("level", 1)), 1, 3)
	var new_level := old_level if boost_only else clampi(old_level + 1, 1, 3)
	var overlay := Control.new()
	overlay.name = "MergeAnimationOverlay"
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 900
	add_child(overlay)
	_merge_overlay_ref = overlay
	_merge_finished = false
	_merge_generation += 1
	_merge_skip_requested = false
	overlay.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			_merge_skip_requested = true
	)
	var merge_generation := _merge_generation
	var merge_safety := get_tree().create_timer(4.5)
	merge_safety.timeout.connect(func() -> void:
		if merge_generation != _merge_generation:
			return
		_force_finish_merge()
	)
	var center := Vector2(size.x * 0.5, size.y * 0.5 - 20.0)
	var wrap_size := Vector2(240.0, 336.0)
	var wrap_a := _make_merge_wrapper(card_data, old_level, wrap_size, overlay)
	var wrap_b := _make_merge_wrapper(card_data, old_level, wrap_size, overlay)
	var to_overlay := overlay.get_global_transform().affine_inverse()
	if origin_a.size != Vector2.ZERO:
		wrap_a.position = to_overlay * origin_a.get_center() - wrap_size * 0.5
	else:
		wrap_a.position = center - Vector2(430.0, wrap_size.y * 0.5)
	if origin_b.size != Vector2.ZERO:
		wrap_b.position = to_overlay * origin_b.get_center() - wrap_size * 0.5
	else:
		wrap_b.position = center + Vector2(190.0, wrap_size.y * 0.5)
	AudioManager.play_sfx("assemble")
	var approach := create_tween().set_parallel(true)
	approach.tween_property(wrap_a, "position", center - wrap_size * 0.5, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	approach.tween_property(wrap_b, "position", center - wrap_size * 0.5, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	await get_tree().process_frame
	if not is_inside_tree():
		return
	var boost_result: Dictionary = {}
	var upgraded := false
	if boost_only:
		boost_result = Global.boost_card_with_copy(card_data)
		upgraded = bool(boost_result.get("ok", false))
	else:
		upgraded = Global.upgrade_card_level_with_copy(card_data, old_level)
	if not upgraded:
		_abort_merge_visuals(overlay)
		return
	if not await _await_tween_safe(approach, 1.2) or merge_generation != _merge_generation:
		_abort_merge_visuals(overlay)
		return
	if not is_instance_valid(overlay) or not is_instance_valid(wrap_b):
		return
	if not await _flip_merge_wrapper(wrap_a, true, merge_generation) or not is_instance_valid(overlay) or not is_instance_valid(wrap_b):
		_abort_merge_visuals(overlay)
		return
	if not await _flip_merge_wrapper(wrap_b, true, merge_generation) or not is_instance_valid(overlay) or not is_instance_valid(wrap_b):
		_abort_merge_visuals(overlay)
		return
	if is_instance_valid(wrap_a):
		wrap_a.queue_free()
	AudioManager.play_sfx("pack_hit")
	if wrap_b.has_meta("front_card"):
		var front_card: Card = wrap_b.get_meta("front_card")
		front_card.setup(card_data, false, false, false, new_level)
		if boost_only and int(boost_result.get("kept_uid", 0)) > 0:
			front_card.set_collection_battle_mods(Global.get_card_battle_modifiers(card_data, int(boost_result.get("kept_uid", 0))))
		front_card.set_display_size(wrap_size)
	var shake_tween := create_tween()
	for shake_index in range(6):
		var shake_offset := 7.0 if shake_index % 2 == 0 else -7.0
		shake_tween.tween_property(wrap_b, "position:x", center.x - wrap_size.x * 0.5 + shake_offset, 0.05)
		shake_tween.tween_property(wrap_b, "position:x", center.x - wrap_size.x * 0.5, 0.05)
	if not await _await_tween_safe(shake_tween, 1.0) or merge_generation != _merge_generation:
		_abort_merge_visuals(overlay)
		return
	if not is_instance_valid(overlay) or not is_instance_valid(wrap_b):
		return
	AudioManager.play_sfx("upgrade")
	if not await _flip_merge_wrapper(wrap_b, false, merge_generation) or not is_instance_valid(overlay):
		_abort_merge_visuals(overlay)
		return
	_spawn_merge_stars(overlay, center, new_level)
	var stars_deadline_msec := float(Time.get_ticks_msec()) + 900.0
	while float(Time.get_ticks_msec()) < stars_deadline_msec and not _merge_skip_requested:
		await get_tree().process_frame
		if not is_inside_tree():
			return
	if merge_generation != _merge_generation:
		return
	if not is_instance_valid(overlay):
		return
	var fade_final := create_tween()
	fade_final.tween_property(overlay, "modulate:a", 0.0, 0.25)
	if not await _await_tween_safe(fade_final, 1.0) or merge_generation != _merge_generation:
		_abort_merge_visuals(overlay)
		return
	if is_instance_valid(overlay):
		overlay.queue_free()
	_merge_overlay_ref = null
	_merge_finished = true

func _make_merge_wrapper(card_data: CardData, level: int, wrap_size: Vector2, parent: Control) -> Control:
	var merge_wrap := Control.new()
	merge_wrap.size = wrap_size
	merge_wrap.pivot_offset = wrap_size * 0.5
	merge_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var front := Card.new()
	front.level_stars_enabled = false
	front.hide_price_and_energy = true
	front.price_panel_background_enabled = false
	front.mouse_filter = Control.MOUSE_FILTER_IGNORE
	front.setup(card_data, false, false, false, level)
	front.set_display_size(wrap_size)
	merge_wrap.add_child(front)
	merge_wrap.set_meta("front_card", front)
	var back := Panel.new()
	back.custom_minimum_size = wrap_size
	back.size = wrap_size
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var back_style := StyleBoxFlat.new()
	back_style.bg_color = VelvetTheme.VELVET_LO
	back_style.border_color = VelvetTheme.GOLD_DEEP
	back_style.set_border_width_all(2)
	back_style.set_corner_radius_all(12)
	back.add_theme_stylebox_override("panel", back_style)
	var back_texture := CardDatabase.get_card_back_texture()
	if back_texture != null:
		var back_rect := TextureRect.new()
		back_rect.texture = back_texture
		back_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		back_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		back_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		back_rect.offset_left = 6.0
		back_rect.offset_top = 6.0
		back_rect.offset_right = -6.0
		back_rect.offset_bottom = -6.0
		back_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back.add_child(back_rect)
	back.visible = false
	merge_wrap.add_child(back)
	merge_wrap.set_meta("back_panel", back)
	parent.add_child(merge_wrap)
	return merge_wrap

func _flip_merge_wrapper(merge_wrap: Control, to_back: bool, merge_generation: int = -1) -> bool:
	if not is_instance_valid(merge_wrap):
		return false
	var close_tween := create_tween()
	close_tween.tween_property(merge_wrap, "scale:x", 0.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	if not await _await_tween_safe(close_tween, 1.0):
		return false
	if merge_generation >= 0 and merge_generation != _merge_generation:
		return false
	if not is_instance_valid(merge_wrap):
		return false
	var front: Control = merge_wrap.get_meta("front_card") if merge_wrap.has_meta("front_card") else null
	var back: Control = merge_wrap.get_meta("back_panel") if merge_wrap.has_meta("back_panel") else null
	if is_instance_valid(front) and is_instance_valid(back):
		front.visible = not to_back
		back.visible = to_back
	var open_tween := create_tween()
	open_tween.tween_property(merge_wrap, "scale:x", 1.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if not await _await_tween_safe(open_tween, 1.0):
		return false
	return merge_generation < 0 or merge_generation == _merge_generation

func _spawn_merge_stars(overlay: Control, center: Vector2, level: int) -> void:
	var star_texture: Texture2D = STAR_TEXTURE
	if star_texture == null:
		return
	for star_index in range(clampi(level, 1, 3)):
		var star := TextureRect.new()
		star.texture = star_texture
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var star_size := 56.0
		star.size = Vector2(star_size, star_size)
		var spread := float(star_index - (clampi(level, 1, 3) - 1) * 0.5) * (star_size + 18.0)
		star.position = center + Vector2(spread - star_size * 0.5, -_wrap_size_y_for_stars() * 0.5 - 20.0)
		star.modulate = Color(1.0, 0.85, 0.35, 0.0)
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		overlay.add_child(star)
		var star_tween := star.create_tween()
		star_tween.tween_property(star, "modulate:a", 1.0, 0.25).set_delay(0.1 * star_index)
		star_tween.parallel().tween_property(star, "position:y", star.position.y - 46.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).set_delay(0.1 * star_index)
		star_tween.tween_property(star, "modulate:a", 0.0, 0.25).set_delay(0.15)

func _wrap_size_y_for_stars() -> float:
	return 336.0

# =====================================================================
# КОПИИ ПРЯМО В КОЛЛЕКЦИИ (веер + раскрытие в сетку)
# =====================================================================
func _tile_key_is_main(key: String) -> bool:
	var card_data: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
	if card_data == null:
		return false
	return str(key) == _tile_key_for(card_data, _display_copy_uid_for(card_data))

func _peek_extra_records(card_data: CardData) -> Array:
	if card_data == null:
		return []
	var display_uid := _display_copy_uid_for(card_data)
	var extras: Array = []
	for copy_record in Global.get_card_copy_records(card_data):
		var copy_uid := int((copy_record as Dictionary).get("uid", 0))
		if copy_uid <= 0 or copy_uid == display_uid or _bench_uid_busy(card_data, copy_uid):
			continue
		extras.append(copy_record)
		if extras.size() >= 4:
			break
	return extras

func _apply_peek_stack_geometry(tile: Control, animated: bool) -> void:
	if not is_instance_valid(tile):
		return
	var peek_meta: Variant = tile.get_meta("peek_nodes", [])
	if not (peek_meta is Array):
		return
	var selected := str(tile.get_meta("progress_key", "")) == _selected_key
	var hovered := bool(tile.get_meta("hovered", false))
	var step_degrees := 1.4
	if selected:
		step_degrees = 2.0
	elif hovered:
		step_degrees = 1.7
	# v186: без анимации и без изменения шага — ничего не пересчитываем.
	var sig := "%.2f" % step_degrees
	if not animated and str(tile.get_meta("peek_sig", "")) == sig:
		return
	tile.set_meta("peek_sig", sig)
	var nodes: Array = peek_meta
	var visible_count := 0
	for peek_node in nodes:
		if peek_node is Control and is_instance_valid(peek_node) and (peek_node as Control).visible:
			visible_count += 1
	if visible_count <= 0:
		return
	var peek_index := 0
	for peek_node in nodes:
		if not (peek_node is Control and is_instance_valid(peek_node)):
			continue
		var peek_control := peek_node as Control
		if not peek_control.visible:
			continue
		peek_index += 1
		var target_degrees := step_degrees * float(peek_index)
		peek_control.pivot_offset = peek_control.size
		var existing_tween: Variant = peek_control.get_meta("peek_tween") if peek_control.has_meta("peek_tween") else null
		if existing_tween is Tween and (existing_tween as Tween).is_valid():
			(existing_tween as Tween).kill()
		if animated and not is_equal_approx(peek_control.rotation_degrees, target_degrees):
			var new_tween := create_tween()
			peek_control.set_meta("peek_tween", new_tween)
			new_tween.set_parallel(true)
			new_tween.tween_property(peek_control, "rotation_degrees", target_degrees, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			new_tween.tween_property(peek_control, "position", Vector2.ZERO, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			peek_control.rotation_degrees = target_degrees
			peek_control.position = Vector2.ZERO

func _on_expand_btn_hover(node: Control, hovered: bool) -> void:
	if not is_instance_valid(node):
		return
	node.set_meta("btn_hovered", hovered)
	node.queue_redraw()

# v186: чёрный диск с двойным золотым кольцом и бликом по верхней дуге.
func _draw_expand_button(node: Control, base_key: String) -> void:
	if not is_instance_valid(node):
		return
	var card_data: CardData = _card_data_by_key(str(base_key))
	if card_data == null or Global.get_owned_card_count(card_data) < 2:
		return
	var expanded := _expanded_card_keys.has(str(base_key))
	var hovered := bool(node.get_meta("btn_hovered", false))
	var center := node.size * 0.5
	var radius := maxf(4.0, minf(node.size.x, node.size.y) * 0.5 - 1.0)
	if hovered:
		node.draw_circle(center, radius + 3.0, Color(0.86, 0.70, 0.36, 0.16))
	node.draw_circle(center, radius, Color(0.055, 0.055, 0.062, 0.96) if hovered else Color(0.028, 0.028, 0.034, 0.90))
	var ring_color := Color(1.0, 0.90, 0.60, 1.0) if hovered else Color(0.86, 0.70, 0.36, 0.85)
	node.draw_arc(center, radius, 0.0, TAU, 40, ring_color, 1.8 if hovered else 1.5, true)
	node.draw_arc(center, maxf(2.0, radius - 3.0), 0.0, TAU, 40, Color(0.86, 0.70, 0.36, 0.32), 1.0, true)
	node.draw_arc(center, maxf(2.0, radius - 1.5), PI * 1.1, PI * 1.9, 16, Color(1.0, 0.97, 0.85, 0.55), 1.2, true)
	var tri_color := Color(1.0, 0.93, 0.72, 1.0) if hovered else Color(0.94, 0.92, 0.87, 0.95)
	var tri_scale := node.size.x / 30.0
	var points := PackedVector2Array()
	if expanded:
		points.append(center + Vector2(4.0, -6.0) * tri_scale)
		points.append(center + Vector2(4.0, 6.0) * tri_scale)
		points.append(center + Vector2(-6.0, 0.0) * tri_scale)
	else:
		points.append(center + Vector2(-4.0, -6.0) * tri_scale)
		points.append(center + Vector2(-4.0, 6.0) * tri_scale)
		points.append(center + Vector2(6.0, 0.0) * tri_scale)
	node.draw_colored_polygon(points, tri_color)

func _on_expand_button_input(event: InputEvent, base_key: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not event.double_click:
		AudioManager.play_sfx("click")
		_toggle_expanded_card(str(base_key))

func _toggle_expanded_card(base_key: String) -> void:
	var card_data: CardData = _card_data_by_key(str(base_key))
	if card_data == null or Global.get_owned_card_count(card_data) < 2:
		return
	var was_expanded := _expanded_card_keys.has(str(base_key))
	if _expand_busy and not was_expanded:
		return
	if not was_expanded:
		_expand_busy = true
		_expanded_card_keys.append(str(base_key))
		var known_keys: Array[String] = []
		for existing_key in _tile_panels.keys():
			known_keys.append(str(existing_key))
		_sync_card_tiles(card_data, false, true)
		_refresh_expand_button(str(base_key))
		_apply_selection_highlight()
		await get_tree().process_frame
		if not is_inside_tree():
			_expand_busy = false
			return
		var main_tile: Variant = _tile_panels.get(_tile_key_for(card_data, _display_copy_uid_for(card_data)))
		var fly_delay := 0.0
		for copy_record in Global.get_card_copy_records(card_data):
			var copy_uid := int((copy_record as Dictionary).get("uid", 0))
			if copy_uid <= 0:
				continue
			var copy_key := _tile_key_for(card_data, copy_uid)
			if known_keys.has(copy_key):
				continue
			var new_tile: Variant = _tile_panels.get(copy_key)
			if not (new_tile is Control and is_instance_valid(new_tile)):
				continue
			var fly_tile := new_tile as Control
			fly_tile.pivot_offset = Vector2.ZERO
			if main_tile is Control and is_instance_valid(main_tile):
				fly_tile.pivot_offset = (main_tile as Control).get_global_rect().position - fly_tile.get_global_rect().position
			fly_tile.scale = Vector2(0.32, 0.32)
			fly_tile.modulate = Color(1, 1, 1, 0)
			var fly_tween := create_tween()
			fly_tween.tween_interval(fly_delay)
			fly_tween.tween_property(fly_tile, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			fly_tween.parallel().tween_property(fly_tile, "modulate:a", 1.0, 0.22)
			fly_delay += 0.06
		_expand_busy = false
	else:
		_expand_busy = true
		var flying_tiles: Array[Control] = []
		var copy_keys: Array[String] = []
		for copy_record in Global.get_card_copy_records(card_data):
			var copy_uid := int((copy_record as Dictionary).get("uid", 0))
			if copy_uid <= 0:
				continue
			var copy_key := _tile_key_for(card_data, copy_uid)
			var copy_tile: Variant = _tile_panels.get(copy_key)
			if copy_tile is Control and is_instance_valid(copy_tile):
				flying_tiles.append(copy_tile as Control)
				copy_keys.append(copy_key)
		_expanded_card_keys.erase(str(base_key))
		var main_tile_v: Variant = _tile_panels.get(_tile_key_for(card_data, _display_copy_uid_for(card_data)))
		var main_point := Vector2.ZERO
		if main_tile_v is Control and is_instance_valid(main_tile_v):
			main_point = (main_tile_v as Control).get_global_rect().position
		var collapse_delay := 0.0
		for fly_tile in flying_tiles:
			var parent_node := fly_tile.get_parent()
			if parent_node == null or not is_instance_valid(_fx_layer):
				continue
			var fly_point := fly_tile.get_global_rect().position
			parent_node.remove_child(fly_tile)
			_fx_layer.add_child(fly_tile)
			var fx_to_local := _fx_layer.get_global_transform().affine_inverse()
			fly_tile.position = fx_to_local * fly_point
			fly_tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fly_tile.pivot_offset = main_point - fly_point
			fly_tile.scale = Vector2.ONE
			var collapse_tween := create_tween()
			collapse_tween.tween_interval(collapse_delay)
			collapse_tween.tween_property(fly_tile, "scale", Vector2(0.28, 0.28), 0.24).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			collapse_tween.parallel().tween_property(fly_tile, "modulate:a", 0.0, 0.2)
			collapse_tween.tween_callback(fly_tile.queue_free)
			collapse_delay += 0.04
		for copy_key in copy_keys:
			_tile_panels.erase(copy_key)
			_tile_cards.erase(copy_key)
			_tile_data_by_key.erase(copy_key)
			_level_by_key.erase(copy_key)
		_sync_card_tiles(card_data, false)
		_refresh_expand_button(str(base_key))
		_apply_selection_highlight()
		_expand_busy = false

func _sync_card_tiles(card_data: CardData, fragment_mode := false, hide_new_tiles := false) -> void:
	if fragment_mode and not _frag_group_built:
		return
	if card_data == null:
		return
	_begin_tile_sig_pass()
	var tiles: Dictionary = _frag_tile_panels if fragment_mode else _tile_panels
	var grid: HFlowContainer = _frag_grid if fragment_mode else cards_grid
	var base_key := card_data.get_progress_key()
	if not _current_ordered_keys().has(base_key):
		return
	var copy_uids: Array[int] = []
	if fragment_mode:
		copy_uids.append(0)
	else:
		var display_uid := _display_copy_uid_for(card_data)
		if display_uid > 0 and _tile_visible_in_group(card_data, display_uid, false):
			copy_uids.append(display_uid)
			if _expanded_card_keys.has(base_key):
				for copy_record in Global.get_card_copy_records(card_data):
					var copy_uid := int((copy_record as Dictionary).get("uid", 0))
					if copy_uid > 0 and not copy_uids.has(copy_uid):
						copy_uids.append(copy_uid)
	var want_keys: Array[String] = []
	for copy_uid in copy_uids:
		var tile_key := _tile_key_for(card_data, copy_uid)
		want_keys.append(tile_key)
		var tile: Control = tiles.get(tile_key)
		if is_instance_valid(tile):
			_update_tile_content(tile, card_data, copy_uid, fragment_mode)
		else:
			var new_tile := _make_inventory_tile(card_data, copy_uid, fragment_mode)
			tiles[tile_key] = new_tile
			if not fragment_mode:
				_tile_cards[tile_key] = new_tile.visual_card
			grid.add_child(new_tile)
			if hide_new_tiles:
				new_tile.modulate = Color(1, 1, 1, 0)
	_order_tile_group(tiles, grid, _group_ordered_keys(tiles))
	var stale_keys: Array[String] = []
	for key_variant in tiles.keys():
		var key := str(key_variant)
		if fragment_mode:
			continue
		var tile_data: CardData = _tile_data_by_key.get(key, _data_by_key.get(key))
		if tile_data != null and tile_data.get_progress_key() == base_key and not want_keys.has(key):
			stale_keys.append(key)
	for key in stale_keys:
		var stale_tile: Variant = tiles.get(key)
		if stale_tile is Control and is_instance_valid(stale_tile):
			(stale_tile as Control).queue_free()
		tiles.erase(key)
		if not fragment_mode:
			_tile_cards.erase(key)
		_tile_data_by_key.erase(key)
		_level_by_key.erase(key)
	_order_tile_group(tiles, grid, _group_ordered_keys(tiles))

func _refresh_expand_button(base_key: String) -> void:
	var card_data: CardData = _card_data_by_key(str(base_key))
	if card_data == null:
		return
	_begin_tile_sig_pass()
	var group_tile: Variant = _tile_panels.get(_tile_key_for(card_data, _display_copy_uid_for(card_data)))
	if group_tile is Control and is_instance_valid(group_tile):
		_update_tile_content(group_tile as Control, card_data, _display_copy_uid_for(card_data), false)
		var expand_btn: Variant = (group_tile as Control).get_meta("expand_btn", null)
		if expand_btn is Control and is_instance_valid(expand_btn):
			(expand_btn as Control).queue_redraw()

func _collapse_all_expanded(instant: bool) -> void:
	if _expanded_card_keys.is_empty():
		return
	if instant:
		_expanded_card_keys.clear()
		_sync_inventory()
		return
	for base_key in _expanded_card_keys.duplicate():
		_toggle_expanded_card(str(base_key))

func _make_copy_main(progress_key: String, copy_uid: int) -> void:
	if copy_uid <= 0:
		return
	var card_data: CardData = _card_data_by_key(str(progress_key))
	if card_data == null:
		return
	Global.set_main_copy_uid(card_data, copy_uid)

func _on_main_copy_changed(_changed_key: String) -> void:
	if not _ui_built:
		return
	_sync_inventory()

func _make_popup_copy_main() -> void:
	if _popup_card == null or int(_popup_copy_uid) <= 0:
		return
	Global.set_main_copy_uid(_popup_card, int(_popup_copy_uid))
	_close_actions_popup()

func _refresh_popup_make_main() -> void:
	if not is_instance_valid(_actions_popup):
		return
	var make_main_button: Variant = _actions_popup.get_meta("make_main_button", null)
	if not (make_main_button is Button):
		return
	var visible_now := false
	if _popup_card != null and int(_popup_copy_uid) > 0:
		var main_uid := _display_copy_uid_for(_popup_card)
		var copy_rec := Global.get_card_copy_record(_popup_card, int(_popup_copy_uid))
		visible_now = not copy_rec.is_empty() and int(copy_rec.get("uid", 0)) != int(main_uid)
	(make_main_button as Button).visible = visible_now

# =====================================================================
# v186: ЧЁРНОЕ СУКНО + ЗОЛОТО — чисто визуальный проход ПОСЛЕ построения
# интерфейса и после каждой смены темы. Геометрия, отступы, content margins
# и функционал не меняются. Тема строится один раз и переиспользуется.
# =====================================================================
func _apply_velvet_room_theme() -> void:
	if not is_inside_tree() or not is_instance_valid(_tabs):
		return
	# Панели — матовое сукно без узора и бликов, скроллбары — золото,
	# кнопки/вкладки/поля — чёрный бархат с золотом (кэшированная тема).
	VelvetTheme.refresh_room(self)
	if is_instance_valid(_heading_label):
		_heading_label.add_theme_color_override("font_color", VelvetTheme.GOLD_HI)
		_heading_label.set_meta("tm_skip", true)
	if is_instance_valid(_counter_label):
		_counter_label.add_theme_color_override("font_color", VelvetTheme.MUTED)
		_counter_label.set_meta("tm_skip", true)
	if is_instance_valid(_bench_hint_label):
		_bench_hint_label.add_theme_color_override("font_color", Color(0.62, 0.60, 0.56))
		_bench_hint_label.set_meta("tm_skip", true)
	if is_instance_valid(_bench_status_label):
		_bench_status_label.add_theme_color_override("font_color", VelvetTheme.CHAMPAGNE)
		_bench_status_label.set_meta("tm_skip", true)
	if is_instance_valid(_search_field):
		var in_cm := Vector4(10, 6, 10, 6)
		_search_field.add_theme_stylebox_override("normal", VelvetTheme.flat(VelvetTheme.ONYX, VelvetTheme.GOLD_DEEP, 7, 1, in_cm))
		_search_field.add_theme_stylebox_override("focus", VelvetTheme.flat(Color(0, 0, 0, 0), VelvetTheme.GOLD, 7, 1, in_cm))
		_search_field.add_theme_color_override("font_color", VelvetTheme.CHAMPAGNE)
		_search_field.add_theme_color_override("font_placeholder_color", VelvetTheme.MUTED)
		_search_field.add_theme_color_override("caret_color", VelvetTheme.GOLD_HI)
		_search_field.add_theme_color_override("selection_color", Color(0.86, 0.70, 0.36, 0.30))
		_search_field.set_meta("tm_skip", true)
	for tiles in [_tile_panels, _frag_tile_panels]:
		for key in (tiles as Dictionary).keys():
			var tile: Variant = (tiles as Dictionary)[key]
			if tile is Control and is_instance_valid(tile):
				_refresh_tile_style(tile as Control)

func _velvet_style_popup() -> void:
	if not is_instance_valid(_actions_popup):
		return
	VelvetTheme.refresh_room(_actions_popup)
