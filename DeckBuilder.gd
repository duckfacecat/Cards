# v180: ПРОИЗВОДИТЕЛЬНОСТЬ: сцена боя ГРУЗИТСЯ В ФОНЕ, пока игрок собирает колоду (_preload_battle_scene, как в главном меню и забеге): раньше кнопка «В БОЙ!» компилировала Battle.gd (14 тыс. строк) синхронно.
# v179: КОЛОДА МЕНЬШЕ (обычный бой и выживание — 10 карт вместо 20; лимит берётся
# из Global по режиму) + РЕЖИМ «ВЫЖИВАНИЕ»: тот же экран выбора карт, но бой
# идёт по правилам выживания (Global.battle_mode = "survival", см. Battle.gd).
# v100: обычный бой — перед боем сбрасывается миссия забега/казино: правила обычного режима восстановлены
# v93: УБРАНО МЕРЦАНИЕ ПЕРВОГО РЯДА — надпись «Загрузка карт...» вынимается из
# контейнера ДО добавления карточек: раньше queue_free() держал её в раскладке
# ещё один кадр, и она сдвигала ПЕРВЫЙ РЯД карточек вправо, потом ряд
# «выравнивался» (п.2 отзыва). Также отступы и стиль без изменений.
# v68: выбор карт перед боем — МГНОВЕННАЯ сборка одним кадром (как пикер миссии) и СЛАБОЕ затухание (0.72), причём СРАЗУ при создании плитки; ESC больше не вызывает ошибку «set_input_as_handled on null».
# v66: перед боем карты ЗАТЕНЕНЫ до выбора и становятся яркими при выборе (формат пикера миссии); отступы внутри прокрутки — при наведении карта у левого столбца больше не срезается;
# v59: ПКМ по карте — окно информации С ВИЗУАЛЬНЫМ ВЫБОРОМ КОПИЙ (как в пикере миссии): все копии показаны КАРТАМИ со СВОИМ уровнем/опытом/обложкой, бой пойдёт той копией, на которую кликнули (выбор по UID, deck_card_copy_uids), кнопка «ВЕРНУТЬ ГЛАВНУЮ» сбрасывает замену; плитка в списке сразу показывает выбранную копию; v58: ПКМ по карте — подробная информация; ESC закрывает информацию и возвращает в меню.
extends Control
## Выбор карт для битвы — горизонтальная раскладка в стиле референса
## «BLACKEDstone»: шапка с названием и бюджетом, слева — все ваши карты,
## справа — узкая колонка собранной колоды с кнопками «ОЧИСТИТЬ» и «В БОЙ!».
## Функционал прежнего экрана сохранён: клик по карте добавляет её в колоду
## (одна копия в бой), клик по мини-копии убирает её, лимит колоды — 20 карт.

var selected_deck: Array[CardData] = []
# v179: лимит колоды — по режиму (Global.STANDARD_BATTLE / SURVIVAL_BATTLE);
# ставится в _ready (по умолчанию 10 — обычный бой).
var max_deck_size := 10
# v179: режим, для которого собирается колода (ставится MainMenu.gd перед открытием экрана).
var _battle_mode: String = "standard"
var selected_box: HFlowContainer
var count_lbl: Label
var available_cards: Array[Card] = []
var selected_card_ids: Dictionary = {}
var available_cards_grid: HFlowContainer
var card_loading_label: Label
var start_button: Button
var _card_load_generation: int = 0
var _cards_loaded := false
# v58: слой окна информации о карте (ПКМ).
var _info_layer: Control = null
# v59: выбранная копия для боя (по UID) — как в пикере миссии.
var _deck_copy_uids: Dictionary = {}
var _deck_copy_levels: Dictionary = {}

const UiStyle := preload("res://Scripts/UiStyle.gd")

