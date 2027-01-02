# v152: скрытые параметры (MILF/TEEN/CURVY/PETITE) НЕ выводятся в описании карты (список перков справа): о скрытом перке игра не сообщает. Было: v83: при скрытых картинках карт (Ctrl+Shift+B) предпросмотр обложки показывает SVG-заглушку.

# v81: специальные карты в коллекции НЕ отображаются; у карт — СТАНДАРТНЫЕ обложки ПЕРВОГО уровня;
# v73: аудит — удалена неиспользуемая константа MONO_BG.
# v71: вертикальный отступ плиток от границы зоны карт (сверху и снизу);
# v70: в коллекции убрана подпись-заголовок над сеткой страниц карт игрока и карт противника (название вкладки осталось);
# v59: ключи локализации переведены на ЛАТИНСКИЕ snake_case (все вызовы LocX.t обновлены); v51: файл переведён на единую ТАБУЛЯЦИЮ (как весь проект) — исправляет «Could not parse global class Card». Логика не менялась.
# v47: починена сборка панели предпросмотра («already has a parent») — коллекция и варианты обложек снова работают.
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Control

signal closed

var info_panel: Control
var lbl_title: Label
var lbl_stats: Label
var lbl_desc: Label
var lbl_progress: Label
var progress_bar: ProgressBar
var edit_btn: Button
var preview_card_container: Control
			# v44: текущая большая карта предпросмотра (для наведения обложек).
var preview_card: Card = null
var info_content: VBoxContainer
# v29: секция «ВСЕ ОБЛОЖКИ КАРТЫ» в панели информации.
var covers_toggle: Button = null
var covers_section: VBoxContainer = null
var covers_box: HFlowContainer = null
var covers_note: Label = null
# v45: сплит «карта слева / список обложек справа».
var covers_split: HBoxContainer = null
var covers_left_box: VBoxContainer = null
var covers_scroll: ScrollContainer = null
var player_grid: HFlowContainer
var enemy_grid: HFlowContainer
var library_tabs: TabContainer
var search_input: LineEdit
var _grid_built: Array[bool] = [false, false]
var _grid_search_terms: Array[String] = ["", ""]
var _grid_build_generation: Array[int] = [0, 0]
var selected_card_data: CardData = null
var _player_catalog_cache: Array[CardData] = []
var _enemy_catalog_cache: Array[CardData] = []

const CARD_TILE_WIDTH := 240.0

const UiStyle := preload("res://Scripts/UiStyle.gd")
# v20: затемнение неполученных карт в коллекции использует общую функцию FX.
const FragmentsFXScript := preload("res://Scripts/CardFragmentsFX.gd")
const CardCatalogGridScript := preload("res://Scripts/CardCatalogGrid.gd")   # v193: сетка карт с ленивой сборкой

func _ready() -> void:
			process_mode = Node.PROCESS_MODE_ALWAYS
			set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			theme = UiStyle.make_theme()
			set_meta("ui_screen_id", "card_library")
			if not Global.card_progress_changed.is_connected(_on_progress_changed):
				Global.card_progress_changed.connect(_on_progress_changed)
			if not Global.card_inventory_changed.is_connected(_on_inventory_changed):
				Global.card_inventory_changed.connect(_on_inventory_changed)

			var background := ColorRect.new()
			background.name = "LibraryBackground"
			background.color = UiStyle.COLOR_BG
			background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			background.z_index = -10
			background.mouse_filter = Control.MOUSE_FILTER_IGNORE
			UiStyle.add_standard_background(background)
			add_child(background)

			var margins := MarginContainer.new()
			margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			margins.add_theme_constant_override("margin_left", 22)
			margins.add_theme_constant_override("margin_top", 18)
			margins.add_theme_constant_override("margin_right", 22)
			margins.add_theme_constant_override("margin_bottom", 18)
			add_child(margins)

			var layout := VBoxContainer.new()
			layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
			layout.add_theme_constant_override("separation", 14)
			margins.add_child(layout)

			var header := HBoxContainer.new()
			header.add_theme_constant_override("separation", 14)
			layout.add_child(header)
			var heading_box := VBoxContainer.new()
			heading_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			heading_box.add_theme_constant_override("separation", 2)
			header.add_child(heading_box)
			var heading := Label.new()
			heading.text = LocX.t("collection")
			UiStyle.style_heading(heading, 28)
			heading_box.add_child(heading)
			var subtitle := Label.new()
			subtitle.text = LocX.t("all_player_and_enemy_cards_in_a_single_collection")
			UiStyle.style_muted(subtitle, 13)
			heading_box.add_child(subtitle)

			search_input = LineEdit.new()
			search_input.placeholder_text = LocX.t("search_by_card_title")
			search_input.custom_minimum_size = Vector2(260, 40)
			search_input.text_changed.connect(_on_search_changed)
			header.add_child(search_input)

			var close_button := Button.new()
			close_button.text = LocX.t("close_esc")
			close_button.custom_minimum_size = Vector2(135, 40)
			close_button.pressed.connect(_close)
			header.add_child(close_button)

			var split := HSplitContainer.new()
			split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			split.size_flags_vertical = Control.SIZE_EXPAND_FILL
			split.split_offset = 160
			layout.add_child(split)

			var catalogue_panel := PanelContainer.new()
			catalogue_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			catalogue_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
			catalogue_panel.custom_minimum_size.x = 580
			split.add_child(catalogue_panel)
			var catalogue_margin := MarginContainer.new()
			for side in ["left", "top", "right", "bottom"]:
				catalogue_margin.add_theme_constant_override("margin_" + side, 12)
			catalogue_panel.add_child(catalogue_margin)

			library_tabs = TabContainer.new()
			library_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			library_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
			catalogue_margin.add_child(library_tabs)
			player_grid = _make_card_grid()
			enemy_grid = _make_card_grid()
			# Стандартные и созданные карты игрока отображаются в одном общем списке.
			# Вторая вкладка нужна только для функционального различия карт противника.
			library_tabs.add_child(_make_grid_page(LocX.t("player_cards"), player_grid))
			library_tabs.add_child(_make_grid_page(LocX.t("enemy_cards"), enemy_grid))
			library_tabs.tab_changed.connect(_on_library_tab_changed)

			_build_info_panel(split)
			background.set_meta("ui_element_id", "card_library.background")
			catalogue_panel.set_meta("ui_element_id", "card_library.cards_panel")
			info_panel.set_meta("ui_element_id", "card_library.info")
			close_button.set_meta("ui_element_id", "card_library.close")
			Global.register_ui_screen(self, "card_library", background)
			call_deferred("_start_initial_grid_build")

			ThemeManager.register_refresh(_refresh_screen_theme)
			ThemeManager.apply(self)
			# v50: реплики обучения «В коллекции» показываются сразу при открытии.
			call_deferred("_maybe_show_menu_dialogue")

