# v153: МАГАЗИН ПО ОТЗЫВУ: паки — содержимое ячейки ЗАЛИТО на всю ширину (Button
# не контейнер: раньше VBox сжимался до 108px и прилипал к левому краю), стопка
# крупнее (картинки 88x122 -> 126x190, ячейка 292 -> 330px); товары
# (модификаторы/фрагменты) — квадратная теперь НЕ ЯЧЕЙКА, А ЗОНА КАРТИНКИ:
# рисунок товара растянут на всю ширину ячейки, зона вытянута вниз до квадрата
# (~117x118), пустых полей слева/справа от картинки больше нет.
# v152: ДОВОДКА МАГАЗИНА ПО ОТЗЫВУ: паки выше (292px) со стопкой крупнее и контентом по центру; строка покупки РОВНАЯ — кнопка цены и блок количества одной высоты 34px; товары (модификаторы/фрагменты) — сеткой 3 КОЛОНКИ, ячейки крупнее и квадратнее (аура 60px), правая колонна шире (392px); кнопка «наверх» — по центру над каталогом; шрифты магазина крупнее (шапка 24, корзина/обменник/товары/окно описания); скрытые параметры (MILF/TEEN/CURVY/PETITE) не выводятся в списке перков; плитка карты при наведении плавно увеличивается.

# v149: МИПМАПЫ картинок модификаторов/фрагментов магазина: _load_modifier_icon -> CardDatabase.texture_with_mipmaps_always (мипмапы БЕЗ ПОРОГА 512/768: исходники значков бывают меньше порога, а показ 72px — уменьшение «звенело»), узлы-картинки товаров получают фильтр TEXTURE_FILTER_LINEAR_WITH_MIPMAPS.
# v137: без изменений от v136 (маркер версии — для проверки замены файлов).
# v79: корзина — выпадающий прокручиваемый список: кнопка-заголовок «+/- КОРЗИНА · N», ScrollContainer, удаление товаров по одному кнопкой «×»; SHIFT при смене количества меняет его сразу на 5; при достигнутом лимите копий карты кнопки количества блокируются (менять количество нельзя).
# v73: аудит — удалены мёртвые _on_buy_modifier_item/_refresh_modifier_counts.
# v71: кнопка «наверх» магазина — только стрелка (надпись убрана, кнопка квадратная); выбранное количество карты не превышает остаток до лимита копий;
# v70: кнопка «НАВЕРХ» магазина — в ЛЕВЫЙ нижний угол (справа корзина); лимит копий в магазине: добавление в корзину и подтверждение покупки не выдают копий сверх лимита, строки/ценники карт гаснут с подсказкой «copy_limit_reached»;
# v59: ключи локализации — ЛАТИНСКИЕ snake_case (все товары/подсказки магазина); v58: ОБМЕННИК — порядок и пары обменов как попросил игрок: Б$→серебро, серебро→Б$, серебро→золото, золото→серебро, Б$→материя, материя→Б$ (НОВАЯ пара); материя и Б$ — 1 К 1 (было 100→30); сияние товаров стоит по центру рисунка (иконки модификаторов/фрагментов пересобраны по центру); v54: модификаторы/фрагменты прокручиваются (свой скролл), каждый товар — кнопка+количество в общей серой рамке по центру картинки, кнопка купить ниже (30px).
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Control
## Магазин — раскладка в стиле референса «BLACKEDstone».
## v19 — СВЕРХУ: слева ПАКИ (клик по паку — в корзину), рядом ОБМЕН ВАЛЮТ
## (B-баксы -> серебро -> золото), а КОРЗИНА ПРИЖАТА К ПРАВОМУ КРАЮ.
## Количество выбирается ОТДЕЛЬНО ДЛЯ КАЖДОГО ТОВАРА: у каждого пака и у
## каждой карты своя пара «−/+». Ниже — каталог отдельных карт, СГРУППИРОВАННЫЙ
## ПО РЕДКОСТИ: каждая группа лежит в рамке цвета своей редкости; под картой —
## ник карты и ценник «значок монеты + число». ПОКУПКА: клик по ценнику ИЛИ
## двойной клик по карте кладёт товар в корзину; ПКМ по карте открывает окно
## с кратким описанием и крупным превью карты.
## Значки валют — всегда идеальные КРУГИ (больше не растягиваются в овалы
## в высоких строках) и увеличены в 1.5 раза (39/30/24 px).

var bbucks_label: Label
var silver_label: Label
var gold_label: Label
var _generation: int = 0
var _cards: Array[CardData] = []
var pack_buttons: Array[Button] = []
var pack_count_labels: Array[Label] = []
var undo_purchases_button: Button
var _purchases: Array[Dictionary] = [] # Покупки за текущий заход (для отмены).
var _exchange_box: VBoxContainer = null
var _fragments_section: PanelContainer = null
# --- Корзина (v16) и количество НА КАЖДЫЙ ТОВАР (v19) ---
var _cart: Array[Dictionary] = [] # {"kind", "card"/"rarity", "amount", "price", "currency"}
var _qty_state: Dictionary = {} # Ключ товара -> выбранное количество (1..99).
var _qty_labels: Dictionary = {} # Ключ товара -> Label со значением.
var _cart_items_box: VBoxContainer
var _cart_totals_label: HBoxContainer
var _cart_confirm_button: Button
var _cart_clear_button: Button
var _cart_hint_label: Label
# v151: число пунктов корзины в шапке (справа, как в референсе).
var _cart_count_label: Label
# v79: корзина — ВЫПАДАЮЩИЙ прокручиваемый список: сворачивается и
# разворачивается кнопкой-заголовком, товары убираются по одному («×»).
var _cart_expanded := false
var _cart_toggle_button: Button
var _cart_list_area: VBoxContainer
var _cart_scroll: ScrollContainer
# v79/v151: кнопки «−»/«+» количества по ключу товара — при достигнутом
# лимите копий карты обе блокируются (менять количество нельзя).
var _qty_steppers: Dictionary = {}
# v36: вьюпорт модификаторов под корзиной (прокручивается вместе с каталогом).
# --- Каталог по редкостям (v19) и окно описания по ПКМ ---
var _sections_box: VBoxContainer
# v33: панель модификаторов перенесена к обмену валют; ссылка для обновления.
var _modifier_section: PanelContainer = null
var _singles_grids: Array[HFlowContainer] = []
var _info_popup_root: Control = null
# --- Прокрутка магазина и подтверждение покупки паков (v20) ---
var _shop_scroll: ScrollContainer = null
var _scroll_top_button: Button = null

const UiStyle := preload("res://Scripts/UiStyle.gd")
const CardCatalogGridScript := preload("res://Scripts/CardCatalogGrid.gd")   # v193: сетка карт с ленивой сборкой

# Цены паков в B-баксах.
# v133: цены паков пересмотрены (карты дорожают по качеству — паки чуть дешевле).
const PACK_BBUCKS_COSTS := [240, 480, 960]
const PACK_NAMES: PackedStringArray = ["common_pack", "silver_pack", "gold_pack"]
# v151: ЦВЕТА РЕФЕРЕНСА магазина — глубоко-тёмные панели с тонкими светлыми
# рамками и золотым акцентом цен/кнопок покупки.
const SHOP_PANEL_BG := Color(0.039, 0.039, 0.047)
const SHOP_CARD_BG := Color(0.059, 0.059, 0.070)
const SHOP_LINE := Color(1.0, 1.0, 1.0, 0.14)
const SHOP_GOLD := Color(0.831, 0.686, 0.216)
# Обмен валют: порция обмена и курс «полученная валюта вдвое меньше
# затраченной» (2 B -> 1 серебро, 2 серебра -> 1 золото).
const EXCHANGE_PORTION := 100
const EXCHANGE_RECEIVE := 50
# v42: курс покупки МАТЕРИИ за B-баксы (100 B$ -> 30 материи).
# v58: материя и Б$ меняются 1 К 1 (было 100 B$ -> 30 материи).
const EXCHANGE_MATERIAL_RECEIVE := 100
# Границы количества на один товар (v19).
const QTY_MIN := 1
const QTY_MAX := 99

func _ready() -> void:
				set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				theme = UiStyle.make_theme()
				var bg := ColorRect.new()
				bg.color = UiStyle.COLOR_BG
				bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				bg.z_index = -5
				bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
				# Стандартный красивый фон: градиент + мягкий свет по углам.
				UiStyle.add_standard_background(bg)
				add_child(bg)
				var margin := MarginContainer.new()
				margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				for side in ["left", "top", "right", "bottom"]:
								margin.add_theme_constant_override("margin_" + side, 18)
				add_child(margin)
				var layout := VBoxContainer.new()
				layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
				layout.add_theme_constant_override("separation", 12)
				margin.add_child(layout)
				# v151: ШАПКА — панель референса: «В МЕНЮ» слева, заголовок в центре,
				# справа валюты «значок + число» (значок теперь ПЕРЕД числом).
				var header_panel := PanelContainer.new()
				var header_style := _shop_panel_style(10)
				header_style.content_margin_left = 14.0
				header_style.content_margin_top = 8.0
				header_style.content_margin_right = 14.0
				header_style.content_margin_bottom = 8.0
				header_panel.add_theme_stylebox_override("panel", header_style)
				layout.add_child(header_panel)
				var header := HBoxContainer.new()
				header.add_theme_constant_override("separation", 16)
				header_panel.add_child(header)
				var back := Button.new()
				# v172: ОДНА стрелка (отзыв: «← ← В МЕНЮ» — стрелка дублировалась:
				# префикс «← » здесь + та же стрелка в переводе to_menu).
				back.text = LocX.t("to_menu")
				back.custom_minimum_size = Vector2(132, 40)
				back.add_theme_font_size_override("font_size", 16)
				back.focus_mode = Control.FOCUS_NONE
				back.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				back.pressed.connect(func() -> void: get_tree().change_scene_to_file("res://MainMenu.tscn"))
				header.add_child(back)
				var title := Label.new()
				title.text = LocX.t("card_shop")
				title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				UiStyle.style_heading(title, 24)
				header.add_child(title)
				header.add_child(_make_currency_block("bbucks", UiStyle.make_bbucks_icon(30.0)))
				header.add_child(_make_currency_block("silver", UiStyle.make_silver_icon(30.0)))
				header.add_child(_make_currency_block("gold", UiStyle.make_gold_icon(30.0)))
				# v151: ТРИ КОЛОННЫ как в референсе. Слева — ПАКИ и ОБМЕН ВАЛЮТ (узкий
				# столбец со своей прокруткой), в центре — каталог карт по редкостям
				# (свой скролл), справа — КОРЗИНА + модификаторы/фрагменты.
				var main_row := HBoxContainer.new()
				main_row.add_theme_constant_override("separation", 12)
				main_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				main_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
				layout.add_child(main_row)
				var left_scroll := ScrollContainer.new()
				left_scroll.name = "LeftColumnScroll"
				left_scroll.custom_minimum_size = Vector2(252, 0)
				left_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
				left_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
				main_row.add_child(left_scroll)
				var left_column := VBoxContainer.new()
				left_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				left_column.add_theme_constant_override("separation", 12)
				left_scroll.add_child(left_column)
				# ПАКИ — вертикальные карточки (стопка картинок, название, покупка+кол-во).
				var packs_panel := PanelContainer.new()
				packs_panel.add_theme_stylebox_override("panel", _shop_panel_style(12))
				packs_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				packs_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
				left_column.add_child(packs_panel)
				var packs_column := VBoxContainer.new()
				packs_column.add_theme_constant_override("separation", 10)
				packs_panel.add_child(packs_column)
				for rarity in range(3):
								packs_column.add_child(_make_pack_row(rarity))
				# ОБМЕН ВАЛЮТ — под паками: компактные пары «значок -> курс -> значок».
				left_column.add_child(_make_exchange_panel())
				# ЦЕНТР — каталог карт по редкостям в собственной прокрутке.
				var shop_scroll := ScrollContainer.new()
				shop_scroll.name = "ShopScroll"
				shop_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				shop_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
				shop_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
				shop_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
				shop_scroll.clip_contents = true
				main_row.add_child(shop_scroll)
				_sections_box = VBoxContainer.new()
				_sections_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_sections_box.add_theme_constant_override("separation", 16)
				shop_scroll.add_child(_sections_box)
				# ПРАВАЯ КОЛОННА — корзина вне прокрутки (всегда видна), под ней товары.
				var right_column := VBoxContainer.new()
				right_column.custom_minimum_size = Vector2(440, 0)
				right_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
				right_column.add_theme_constant_override("separation", 12)
				main_row.add_child(right_column)
				var cart_panel := _make_cart_panel()
				cart_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
				right_column.add_child(cart_panel)
				var items_scroll := ScrollContainer.new()
				items_scroll.name = "ItemsScroll"
				items_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				items_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
				items_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
				items_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
				right_column.add_child(items_scroll)
				var items_box := VBoxContainer.new()
				items_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				items_box.add_theme_constant_override("separation", 12)
				items_scroll.add_child(items_box)
				var modifiers_panel := _make_modifiers_section()
				modifiers_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				modifiers_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
				_modifier_section = modifiers_panel as PanelContainer
				items_box.add_child(modifiers_panel)
				var fragments_panel := _make_fragments_section()
				fragments_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				fragments_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
				_fragments_section = fragments_panel as PanelContainer
				items_box.add_child(fragments_panel)
				# v20/v151: круглая кнопка «наверх» у правого края центральной колонны.
				_build_scroll_top_button()
				Global.register_ui_screen(self, "shop", bg)
				_refresh_currencies()
				call_deferred("_populate")
				ThemeManager.register_refresh(_refresh_screen_theme)
				ThemeManager.apply(self)
				# v50: реплики обучения «В магазине» показываются сразу при открытии.
				call_deferred("_maybe_show_menu_dialogue")