func _ready() -> void:
	# v180: сцена боя грузится в фоне, пока игрок выбирает карты.
	_preload_battle_scene()
	# v179: режим и лимит колоды — из Global (ставится MainMenu.gd).
	_battle_mode = str(Global.battle_mode)
	if _battle_mode != "survival":
		_battle_mode = "standard"
	var mode_params: Dictionary = Global.SURVIVAL_BATTLE if _battle_mode == "survival" else Global.STANDARD_BATTLE
	max_deck_size = maxi(1, int(mode_params.get("deck_max", 10)))
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiStyle.make_theme()
	if not Global.card_inventory_changed.is_connected(_on_inventory_changed):
		Global.card_inventory_changed.connect(_on_inventory_changed)
	var bg := ColorRect.new()
	bg.color = UiStyle.COLOR_BG
	bg.z_index = -10
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UiStyle.add_standard_background(bg)
	add_child(bg)
	Global.register_ui_element(bg, "deck_builder.background")

	var margins := MarginContainer.new()
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margins.add_theme_constant_override("margin_" + side, 22)
	add_child(margins)
	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 12)
	margins.add_child(layout)

	# --- Шапка: назад / название / бюджет ---
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	layout.add_child(header)
	var back_btn := Button.new()
	back_btn.text = LocX.t("← В МЕНЮ")
	back_btn.custom_minimum_size = Vector2(140, 44)
	back_btn.pressed.connect(func(): get_tree().change_scene_to_file("res://MainMenu.tscn"))
	header.add_child(back_btn)
	Global.register_ui_element(back_btn, "deck_builder.back")
	var title := Label.new()
	# v179: заголовок — по режиму («ВЫБОР КАРТ ДЛЯ БИТВЫ» / «ВЫБОР КАРТ ДЛЯ ВЫЖИВАНИЯ»).
	title.text = LocX.t("battle_card_selection_survival") if _battle_mode == "survival" else LocX.t("ВЫБОР КАРТ ДЛЯ БИТВЫ")
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_heading(title, 26)
	header.add_child(title)
	Global.register_ui_element(title, "deck_builder.title")
	var budget_row := HBoxContainer.new()
	budget_row.add_theme_constant_override("separation", 6)
	header.add_child(budget_row)
	Global.register_ui_element(budget_row, "deck_builder.budget")
	# Значок B-бакса: чёрный круг с белой «B» и белым краем.
	var bucks_icon := UiStyle.make_bbucks_icon(20.0)
	bucks_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	budget_row.add_child(bucks_icon)
	count_lbl = Label.new()
	count_lbl.text = LocX.t("%d | Выбрано карт: 0 / %d") % [Global.player_bbucks, max_deck_size]
	count_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	count_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	count_lbl.add_theme_font_size_override("font_size", 15)
	budget_row.add_child(count_lbl)
	# v179: ВЫЖИВАНИЕ — короткая подсказка о правилах режима под шапкой
	# (оформление выбора карт то же, что и перед обычным боем).
	if _battle_mode == "survival":
		var survival_hint := Label.new()
		survival_hint.text = LocX.t("survival_deck_hint_d") % max_deck_size
		survival_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		survival_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UiStyle.style_muted(survival_hint, 14)
		layout.add_child(survival_hint)
		Global.register_ui_element(survival_hint, "deck_builder.survival_hint")

	# --- Горизонтальное тело: карты слева, колода справа ---
	var body := HBoxContainer.new()
	body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	body.size_flags_vertical = Control.SIZE_EXPAND_FILL
	body.add_theme_constant_override("separation", 18)
	layout.add_child(body)

	var shop_scroll := ScrollContainer.new()
	shop_scroll.name = "CardSelectionScroll"
	shop_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shop_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shop_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	shop_scroll.clip_contents = true
	body.add_child(shop_scroll)
	Global.register_ui_element(shop_scroll, "deck_builder.shop")

	available_cards_grid = HFlowContainer.new()
	available_cards_grid.name = "AvailableCardsGrid"
	available_cards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	available_cards_grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	available_cards_grid.add_theme_constant_override("h_separation", 20)
	available_cards_grid.add_theme_constant_override("v_separation", 20)
	# v66: отступы внутри прокрутки — карта при наведении растёт на 5%
	# (±5px по бокам, ±7px по высоте) и у ЛЕВОГО СТОЛБЦА срезалась краем
	# области прокрутки.
	var grid_margin := MarginContainer.new()
	grid_margin.name = "GridMargin"
	grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	grid_margin.add_theme_constant_override("margin_left", 14)
	grid_margin.add_theme_constant_override("margin_right", 14)
	grid_margin.add_theme_constant_override("margin_top", 10)
	shop_scroll.add_child(grid_margin)
	grid_margin.add_child(available_cards_grid)
	card_loading_label = Label.new()
	card_loading_label.text = LocX.t("Загрузка карт...")
	UiStyle.style_muted(card_loading_label, 14)
	available_cards_grid.add_child(card_loading_label)

	var deck_column := VBoxContainer.new()
	deck_column.custom_minimum_size.x = 320.0
	deck_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	deck_column.add_theme_constant_override("separation", 10)
	body.add_child(deck_column)
	var deck_heading := Label.new()
	deck_heading.text = LocX.t("ВАША КОЛОДА")
	UiStyle.style_heading(deck_heading, 20)
	deck_column.add_child(deck_heading)
	var selected_bg := Panel.new()
	selected_bg.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selected_bg.size_flags_vertical = Control.SIZE_EXPAND_FILL
	selected_bg.add_theme_stylebox_override("panel", UiStyle.panel_style(UiStyle.COLOR_PANEL, 16))
	deck_column.add_child(selected_bg)
	Global.register_ui_element(selected_bg, "deck_builder.selected")
	var selected_scroll := ScrollContainer.new()
	selected_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	selected_scroll.offset_left = 10
	selected_scroll.offset_right = -10
	selected_scroll.offset_top = 10
	selected_scroll.offset_bottom = -10
	selected_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	selected_bg.add_child(selected_scroll)
	selected_box = HFlowContainer.new()
	selected_box.add_theme_constant_override("h_separation", 10)
	selected_box.add_theme_constant_override("v_separation", 10)
	selected_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	selected_scroll.add_child(selected_box)

	var deck_buttons := HBoxContainer.new()
	deck_buttons.add_theme_constant_override("separation", 12)
	deck_column.add_child(deck_buttons)
	var clear_btn := Button.new()
	clear_btn.text = LocX.t("ОЧИСТИТЬ")
	clear_btn.custom_minimum_size = Vector2(120, 46)
	clear_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clear_btn.pressed.connect(_clear_deck)
	deck_buttons.add_child(clear_btn)
	Global.register_ui_element(clear_btn, "deck_builder.clear")
	start_button = Button.new()
	start_button.text = LocX.t("В БОЙ!")
	start_button.custom_minimum_size = Vector2(120, 46)
	start_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	start_button.pressed.connect(_start_battle)
	start_button.disabled = true
	deck_buttons.add_child(start_button)
	Global.register_ui_element(start_button, "deck_builder.start")

	Global.register_ui_screen(self, "deck_builder", bg)
	_update_count()
	call_deferred("_populate_available_cards")

	ThemeManager.register_refresh(_refresh_screen_theme)
	ThemeManager.apply(self)
	# v50: реплики обучения «В выборе колоды» показываются сразу при входе.
	call_deferred("_maybe_show_menu_dialogue")