func _maybe_show_menu_dialogue() -> void:
	var dialogue_lines: Array = Global.take_menu_dialogues("collection")
	if dialogue_lines.is_empty():
		return
	MenuDialogueOverlay.show_over(self, dialogue_lines)

func _refresh_screen_theme() -> void:
			# v24: перекраска экрана при переключении светлой/тёмной темы.
			ThemeManager.apply(self)

func _start_initial_grid_build() -> void:
			await get_tree().process_frame
			if not is_inside_tree():
				return
			# Preload opponent cards before the larger player catalogue. This keeps
			# the enemy tab available even while the player collection is still loading.
			await _refresh_grid_for_tab(1, true, false)
			if not is_inside_tree():
				return
			await _refresh_grid_for_tab(0, true, false)

func _make_grid_page(title_text: String, grid: HFlowContainer) -> Control:
			var page := VBoxContainer.new()
			page.name = title_text
			page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			page.size_flags_vertical = Control.SIZE_EXPAND_FILL
			page.add_theme_constant_override("separation", 10)
			# v70: подпись «КАРТЫ ИГРОКА»/«КАРТЫ ПРОТИВНИКА» НАД СЕТКОЙ убрана —
			# название вкладки и так говорит, что на странице.
			var scroll := ScrollContainer.new()
			scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
			scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
			page.add_child(scroll)
			# v71: ВЕРТИКАЛЬНЫЙ ОТСТУП плиток от границы зоны карт (сверху и снизу).
			var grid_margin := MarginContainer.new()
			grid_margin.add_theme_constant_override("margin_top", 12)
			grid_margin.add_theme_constant_override("margin_bottom", 12)
			grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			scroll.add_child(grid_margin)
			grid_margin.add_child(grid)
			return page

func _make_card_grid() -> HFlowContainer:
			var grid := HFlowContainer.new()
			# Individual card widgets are content, not independent screen-layout controls.
			# Excluding this subtree keeps the interface editor registry compact.
			grid.set_meta("ui_editor_ignore", true)
			grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			# v61: отступы чуть больше — карты крупнее (240px) и заметнее.
			grid.add_theme_constant_override("h_separation", 14)
			grid.add_theme_constant_override("v_separation", 18)
			return grid