# v151: панель референса — глубоко-тёмная подложка с тонкой светлой рамкой.
func _shop_panel_style(radius: int) -> StyleBoxFlat:
				var style := StyleBoxFlat.new()
				style.bg_color = SHOP_PANEL_BG
				style.set_corner_radius_all(radius)
				style.set_border_width_all(1)
				style.border_color = SHOP_LINE
				style.content_margin_left = 12.0
				style.content_margin_right = 12.0
				style.content_margin_top = 10.0
				style.content_margin_bottom = 10.0
				return style

func _maybe_show_menu_dialogue() -> void:
				var dialogue_lines: Array = Global.take_menu_dialogues("shop")
				if dialogue_lines.is_empty():
								return
				MenuDialogueOverlay.show_over(self, dialogue_lines)

func _refresh_screen_theme() -> void:
				# v24: перекраска экрана при переключении светлой/тёмной темы.
				ThemeManager.apply(self)

func _build_scroll_top_button() -> void:
				_shop_scroll = find_child("ShopScroll", true, false) as ScrollContainer
				_scroll_top_button = Button.new()
				# v151: КРУГЛАЯ кнопка «наверх» (40px) — у правого края центральной колонны,
				# слева от корзины (как в референсе); видна, когда каталог прокручен вниз.
				_scroll_top_button.text = "↑"
				_scroll_top_button.add_theme_font_size_override("font_size", 18)
				_scroll_top_button.tooltip_text = LocX.t("top_3")
				_scroll_top_button.custom_minimum_size = Vector2(40, 40)
				_scroll_top_button.focus_mode = Control.FOCUS_NONE
				_scroll_top_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				var circle_normal := StyleBoxFlat.new()
				circle_normal.bg_color = SHOP_CARD_BG
				circle_normal.set_corner_radius_all(20)
				circle_normal.set_border_width_all(1)
				circle_normal.border_color = Color(1.0, 1.0, 1.0, 0.3)
				_scroll_top_button.add_theme_stylebox_override("normal", circle_normal)
				var circle_hover := circle_normal.duplicate() as StyleBoxFlat
				circle_hover.border_color = Color(1.0, 1.0, 1.0, 0.6)
				circle_hover.bg_color = Color(0.08, 0.08, 0.095)
				_scroll_top_button.add_theme_stylebox_override("hover", circle_hover)
				_scroll_top_button.add_theme_stylebox_override("pressed", circle_hover)
				_scroll_top_button.add_theme_stylebox_override("disabled", circle_normal)
				_scroll_top_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
# v152: кнопка «наверх» — ПО ЦЕНТРУ над пространством каталога карт (раньше
# стояла у правого края колонны, вплотную к корзине). Осевая X — центр
# центральной колонны: слева паки 252px + отступ 12, справа корзина 392 + 12.
				_scroll_top_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
				_scroll_top_button.offset_left = -114.0
				_scroll_top_button.offset_right = -74.0
				_scroll_top_button.offset_top = -90.0
				_scroll_top_button.offset_bottom = -50.0
				_scroll_top_button.visible = false
				_scroll_top_button.z_index = 500
				_scroll_top_button.pressed.connect(_scroll_to_top)
				add_child(_scroll_top_button)

func _scroll_to_top() -> void:
				if is_instance_valid(_shop_scroll):
								AudioManager.play_sfx("click")
								var tween := create_tween()
								tween.tween_property(_shop_scroll, "scroll_vertical", 0, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _process(_delta: float) -> void:
				# Кнопка «наверх» видна только когда прокрутка ушла вниз (v20).
				if is_instance_valid(_scroll_top_button) and is_instance_valid(_shop_scroll):
								_scroll_top_button.visible = _shop_scroll.scroll_vertical > 140.0
				# v38: модификаторы живут ВНУТРИ прокрутки каталога — синхронизация
				# позиции больше не нужна.

# --- Шапка и валюты -----------------------------------------------------------

func _make_currency_block(kind: String, icon: Control) -> HBoxContainer:
				# v151: строка «[значок] количество» — значок ПЕРЕД числом (референс),
				# без подписи названия валюты.
				var value_row := HBoxContainer.new()
				value_row.alignment = BoxContainer.ALIGNMENT_END
				value_row.add_theme_constant_override("separation", 6)
				value_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
				if icon != null:
								icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
								value_row.add_child(icon)
				var value := Label.new()
				value.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				value.add_theme_font_size_override("font_size", 19)
				value_row.add_child(value)
				match kind:
								"silver":
												silver_label = value
								"gold":
												gold_label = value
								_:
												bbucks_label = value
				return value_row

func _refresh_currencies() -> void:
				if is_instance_valid(bbucks_label):
								bbucks_label.text = str(Global.player_bbucks)
				if is_instance_valid(silver_label):
								silver_label.text = str(Global.player_silver)
				if is_instance_valid(gold_label):
								gold_label.text = str(Global.player_gold)
				# v38: доступность строк покупки зависит от валюты.
				_refresh_all_buy_rows()

# --- Количество НА КАЖДЫЙ ТОВАР (v19) ------------------------------------------
# Раньше было одно общее количество на весь магазин; теперь у каждого пака и
# у каждой карты своя пара «−/+» со собственным значением (1..99).

func _pack_qty_key(rarity: int) -> String:
				return "pack_%d" % clampi(rarity, 0, 2)

func _get_qty(product_key: String) -> int:
				return clampi(int(_qty_state.get(product_key, QTY_MIN)), QTY_MIN, QTY_MAX)

func _set_qty(product_key: String, value: int) -> void:
				_qty_state[product_key] = clampi(value, QTY_MIN, QTY_MAX)
				# Метка берётся через Variant-проверку: если каталог пересобирался,
				# старая метка могла быть освобождена (freed Object) — присваивание
				# такого объекта типизированной переменной даёт ошибку в рантайме.
				var label: Variant = _qty_labels.get(product_key)
				if label is Label and is_instance_valid(label):
								(label as Label).text = str(_get_qty(product_key))

func _change_product_qty(product_key: String, delta: int) -> void:
				# v79: SHIFT — шаг x5: количество меняется сразу на 5.
				var step := delta * (5 if Input.is_key_pressed(KEY_SHIFT) else 1)
				_set_qty(product_key, _get_qty(product_key) + step)
				# v38: цена пачки на кнопке покупки пересчитывается сразу.
				_refresh_buy_row(product_key)
				AudioManager.play_sfx("click")

# --- v151: СТАНДАРТ СТРОКИ ПОКУПКИ ПО РЕФЕРЕНСУ --------------------------------
# Одна строка на товар: [кнопка покупки — значок валюты + цена пачки] занимает
# всю свободную ширину, справа — компактный блок количества в рамке:
# [−] число [+]. Высота строки 30px у всех товаров (паки, карты,
# модификаторы, фрагменты). Цена на кнопке пересчитывается при изменении
# количества; SHIFT меняет количество сразу на 5 (v79); при достигнутом
# лимите копий кнопки количества блокируются (v79).
var _buy_row_prices: Dictionary = {}

func _make_buy_row(product_key: String, unit_price: int, currency_kind: String, on_buy: Callable, row_width := 0.0, row_height := 34.0) -> Control:
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 4)
				if row_width > 0.0:
								row.custom_minimum_size = Vector2(row_width, row_height)
				# КНОПКА ПОКУПКИ: тёмная подложка, ЗОЛОТАЯ рамка, значок валюты + цена.
				var buy_button := Button.new()
				buy_button.focus_mode = Control.FOCUS_NONE
				buy_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				buy_button.custom_minimum_size = Vector2(0, row_height)
				buy_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				buy_button.clip_contents = true
				var buy_margin_y := maxf(1.0, row_height * 0.10)
				var buy_normal := StyleBoxFlat.new()
				buy_normal.bg_color = Color(0.078, 0.078, 0.094)
				buy_normal.border_color = Color(SHOP_GOLD.r, SHOP_GOLD.g, SHOP_GOLD.b, 0.55)
				buy_normal.set_border_width_all(1)
				buy_normal.set_corner_radius_all(4)
				buy_normal.content_margin_left = 8.0
				buy_normal.content_margin_right = 8.0
				buy_normal.content_margin_top = buy_margin_y
				buy_normal.content_margin_bottom = buy_margin_y
				buy_button.add_theme_stylebox_override("normal", buy_normal)
				var buy_hover := buy_normal.duplicate() as StyleBoxFlat
				buy_hover.bg_color = Color(0.145, 0.125, 0.085)
				buy_hover.border_color = SHOP_GOLD
				buy_button.add_theme_stylebox_override("hover", buy_hover)
				var buy_pressed := buy_hover.duplicate() as StyleBoxFlat
				buy_pressed.bg_color = Color(0.10, 0.085, 0.06)
				buy_pressed.border_color = Color(SHOP_GOLD.r, SHOP_GOLD.g, SHOP_GOLD.b, 0.7)
				buy_button.add_theme_stylebox_override("pressed", buy_pressed)
				var buy_disabled := buy_normal.duplicate() as StyleBoxFlat
				buy_disabled.bg_color = Color(0.05, 0.05, 0.06)
				buy_disabled.border_color = Color(1.0, 1.0, 1.0, 0.08)
				buy_button.add_theme_stylebox_override("disabled", buy_disabled)
				buy_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
				var buy_content := HBoxContainer.new()
				buy_content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				buy_content.offset_left = 6.0
				buy_content.offset_right = -6.0
				buy_content.alignment = BoxContainer.ALIGNMENT_CENTER
				buy_content.add_theme_constant_override("separation", 5)
				buy_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var currency_icon: Control
				match currency_kind:
								"silver":
												currency_icon = UiStyle.make_silver_icon(15.0)
								"gold":
												currency_icon = UiStyle.make_gold_icon(15.0)
								_:
												currency_icon = UiStyle.make_bbucks_icon(15.0)
				currency_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				currency_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				buy_content.add_child(currency_icon)
				var price_label := Label.new()
				price_label.add_theme_font_size_override("font_size", 14)
				price_label.add_theme_color_override("font_color", SHOP_GOLD)
				price_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				buy_content.add_child(price_label)
				buy_button.add_child(buy_content)
				buy_button.pressed.connect(func() -> void:
								if buy_button.disabled:
												return
								AudioManager.play_sfx("click")
								on_buy.call()
				)
				row.add_child(buy_button)
				# КОЛИЧЕСТВО: рамка с текстовыми кнопками «−»/«+» и числом (референс).
				var qty_frame := PanelContainer.new()
				var qty_style := StyleBoxFlat.new()
				qty_style.bg_color = SHOP_CARD_BG
				qty_style.border_color = Color(0.545, 0.451, 0.333, 0.6)
				qty_style.set_border_width_all(1)
				qty_style.set_corner_radius_all(4)
				qty_style.content_margin_left = 2.0
				qty_style.content_margin_right = 2.0
				qty_style.content_margin_top = 0.0
				qty_style.content_margin_bottom = 0.0
				qty_frame.add_theme_stylebox_override("panel", qty_style)
				var qty_box := HBoxContainer.new()
				qty_box.add_theme_constant_override("separation", 1)
				qty_frame.add_child(qty_box)
				var qty_label := Label.new()
				qty_label.text = str(_get_qty(product_key))
				qty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				qty_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				qty_label.custom_minimum_size = Vector2(14, row_height - 2.0)
				qty_label.add_theme_font_size_override("font_size", 13)
				qty_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var plus_button := _make_qty_step_button(true, row_height)
				var minus_button := _make_qty_step_button(false, row_height)
				plus_button.pressed.connect(_change_product_qty.bind(product_key, 1))
				minus_button.pressed.connect(_change_product_qty.bind(product_key, -1))
				qty_box.add_child(minus_button)
				qty_box.add_child(qty_label)
				qty_box.add_child(plus_button)
				_qty_labels[product_key] = qty_label
				# при лимите копий обе кнопки блокируются в _refresh_buy_row (v79)
				_qty_steppers[product_key] = [plus_button, minus_button]
				row.add_child(qty_frame)
				_buy_row_prices[product_key] = {"price": price_label, "unit": maxi(0, unit_price), "currency": currency_kind, "button": buy_button}
				_refresh_buy_row(product_key)
				return row