func _maybe_show_menu_dialogue() -> void:
	var dialogue_lines: Array = Global.take_menu_dialogues("deck")
	if dialogue_lines.is_empty():
		return
	MenuDialogueOverlay.show_over(self, dialogue_lines)

func _refresh_screen_theme() -> void:
	# v24: перекраска экрана при переключении светлой/тёмной темы.
	ThemeManager.apply(self)

func _populate_available_cards() -> void:
	_card_load_generation += 1
	var generation := _card_load_generation
	var all_cards: Array[CardData] = CardDatabase.get_player_cards()
	if not is_inside_tree() or generation != _card_load_generation:
		return
	var card_data_list: Array[CardData] = []
	for card_data in all_cards:
		if Global.is_card_owned(card_data):
			card_data_list.append(card_data)
	if is_instance_valid(card_loading_label):
		# v93: надпись «Загрузка карт...» убирается из контейнера СРАЗУ — раньше
		# queue_free() оставал её в раскладке до конца кадра, и она ОДИН КАДР
		# сдерживала ПЕРВЫЙ РЯД карточек вправо, потом ряд «выравнивался»
		# (мерцание из отзыва №2).
		if card_loading_label.get_parent() != null:
			card_loading_label.get_parent().remove_child(card_loading_label)
		card_loading_label.queue_free()
	for index in range(card_data_list.size()):
		if not is_inside_tree() or generation != _card_load_generation:
			return
		var data := card_data_list[index]
		# Плитка: карта + имя под ней.
		var tile := VBoxContainer.new()
		tile.add_theme_constant_override("separation", 4)
		tile.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var card := Card.new()
		card.hide_price_and_energy = true
		# v20: цена на картах в выборе колоды не показывается —
		# display_price=false скрывает её во всех ветках отрисовки.
		# v58: show_tooltips=false — подсказки перков при наведении больше НЕ
		# всплывают поверх соседних карт и не мешают выбирать.
		card.setup(data, false, false)
		card.set_process(false)
		card.price_panel_background_enabled = false
		card._refresh_effects_panel()
		card.pressed.connect(_on_card_clicked)
		# v58: ПКМ по карте — ПОДРОБНАЯ ИНФОРМАЦИЯ (раньше на этом экране
		# правый клик ничего не открывал: экран собран другим скриптом).
		card.preview_show.connect(_show_deck_card_info.bind(data))
		tile.add_child(card)
		var name_label := Label.new()
		# v50: название карты локализуется через LocX (Translations/<язык>.json).
		name_label.text = LocX.t(data.title)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.add_theme_font_size_override("font_size", 13)
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tile.add_child(name_label)
		available_cards_grid.add_child(tile)
		available_cards.append(card)
		# v68: сборка ОДНИМ КАДРОМ — как в пикере миссии, который грузится мгновенно.
		# Порции «по 3 карты» растягивали загрузку на десятки кадров: плитки стояли
		# ЯРКИМИ всю загрузку и тускнели только в самом конце (_update_count после
		# последней порции).
	_cards_loaded = true
	if is_instance_valid(start_button):
		start_button.disabled = false
	_update_count()

func _on_inventory_changed(_card_id: String) -> void:
	# Владение картой изменилось (покупка/продажа/распыление в другом окне) —
	# список не пересобирается: обновляются только подсказки и подсветка.
	_update_count()