func _build_info_panel(parent: Control) -> void:
			info_panel = PanelContainer.new()
			info_panel.custom_minimum_size = Vector2(390, 0)
			info_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
			parent.add_child(info_panel)
			var margin := MarginContainer.new()
			for side in ["left", "top", "right", "bottom"]:
				margin.add_theme_constant_override("margin_" + side, 18)
			info_panel.add_child(margin)
			var scroll := ScrollContainer.new()
			scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
			scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
			margin.add_child(scroll)
			info_content = VBoxContainer.new()
			info_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			info_content.add_theme_constant_override("separation", 12)
			scroll.add_child(info_content)
			var preview_heading := Label.new()
			preview_heading.text = LocX.t("preview")
			preview_heading.add_theme_font_size_override("font_size", 16)
			preview_heading.add_theme_color_override("font_color", Color(0.78, 0.78, 0.78))
			info_content.add_child(preview_heading)
			preview_card_container = Control.new()
			preview_card_container.custom_minimum_size = Vector2(270, 380)
			preview_card_container.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			info_content.add_child(preview_card_container)
			lbl_title = Label.new()
			lbl_title.text = LocX.t("lib_choose_card")
			lbl_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lbl_title.add_theme_font_size_override("font_size", 24)
			lbl_title.add_theme_color_override("font_color", Color.WHITE)
			info_content.add_child(lbl_title)
			lbl_stats = Label.new()
			lbl_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			lbl_stats.add_theme_font_size_override("font_size", 16)
			lbl_stats.add_theme_color_override("font_color", Color.WHITE)
			info_content.add_child(lbl_stats)
			lbl_progress = Label.new()
			lbl_progress.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			lbl_progress.add_theme_color_override("font_color", Color(0.78, 0.78, 0.78))
			info_content.add_child(lbl_progress)
			progress_bar = ProgressBar.new()
			progress_bar.min_value = 0
			progress_bar.max_value = 100
			progress_bar.custom_minimum_size.y = 12
			progress_bar.show_percentage = false
			info_content.add_child(progress_bar)
			lbl_desc = Label.new()
			lbl_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			# v50: описание и перки на панели информации читаются в ОБОИХ темах:
			# цвет приглушённого текста управляется темой (tm_text_managed).
			UiStyle.style_muted(lbl_desc, 14)
			lbl_desc.set_meta("tm_text_managed", true)
			info_content.add_child(lbl_desc)
			edit_btn = Button.new()
			edit_btn.text = LocX.t("edit_card")
			edit_btn.custom_minimum_size.y = 44
			edit_btn.visible = false
			edit_btn.pressed.connect(_on_edit_pressed)
			info_content.add_child(edit_btn)
			# v29: просмотр ВСЕХ обложек карты (уровни 1-3) прямо в коллекции.
			covers_toggle = Button.new()
			covers_toggle.text = LocX.t("all_card_covers")
			covers_toggle.custom_minimum_size.y = 44
			covers_toggle.visible = false
			# v45: РАСКЛАДКА «КАРТА СЛЕВА — СПИСОК ОБЛОЖЕК СПРАВА». Включение списка
			# перестраивает верх панели: карта остаётся слева по центру, обложки —
			# в прокручиваемой колонке справа; клик по обложке переключает обложку
			# предпросмотра (выбор), наведение — временный предпросмотр.
			covers_toggle.pressed.connect(func() -> void:
				if is_instance_valid(covers_scroll):
					covers_scroll.visible = not covers_scroll.visible
					if covers_scroll.visible:
						_refresh_covers_section()
			)
			info_content.add_child(covers_toggle)
			# v44: кнопка обложек — НАД предпросмотром карты.
			info_content.move_child(covers_toggle, 1)
			# v45: сплит «карта / обложки» вместо прежней вертикальной секции внизу.
			covers_split = HBoxContainer.new()
			covers_split.add_theme_constant_override("separation", 14)
			covers_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			covers_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
			info_content.add_child(covers_split)
			info_content.move_child(covers_split, 2)
			covers_left_box = VBoxContainer.new()
			covers_left_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			covers_left_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
			covers_left_box.alignment = BoxContainer.ALIGNMENT_CENTER
			covers_left_box.add_theme_constant_override("separation", 12)
			covers_split.add_child(covers_left_box)
			# Карта переезжает ВНУТРЬ сплита (левая колонка); при выключенном списке
			# обложек левая колонка занимает всю ширину — вид как раньше.
			# v47: контейнер уже лежит в info_content (добавлен выше) — сначала
			# СНИМАЕМ его со старого родителя, иначе add_child падает с ошибкой
			# «already has a parent» и вся панель предпросмотра ломается.
			if preview_card_container.get_parent() != null:
				preview_card_container.get_parent().remove_child(preview_card_container)
			covers_left_box.add_child(preview_card_container)
			covers_scroll = ScrollContainer.new()
			covers_scroll.custom_minimum_size = Vector2(320, 0)
			covers_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			covers_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
			covers_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
			covers_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
			covers_scroll.visible = false
			covers_split.add_child(covers_scroll)
			covers_section = VBoxContainer.new()
			covers_section.add_theme_constant_override("separation", 8)
			covers_section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			covers_scroll.add_child(covers_section)
			covers_box = HFlowContainer.new()
			covers_box.add_theme_constant_override("h_separation", 8)
			covers_box.add_theme_constant_override("v_separation", 8)
			covers_section.add_child(covers_box)
			covers_note = Label.new()
			covers_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			UiStyle.style_muted(covers_note, 12)
			covers_section.add_child(covers_note)

func _matches_search(data: CardData) -> bool:
			if data == null:
				return false
			var query := search_input.text.strip_edges().to_lower() if is_instance_valid(search_input) else ""
			if query.is_empty():
				return true
			# v50: поиск работает и по локализованному названию/описанию.
			return (data.title.to_lower().contains(query)
				or LocX.t(data.title).to_lower().contains(query)
				or data.description.to_lower().contains(query)
				or LocX.t(data.description).to_lower().contains(query))

func _on_search_changed(_value: String) -> void:
			_refresh_card_grids()

func _on_library_tab_changed(tab_index: int) -> void:
			_refresh_grid_for_tab(tab_index, false, false)

func _get_grid_for_tab(tab_index: int) -> HFlowContainer:
			match tab_index:
				0:
					return player_grid
				1:
					return enemy_grid
			return null

func _refresh_card_grids() -> void:
			_refresh_active_grid(true, true)

func _on_editor_closed() -> void:
			# Списки не пересобираются с нуля: обновляется ТОЛЬКО изменённая карта.
			var edited_key := ""
			if selected_card_data != null:
				edited_key = selected_card_data.get_progress_key()
			_player_catalog_cache.clear()
			_enemy_catalog_cache.clear()
			_clear_selection_details()
			if edited_key.is_empty():
				return
			var updated := _find_card_by_key(edited_key)
			if updated == null:
				# Карту удалили из каталога — нужна полная пересборка.
				for index in range(_grid_built.size()):
					_grid_built[index] = false
				_refresh_active_grid(true, true)
				return
			var replaced_any := false
			for tab_index in range(2):
				if _grid_built[tab_index]:
					if _replace_tile_for_key(_get_grid_for_tab(tab_index), updated, tab_index == 1):
						replaced_any = true
			if not replaced_any:
				# Карты ещё не было в списках (создана в редакторе) — пересборка.
				for index in range(_grid_built.size()):
					_grid_built[index] = false
				_refresh_active_grid(true, true)
			else:
				var active_grid := _get_grid_for_tab(library_tabs.current_tab)
				if is_instance_valid(active_grid):
					_apply_search_filter(active_grid, search_input.text.strip_edges().to_lower() if is_instance_valid(search_input) else "")

func _find_card_by_key(key: String) -> CardData:
			if key.is_empty():
				return null
			var player_cards: Array[CardData] = CardDatabase.get_player_cards(true)
			for card_data in player_cards:
				if card_data != null and card_data.get_progress_key() == key:
					return card_data
			for card_data in CardDatabase.get_enemy_cards(true):
				if card_data != null and card_data.get_progress_key() == key:
					return card_data
			return null