# v151: текстовая кнопка «−»/«+» блока количества (золотая, как в референсе).
func _make_qty_step_button(plus: bool, row_height: float) -> Button:
				var step_button := Button.new()
				step_button.text = "+" if plus else "-"
				step_button.focus_mode = Control.FOCUS_NONE
				step_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				step_button.custom_minimum_size = Vector2(16, row_height - 2.0)
				step_button.add_theme_font_size_override("font_size", 14)
				for state_name in ["normal", "pressed", "disabled", "focus"]:
								step_button.add_theme_stylebox_override(state_name, StyleBoxEmpty.new())
				var hover_box := StyleBoxFlat.new()
				hover_box.bg_color = Color(SHOP_GOLD.r, SHOP_GOLD.g, SHOP_GOLD.b, 0.16)
				hover_box.set_corner_radius_all(2)
				step_button.add_theme_stylebox_override("hover", hover_box)
				step_button.add_theme_color_override("font_color", SHOP_GOLD)
				step_button.add_theme_color_override("font_hover_color", Color(1.0, 0.86, 0.5))
				step_button.add_theme_color_override("font_pressed_color", SHOP_GOLD)
				step_button.add_theme_color_override("font_disabled_color", Color(1.0, 1.0, 1.0, 0.25))
				return step_button

# v52: вместо однородной подложки — КРУГ-АУРА как под предметами
# инвентаря (UiStyle.wrap_item_icon_with_aura); панель-подложка убрана.
# v151: размер ауры — параметр (в сетке товаров кружок 56px).
func _wrap_icon_with_backing(icon: Control, aura_size := Vector2(56, 56)) -> Control:
				return UiStyle.wrap_item_icon_with_aura(icon, aura_size, Color(0.85, 0.80, 0.66))

func _card_by_product_key(product_key: String) -> CardData:
				# v70: ключ строки покупки -> карта каталога (у строк паков/предметов
				# ключи не совпадают с ключами прогресса карт, там вернётся null).
				for card_data in _cards:
																if card_data != null and card_data.get_progress_key() == str(product_key):
																								return card_data
				return null

func _refresh_buy_row(product_key: String) -> void:
				# v38: цена на кнопке = цена ЕДИНИЦЫ × количество; кнопка активна,
				# только если пачка по карману.
				# v71: выбранное количество КАРТЫ не превышает остаток до лимита копий
				# (покупать больше максимума нельзя — кнопка и счётчик гаснут сами).
				var limit_card: CardData = _card_by_product_key(str(product_key))
				if limit_card != null:
								var copies_left := Global.get_card_copy_limit_left(limit_card)
								if copies_left > 0 and _get_qty(str(product_key)) > copies_left:
												_set_qty(str(product_key), copies_left)
				var info: Variant = _buy_row_prices.get(product_key)
				if not (info is Dictionary):
								return
				var row_info := info as Dictionary
				var unit := int(row_info.get("unit", 0))
				var qty := _get_qty(product_key)
				var total := unit * qty
				var price_label: Label = row_info.get("price")
				if is_instance_valid(price_label):
								price_label.text = str(total)
				var button: Button = row_info.get("button")
				if is_instance_valid(button):
								# v170: «ВЛЕЗЕТ ЛИ ПАЧКА В КОРЗИНУ»: к цене пачки прибавляется уже
								# собранная корзина по этой валюте — набрать больше, чем можно
								# купить, нельзя (жёсткая проверка при добавлении — _add_to_cart).
								var cart_of_currency := int(_cart_totals().get(str(row_info.get("currency", "bbucks")), 0))
								var enough := true
								match str(row_info.get("currency", "bbucks")):
												"silver":
																enough = Global.player_silver >= total + cart_of_currency
												"gold":
																enough = Global.player_gold >= total + cart_of_currency
												_:
																enough = Global.player_bbucks >= total + cart_of_currency
								button.disabled = not enough
								button.tooltip_text = "" if enough else LocX.t("not_enough_currency_for_the_whole_batch")
				# v70: строка покупки КАРТЫ гаснет при достигнутом лимите копий.
				var card_row: CardData = _card_by_product_key(str(product_key))
				var copy_limit_reached := card_row != null and Global.get_card_copy_limit_left(card_row) <= 0
				if copy_limit_reached:
								button.disabled = true
								button.tooltip_text = LocX.t("copy_limit_reached")
				# v79: при достигнутом лимите копий менять количество НЕЛЬЗЯ —
				# обе кнопки-треугольника блокируются (у паков и предметов лимита нет).
				var steppers: Variant = _qty_steppers.get(str(product_key))
				if steppers is Array:
								for step_button in (steppers as Array):
												if step_button is Button and is_instance_valid(step_button):
																(step_button as Button).disabled = copy_limit_reached

func _refresh_all_buy_rows() -> void:
				for product_key in _buy_row_prices.keys():
								_refresh_buy_row(str(product_key))

# --- v151: ПАКИ — вертикальные КАРТОЧКИ в левой колонне (по референсу) ---------
# Клик по карточке кладёт выбранную пачку в корзину; строка покупки под
# визуалом: [значок валюты + цена пачки] и блок количества [− число +].

func _make_pack_row(rarity: int) -> Button:
				var card := Button.new()
				# v153: ячейка пака ВЫШЕ (292 -> 330px): под стопку картинок 126x190 и воздух
				card.custom_minimum_size = Vector2(0, 330)
				card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				card.focus_mode = Control.FOCUS_NONE
				# Подложка карточки #0f0f12, рамка цвета редкости; при наведении ярче.
				var pack_normal := StyleBoxFlat.new()
				pack_normal.bg_color = SHOP_CARD_BG
				pack_normal.set_corner_radius_all(10)
				pack_normal.set_border_width_all(1)
				var rarity_line := UiStyle.rarity_color(rarity)
				rarity_line.a = 0.3
				pack_normal.border_color = rarity_line
				pack_normal.content_margin_left = 10.0
				pack_normal.content_margin_right = 10.0
				pack_normal.content_margin_top = 10.0
				pack_normal.content_margin_bottom = 10.0
				card.add_theme_stylebox_override("normal", pack_normal)
				var pack_hover := pack_normal.duplicate() as StyleBoxFlat
				pack_hover.bg_color = Color(0.075, 0.075, 0.088)
				var rarity_hover_line := UiStyle.rarity_color(rarity)
				rarity_hover_line.a = 0.6
				pack_hover.border_color = rarity_hover_line
				card.add_theme_stylebox_override("hover", pack_hover)
				var pack_pressed := pack_hover.duplicate() as StyleBoxFlat
				pack_pressed.bg_color = Color(0.055, 0.055, 0.066)
				card.add_theme_stylebox_override("pressed", pack_pressed)
				card.add_theme_stylebox_override("disabled", pack_normal)
				card.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
				card.pressed.connect(_add_pack_to_cart.bind(rarity))
				var content := VBoxContainer.new()
				content.add_theme_constant_override("separation", 6)
				content.alignment = BoxContainer.ALIGNMENT_CENTER
				content.mouse_filter = Control.MOUSE_FILTER_IGNORE
				card.add_child(content)
				# v153: ГЛАВНАЯ ПРИЧИНА «ПАКИ СЛЕВА»: Button НЕ контейнер — VBoxContainer
				# содержимого без анкоров сжимался до минимального размера (108px, ширина
				# стопки) и прилипал К ЛЕВОМУ КРАЮ ячейки. Заливаем содержимое на всю
				# ячейку (поля 10px от рамки): стопка, название и покупка — по центру и
				# на всю ширину ячейки.
				content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				content.offset_left = 10.0
				content.offset_right = -10.0
				content.offset_top = 10.0
				content.offset_bottom = -10.0
				# Стопка картинок пака: центральная ровная, две боковые наклонены (референс).
				var pack_texture: Texture2D = CardDatabase.load_card_pack_texture(rarity)
				var fan := CenterContainer.new()
				# v153: область стопки 152 -> 208px под картинки 126x190 и наклон боковых.
				fan.custom_minimum_size = Vector2(0, 208)
				fan.mouse_filter = Control.MOUSE_FILTER_IGNORE
				content.add_child(fan)
				var stack := Control.new()
				# v153: стопка 108x126 -> 160x208; картинки 88x122 -> 126x190 (пропорции
				# текстур паков ~0.66 — рисунок заполняет размер без полей по бокам).
				stack.custom_minimum_size = Vector2(160, 208)
				stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
				fan.add_child(stack)
				# Порядок детей: боковые слои раньше, ЦЕНТРАЛЬНЫЙ — сверху.
				for layer in [0, 2, 1]:
								var layer_control: Control
								if pack_texture != null:
												var pack_image := TextureRect.new()
												pack_image.texture = pack_texture
												pack_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
												pack_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
												layer_control = pack_image
								else:
												# Картинки пака нет: мягкий силуэт БЕЗ РАМКИ, цвет редкости.
												var silhouette := Panel.new()
												var silhouette_style := StyleBoxFlat.new()
												silhouette_style.bg_color = UiStyle.rarity_color(rarity)
												silhouette_style.bg_color.a = 0.10 + 0.06 * float(2 - layer)
												silhouette_style.set_corner_radius_all(8)
												silhouette_style.set_border_width_all(0)
												silhouette.add_theme_stylebox_override("panel", silhouette_style)
												layer_control = silhouette
								layer_control.size = Vector2(126, 190)
								layer_control.position = Vector2(17.0 + float(layer - 1) * 10.0, 8.0)
								layer_control.pivot_offset = Vector2(63.0, 95.0)
								layer_control.rotation_degrees = float(layer - 1) * 4.0
								layer_control.mouse_filter = Control.MOUSE_FILTER_IGNORE
								stack.add_child(layer_control)
				var name_label := Label.new()
				name_label.text = LocX.t(PACK_NAMES[rarity])
				name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				name_label.add_theme_font_size_override("font_size", 15)
				name_label.add_theme_color_override("font_color", Color(0.94, 0.94, 0.94))
				name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				content.add_child(name_label)
				var count_label := Label.new()
				count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				UiStyle.style_muted(count_label, 13)
				count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				content.add_child(count_label)
				pack_count_labels.append(count_label)
				content.add_child(_make_buy_row(_pack_qty_key(rarity), int(PACK_BBUCKS_COSTS[clampi(rarity, 0, 2)]), _currency_kind(clampi(rarity, 0, 2)), func() -> void:
								_confirm_pack_to_cart(clampi(rarity, 0, 2))
				, 0.0, 34.0))
				pack_buttons.append(card)
				return card

# --- v151: ОБМЕН ВАЛЮТ — компактные пары «значок -> курс -> значок» ------------
# Порядок пар и курсы прежние: Б$->серебро, серебро->Б$, серебро->золото,
# золото->серебро, Б$->материя, материя->Б$ (материя и Б$ — 1 к 1, v58).

func _make_exchange_panel() -> Control:
				var panel := PanelContainer.new()
				panel.add_theme_stylebox_override("panel", _shop_panel_style(12))
				panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
				var box := VBoxContainer.new()
				box.add_theme_constant_override("separation", 6)
				panel.add_child(box)
				var buttons_row := VBoxContainer.new()
				buttons_row.add_theme_constant_override("separation", 6)
				box.add_child(buttons_row)
				# Б$ -> серебро (2:1).
				var silver_button := _make_exchange_button(
								func(): return UiStyle.make_bbucks_icon(22.0),
								func(): return UiStyle.make_silver_icon(22.0)
				)
				silver_button.pressed.connect(_exchange_silver)
				buttons_row.add_child(silver_button)
				box.set_meta("silver_button", silver_button)
				# v44: ОБРАТНАЯ ПРОДАЖА серебра (серебро -> Б$).
				var sell_silver_button := _make_exchange_button(
								func(): return UiStyle.make_silver_icon(22.0),
								func(): return UiStyle.make_bbucks_icon(22.0)
				)
				sell_silver_button.pressed.connect(_sell_silver)
				buttons_row.add_child(sell_silver_button)
				box.set_meta("sell_silver_button", sell_silver_button)
				# Серебро -> золото (2:1).
				var gold_button := _make_exchange_button(
								func(): return UiStyle.make_silver_icon(22.0),
								func(): return UiStyle.make_gold_icon(22.0)
				)
				gold_button.pressed.connect(_exchange_gold)
				buttons_row.add_child(gold_button)
				box.set_meta("gold_button", gold_button)
				# v44: ОБРАТНАЯ ПРОДАЖА золота (золото -> серебро).
				var sell_gold_button := _make_exchange_button(
								func(): return UiStyle.make_gold_icon(22.0),
								func(): return UiStyle.make_silver_icon(22.0)
				)
				sell_gold_button.pressed.connect(_sell_gold)
				buttons_row.add_child(sell_gold_button)
				box.set_meta("sell_gold_button", sell_gold_button)
				# v42/v58: ПОКУПКА МАТЕРИИ за Б$ (1 к 1).
				var material_button := _make_material_exchange_button()
				material_button.pressed.connect(_exchange_material)
				buttons_row.add_child(material_button)
				box.set_meta("material_button", material_button)
				# v58: ОБРАТНАЯ ПРОДАЖА материи за Б$ (1 к 1).
				var sell_material_button := _make_material_sell_button()
				sell_material_button.pressed.connect(_sell_material)
				buttons_row.add_child(sell_material_button)
				box.set_meta("sell_material_button", sell_material_button)
				_exchange_box = box
				_refresh_exchange_buttons(box)
				return panel