func _on_card_clicked(visual_card: Card) -> void:
	if not is_instance_valid(visual_card) or visual_card.data == null:
		return
	var card_id := CardDatabase.get_card_id(visual_card.data)
	var selected_count := int(selected_card_ids.get(card_id, 0))
	# В бой можно взять только одну копию карты, даже если в коллекции их несколько.
	if selected_count >= 1:
		return
	if selected_deck.size() >= max_deck_size:
		return
	if not Global.is_card_owned(visual_card.data):
		return
	selected_card_ids[card_id] = 1
	selected_deck.append(visual_card.data)
	var small_card := Card.new()
	small_card.hide_price_and_energy = true
	small_card.setup(visual_card.data, false, false)
	small_card.set_process(false)
	small_card.price_panel_background_enabled = false
	small_card.is_on_board = true
	small_card._refresh_effects_panel()
	# Мини-копия карты: используем set_display_size, который пересчитывает
	# расположение всех элементов карты под новый размер. Раньше вручную
	# задавали size 70x95, из-за чего элементы оставались в разметке
	# 200x280 и наслаивались друг на друга.
	small_card.set_display_size(Vector2(70, 95))
	small_card.pressed.connect(_on_selected_card_clicked)
	selected_box.add_child(small_card)
	_update_count()

func _on_selected_card_clicked(card: Card) -> void:
	if not is_instance_valid(card):
		return
	var card_id := CardDatabase.get_card_id(card.data)
	var selected_count := int(selected_card_ids.get(card_id, 0))
	if selected_count <= 1:
		selected_card_ids.erase(card_id)
	else:
		selected_card_ids[card_id] = selected_count - 1
	for index in range(selected_deck.size()):
		if CardDatabase.get_card_id(selected_deck[index]) == card_id:
			selected_deck.remove_at(index)
			break
	card.queue_free()
	_update_count()

func _clear_deck() -> void:
	selected_deck.clear()
	selected_card_ids.clear()
	for child in selected_box.get_children():
		child.queue_free()
	_update_count()

func _update_count() -> void:
	count_lbl.text = LocX.t("%d | Выбрано карт: %d / %d") % [Global.player_bbucks, selected_deck.size(), max_deck_size]
	for card in available_cards:
		var card_id := CardDatabase.get_card_id(card.data)
		var selected_count := int(selected_card_ids.get(card_id, 0))
		var owned_count := Global.get_owned_card_count(card.data)
		card.tooltip_text = LocX.t("В бой можно взять только одну копию карты.\nКопий в коллекции: %d\nВыбрано: %d / 1") % [owned_count, selected_count]
		# v66: формат выбора карт ПЕРЕД МИССИЕЙ — карта слегка затенена, пока
		# не выбрана, и становится ЯРКОЙ при выборе (раньше выбранная серела).
		# v68: затухание СЛАБЕЕ (0.72 вместо 0.55) — «убавить тусклость».
		card.modulate = Color(1.0, 1.0, 1.0) if selected_count >= 1 else Color(1.0, 1.0, 1.0, 0.72)

var _battle_scene_preload_started := false

func _preload_battle_scene() -> void:
	# v180: как Casino._preload_battle_scene — запрос один раз за экран.
	if _battle_scene_preload_started:
		return
	_battle_scene_preload_started = true
	var load_status := ResourceLoader.load_threaded_get_status("res://battle.tscn")
	if load_status == ResourceLoader.THREAD_LOAD_IN_PROGRESS or load_status == ResourceLoader.THREAD_LOAD_LOADED:
		return
	ResourceLoader.load_threaded_request("res://battle.tscn")

func _start_battle() -> void:
	if not _cards_loaded or selected_deck.is_empty():
		return
	Global.player_deck = selected_deck.duplicate()
	# v100: РАЗДЕЛЕНИЕ РЕЖИМОВ — обычный бой идёт по СВОИМ правилам:
	# сбрасываем миссию забега/казино и его флаги, иначе бой читал
	# устаревшую миссию забега (его врагов, бафы, энергию, износ) и
	# играл по правилам забега вместо обычных.
	Global.campaign_mission = {}
	Global.battle_player_deck_override.clear()
	Global.casino_battle_active = false
	Global.casino_battle_meta = {}
	# v179: режим боя — тот, для которого собиралась колода (обычный / выживание).
	Global.battle_mode = _battle_mode
	# v59: выбранные копии уходят в бой по UID — бой и опыт идут именно той
	# копией, что выбрана в окне карты (как в пикере миссии).
	Global.clear_deck_card_level_overrides()
	Global.clear_deck_card_copy_overrides()
	for copy_key in _deck_copy_uids.keys():
		Global.set_deck_card_copy_override(str(copy_key), int(_deck_copy_uids[copy_key]))
	for copy_key in _deck_copy_levels.keys():
		Global.set_deck_card_level_override(str(copy_key), int(_deck_copy_levels[copy_key]))
	# v180: сцена боя уже гружена в фоне (см. _preload_battle_scene) — берём её из
	# потоковой загрузки; ещё не готова — синхронно, как раньше.
	var scene_error := OK
	if ResourceLoader.load_threaded_get_status("res://battle.tscn") == ResourceLoader.THREAD_LOAD_LOADED:
		var packed_battle: PackedScene = ResourceLoader.load_threaded_get("res://battle.tscn")
		if packed_battle != null:
			scene_error = get_tree().change_scene_to_packed(packed_battle)
		else:
			scene_error = get_tree().change_scene_to_file("res://battle.tscn")
	else:
		scene_error = get_tree().change_scene_to_file("res://battle.tscn")
	if scene_error != OK:
		push_error("Не удалось открыть сцену боя: %s" % error_string(scene_error))