func _replace_tile_for_key(grid: HFlowContainer, data: CardData, is_enemy: bool) -> bool:
			if not is_instance_valid(grid) or data == null:
				return false
			var key := data.get_progress_key()
			for index in range(grid.get_child_count()):
				var child := grid.get_child(index)
				if child is Control and child.has_meta("card_key") and str(child.get_meta("card_key")) == key:
					var replacement := _make_library_tile(data, is_enemy)
					var was_visible := (child as Control).visible
					grid.remove_child(child)
					child.queue_free()
					grid.add_child(replacement)
					grid.move_child(replacement, index)
					replacement.visible = was_visible
					return true
			return false

func _refresh_active_grid(force: bool = false, reset_selection: bool = false) -> void:
			if not is_instance_valid(library_tabs):
				return
			_refresh_grid_for_tab(library_tabs.current_tab, force, reset_selection)

func _refresh_grid_for_tab(tab_index: int, force: bool = false, reset_selection: bool = false) -> void:
			if tab_index < 0 or tab_index > 1:
				return
			var grid := _get_grid_for_tab(tab_index)
			if not is_instance_valid(grid):
				return
			var search_term := search_input.text.strip_edges().to_lower() if is_instance_valid(search_input) else ""
			if _grid_built[tab_index] and not force:
				# Карточки уже построены: при поиске/переключении вкладки только
				# скрываем или показываем готовые плитки. Это в разы быстрее
				# пересоздания дерева контролов на каждый ввод символа.
				_apply_search_filter(grid, search_term)
				_grid_search_terms[tab_index] = search_term
				return

			# Each tab has its own generation counter. Switching tabs must not cancel
			# another tab's async card load, otherwise the enemy collection could remain
			# empty after a quick tab switch.
			_grid_build_generation[tab_index] += 1
			var generation := _grid_build_generation[tab_index]
			_grid_built[tab_index] = false
			# v193: сетка больше НЕ очищается целиком и без надписи «Загрузка карт...» внутри
			# неё: ленивая сборка (Scripts/CardCatalogGrid.gd) ставит за один кадр заглушки
			# ФИНАЛЬНОГО размера, настоящие Card собирает по бюджету кадра, а плитки с той же
			# сигнатурой контента при пересборке остаются на месте (без free() дерева).
			if reset_selection and is_instance_valid(library_tabs) and library_tabs.current_tab == tab_index:
				_clear_selection_details()

			var source_cards: Array[CardData] = []
			if tab_index == 1:
				if _enemy_catalog_cache.is_empty():
					# v81: СПЕЦИАЛЬНЫЕ карты в коллекции НЕ отображаются.
					_enemy_catalog_cache = CardDatabase.get_enemy_cards(false)
				source_cards = _enemy_catalog_cache
			else:
				if _player_catalog_cache.is_empty():
					# v81: СПЕЦИАЛЬНЫЕ карты в коллекции НЕ отображаются.
					_player_catalog_cache = CardDatabase.get_player_cards(false)
				source_cards = _player_catalog_cache.duplicate()
				source_cards.sort_custom(func(a: CardData, b: CardData) -> bool:
					var a_owned := Global.is_card_owned(a)
					var b_owned := Global.is_card_owned(b)
					if a_owned != b_owned:
						return a_owned
					return LocX.t(a.title).naturalcasecmp_to(LocX.t(b.title)) < 0
				)

			if not is_instance_valid(self) or generation != _grid_build_generation[tab_index]:
				return
			var build_stub := func(data: CardData) -> Control:
				# Заглушка размером с плитку коллекции: панель карты + те же подписи, что и в
				# _make_library_tile (имя, редкость/копии/фрагменты, уровень/опыт, полоска).
				var enemy_tile := tab_index == 1
				var stub := PanelContainer.new()
				var stub_style := ThemeManager.panel_style(10)
				stub_style.set_meta("tm_managed", true)
				stub.add_theme_stylebox_override("panel", stub_style)
				stub.custom_minimum_size = Vector2(CARD_TILE_WIDTH, 0)
				stub.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				# Текст для быстрого поиска — как у настоящей плитки (фильтр без пересоздания).
				stub.set_meta("search_text", (str(data.title) + " " + str(data.description)).to_lower())
				var stub_box := VBoxContainer.new()
				stub_box.add_theme_constant_override("separation", 4)
				stub.add_child(stub_box)
				var owned := Global.get_owned_card_count(data)
				var fragments := Global.get_card_fragment_count(data)
				var card_panel := CardCatalogGridScript.make_card_panel(Card.CARD_SIZE)
				# v20: неполученная карта без фрагментов — ТЁМНЫЙ силуэт (как у настоящей плитки).
				if not enemy_tile and owned <= 0 and fragments <= 0:
					card_panel.modulate = Color(0.30, 0.30, 0.34)
				stub_box.add_child(card_panel)
				var name_label := Label.new()
				name_label.text = LocX.t(data.title)
				name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				stub_box.add_child(name_label)
				if not enemy_tile:
					var ownership_label := Label.new()
					ownership_label.text = LocX.t("s_copies_d_fragments_d_2") % [Global.get_rarity_name(data.rarity), owned, fragments]
					ownership_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					ownership_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					ownership_label.custom_minimum_size.x = CARD_TILE_WIDTH - 8.0
					ownership_label.add_theme_font_size_override("font_size", 11)
					ownership_label.add_theme_color_override("font_color", UiStyle.rarity_color(data.rarity))
					stub_box.add_child(ownership_label)
					var progress: Dictionary = Global.get_card_progress(data)
					var progress_label := Label.new()
					progress_label.text = LocX.t("level_d_d_xp_2") % [int(progress.get("level", 1)), int(progress.get("xp", 0))]
					progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					progress_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					progress_label.custom_minimum_size.x = CARD_TILE_WIDTH - 8.0
					progress_label.add_theme_font_size_override("font_size", 12)
					stub_box.add_child(progress_label)
					# v32: у НЕполученной карты полоска уровня/опыта почти невидима.
					if owned <= 0:
						progress_label.modulate = Color(1.0, 1.0, 1.0, 0.15)
					var track_stub := Control.new()
					track_stub.custom_minimum_size.y = 8
					stub_box.add_child(track_stub)
				return stub
			var build_tile := func(data: CardData) -> Control:
				return _make_library_tile(data, tab_index == 1)
			var tile_signature := func(data: CardData) -> String:
				var progress: Dictionary = Global.get_card_progress(data)
				return "%s|%s|%d|%d|%d|%d|%s|%s" % [data.get_progress_key(), "1" if tab_index == 1 else "0", Global.get_owned_card_count(data), Global.get_card_fragment_count(data), int(progress.get("level", 1)), int(progress.get("xp", 0)), str(progress.get("progress", 0.0)), Global.get_rarity_name(data.rarity)]
			var listed_cards: Array[CardData] = []
			for data in source_cards:
				if not _matches_search(data):
					continue
				listed_cards.append(data)
			CardCatalogGridScript.populate(grid, listed_cards, build_stub, build_tile, tile_signature)
			_add_empty_state(grid, tab_index)
			_grid_built[tab_index] = true
			_grid_search_terms[tab_index] = search_term