# v151: компактная ПАРА обмена: [значок] курс по центру [значок].
func _make_exchange_button(source_icon_builder: Callable, target_icon_builder: Callable) -> Button:
				var button := _make_exchange_pair_button()
				var row: HBoxContainer = button.get_meta("row")
				var source_icon: Control = source_icon_builder.call()
				source_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				source_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				row.add_child(source_icon)
				var amount_label := Label.new()
				amount_label.text = "%d → %d" % [EXCHANGE_PORTION, EXCHANGE_RECEIVE]
				_style_exchange_amount_label(amount_label)
				row.add_child(amount_label)
				var target_icon: Control = target_icon_builder.call()
				target_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				target_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				row.add_child(target_icon)
				button.set_meta("amount_label", amount_label)
				return button

# v42: кнопка покупки материи: [значок Б$] 100 → 100 [значок М].
func _make_material_exchange_button() -> Button:
				var button := _make_exchange_pair_button()
				var row: HBoxContainer = button.get_meta("row")
				var source_icon: Control = UiStyle.make_bbucks_icon(22.0)
				source_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				source_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				row.add_child(source_icon)
				var amount_label := Label.new()
				amount_label.text = "%d → %d" % [EXCHANGE_PORTION, EXCHANGE_MATERIAL_RECEIVE]
				_style_exchange_amount_label(amount_label)
				row.add_child(amount_label)
				var material_badge := _make_material_badge(22.0)
				material_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(material_badge)
				button.set_meta("amount_label", amount_label)
				return button

# v58: кнопка ПРОДАЖИ материи за Б$ (1 к 1): [значок М] 100 -> 100 [значок Б$].
func _make_material_sell_button() -> Button:
				var button := _make_exchange_pair_button()
				var row: HBoxContainer = button.get_meta("row")
				var material_badge := _make_material_badge(22.0)
				material_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(material_badge)
				var amount_label := Label.new()
				amount_label.text = "%d → %d" % [EXCHANGE_MATERIAL_RECEIVE, EXCHANGE_PORTION]
				_style_exchange_amount_label(amount_label)
				row.add_child(amount_label)
				var source_icon: Control = UiStyle.make_bbucks_icon(22.0)
				source_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				source_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				row.add_child(source_icon)
				button.set_meta("amount_label", amount_label)
				return button

func _make_material_badge(badge_size: float) -> Control:
				# v42: значок материи — сиренево-стальной диск с буквой «М».
				var badge := PanelContainer.new()
				var style := StyleBoxFlat.new()
				style.bg_color = Color(0.55, 0.62, 0.85)
				style.set_corner_radius_all(int(badge_size * 0.45))
				style.set_border_width_all(2)
				style.border_color = Color(0.85, 0.90, 1.00)
				badge.add_theme_stylebox_override("panel", style)
				badge.custom_minimum_size = Vector2(badge_size, badge_size)
				var label := Label.new()
				label.text = "М"
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				label.add_theme_font_size_override("font_size", int(badge_size * 0.5))
				label.add_theme_color_override("font_color", Color(0.08, 0.10, 0.20))
				label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				badge.add_child(label)
				badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
				return badge

func _make_exchange_pair_button() -> Button:
				var button := Button.new()
				# v152: пары обмена чуть крупнее (40px, шрифты и значки больше).
				button.custom_minimum_size = Vector2(0, 40)
				button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				button.focus_mode = Control.FOCUS_NONE
				button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				# v151: тёмная «вставка» с тонкой рамкой; при наведении рамка ярче.
				var pair_normal := StyleBoxFlat.new()
				pair_normal.bg_color = Color(0.02, 0.02, 0.026)
				pair_normal.set_border_width_all(1)
				pair_normal.border_color = Color(1.0, 1.0, 1.0, 0.12)
				pair_normal.set_corner_radius_all(8)
				pair_normal.content_margin_left = 10.0
				pair_normal.content_margin_right = 10.0
				pair_normal.content_margin_top = 5.0
				pair_normal.content_margin_bottom = 5.0
				button.add_theme_stylebox_override("normal", pair_normal)
				var pair_hover := pair_normal.duplicate() as StyleBoxFlat
				pair_hover.bg_color = SHOP_CARD_BG
				pair_hover.border_color = Color(1.0, 1.0, 1.0, 0.3)
				button.add_theme_stylebox_override("hover", pair_hover)
				var pair_pressed := pair_hover.duplicate() as StyleBoxFlat
				pair_pressed.bg_color = Color(0.03, 0.03, 0.038)
				button.add_theme_stylebox_override("pressed", pair_pressed)
				var pair_disabled := pair_normal.duplicate() as StyleBoxFlat
				pair_disabled.border_color = Color(1.0, 1.0, 1.0, 0.05)
				button.add_theme_stylebox_override("disabled", pair_disabled)
				button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
				var row := HBoxContainer.new()
				row.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				row.offset_left = 10.0
				row.offset_right = -10.0
				row.alignment = BoxContainer.ALIGNMENT_CENTER
				row.add_theme_constant_override("separation", 8)
				row.mouse_filter = Control.MOUSE_FILTER_IGNORE
				button.add_child(row)
				button.set_meta("row", row)
				return button

func _style_exchange_amount_label(amount_label: Label) -> void:
				amount_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				amount_label.add_theme_font_size_override("font_size", 15)
				amount_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				amount_label.add_theme_color_override("font_color", SHOP_GOLD)
				amount_label.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _refresh_exchange_buttons(box: Control) -> void:
				if box == null or not is_instance_valid(box):
								return
				var silver_button: Button = box.get_meta("silver_button")
				var gold_button: Button = box.get_meta("gold_button")
				var material_button: Button = box.get_meta("material_button")
				var sell_silver_button: Button = box.get_meta("sell_silver_button")
				var sell_gold_button: Button = box.get_meta("sell_gold_button")
				# v33/v42: суммы выводятся в надписи ВНУТРИ кнопок (текст кнопок пуст).
				# v44: локальные переменные переименованы (не затеняют счётчики шапки).
				var silver_amount_label: Label = silver_button.get_meta("amount_label")
				silver_amount_label.text = "%d → %d" % [EXCHANGE_PORTION, EXCHANGE_RECEIVE]
				var gold_amount_label: Label = gold_button.get_meta("amount_label")
				gold_amount_label.text = "%d → %d" % [EXCHANGE_PORTION, EXCHANGE_RECEIVE]
				var material_label: Label = material_button.get_meta("amount_label")
				material_label.text = "%d → %d" % [EXCHANGE_PORTION, EXCHANGE_MATERIAL_RECEIVE]
				var sell_silver_label: Label = sell_silver_button.get_meta("amount_label")
				sell_silver_label.text = "%d → %d" % [EXCHANGE_RECEIVE, EXCHANGE_PORTION]
				var sell_gold_label: Label = sell_gold_button.get_meta("amount_label")
				sell_gold_label.text = "%d → %d" % [EXCHANGE_RECEIVE, EXCHANGE_PORTION]
				silver_button.disabled = Global.player_bbucks < EXCHANGE_PORTION
				gold_button.disabled = Global.player_silver < EXCHANGE_PORTION
				material_button.disabled = Global.player_bbucks < EXCHANGE_PORTION
				# v58: материя — 1 к 1, добавлена продажа материи за Б$.
				var sell_material_button: Button = box.get_meta("sell_material_button")
				var sell_material_label: Label = sell_material_button.get_meta("amount_label")
				sell_material_label.text = "%d → %d" % [EXCHANGE_MATERIAL_RECEIVE, EXCHANGE_PORTION]
				sell_silver_button.disabled = Global.player_silver < EXCHANGE_RECEIVE
				sell_gold_button.disabled = Global.player_gold < EXCHANGE_RECEIVE
				sell_material_button.disabled = Global.player_material < EXCHANGE_MATERIAL_RECEIVE

func _exchange_silver() -> void:
				if Global.exchange_bbucks_to_silver(EXCHANGE_PORTION):
								AudioManager.play_sfx("click")
								_refresh_currencies()
								_refresh_shop_state()

func _exchange_gold() -> void:
				if Global.exchange_silver_to_gold(EXCHANGE_PORTION):
								AudioManager.play_sfx("click")
								_refresh_currencies()
								_refresh_shop_state()

func _sell_silver() -> void:
								# v44: обратная продажа серебра за B-баксы (50 -> 100).
								if Global.sell_silver_for_bbucks(EXCHANGE_RECEIVE):
																AudioManager.play_sfx("click")
																_refresh_currencies()
																_refresh_shop_state()

func _sell_gold() -> void:
								# v44: обратная продажа золота за серебро (50 -> 100).
								if Global.sell_gold_for_silver(EXCHANGE_RECEIVE):
																AudioManager.play_sfx("click")
																_refresh_currencies()
																_refresh_shop_state()

func _sell_material() -> void:
						# v58: ПРОДАЖА МАТЕРИИ за B-баксы (1 к 1).
						if Global.sell_material_for_bbucks(EXCHANGE_MATERIAL_RECEIVE):
														AudioManager.play_sfx("click")
														_refresh_currencies()
														_refresh_shop_state()
func _exchange_material() -> void:
				# v42: покупка МАТЕРИИ за B-баксы.
				if Global.exchange_bbucks_to_material(EXCHANGE_PORTION, EXCHANGE_MATERIAL_RECEIVE):
								AudioManager.play_sfx("buy")
								_refresh_currencies()
								_refresh_shop_state()

# --- КОРЗИНА ПОКУПОК (v16; с v151 — вид референса) -----------------------------
# Товары копятся в корзине; валюта списывается только «ПОДТВЕРДИТЬ ПОКУПКУ».
# Шапка: «+/- КОРЗИНА» (сворачивает список, v79) и число пунктов справа;
# пункты — тёмные вставки с красным «×»; «ИТОГО» — в золотой рамке;
# «ПОДТВЕРДИТЬ» и «ОЧИСТИТЬ» — в одной строке.

func _make_cart_panel() -> Control:
				var panel := PanelContainer.new()
				var panel_style := _shop_panel_style(12)
				# v151: рамка корзины — золотая (акцент, как в референсе).
				panel_style.border_color = Color(SHOP_GOLD.r, SHOP_GOLD.g, SHOP_GOLD.b, 0.45)
				panel.add_theme_stylebox_override("panel", panel_style)
				var box := VBoxContainer.new()
				box.add_theme_constant_override("separation", 8)
				panel.add_child(box)
				var cart_header := HBoxContainer.new()
				cart_header.add_theme_constant_override("separation", 8)
				box.add_child(cart_header)
				_cart_toggle_button = Button.new()
				_cart_toggle_button.name = "CartToggleButton"
				_cart_toggle_button.focus_mode = Control.FOCUS_NONE
				_cart_toggle_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
				_cart_toggle_button.custom_minimum_size = Vector2(0, 30)
				_cart_toggle_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_cart_toggle_button.add_theme_font_size_override("font_size", 16)
				for state_name in ["normal", "hover", "pressed", "disabled", "focus"]:
								_cart_toggle_button.add_theme_stylebox_override(state_name, StyleBoxEmpty.new())
				_cart_toggle_button.add_theme_color_override("font_color", UiStyle.COLOR_TEXT)
				_cart_toggle_button.add_theme_color_override("font_hover_color", Color(1.0, 0.86, 0.5))
				_cart_toggle_button.pressed.connect(func():
								AudioManager.play_sfx("click")
								_cart_expanded = not _cart_expanded
								_update_cart_expansion()
				)
				cart_header.add_child(_cart_toggle_button)
				_cart_count_label = Label.new()
				_cart_count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
				_cart_count_label.add_theme_font_size_override("font_size", 14)
				_cart_count_label.add_theme_color_override("font_color", UiStyle.COLOR_MUTED)
				_cart_count_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				cart_header.add_child(_cart_count_label)
				_cart_list_area = VBoxContainer.new()
				_cart_list_area.name = "CartListArea"
				_cart_list_area.add_theme_constant_override("separation", 8)
				box.add_child(_cart_list_area)
				_cart_hint_label = Label.new()
				_cart_hint_label.text = LocX.t("the_cart_is_empty_click_a_pack_a_card_price_tag_nor_double_click")
				_cart_hint_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				UiStyle.style_muted(_cart_hint_label, 13)
				_cart_list_area.add_child(_cart_hint_label)
				_cart_scroll = ScrollContainer.new()
				_cart_scroll.name = "CartScroll"
				_cart_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
				_cart_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
				_cart_scroll.custom_minimum_size = Vector2(0, 190)
				_cart_list_area.add_child(_cart_scroll)
				_cart_items_box = VBoxContainer.new()
				_cart_items_box.add_theme_constant_override("separation", 4)
				_cart_items_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_cart_scroll.add_child(_cart_items_box)
				# v151: ИТОГО — тёмная вставка с золотой рамкой: слева «ИТОГО», справа
				# значки валют с числами.
				var totals_frame := PanelContainer.new()
				var totals_style := StyleBoxFlat.new()
				totals_style.bg_color = Color(0.024, 0.024, 0.03)
				totals_style.border_color = Color(SHOP_GOLD.r, SHOP_GOLD.g, SHOP_GOLD.b, 0.4)
				totals_style.set_border_width_all(1)
				totals_style.set_corner_radius_all(6)
				totals_style.content_margin_left = 10.0
				totals_style.content_margin_right = 10.0
				totals_style.content_margin_top = 6.0
				totals_style.content_margin_bottom = 6.0
				totals_frame.add_theme_stylebox_override("panel", totals_style)
				box.add_child(totals_frame)
				_cart_totals_label = HBoxContainer.new()
				_cart_totals_label.add_theme_constant_override("separation", 10)
				totals_frame.add_child(_cart_totals_label)
				# v151: «ПОДТВЕРДИТЬ» и «ОЧИСТИТЬ» — В ОДНОЙ СТРОКЕ (как в референсе).
				var cart_actions := HBoxContainer.new()
				cart_actions.add_theme_constant_override("separation", 6)
				box.add_child(cart_actions)
				_cart_confirm_button = Button.new()
				_cart_confirm_button.text = LocX.t("confirm_purchase")
				_cart_confirm_button.add_theme_font_size_override("font_size", 15)
				_cart_confirm_button.custom_minimum_size = Vector2(0, 36)
				_cart_confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_cart_confirm_button.pressed.connect(_confirm_cart)
				cart_actions.add_child(_cart_confirm_button)
				_cart_clear_button = Button.new()
				_cart_clear_button.text = LocX.t("clear_cart")
				_cart_clear_button.add_theme_font_size_override("font_size", 15)
				_cart_clear_button.custom_minimum_size = Vector2(0, 36)
				_cart_clear_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_cart_clear_button.disabled = true
				_cart_clear_button.pressed.connect(_clear_cart)
				cart_actions.add_child(_cart_clear_button)
				# «ОТМЕНИТЬ ПОКУПКИ» — отменяет покупки текущего захода ПОДТВЕРЖДЕНИЯМИ
				# (валюта возвращается, товары убираются).
				undo_purchases_button = Button.new()
				undo_purchases_button.text = LocX.t("undo_purchases")
				undo_purchases_button.add_theme_font_size_override("font_size", 15)
				undo_purchases_button.custom_minimum_size = Vector2(0, 34)
				undo_purchases_button.tooltip_text = LocX.t("refunds_what_was_spent_and_removes_everything_bought_during_this")
				undo_purchases_button.disabled = true
				undo_purchases_button.pressed.connect(_undo_purchases)
				box.add_child(undo_purchases_button)
				_refresh_cart()
				return panel