# --- v58: ПКМ — ПОДРОБНАЯ ИНФОРМАЦИЯ О КАРТЕ -----------------------------------

func _hex_color_deck(color_value: Color) -> String:
	return "#%02x%02x%02x" % [roundi(clampf(color_value.r, 0.0, 1.0) * 255.0), roundi(clampf(color_value.g, 0.0, 1.0) * 255.0), roundi(clampf(color_value.b, 0.0, 1.0) * 255.0)]

func _deck_info_bbcode(card_data: CardData, info_level: int = 0) -> String:
	# Тот же единый формат справки, что по правому клику в бою и в пикере миссии.
	if card_data == null:
		return ""
	var level_value := clampi(info_level if info_level >= 1 else Global.get_card_display_level(card_data), 1, 3)
	var level_data := card_data.get_level_data(level_value)
	# v179: статы в справке — БОЕВЫЕ (та же формула Global.apply_card_balance, что и в бою:
	# бюджет × уровень × редкость × скрытая сторона), а не сырые значения уровня.
	var battle_probe := card_data.duplicate(true) as CardData
	if battle_probe != null:
		Global.apply_card_balance(battle_probe, card_data, false, level_value)
		level_data = {"defense": 0, "def_top": battle_probe.def_top, "def_front": battle_probe.def_front, "def_back": battle_probe.def_back}
	var xp_line := ""
	if card_data.defense <= 0:
		var progress_info: Dictionary = Global._card_progress_at_level(card_data, level_value)
		var xp_now := maxi(0, int(progress_info.get("current_level_xp", 0)))
		var xp_need := maxi(1, int(progress_info.get("next_level_xp", 1)))
		xp_line = LocX.t("Опыт: %d · %d / %d до следующего уровня") % [xp_now, xp_now, xp_need] if level_value < 3 else LocX.t("Максимальный уровень · Опыт: %d") % xp_now
	var perk_lines: Array[String] = []
	for trait_value in (level_data.get("card_traits", []) as Array):
		if CardData.HIDDEN_PARAM_TRAITS.has(int(trait_value)):
			continue
		perk_lines.append(LocX.trait_info(int(trait_value)))
	var description := LocX.t(card_data.description).replace("[", "[lb]").replace("]", "[rb]")
	var info_cost := int(battle_probe.cost) if battle_probe != null else card_data.cost
	var info_price := int(battle_probe.price) if battle_probe != null else card_data.price
	return Global.build_card_info_bbcode(card_data, int(level_data.get("defense", 0)), int(level_data.get("def_top", 0)), int(level_data.get("def_front", 0)), int(level_data.get("def_back", 0)), info_cost, info_price, Global.get_rarity_name(card_data.rarity), xp_line, perk_lines, description, _hex_color_deck(Color(0.88, 0.72, 0.38)), _hex_color_deck(UiStyle.COLOR_MUTED), _hex_color_deck(UiStyle.COLOR_TEXT))