func _apply_search_filter(grid: HFlowContainer, search_term: String) -> int:
			# Показывает только плитки, чей текст содержит поисковый запрос.
			var visible_count := 0
			for child in grid.get_children():
				var tile := child as Control
				if tile == null or not tile.has_meta("search_text"):
					continue
				var matches := search_term.is_empty() or str(tile.get_meta("search_text")).contains(search_term)
				tile.visible = matches
				if matches:
					visible_count += 1
			return visible_count

func _clear_selection_details() -> void:
			selected_card_data = null
			if is_instance_valid(edit_btn):
				edit_btn.visible = false
			if is_instance_valid(lbl_title):
				lbl_title.text = LocX.t("lib_choose_card")
			if is_instance_valid(lbl_stats):
				lbl_stats.text = ""
			if is_instance_valid(lbl_progress):
				lbl_progress.text = ""
			if is_instance_valid(lbl_desc):
				lbl_desc.text = ""
			if is_instance_valid(progress_bar):
				progress_bar.value = 0
			if is_instance_valid(preview_card_container):
				for child in preview_card_container.get_children():
					child.queue_free()

func _clear_grid(grid: HFlowContainer) -> void:
			for child in grid.get_children():
				grid.remove_child(child)
				child.queue_free()

func _add_empty_state(grid: HFlowContainer, tab_index: int = -1) -> void:
			if grid.get_child_count() > 0:
				return
			var empty_label := Label.new()
			if tab_index == 1:
				empty_label.text = LocX.t("no_enemy_cards_found_ncreate_a_card_in_the_card_editor_and_enabl")
			else:
				empty_label.text = LocX.t("no_cards_found")
			empty_label.add_theme_color_override("font_color", Color(0.65, 0.65, 0.65))
			empty_label.custom_minimum_size = Vector2(250, 60)
			empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			grid.add_child(empty_label)

func _add_library_card(grid: HFlowContainer, data: CardData, is_enemy: bool) -> void:
			grid.add_child(_make_library_tile(data, is_enemy))