func _cart_key(kind: String, card: Variant, rarity: int) -> String:
				if kind == "pack":
								return "pack_%d" % rarity
				# v52: фрагменты/модификаторы — ключ по ВИДУ товара (в "card" лежит строка вида).
				if kind == "item":
								return "item_%s" % str(card)
				return "card_%s" % card.get_progress_key()

func _add_pack_to_cart(rarity: int) -> void:
				# v29/v38: клик по паку кладёт в корзину выбранную ПАЧКУ (количество
				# задаётся строкой покупки под паком); подтверждение больше не нужно.
				if not _pack_affordable(clampi(rarity, 0, 2)):
								return
				_confirm_pack_to_cart(clampi(rarity, 0, 2))

func _pack_affordable(rarity: int) -> bool:
				# v29: пак стоит в валюте своей редкости; v170: пачка должна ещё и
				# ВЛЕЗТЬ В КОРЗИНУ — к её цене прибавляется уже собранная корзина
				# по этой валюте (больше, чем можно купить, набрать нельзя).
				var price := int(PACK_BBUCKS_COSTS[clampi(rarity, 0, 2)])
				var currency_kind := _currency_kind(clampi(rarity, 0, 2))
				var batch := price * _get_qty(_pack_qty_key(clampi(rarity, 0, 2)))
				var in_cart := int(_cart_totals().get(currency_kind, 0))
				match currency_kind:
								"silver":
												return Global.player_silver >= batch + in_cart
								"gold":
												return Global.player_gold >= batch + in_cart
								_:
												return Global.player_bbucks >= batch + in_cart

func _confirm_pack_to_cart(rarity: int) -> void:
				_add_to_cart({
								"kind": "pack",
								"rarity": clampi(rarity, 0, 2),
								"amount": _get_qty(_pack_qty_key(rarity)),
								"price": int(PACK_BBUCKS_COSTS[clampi(rarity, 0, 2)]),
								# v29: валюта списывается по редкости пака.
								"currency": _currency_kind(clampi(rarity, 0, 2)),
				})

# --- Подтверждение покупки нескольких паков (v20) --------------------------------

# v38: панель подтверждения паков удалена — строка покупки под паком
# сразу кладёт выбранную пачку в корзину.

func _add_card_to_cart(data: CardData) -> void:
				if data == null or data.is_team_special or data.defense > 0:
								return
				# v70: ЛИМИТ КОПИЙ — покупка сверх лимита запрещена (лишняя копия
				# распалась бы на фрагменты сразу после выдачи).
				if Global.get_card_copy_limit_left(data) <= 0:
								AudioManager.play_sfx("click")
								return
				if not _card_affordable(data):
								return
				_add_to_cart({
												"kind": "card",
												"card": data,
												"amount": mini(_get_qty(data.get_progress_key()), Global.get_card_copy_limit_left(data)),
								"price": maxi(0, data.price),
								"currency": _currency_kind(data.rarity),
				})

func _add_to_cart(entry: Dictionary) -> void:
				var existing_key := _cart_key(str(entry["kind"]), entry.get("card"), int(entry.get("rarity", 0)))
				for item in _cart:
								if _cart_key(str(item["kind"]), item.get("card"), int(item.get("rarity", 0))) == existing_key:
												var merged_amount := mini(999, int(item["amount"]) + int(entry["amount"]))
												# v70: в корзине нельзя набрать больше лимита копий карты.
												if str(item["kind"]) == "card" and (item.get("card") is CardData):
																				merged_amount = mini(merged_amount, Global.get_card_copy_limit_left(item.get("card")))
												# v170: НЕ ДАЁМ НАБРАТЬ БОЛЬШЕ, ЧЕМ МОЖНО КУПИТЬ: после слияния
												# сумма по валюте товара не должна превышать баланс.
												if not _cart_amount_fits(str(item.get("currency", "bbucks")), maxi(0, int(item.get("price", 0))), int(item["amount"]), merged_amount):
																return
												item["amount"] = merged_amount
												_cart_expanded = true # v79: список раскрывается при добавлении.
												AudioManager.play_sfx("click")
												_refresh_cart()
												return
				# v170: НОВЫЙ пункт тоже не кладётся в корзину СВЕРХ баланса валюты —
				# набрать больше, чем можно купить, нельзя.
				if not _cart_amount_fits(str(entry.get("currency", "bbucks")), maxi(0, int(entry.get("price", 0))), 0, maxi(1, int(entry.get("amount", 1)))):
								return
				_cart.append(entry)
				_cart_expanded = true # v79: список раскрывается при добавлении.
				AudioManager.play_sfx("click")
				_refresh_cart()

# v170: БАЛАНС ВАЛЮТЫ (для проверки «влезет ли корзина в деньги»).
func _currency_balance(currency_kind: String) -> int:
				match currency_kind:
								"silver":
												return Global.player_silver
								"gold":
												return Global.player_gold
								_:
												return Global.player_bbucks

# v170: ПОМЕСТИТСЯ ЛИ КОРЗИНА В БАЛАНС: сумма по валюте, где «old_amount»
# этого товара уже лежит, заменяется на «new_amount» (слияние пунктов).
# Корзину не меняет — годится и ДО добавления, и ДО слияния.
func _cart_amount_fits(currency_kind: String, price: int, old_amount: int, new_amount: int) -> bool:
				var totals := _cart_totals()
				var projected := int(totals.get(currency_kind, 0)) - price * old_amount + price * new_amount
				return projected <= _currency_balance(currency_kind)

func _cart_totals() -> Dictionary:
				var totals := {"bbucks": 0, "silver": 0, "gold": 0}
				for item in _cart:
								var currency := str(item.get("currency", "bbucks"))
								totals[currency] = int(totals.get(currency, 0)) + maxi(0, int(item.get("price", 0))) * maxi(1, int(item.get("amount", 1)))
				return totals

func _refresh_cart() -> void:
				if not is_instance_valid(_cart_items_box):
								return
				for child in _cart_items_box.get_children():
								child.queue_free()
				var has_items := not _cart.is_empty()
				if is_instance_valid(_cart_hint_label):
								_cart_hint_label.visible = not has_items
				for item in _cart:
								# v151: пункт корзины — тёмная вставка с тонкой рамкой; справа красное «×».
								var row_frame := PanelContainer.new()
								var row_style := StyleBoxFlat.new()
								row_style.bg_color = Color(0.024, 0.024, 0.03)
								row_style.border_color = Color(1.0, 1.0, 1.0, 0.1)
								row_style.set_border_width_all(1)
								row_style.set_corner_radius_all(6)
								row_style.content_margin_left = 8.0
								row_style.content_margin_right = 8.0
								row_style.content_margin_top = 5.0
								row_style.content_margin_bottom = 5.0
								row_frame.add_theme_stylebox_override("panel", row_style)
								var row := HBoxContainer.new()
								row.add_theme_constant_override("separation", 6)
								var name_label := Label.new()
								name_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
								name_label.clip_text = true
								name_label.add_theme_font_size_override("font_size", 14)
								if str(item["kind"]) == "pack":
												name_label.text = "%s ×%d" % [LocX.t(PACK_NAMES[clampi(int(item["rarity"]), 0, 2)]), int(item["amount"])]
												row.add_child(name_label)
												var cost := maxi(0, int(item["price"])) * maxi(1, int(item["amount"]))
												row.add_child(UiStyle.make_bbucks_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL))
												var amount_label := Label.new()
												amount_label.text = str(cost)
												amount_label.add_theme_font_size_override("font_size", 14)
												row.add_child(amount_label)
								elif str(item["kind"]) == "item":
												# v52: фрагменты/модификаторы в корзине (валюта — B$).
												name_label.text = "%s ×%d" % [LocX.t(_item_cart_label(str(item.get("card", "")))), int(item["amount"])]
												row.add_child(name_label)
												var item_cost := maxi(0, int(item["price"])) * maxi(1, int(item["amount"]))
												row.add_child(UiStyle.make_bbucks_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL))
												var item_amount_label := Label.new()
												item_amount_label.text = str(item_cost)
												item_amount_label.add_theme_font_size_override("font_size", 14)
												row.add_child(item_amount_label)
								else:
												var card: CardData = item.get("card")
												var rarity := clampi(card.rarity, 0, 2) if card != null else 0
												name_label.text = "%s ×%d" % [LocX.t(card.title) if card != null else "—", int(item["amount"])]
												row.add_child(name_label)
												var card_cost := maxi(0, int(item["price"])) * maxi(1, int(item["amount"]))
												row.add_child(_make_rarity_currency_icon(rarity))
												var card_amount_label := Label.new()
												card_amount_label.text = str(card_cost)
												card_amount_label.add_theme_font_size_override("font_size", 14)
												row.add_child(card_amount_label)
								# v151: красный «×» — убрать товар из корзины (по одному пункту).
								var remove_button := Button.new()
								remove_button.name = "CartRemoveItem"
								remove_button.text = "×"
								remove_button.custom_minimum_size = Vector2(24, 24)
								remove_button.focus_mode = Control.FOCUS_NONE
								remove_button.tooltip_text = LocX.t("remove_from_cart")
								remove_button.add_theme_font_size_override("font_size", 13)
								var remove_style := StyleBoxFlat.new()
								remove_style.bg_color = Color(0.16, 0.09, 0.09)
								remove_style.border_color = Color(0.55, 0.2, 0.2, 0.55)
								remove_style.set_border_width_all(1)
								remove_style.set_corner_radius_all(3)
								for state_name in ["normal", "disabled", "focus"]:
												remove_button.add_theme_stylebox_override(state_name, remove_style)
								var remove_hover := remove_style.duplicate() as StyleBoxFlat
								remove_hover.border_color = Color(0.78, 0.24, 0.24)
								remove_hover.bg_color = Color(0.2, 0.11, 0.11)
								remove_button.add_theme_stylebox_override("hover", remove_hover)
								var remove_pressed := remove_hover.duplicate() as StyleBoxFlat
								remove_pressed.bg_color = Color(0.13, 0.07, 0.07)
								remove_button.add_theme_stylebox_override("pressed", remove_pressed)
								remove_button.add_theme_color_override("font_color", Color(0.78, 0.24, 0.24))
								remove_button.add_theme_color_override("font_hover_color", Color(0.94, 0.35, 0.35))
								var row_cart_key := _cart_key(str(item["kind"]), item.get("card"), int(item.get("rarity", 0)))
								remove_button.pressed.connect(_remove_cart_item_by_key.bind(row_cart_key))
								row.add_child(remove_button)
								row_frame.add_child(row)
								_cart_items_box.add_child(row_frame)
				var totals := _cart_totals()
				if is_instance_valid(_cart_totals_label):
								for child in _cart_totals_label.get_children():
												child.queue_free()
								# v151: слева «ИТОГО», справа значки валют с суммами.
								var totals_caption := Label.new()
								totals_caption.text = LocX.t("total")
								UiStyle.style_muted(totals_caption, 13)
								_cart_totals_label.add_child(totals_caption)
								var totals_spacer := Control.new()
								totals_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
								totals_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
								_cart_totals_label.add_child(totals_spacer)
								for currency_kind in ["bbucks", "silver", "gold"]:
												var total_value := int(totals[currency_kind])
												if total_value <= 0:
																continue
												var enough := true
												match currency_kind:
																"silver":
																				enough = Global.player_silver >= total_value
																"gold":
																				enough = Global.player_gold >= total_value
																_:
																				enough = Global.player_bbucks >= total_value
												var total_row := HBoxContainer.new()
												total_row.add_theme_constant_override("separation", 4)
												var icon := UiStyle.make_bbucks_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL)
												match currency_kind:
																"silver":
																				icon = UiStyle.make_silver_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL)
																"gold":
																				icon = UiStyle.make_gold_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL)
												total_row.add_child(icon)
												var total_number := Label.new()
												total_number.text = str(total_value)
												total_number.add_theme_font_size_override("font_size", 15)
												# v151: суммы золотом; недоступные по деньгам — красным (как раньше).
												total_number.add_theme_color_override("font_color", SHOP_GOLD if enough else Color(0.94, 0.42, 0.36))
												total_row.add_child(total_number)
												_cart_totals_label.add_child(total_row)
				if is_instance_valid(_cart_confirm_button):
								var affordable_confirm := has_items and Global.player_bbucks >= int(totals["bbucks"]) and Global.player_silver >= int(totals["silver"]) and Global.player_gold >= int(totals["gold"])
								_cart_confirm_button.disabled = not affordable_confirm
				if is_instance_valid(_cart_clear_button):
								_cart_clear_button.disabled = not has_items
				# v79/v151: кнопка-заголовок и число пунктов всегда актуальны.
				_update_cart_expansion()
				# v170: строки покупки пересчитываются под наполнение корзины:
				# кнопки гаснут, когда следующая пачка уже «не влезает» по деньгам.
				_refresh_all_buy_rows()