func _show_deck_card_info(_preview_card: Card, card_data: CardData) -> void:
	if card_data == null or is_instance_valid(_info_layer):
		return
	AudioManager.play_sfx("click")
	var layer := Control.new()
	layer.name = "DeckCardInfo"
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 800
	var dimmer := ColorRect.new()
	dimmer.color = Color(0.0, 0.0, 0.0, 0.66)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	dimmer.gui_input.connect(_on_deck_info_input)
	layer.add_child(dimmer)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(860, 0)
	panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	panel.add_theme_stylebox_override("panel", UiStyle.panel_style(UiStyle.COLOR_PANEL_2, 14, UiStyle.COLOR_LINE_STRONG))
	layer.add_child(panel)
	var margin := MarginContainer.new()
	for side_constant in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		margin.add_theme_constant_override(side_constant, 18)
	panel.add_child(margin)
	var body := HBoxContainer.new()
	body.add_theme_constant_override("separation", 20)
	margin.add_child(body)
	# КРУПНАЯ КАРТА СЛЕВА — того же уровня, что плитка в списке.
	var card_side := VBoxContainer.new()
	card_side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	body.add_child(card_side)
	var big_card := Card.new()
	big_card.hide_price_and_energy = true
	# v59: крупная карта показывает ВЫБРАННУЮ копию (meta copy_uid ДО setup).
	var big_uid := _deck_selected_uid(card_data)
	var big_main_uid := maxi(0, Global.get_main_copy_uid(card_data))
	if big_uid > 0 and big_uid != big_main_uid:
		big_card.set_meta("copy_uid", big_uid)
	big_card.setup(card_data, false, false, false, _deck_level_for(card_data))
	big_card.set_display_size(Vector2(280, 392))
	# v58: setup() возвращает карте STOP — карта не должна съедать клик по
	# затемнению (закрытие окна).
	big_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card_side.add_child(big_card)
	layer.set_meta("preview_card", big_card)
	layer.set_meta("preview_card_data", card_data)
	var info_side := VBoxContainer.new()
	info_side.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info_side.add_theme_constant_override("separation", 10)
	body.add_child(info_side)
	var title := Label.new()
	title.text = LocX.t(card_data.title)
	title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiStyle.style_heading(title, 22)
	info_side.add_child(title)
	# v59: подпись уровня выбранной копии + ВИЗУАЛЬНЫЙ СПИСОК КОПИЙ.
	var copy_label := Label.new()
	copy_label.name = "DeckCopyLabel"
	UiStyle.style_muted(copy_label, 13)
	info_side.add_child(copy_label)
	var copies_heading := Label.new()
	copies_heading.text = LocX.t("copy_for_battle")
	UiStyle.style_muted(copies_heading, 13)
	info_side.add_child(copies_heading)
	var copies_flow := HFlowContainer.new()
	copies_flow.name = "DeckCopiesFlow"
	copies_flow.add_theme_constant_override("h_separation", 10)
	copies_flow.add_theme_constant_override("v_separation", 8)
	# v59: список копий прокручивается — окно не «уезжает» за экран,
	# даже если у карты много копий.
	var copies_scroll := ScrollContainer.new()
	copies_scroll.custom_minimum_size = Vector2(430, 226)
	copies_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	copies_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	copies_scroll.add_child(copies_flow)
	copies_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info_side.add_child(copies_scroll)
	var info := RichTextLabel.new()
	info.bbcode_enabled = true
	info.fit_content = true
	info.scroll_active = false
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.custom_minimum_size = Vector2(430, 0)
	info.add_theme_font_size_override("normal_font_size", 13)
	info.add_theme_font_size_override("bold_font_size", 13)
	info.add_theme_color_override("default_color", UiStyle.COLOR_TEXT)
	info.text = _deck_info_bbcode(card_data, _deck_level_for(card_data))
	layer.set_meta("preview_info", info)
	info_side.add_child(info)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	info_side.add_child(buttons)
	# v59: «ВЕРНУТЬ ГЛАВНУЮ» — сброс замены копии (как в пикере миссии).
	var reset_copy_button := Button.new()
	reset_copy_button.text = LocX.t("back_to_main")
	reset_copy_button.custom_minimum_size = Vector2(190, 40)
	reset_copy_button.pressed.connect(_deck_reset_copy.bind(layer))
	buttons.add_child(reset_copy_button)
	var close_button := Button.new()
	close_button.text = LocX.t("ЗАКРЫТЬ")
	close_button.custom_minimum_size = Vector2(130, 40)
	close_button.pressed.connect(_close_deck_card_info)
	buttons.add_child(close_button)
	_deck_refresh_copies(layer)
	_deck_refresh_copy_label(layer)
	add_child(layer)
	_info_layer = layer

func _deck_tile_for(card_data: CardData) -> Card:
	# v59: плитка карты в общем списке (для показа выбранной копии).
	if card_data == null:
		return null
	var target_id := CardDatabase.get_card_id(card_data)
	for tile_card in available_cards:
		if is_instance_valid(tile_card) and tile_card.data != null and CardDatabase.get_card_id(tile_card.data) == target_id:
			return tile_card
	return null

func _deck_selected_uid(card_data: CardData) -> int:
	# v59: uid копии, выбранной в окне информации (0 — главная/авто).
	if card_data == null:
		return 0
	var key := card_data.get_progress_key()
	if _deck_copy_uids.has(key):
		return maxi(0, int(_deck_copy_uids[key]))
	return maxi(0, Global.get_main_copy_uid(card_data))

func _deck_level_for(card_data: CardData) -> int:
	# v59: уровень выбранной копии (или обычный уровень карты).
	if card_data == null:
		return 1
	var key := card_data.get_progress_key()
	if _deck_copy_uids.has(key):
		var chosen_record: Dictionary = Global.get_card_copy_record(card_data, maxi(0, int(_deck_copy_uids[key])))
		if not chosen_record.is_empty():
			return clampi(int(chosen_record.get("level", 1)), 1, 3)
	return clampi(Global.get_card_display_level(card_data), 1, 3)