func _make_library_tile(data: CardData, is_enemy: bool) -> PanelContainer:
			var tile := PanelContainer.new()
			# v29: подложка плитки строится из ПАЛИТРЫ текущей темы (метка
			# tm_managed) — раньше плитки получали тёмный стиль UiStyle и
			# не менялись вместе с темой, пока их не пересоздадут.
			var tile_style := ThemeManager.panel_style(10)
			tile_style.set_meta("tm_managed", true)
			tile.add_theme_stylebox_override("panel", tile_style)
			tile.custom_minimum_size = Vector2(CARD_TILE_WIDTH, 0)
			# v61: ЯВНО запрещаем плитке растягиваться на всю строку. Если плитке
			# случайно дать SIZE_EXPAND_FILL, каждая плитка занимает ЦЕЛЫЙ ряд
			# и коллекция схлопывается «в один столбик». Плитка всегда держит
			# свою ширину CARD_TILE_WIDTH, а ряд заполняется несколькими плитками
			# с отступами по краям зоны и между картами.
			tile.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
			tile.set_meta("card_key", data.get_progress_key())
			var box := VBoxContainer.new()
			box.add_theme_constant_override("separation", 4)
			tile.add_child(box)
			var card := Card.new()
			card.hide_price_and_energy = true
			# v81: в коллекции — СТАНДАРТНАЯ обложка ПЕРВОГО уровня (не выбранная
			# игроком и не уровневая 2/3).
			card.standard_level1_cover = true
			# v50: в КАТАЛОГЕ подсказки перков/описания при наведении выключены —
			# текст перка показывается только на большой карте в ПРЕДПРОСМОТРЕ.
			card.setup(data, true, false, is_enemy)
			# v188: плитка коллекции — декоративная: не слушает кадры, физику и ввод.
			card.set_process(false)
			card.set_physics_process(false)
			card.set_process_input(false)
			card.is_on_board = true
			# v44: в коллекции карты ПЕРЕТАСКИВАТЬ НЕЛЬЗЯ (только просмотр).
			card.set_meta("no_drag", true)
			# Карта всегда держит свой формат 200x280: контейнер не растягивает её
			# по ширине плитки, из-за чего изображение «уезжало» в сторону.
			card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
			var owned := Global.get_owned_card_count(data)
			var fragments := Global.get_card_fragment_count(data)
			# v20: неполученная карта со фрагментами — ТЁМНАЯ со светлыми полосами
			# имеющихся фрагментов; без фрагментов — тёмный силуэт. Полученная —
			# целая и яркая. Карты противника не затемняются.
			if not is_enemy:
				FragmentsFXScript.apply_ownership_shading(card, owned, fragments)
				# v32: шкала опыта на карте — только у полученных карт.
				if is_instance_valid(card.xp_bar):
					card.xp_bar.visible = owned > 0
			card.tooltip_text = "" if (owned > 0 or is_enemy) else LocX.t("no_card_received")
			card.pressed.connect(_on_card_clicked)
			# Текст для быстрого поиска: плитка фильтруется без пересоздания.
			tile.set_meta("search_text", (str(data.title) + " " + str(data.description)).to_lower())
			tile.set_meta("card_visual", card)
			box.add_child(card)
			var name_label := Label.new()
			name_label.text = LocX.t(data.title)
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			box.add_child(name_label)
			if not is_enemy:
				var ownership_label := Label.new()
				ownership_label.text = LocX.t("s_copies_d_fragments_d_2") % [Global.get_rarity_name(data.rarity), owned, fragments]
				ownership_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				# v61: перенос по словам — длинная строка редкости/копий не может
				# раздуть минимальную ширину плитки (причина «одного столбика»):
				# у HFlowContainer ширина ряда зависит от ширины самой широкой плитки.
				ownership_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				ownership_label.custom_minimum_size.x = CARD_TILE_WIDTH - 8.0
				ownership_label.add_theme_font_size_override("font_size", 11)
				ownership_label.add_theme_color_override("font_color", UiStyle.rarity_color(data.rarity))
				box.add_child(ownership_label)
				var progress: Dictionary = Global.get_card_progress(data)
				var level := int(progress.get("level", 1))
				var xp := int(progress.get("xp", 0))
				var progress_label := Label.new()
				progress_label.text = LocX.t("level_d_d_xp_2") % [level, xp]
				progress_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				progress_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				progress_label.custom_minimum_size.x = CARD_TILE_WIDTH - 8.0
				progress_label.add_theme_font_size_override("font_size", 12)
				box.add_child(progress_label)
				var progress_track := ProgressBar.new()
				progress_track.min_value = 0
				progress_track.max_value = 100
				progress_track.value = float(progress.get("progress", 0.0)) * 100.0
				progress_track.show_percentage = false
				progress_track.custom_minimum_size.y = 8
				box.add_child(progress_track)
				# v32: у НЕполученной карты полоска уровня/опыта почти невидима.
				if owned <= 0:
					progress_label.modulate = Color(1.0, 1.0, 1.0, 0.15)
					progress_track.modulate = Color(1.0, 1.0, 1.0, 0.15)
				# Ссылки для разностного обновления плитки без пересборки списка.
				tile.set_meta("ownership_label", ownership_label)
				tile.set_meta("progress_label", progress_label)
				tile.set_meta("progress_track", progress_track)
			return tile

func _on_progress_changed(card_id: String, _level: int) -> void:
			# Обновляется только плитка изменившейся карты (уровень/опыт).
			if not is_instance_valid(player_grid) or not _grid_built[0]:
				return
			var data: CardData = null
			for card_data in _player_catalog_cache:
				if card_data != null and card_data.get_progress_key() == card_id:
					data = card_data
					break
			if data == null:
				return
			var grid := _get_grid_for_tab(0)
			for child in grid.get_children():
				if child is Control and child.has_meta("card_key") and str(child.get_meta("card_key")) == card_id:
					var tile := child as Control
					var progress: Dictionary = Global.get_card_progress(data)
					var progress_label: Label = tile.get_meta("progress_label")
					if is_instance_valid(progress_label):
						progress_label.text = LocX.t("level_d_d_xp_2") % [int(progress.get("level", 1)), int(progress.get("xp", 0))]
					var progress_track: ProgressBar = tile.get_meta("progress_track")
					if is_instance_valid(progress_track):
						progress_track.value = float(progress.get("progress", 0.0)) * 100.0
					return

func _on_inventory_changed(card_id: String) -> void:
			# Точечное обновление коллекции: меняется только плитка этой карты
			# (владение, фрагменты, затемнение) и её место в сортировке
			# «свои карты — первыми». Сам список не пересобирается.
			if not is_instance_valid(player_grid) or not _grid_built[0]:
				return
			var data: CardData = null
			for card_data in _player_catalog_cache:
				if card_data != null and card_data.get_progress_key() == card_id:
					data = card_data
					break
			if data == null:
				return
			var grid := _get_grid_for_tab(0)
			for child in grid.get_children():
				if child is Control and child.has_meta("card_key") and str(child.get_meta("card_key")) == card_id:
					_refresh_library_tile_ownership(child as Control, data)
					_resort_player_grid()
					return