func _update_cart_expansion() -> void:
				# v79/v151: выпадающий список корзины; в шапке «+/- КОРЗИНА» и число пунктов.
				if is_instance_valid(_cart_list_area):
								_cart_list_area.visible = _cart_expanded
				if is_instance_valid(_cart_toggle_button):
								var cart_arrow := "-" if _cart_expanded else "+" # v79: ASCII — есть в любом шрифте.
								_cart_toggle_button.text = "%s %s" % [cart_arrow, LocX.t("cart")]
				if is_instance_valid(_cart_count_label):
								_cart_count_label.text = str(_cart.size())

func _remove_cart_item_by_key(cart_key: String) -> void:
				# v79: убрать ОДИН пункт корзины по его ключу.
				for item_index in range(_cart.size()):
								var item: Dictionary = _cart[item_index]
								if _cart_key(str(item["kind"]), item.get("card"), int(item.get("rarity", 0))) == cart_key:
												_cart.remove_at(item_index)
												AudioManager.play_sfx("click")
												_refresh_cart()
												return

func _confirm_cart() -> void:
				if _cart.is_empty():
								return
				var totals := _cart_totals()
				if Global.player_bbucks < int(totals["bbucks"]) or Global.player_silver < int(totals["silver"]) or Global.player_gold < int(totals["gold"]):
								return
				# Валюта списывается ОДИН раз за всё подтверждение.
				if totals["bbucks"] > 0:
								Global.add_player_bbucks(-int(totals["bbucks"]))
				if totals["silver"] > 0:
								Global.add_player_silver(-int(totals["silver"]))
				if totals["gold"] > 0:
								Global.add_player_gold(-int(totals["gold"]))
				for item in _cart:
								var amount := maxi(1, int(item.get("amount", 1)))
								if str(item["kind"]) == "pack":
												var rarity := clampi(int(item.get("rarity", 0)), 0, 2)
												Global.add_player_pack(rarity, amount)
												# v29: валюта покупки пака — по редкости (для корректной отмены).
												_purchases.append({"kind": "pack", "rarity": rarity, "price": maxi(0, int(item.get("price", 0))), "currency": _currency_kind(rarity), "amount": amount})
								elif str(item["kind"]) == "item":
												# v52: фрагменты/модификаторы — пополняем инвентарь расходников.
												var item_kind := str(item.get("card", ""))
												Global.card_modifier_items[item_kind] = maxi(0, int(Global.card_modifier_items.get(item_kind, 0)) + amount)
												_purchases.append({"kind": "item", "card": item_kind, "amount": amount, "price": maxi(0, int(item.get("price", 0))), "currency": str(item.get("currency", "bbucks"))})
								else:
												var card: CardData = item.get("card")
												if card != null:
																# v70: страховка лимита копий — подтверждение не выдаст копий
																# больше разрешённого остатка.
																var buy_amount := mini(amount, Global.get_card_copy_limit_left(card))
																if buy_amount > 0:
																								Global.add_card_copy(card, buy_amount)
																								_purchases.append({"kind": "card", "card": card, "price": maxi(0, int(item.get("price", 0))), "currency": _currency_kind(card.rarity), "amount": buy_amount})
				_cart.clear()
				AudioManager.play_sfx("buy")
				_refresh_currencies()
				_refresh_shop_state()

func _clear_cart() -> void:
				if _cart.is_empty():
								return
				_cart.clear()
				AudioManager.play_sfx("click")
				_refresh_cart()

# --- КАТАЛОГ ОТДЕЛЬНЫХ КАРТ: группы по редкости в рамках цвета редкости (v19) ---

func _populate() -> void:
				_generation += 1
				var generation := _generation
				_cards = CardDatabase.get_player_cards(true)
				if not is_inside_tree() or generation != _generation:
					return
				_singles_grids.clear()
				for child in _sections_box.get_children():
					child.queue_free()
				# v32: секция расходных модификаторов — первой в каталоге.
				var added_cards := 0
				# v193: ленивая сборка каталога (Scripts/CardCatalogGrid.gd): за один кадр — заглушки
				# ФИНАЛЬНОГО размера плитки (карта 200x280 + строка покупки), настоящие плитки
				# (_make_card_tile) — по бюджету кадра; при пересборке плитки с той же сигнатурой
				# контента не пересоздаются.
				var build_stub := func(data: CardData) -> Control:
					var stub := VBoxContainer.new()
					stub.custom_minimum_size = Vector2(216, 316)
					stub.add_theme_constant_override("separation", 6)
					stub.mouse_filter = Control.MOUSE_FILTER_IGNORE
					stub.add_child(CardCatalogGridScript.make_stub(Vector2(200, 280), LocX.t(str(data.title)), 13, true))
					# Место строки покупки (высота 34px, как в _make_buy_row).
					var row_stub := Control.new()
					row_stub.custom_minimum_size = Vector2(0, 34)
					row_stub.mouse_filter = Control.MOUSE_FILTER_IGNORE
					stub.add_child(row_stub)
					return stub
				var build_tile := func(data: CardData) -> Control:
					return _make_card_tile(data)
				var tile_signature := func(data: CardData) -> String:
					return "%s|%d|%d" % [data.get_progress_key(), maxi(0, data.price), Global.get_owned_card_count(data)]
				# Каталог сгруппирован по редкости: каждая группа — своя секция в рамке
				# цвета редкости, со своей сеткой карт.
				for rarity in range(3):
					var group_cards: Array[CardData] = []
					for data in _cards:
						if data == null or data.is_team_special or data.defense > 0:
							continue
						if clampi(data.rarity, 0, 2) == rarity:
							group_cards.append(data)
					if group_cards.is_empty():
						continue
					var section := _make_rarity_section(rarity)
					_sections_box.add_child(section)
					var grid: HFlowContainer = section.get_meta("grid")
					_singles_grids.append(grid)
					# v151: заголовки групп убраны — секции различаются цветной полосой
					# слева (как в референсе).
					added_cards += group_cards.size()
					CardCatalogGridScript.populate(grid, group_cards, build_stub, build_tile, tile_signature)
					# v68: сборка ОДНИМ КАДРОМ (как в пикере миссии) — порции «по 3
					# карты» растягивали открытие магазина на десятки кадров.
				if added_cards == 0:
					var empty_label := Label.new()
					empty_label.text = LocX.t("no_cards_available_for_direct_purchase_yet")
					empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					empty_label.custom_minimum_size = Vector2(500, 60)
					_sections_box.add_child(empty_label)
				_refresh_shop_state()
				# v37: каталог и все его кнопки создаются ПОСЛЕ первого ThemeManager.apply
				# (в _ready), поэтому в светлой теме они оставались тёмными. Повторное
				# применение темы ПОСЛЕ заполнения перекрашивает все поздние кнопки.
				ThemeManager.apply(self)

# v151: секция редкости — тёмная панель с ЦВЕТНОЙ ПОЛОСОЙ СЛЕВА (референс):
# левая граница 3px цвета редкости. Заголовки групп убраны.
func _make_rarity_section(rarity: int) -> PanelContainer:
				var section := PanelContainer.new()
				var section_style := StyleBoxFlat.new()
				section_style.bg_color = SHOP_PANEL_BG
				section_style.set_corner_radius_all(10)
				section_style.set_border_width_all(1)
				section_style.border_width_left = 3
				var section_line := UiStyle.rarity_color(rarity)
				section_line.a = 0.45
				section_style.border_color = section_line
				section_style.content_margin_left = 12.0
				section_style.content_margin_top = 10.0
				section_style.content_margin_right = 12.0
				section_style.content_margin_bottom = 12.0
				section.add_theme_stylebox_override("panel", section_style)
				var box := VBoxContainer.new()
				box.add_theme_constant_override("separation", 10)
				section.add_child(box)
				var grid := HFlowContainer.new()
				grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				grid.add_theme_constant_override("h_separation", 12)
				grid.add_theme_constant_override("v_separation", 12)
				box.add_child(grid)
				section.set_meta("grid", grid)
				return section

func _make_card_tile(data: CardData) -> VBoxContainer:
				var rarity := clampi(data.rarity, 0, 2)
				var tile := VBoxContainer.new()
				# v151: плитка 216px — в центральную колонну помещается РОВНО 5 плиток
				# в ряд (как в референсе), зазор 12px.
				tile.custom_minimum_size = Vector2(216, 316)
				tile.add_theme_constant_override("separation", 6)
				# Плитка-обёртка принимает ввод: двойной клик ЛКМ — в корзину,
				# ПКМ — окно описания (сама карта ввод не получает).
				var holder := Panel.new()
				holder.custom_minimum_size = Vector2(200, 280)
				holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				holder.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
				holder.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
				holder.gui_input.connect(_on_card_tile_input.bind(data))
# v152: КАРТОЧКА ПРИ НАВЕДЕНИИ НЕМНОГО УВЕЛИЧИВАЕТСЯ — плавный зум вокруг
				# центра и подъём плитки над соседями; при уходе курсора всё возвращается.
				# Масштаб не влияет на раскладку сетки (GridContainer считает минимумы).
				holder.pivot_offset = Vector2(100.0, 140.0)
				holder.mouse_entered.connect(_on_card_tile_hover.bind(holder, true))
				holder.mouse_exited.connect(_on_card_tile_hover.bind(holder, false))
				tile.add_child(holder)
				var card := Card.new()
				card.hide_price_and_energy = true
				# v81: в магазине — СТАНДАРТНАЯ обложка ПЕРВОГО уровня (как в коллекции).
				card.standard_level1_cover = true
				card.setup(data, true)
				card.set_process(false)
				card.price_panel_background_enabled = false
				card.mouse_filter = Control.MOUSE_FILTER_IGNORE
				card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				holder.add_child(card)
				# v151: подпись под картой убрана — имя видно на самой карте; плитка =
				# рисунок + строка покупки (как в референсе).
				tile.add_child(_make_buy_row(data.get_progress_key(), maxi(0, data.price), _currency_kind(rarity), func() -> void:
								_add_card_to_cart(data)
				, 0.0, 34.0))
				tile.set_meta("card", data)
				return tile