func _deck_refresh_copies(layer: Control) -> void:
	# v59: пересобирает визуальный список копий; выбранная — в золотой рамке,
	# первая запись — всегда «ГЛАВНАЯ».
	if not is_instance_valid(layer) or not layer.has_meta("preview_card_data"):
		return
	var card_data: CardData = layer.get_meta("preview_card_data")
	if card_data == null:
		return
	var flow: Variant = layer.find_child("DeckCopiesFlow", true, false)
	if not (flow is HFlowContainer) or not is_instance_valid(flow):
		return
	var copies_flow := flow as HFlowContainer
	for child in copies_flow.get_children():
		copies_flow.remove_child(child)
		child.queue_free()
	var main_uid := maxi(0, Global.get_main_copy_uid(card_data))
	var entries: Array[Dictionary] = [{"uid": main_uid, "is_main": true}]
	var copy_index := 0
	for copy_record in Global.get_card_copy_records(card_data):
		if not (copy_record is Dictionary):
			continue
		var copy_uid := int((copy_record as Dictionary).get("uid", 0))
		if copy_uid <= 0 or copy_uid == main_uid:
			continue
		copy_index += 1
		entries.append({"uid": copy_uid, "is_main": false, "number": copy_index})
	for entry in entries:
		copies_flow.add_child(_deck_make_copy_button(layer, card_data, entry))

func _deck_make_copy_button(layer: Control, card_data: CardData, entry: Dictionary) -> Button:
	# v59: одна запись списка — кнопка с КАРТОЙ копии и подписью уровня/опыта.
	var copy_uid := int(entry.get("uid", 0))
	var is_main := bool(entry.get("is_main", false))
	var copy_level := 0
	var caption_text := ""
	if is_main:
		copy_level = clampi(Global.get_card_display_level(card_data), 1, 3)
		caption_text = LocX.t("main_lvl_d") % copy_level
	else:
		var copy_record: Dictionary = Global.get_card_copy_record(card_data, copy_uid)
		copy_level = clampi(int(copy_record.get("level", 1)), 1, 3)
		caption_text = LocX.t("copy_d_lvl_d") % [int(entry.get("number", 1)), copy_level]
		var copy_xp := maxi(0, int(copy_record.get("xp", 0)))
		caption_text += " · " + LocX.t("d_xp") % copy_xp
	var selected := copy_uid == _deck_selected_uid(card_data)
	var copy_button := Button.new()
	copy_button.custom_minimum_size = Vector2(124, 196)
	copy_button.focus_mode = Control.FOCUS_NONE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 1.0, 1.0, 0.03)
	style.set_corner_radius_all(8)
	style.set_border_width_all(2 if selected else 1)
	style.border_color = Color(0.88, 0.72, 0.38, 1.0) if selected else UiStyle.COLOR_LINE
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	var hover_style: StyleBoxFlat = style.duplicate()
	hover_style.bg_color = Color(1.0, 1.0, 1.0, 0.08)
	if not selected:
		hover_style.border_color = Color(0.88, 0.72, 0.38, 0.8)
	copy_button.add_theme_stylebox_override("normal", style)
	copy_button.add_theme_stylebox_override("hover", hover_style)
	copy_button.add_theme_stylebox_override("pressed", style)
	copy_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	copy_button.pressed.connect(_deck_select_copy.bind(layer, copy_uid))
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 4)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	copy_button.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var copy_card := Card.new()
	copy_card.hide_price_and_energy = true
	# v59: meta copy_uid ДО setup — плитка копии показывает ЕЁ обложку и схему.
	if not is_main:
		copy_card.set_meta("copy_uid", copy_uid)
	copy_card.setup(card_data, false, false, false, copy_level)
	copy_card.set_display_size(Vector2(104, 146))
	# v59: setup() вернул карте mouse_filter STOP — карта съедала клики, и
	# выбор копии срабатывал только с подложки кнопки. Отпускаем мышь.
	copy_card.price_panel_background_enabled = false
	copy_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_deck_force_mouse_ignore_tree(copy_card)
	copy_card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(copy_card)
	var caption := Label.new()
	caption.text = caption_text
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_muted(caption, 11)
	if selected:
		caption.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(caption)
	return copy_button