func _refresh_library_tile_ownership(tile: Control, data: CardData) -> void:
			var owned := Global.get_owned_card_count(data)
			var fragments := Global.get_card_fragment_count(data)
			var ownership_label: Label = tile.get_meta("ownership_label")
			if is_instance_valid(ownership_label):
				ownership_label.text = LocX.t("s_copies_d_fragments_d_2") % [Global.get_rarity_name(data.rarity), owned, fragments]
			# v20: обновляем затемнение/полосы фрагментов у визуала плитки.
			var card_visual: Variant = tile.get_meta("card_visual")
			if card_visual is Card and is_instance_valid(card_visual):
				FragmentsFXScript.apply_ownership_shading(card_visual as Card, owned, fragments)
				# v32: шкала опыта на лицевой стороне — только у полученных карт.
				var visual_card := card_visual as Card
				if is_instance_valid(visual_card.xp_bar):
					visual_card.xp_bar.visible = owned > 0
			var progress: Dictionary = Global.get_card_progress(data)
			var progress_label: Label = tile.get_meta("progress_label")
			if is_instance_valid(progress_label):
				progress_label.text = LocX.t("level_d_d_xp_2") % [int(progress.get("level", 1)), int(progress.get("xp", 0))]
				# v32: полоска прогресса почти невидима у неполученной карты.
				progress_label.modulate = Color(1.0, 1.0, 1.0, 0.15 if owned <= 0 else 1.0)
				var progress_track_refresh: ProgressBar = tile.get_meta("progress_track")
				if is_instance_valid(progress_track_refresh):
					progress_track_refresh.modulate = Color(1.0, 1.0, 1.0, 0.15 if owned <= 0 else 1.0)
			var progress_track: ProgressBar = tile.get_meta("progress_track")
			if is_instance_valid(progress_track):
				progress_track.value = float(progress.get("progress", 0.0)) * 100.0
			# Состояние карты: всегда целая и яркая; о владении говорит подпись.
			var card: Variant = tile.get_meta("card_visual", null)
			if not (card is Card and is_instance_valid(card)):
				return
			card.modulate = Color.WHITE
			card.tooltip_text = "" if owned > 0 else LocX.t("no_card_received")

func _resort_player_grid() -> void:
			# Перекладывает существующие плитки по порядку «свои — первыми»
			# (только move_child, без пересоздания).
			var grid := _get_grid_for_tab(0)
			if not is_instance_valid(grid):
				return
			var sorted_catalog := _player_catalog_cache.duplicate()
			sorted_catalog.sort_custom(func(a: CardData, b: CardData) -> bool:
				var a_owned := Global.is_card_owned(a)
				var b_owned := Global.is_card_owned(b)
				if a_owned != b_owned:
					return a_owned
				return LocX.t(a.title).naturalcasecmp_to(LocX.t(b.title)) < 0
			)
			var index := 0
			for data in sorted_catalog:
				var card_data := data as CardData
				if card_data == null:
					continue
				var key := card_data.get_progress_key()
				for child_index in range(grid.get_child_count()):
					var child := grid.get_child(child_index)
					if child is Control and child.has_meta("card_key") and str(child.get_meta("card_key")) == key:
						grid.move_child(child, index)
						index += 1
						break

func _on_card_clicked(card: Card) -> void:
			if not is_instance_valid(card):
				return
			var data: CardData = card.source_data if card.source_data != null else card.data
			if data == null:
				return
			selected_card_data = data
			edit_btn.visible = true
			# v29: кнопка обложек активна для карт игрока (у противника папки обложек
			# не заданы).
			if is_instance_valid(covers_toggle):
				covers_toggle.visible = data.defense <= 0
				# v45: список обложек прячется целиком (правая колонка сплита).
				if is_instance_valid(covers_scroll):
					covers_scroll.visible = false
			for child in preview_card_container.get_children():
				child.queue_free()
			var is_enemy := data.defense > 0
			var preview := Card.new()
			preview.hide_price_and_energy = true
			# v81: большой предпросмотр — ТОЖЕ стандартная обложка первого уровня.
			preview.standard_level1_cover = true
			preview.setup(data, true, true, is_enemy)
			preview.is_on_board = true
			preview.pivot_offset = Vector2.ZERO
			preview.scale = Vector2(1.3, 1.3)
			preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
			preview_card_container.add_child(preview)
			preview_card = preview
			lbl_title.text = LocX.t(data.title)
			lbl_stats.text = _format_stats(data)
			var description_text := LocX.t(data.description)
			if not data.card_traits.is_empty():
				description_text += LocX.t("n_nperks_n")
# v152: скрытые параметры (MILF/TEEN/CURVY/PETITE) в списке перков НЕ
				# выводятся — «скрытый» он и скрыт, наличие перка не раскрываем.
				for trait_id in data.card_traits:
					if CardData.HIDDEN_PARAM_TRAITS.has(int(trait_id)):
							continue
					description_text += "• " + LocX.trait_info(int(trait_id)) + "\n"
			lbl_desc.text = description_text
			if not is_enemy:
				# Владение и прогресс показываются в существующих подписях — без
				# добавления новых лейблов (раньше они накапливались при каждом клике).
				lbl_stats.text += LocX.t("n_s_copies_d_fragments_d") % [Global.get_rarity_name(data.rarity), Global.get_owned_card_count(data), Global.get_card_fragment_count(data)]
				var progress: Dictionary = Global.get_card_progress(data)
				var level := int(progress.get("level", 1))
				var xp := int(progress.get("xp", 0))
				lbl_progress.text = LocX.t("level_d_xp_d") % [level, xp]
				progress_bar.value = float(progress.get("progress", 0.0)) * 100.0
			else:
				lbl_progress.text = LocX.t("enemy_card")
				progress_bar.value = 0

# --- v29: просмотр всех обложек карты ---------------------------------------
func _refresh_covers_section() -> void:
			if not is_instance_valid(covers_box) or not is_instance_valid(covers_note) or selected_card_data == null:
				return
			for child in covers_box.get_children():
				child.queue_free()
			var cover_directory := CardDatabase.get_card_cover_directory(selected_card_data)
			var folder_names := CardDatabase.get_card_cover_folder_names(selected_card_data)
			var expected_folder := folder_names[0] if not folder_names.is_empty() else LocX.t("card_name")
			var any_cover := false
			if not cover_directory.is_empty():
				for level in range(1, 4):
					var level_paths: Array[String] = CardDatabase.get_card_level_cover_paths(selected_card_data, level)
					if level_paths.is_empty():
						continue
					for cover_path in level_paths:
						any_cover = true
						covers_box.add_child(_make_cover_thumbnail(cover_path, level))
			if any_cover:
				covers_note.text = LocX.t("covers_folder_assets_pics_cards_s_subfolders_1_2_3") % expected_folder
			else:
				covers_note.text = LocX.t("no_covers_found_put_images_into_assets_pics_cards_s_subfolders_1") % expected_folder