# v38: отдельный ценник карты удалён — строка покупки объединяет
# кнопку с ценой пачки и счётчик количества.
# v152: плавный зум плитки каталога при наведении (отзыв №6): карточка
# слегка увеличивается и приподнимается над соседями, при уходе — обратно.
func _on_card_tile_hover(holder: Control, hovered: bool) -> void:
				if not is_instance_valid(holder):
								return
				var old_tween: Variant = holder.get_meta("zoom_tween") if holder.has_meta("zoom_tween") else null
				if old_tween is Tween and (old_tween as Tween).is_valid():
								(old_tween as Tween).kill()
				holder.z_index = 20 if hovered else 0
				var zoom_tween := create_tween()
				zoom_tween.set_parallel(true)
				zoom_tween.tween_property(holder, "scale", Vector2(1.06, 1.06) if hovered else Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				zoom_tween.tween_property(holder, "modulate", Color(1.06, 1.06, 1.06) if hovered else Color.WHITE, 0.14)
				holder.set_meta("zoom_tween", zoom_tween)

func _on_card_tile_input(event: InputEvent, data: CardData) -> void:
				if not (event is InputEventMouseButton) or not event.pressed:
								return
				if event.button_index == MOUSE_BUTTON_LEFT and event.double_click:
								# Двойной клик по карте — в корзину (как клик по ценнику).
								_add_card_to_cart(data)
				elif event.button_index == MOUSE_BUTTON_RIGHT:
								# ПКМ по карте — окно с кратким описанием и превью (v19).
								_open_card_info_popup(data)

# --- ОКНО ОПИСАНИЯ КАРТЫ (ПКМ по карте, v19) ------------------------------------

func _open_card_info_popup(data: CardData) -> void:
				_close_card_info_popup()
				if data == null:
								return
				AudioManager.play_sfx("click")
				var popup_root := Control.new()
				popup_root.name = "CardInfoPopup"
				popup_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				popup_root.theme = UiStyle.make_theme()
				add_child(popup_root)
				_info_popup_root = popup_root
				var dimmer := ColorRect.new()
				dimmer.color = Color(0.0, 0.0, 0.0, 0.62)
				dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
				dimmer.gui_input.connect(_on_info_popup_dimmer_input)
				popup_root.add_child(dimmer)
				var panel := PanelContainer.new()
				panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
				panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
				panel.grow_vertical = Control.GROW_DIRECTION_BOTH
				panel.add_theme_stylebox_override("panel", UiStyle.panel_style(UiStyle.COLOR_PANEL_2, 14, UiStyle.COLOR_LINE_STRONG))
				popup_root.add_child(panel)
				var margin := MarginContainer.new()
				for side in ["left", "top", "right", "bottom"]:
								margin.add_theme_constant_override("margin_" + side, 18)
				panel.add_child(margin)
				var body := HBoxContainer.new()
				body.add_theme_constant_override("separation", 20)
				margin.add_child(body)
				# ПРЕВЬЮ КАРТЫ слева: крупнее обычной (x1.3), как в коллекции.
				var preview_holder := Control.new()
				preview_holder.custom_minimum_size = Vector2(260, 364)
				preview_holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				body.add_child(preview_holder)
				var preview := Card.new()
				preview.hide_price_and_energy = true
				preview.price_panel_background_enabled = false
				preview.level_stars_enabled = false
				preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
				# v81: превью — СТАНДАРТНАЯ обложка ПЕРВОГО уровня (как на плитках).
				preview.standard_level1_cover = true
				preview.setup(data, false, true, false)
				preview.position = Vector2.ZERO
				preview.pivot_offset = Vector2.ZERO
				preview.scale = Vector2(1.3, 1.3)
				preview_holder.add_child(preview)
				# Краткое описание справа (прокручивается, если не влезло).
				var scroll := ScrollContainer.new()
				scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
				scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
				scroll.custom_minimum_size = Vector2(430, 470)
				body.add_child(scroll)
				var content := VBoxContainer.new()
				content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				content.add_theme_constant_override("separation", 10)
				scroll.add_child(content)
				var title := Label.new()
				title.text = LocX.t(data.title)
				title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				UiStyle.style_heading(title, 28)
				content.add_child(title)
				var rarity_label := Label.new()
				rarity_label.text = Global.get_rarity_name(data.rarity)
				UiStyle.style_rarity_label(rarity_label, data.rarity, 15)
				content.add_child(rarity_label)
				var price_row := HBoxContainer.new()
				price_row.add_theme_constant_override("separation", 8)
				content.add_child(price_row)
				price_row.add_child(_make_rarity_currency_icon(data.rarity))
				var price_label := Label.new()
				price_label.text = str(maxi(0, data.price))
				price_label.add_theme_font_size_override("font_size", 17)
				price_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				price_row.add_child(price_label)
				var price_hint := Label.new()
				price_hint.text = LocX.t("click_the_price_tag_or_double_click_a_card_to_add_to_the_cart")
				UiStyle.style_muted(price_hint, 12)
				price_hint.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				price_row.add_child(price_hint)
				# Краткое описание: полное описание, при пустом — краткая строка карты.
				var desc_text := LocX.t(data.description)
				if desc_text.strip_edges().is_empty():
								desc_text = LocX.t(data.short_description)
				if desc_text.strip_edges().is_empty():
								desc_text = LocX.t("no_description")
				var desc := Label.new()
				desc.text = desc_text
				desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				desc.add_theme_font_size_override("font_size", 15)
				content.add_child(desc)
				if not data.card_traits.is_empty():
								var perks_caption := Label.new()
								perks_caption.text = LocX.t("perks_2")
								UiStyle.style_heading(perks_caption, 17)
								content.add_child(perks_caption)
# v152: скрытые параметры (MILF/TEEN/CURVY/PETITE) в списке перков НЕ
								# показываются: «скрытый» — значит скрыт, о его наличии игра не сообщает.
								for trait_id in data.card_traits:
												if CardData.HIDDEN_PARAM_TRAITS.has(int(trait_id)):
																continue
												var perk := Label.new()
												perk.text = "• " + LocX.trait_info(int(trait_id))
												perk.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
												perk.add_theme_font_size_override("font_size", 14)
												content.add_child(perk)
				var close := Button.new()
				close.text = LocX.t("close")
				close.custom_minimum_size = Vector2(0, 46)
				close.add_theme_font_size_override("font_size", 15)
				close.pressed.connect(_close_card_info_popup)
				content.add_child(close)

func _on_info_popup_dimmer_input(event: InputEvent) -> void:
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
								_close_card_info_popup()

func _close_card_info_popup() -> void:
				if is_instance_valid(_info_popup_root):
								_info_popup_root.queue_free()
				_info_popup_root = null

# --- Прочее ---------------------------------------------------------------------

func _make_rarity_currency_icon(rarity: int) -> Control:
				# Значок валюты карты по редкости: обычная — B-баксы, серебряная —
				# серебро, золотая — золото.
				match clampi(rarity, 0, 2):
								1:
												return UiStyle.make_silver_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL)
								2:
												return UiStyle.make_gold_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL)
								_:
												return UiStyle.make_bbucks_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL)

func _card_affordable(data: CardData) -> bool:
				# v170: как у паков — выбранная пачка копий должна ВЛЕЗТЬ В КОРЗИНУ
				# (цена пачки + уже собранная корзина по валюте карты).
				if data == null:
								return false
				var price := maxi(0, data.price)
				var currency_kind := _currency_kind(clampi(data.rarity, 0, 2))
				var batch := price * _get_qty(data.get_progress_key())
				var in_cart := int(_cart_totals().get(currency_kind, 0))
				match currency_kind:
								"silver":
												return Global.player_silver >= batch + in_cart
								"gold":
												return Global.player_gold >= batch + in_cart
								_:
												return Global.player_bbucks >= batch + in_cart

func _currency_kind(rarity: int) -> String:
				match clampi(rarity, 0, 2):
								1:
												return "silver"
								2:
												return "gold"
								_:
												return "bbucks"

func _undo_purchases() -> void:
				# Отмена всех подтверждённых покупок, сделанных за текущий заход в
				# магазин: валюта возвращается (каждая — своя), купленные паки и карты
				# убираются. Записи хранят количество («amount») — корзина кладёт сразу
				# несколько штук одной записью.
				if _purchases.is_empty():
								return
				var refund_bbucks := 0
				var refund_silver := 0
				var refund_gold := 0
				for purchase in _purchases:
								var amount := maxi(1, int(purchase.get("amount", 1)))
								var unit_price := maxi(0, int(purchase.get("price", 0)))
								match str(purchase.get("currency", "bbucks")):
												"silver":
																refund_silver += unit_price * amount
												"gold":
																refund_gold += unit_price * amount
												_:
																refund_bbucks += unit_price * amount
								if str(purchase.get("kind", "")) == "pack":
												Global.add_player_pack(int(purchase.get("rarity", 0)), -amount)
								elif str(purchase.get("kind", "")) == "item":
												# v52: возвращённые товары убираются из инвентаря расходников.
												var item_kind := str(purchase.get("card", ""))
												Global.card_modifier_items[item_kind] = maxi(0, int(Global.card_modifier_items.get(item_kind, 0)) - amount)
								elif str(purchase.get("kind", "")) == "card":
												var card: CardData = purchase.get("card")
												if card != null:
																for _copy_index in range(amount):
																				Global.remove_card_copy(card)
				_purchases.clear()
				if refund_bbucks > 0:
								Global.add_player_bbucks(refund_bbucks)
				if refund_silver > 0:
								Global.add_player_silver(refund_silver)
				if refund_gold > 0:
								Global.add_player_gold(refund_gold)
				AudioManager.play_sfx("click")
				_refresh_currencies()
				_refresh_shop_state()

func _refresh_shop_state() -> void:
				# Доступность покупок, цены и счётчики — без пересборки каталога.
				for rarity in range(pack_buttons.size()):
								var button := pack_buttons[rarity]
								if is_instance_valid(button):
												# v29/v38: доступность пака — в валюте его редкости; цена и
												# количество живут в строке покупки (_refresh_buy_row).
												button.disabled = not _pack_affordable(rarity)
												button.modulate = Color(0.55, 0.55, 0.55) if button.disabled else Color.WHITE
				for rarity in range(pack_count_labels.size()):
								var count_label := pack_count_labels[rarity]
								if is_instance_valid(count_label):
												var count := Global.get_player_pack_count(rarity)
												count_label.text = LocX.t("in_inventory_d") % count
				if is_instance_valid(undo_purchases_button):
								var purchase_count := _purchases.size()
								undo_purchases_button.disabled = purchase_count == 0
								undo_purchases_button.text = LocX.t("undo_purchases_d") % purchase_count if purchase_count > 0 else LocX.t("undo_purchases")
				for grid in _singles_grids:
								if is_instance_valid(grid):
												for child in grid.get_children():
																_refresh_single_tile(child)
				# v70: строки покупки обновляются тоже (лимит копий/цены).
				_refresh_all_buy_rows()
				# Кнопки обмена и корзина.
				_refresh_exchange_buttons(_exchange_box)
				# v42: подсказки товаров (название/описание/запас) — у обеих панелей.
				_refresh_stock_tooltips(_modifier_section)
				_refresh_stock_tooltips(_fragments_section)
				_refresh_cart()

func _refresh_single_tile(tile: Control) -> void:
				# Обновляет доступность ценника отдельной карты на месте.
				# Карта хранится в мета «card» кнопки-ценника.
				var vbox := tile as VBoxContainer
				if vbox == null:
								return
				for child in vbox.get_children():
								var button := child as Button
								if button == null or not button.has_meta("card"):
												continue
								var card_data: CardData = button.get_meta("card")
								if card_data == null:
												continue
								# v70: ценник гаснет и при достигнутом лимите копий карты.
								button.disabled = not _card_affordable(card_data) or Global.get_card_copy_limit_left(card_data) <= 0

func _unhandled_input(event: InputEvent) -> void:
				if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
								# Сначала закрывается окно описания карты (если открыто), и только
								# повторный Esc возвращает в меню.
								if is_instance_valid(_info_popup_root):
												var popup_viewport := get_viewport()
												if popup_viewport != null:
																popup_viewport.set_input_as_handled()
												_close_card_info_popup()
												return
								# Вьюпорт сохраняем ДО смены сцены: после change_scene_to_file узел
								# покидает дерево, и get_viewport() вернёт null (источник краша).
								var viewport := get_viewport()
								if viewport != null:
												viewport.set_input_as_handled()
								get_tree().change_scene_to_file("res://MainMenu.tscn")


# --- v32: СЕКЦИЯ МОДИФИКАТОРОВ ----------------------------------------------
# Расходные предметы: защиты/урон усиливают КОНКРЕТНУЮ карту в следующем
# бою (накладываются во вкладке «УЛУЧШЕНИЯ И УРОВЕНЬ» кабинета), опыт и
# валюта удваивают награду СЛЕДУЮЩЕГО боя целиком.

func _load_modifier_icon(kind: String) -> Texture2D:
				# v35: картинка модификатора лежит в assets/Pics/Modifiers/<код>/icon.png;
				# если картинки нет — секция остаётся текстовой.
				# v37: у новых видов защиты своя папка, а пока её нет — картинка
				# старой «защиты» (assets/Pics/Modifiers/defense/).
				# v149: МИПМАПЫ значков модификаторов (отзыв №3): показ 72px из исходника
				# ~256px — уменьшение без мипмапов «звенит». Порог 512/768 из v146 не
				# подходит (исходник бывает меньше) — мипмапы генерируются ВСЕГДА,
				# фильтр ставится на узлах-картинках (секции модификаторов/фрагментов).
				var icon_path := "res://assets/Pics/Modifiers/%s/icon.png" % kind
				if not ResourceLoader.exists(icon_path, "Texture2D"):
								if kind == "defense_back" or kind == "defense_front":
												var fallback_path := "res://assets/Pics/Modifiers/defense/icon.png"
												if ResourceLoader.exists(fallback_path, "Texture2D"):
																return CardDatabase.texture_with_mipmaps_always(load(fallback_path) as Texture2D)
								return null
				return CardDatabase.texture_with_mipmaps_always(load(icon_path) as Texture2D)

# --- v151: УНИВЕРСАЛЬНЫЕ ФРАГМЕНТЫ — сетка 2 колонки (правая колонна) ----------