func _deck_force_mouse_ignore_tree(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_deck_force_mouse_ignore_tree(child)

func _deck_select_copy(layer: Control, copy_uid: int) -> void:
	# v59: бой пойдёт ВЫБРАННОЙ копией; клик по «ГЛАВНАЯ» — сброс замены.
	if not is_instance_valid(layer) or not layer.has_meta("preview_card_data"):
		return
	AudioManager.play_sfx("click")
	var card_data: CardData = layer.get_meta("preview_card_data")
	if card_data == null:
		return
	var key := card_data.get_progress_key()
	var main_uid := maxi(0, Global.get_main_copy_uid(card_data))
	if int(copy_uid) <= 0 or int(copy_uid) == main_uid:
		_deck_copy_uids.erase(key)
		_deck_copy_levels.erase(key)
	else:
		var chosen_record: Dictionary = Global.get_card_copy_record(card_data, int(copy_uid))
		if chosen_record.is_empty():
			return
		_deck_copy_uids[key] = int(copy_uid)
		_deck_copy_levels[key] = clampi(int(chosen_record.get("level", 1)), 1, 3)
	_deck_apply_copy_choice(layer, card_data)

func _deck_reset_copy(layer: Control) -> void:
	# v59: «ВЕРНУТЬ ГЛАВНУЮ» — сброс замены копии для этой карты.
	if not is_instance_valid(layer) or not layer.has_meta("preview_card_data"):
		return
	var card_data: CardData = layer.get_meta("preview_card_data")
	if card_data == null:
		return
	AudioManager.play_sfx("click")
	var key := card_data.get_progress_key()
	_deck_copy_uids.erase(key)
	_deck_copy_levels.erase(key)
	_deck_apply_copy_choice(layer, card_data)

func _deck_apply_copy_choice(layer: Control, card_data: CardData) -> void:
	# v59: общий пересчёт после выбора копии — плитка списка, крупная карта,
	# информация и сам список (рамка выделения переезжает).
	if not is_instance_valid(layer):
		return
	var preview_level := _deck_level_for(card_data)
	var tile_card := _deck_tile_for(card_data)
	var chosen_uid := _deck_selected_uid(card_data)
	var chosen_main_uid := maxi(0, Global.get_main_copy_uid(card_data))
	var shows_copy := chosen_uid > 0 and chosen_uid != chosen_main_uid
	if tile_card != null and is_instance_valid(tile_card):
		if shows_copy:
			tile_card.set_meta("copy_uid", chosen_uid)
		else:
			tile_card.remove_meta("copy_uid")
		tile_card.setup(card_data, false, false, false, preview_level)
		tile_card.set_process(false)
		tile_card.price_panel_background_enabled = false
		tile_card._refresh_effects_panel()
	var big_card: Card = layer.get_meta("preview_card")
	if big_card != null and is_instance_valid(big_card):
		if shows_copy:
			big_card.set_meta("copy_uid", chosen_uid)
		else:
			big_card.remove_meta("copy_uid")
		big_card.setup(card_data, false, false, false, preview_level)
		big_card.set_display_size(Vector2(280, 392))
		big_card.price_panel_background_enabled = false
		big_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var info: Variant = layer.get_meta("preview_info", null)
	if info is RichTextLabel and is_instance_valid(info):
		(info as RichTextLabel).text = _deck_info_bbcode(card_data, preview_level)
	_deck_refresh_copies(layer)
	_deck_refresh_copy_label(layer)

func _deck_refresh_copy_label(layer: Control) -> void:
	if not is_instance_valid(layer) or not layer.has_meta("preview_card_data"):
		return
	var card_data: CardData = layer.get_meta("preview_card_data")
	var copy_label: Variant = layer.find_child("DeckCopyLabel", true, false)
	if card_data == null or not (copy_label is Label) or not is_instance_valid(copy_label):
		return
	var level_value := _deck_level_for(card_data)
	var main_level := clampi(Global.get_card_display_level(card_data), 1, 3)
	var text := LocX.t("uroven_kopii_d") % level_value
	if level_value != main_level:
		text += LocX.t("vmesto_glavnoy_d_ur") % main_level
	(copy_label as Label).text = text

func _on_deck_info_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_close_deck_card_info()

func _close_deck_card_info() -> void:
	if is_instance_valid(_info_layer):
		_info_layer.queue_free()
	_info_layer = null

func _unhandled_input(event: InputEvent) -> void:
	# v58: ESC — закрыть информацию о карте, иначе вернуться в главное меню
	# (как кнопка «← В МЕНЮ»).
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	if event.keycode != KEY_ESCAPE:
		return
	if is_instance_valid(_info_layer):
		_close_deck_card_info()
		if get_viewport() != null:
			get_viewport().set_input_as_handled()
		return
	# v68: set_input_as_handled — ДО change_scene_to_file и с проверкой на null.
	# Раньше после смены сцены узел уже уходил с дерева, get_viewport()
	# возвращал null — каждый выход по ESC сыпал ошибкой
	# «Cannot call method 'set_input_as_handled' on a null value».
	if get_viewport() != null:
		get_viewport().set_input_as_handled()
	get_tree().change_scene_to_file("res://MainMenu.tscn")