func _make_cover_thumbnail(cover_path: String, level: int) -> Button:
			var cover_button := Button.new()
			cover_button.custom_minimum_size = Vector2(104.0, 146.0)
			cover_button.tooltip_text = LocX.t("level_d_s") % [level, cover_path.get_file()]
			var cover_texture := CardDatabase.load_cover_texture(cover_path)
			if cover_texture != null:
				cover_button.icon = cover_texture
				cover_button.expand_icon = true
			else:
				cover_button.text = cover_path.get_file()
			var style := ThemeManager.panel_style(6)
			style.set_meta("tm_managed", true)
			style.content_margin_left = 4.0
			style.content_margin_right = 4.0
			style.content_margin_top = 4.0
			style.content_margin_bottom = 4.0
			cover_button.add_theme_stylebox_override("normal", style)
			cover_button.add_theme_stylebox_override("hover", style)
			cover_button.add_theme_stylebox_override("pressed", style)
			cover_button.add_theme_stylebox_override("focus", style)
			# v44: наведение — обложка показывается в предпросмотре; курсор ушёл —
			# предпросмотр возвращается к стандартной обложке; клик — выбор/сброс.
			cover_button.mouse_entered.connect(_preview_library_cover.bind(cover_path))
			cover_button.mouse_exited.connect(_preview_library_cover.bind(""))
			cover_button.pressed.connect(_on_library_cover_selected.bind(cover_path))
			if Global.get_selected_card_cover(selected_card_data) == cover_path:
				cover_button.add_theme_stylebox_override("normal", _selected_cover_style())
			return cover_button

func _selected_cover_style() -> StyleBox:
			# v44: рамка ВЫБРАННОЙ обложки.
			var sel := ThemeManager.panel_style(6)
			sel.set_meta("tm_managed", true)
			sel.content_margin_left = 4.0
			sel.content_margin_right = 4.0
			sel.content_margin_top = 4.0
			sel.content_margin_bottom = 4.0
			sel.border_color = Color(0.93, 0.72, 0.20)
			sel.set_border_width_all(2)
			return sel

func _preview_library_cover(cover_path: String) -> void:
			# v44: временная подмена обложки в предпросмотре; "" — стандартная.
			if not is_instance_valid(preview_card) or selected_card_data == null:
					return
			# v83: картинки карт скрыты (Ctrl+Shift+B) — предпросмотр показывает заглушку.
			if Global.card_art_hidden:
					preview_card._update_card_art()
					return
			if cover_path.is_empty():
					preview_card._update_card_art()
					return
			var texture := CardDatabase.load_cover_texture(cover_path)
			if texture == null:
					return
			preview_card.art_texture_rect.texture = texture

func _on_library_cover_selected(cover_path: String) -> void:
			# v44: клик выбирает обложку; повторный клик СНЯТ выбор — предпросмотр
			# и карта возвращаются к стандартной обложке.
			if selected_card_data == null:
					return
			if Global.get_selected_card_cover(selected_card_data) == cover_path:
					Global.clear_selected_card_cover(selected_card_data)
			else:
					Global.set_selected_card_cover(selected_card_data, cover_path)
			_refresh_covers_section()
			if is_instance_valid(preview_card):
					preview_card._update_card_art()

func _format_stats(data: CardData) -> String:
			# v61: защита от «not all arguments converted during string formatting».
			# Если ключ локализации потерян и LocX.t() вернул сам ключ (без
			# подстановок %d), форматирование всё равно не упадёт — используется
			# запасной встроенный формат.
			if data.defense > 0:
				var single := LocX.t("attack_d_nhealth_d_nprice_d_g")
				var single_args: Array = [data.attack, data.defense, data.price]
				if _can_format(single, single_args.size()):
					return single % single_args
				return "АТАКА  %d\nЗДОРОВЬЕ  %d\nЦЕНА  %dG" % single_args
			var triple := LocX.t("ataka_d_nzaschita_d_d_d_ntsena_d_g")
			var triple_args: Array = [data.attack, data.def_top, data.def_front, data.def_back, data.price]
			if _can_format(triple, triple_args.size()):
				return triple % triple_args
			return "АТАКА  %d\nЗАЩИТА  %d/%d/%d\nЦЕНА  %dG" % triple_args

func _can_format(text: String, argument_count: int) -> bool:
			# v61: у формат-строки должно быть ровно нужное число плейсхолдеров %d/%s.
			var placeholder_count := 0
			var index := text.find("%")
			while index >= 0 and index < text.length() - 1:
				var next_char := text[index + 1]
				if next_char == "%" or next_char == "d" or next_char == "s":
					placeholder_count += 1
				index = text.find("%", index + 2)
			return placeholder_count == argument_count

func _on_edit_pressed() -> void:
			if selected_card_data == null:
				return
			var editor_script: Script = load("res://Scripts/CardEditor.gd") as Script
			if editor_script == null:
				push_error("Не удалось загрузить res://Scripts/CardEditor.gd")
				return
			var editor: Control = editor_script.new() as Control
			if editor == null:
				push_error("CardEditor.gd должен наследоваться от Control")
				return
			get_parent().add_child(editor)
			editor.tree_exited.connect(_on_editor_closed)
			if editor.has_method("setup_for_edit"):
				editor.call("setup_for_edit", selected_card_data)

func _close() -> void:
			closed.emit()
			queue_free()

func _unhandled_input(event: InputEvent) -> void:
			if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
				get_viewport().set_input_as_handled()
				_close()