func _make_fragments_section() -> Control:
				var panel := PanelContainer.new()
				panel.add_theme_stylebox_override("panel", _shop_panel_style(12))
				var box := VBoxContainer.new()
				box.add_theme_constant_override("separation", 8)
				panel.add_child(box)
				var heading := Label.new()
				heading.text = LocX.t("universal_card_fragments")
				UiStyle.style_heading(heading, 17)
				heading.add_theme_color_override("font_color", SHOP_GOLD)
				box.add_child(heading)
				var fragment_products := [
								{"kind": "frag_common", "label": "common"},
								{"kind": "frag_silver", "label": "silver"},
								{"kind": "frag_gold", "label": "gold"},
				]
				var grid := GridContainer.new()
				# v152: три ячейки в ряд (модификаторы и фрагменты).
				grid.columns = 3
				grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				grid.add_theme_constant_override("h_separation", 8)
				grid.add_theme_constant_override("v_separation", 8)
				box.add_child(grid)
				var product_icons: Dictionary = {}
				var stock_labels: Dictionary = {}
				for product in fragment_products:
								var kind := str(product["kind"])
								var item := _make_shop_item_cell(kind)
								grid.add_child(item)
								product_icons[kind] = item.get_meta("icon")
								stock_labels[kind] = item.get_meta("stock_label")
				panel.set_meta("product_icons", product_icons)
				panel.set_meta("stock_labels", stock_labels)
				_refresh_stock_tooltips(panel)
				return panel

# v153: ОДНА ЯЧЕЙКА ТОВАРА (модификатор/фрагмент): квадратная теперь НЕ ЯЧЕЙКА,
# А ЗОНА КАРТИНКИ — рисунок товара на всю ширину ячейки, зона вытянута вниз до
# квадрата (~117x118); v170: число «в запасе» — бейдж в правом верхнем углу
# зоны (поверх картинки), под зоной — только строка покупки.
func _make_shop_item_cell(kind: String) -> PanelContainer:
				var item_frame := PanelContainer.new()
				var item_style := StyleBoxFlat.new()
				item_style.bg_color = Color(0.024, 0.024, 0.03)
				item_style.border_color = Color(1.0, 1.0, 1.0, 0.08)
				item_style.set_border_width_all(1)
				item_style.set_corner_radius_all(8)
				item_style.content_margin_left = 8.0
				item_style.content_margin_right = 8.0
				item_style.content_margin_top = 8.0
				item_style.content_margin_bottom = 8.0
				item_frame.add_theme_stylebox_override("panel", item_style)
				item_frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var item_box := VBoxContainer.new()
				item_box.alignment = BoxContainer.ALIGNMENT_CENTER
				item_box.add_theme_constant_override("separation", 4)
				item_frame.add_child(item_box)
				var icon_texture: Texture2D = _load_modifier_icon(kind)
				# v153: ЗОНА ТОВАРА — подложка с тонкой рамкой на ВСЮ ширину ячейки
				# и высотой 118px (квадрат при ширине ячейки ~117px). Картинка
				# занимает всю ширину зоны: слева и справа от рисунка пустых полей
				# больше нет. Под зоной — запас и строка покупки.
				var zone := Panel.new()
				var zone_style := StyleBoxFlat.new()
				zone_style.bg_color = Color(0.05, 0.05, 0.062)
				zone_style.border_color = Color(1.0, 1.0, 1.0, 0.12)
				zone_style.set_border_width_all(1)
				zone_style.set_corner_radius_all(8)
				zone.add_theme_stylebox_override("panel", zone_style)
				zone.custom_minimum_size = Vector2(0, 118)
				zone.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				# Сияние товара — радиальный градиент НА ВСЮ зону (раньше
				# кружок-аура 60px): центр сияния совпадает с центром картинки —
				# обе по центру квадрата зоны.
				var halo := TextureRect.new()
				var halo_gradient := Gradient.new()
				halo_gradient.set_color(0, Color(0.85, 0.80, 0.66, 0.26))
				halo_gradient.set_color(1, Color(0.85, 0.80, 0.66, 0.0))
				halo_gradient.add_point(0.55, Color(0.85, 0.80, 0.66, 0.10))
				var halo_texture := GradientTexture2D.new()
				halo_texture.gradient = halo_gradient
				halo_texture.fill = GradientTexture2D.FILL_RADIAL
				halo_texture.fill_from = Vector2(0.5, 0.5)
				halo_texture.fill_to = Vector2(0.5, 1.0)
				halo_texture.width = 256
				halo_texture.height = 256
				halo.texture = halo_texture
				halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				halo.stretch_mode = TextureRect.STRETCH_SCALE
				halo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
				zone.add_child(halo)
				if icon_texture == null and Global.UNIVERSAL_FRAGMENT_KINDS.has(kind):
								# Картинки нет — прежняя фигура-полоса цвета фрагмента,
								# крупнее (96x44 вместо 54x30) и ровно по центру зоны.
								var shape_holder := CenterContainer.new()
								shape_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
								shape_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
								var shape := UiStyle.make_fragment_shape_icon(Global.UNIVERSAL_FRAGMENT_LEVEL_COLORS.get(kind, Color(0.8, 0.8, 0.8)), Vector2(96.0, 44.0))
								shape_holder.add_child(shape)
								zone.add_child(shape_holder)
				else:
								var icon_rect := TextureRect.new()
								icon_rect.texture = icon_texture
								# v149: мипмапы картинки товара — фильтр на узле-картинке.
								icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
								# v153: картинка растянута НА ВСЮ ЗОНУ (Panel не контейнер —
								# анкоры full rect), рисунок по центру с сохранением
								# пропорций; отступ 3px от рамки зоны.
								icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
								icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
								icon_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
								icon_rect.offset_left = 3.0
								icon_rect.offset_top = 3.0
								icon_rect.offset_right = -3.0
								icon_rect.offset_bottom = -3.0
								icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
								zone.add_child(icon_rect)
				item_box.add_child(zone)
				# v170: количество «в запасе» — БЕЙДЖ В ПРАВОМ ВЕРХНЕМ УГЛУ ЗОНЫ,
				# ПОВЕРС картинки товара (раньше — цифра ПОД модификатором).
				var stock_label := Label.new()
				stock_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				stock_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				stock_label.add_theme_font_size_override("font_size", 12)
				stock_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.82))
				stock_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var badge_style := StyleBoxFlat.new()
				badge_style.bg_color = Color(0.024, 0.024, 0.03, 0.82)
				badge_style.border_color = Color(SHOP_GOLD.r, SHOP_GOLD.g, SHOP_GOLD.b, 0.65)
				badge_style.set_border_width_all(1)
				badge_style.set_corner_radius_all(6)
				badge_style.content_margin_left = 6.0
				badge_style.content_margin_right = 6.0
				badge_style.content_margin_top = 2.0
				badge_style.content_margin_bottom = 2.0
				stock_label.add_theme_stylebox_override("normal", badge_style)
				stock_label.text = str(maxi(0, Global.get_card_modifier_item_count(kind)))
				zone.add_child(stock_label)
				stock_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 4)
				var buy_row := _make_buy_row("mod_" + kind, int(Global.CARD_MODIFIER_COSTS.get(kind, 120)), "bbucks", func() -> void:
								_add_item_to_cart(kind)
				, 0.0, 34.0)
				item_box.add_child(buy_row)
				item_frame.set_meta("icon", zone)
				item_frame.set_meta("stock_label", stock_label)
				return item_frame

# --- v42: ТОВАРЫ В ОДНУ СТРОКУ С ПОДСКАЗКАМИ -----------------------------------
# Название товара, его описание и запас — во всплывающей подсказке КАРТИНКИ.
func _product_tooltip(kind: String) -> String:
				var titles := {
								"defense_front": "front_defense_boost",
								"defense_back": "back_defense_boost",
								"attack": "usilenie_ataki",
								"xp": "smotri_i_uchis",
								"frag_common": "ОБЫЧНЫЕ ФРАГМЕНТЫ",
								"frag_silver": "СЕРЕБРЯНЫЕ ФРАГМЕНТЫ",
								"frag_gold": "ЗОЛОТЫЕ ФРАГМЕНТЫ",
				}
				var descriptions := {
								"defense_front": "Добавляет бонус к передней защите карты в бою. Значок списывается после боя.",
								"defense_back": "Добавляет бонус к задней защите карты в бою. Значок списывается после боя.",
								"attack": "Добавляет бонус к атаке карты в бою. Значок списывается после боя.",
								"xp": "Два применения: при старте боя удваивает опыт за этот бой; либо перетащите предмет на карту на столе кабинета — копия сразу получит опыт (половину нормы до следующего уровня).",
								"frag_common": "Универсальный фрагмент обычной редкости: перетащите на карту — добавит ей один фрагмент (обычные карты).",
								"frag_silver": "Универсальный фрагмент серебряной редкости: перетащите на карту — добавит ей один фрагмент (обычные и серебряные карты).",
								"frag_gold": "Универсальный фрагмент золотой редкости: перетащите на карту — добавит ей один фрагмент (любая карта).",
				}
				var text := LocX.t(str(titles.get(kind, kind)))
				var description := LocX.t(str(descriptions.get(kind, "")))
				if not description.is_empty():
								text += "\n" + description
				text += "\n" + LocX.t("in_stock_d_2") % Global.get_card_modifier_item_count(kind)
				return text

func _refresh_stock_tooltips(panel: Control) -> void:
				if panel == null or not is_instance_valid(panel) or not panel.has_meta("product_icons"):
								return
				var icons: Dictionary = panel.get_meta("product_icons")
				for kind in icons.keys():
								var icon_control: Control = icons[kind]
								if is_instance_valid(icon_control):
												icon_control.tooltip_text = _product_tooltip(str(kind))
				# v170: число в запасе — БЕЙДЖ В ПРАВОМ ВЕРХНЕМ УГЛУ картинки товара
				# (раньше — цифра под модификатором): после смены текста бейдж снова
				# прижимается к углу — размер ярлыка зависит от текста.
				if panel.has_meta("stock_labels"):
								var stock_labels: Dictionary = panel.get_meta("stock_labels")
								for kind in stock_labels.keys():
												var stock_label: Variant = stock_labels[kind]
												if stock_label is Label and is_instance_valid(stock_label):
																(stock_label as Label).text = str(maxi(0, Global.get_card_modifier_item_count(str(kind))))
																(stock_label as Label).set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT, Control.PRESET_MODE_MINSIZE, 4)

func _make_modifiers_section() -> PanelContainer:
				var section := PanelContainer.new()
				section.add_theme_stylebox_override("panel", _shop_panel_style(12))
				var box := VBoxContainer.new()
				box.add_theme_constant_override("separation", 8)
				section.add_child(box)
				var heading := Label.new()
				heading.text = LocX.t("modifiers")
				UiStyle.style_heading(heading, 17)
				heading.add_theme_color_override("font_color", SHOP_GOLD)
				box.add_child(heading)
				# v151: товары — СЕТКА (3 колонки): картинка в кружке; v170: число
				# в запасе — бейдж справа вверху картинки, строка покупки с количеством.
				var grid := GridContainer.new()
				# v152: три ячейки в ряд (модификаторы и фрагменты).
				grid.columns = 3
				grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				grid.add_theme_constant_override("h_separation", 8)
				grid.add_theme_constant_override("v_separation", 8)
				box.add_child(grid)
				var products: Array[Dictionary] = [
								{"kind": "defense_front", "title": LocX.t("front_defense_boost")},
								{"kind": "defense_back", "title": LocX.t("back_defense_boost")},
								{"kind": "attack", "title": LocX.t("usilenie_ataki")},
								{"kind": "xp", "title": LocX.t("smotri_i_uchis")},
				]
				var product_icons: Dictionary = {}
				var stock_labels: Dictionary = {}
				for product in products:
								var kind := str(product["kind"])
								var item := _make_shop_item_cell(kind)
								grid.add_child(item)
								product_icons[kind] = item.get_meta("icon")
								stock_labels[kind] = item.get_meta("stock_label")
				section.set_meta("product_icons", product_icons)
				section.set_meta("stock_labels", stock_labels)
				_refresh_stock_tooltips(section)
				return section


# --- v52: ФРАГМЕНТЫ/МОДИФИКАТОРЫ В КОРЗИНЕ -------------------------------------

const ITEM_CART_LABELS := {
				"frag_common": "ОБЫЧНЫЕ ФРАГМЕНТЫ",
				"frag_silver": "СЕРЕБРЯНЫЕ ФРАГМЕНТЫ",
				"frag_gold": "ЗОЛОТЫЕ ФРАГМЕНТЫ",
				"defense_front": "front_defense_boost",
				"defense_back": "back_defense_boost",
				"attack": "usilenie_ataki",
				"xp": "smotri_i_uchis",
}

func _item_cart_label(kind: String) -> String:
				return str(ITEM_CART_LABELS.get(kind, kind.to_upper()))

func _add_item_to_cart(kind: String) -> void:
				# v52: фрагменты и модификаторы кладутся В КОРЗИНУ (как паки и карты):
				# валюта списывается ОДИН раз при подтверждении всей корзины.
				var qty := maxi(1, _get_qty("mod_" + kind))
				var price := maxi(0, int(Global.CARD_MODIFIER_COSTS.get(kind, 120)))
				_add_to_cart({"kind": "item", "card": kind, "amount": qty, "price": price, "currency": "bbucks"})
				_refresh_stock_tooltips(_modifier_section)
				_refresh_stock_tooltips(_fragments_section)
