# v171: ВЕЕР КОПИЙ НЕ ЗАХОДИТ ЗА РАМКУ — панель коллекции чуть шире
# (минимум 1256px вместо 1224px), а сеткам плиток («КАРТЫ» и «ФРАГМЕНТЫ»)
# запрещено занимать последние 34px у правого края: веер копий плиток
# последнего столбца (вылет ~29px вправо за карту) остаётся ВНУТРИ рамки
# при любой ширине окна; столбцы вкладок выровнены, как раньше.
# v152: СВЕЧЕНИЕ ПРИ НАВЕДЕНИИ НА ПЛИТКУ КОЛЛЕКЦИИ (отзыв №6): аура плитки (радиальное свечение цвета редкости) плавно разгорается тёплым светом, при уходе курсора гаснет; подсветка фона, подъём плитки и весь функционал (выбор, веер копий, перетаскивание) не менялись.

# v150: ЛАГ ДО ОТКРЫТИЯ ЭКРАНА ЗАГРУЗКИ УСТРАНЁН: (1) _ready показывает экран загрузки и ЗАВЕРШАЕТСЯ — весь интерфейс кабинета строится на СЛЕДУЮЩИЙ кадр в новом _build_ui_deferred (оверлей отрисовывается первым же кадром после клика; раньше вся разметка строилась в кадре клика и задерживала его показ); (2) MainMenu.gd прогревает скрипт кабинета ЗАРАНЕЕ (_warm_player_room_script — компиляция 5600+ строк уходит из кадра клика). Состав, порядок и вид интерфейса НЕ изменились; точечные сигналы инвентаря до построения интерфейса игнорируются (_ui_built) — их закрывает полная сборка. Функционал не изменился.
# v146: (отзыв №7) УЛУЧШЕНИЕ КАРТ БЕЗ ПАУЗЫ: анимация слияния стартует СРАЗУ (оверлей + обёртки + твин подлёта), применение данных улучшения и пересинхронизация плиток — на СЛЕДУЮЩЕМ кадре (раньше всё делалось в одном кадре до первой отрисовки — «карты лежали в ожидании анимации»).
# v81: бейдж «ГЛАВНАЯ КАРТА» — только у РАСКРЫТОЙ карты (в свёрнутом варианте подписи нет); счётчик фрагментов на панели фрагментов меняется при выкладывании осколков на стол и при переносе (универсальные значки тоже); экран загрузки кабинета — панель энергии прижата к правому краю, как в бою;
# v79: меню действий в кабинете выше карт (popup z_index 500); сборка на столе БЕЗ диалога «ЛИМИТ КОПИЙ» — лишняя копия сама распадается на фрагменты (кроме магазина); исправлено предупреждение UNREACHABLE_CODE в _tile_content_signature (v77-блок стоял после return — дешёвая сигнатура фрагментов снова работает).
# v78: hotfix - Godot 4.7.2 ne prinimaet "for _ in ..." ("Expected loop variable name after for") - ciklam dany imena.
# v77: затемнение ТОЛЬКО копии на столе (не всех копий); вкладка «ФРАГМЕНТЫ» — геометрия ячеек как у «КАРТ» и быстрая загрузка; сборка на столе — следующий кусок по порядку, одна последовательная стопка с разными обложками, результат — карта пропорционально долям осколков.
# v75: hotfix — удалён продублированный заголовок «if fragment_mode:» (первый if был без тела, Godot: Expected indented block after if block).
# v74: вкладка «ФРАГМЕНТЫ» показывает осколки РАЗОБРАННЫМИ (как при переносе); перетаскивание ОДНОГО осколка (Shift — все; опыт по Shift+ЛКМ на «КАРТАХ» не тронут); на столе стопки РАЗНЫХ карт; осколки не списываются при переносе; сборка: 10% провал (всё гибнет), 90% — редкость по долям осколков, смесь -> СЛУЧАЙНАЯ карта с анимацией; _await_tween_safe считает КАДРЫ (настоящая причина зависания апгрейда); буст двух карт 3 уровня виден сразу.
# v73: аудит — удалены 9 мёртвых функций; кэш uid-представителя в видимости плиток; предзагрузка DragVisual и star.png.
# v72: пара 3 уровня — кнопка «БУСТ КАРТЫ» без проверки опыта; карта на панели действий сразу исчезает из коллекции; анимация слияния получила тайм-ауты await и защиту от устаревшего таймера (зависание при прокачке).
# v71: плитка карты прячется из коллекции СРАЗУ при переносе на стол, а карта, слетевшая со стола, сразу возвращается в список; анимация апгрейда — НАД плитками коллекции; вертикальный отступ плиток от границы зоны; пак на столе ещё крупнее (262x366); предупреждения PlayerRoom.gd:1183 и :4980 устранены (неиспользуемый параметр переименован в _grid, недостижимый устаревший блок удалён);
# v70: экран загрузки кабинета — БУКВАЛЬНО панель энергии (те же буквы и то же положение, без надписи по центру); кнопка «раскрыть» на 30px левее; карта на панели действий убирается из коллекции; страховка зависания анимации слияния (таймер 12 с); бросок копии «на себя» больше не делает её главной; полоса опыта группы — опыт копии-представителя; пак на столе крупнее (175x244);
# v67: кнопка «раскрыть/свернуть копии» — её ПРАВЫЙ КРАЙ ровно по ПРАВОМУ КРАЮ ВЕЕРА в спокойном состоянии (вертикаль не тронута); экран загрузки кабинета — В ТОЧНОСТИ ПАНЕЛЬ ЭНЕРГИИ из боя (тот же вид и ТО ЖЕ ПОЛОЖЕНИЕ, прогресс — БЕЛЫМИ БУКВАМИ); кабинет пополняет очередь предзаготовленных результатов разделения карт (Global.prime_shred_result_queue);
# v66: экран загрузки кабинета рисуется СРАЗУ (тяжёлый каталог и плитки строятся после двух кадров реального рендера), первая сборка коллекции — ПОРЦИЯМИ по кадрам: кабинет больше не «зависает», прогресс-панель движется с самого начала; веер копий: торцы снова размером С КАРТУ (1.0), разлёт чуть меньше (1.4/1.7/2.0);
# v65: ВЕЕР КОПИЙ ЧУТЬ МЕНЬШЕ — торцы 0.9 размера карты (PEEK_CARD_SCALE, масштаб вокруг общего правого нижнего угла) и шаги углов 1.5/1.8/2.1 вместо 2.2/2.6/3.0 (максимум 8.4° вместо 12° — веер больше не залезает на соседние плитки); кнопка «раскрыть/свернуть копии» на 22px НИЖЕ (не прилипает к углу, куда сходятся торцы веера);
# v64: ОБЩИЙ ПРАВЫЙ УГОЛ карты и веера копий (торцы стоят на месте карты и вращаются вокруг её правого нижнего угла); УБРАНА РАМКА ячейки карты (и у главной, и у выделенной — только мягкая подсветка фона); ПЛИТКА СЖАТА ПО ФАКТУ (держатель 200px вместо 232: фактическая ширина плитки была 244 — теперь 216 и 4 СТОЛБЦА в стандартном окне); перенос ФРАГМЕНТОВ/копий/паков как у КАРТ: точка захвата + покачивание (DragVisual) + z_index 4096 — призраки рисуются ПОВЕРХ карт (было: фрагменты ПОД картами); летящие на панель действий призраки подняты по Z (_fx_layer.z_index=100); ИСПРАВЛЕНА ОШИБКА meta «peek_nodes»: в Godot 4 get_meta(name, null) НЕ подавляет ERR_FAIL — дефолт теперь пустой Array;
# v63: ОТСТУПЫ ПЕРЕВЕДЕНЫ НА ТАБУЛЯЦИЮ (ранговое отображение, структура парсера сохранена); v62: ИСПРАВЛЕН Parse Error «Identifier _loading_progress not declared» (строки 401/405/407/408) — переменная объявлена в блоке _loading_*; больше ничего не менялось.
# v61: ЭКРАН ЗАГРУЗКИ КАБИНЕТА (тема, панель энергии, буквы серые→белые); ИСПРАВЛЕНА ОШИБКА _apply_peek_stack_geometry (Nil → Array через get_meta со значением по умолчанию); warning target_radians → _target_radians; плитка 216px — 4 СТОЛБЦА, без рамки при наведении, веер поверх соседей, карта и веер правее и выше, кнопка «раскрыть» 44px; жертва опыта разрешена и для карт 3 уровня; фоновая предзагрузка обложек убирает паузу при разрезании;
# v60: РАМКА ПЛИТКИ РАСТЯНУТА ДО ВЕЕРА КОПИЙ (плитка 276px, торцы веера расходятся на фиксированные углы 2.2-3.0°, кнопка копий под веером); НАЙДЕНА И ИСПРАВЛЕНА ПРИЧИНА СБРОСА ОБЛОЖКИ — meta copy_uid ставится ДО setup(), пересборка вида при каждой синхронизации идёт для ВСЕХ плиток (в v59 была только в ветке else), торцы веера обновляются при закрытии окна параметров; значки модификаторов и фрагментов инвентаря БЕЗ РАМКИ кнопки; # v59: ОКНО ПАРАМЕТРОВ ПЕРЕСОБРАНО (без «ПОДРОБНЫХ ХАРАКТЕРИСТИК», схемы и обложка на уровне имени, «По умолчанию» в списке схем); плитка коллекции перерисовывается при каждой синхронизации — свежая обложка сразу видна и не «слетает» после сворачивания/разворачивания копий (раньше плитка перерисовывалась только при смене УРОВНЯ копии); v58: ОБОЛОЧКА ГЛАВНОЙ КАРТЫ СНОВА МЕНЯЕТСЯ — ПКМ по плитке-группе открывает окно для КАРТЫ (раньше окно считало группу «копией-представителем» и записывало обложку/схему ей одной); веер копий НЕ выходит за границы плитки (компенсация смещения торцов); выделение снимается кликом по пустому месту коллекции или по столу; торцы не перехватывают мышь; v57: торцы веера — ровно размер главной карты; обложка меняется только у ВЫБРАННОЙ копии (копийные плитки раскрытой карты); v56: копии-веер вокруг ПРАВОГО НИЖНЕГО угла.
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Control

# v73: предзагрузка DragVisual и звезды слияния (раньше load() на каждом переносе).
const DRAG_VISUAL_SCRIPT: Script = preload("res://Scripts/DragVisual.gd")
const STAR_TEXTURE: Texture2D = preload("res://assets/CardIcons/star.png")
## КОМНАТА ИГРОКА — личный кабинет. Интерфейс построен с нуля как единое
## целое: одна шапка (закрытие, название, все четыре валюты значками),
## ЛЕВАЯ СТОРОНА — три вкладки («КАРТЫ», «ФРАГМЕНТЫ», «ПАКИ»),
## ПРАВАЯ — постоянная ПАНЕЛЬ ДЕЙСТВИЙ + зона модификаторов.
## При переключении вкладок меняется ТОЛЬКО левая сторона.
##
## Вкладка «КАРТЫ»: только СОБРАННЫЕ карты — целые и в полную яркость;
## плитки без рамок: мягкая подсветка при наведении, чёткая рамка только
## у выбранной карты; ПКМ открывает меню действий (описание, распыление
## фрагмента, обложки).
## Вкладка «ФРАГМЕНТЫ»: ВСЕ карты, у которых есть фрагменты, — и карты,
## которых нет, и собранные с дополнительными фрагментами; показываются
## В ВИДЕ ФРАГМЕНТОВ (светлые полосы на затемнённой карте), как и раньше.
## Вкладка «ПАКИ»: доступные паки — их тащат на панель действий или
## открывают двойным кликом.
##
## ПАНЕЛЬ ДЕЙСТВИЙ (справа, вверху — 2/3 высоты): универсальная зона,
## объединившая панель улучшений и зону открытия паков. Карта — улучшение,
## распыление, продажа, измельчение, сборка из фрагментов; пак — ОТКРЫТЬ;
## значки модификаторов и универсальных фрагментов кладутся на карту.
## Любая анимация (измельчение, сборка, слияние, открытие пака) начинается
## с ПОЛЁТА ОБЪЕКТА К ЦЕНТРУ ЭКРАНА — и только там разыгрывается.
## Снизу справа — ЖЁЛТАЯ зона модификаторов и универсальных фрагментов.
## Серебряные карты продаются за серебро, золотые — за золото, обычные —
## за B-баксы.

signal closed

const PackOpeningZoneScript := preload("res://Scripts/PackOpeningZone.gd")
const PackItemScript := preload("res://Scripts/PackItem.gd")
const UiStyle := preload("res://Scripts/UiStyle.gd")
const FragmentsFXScript := preload("res://Scripts/CardFragmentsFX.gd")

var cards_grid: HFlowContainer
var cards_scroll: ScrollContainer
var _cards: Array[CardData] = []
var _data_by_key: Dictionary = {} # progress key -> CardData
# v37: плитки привязаны к УРОВНЕВОЙ сущности карты: ключ плитки — базовый
# ключ (уровень 1) или "<базовый ключ>#L<уровень>". Так карта 1 уровня и
# карта 2 уровня — РАЗДЕЛЬНЫЕ плитки коллекции.
var _tile_data_by_key: Dictionary = {} # ключ плитки -> CardData
var _level_by_key: Dictionary = {} # ключ плитки -> уровень (1..3)
var _loading_generation: int = 0
# v150: интерфейс кабинета построен (отложенная сборка _build_ui_deferred).
# До этого момента точечные сигналы инвентаря/главной копии игнорируются:
# сеток ещё нет, а сразу после построения полную сборку делает
# _sync_inventory_chunked — она возьмёт актуальные данные каталога.
var _ui_built := false
var _tile_cards: Dictionary = {} # progress key -> Card (визуал плитки вкладки «КАРТЫ»)
var _tile_panels: Dictionary = {} # progress key -> PanelContainer (плитка вкладки «КАРТЫ»)
# v36: вторая группа плиток — вкладка «ФРАГМЕНТЫ» (карты с фрагментами).
var _frag_grid: HFlowContainer = null
# v68: вкладка «ФРАГМЕНТЫ» строится при ПЕРВОМ переключении на неё (вход в
# кабинет собирает только вкладку «КАРТЫ» — вдвое меньше плиток).
var _frag_group_built := false
# v58: скролл вкладки «ФРАГМЕНТЫ» (клик по пустому месту снимает выделение).
var _frag_scroll: ScrollContainer = null
var _frag_tile_cards: Dictionary = {} # progress key -> Card (визуал плитки вкладки «ФРАГМЕНТЫ»)
var _frag_tile_panels: Dictionary = {} # progress key -> PanelContainer (плитка вкладки «ФРАГМЕНТЫ»)
var _frag_empty_label: Label = null
var _selected_key := ""
var _counter_label: Label
var _empty_label: Label
var _heading_label: Label = null
var _search_reset_button: Button = null
# v36: TabContainer ЛЕВОЙ стороны (КАРТЫ / ФРАГМЕНТЫ / ПАКИ).
var _tabs: TabContainer = null
var _packs_box: VBoxContainer
# v36: зона открытия паков объединена с панелью улучшений. Отдельной зоны
# больше нет: пак кладут на ПАНЕЛЬ ДЕЙСТВИЙ, а анимация открытия играется
# полноэкранным оверлеем по центру экрана.
var _pack_overlay_root: Control = null
var _pack_overlay_active := false
# Состояние панели действий: одиночная карта (или сборка из фрагментов)
# и пара одинаковых карт. Одиночная стоит ПО ЦЕНТРУ зоны (сиреневое место),
# пара — СЛЕВА И СПРАВА от центра (синие места).
# v37: карта на панели действий ТОГО ЖЕ РАЗМЕРА, что и в коллекции
# (200x280 — базовый размер карты).
const BENCH_CARD_SIZE := Vector2(200.0, 280.0)
var _bench_single: CardData = null
var _bench_single_level: int = 1
var _bench_pair: Array[CardData] = []
var _bench_pair_levels: Array[int] = []
# v44: копии на столе хранят СВОИ uid — опыт/жертва работают с нужной копией.
var _bench_single_uid: int = 0
var _bench_pair_uids: Array[int] = []
# v44: режим «БУСТ ОПЫТА» — выбор, какую из двух карт на столе оставить.
var _sacrifice_mode := false
# v45: предпросмотр модификатора во время переноса (зелёные значения).
var _forecast_tile_key := ""
var _forecast_bench_slot := ""
var _bench_single_mode := false
var _bench_assembly: CardData = null
var _bench_assembly_level: int = 1
# v74: СТОПКИ ОСКОЛКОВ на столе. _bench_assembly — ПЕРВАЯ карта; её
# осколков на столе _bench_assembly_staged ШТУК; стопки других карт — в
# _bench_assembly_extra; универсальные фрагменты (по видам) — в
# _bench_assembly_universal_kinds. НИЧЕГО из этого не списывается при
# переносе: списание — только кнопкой «ОБЪЕДИНИТЬ» (или всё гибнет при
# провале 10%), поэтому отмена сборки ничего не теряет.
var _bench_assembly_staged: int = 0
var _bench_assembly_extra: Array[Dictionary] = []
var _bench_assembly_universal_kinds: Dictionary = {}
var _bench_mod_kind := ""
# v36: пак, лежащий на панели действий, и его кнопка «ОТКРЫТЬ».
var _bench_pack_rarity := -1
var _bench_pack_amount := 1
var _bench_pack_layer: Control = null
var _bench_pack_visual: TextureRect = null
# v38: слой кусочков сборки (только имеющиеся куски, без тёмной части).
var _bench_assembly_layer: Control = null
var _bench_assembly_pieces_holder: Control = null
# v38: ручки обратного перетаскивания (со стола в коллекцию).
var _bench_drag_sources: Dictionary = {}
# Узлы панели действий: зона-приёмник, слой карт, текст-подсказка на
# пустом поле, строка действий под картами, мигающая строка обратной связи.
var _bench_status_label: Label = null
var _bench_zone: PanelContainer = null
var _bench_cards_layer: Control = null
var _bench_hint_label: Label = null
var _bench_actions_holder: Control = null
var _bench_lilac_card: Card = null
var _bench_blue_cards: Array[Card] = []
# v151: кнопки действий ПЕРЕНОСЯТСЯ на новые строки, если панель действий
# стала уже (HFlowContainer вместо HBoxContainer).
var _bench_actions_bar: HFlowContainer = null
var _bench_tokens: Array = []
var _bench_flash_tween: Tween = null
var _fx_layer: Control = null
# v35: поиск по имени карты в кабинете (вкладки «КАРТЫ» и «ФРАГМЕНТЫ»).
var _search_field: LineEdit = null
var _search_query := ""
var _search_empty_label: Label = null
var _bbucks_value: Label
var _silver_value: Label
var _gold_value: Label
var _material_value: Label
# Всплывающее меню действий по карте.
var _actions_popup: Control = null
var _popup_card: CardData = null
# v41: уровень уровневой сущности, из которой открыто меню действий
# (0 — уровень отображения). Повышение уровня и предпросмотр обложек
# работают именно с ЭТОЙ сущностью.
var _popup_card_level: int = 0
# v20c: показываемое значение ресурса во время полёта монеток награды
# (kind -> значение). Реальная сумма в Global уже изменена, но счётчик
# обновляется только когда монетки долетают.
var _resource_display_pending: Dictionary = {}
# v16: крупное превью карты СЛЕВА от действий в меню выбранной карты.
var _popup_preview_card: Card = null
var _popup_covers_section: VBoxContainer
var _popup_covers_box: VBoxContainer
var _popup_reset_cover_button: Button
# v56: неиспользуемые переменные списка копий удалены (UNUSED_PRIVATE_CLASS_VARIABLE):
# список заменён копиями прямо в коллекции.
# v52: копия, для которой открыто окно действий (ПКМ по карте из списка).
var _popup_copy_uid: int = 0
# v55: копии — ПРЯМО В КОЛЛЕКЦИИ: у карты стопка «выглядывающих» копий
# (нейтрально/при наведении/при выделении — три глубины выдвига), под картой
# справа КРУГЛАЯ КНОПКА-ТРЕУГОЛЬНИК: вершиной вправо раскрывает ВСЕ копии
# в сетку коллекции (с анимацией вылета), вершиной влево сворачивает обратно.
var _expanded_card_keys: Array[String] = []
var _expand_busy := false

func _ready() -> void:
				process_mode = Node.PROCESS_MODE_ALWAYS
				set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				# v150: экран загрузки — ЕДИНСТВЕННОЕ, что строится в кадре клика
				# (v61: показывается сразу, буквы «зажигаются» и панель энергии
				# заполняется, пока строится коллекция). ВЕСЬ интерфейс кабинета
				# перенесён на следующий кадр — _build_ui_deferred: раньше разметка
				# строилась в том же кадре, что и клик, и до её конца оверлей не
				# отрисовывался («лаг ДО открытия анимации загрузки», отзыв).
				_show_loading_overlay()
				if not Global.card_inventory_changed.is_connected(_on_inventory_changed):
						Global.card_inventory_changed.connect(_on_inventory_changed)
				# v55: смена главной копии — коллекция пересобирается (рамка и бейдж
				# «главной» переезжает на новую копию).
				if not Global.card_main_copy_changed.is_connected(_on_main_copy_changed):
						Global.card_main_copy_changed.connect(_on_main_copy_changed)
				call_deferred("_build_ui_deferred")

func _build_ui_deferred() -> void:
				# v150: построение интерфейса кабинета — бывшее тело _ready после
				# _show_loading_overlay(). Выполняется на СЛЕДУЮЩИЙ кадр после входа:
				# экран загрузки уже отрисован, игрок сразу видит анимацию, разметка
				# собирается ПОД ней. Состав, порядок и вид интерфейса НЕ изменились —
				# кабинет работает и выглядит ровно как раньше.
				await get_tree().process_frame
				if not is_inside_tree():
						return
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
				# --- Единая шапка: закрытие / название / валюты ---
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
				# v16: значки ресурсов крупнее (26px), всегда круглые; материя —
				# изумрудный круг с буквой «M» и заметно отличается от монет.
				resources_box.add_child(_make_currency_chip(UiStyle.make_bbucks_icon(UiStyle.CURRENCY_ICON_SIZE)))
				resources_box.add_child(_make_currency_chip(UiStyle.make_silver_icon(UiStyle.CURRENCY_ICON_SIZE)))
				resources_box.add_child(_make_currency_chip(UiStyle.make_gold_icon(UiStyle.CURRENCY_ICON_SIZE)))
				resources_box.add_child(_make_currency_chip(UiStyle.make_material_icon(UiStyle.CURRENCY_ICON_SIZE)))
				# --- ЛЕВАЯ СТОРОНА (три вкладки) + ПРАВАЯ (панель действий) ---
				# v36: вкладки переехали НА ЛЕВУЮ СТОРОНУ: «КАРТЫ», «ФРАГМЕНТЫ» и
				# «ПАКИ» меняют только левую колонку; правая (панель действий и
				# модификаторы) видна всегда и не меняется.
				var columns := HBoxContainer.new()
				columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
				columns.add_theme_constant_override("separation", 18)
				layout.add_child(columns)
				_build_left_area(columns)
				_build_action_area(columns)
				Global.register_ui_screen(self, "player_room", bg)
				_refresh_resources()
				_refresh_packs_list()
				_ui_built = true
				# v66: тяжёлая часть (каталог + плитки) — ПОСЛЕ отрисовки экрана
				# загрузки и базовой разметки.
				call_deferred("_start_deferred_inventory_load")

# --- Шапка: чипы валют -------------------------------------------------------

				ThemeManager.register_refresh(_refresh_screen_theme)
				ThemeManager.apply(self)
				# v50: реплики обучения «В комнате игрока» показываются сразу при открытии.
				call_deferred("_maybe_show_menu_dialogue")

func _maybe_show_menu_dialogue() -> void:
				var dialogue_lines: Array = Global.take_menu_dialogues("room")
				if dialogue_lines.is_empty():
						return
				MenuDialogueOverlay.show_over(self, dialogue_lines)

func _refresh_screen_theme() -> void:
				# v24: перекраска экрана при переключении светлой/тёмной темы.
				ThemeManager.apply(self)
				# v50: окно действий с картой перекрашивается сразу при смене темы.
				if is_instance_valid(_actions_popup) and _popup_card != null:
						_refresh_actions_popup()

func _make_currency_chip(icon: Control) -> HBoxContainer:
				# Значок валюты (единый стиль: цветной круг, белая буква, белая кайма)
				# рядом со значением.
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
				# v20c: пока летят монетки, счётчик показывает отложенное значение
				# (растёт по мере прилёта монеток), а не реальную сумму Global.
				if is_instance_valid(_bbucks_value):
						_bbucks_value.text = str(int(_resource_display_pending.get("bbucks", Global.player_bbucks)))
				if is_instance_valid(_silver_value):
						_silver_value.text = str(int(_resource_display_pending.get("silver", Global.player_silver)))
				if is_instance_valid(_gold_value):
						_gold_value.text = str(int(_resource_display_pending.get("gold", Global.player_gold)))
				if is_instance_valid(_material_value):
						_material_value.text = str(int(_resource_display_pending.get("matter", Global.player_material)))

func _begin_resource_coin_flight(kind: String, amount: int) -> Dictionary:
				# v20c: подготавливает полёт монеток награды — цель и колбэк тика.
				# Счётчик во время полёта показывает СТАРОЕ значение и растёт порциями
				# по мере прилёта монеток; последняя монетка ставит точную сумму.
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

func _finish_inventory_refresh() -> void:
				# Финал любого обновления списка: счётчик вкладки, подсветка выбранной
				# плитки и актуализация валют в шапке.
				_loading_report("final", 0.95)
				_refresh_counter()
				_apply_search_filter()
				_apply_selection_highlight()
				_refresh_resources()
				# v61: первый финал закрывает экран загрузки (повторные — просто выходят).
				_loading_finish()

# --- v61: ЭКРАН ЗАГРУЗКИ КАБИНЕТА ------------------------------------------------
# Показывается при входе в комнату игрока, пока строится коллекция. Вид
# ЗАВИСИТ ОТ ТЕМЫ (тёмная тема — тёмный фон, светлая — светлый). Внизу —
# панель в стиле ПАНЕЛИ ЭНЕРГИИ (сегментированная золотая полоса + проценты),
# буквы заголовка становятся белыми (в светлой теме — тёмными) ИЗ СЕРЫХ по
# мере прогресса загрузки.

var _loading_layer: CanvasLayer = null
var _loading_overlay: Control = null
# v70: экран загрузки кабинета — БУКВАЛЬНО панель энергии боя:
var _loading_panel: Panel = null
var _loading_cell_labels: Array = []
# v62: переменная объявлена — раньше использовалась в _set_loading_progress,
# но не была объявлена, из-за чего PlayerRoom.gd не компилировался.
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
				# v74: экран загрузки не перекрашивается темой — буквы остаются
				# СЕРЫМИ с первого кадра (метка tm_skip для ThemeManager).
				overlay.set_meta("tm_skip", true)
				overlay.name = "LoadingOverlay"
				overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				var bg := StyleBoxFlat.new()
				# v61: вид экрана зависит от темы (тёмная/светлая палитра ThemeManager).
				bg.bg_color = ThemeManager.c("bg")
				bg.border_color = ThemeManager.c("line")
				bg.set_border_width_all(0)
				overlay.add_theme_stylebox_override("panel", bg)
				_loading_layer.add_child(overlay)
				_loading_overlay = overlay
				# v70: БЕЗ отдельной надписи «Комната игрока» по центру и без панели
				# сбоку: на экране ТОЛЬКО панель энергии — тот же вид, ТЕ ЖЕ БУКВЫ
				# (ячейки из energy_bar.cfg, шрифты/смещения ячеек) и ТО ЖЕ
				# ПОЛОЖЕНИЕ, что у панели энергии в бою. Прогресс — буквы «зажигаются»
				# серый -> белый, ровно как ячейки энергии при заполнении.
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
				# v81: положение — КАК В БОЮ: панель прижата к ПРАВОМУ краю с отступом
				# 16px (тем же, что у панели МЕНЮ/КЛАДБИЩЕ от левого края в бою).
				var bar_x := get_viewport_rect().size.x - bar_size.x - 16.0
				var max_bar_x := maxf(4.0, get_viewport_rect().size.x - bar_size.x - 4.0)
				bar_panel.position = Vector2(clampf(bar_x, 4.0, max_bar_x), config_position.y)
				bar_panel.size = bar_size
				bar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
				bar_panel.clip_contents = true
				# ТЕ ЖЕ БУКВЫ, что у панели энергии в бою: ячейки конфига, шрифт,
				# размер и смещение каждой буквы — как в Battle._build_energy_bar.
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
								# v74: метка tm_skip — буква остаётся СЕРОЙ до «зажигания».
								letter.set_meta("tm_skip", true)
								var font_path: String = cell.get("font_path", "")
								if not font_path.is_empty():
										var cell_font := Global.make_typography_font(font_path, false)
										if cell_font != null:
												letter.add_theme_font_override("font", cell_font)
								bar_panel.add_child(letter)
								_loading_cell_labels.append({"label": letter, "empty": cell.get("empty", Color(0.3, 0.3, 0.3, 1)), "full": cell.get("full", Color.WHITE)})
				_set_loading_progress(0.04)

func _set_loading_progress(value: float) -> void:
				_loading_progress = clampf(value, 0.0, 1.0)
				if not is_instance_valid(_loading_overlay):
									return
				# v70: буквы панели «зажигаются» по прогрессу — ровно как ячейки
				# энергии заполняются в бою (empty -> full цвета из конфига ячеек).
				var lit_count := int(round(_loading_progress * float(_loading_cell_labels.size())))
				for letter_index in range(_loading_cell_labels.size()):
						var letter_entry: Dictionary = _loading_cell_labels[letter_index]
						var letter_label: Label = letter_entry.get("label")
						if is_instance_valid(letter_label):
								letter_label.add_theme_color_override("font_color", letter_entry.get("full", Color.WHITE) if letter_index < lit_count else letter_entry.get("empty", Color(0.3, 0.3, 0.3, 1)))


func _loading_report(stage: String, value: float) -> void:
				# Одноразовые вехи прогресса (каталог загружен, плитки построены…).
				if not is_instance_valid(_loading_overlay):
									return
				if _loading_reported.has(stage):
									return
				_loading_reported[stage] = true
				_set_loading_progress(value)

func _loading_finish() -> void:
				# Экран загрузки закрывается мягким растворением (только один раз).
				if not is_instance_valid(_loading_overlay):
									return
				# v67: пока игрок сидит в кабинете — очередь ПРЕДЗАГОТОВЛЕННЫХ
				# результатов разделения карт (по одному на редкость) готовится заранее,
				# обложки фрагментов расшифровываются в ФОНОВЫХ потоках: измельчитель
				# стартует без расшифровок.
				Global.prime_shred_result_queue()
				# v68: параллельно прогревается кэш обложек ВСЕЙ коллекции (фоновые
				# потоки, CardDatabase.prime_collection_cover_warmup) — плитки,
				# подсказки и боевые анимации больше не расшифровывают PNG синхронно.
				CardDatabase.prime_collection_cover_warmup()
				var queued_fragments: Array = Global.get_shred_queue_fragments()
				if not queued_fragments.is_empty():
								FragmentsFXScript.start_cover_warmup(queued_fragments)
				_set_loading_progress(1.0)
				var overlay := _loading_overlay
				var layer := _loading_layer
				_loading_layer = null
				_loading_overlay = null
				_loading_panel = null
				_loading_cell_labels.clear()
				var tween := create_tween()
				# v148: пауза перед растворением 0.3 -> 0.06 с, само растворение
				# 0.35 -> 0.30 с: после готовой коллекции экран загрузки больше не
				# «дотягивает» лишние ~0.6 с (отзыв №2: загрузка кабинета стала дольше).
				tween.tween_interval(0.06)
				tween.tween_property(overlay, "modulate:a", 0.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				tween.tween_callback(func() -> void:
									if is_instance_valid(layer):
																layer.queue_free()
									if is_instance_valid(overlay):
																overlay.queue_free())

func _process(_delta: float) -> void:
				# v61: опрос фоновой предзагрузки обложек (картинки расшифровываются в
				# отдельном потоке; текстуры из готовых Image создаёт главный поток).
				# Вызывается и во время полёта карты к центру — до старта анимации.
				FragmentsFXScript.poll_preloads()

func _refresh_counter() -> void:
				# v36: счётчик зависит от вкладки левой стороны.
				if not is_instance_valid(_counter_label):
						return
				match _current_left_tab():
						1:
									var total_fragments := 0
									for key in _frag_tile_panels.keys():
												var data: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
												if data != null:
																total_fragments += Global.get_card_fragment_count(data)
									# v81: осколки, лежащие на столе, из счётчика панели фрагментов УХОДЯТ —
									# количество визуально меняется при выкладывании на стол и при возврате.
									total_fragments = maxi(0, total_fragments - _bench_total_staged())
									_counter_label.text = LocX.t("fragments_d") % total_fragments
						2:
									var total_packs := 0
									for rarity in range(3):
												total_packs += Global.get_player_pack_count(rarity)
									_counter_label.text = LocX.t("packs_d") % total_packs
						_:
									_counter_label.text = LocX.t("cards_d") % _tile_panels.size()

# --- ЛЕВАЯ СТОРОНА: панель с тремя вкладками (КАРТЫ / ФРАГМЕНТЫ / ПАКИ) ----
# Оранжевый блок. Переключение вкладок меняет ТОЛЬКО эту сторону; правая
# (панель действий и модификаторы) всегда видна и не меняется.

func _build_left_area(parent: Control) -> void:
				var left_panel := PanelContainer.new()
				# v151: коллекция на ОДИН СТОЛБИК ШИРЕ: 5 плиток (5x216 + 4x28 = 1192px)
				# + поля панели — минимум 1224px (было 700px и 4 столбика).
				# v171: панель ЕЩЁ ЧУТЬ ШИРЕ (1256px): веер копий последнего
				# столбца (вылет ~29px за плитку) не заходит за рамку — справа у
				# сеток зарезервирована полоса 34px (margin_right, см. вкладки).
				left_panel.custom_minimum_size = Vector2(1256, 0)
				left_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				left_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
				# v151: доля коллекции увеличена (1.35 против 1.2) — на широких окнах
				# колонка растёт дальше, панель действий остаётся компактной.
				left_panel.size_flags_stretch_ratio = 1.35
				var left_style := ThemeManager.panel_style(14)
				left_style.set_meta("tm_managed", true)
				left_style.border_color = Color(0.93, 0.62, 0.28)
				left_style.set_border_width_all(2)
				# v36: отступ содержимого от границ панели — объекты и кнопки не
				# прилипают к рамке.
				left_style.content_margin_left = 12.0
				left_style.content_margin_top = 10.0
				left_style.content_margin_right = 12.0
				left_style.content_margin_bottom = 12.0
				left_panel.add_theme_stylebox_override("panel", left_style)
				parent.add_child(left_panel)
				var left_box := VBoxContainer.new()
				left_box.add_theme_constant_override("separation", 8)
				left_panel.add_child(left_box)
				# Общая панель инструментов трёх вкладок: заголовок (меняется вместе с
				# вкладкой), счётчик, поиск по имени карты.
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
				# v35: объяснения на панелях убраны; вместо них — поиск по имени карты.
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
				# Три вкладки левой стороны.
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
				# Вкладка «КАРТЫ»: только СОБРАННЫЕ карты (копии > 0).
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
				# v71: ВЕРТИКАЛЬНЫЙ ОТСТУП плиток от границы зоны карт (сверху и снизу).
				var cards_grid_margin := MarginContainer.new()
				cards_grid_margin.add_theme_constant_override("margin_top", 14)
				cards_grid_margin.add_theme_constant_override("margin_bottom", 14)
				# v171: ПОЛОСА-РЕЗЕРВ СПРАВА (34px): веер копий последнего столбца
				# (вылет ~29px за плитку) больше не заходит за рамку панели — сетка
				# не занимает последние 34px у правого края (веер выходит в зазор).
				cards_grid_margin.add_theme_constant_override("margin_right", 34)
				cards_grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				cards_scroll.add_child(cards_grid_margin)
				cards_grid = HFlowContainer.new()
				cards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				# v54: расстояние между картами каталога БОЛЬШЕ (в комнате есть
				# пустое место, и «выглядывающим» копиям нужен зазор справа).
				cards_grid.add_theme_constant_override("h_separation", 28)
				cards_grid.add_theme_constant_override("v_separation", 16)
				cards_grid_margin.add_child(cards_grid)
				# v58: клик по пустому месту коллекции снимает выделение карты.
				cards_scroll.gui_input.connect(_on_empty_area_input.bind("cards_scroll"))
				cards_grid.gui_input.connect(_on_empty_area_input.bind("cards_grid"))

func _build_fragments_tab(tabs: TabContainer) -> void:
				# Вкладка «ФРАГМЕНТЫ»: ВСЕ карты, у которых есть фрагменты, — и карты,
				# которых нет, и собранные с дополнительными фрагментами. Показываются
				# в виде фрагментов (светлые полосы на затемнённой карте), как и раньше.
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
				# v77: интервалы ячеек как во вкладке «КАРТЫ» (28/16): ячейки
				# фрагментов стоят на тех же местах и той же ширины.
				_frag_grid.add_theme_constant_override("h_separation", 28)
				_frag_grid.add_theme_constant_override("v_separation", 16)
				# v71: вертикальный отступ плиток от границы зоны — и во вкладке фрагментов.
				var frag_grid_margin := MarginContainer.new()
				frag_grid_margin.add_theme_constant_override("margin_top", 14)
				frag_grid_margin.add_theme_constant_override("margin_bottom", 14)
				# v171: такой же резерв справа, как во вкладке «КАРТЫ» — столбцы
				# обеих вкладок на одних местах (v77).
				frag_grid_margin.add_theme_constant_override("margin_right", 34)
				frag_grid_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_frag_scroll.add_child(frag_grid_margin)
				frag_grid_margin.add_child(_frag_grid)

func _build_packs_tab(tabs: TabContainer) -> void:
				# Вкладка «ПАКИ»: доступные паки. Пак тащат на панель действий (справа)
				# или открывают двойным кликом; выбор количества — на самом паке.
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
	# v68: ЛЕНИВАЯ ПЕРВАЯ сборка вкладки «ФРАГМЕНТЫ» — порциями за кадр, как
	# вкладка «КАРТЫ» при входе в кабинет. Переключение вкладки не подвисает.
	if _frag_group_built or not is_inside_tree():
		return
	_frag_group_built = true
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
				# v36: при переключении вкладок меняется ТОЛЬКО левая сторона: заголовок,
				# счётчик и видимость поиска. Правая сторона не трогается.
				AudioManager.play_sfx("click")
				# v68: первая сборка вкладки «ФРАГМЕНТЫ» при переключении на неё.
				if index == 1:
					_ensure_fragment_group_built()
				# v55: при уходе с вкладки «КАРТЫ» раскрытые копии сворачиваются сразу.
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
						# Количества паков могли измениться, пока сидели в другой вкладке.
						_refresh_packs_list()
				_refresh_counter()

# --- ПРАВАЯ СТОРОНА: ПАНЕЛЬ ДЕЙСТВИЙ + ЖЁЛТАЯ зона модификаторов -----------
# Зелёный блок. Постоянная часть кабинета: не меняется при переключении
# вкладок. Вверху (2/3 высоты) — универсальная ПАНЕЛЬ ДЕЙСТВИЙ, объединившая
# панель улучшений и зону открытия паков: карты (улучшение/распыление/продажа/
# измельчение), сборка из фрагментов, пак (кнопка «ОТКРЫТЬ»), значки
# модификаторов. Внизу (1/3) — ЖЁЛТАЯ зона модификаторов и универсальных
# фрагментов. Анимации разыгрываются ПО ЦЕНТРУ ЭКРАНА (объект сначала
# перелетает туда).

func _build_action_area(parent: Control) -> void:
				var bench_panel := PanelContainer.new()
				# v151: панель действий УЖЕ (место отдано коллекции): минимум 436px
				# вместо 520px. Значки модификаторов 132px — 3 в ряд; кнопки
				# строки действий переносятся на новые строки (см. _bench_actions_bar).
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

				# ПАНЕЛЬ ДЕЙСТВИЙ (2/3 высоты правой колонки): карты и паки стоят прямо
				# на поле. Сиреневое место — ПО ЦЕНТРУ (одиночная карта или сборка),
				# синие места — СЛЕВА И СПРАВА от центра (пара), лежащий пак — по центру.
				# Рамок и силуэтов слотов нет; на пустом поле — только текст
				# «ПАНЕЛЬ ДЕЙСТВИЙ · ПЕРЕТАЩИТЕ КАРТУ, ПАК ИЛИ ФРАГМЕНТЫ СЮДА».
				_bench_zone = BenchDropZone.new()
				_bench_zone.room = self
				_bench_zone.custom_minimum_size = Vector2(0, 320)
				_bench_zone.size_flags_vertical = Control.SIZE_EXPAND_FILL
				_bench_zone.size_flags_stretch_ratio = 2.0
				var zone_style := ThemeManager.panel_style(12)
				zone_style.set_meta("tm_managed", true)
				zone_style.border_color = Color(0.62, 0.62, 0.68)
				zone_style.set_border_width_all(2)
				# v36: отступ содержимого от границ зоны.
				zone_style.content_margin_left = 12.0
				zone_style.content_margin_top = 12.0
				zone_style.content_margin_right = 12.0
				zone_style.content_margin_bottom = 12.0
				_bench_zone.add_theme_stylebox_override("panel", zone_style)
				# v58: клик по столу (панели действий) тоже снимает выделение карты.
				_bench_zone.gui_input.connect(_on_empty_area_input.bind("bench"))
				bench_box.add_child(_bench_zone)
				# PanelContainer растягивает детей сам, поэтому все слои кладём во
				# внутренний Control и уже внутри расставляем по якорям.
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
				# v36: слой лежащего пака — визуал пака по центру панели.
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
	# v70: пак на панели действий КРУПНЕЕ (было 145x202).
				# v71: пак на столе ЕЩЁ КРУПЧЕ (x1.5 к v70): 175x244 -> 262x366.
				_bench_pack_visual.custom_minimum_size = Vector2(262.0, 366.0)
				_bench_pack_visual.size = Vector2(262.0, 366.0)
				_bench_pack_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
				pack_center.add_child(_bench_pack_visual)
				# v38: слой кусочков сборки — ТОЛЬКО имеющиеся куски карты (яркие
				# полосы с обложкой), без тёмной части карты.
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
				# v38: ручки обратного перетаскивания — карту, фрагменты сборки и пак
				# можно перетащить СО СТОЛА обратно в коллекцию.
				for drag_kind in ["single", "pair_0", "pair_1", "assembly", "pack"]:
						var drag_source := BenchDragSource.new()
						drag_source.room = self
						drag_source.source_kind = drag_kind
						drag_source.drop_zone = _bench_zone
						drag_source.visible = false
						zone_root.add_child(drag_source)
						_bench_drag_sources[drag_kind] = drag_source
						# v44: наведение/клик по карте на столе — предпросмотр опыта и выбор
						# оставляемой карты в режиме «БУСТ ОПЫТА».
						drag_source.mouse_entered.connect(_on_bench_source_hover.bind(drag_kind, true))
						drag_source.mouse_exited.connect(_on_bench_source_hover.bind(drag_kind, false))
						drag_source.gui_input.connect(_on_bench_source_input.bind(drag_kind))
				# Подсказка на пустом поле — исчезает, как только на панель кладут
				# карту, фрагменты или пак.
				_bench_hint_label = Label.new()
				# v37: без длинных пояснений — только название панели.
				_bench_hint_label.text = LocX.t("action_panel")
				_bench_hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				_bench_hint_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				UiStyle.style_muted(_bench_hint_label, 18)
				_bench_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_bench_hint_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				_bench_cards_layer.add_child(_bench_hint_label)
				# Мигающая строка обратной связи: видна только в момент сообщения.
				_bench_status_label = Label.new()
				_bench_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				_bench_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				UiStyle.style_muted(_bench_status_label, 12)
				_bench_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_bench_status_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
				# v151: строка статуса ПЕРЕНАПРАВЛЕНА выше — не пересекается
				# с двухстрочной зоной кнопок.
				_bench_status_label.offset_top = -168.0
				_bench_status_label.offset_bottom = -132.0
				_bench_status_label.visible = false
				_bench_cards_layer.add_child(_bench_status_label)
				# Двойной клик по полю — вернуть карты или убрать пак.
				_bench_zone.gui_input.connect(_on_bench_zone_input)
				_bench_zone.resized.connect(_bench_layout_cards)

				# СТРОКА ДЕЙСТВИЙ: внутри самой зоны, ПОД картами/паком; кнопки появляются
				# только когда на панели есть карта или лежит пак.
				_bench_actions_holder = CenterContainer.new()
				_bench_actions_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_bench_actions_holder.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
				# v151: зона кнопок ВЫШЕ — при узкой панели действия идут в 2 строки.
				_bench_actions_holder.offset_top = -124.0
				_bench_actions_holder.offset_bottom = -10.0
				_bench_actions_holder.visible = false
				zone_root.add_child(_bench_actions_holder)
				_bench_actions_bar = HFlowContainer.new()
				# v151: выравнивание для FlowContainer (свой enum).
				_bench_actions_bar.alignment = FlowContainer.ALIGNMENT_CENTER
				_bench_actions_bar.add_theme_constant_override("separation", 10)
				# v151: вертикальный зазор между строками кнопок.
				_bench_actions_bar.add_theme_constant_override("v_separation", 6)
				_bench_actions_holder.add_child(_bench_actions_bar)

				# ЖЁЛТАЯ ЗОНА (1/3 высоты правой колонки): значки модификаторов и
				# универсальных фрагментов. Без заголовков, объяснений и кнопок
				# покупки — покупки только в магазине.
				var mods_panel := PanelContainer.new()
				mods_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
				mods_panel.size_flags_stretch_ratio = 1.0
				var mods_style := ThemeManager.panel_style(12)
				mods_style.set_meta("tm_managed", true)
				mods_style.border_color = Color(0.9, 0.78, 0.3)
				mods_style.set_border_width_all(2)
				# v36: отступ значков от границ жёлтой зоны.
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
				# v37: состав модификаторов — задняя защита, передняя защита, опыт и
				# универсальные фрагменты. Значки, которых нет в запасе, НЕ показываются
				# (видимость управляется в BenchModToken.refresh_count).
				tokens_flow.add_child(_make_bench_mod_token("defense_front", LocX.t("front_defense"), Color(0.62, 0.86, 0.94)))
				tokens_flow.add_child(_make_bench_mod_token("defense_back", LocX.t("back_defense"), Color(0.94, 0.55, 0.45)))
				# v44: усиление атаки СНОВА в наборе (картинка — assets/Pics/Modifiers/attack).
				tokens_flow.add_child(_make_bench_mod_token("attack", LocX.t("ataka"), Color(0.93, 0.55, 0.35)))
				# v44: «усиление опыта» переименовано в «Смотри и учись» — предмет теперь
				# МОЖНО положить на карту на столе: копия сразу получает опыт.
				tokens_flow.add_child(_make_bench_mod_token("xp", LocX.t("smotri_i_uchis"), Color(0.85, 0.68, 0.32)))
				# v33/v37: универсальные фрагменты — обычные, серебряные, золотые.
				tokens_flow.add_child(_make_bench_frag_token("frag_common", LocX.t("univ_fragment"), Global.UNIVERSAL_FRAGMENT_LEVEL_COLORS["frag_common"]))
				tokens_flow.add_child(_make_bench_frag_token("frag_silver", LocX.t("silver_univ_frag"), Global.UNIVERSAL_FRAGMENT_LEVEL_COLORS["frag_silver"]))
				tokens_flow.add_child(_make_bench_frag_token("frag_gold", LocX.t("gold_univ_frag"), Global.UNIVERSAL_FRAGMENT_LEVEL_COLORS["frag_gold"]))
				# v35: картинки модификаторов лежат в папке assets/Pics/Modifiers/<код>/.
				# Слой перелётов карт (анимация переноса на панель действий).
				# v64: z_index 100 — летящие карты/куски фрагментов рисуются ПОВЕРХ
				# плиток коллекции (у наведённой/выделенной плитки z_index=3, и без
				# этого летящие куски фрагментов уходили ПОД карты).
				_fx_layer = Control.new()
				_fx_layer.name = "BenchFlightLayer"
				_fx_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_fx_layer.z_index = 100
				_fx_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				add_child(_fx_layer)
				_refresh_bench()
				call_deferred("_bench_layout_cards")

func _make_bench_card() -> Card:
				# v35: карта на панели улучшений выглядит КАК карта коллекции (звёзды
				# и оформление на месте). Мышь карта не ловит: клики и дроп проходят
				# в зону, двойной клик по полю возвращает карты в коллекцию.
				var card := Card.new()
				card.hide_price_and_energy = true
				card.price_panel_background_enabled = false
				card.mouse_filter = Control.MOUSE_FILTER_IGNORE
				card.set_display_size(BENCH_CARD_SIZE)
				card.visible = false
				return card

func _bench_layout_cards() -> void:
				# Расставляет карты на поле: одиночная — по центру (сиреневое место),
				# пара — слева и справа от центра. Нижние ~72px поля оставлены строке
				# действий; при изменении размера поля вызывается заново.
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
				# v38: ручки обратного перетаскивания накрывают свои места.
				_set_bench_drag_source_rect("single", Rect2(center - card_size * 0.5, card_size))
				for slot_index in 2:
						var slot_card_2: Card = _bench_blue_cards[slot_index]
						if is_instance_valid(slot_card_2):
									_set_bench_drag_source_rect("pair_%d" % slot_index, Rect2(slot_card_2.position, card_size))
				var center_rect := Rect2(center - card_size * 0.5, card_size)
				_set_bench_drag_source_rect("pack", center_rect)
				_set_bench_drag_source_rect("assembly", center_rect)

# --- Вкладка «ПАКИ»: список доступных паков ----------------------------------
# v36: зона открытия паков объединена с панелью действий. Пак перетаскивают
# из этого списка на ПАНЕЛЬ ДЕЙСТВИЙ (справа) — там он ложится и ждёт кнопку
# «ОТКРЫТЬ»; двойной клик по паку открывает выбранное количество сразу.
# Сама анимация открытия играется полноэкранным оверлеем по центру экрана.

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
				# Двойной клик по паку открывает ВЫБРАННОЕ КОЛИЧЕСТВО паков сразу —
				# окно подтверждения убрано.
				_open_pack_direct(rarity, amount, from_global)

func _open_pack_direct(rarity: int, amount: int = 1, from_global: Vector2 = Vector2.ZERO) -> void:
				# v36: открытие пака через полноэкранный оверлей. Пока оверлей открыт,
				# новые открытия не запускаются.
				if _pack_overlay_active:
						return
				var consumed := Global.consume_player_packs(rarity, amount)
				if consumed <= 0:
						return
				_refresh_packs_list()
				# Все карты из всех открытых паков — в одну анимацию.
				var rewards: Array[CardData] = []
				for _pack_index in range(consumed):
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
				# v36: ПАК ЛЕТИТ К ЦЕНТРУ ЭКРАНА и там начинает свою анимацию: оверлей —
				# это та же зона открытия паков, но на весь экран с затемнением, без
				# панели-подложки и своего экрана ожидания.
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
				# Один кадр на раскладку: зона должна получить размер экрана, иначе паки
				# выстроятся вокруг точки (0, 0).
				await get_tree().process_frame
				if not is_instance_valid(zone) or not is_inside_tree():
						return
				zone.begin_opening(rarity, rewards, from_global, consumed)

func _on_pack_overlay_finished(_rarity: int) -> void:
				# Список карт обновляется по-разностному (плитки добавленных карт
				# уже добавлены сигналом card_inventory_changed во время вскрытия).
				_pack_overlay_active = false
				if is_instance_valid(_pack_overlay_root):
						_pack_overlay_root.queue_free()
				_pack_overlay_root = null
				_sync_inventory()
				_refresh_packs_list()

# -----------------------------------------------------------------------------
# Списки карт: ЖИВОЙ РАЗНОСТНЫЙ СПИСОК в ДВУХ ГРУППАХ (v36). Полной пересборки
# не существует: состав сеток меняется добавлением/удалением отдельных плиток,
# а любое точечное изменение (копии, фрагменты, уровень) обновляет ровно одну
# плитку через сигнал Global.card_inventory_changed. Прокрутка не сбрасывается.
# Вкладка «КАРТЫ» (_tile_panels) — только СОБРАННЫЕ карты (копии > 0).
# Вкладка «ФРАГМЕНТЫ» (_frag_tile_panels) — ВСЕ карты с фрагментами (в виде
# фрагментов): и карты, которых нет, и собранные с дополнительными фрагментами.
# Одна и та же карта может жить в ОБОИХ группах одновременно.
# -----------------------------------------------------------------------------
func _sync_inventory() -> void:
				# v55: раскрытые копии переживают пересборку — синхронизация учитывает
				# _expanded_card_keys сама (список-оверлей больше не существует).
				_loading_generation += 1
				var generation := _loading_generation
				var catalog: Array[CardData] = CardDatabase.get_player_cards(true)
				if not is_inside_tree() or generation != _loading_generation:
						return
				_cards = catalog
				_rebuild_data_index()
				# v61: каталог загружен — первая веха экрана загрузки.
				_loading_report("catalog", 0.45)
				var ordered := _current_ordered_keys()
				# v36: синхронизируем ОБЕ группы плиток.
				_sync_tile_group(_tile_panels, _tile_cards, cards_grid, ordered, false)
				if _frag_group_built:
					_sync_tile_group(_frag_tile_panels, _frag_tile_cards, _frag_grid, ordered, true)
				# v61: плитки построены — вторая веха экрана загрузки.
				_loading_report("tiles", 0.85)
				if is_instance_valid(_empty_label):
						_empty_label.visible = _tile_panels.is_empty()
				_finish_inventory_refresh()
				# v74: после точечной синхронизации восстановить затемнение плиток
				# карт, лежащих на столе (копии на столе больше не скрываются).
				_apply_bench_tile_visibility()
				# v55: рамка и бейдж «главной» переезжают сразу, без ожидания клика.
				_apply_selection_highlight()

func _tile_key_for(card_data: CardData, copy_uid: int = 0) -> String:
				# v37: ключ УРОВНЕВОЙ сущности; v42: ключ КОНКРЕТНОЙ КОПИИ карты —
				# каждая копия в кабинете имеет СВОЮ плитку (base#C<uid>).
				if card_data == null:
						return ""
				var base_key := card_data.get_progress_key()
				return base_key if int(copy_uid) <= 0 else "%s#C%d" % [base_key, int(copy_uid)]


func _tile_copy_uid_for(key: String) -> int:
				# v42: uid копии из ключа плитки ("base:x#C5" -> 5; базовый ключ -> 0).
				var text := str(key)
				if text.contains("#C"):
						return maxi(0, text.get_slice("#C", 1).to_int())
				return 0


func _copy_number_by_uid(card_data: CardData, copy_uid: int) -> int:
				# v42: порядковый номер копии (для подписи «Копия N»).
				if card_data == null:
						return 1
				var number := 0
				for copy_record in Global.get_card_copy_records(card_data):
						number += 1
						if int((copy_record as Dictionary).get("uid", 0)) == int(copy_uid):
									return number
				return maxi(1, number)


func _tile_visible_in_group(card_data: CardData, _copy_uid: int, fragment_mode: bool) -> bool:
	# v36/v37/v42: вкладка «ФРАГМЕНТЫ» — одна плитка на карту (фрагменты на
	# базовом ключе).
	# v50: вкладка «КАРТЫ» — ОДНА плитка-ГРУППА на карту (стопка копий).
	# v74: карта на столе больше НЕ влияет на видимость плитки — копия на
	# столе только ЗАТЕМНЯЕТ свою карточку (см. _apply_bench_tile_visibility).
	# Раньше при всех копиях на столе плитка исчезала из коллекции.
	if card_data == null:
		return false
	if fragment_mode:
		return Global.get_card_fragment_count(card_data) > 0
	return Global.get_owned_card_count(card_data) > 0


func _display_copy_uid_for(card_data: CardData) -> int:
	# v50: копия, ПРЕДСТАВЛЯЮЩАЯ группу (главная): ЯВНО ВЫБРАННАЯ, иначе
	# старшая по уровню.
	# v74: копии на столе больше НЕ исключаются из выбора — плитка группы
	# существует всегда (пока картой владеем) и просто затемняется, если её
	# копия лежит на столе. Раньше исключение «занятых» копий опустошало
	# выбор (display_uid = 0), и плитка карты ИСЧЕЗАЛА, когда все копии
	# уходили на стол, а после возврата не всегда возвращалась.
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
	# v66: сборка через общий ПЛАН (_plan_tile_group): устаревшие плитки
	# убираются, существующие обновляются на месте, недостающие создаются
	# сразу — повторные синхронизации остаются быстрыми (инкрементальными).
	var plan := _plan_tile_group(tiles, visuals, grid, ordered, fragment_mode)
	for task in plan["tasks"]:
		_create_planned_tile(task, tiles, visuals, grid)
	_order_tile_group(tiles, grid, plan["present"])

func _plan_tile_group(tiles: Dictionary, visuals: Dictionary, _grid: HFlowContainer, ordered: Array[String], fragment_mode: bool) -> Dictionary:
	# v66: ЧАСТЬ _sync_tile_group БЕЗ СОЗДАНИЯ новых плиток: устаревшие
	# плитки убираются, существующие обновляются на месте (быстро),
	# недостающие возвращаются СПИСКОМ ЗАДАНИЙ. _sync_tile_group создаёт
	# их сразу; _sync_inventory_chunked — ПОРЦИЯМИ по кадрам, чтобы первая
	# загрузка кабинета не замораживала интерфейс.

				# 1) Плитки, которых больше нет в группе, — убрать. v42: ключи плиток —
				# копии (base#C<uid>) или базовый ключ (вкладка фрагментов).
				for key in tiles.keys():
						var data: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
						var keep: bool = ordered.has(str(data.get_progress_key())) if data != null else false
						keep = keep and _tile_visible_in_group(data, _tile_copy_uid_for(str(key)), fragment_mode)
						# v50: у группы ОДНА плитка — если «копия-представитель» сменилась
						# (уровень/стол), плитка со СТАРЫМ uid обязана исчезнуть, иначе
						# карта задублируется в списке.
						# v55: плитки копий РАСКРЫТОЙ карты тоже остаются в сетке.
						keep = keep and (fragment_mode or _tile_copy_uid_for(str(key)) == _display_copy_uid_for(data) or (_expanded_card_keys.has(data.get_progress_key()) and not Global.get_card_copy_record(data, _tile_copy_uid_for(str(key))).is_empty()))
						if not keep:
									var stale_tile: Variant = tiles.get(str(key))
									if stale_tile is Control and is_instance_valid(stale_tile):
												(stale_tile as Control).queue_free()
									tiles.erase(str(key))
									visuals.erase(str(key))
									_tile_data_by_key.erase(str(key))
									_level_by_key.erase(str(key))
				# 2) Существующие плитки — обновить на месте, недостающие — создать.
				# v42: для каждой карты перебираем её КОПИИ — каждая копия своя плитка.
				var present: Array[String] = []
				var tasks: Array = []
				for base_key in ordered:
						var card_data: CardData = _data_by_key.get(base_key)
						if card_data == null:
									continue
						# v44: вкладка «ФРАГМЕНТЫ» — РОВНО ОДНА плитка на вид карты
						# (раньше плитка создавалась на КАЖДУЮ копию — дубликаты).
						# v44: вкладка «ФРАГМЕНТЫ» — ровно одна плитка на вид карты.
						# v50: вкладка «КАРТЫ» — плитка-ГРУППА одна на карту (стопка копий).
						var copy_uids: Array[int] = []
						if fragment_mode:
									if _tile_visible_in_group(card_data, 0, true):
												copy_uids.append(0)
						else:
									var display_uid := _display_copy_uid_for(card_data)
									if display_uid > 0 and _tile_visible_in_group(card_data, display_uid, false):
												copy_uids.append(display_uid)
												# v55: РАСКРЫТАЯ карта — все её копии встают в сетку коллекции
												# РЯДОМ с плиткой группы (в порядке записей копий).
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
	# v66: одна плитка из задания плана (строится в своей кадр-порции).
	var new_tile := _make_inventory_tile(task["data"], int(task["copy_uid"]), bool(task["fragment"]))
	tiles[str(task["key"])] = new_tile
	visuals[str(task["key"])] = new_tile.visual_card
	grid.add_child(new_tile)

func _start_deferred_inventory_load() -> void:
	# v66: тяжёлая часть старта (каталог + плитки) начинается ПОСЛЕ того,
	# как экран загрузки и разметка РЕАЛЬНО отрисовались (два кадра).
	# Раньше каталог и все плитки строились в том же кадре, что и _ready:
	# оверлей «появлялся не сразу, а в конце», а экран тупо замирал до
	# конца сборки. Заодно разметка успевает устаканиться — страховка от
	# «приплюснутого» окна кабинета при входе.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_loading_report("ui", 0.15)
	await _sync_inventory_chunked()

func _sync_inventory_chunked() -> void:
	# v66: ПЕРВАЯ сборка коллекции — ПОРЦИЯМИ по кадрам (6 плиток за кадр):
	# экран загрузки живёт (буквы зажигаются, панель энергии заполняется),
	# интерфейс не «висит». Повторные обновления идут прежним быстрым
	# _sync_inventory (плитки обновляются на месте, без пересборки).
	_loading_generation += 1
	var generation := _loading_generation
	var catalog: Array[CardData] = CardDatabase.get_player_cards(true)
	if not is_inside_tree() or generation != _loading_generation:
		return
	_cards = catalog
	_rebuild_data_index()
	_loading_report("catalog", 0.45)
	var ordered := _current_ordered_keys()
	# v68: вкладка «ФРАГМЕНТЫ» строится лениво (_ensure_fragment_group_built) —
	# вход в кабинет собирает только вкладку «КАРТЫ».
	var group_plans: Array = [
		_plan_tile_group(_tile_panels, _tile_cards, cards_grid, ordered, false),
	]
	if _frag_group_built:
		group_plans.append(_plan_tile_group(_frag_tile_panels, _frag_tile_cards, _frag_grid, ordered, true))
	var total_tasks := 0
	for group_plan in group_plans:
		total_tasks += (group_plan["tasks"] as Array).size()
	# v148: ПРОГРЕВ ОБЛОЖЕК — ДО ПОСТРОЕНИЯ ПЛИТОК, а не после (раньше он
	# запускался только в _loading_finish, когда все обложки уже были
	# расшифрованы ГЛАВНЫМ потоком). Теперь фоновый поток расшифровывает
	# обложки ПАРАЛЛЕЛЬНО порционной сборке — к поздним плиткам кэш уже
	# готов, и главный поток почти не расшифровывает PNG сам.
	CardDatabase.prime_collection_cover_warmup()
	var created_tasks := 0
	# v148: порция по БЮДЖЕТУ КАДРА, а не «ровно 6 плиток» (см. выше).
	# v149: ПРИ ОТКРЫТОМ ЭКРАНЕ ЗАГРУЗКИ БЮДЖЕТ УДВОЕН (24 мс): игрок в это
	# время смотрит на панель прогресса и НЕ взаимодействует с кабинетом —
	# кадр можно отдать сборке, загрузка идёт заметно быстрее (отзыв №2:
	# «ещё оптимизировать запуск личного кабинета»). Оверлей закрыт — снова
	# 12 мс: интерфейс остаётся отзывчивым. Сам кабинет работает как раньше.
	var tile_frame_budget := 24.0 if is_instance_valid(_loading_overlay) else 12.0
	var frame_started_msec := float(Time.get_ticks_msec())
	for group_index in range(group_plans.size()):
		var group_plan: Dictionary = group_plans[group_index]
		var group_grid: HFlowContainer = cards_grid if group_index == 0 else _frag_grid
		for task in group_plan["tasks"]:
			if generation != _loading_generation or not is_inside_tree():
				return
			_create_planned_tile(task, group_plan["tiles"], group_plan["visuals"], group_grid)
			created_tasks += 1
			if float(Time.get_ticks_msec()) - frame_started_msec >= tile_frame_budget:
				_loading_report("tiles", 0.45 + 0.4 * float(created_tasks) / maxf(1.0, float(maxi(1, total_tasks))))
				await get_tree().process_frame
				frame_started_msec = float(Time.get_ticks_msec())
		_order_tile_group(group_plan["tiles"], group_grid, group_plan["present"])
	if is_instance_valid(_empty_label):
		_empty_label.visible = _tile_panels.is_empty()
	_finish_inventory_refresh()
	# v55: рамка и бейдж «главной» переезжают сразу, без ожидания клика.
	_apply_selection_highlight()

func _order_tile_group(tiles: Dictionary, grid: HFlowContainer, present: Array[String]) -> void:
				# Раскладывает существующие плитки в порядке каталога. Пересборки нет:
				# только move_child, поэтому прокрутка не сбрасывается.
				var index := 0
				for key in present:
						var tile: Variant = tiles.get(key)
						if tile is Control and is_instance_valid(tile):
									grid.move_child(tile as Control, index)
									index += 1

func _rebuild_data_index() -> void:
				_data_by_key.clear()
				for card_data in _cards:
						if card_data == null:
									continue
						_data_by_key[card_data.get_progress_key()] = card_data

func _current_ordered_keys() -> Array[String]:
				# v147: дедупликация через Dictionary — раньше ordered.has(key) был
				# ЛИНЕЙНЫМ поиском внутри цикла (O(n²): ~45 000 сравнений строк на
				# 300 карт, на каждую синхронизацию коллекции).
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
				# Точечное обновление: меняются только плитки этой карты (в обеих группах).
				if not is_inside_tree():
						return
				# v150: до окончания отложенной сборки интерфейса точечные обновления
				# не нужны: сразу после построения полную сборку сделает
				# _sync_inventory_chunked — с актуальными данными каталога.
				if not _ui_built:
						return
				var data: CardData = _data_by_key.get(card_id)
				if data == null:
						data = _find_card_by_key(card_id)
				if data == null:
						return
				# v36: карта может жить в ОБОИХ списках — копии на «КАРТАХ», фрагменты
				# на «ФРАГМЕНТАХ»; обновляем её присутствие в обеих группах.
				# v55: обновляются ВСЕ плитки карты — и плитка группы, и плитки копий
				# раскрытой карты (например, при начислении опыта конкретной копии).
				_sync_card_tiles(data, false)
				_sync_card_tiles(data, true)
				if is_instance_valid(_empty_label):
						_empty_label.visible = _tile_panels.is_empty()
				_finish_inventory_refresh()

func _group_ordered_keys(tiles: Dictionary) -> Array[String]:
	# Порядок плиток группы — по каталогу. v50: у карты один ключ-группа
	# (base#C<копия-представитель>) или базовый ключ (фрагменты).
	# v55: плитки копий РАСКРЫТОЙ карты идут СРАЗУ после плитки группы.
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
				# Карты ещё нет в локальном индексе (например, её только что создали
				# в редакторе) — перечитываем каталог (кэш уже сброшен редактором).
				var fresh_catalog: Array[CardData] = CardDatabase.get_player_cards(true)
				if not fresh_catalog.is_empty():
						_cards = fresh_catalog
						_rebuild_data_index()
						for card_data in _cards:
									if card_data != null and card_data.get_progress_key() == key:
												return card_data
				return null

func _make_inventory_tile(card_data: CardData, copy_uid: int = 0, fragment_mode := false) -> CollectionTile:
				var key := _tile_key_for(card_data, copy_uid)
				# v33: плитка — CollectionTile: её можно ПЕРЕТАСКИВАТЬ на панель действий
				# (двойной клик тоже отправляет карту на панель).
				var tile := CollectionTile.new()
				tile.room = self
				tile.tile_key = key
				# v36: плитка вкладки «ФРАГМЕНТЫ» тащит именно фрагменты.
				tile.fragment_mode = fragment_mode
				# v37/v42: запоминаем сущность плитки — КОНКРЕТНУЮ копию (uid в ключе).
				_tile_data_by_key[key] = card_data
				var copy_level := _card_level_by_key(key)
				_level_by_key[key] = clampi(copy_level, 1, 3)
				# v61/v64: ПЛИТКА СЖАТА ПО ФАКТУ. Держатель карты теперь 200px (ровно
				# карта) вместо 232px: фактическая ширина плитки была 244px (232 + поля
				# 12) — в стандартном окне помещались только 3 столбца. Теперь фактическая
				# ширина 216px и снова 4 СТОЛБЦА (4×216 + 3×28 = 948 ≤ ширины панели).
				# РАМКИ У ЯЧЕЙКИ С КАРТОЙ НЕТ (v64, и у главной, и у выделенной):
				# торцы веера свободно выходят вправо за плитку (в зазор сетки), при
				# наведении/выделении плитка поднимается поверх соседей.
				tile.custom_minimum_size = Vector2(216, 352)
				tile.mouse_filter = Control.MOUSE_FILTER_STOP
				tile.set_meta("progress_key", key)
				# v147: предрасчитанный нижний регистр имени — для поиска по коллекции
				# (раньше LocX.t + to_lower на КАЖДУЮ плитку при КАЖДОЙ букве запроса).
				tile.set_meta("title_lower", LocX.t(card_data.title).to_lower())
				# Единый вид плиток кабинета: без рамок и подложек; при наведении —
				# мягкая подсветка, у выбранной карты — чёткая рамка.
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
				# v60: ИСПРАВЛЕНИЕ СБРОСА ОБЛОЖКИ, часть 1. meta copy_uid ставится ДО
				# setup(): раньше обложка загружалась БЕЗ uid копии (общая/дефолтная),
				# а meta ставилась уже после — плитка копии до первой пересборки
				# показывала ЧУЖУЮ картинку (сворачивание/разворачивание списка копий
				# пересоздаёт плитки — выбор «слетал» обратно).
				# v37/v42: плитка показывает уровень ИМЕННО ЭТОЙ КОПИИ.
				# v50: подсказки перков при наведении — только на предпросмотре (попап).
				var is_group_tile := fragment_mode or int(copy_uid) <= 0 or int(copy_uid) == _display_copy_uid_for(card_data)
				if int(copy_uid) > 0 and not is_group_tile:
						visual.set_meta("copy_uid", int(copy_uid))
				# v77: во вкладке «ФРАГМЕНТЫ» целая карта скрыта (visible=false) —
				# полный setup() Card для неё лишний: именно он тормозил вход во
				# вкладку (полная сборка дерева карты в КАЖДОЙ плитке фрагментов).
				if not fragment_mode:
					visual.setup(card_data, true, false, false, clampi(copy_level, 1, 3))
				# v45: плитка копии ЗНАЕТ СВОЮ КОПИЮ (uid в meta): шкала опыта копии
				# теперь считается по записи ЭТОЙ копии, а не по общему прогрессу
				# карты — раньше у всех копий была одинаковая полоска опыта.
				# v58: плитка-ГРУППА — meta copy_uid НЕ получает: она показывает
				# ОБЩУЮ обложку карты (её и меняет ПКМ по группе).
				if not fragment_mode:
					visual._refresh_progress_ui()
				# v54: наложенные модификаторы видны на плитке сразу; v56: моды —
				# у КОНКРЕТНОЙ копии плитки, у остальных копий их НЕТ.
				if not fragment_mode:
					visual.set_collection_battle_mods(Global.get_card_battle_modifiers(card_data, int(copy_uid)))
				visual.set_process(false)
				visual.price_panel_background_enabled = false
				visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
				# v37: внутренние контролы декоративной карты не ловят мышь — драг
				# всегда стартует на самой ПЛИТКЕ (тащится карта или фрагменты, а не
				# внутренний элемент карты).
				_force_mouse_ignore_recursive(visual)
				# v50: ПОДЛОЖКА-АУРА плитки — мягкое свечение цвета редкости вместо
				# однородного фона (у фрагментов — нейтральное серебристое свечение).
				# v53: СТОПКА КОПИЙ «как у паков, только тише» — дополнительные копии
				# СЛЕГКА ВЫГЛЯДЫВАЮТ СПРАВА под небольшим углом (раньше были серые
				# полоски под низом карты).
				var card_holder := Control.new()
				card_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
				# v64: держатель = РОВНО КАРТА (200px): веер копий стоит на ТОЙ ЖЕ
				# позиции, что карта, и вращается вокруг ЕЁ правого нижнего угла —
				# у карты и торцов ОБЩИЙ ПРАВЫЙ УГОЛ. Торцы свободно выходят за
				# границы держателя — clip_contents выключен, ничего не обрезает.
				card_holder.custom_minimum_size = Vector2(200, 300)
				card_holder.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
				var tile_aura := TextureRect.new()
				var tile_aura_gradient := Gradient.new()
				tile_aura_gradient.set_color(0, Color(UiStyle.rarity_color(card_data.rarity), 0.30) if not fragment_mode else Color(0.72, 0.76, 0.86, 0.20))
				tile_aura_gradient.set_color(1, Color(UiStyle.rarity_color(card_data.rarity), 0.0) if not fragment_mode else Color(0.72, 0.76, 0.86, 0.0))
				var tile_aura_texture := GradientTexture2D.new()
				tile_aura_texture.gradient = tile_aura_gradient
				tile_aura_texture.fill = GradientTexture2D.FILL_RADIAL
				tile_aura_texture.fill_from = Vector2(0.5, 0.42)
				tile_aura_texture.fill_to = Vector2(0.5, 1.1)
				tile_aura_texture.width = 240
				tile_aura_texture.height = 320
				tile_aura.texture = tile_aura_texture
				tile_aura.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tile_aura.stretch_mode = TextureRect.STRETCH_SCALE
				tile_aura.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				tile_aura.mouse_filter = Control.MOUSE_FILTER_IGNORE
				tile_aura.name = "TileAura"
				card_holder.add_child(tile_aura)
				# v55: плитка ГРУППЫ (копия-представитель) — стопка «выглядывающих» копий
				# СПРАВА и КРУГЛАЯ КНОПКА-ТРЕУГОЛЬНИК под картой справа. Копийная плитка
				# (внутри раскрытой карты) — обычная: без стопки и кнопки.
				var peek_nodes: Array[Control] = []
				if not fragment_mode and is_group_tile:
						# v56: торцы кладутся «снизу вверх»: дальний — раньше, карта ляжет ПОВЕРХ
						# стопки; торец 0 (ближний) — самым верхним из торцов.
						for peek_index in range(3, -1, -1):
									# v56: торец — НАСТОЯЩАЯ Карта (Card) РОВНО ТОГО ЖЕ РАЗМЕРА, что
									# главная: полное оформление (схема, рамка, значки) и точные границы —
									# никакой «голой» обложки и выступающего вниз края.
									var peek_root := Control.new()
									# v57: размер торца = РОВНО CARD_SIZE главной карты (200×280). Раньше
									# торец был 200×300: при входе в кабинет копии «раздувались» и
									# свисали на 20px ниже карты (после раскрытия/сворачивания размер
									# волшебно становился нормальным).
									peek_root.size = Card.CARD_SIZE
									peek_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
									peek_root.visible = false
									# v56: опора вращения — ПРАВЫЙ НИЖНИЙ УГОЛ (веер вокруг него).
									peek_root.pivot_offset = peek_root.size
									# v66: масштаб торцов = РАЗМЕР КАРТЫ (1.0): «размеры до этого
									# были идеальные». Компактнее стал РАЗЛЁТ (шаги углов в
									# _apply_peek_stack_geometry), а не размер торцов.
									peek_root.scale = Vector2(PEEK_CARD_SCALE, PEEK_CARD_SCALE)
									var peek_card := Card.new()
									peek_card.hide_price_and_energy = true
									peek_card.price_panel_background_enabled = false
									peek_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
									# v147: БЕЗ setup() ПРИ СОЗДАНИИ. Торец создаётся скрытым (visible=false
									# ниже), а _update_tile_content при показе торца ВСЁ РАВНО зовёт его
									# полный setup() со своей копией-уровнем — создание 4 полных карт на
									# каждую плитку-группу было чистой потерей (вход в кабинет строил в ~5
									# раз больше карт, чем видно; у карт с 1 копией — впустую).
									# v57: БЕЗ анкоров FULL_RECT: setup() задаёт size = CARD_SIZE, анкоры
									# конфликтовали с ним — warning «non-equal opposite anchors» в
									# Card._build() и «плавающий» размер торца при входе в кабинет.
									peek_card.size = Card.CARD_SIZE
									peek_card.modulate = Color(1.0, 1.0, 1.0, 0.92)
									_force_mouse_ignore_recursive(peek_card)
									peek_card.set_process(false)
									peek_root.add_child(peek_card)
									card_holder.add_child(peek_root)
									peek_nodes.insert(0, peek_root)
						tile.set_meta("peek_nodes", peek_nodes)
				# v64: карта в позиции (0,0) держателя — её правый нижний угол
				# совпадает с точкой вращения веера копий (общий правый угол).
				visual.position = Vector2.ZERO
				card_holder.add_child(visual)
				content.add_child(card_holder)
				tile.visual_card = visual
				# v53: у ВЫДЕЛЕННОЙ карты — подпись «ГЛАВНАЯ КАРТА» (рамку даёт
				# выделение в _refresh_tile_style).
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
				# v55: КРУГЛАЯ кнопка-треугольник ПОД картой СПРАВА: вершиной вправо
				# раскрывает ВСЕ копии прямо в коллекции, вершиной влево сворачивает.
				if not fragment_mode and is_group_tile:
						var expand_btn := Control.new()
						expand_btn.name = "ExpandCopiesButton"
						# v61: кнопка «раскрыть» КРУПНЕЕ (44px вместо 30px), под краем веера.
						# v64: под ОБЩИМ правым нижним углом карты и веера (карта вернулась
						# на x=0 — угол на x=200). v65: на 22px НИЖЕ — раньше кнопка
						# прилипала к углу, куда сходятся все торцы веера.
						# v70: кнопка на 30px ЛЕВЕЕ — раньше она сильно выпирала вправо за
						# край плитки и было непонятно, к какой карте она относится.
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
					# v74: вкладка «ФРАГМЕНТЫ» показывает осколки в РАЗОБРАННОМ виде
					# (полосы с промежутками — как при переносе и на столе), а НЕ целую
					# карту с тёмными участками. Целая карта скрыта, куски — в держателе.
					visual.visible = false
					var frag_pieces_holder := Control.new()
					frag_pieces_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
					frag_pieces_holder.name = "FragPiecesHolder"
					frag_pieces_holder.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
					card_holder.add_child(frag_pieces_holder)
					tile.set_meta("frag_pieces_holder", frag_pieces_holder)
				# Имя карты под картой.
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
				_update_tile_content(tile, card_data, copy_uid, fragment_mode)
				return tile



func _update_tile_content(tile: Control, card_data: CardData, copy_uid: int = 0, fragment_mode := false) -> void:
				# v37/v42: подпись и затемнение — для КОНКРЕТНОЙ КОПИИ плитки.
				var copy_level := _card_level_by_key(_tile_key_for(card_data, copy_uid))
				var fragments := Global.get_card_fragment_count(card_data)
				# v69: ЗАЩИТА ОТ ПОЛНЫХ ПЕРЕСБОРОК ПЛИТОК. Разрезание карты, полёт,
				# пополнение очереди и любые обновления вызывают _sync_inventory, а каждая
				# синхронизация делала visual_card.setup() и setup() ВСЕХ торцов для КАЖДОЙ
				# плитки за один кадр (полный снос дерева карты, duplicate ресурса, сканы
				# папок обложек) — это и было «зависание» перед разрезанием и после него.
				# Теперь плитка пересобирается ТОЛЬКО когда реально изменились её входы
				# (копия, уровень, опыт, счётчики, обложка + mtime файла, схема, моды,
				# раскрытие стопки). Сигнатура хранится в meta «v69_content_sig».
				var content_sig := _tile_content_signature(card_data, int(copy_uid), bool(fragment_mode))
				if not content_sig.is_empty() and str(tile.get_meta("v69_content_sig", "")) == content_sig:
						return
				tile.set_meta("v69_content_sig", content_sig)
				var count_label: Label = tile.get_meta("count_label")
				if fragment_mode:
						count_label.text = LocX.t("fragments_d") % fragments
						# v74: держатель кусков — перерисовать стопку под текущее число
						# осколков (осколки показаны РАЗОБРАННЫМИ, как при переносе).
						if tile.has_meta("frag_pieces_holder"):
							var pieces_holder_v: Variant = tile.get_meta("frag_pieces_holder")
							if pieces_holder_v is Control and is_instance_valid(pieces_holder_v):
								var pieces_holder := pieces_holder_v as Control
								for old_piece in pieces_holder.get_children():
									old_piece.queue_free()
								if fragments > 0:
									var piece_stack := _make_fragment_pieces_stack(card_data, fragments)
									if piece_stack != null:
										# v77: ширина кусков = ширина карты (200): масштаб ТОЛЬКО по высоте.
										# Раньше стопка всегда сжималась по горизонтали до 200/214, и куски
										# выглядели «сплющенными» относительно ячеек с картами.
										var holder_box := Vector2(200.0, 300.0)
										var fit_scale: float = 1.0
										if piece_stack.size.y > holder_box.y:
											fit_scale = holder_box.y / piece_stack.size.y
										piece_stack.scale = Vector2(fit_scale, fit_scale)
										piece_stack.position = Vector2((holder_box.x - piece_stack.size.x * fit_scale) * 0.5 + 7.0 * fit_scale, holder_box.y - piece_stack.size.y * fit_scale)
										pieces_holder.add_child(piece_stack)
						# v74: целая карта на вкладке фрагментов скрыта — видны только куски.
						if tile.visual_card != null and is_instance_valid(tile.visual_card):
							tile.visual_card.visible = false
				else:
						# v50: у ГРУППЫ копий подписи «Копия N» БОЛЬШЕ НЕТ: сколько всего копий
						# карты и уровень показанной (старшей) копии.
						# v55: плитка ОТДЕЛЬНОЙ копии — СВОЯ подпись: уровень и опыт
						# именно этой копии (у каждой копии свои параметры).
						if int(copy_uid) > 0 and not tile.has_meta("expand_btn"):
							var copy_rec_v: Dictionary = Global.get_card_copy_record(card_data, int(copy_uid))
							count_label.text = LocX.t("level_d_d_xp") % [clampi(int(copy_rec_v.get("level", 1)), 1, 3), maxi(0, int(copy_rec_v.get("xp", 0)))]
						else:
							count_label.text = LocX.t("copies_d_level_d") % [Global.get_owned_card_count(card_data), clampi(copy_level, 1, 3)]
						# v56: торцы — КОНКРЕТНЫЕ дополнительные копии: СВОЙ уровень, СВОЯ
						# схема (meta copy_uid читает Card._current_design_variant).
						# РАСКРЫТАЯ карта стопку прячет — копии уже стоят в сетке коллекции.
						if tile.has_meta("peek_nodes"):
									var peek_extras: Array = [] if _expanded_card_keys.has(card_data.get_progress_key()) else _peek_extra_records(card_data)
									var peek_shown := 0
									for peek_node in (tile.get_meta("peek_nodes") as Array):
												if not (peek_node is Control and is_instance_valid(peek_node)):
																continue
												var peek_visible := peek_shown < peek_extras.size()
												(peek_node as Control).visible = peek_visible
												if peek_visible:
																var peek_record: Dictionary = peek_extras[peek_shown]
																var peek_level := clampi(int(peek_record.get("level", 1)), 1, 3)
																var peek_control := peek_node as Control
																var peek_card_node: Variant = null
																if peek_control.get_child_count() > 0:
																	peek_card_node = peek_control.get_child(peek_control.get_child_count() - 1)
																if peek_card_node is Card and is_instance_valid(peek_card_node):
																	(peek_card_node as Card).set_meta("copy_uid", int(peek_record.get("uid", 0)))
																	(peek_card_node as Card).setup(card_data, false, false, false, peek_level)
																	# v57: setup() пересобирает дерево карты и СБРАСЫВАЕТ фильтры мыши и
																	# флаги цены: торец снова начинал ловить клики/наведение — у главной
																	# карты не открывались свойства в свёрнутом виде, «выделялась» первая
																	# копия под ней. Восстанавливаем всё вручную после каждой пересборки.
																	(peek_card_node as Card).hide_price_and_energy = true
																	(peek_card_node as Card).price_panel_background_enabled = false
																	(peek_card_node as Card).mouse_filter = Control.MOUSE_FILTER_IGNORE
																	_force_mouse_ignore_recursive(peek_card_node as Node)
																	(peek_card_node as Card).size = Card.CARD_SIZE
																	(peek_card_node as Card).set_process(false)
																	(peek_card_node as Card).modulate = Color(1.0, 1.0, 1.0, 0.92)
												peek_shown += 1
									_apply_peek_stack_geometry(tile, false)
						# v55: круглая кнопка копий — когда копий ДВЕ и больше.
						if tile.has_meta("expand_btn"):
									var expand_node: Variant = tile.get_meta("expand_btn", null)
									if expand_node is Control and is_instance_valid(expand_node):
																(expand_node as Control).visible = Global.get_owned_card_count(card_data) >= 2 and _tile_key_is_main(str(tile.get_meta("progress_key")))
				var rarity_label: Label = tile.get_meta("rarity_label")
				rarity_label.text = Global.get_rarity_name(card_data.rarity)
				UiStyle.style_rarity_label(rarity_label, card_data.rarity, 12)
				# v20/v36: на вкладке «ФРАГМЕНТЫ» карта ВСЕГДА показывается в виде
				# фрагментов; на «КАРТАХ» — целая и яркая.
				var visual_card: Card = tile.visual_card
				# v77: у плитки фрагментов карта скрыта — НЕ пересобираем её вовсе:
				# второй setup() на каждую плитку убран, вход во вкладку быстрее.
				if visual_card != null and is_instance_valid(visual_card) and not fragment_mode:
						# v45/v56: метка копии ДО пересборки вида — у копии СВОЯ схема оформления,
						# и Card._current_design_variant должен увидеть copy_uid ещё при setup.
						# v58: плитка-ГРУППА (с кнопкой копий) — meta НЕ ставится: у группы
						# ОБЩАЯ обложка карты.
						if int(copy_uid) > 0 and not tile.has_meta("expand_btn"):
									visual_card.set_meta("copy_uid", int(copy_uid))
									visual_card.remove_meta("xp_copy_uid")
						else:
									visual_card.remove_meta("copy_uid")
									# v70: полоса опыта плитки-ГРУППЫ — опыт копии-представителя
									# (Card._refresh_progress_ui читает meta xp_copy_uid;
									# copy_uid группе не ставится — она меняет и выбор обложки).
									var group_xp_uid := _display_copy_uid_for(card_data)
									if group_xp_uid > 0:
												visual_card.set_meta("xp_copy_uid", group_xp_uid)
									else:
												visual_card.remove_meta("xp_copy_uid")
						# v60: ГЛАВНОЕ ИСПРАВЛЕНИЕ СБРОСА ОБЛОЖКИ, часть 2. В v59 блок
						# пересборки оказался ВНУТРИ ветки else: у копийных плиток
						# (copy_uid > 0) ставилась только meta, а setup() НЕ вызывался —
						# обложка копии не перечитывалась НИ ПРИ ОДНОЙ синхронизации, и
						# плитка оставалась со старой/чужой картинкой. Теперь meta — в
						# if/else, а пересборка идёт ДЛЯ ОБОИХ веток при каждой
						# синхронизации: плитка всегда читает СВЕЖУЮ обложку (общую или
						# свою у копии) и не «слетает» после сворачивания/разворачивания.
						visual_card.setup(card_data, true, false, false, clampi(copy_level, 1, 3))
						# v57: setup() вернул карте mouse_filter STOP — карта перехватывала
						# клики у плитки (драг/ПКМ) после пересборки.
						_force_mouse_ignore_recursive(visual_card)
						visual_card._refresh_progress_ui()
						# v54: бонусы модификаторов видны на плитке; v56: моды — ЕЁ копии.
						visual_card.set_collection_battle_mods(Global.get_card_battle_modifiers(card_data, int(copy_uid)))
						var shading_owned := 0 if fragment_mode else 1
						FragmentsFXScript.apply_ownership_shading(visual_card, shading_owned, fragments if fragment_mode else 0)


# --- v69: СИГНАТУРА ПЛИТКИ (пропуск полных пересборок) ---------------------------
func _tile_design_sig_for(card_data: CardData, copy_uid: int, level: int) -> String:
				# Зеркало Card._current_design_variant для плитки: схема копии → переопределение
				# кабинета (по уровню) → уровневая схема карты → схема карты → глобальная.
				# Вход в сигнатуру: смена схемы копии/уровня/глобальной меняет сигнатуру —
				# плитка пересобирается с новым оформлением.
				if card_data == null:
						return ""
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
				return variant_id

func _tile_cover_sig_for(card_data: CardData, copy_uid: int, level: int) -> String:
				# Путь обложки (тот же, что выберет Card) + mtime файла: картинка, заменённая
				# под тем же именем, меняет mtime — плитка пересобирается со свежей картинкой.
				var cover_path := CardDatabase.get_card_auto_cover_path(card_data, clampi(level, 1, 3), true, maxi(0, int(copy_uid)))
				# v147: mtime — через кэш CardDatabase.cached_cover_mtime (TTL 3 c):
				# сигнатуры опрашивали диск до 5 раз на плитку при КАЖДОМ sync'е.
				var cover_mtime := CardDatabase.cached_cover_mtime(cover_path)
				return cover_path + "#" + str(cover_mtime)

func _tile_content_signature(card_data: CardData, copy_uid: int, fragment_mode: bool) -> String:
				# v69: все входы _update_tile_content одной строкой. Пустая строка — карточка
				# без данных (пересборка не пропускается).
				if card_data == null:
						return ""
				# v77: у плитки фрагментов виден только стек кусков (зависит от
				# числа осколков) — дешёвая сигнатура: без проверки mtime обложки и
				# хэшей модов на каждую плитку при каждой синхронизации (лишний
				# дисковый ввод-вывод тормозил вкладку).
				# v79: блок стоял ВНУТРИ «if card_data == null» ПОСЛЕ return — Godot
				# предупреждал UNREACHABLE_CODE (строка 1820), а дешёвая сигнатура
				# фрагментов не работала вовсе (плитки шли по медленному пути).
				if fragment_mode:
						return "|".join(PackedStringArray(["frag", str(card_data.get_progress_key()), str(Global.get_card_fragment_count(card_data))]))
				var copy_level := _card_level_by_key(_tile_key_for(card_data, copy_uid))
				var parts: Array[String] = [
						str(card_data.get_progress_key()),
						str(copy_uid),
						str(copy_level),
						"1" if fragment_mode else "0",
						str(Global.get_owned_card_count(card_data)),
						str(Global.get_card_fragment_count(card_data)),
						# v70: смена копии-представителя (и её опыта) обновляет плитку.
						str(_display_copy_uid_for(card_data)),
						str(int(Global.get_card_copy_record(card_data, _display_copy_uid_for(card_data)).get("xp", 0))),
						"1" if _expanded_card_keys.has(card_data.get_progress_key()) else "0",
						_tile_cover_sig_for(card_data, int(copy_uid), copy_level),
						_tile_design_sig_for(card_data, int(copy_uid), copy_level),
						str(hash(Global.get_card_battle_modifiers(card_data, int(copy_uid)))),
						str(Global.get_rarity_name(card_data.rarity)),
				]
				if int(copy_uid) > 0 and not fragment_mode:
						var copy_record := Global.get_card_copy_record(card_data, int(copy_uid))
						parts.append(str(int(copy_record.get("xp", 0))))
				for peek_record in ([] if fragment_mode else _peek_extra_records(card_data)):
						var peek_uid := int((peek_record as Dictionary).get("uid", 0))
						var peek_level := clampi(int((peek_record as Dictionary).get("level", 1)), 1, 3)
						parts.append("%d:%d:%s:%s" % [peek_uid, peek_level, _tile_design_sig_for(card_data, peek_uid, peek_level), _tile_cover_sig_for(card_data, peek_uid, peek_level)])
				return "|".join(PackedStringArray(parts))


func _on_tile_hover(tile: Control, hovered: bool) -> void:
				tile.set_meta("hovered", hovered)
				_refresh_tile_style(tile)
				_set_tile_glow(tile, hovered)

# v152: СВЕЧЕНИЕ ПРИ НАВЕДЕНИИ — аура плитки (TileAura, радиальный градиент
# цвета редкости) плавно разгорается тёплым светом; при уходе курсора
# возвращается к обычному виду. Чисто визуальный эффект: раскладка, выбор
# плитки, веер копий и перетаскивание не затронуты. Твин хранится в meta
# плитки — повторный вход/выход не копит параллельные анимации.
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
				glow_tween.tween_property(aura, "modulate", Color(1.55, 1.4, 1.02, 1.0) if hovered else Color.WHITE, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				tile.set_meta("glow_tween", glow_tween)

func _refresh_tile_style(tile: Control) -> void:
				if not is_instance_valid(tile):
									return
				var style: Variant = tile.get_meta("tile_style")
				if not (style is StyleBoxFlat):
									return
				var selected := str(tile.get_meta("progress_key", "")) == _selected_key
				var hovered := bool(tile.get_meta("hovered", false))
				var box := style as StyleBoxFlat
				# v64: РАМКИ У ЯЧЕЙКИ С КАРТОЙ БОЛЬШЕ НЕТ ВООБЩЕ (просьба игрока):
				# ни постоянной золотой у главной карты (v55), ни яркой у выделенной.
				# Состояние читается по мягкой подсветке фона, подъёму плитки над
				# соседями и бейджу «ГЛАВНАЯ КАРТА». Наведённая/выделенная плитка
				# ПОДНИМАЕТСЯ над соседями: торцы веера рисуются ПОВЕРХ карт справа.
				tile.z_index = 3 if (selected or hovered) else 0
				if selected:
									box.bg_color = Color(1.0, 1.0, 1.0, 0.05)
				elif hovered:
									box.bg_color = Color(1.0, 1.0, 1.0, 0.03)
				else:
									box.bg_color = Color(1.0, 1.0, 1.0, 0.0)
				box.border_color = Color(1.0, 1.0, 1.0, 0.0)
				box.set_border_width_all(0)
				# v55: стопка «выглядывающих» копий дышит вслед за состоянием плитки
				# (нейтрально / при наведении / при выделении — глубже всего).
				_apply_peek_stack_geometry(tile, true)

func _apply_selection_highlight() -> void:
				# v53: бейдж «ГЛАВНАЯ КАРТА» — только на вкладке «КАРТЫ».
				for fragment_pass in 2:
						var tiles: Dictionary = _frag_tile_panels if fragment_pass == 1 else _tile_panels
						for key in tiles.keys():
									var tile: Variant = tiles[key]
									if tile is Control and is_instance_valid(tile):
												_refresh_tile_style(tile as Control)
												# v81: бейдж «ГЛАВНАЯ КАРТА» — ТОЛЬКО у РАСКРЫТОЙ карты: в свёрнутом
												# варианте подпись на карте больше не пишется (просьба игрока).
												var badge_card: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
												var show_badge: bool = fragment_pass == 0 and _tile_key_is_main(str(key)) and badge_card != null and _expanded_card_keys.has(badge_card.get_progress_key())
												if (tile as Control).has_meta("main_badge"):
																var badge: Variant = (tile as Control).get_meta("main_badge")
																if badge is Label and is_instance_valid(badge):
																	(badge as Label).visible = show_badge

func _on_tile_input(event: InputEvent, tile_key: String, fragment_mode := false, _tile_node: Control = null) -> void:
				# v37: обработчик получает КЛЮЧ ПЛИТКИ — конкретной копии карты (v42).
				var card_data: CardData = _card_data_by_key(tile_key)
				if event is InputEventMouseButton and event.pressed:
						if event.button_index == MOUSE_BUTTON_RIGHT:
									if event.shift_pressed:
												# v33: тестовое действие перенесено на Shift+ПКМ: +1 фрагмент.
												Global.add_card_fragments(card_data, 1)
												AudioManager.play_sfx("click")
												return
									# v33: меню действий открывается ПРАВОЙ кнопкой (было ЛКМ).
									AudioManager.play_sfx("click")
									_selected_key = tile_key
									_apply_selection_highlight()
									# v41/v42: в меню действий запоминаем уровень копии — подробные
									# характеристики и повышение уровня касаются ИМЕННО ЭТОЙ копии.
									# v55: окно открывается для КОНКРЕТНОЙ копии плитки (у копийной плитки —
									# её uid): «СДЕЛАТЬ ГЛАВНОЙ» и характеристики касаются именно её.
									# v58: плитка-ГРУППА — это САМА КАРТА: обложка и цветовая схема
									# меняются карте, а не «копии-представителю» (раньше смена
									# обложки уходила в запись одной копии, и обложка карты
									# «не менялась» ни в колоде, ни в бою).
									var popup_copy_uid := _tile_copy_uid_for(str(tile_key))
									if _tile_key_is_main(str(tile_key)):
										popup_copy_uid = 0
									_open_actions_popup(card_data, clampi(int(_level_by_key.get(tile_key, 1)), 1, 3), popup_copy_uid)
									return
						if event.button_index == MOUSE_BUTTON_LEFT:
									if event.double_click:
																# v33: двойной клик — карта ПЕРЕЛЕТАЕТ на панель действий.
																# v36: с вкладки «ФРАГМЕНТЫ» — в режим сборки из фрагментов.
																# v55: копийная плитка уходит на стол ИМЕННО ЭТОЙ копией.
																var tile_uid := _tile_copy_uid_for(str(tile_key))
																if tile_uid > 0:
																	_bench_drop_copy_uid(card_data.get_progress_key(), tile_uid, _tile_global_rect(str(tile_key)))
																else:
																	# v74: один осколок, с Shift — все доступные.
																	_bench_send_from_tile(tile_key, fragment_mode, event.shift_pressed)
																return
									if event.shift_pressed:
												# v42: опыт получает ИМЕННО ТА КОПИЯ, чья плитка кликнута.
												_add_test_experience(card_data, _tile_copy_uid_for(tile_key))
									else:
												AudioManager.play_sfx("click")
												_selected_key = tile_key
												_apply_selection_highlight()


# v58: клик по пустому месту коллекции или по столу — снять выделение карты.
func _on_empty_area_input(event: InputEvent, _source: String) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _selected_key != "":
			_selected_key = ""
			_apply_selection_highlight()

func _add_test_experience(card_data: CardData, copy_uid: int = 0) -> void:
				# v42: опыт начисляется в опыт ИМЕННО КЛИКНУТОЙ КОПИИ (у каждой копии
				# свой xp в card_copies) — копии больше не качаются «все разом».
				var result: Dictionary = Global.add_card_test_experience(card_data, 100, copy_uid)
				AudioManager.play_sfx("click")
				_bench_flash_status(LocX.t("d_opyta_kopiya_d_d_ur") % [int(result.get("gained", 0)), _copy_number_by_uid(card_data, copy_uid), int(result.get("level", 1))])


# -----------------------------------------------------------------------------
# Всплывающее меню действий по карте (ЛКМ по плитке в списке).
# -----------------------------------------------------------------------------
func _open_actions_popup(card_data: CardData, tile_level: int = 0, copy_uid: int = 0) -> void:
				_close_actions_popup()
				_popup_copy_uid = copy_uid
				if card_data == null:
						return
				_popup_card = card_data
				# v41: уровень уровневой сущности, из которой открыто меню (0 — уровень
				# отображения). Повышение уровня, обложки и характеристики — для неё.
				_popup_card_level = clampi(int(tile_level), 0, 3)
				var popup_root := Control.new()
				popup_root.name = "CardActionsPopup"
				# v79: меню действий выше карт: у выделенной/наведённой плитки
				# z_index=3, у слоя перелётов 100 — без подъёма плитки перекрывали окно.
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
				# v16: панель шире — слева КРУПНАЯ КАРТА, справа действия с ней.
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
				# КАРТА КРУПНО СЛЕВА: превью обновляется вместе с уровнем карты.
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
				# v59: ИМЯ + СХЕМА + ОБЛОЖКА — одна строка: список схем узкий и
				# прижат вправо, кнопка обложки рядом; выбор обложки раскрывается
				# сразу под этой строкой.
				var title_row := HBoxContainer.new()
				title_row.add_theme_constant_override("separation", 8)
				content.add_child(title_row)
				title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				title_row.add_child(title)
				popup_root.set_meta("title_label", title)
				# v59: выбор обложки — СРАЗУ ПОД строкой имени (не в самом низу окна).
				_popup_covers_section = VBoxContainer.new()
				_popup_covers_section.add_theme_constant_override("separation", 6)
				_popup_covers_section.visible = false
				content.add_child(_popup_covers_section)
				var rarity_label := Label.new()
				content.add_child(rarity_label)
				popup_root.set_meta("rarity_label", rarity_label)
				# v54: «СДЕЛАТЬ ГЛАВНОЙ» — ПРЯМО В ОКНЕ параметров (раньше кнопка
				# жила в удалённом разделе «КОПИИ КАРТЫ»). Видна, когда окно открыто
				# для КОНКРЕТНОЙ копии (ПКМ по копии в списке) и та ещё не главная.
				var make_main_button := Button.new()
				make_main_button.text = LocX.t("make_main")
				make_main_button.focus_mode = Control.FOCUS_NONE
				make_main_button.pressed.connect(_make_popup_copy_main)
				make_main_button.visible = false
				content.add_child(make_main_button)
				popup_root.set_meta("make_main_button", make_main_button)
				# v41: ПОДРОБНЫЕ ХАРАКТЕРИСТИКИ — блок со всеми параметрами сущности
				# (уровень, опыт, защита по зонам, перки, копии, фрагменты, модификаторы).
				# v59: заголовок «ПОДРОБНЫЕ ХАРАКТЕРИСТИКИ» убран — характеристики идут сразу, без повторов.
				var details_box := VBoxContainer.new()
				details_box.add_theme_constant_override("separation", 2)
				content.add_child(details_box)
				popup_root.set_meta("details_box", details_box)
				# v35/v38: из меню убраны «НА ПАНЕЛЬ УЛУЧШЕНИЙ», «СОЗДАТЬ КАРТУ»,
				# «РАСПЫЛИТЬ КАРТУ», «ИЗМЕЛЬЧИТЬ КАРТУ», «ПРОДАТЬ КАРТУ» и
				# «РАСПЫЛИТЬ ФРАГМЕНТ» — действия над картой и фрагментами теперь
				# ТОЛЬКО кнопками на панели действий. Остались: описание и обложки.
				# Выбор обложки — раскрывающаяся секция внутри меню.
				# v52: ЦВЕТОВАЯ СХЕМА КАРТЫ — смена прямо в кабинете (по уровню).
				# v56: окно открыто для КОНКРЕТНОЙ копии — меняем схему ТОЛЬКО ЕЙ,
				# оформление других копий и главной карты не трогается.
				# v59: список УЖЕ (170px), БЕЗ подписи «цветовая схема» и БЕЗ кнопки
				# «СБРОС» — первый пункт «По умолчанию» возвращает стандартную схему.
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
						# v56: плитки перерисовываются сразу — у копии остаётся СВОЯ схема.
						_sync_inventory()
						_refresh_actions_popup()
				)
				title_row.add_child(scheme_option)
				# v59: кнопка «ОБЛОЖКА» — справа от списка схем, на уровне имени.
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
				# v56: пункт «КОПИИ КАРТЫ» в окне параметров не нужен: копии живут
				# прямо в коллекции (веер-стопка и круглая кнопка у главной карты),
				# а у конкретной копии здесь настраивается СВОЯ схема оформления.
				var close_button := Button.new()
				close_button.text = LocX.t("close")
				close_button.pressed.connect(_close_actions_popup)
				content.add_child(close_button)
				add_child(popup_root)
				_actions_popup = popup_root
				_refresh_actions_popup()

func _on_popup_dimmer_input(event: InputEvent) -> void:
				if event is InputEventMouseButton and event.pressed:
						_close_actions_popup()

func _close_actions_popup() -> void:
				# v41: выбранная в окне обложка доезжает до коллекции ТОЛЬКО при
				# закрытии окна — пока окно открыто, плитки коллекции не меняются.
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
				# v16: превью слева всегда показывает текущее состояние карты
				# (уровень, обложка) — перечитываем данные карты заново.
				if is_instance_valid(_popup_preview_card):
						# v41: превью показывает сущность ТОГО уровня, из которой открыто окно.
						# v56: и СХЕМУ конкретной копии (meta copy_uid до пересборки).
						if int(_popup_copy_uid) > 0:
								_popup_preview_card.set_meta("copy_uid", int(_popup_copy_uid))
						else:
								_popup_preview_card.remove_meta("copy_uid")
						_popup_preview_card.setup(_popup_card, false, false, false, _popup_level_for_display())
						_popup_preview_card.set_display_size(Vector2(280.0, 392.0))
						# v54: окно параметров тоже показывает наложенные бонусы; v56 — ЕЁ копии.
						_popup_preview_card.set_collection_battle_mods(Global.get_card_battle_modifiers(_popup_card, int(_popup_copy_uid)))
				# v54: кнопка «СДЕЛАТЬ ГЛАВНОЙ» — видимость по конкретной копии.
				_refresh_popup_make_main()
				var title: Label = _actions_popup.get_meta("title_label")
				title.text = LocX.t(_popup_card.title)
				var rarity_label: Label = _actions_popup.get_meta("rarity_label")
				rarity_label.text = Global.get_rarity_name(_popup_card.rarity)
				UiStyle.style_rarity_label(rarity_label, _popup_card.rarity, 15)
				# v41: обновляем блок подробных характеристик.
				_refresh_popup_details()
				# v38: кнопка «РАСПЫЛИТЬ ФРАГМЕНТ» переехала на панель действий.
				_refresh_resources()
				if is_instance_valid(_popup_covers_section) and _popup_covers_section.visible:
						_refresh_popup_covers()

# v41: уровень сущности для окна действий (0 — уровень отображения).
func _popup_level_for_display() -> int:
				if _popup_card == null:
						return 1
				if _popup_card_level > 0:
						return clampi(_popup_card_level, 1, 3)
				return clampi(Global.get_card_display_level(_popup_card), 1, 3)

# v41: одна строка подробных характеристик «название — значение».

# v41: заполнение блока «ПОДРОБНЫЕ ХАРАКТЕРИСТИКИ» текущей сущности.
func _theme_hex(color_value: Color) -> String:
				# v50: цвет темы в #rrggbb для BBCode подробных характеристик.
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
				# v44: информация — ТА ЖЕ, что в бою по правому клику (единый
				# формат Global.build_card_info_bbcode), без перегруженных строк.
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
				# v50: цвета строк — из ПАЛИТРЫ ТЕКУЩЕЙ ТЕМЫ: в светлой теме подробные
				# характеристики тёмные и читаемые (раньше были светлые «втопленные» строки).
				var accent_hex := _theme_hex(ThemeManager.c("accent"))
				var muted_hex := _theme_hex(ThemeManager.c("muted"))
				var text_hex := _theme_hex(ThemeManager.c("text"))
				# v59: строка редкости НЕ дублируется (она уже под именем карты).
				var bb := Global.build_card_info_bbcode(card, card.defense, card.def_top, card.def_front, card.def_back, card.cost, card.price, Global.get_rarity_name(card.rarity), xp_line, perk_lines, description, accent_hex, muted_hex, text_hex, false)
				var info_label := RichTextLabel.new()
				info_label.bbcode_enabled = true
				info_label.fit_content = true
				info_label.scroll_active = false
				info_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				info_label.add_theme_font_size_override("normal_font_size", 13)
				info_label.add_theme_font_size_override("bold_font_size", 13)
				info_label.add_theme_color_override("default_color", ThemeManager.c("text"))
				# v50: подложка характеристик управляется темой (tm_managed).
				info_label.text = bb
				details_box.add_child(info_label)

# ---------------------------------------------------------------------
# Выбор обложки карты: обложки своего уровня и ниже из папки
# assets/Pics/Cards/<имя карты>/1|2|3 (обложка смерти там же, вне подпапок).
# ---------------------------------------------------------------------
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
				# v41: обложки показываются для уровня СУЩНОСТИ из окна, а не только
				# для уровня отображения карты.
				var card_level := _popup_level_for_display()
				var cover_directory := CardDatabase.get_card_cover_directory(_popup_card)
				# v57: окно открыто для КОПИИ — выделение по ЕЁ обложке; нет своей —
				# подсвечивается общая обложка карты (она и показывается).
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
				# v57: у копии сброс активен только если у копии СВОЯ обложка.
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
				var border_color := UiStyle.COLOR_LINE
				var border_width := 1
				if relative_path == selected_relative:
						border_color = UiStyle.COLOR_TEXT
						border_width = 2
				elif cover_path == auto_cover_path:
						border_color = UiStyle.COLOR_LINE_STRONG
				for style_name in ["normal", "hover", "pressed", "focus"]:
						var style := StyleBoxFlat.new()
						style.bg_color = UiStyle.COLOR_PANEL_2
						style.set_border_width_all(border_width)
						style.border_color = border_color
						style.set_corner_radius_all(6)
						style.content_margin_left = 4.0
						style.content_margin_right = 4.0
						style.content_margin_top = 4.0
						style.content_margin_bottom = 4.0
						if style_name == "hover":
									style.bg_color = Color(0.16, 0.16, 0.18)
						cover_button.add_theme_stylebox_override(style_name, style)
				# v41: предпросмотр обложки В ОКНЕ — при наведении и при выборе;
				# карта в коллекции не меняется, пока окно открыто.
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

# v41: временная обложка на карте ПРЕДПРОСМОТРА окна (наведение/выбор).
func _preview_cover_in_popup(relative_path: String) -> void:
				if _popup_card == null or not is_instance_valid(_popup_preview_card):
						return
				var art_rect: TextureRect = _popup_preview_card.art_texture_rect
				if not is_instance_valid(art_rect):
						return
				# v83: картинки карт скрыты (Ctrl+Shift+B) — предпросмотр показывает заглушку.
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
						# Нет наведения/файла — вернуть текущую обложку сущности.
						_popup_preview_card._update_card_art()

func _on_cover_selected(relative_path: String) -> void:
				if _popup_card == null:
						return
				# v57: окно открыто для КОНКРЕТНОЙ КОПИИ — обложка меняется ТОЛЬКО ЕЙ
				# (раньше менялась общая обложка карты: после перезахода в кабинет
				# обложка «менялась у всех копий»).
				if int(_popup_copy_uid) > 0:
						Global.set_card_copy_cover(_popup_card, int(_popup_copy_uid), relative_path)
				else:
						Global.set_selected_card_cover(_popup_card, relative_path)
				_refresh_popup_covers()
				# v41: картинка меняется на карте В ОКНЕ (закреплённый предпросмотр);
				# до закрытия окна коллекция остаётся прежней.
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
				# v36/v37: обложка меняется в плитках ОБЕИХ вкладок и на ВСЕХ уровневых
				# плитках карты (ключи base, base#L2, base#L3).
				# v58: и на ГРУППОВОЙ плитке (ключ base#C<uid>) — раньше после смены
				# обложки группа оставалась со старой картинкой до перезахода.
				var base_key := _popup_card.get_progress_key()
				for visuals in [_tile_cards, _frag_tile_cards]:
						for tile_key in visuals.keys():
									if str(tile_key).get_slice("#L", 0).get_slice("#C", 0) != base_key:
												continue
									var tile_card: Variant = visuals.get(tile_key)
									if tile_card is Card and is_instance_valid(tile_card):
												(tile_card as Card)._update_card_art()
				# v60: ИСПРАВЛЕНИЕ СБРОСА ОБЛОЖКИ, часть 3. Торцы веера — ТОЖЕ
				# настоящие карты со своими обложками: обновляем их сразу при
				# закрытии окна (раньше стопка за главной картой оставалась со
				# старой картинкой до первой синхронизации).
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

# --- Действия над выбранной картой -------------------------------------------


func _on_craft_animation_finished() -> void:
				# После анимации сборки синхронизируем список с сохранённым
				# инвентарём: карта гарантированно остаётся в кабинете и в файле
				# сохранения (копия добавляется и сохраняется в Global.craft_card).
				_refresh_resources()
				_sync_inventory()

# --- v24: лёгкий полёт монеток без модального окна CardFragmentsFX ----------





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
				# Иконка строится на custom_minimum_size — вне контейнера размер надо
				# задать явно, иначе круг схлопнется в точку.
				coin.size = Vector2(coin_size, coin_size)
				coin.pivot_offset = coin.size * 0.5
				coin.mouse_filter = Control.MOUSE_FILTER_IGNORE
				coin.z_index = 60
				return coin

func _launch_coin_flight(kind: String, amount: int, target: Control, origin_rect: Rect2, tick: Callable) -> void:
				# До 10 иконок ресурса вылетают из места карты и влетают в счётчик;
				# каждый прилёт дёргает tick(число прилетевших) — так же, как раньше
				# делал CardFragmentsFX, но без полноэкранной анимации разделения.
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
				# Счётчик прилёта хранится в meta слоя (узлы передаются по ссылке, поэтому
				# лямбды безопасно увеличивают общий счётчик между своими вызовами).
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
				if Global.card_inventory_changed.is_connected(_on_inventory_changed):
						Global.card_inventory_changed.disconnect(_on_inventory_changed)
				closed.emit()
				queue_free()

func _notification(what: int) -> void:
				# v45: конец любого переноса (бросок ИЛИ отмена) — снять зелёный
				# предпросмотр модификатора с плитки/карты стола.
				if what == NOTIFICATION_DRAG_END:
						_clear_drag_forecast()


func _unhandled_input(event: InputEvent) -> void:
				if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
						# Вьюпорт сохраняем ДО закрытия: после queue_free сцена может
						# освободить узел, и get_viewport() вернёт null.
						var viewport := get_viewport()
						if _pack_overlay_active:
									# v36: полноэкранное открытие пака — Esc не закрывает комнату
									# посреди анимации (пропустить перевод можно кликом или Пробелом).
									if viewport != null:
												viewport.set_input_as_handled()
									return
						if is_instance_valid(_actions_popup):
									# Сначала закрывается всплывающее меню, затем комната.
									_close_actions_popup()
									if viewport != null:
												viewport.set_input_as_handled()
									return
						if not _expanded_card_keys.is_empty():
												# v55: ESC СНАЧАЛА сворачивает раскрытые копии, потом комнату.
												_collapse_all_expanded(false)
												if viewport != null:
																viewport.set_input_as_handled()
												return
						_close()
						if viewport != null:
									viewport.set_input_as_handled()

# =====================================================================
# v36: ПАНЕЛЬ ДЕЙСТВИЙ — карты из коллекции, фрагменты и паки кладутся сюда.
# Сиреневое место — одиночная карта (или СБОРКА из фрагментов), синие
# места — пара одинаковых карт, лежащий пак — по центру. В БЕЛОЙ полосе
# появляются действия: «УЛУЧШИТЬ» у пары; распыление/продажа/разделение у
# одиночной; «ОБЪЕДИНИТЬ» у сборки; «ОТКРЫТЬ» у пака; «МОДИФИЦИРОВАТЬ»
# после значка из ЖЁЛТОЙ зоны.
# =====================================================================

func _make_drag_preview_wrapper(visual: Control, grab_point: Vector2) -> Control:
	# v64: ЕДИНАЯ обёртка переноса «как у карт и паков» (DragVisual):
	# 1) призрак держится ЗА ТОЧКУ ЗАХВАТА курсора (position = -точка,
	#    pivot_offset = точка захвата);
	# 2) при движении ПОКАЧИВАЕТСЯ (DragVisual.gd — наклон и лёгкое
	#    растяжение от скорости курсора);
	# 3) z_index 4096 — призрак рисуется ПОВЕРХ всех плиток: у наведённой/
	#    выделенной плитки коллекции z_index=3, и призраки фрагментов/карт
	#    без этого уходили ПОД карты («фрагменты ниже карт при переносе»).
	var wrapper := Control.new()
	wrapper.set_script(DRAG_VISUAL_SCRIPT)
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrapper.clip_contents = false
	wrapper.z_index = 4096
	var visual_size := visual.size
	if visual_size.x < 1.0 or visual_size.y < 1.0:
		# Нулевой размер обёртки «clip или смещает» призрак (см. комментарий
		# в Card._get_drag_data) — подставляем размер карты коллекции.
		visual_size = Vector2(200, 280)
		visual.size = visual_size
	wrapper.custom_minimum_size = visual_size
	wrapper.size = visual_size
	var clamped := grab_point.clamp(Vector2.ZERO, visual_size)
	visual.position = -clamped
	visual.pivot_offset = clamped
	wrapper.visual_node = visual
	wrapper.add_child(visual)
	return wrapper


class CollectionTile extends PanelContainer:
				# Плитка коллекции: перетаскивается на панель действий (как карты
				# в бою); принимает значки модификаторов — наложение на карту
				# ПРЯМО в коллекции.
				# v36: fragment_mode = true — плитка вкладки «ФРАГМЕНТЫ»: тащит не карту,
				# а именно ФРАГМЕНТЫ (стопку полосок), и двойной клик ведёт в сборку.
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
					# v56: плитка копии/группы тащит КОНКРЕТНУЮ копию (uid). Раньше этот
					# блок оказался ВНУТРИ ветки fragment_mode ПОСЛЕ return — мёртвый код:
					# копии тащились как обычная карта с ключом «#C<uid>», стол их НЕ
					# принимал (прокачанную копию нельзя было положить на стол), и сыпалось
					# предупреждение UNREACHABLE_CODE.
					var drag_copy_uid: Variant = room.call("_tile_copy_uid_for", tile_key)
					if int(drag_copy_uid) > 0:
						var copy_record: Dictionary = Global.get_card_copy_record(card_data, int(drag_copy_uid))
						var copy_level := clampi(int(copy_record.get("level", 1)), 1, 3)
						# v64: перенос копии КАК У ПАКОВ И КАРТ: держится за точку захвата,
						# покачивается (DragVisual) и рисуется ПОВЕРХ плиток (z_index 4096 —
						# у наведённой/выделенной плитки z_index=3).
						var copy_ghost: Card = room.call("_make_bench_ghost_card", card_data, Vector2(200, 280), copy_level)
						if copy_ghost != null:
							var copy_offset := Vector2.ZERO
							if is_instance_valid(visual_card) and visual_card.size.x > 1.0:
								copy_offset = visual_card.get_global_rect().position - get_global_rect().position
							var copy_grab := (at_position - copy_offset).clamp(Vector2.ZERO, copy_ghost.size)
							copy_ghost.modulate = Color(1, 1, 1, 0.55)
							set_drag_preview(room.call("_make_drag_preview_wrapper", copy_ghost, copy_grab))
						else:
							set_drag_preview(_empty_drag_preview())
						if is_instance_valid(visual_card):
							visual_card.modulate = Color(1, 1, 1, 0.5)
						# v70: source_key — плитка, с которой начался перенос (для отмены броска «на себя»).
						return {"type": "room_copy", "progress_key": str(card_data.get_progress_key()), "copy_uid": int(drag_copy_uid), "source_key": tile_key}
					var ghost: Card = room.call("_make_bench_ghost_card", card_data)
					if ghost != null:
						# v35: карта берётся РОВНО за ту точку, за которую её схватили,
						# выглядит как обычная карта и полупрозрачная.
						# v37: запасной размер призрака — как у карты коллекции.
						# v64: призрак в обёртке DragVisual (покачивание) с z_index 4096 —
						# ПОВЕРХ наведённых плиток (у них z=3), раньше уходил ПОД карты.
						var drag_size := Vector2(200, 280)
						var card_offset := Vector2.ZERO
						if is_instance_valid(visual_card) and visual_card.size.x > 1.0:
							drag_size = visual_card.size
							card_offset = visual_card.get_global_rect().position - get_global_rect().position
						ghost.set_display_size(drag_size)
						ghost.modulate = Color(1, 1, 1, 0.55)
						var grab_point := (at_position - card_offset).clamp(Vector2.ZERO, drag_size)
						set_drag_preview(room.call("_make_drag_preview_wrapper", ghost, grab_point))
					else:
						set_drag_preview(_empty_drag_preview())
					if is_instance_valid(visual_card):
						visual_card.modulate = Color(1, 1, 1, 0.5)
					return {"type": "room_card", "progress_key": tile_key, "source_key": tile_key}

				func _empty_drag_preview() -> Control:
					# v64: пустой призрак (карта не собралась) — раньше заглушка создавалась
					# заранее всегда; поведение то же, без лишнего узла в удачных ветках.
					var preview := Control.new()
					preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
					return preview

				func _get_fragment_drag_data(card_data: CardData, at_position: Vector2) -> Variant:
					# v36: тащат ИМЕННО ФРАГМЕНТЫ — стопку полосок-кусочков обложки.
					# v64: перенос КАК У ПАКОВ И КАРТ: стопка держится ЗА ТОЧКУ ЗАХВАТА,
					# покачивается (DragVisual) и рисуется ПОВЕРХ плиток.
					# v74: БЕЗ Shift тащится ОДИН осколок; Shift+ЛКМ — ВСЕ доступные
					# (за вычетом уже лежащих на столе). Число летит в payload «count».
					# Shift+ЛКМ-опыт на вкладке «КАРТЫ» НЕ ЗАТРОНУТ (см. _on_tile_input).
					var fragments := Global.get_card_fragment_count(card_data)
					if fragments <= 0:
						return null
					var take := 1
					if Input.is_key_pressed(KEY_SHIFT):
						take = maxi(1, fragments - int(room.call("_bench_staged_count_for", card_data)))
					# v77: берётся СЛЕДУЮЩИЙ кусок по порядку стола, а не всегда нижний:
					# смещение = сколько кусков уже лежит на столе (стопки + универс.)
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
						# v45: ЗЕЛЁНЫЙ ПРЕДПРОСМОТР во время переноса значка над плиткой.
						if payload_kind == "bench_mod" or payload_kind == "bench_frag":
									room.call("_preview_modifier_on_tile", tile_key, str((data as Dictionary).get("kind", "")))
						# v38: со стола в коллекцию можно вернуть карту, фрагменты сборки
						# и лежащий пак.
						if payload_kind == "room_copy":
									# v52: копию можно бросить ТОЛЬКО на плитку ЕЁ карты (главный слот).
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
												# v42: универсальный фрагмент переносом на карту в
												# коллекции (или на её фрагменты) — сразу +1 фрагмент.
												room.call("_apply_universal_fragment_to_collection", str(payload.get("kind", "")), tile_key)
									"bench_take_card":
												room.call("_bench_return_card_to_collection", str(payload.get("slot", "")))
									"bench_take_frags":
												room.call("_bench_return_fragments_to_collection")
									"bench_take_pack":
												room.call("_bench_return_pack_to_collection")
									"room_copy":
												# v70: отпускание копии НА ЕЁ ЖЕ ПЛИТКУ — просто отмена переноса:
												# раньше такой бросок делал копию главной, и карта «менялась
												# при поднятии и отпускании», если у неё были копии.
												if str(payload.get("source_key", "")) == str(tile_key):
															return
												# v52: копия брошена на слот главной карты — СТАНОВИТСЯ ГЛАВНОЙ,
												# прежняя главная просто остаётся в списке копий.
												room.call("_make_copy_main", str(payload.get("progress_key", "")), int(payload.get("copy_uid", 0)))

				func _notification(what: int) -> void:
						# Драг закончился (бросок или отмена) — вернуть непрозрачность.
						if what == NOTIFICATION_DRAG_END and is_instance_valid(visual_card):
									visual_card.modulate = Color(1, 1, 1, 1.0)



class BenchDropZone extends PanelContainer:
				# ПАНЕЛЬ ДЕЙСТВИЙ: принимает карты коллекции, фрагменты (стопку),
				# значки модификаторов, универсальные фрагменты и ПАКИ из вкладки «ПАКИ».
				var room: Node = null

				func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
						if room == null or not (data is Dictionary):
									return false
						var payload := data as Dictionary
						# v36: пак из списка «ПАКИ» (PackItem) — на панель действий.
						if payload.has("pack_rarity"):
									return not bool(room.call("_bench_overlay_busy"))
						var payload_kind := str(payload.get("type", ""))
						# v45: ЗЕЛЁНЫЙ ПРЕДПРОСМОТР значка над КОНКРЕТНОЙ картой стола.
						if payload_kind == "bench_mod" or payload_kind == "bench_frag":
									room.call("_preview_modifier_on_bench", _at_position, str(payload.get("kind", "")))
						if payload_kind == "room_card" or payload_kind == "room_frags" or payload_kind == "room_copy":
									# v53: копия из списка копий тащится на стол КАК ОБЫЧНАЯ КАРТА.
									return not bool(room.call("_bench_overlay_busy"))
						if payload_kind == "bench_mod":
									return bool(room.call("_bench_has_card"))
						if payload_kind == "bench_frag":
									# v42: универсальный фрагмент — на сборку ИЛИ на карту на столе.
									return bool(room.call("_bench_in_assembly")) or bool(room.call("_bench_has_card"))
						return false

				func _drop_data(_at_position: Vector2, data: Variant) -> void:
						if room == null or not (data is Dictionary):
									return
						var payload := data as Dictionary
						# v36: пак — ложится на панель и ждёт кнопку «ОТКРЫТЬ».
						if payload.has("pack_rarity"):
									room.call("_bench_stage_pack", int(payload["pack_rarity"]), maxi(1, int(payload.get("pack_amount", 1))))
									return
						match str(payload.get("type", "")):
									"room_card":
												room.call("_bench_drop_card", str(payload.get("progress_key", "")))
									"room_copy":
												# v53: КОНКРЕТНАЯ копия из списка копий кладётся на стол.
												room.call("_bench_drop_copy_uid", str(payload.get("progress_key", "")), int(payload.get("copy_uid", 0)))
									"room_frags":
										# v74: кладётся ровно СТОЛЬКО осколков, сколько тащили
										# (1 без Shift, все доступные — Shift).
										room.call("_bench_drop_fragments", str(payload.get("progress_key", "")), maxi(0, int(payload.get("count", 0))))
									"bench_mod":
												# v42: значок применяется ПЕРЕНОСОМ на карту на столе,
												# без подтверждения кнопкой «МОДИФИЦИРОВАТЬ».
												room.call("_bench_apply_modifier_direct", str(payload.get("kind", "")), _at_position)
									"bench_frag":
												# v42: универсальный фрагмент — на сборку или на карту.
												if bool(room.call("_bench_in_assembly")):
																room.call("_bench_add_universal", str(payload.get("kind", "")))
												else:
																room.call("_bench_add_universal_to_card", str(payload.get("kind", "")), _at_position)


class BenchDragSource extends Control:
				# v38: невидимая ручка НАД местом панели действий. Позволяет перетащить
				# КАРТУ (одиночную или из пары), ФРАГМЕНТЫ сборки или лежащий ПАК
				# обратно в коллекцию (бросок на любую плитку коллекции).
				var room: Node = null
				var source_kind := ""
				# v44: зона панели — для пересылки бросков (ручка НАД картой больше
				# не глотает модификаторы/фрагменты, брошенные на карту на столе).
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
					# v45: в режиме «БУСТ ОПЫТА» ручка НЕ тащит карту — нажатие
					# выбирает оставляемую карту (чтобы клик не превращался в драг).
					if bool(room.get("_sacrifice_mode")):
						return null
					# v64: призраки со стола — ТА ЖЕ обёртка переноса, что у карт и паков
					# (_make_drag_preview_wrapper): покачивание (DragVisual) и z_index 4096
					# — рисуются ПОВЕРХ плиток коллекции, а не под ними.
					var preview: Control = null
					match source_kind:
						"single":
							var single_data: CardData = room.get("_bench_single")
							if single_data == null:
								return null
							var single_level: int = room.get("_bench_single_level")
							var ghost_card: Card = room.call("_make_bench_ghost_card", single_data, room.BENCH_CARD_SIZE, single_level)
							if ghost_card == null:
								return null
							ghost_card.modulate = Color(1, 1, 1, 0.6)
							preview = room.call("_make_drag_preview_wrapper", ghost_card, ghost_card.size * 0.5)
						"pair_0", "pair_1":
							var pair_index := 0 if source_kind == "pair_0" else 1
							var pair_cards: Array[CardData] = room.get("_bench_pair")
							if pair_cards.size() < 2:
								return null
							var pair_levels: Array[int] = room.get("_bench_pair_levels")
							var pair_level := pair_levels[pair_index] if pair_index < pair_levels.size() else 1
							var pair_ghost: Card = room.call("_make_bench_ghost_card", pair_cards[pair_index], room.BENCH_CARD_SIZE, pair_level)
							if pair_ghost == null:
								return null
							pair_ghost.modulate = Color(1, 1, 1, 0.6)
							preview = room.call("_make_drag_preview_wrapper", pair_ghost, pair_ghost.size * 0.5)
						"assembly":
							var assembly_data: CardData = room.get("_bench_assembly")
							if assembly_data == null:
								return null
							var assembly_count: int = mini(5, int(room.call("_bench_total_staged")) + int(room.call("_bench_universals_total")))
							var pieces_ghost: Control = room.call("_make_fragment_drag_ghost", assembly_data, assembly_count)
							if pieces_ghost == null:
								return null
							# v64: переносимые КУСКИ СБОРКИ — как у карт и паков: покачивание и Z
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
								# v71: призрак пака со стола пропорционально крупнее (x1.5 к v70).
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
				# Значок ЖЁЛТОЙ зоны: модификатор (защита/урон) или универсальный
				# фрагмент. Перетаскивается на серую панель, двойной клик — то же.
				var room: Node = null
				var token_kind := ""
				var token_caption := ""
				var token_accent := Color(0.88, 0.72, 0.38)
				var count_label: Label = null
				var is_fragment := false

				func _ready() -> void:
						focus_mode = Control.FOCUS_NONE
						text = ""
						# v60: значок инвентаря БЕЗ РАМКИ КНОПКИ. BenchModToken — Button, и
						# стандартный стиль кнопки рисовал подложку с рамкой вокруг каждого
						# модификатора/фрагмента. Полностью прозрачные стили — остаются
						# только аура, картинка и подписи.
						for style_name in ["normal", "hover", "pressed", "disabled", "focus"]:
												add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
						var box := VBoxContainer.new()
						# v35: картинка модификатора — из папки модификатора
						# assets/Pics/Modifiers/<код>/icon.png; нет картинки — текстовый значок.
						# v37: универсальные фрагменты рисуются ФОРМОЙ ФРАГМЕНТА карты
						# (диагональная полоса) цвета уровня — без картинок.
						# v45: значки КРУПНЕЕ В 2–3 РАЗА (кружок 128px вместо 56), а
						# кружок на 1/5 МЕНЬШЕ КАРТИНКИ: картинка 160px выступает за
						# края кружка (кружок = 4/5 картинки, как просили).
						var fragment_icon: Control = null
						var icon_texture: Texture2D = null
						# v47: у универсальных фрагментов ТОЖЕ СВОЯ КАРТИНКА из папки
						# assets/Pics/Modifiers/<код>/icon.png; файла нет — прежняя полоса.
						icon_texture = _load_modifier_icon(token_kind)
						if Global.UNIVERSAL_FRAGMENT_KINDS.has(token_kind) and icon_texture == null:
									fragment_icon = UiStyle.make_fragment_shape_icon(token_accent, Vector2(140.0, 64.0))
						# v151: значок КОМПАКТНЕЕ (132px вместо 168px): в инвентаре модификаторов
						# по-прежнему 3 значка в ряд при уже панели (436px).
						custom_minimum_size = Vector2(132, 132)
						if fragment_icon != null:
									fragment_icon.custom_minimum_size = Vector2(0, 64)
									fragment_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
									fragment_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
									box.add_child(fragment_icon)
						elif icon_texture != null:
									# v36: переменная переименована (icon -> icon_rect) — локальная
									# переменная больше не затеняет свойство Button.icon.
									# v44: значок — ЗОЛОТЫЙ КРУЖОК, в который вписана картинка
									# модификатора (иконка из папки модификатора).
									# v45: кружок 128px; картинка 160px ВЫСТУПАЕТ за кружок на 16px
									# с каждой стороны (кружок — 4/5 картинки).
									# v52: вместо однородного КРУЖКА — АУРА (ядро + мягкий ореол),
									# как под предметами магазина: свечение живое и неоднородное.
									var icon_rect := TextureRect.new()
									icon_rect.texture = icon_texture
									# v149: мипмапы значка — фильтр на узле-картинке (кружок ~104px).
									icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
									# v53: картинка задаётся МИНИМАЛЬНЫМ РАЗМЕРОМ (аура 128 − поля 12) и
									# центрируется самой обёрткой: прежний FULL_RECT растягивал ауру в
									# овал и уводил картинку с центра.
									# v151: кружок картинки значка пропорционально меньше (80px).
									icon_rect.custom_minimum_size = Vector2(80, 80)
									icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
									icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
									icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
									# v151: аура значка 100px (было 128px).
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
									# v44: «Смотри и учись» (xp) теперь ТОЖЕ кладётся на карту
									# на столе — даёт копии мгновенный опыт.
									return null
						var preview := Control.new()
						preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
						# v64: z_index 4096 — значок при переносе рисуется ПОВЕРХ плиток
						# коллекции (у наведённой плитки z_index=3).
						preview.z_index = 4096
						# v44: при переносе летит ТОЛЬКО КАРТИНКА модификатора — без
						# подписей и цветных панелей.
						# v45: и БЕЗ ЗОЛОТОГО КРУЖКА — переносится РОВНО КАРТИНКА
						# модификатора (крупная, 160px, по центру курсора).
						var ghost_icon := TextureRect.new()
						var ghost_texture: Texture2D = _load_modifier_icon(token_kind)
						# v47: у фрагментов с картинкой призрак — ТА ЖЕ КАРТИНКА; значки без
						# картинки — прежний призрак-полоса.
						if ghost_texture == null:
									var ghost_shape := UiStyle.make_fragment_shape_icon(token_accent, Vector2(120.0, 56.0))
									ghost_shape.position = Vector2(-60, -28)
									ghost_shape.mouse_filter = Control.MOUSE_FILTER_IGNORE
									preview.add_child(ghost_shape)
						else:
									# v53: «ОГРОМНЫЙ ПРИЗРАК» ИСПРАВЛЕН — expand/stretch задаются ДО
									# текстуры и размера: при EXPAND_KEEP_SIZE размер клампился до
									# нативных 256px картинки и уже не уменьшался (летело в 2+ раза
									# больше значка в инвентаре).
									ghost_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
									ghost_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
									ghost_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
									ghost_icon.texture = ghost_texture
									# v149: мипмапы призрака — фильтр на узле-картинке (128px у курсора).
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
						# v81: универсальные фрагменты, лежащие на столе, из запаса УХОДЯТ —
						# счётчик значка визуально меняется при выкладывании на стол и возврате.
						var staged_count := 0
						if is_fragment and room != null:
									staged_count = int(room.call("_bench_staged_universal_count", token_kind))
						var amount := maxi(0, Global.get_card_modifier_item_count(token_kind) - staged_count)
						if is_instance_valid(count_label):
									count_label.text = LocX.t("in_stock_d") % amount
						modulate = Color(1, 1, 1, 1.0 if amount > 0 else 0.45)
						# v37: значков, которых нет в запасе, на панели модификаторов НЕ видно.
						# v81: пока осколки лежат на столе, значок ОСТАЁТСЯ — видно «В ЗАПАСЕ: 0».
						visible = amount > 0 or staged_count > 0

				func _load_modifier_icon(kind: String) -> Texture2D:
						# v35: картинка модификатора лежит в assets/Pics/Modifiers/<код>/.
						# v37: у новых видов защиты — своя папка, а пока её нет — картинка
						# старой «защиты».
						# v149: МИПМАПЫ значков модификаторов (отзыв №3): значок показывается
						# В 2-4 РАЗА мельче исходной картинки (кружок ~104px и призрак 128px
						# против исходника), уменьшение без мипмапов «звенит». Порог 512/768
						# из v146 здесь не подходит (бывает исходник и меньше) — мипмапы
						# генерируются ВСЕГДА, фильтр ставится на узлах-картинках (значок и
						# призрак переноса).
						var icon_path := "res://assets/Pics/Modifiers/%s/icon.png" % kind
						if not ResourceLoader.exists(icon_path, "Texture2D"):
									if kind == "defense_back" or kind == "defense_front":
												var fallback_path := "res://assets/Pics/Modifiers/defense/icon.png"
												if ResourceLoader.exists(fallback_path, "Texture2D"):
																return CardDatabase.texture_with_mipmaps_always(load(fallback_path) as Texture2D)
									return null
						return CardDatabase.texture_with_mipmaps_always(load(icon_path) as Texture2D)


# Подсказки покупок в жёлтой зоне (ключи локализации).
const _BENCH_BUY_TITLES: Dictionary = {
				# v37: названия новых видов модификаторов (старые — для совместимости).
				"defense_front": "front_defense_boost", "defense_back": "back_defense_boost",
				"attack": "usilenie_ataki",
				"xp": "smotri_i_uchis",
				"frag_common": "universal_card_fragments_common",
				"frag_silver": "universal_card_fragments_silver",
				"frag_gold": "universal_card_fragments_gold",
}

func _card_data_by_key(key: String) -> CardData:
				# v37: ключ может быть УРОВНЕВЫМ (ключ плитки) или базовым.
				if key.is_empty():
						return null
				if _tile_data_by_key.has(key):
						return _tile_data_by_key[key]
				# v50: ключ КОПИИ (base#C<uid>) из списка копий — ищем карту по базовому ключу.
				var base_key := str(key).split("#C")[0]
				if _data_by_key.has(base_key):
						return _data_by_key[base_key]
				return _data_by_key.get(key)

func _card_level_by_key(key: String) -> int:
				# v42: уровень КОНКРЕТНОЙ копии из ключа плитки; базовая плитка (фрагменты)
				# и неизвестные ключи — уровень 1.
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


func _make_bench_ghost_card(card_data: CardData, display_size: Vector2 = BENCH_CARD_SIZE, level: int = 0) -> Card:
				# v35: призрак выглядит как НАСТОЯЩАЯ карта (звёзды, панели, оформление
				# — всё на месте); полупрозрачность задаёт вызывающий код.
				# v37: level > 0 — призрак УРОВНЕВОЙ сущности (обложка и звёзды уровня).
				var ghost := Card.new()
				ghost.hide_price_and_energy = true
				ghost.price_panel_background_enabled = false
				ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ghost.setup(card_data, false, false, false, clampi(level, 1, 3) if level > 0 else 0)
				# v41: если у призрака не загрузилась обложка (например, карту только что
				# собрали из фрагментов) — подставляем обложку напрямую, чтобы в полёте
				# не мигал серый фон-заглушка.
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

func _force_mouse_ignore_recursive(node: Node) -> void:
				# v37: все дочерние контролы декоративной карты не ловят мышь. Раньше
				# драг мог начаться на ВНУТРЕННЕМ элементе карты — тащилась «целая
				# карта» с глюками вместо фрагментов/обычной карты.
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
	# v38: ТОЛЬКО имеющиеся куски карты — полосы-фрагменты с ОБЛОЖКОЙ, без
	# тёмной части карты; порядок СНИЗУ ВВЕРХ (band 0 — нижняя полоса),
	# куски визуально разделены промежутками и чередующимся сдвигом.
	# v77: band_offset — с какого куска карты начинается стопка: на столе
	# уже лежат куски, поэтому берётся СЛЕДУЮЩИЙ кусок по порядку, не нижний.
	var cards: Array = []
	for _i in range(clampi(count, 0, 5)):
		cards.append(card_data)
	return _make_fragment_pieces_stack_multi(cards, band_offset)


func _make_fragment_pieces_stack_multi(cards: Array, band_offset := 0) -> Control:
	# v77: ПОСЛЕДОВАТЕЛЬНАЯ стопка: кусок с порядковым номером i занимает
	# СВОЁ место сборки (полоса i + band_offset карты), но показывает
	# обложку СВОЕЙ карты из cards[i] — смешанные осколки разных карт
	# выкладываются «как по порядку, только с разными рисунками».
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
	# Цвета ОФОРМЛЕНИЯ — из выбранной схемы (общие для всей стопки).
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
		# Слот куска ограничен 0..4 — у карты ровно 5 полос.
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
		# Подложка ОФОРМЛЕНИЯ (цвет рамки) — видна, если обложки нет.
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
		# Контур полосы в цвете рамки карты — «оформление» куска.
		var outline := FragmentsFXScript.ShardOutline.new()
		outline.position = piece_offset
		outline.outline_points = FragmentsFXScript.ShadeGeometry.band_polygon_points(piece_size, band_slot, 26.0)
		outline.outline_color = Color(frame_border.r, frame_border.g, frame_border.b, 0.9)
		outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(outline)
	return holder

func _make_fragment_drag_ghost(card_data: CardData, count: int, band_offset := 0) -> Control:
				# v36/v38: при переносе фрагменты показывают КУСКИ КАРТЫ (полосы
				# обложки), а не цветные прямоугольники.
				# v50: размер призрака = размер плитки в инвентаре (карта 200x280),
				# а не уменьшенная стопка 0.62.
				var pieces := _make_fragment_pieces_stack(card_data, mini(maxi(1, count), 5), band_offset)
				var ghost_wrap := Control.new()
				ghost_wrap.mouse_filter = Control.MOUSE_FILTER_IGNORE
				ghost_wrap.add_child(pieces)
				ghost_wrap.size = pieces.size
				return ghost_wrap

func _on_bench_zone_input(event: InputEvent) -> void:
				# Двойной клик по полю: убрать пак или вернуть карты в коллекцию.
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and event.double_click:
						if _bench_pack_rarity >= 0:
									_bench_cancel_staged_pack()
						elif _bench_has_card():
									_bench_clear()

# --- Состояние панели действий --------------------------------------------------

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
				# v36: идёт полноэкранная анимация открытия пака — панель не принимает
				# перетаскивание.
				return _pack_overlay_active

func _bench_stage_pack(rarity: int, amount: int) -> void:
				# v36: пак из вкладки «ПАКИ» ложится на панель действий и ждёт кнопку
				# «ОТКРЫТЬ» (правила прежней зоны открытия паков).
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
				# Убрать лежащий пак (он ещё не потрачен).
				_bench_pack_rarity = -1
				_bench_pack_amount = 1
				_refresh_bench()

func _bench_open_staged_pack() -> void:
				# v36: кнопка «ОТКРЫТЬ» — пак ЛЕТИТ К ЦЕНТРУ ЭКРАНА и там начинает
				# свою анимацию.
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
				# v38: распылить ОДИН фрагмент карты, из которой идёт сборка.
				if _bench_assembly == null:
						return
				if not Global.dismantle_fragment(_bench_assembly):
						_bench_flash_status(LocX.t("this_card_has_no_fragments"))
						return
				AudioManager.play_sfx("fragment")
				_refresh_bench()
				_refresh_resources()

func _bench_sell_fragment_pressed() -> void:
				# v38: продать ОДИН фрагмент карты, из которой идёт сборка.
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
				# v38: карту можно перетащить СО СТОЛА обратно в коллекцию.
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
				# v38: фрагменты сборки возвращаются в коллекцию (они не тратились).
				if _bench_assembly == null:
						return
				_bench_clear()
				_bench_flash_status(LocX.t("assembly_cancelled_the_fragments_remain_in_the_collection"))

func _bench_return_pack_to_collection() -> void:
				# v38: лежащий пак возвращается в коллекцию (он ещё не потрачен).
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
				# v74: стопки осколков и универсальные НЕ списывались — просто очищаем.
				_bench_assembly_staged = 0
				_bench_assembly_extra.clear()
				_bench_assembly_universal_kinds.clear()
				_bench_mod_kind = ""
				_refresh_bench()

				# v74: стол изменился — синхронизируем коллекцию: с плитки карты, вернувшейся
				# со стола, снимается затемнение ( fly-пути зовут _on_inventory_changed сами).
				_sync_inventory()

func _bench_uid_from_tile_key(card_data: CardData, level: int, key: String, exclude: Array[int]) -> int:
	# v77: на стол кладётся ИМЕННО ТА копия, чью плитку тащат (uid в ключе
	# плитки) — тогда гаснет именно ЕЁ плитка, а не «первая свободная».
	# Копия не подходит (уровень/занята) — старый выбор _bench_pick_copy_uid.
	var tile_uid := _tile_copy_uid_for(str(key))
	if tile_uid > 0 and not exclude.has(tile_uid) and not _bench_uid_busy(card_data, tile_uid):
		var tile_record := Global.get_card_copy_record(card_data, tile_uid)
		if not tile_record.is_empty() and clampi(int(tile_record.get("level", 1)), 1, 3) == clampi(int(level), 1, 3):
			return tile_uid
	return _bench_pick_copy_uid(card_data, level, exclude)

func _bench_pick_copy_uid(card_data: CardData, level: int, exclude: Array[int]) -> int:
				# v44: свободная копия нужного уровня (не лежащая уже на столе).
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
				# v53: лежит ли копия ИМЕННО ЭТОЙ карты на столе. Номера копий (uid)
				# уникальны только ВНУТРИ своей карты, поэтому сравнивать «голый»
				# uid нельзя — раньше это прятало плитки чужих карт (каталог
				# «уменьшался до нескольких карт»).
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
				# v53: на стол кладётся КОНКРЕТНАЯ КОПИЯ (перетаскивание из списка
				# копий или двойной клик по ней). Размещение — как у _bench_drop_card:
				# одиночная карта, вторая такая же -> пара, другая карта -> замена.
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
				# v44: какая карта стола находится в точке ("" — ни одна).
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
				# v45: визуальная карта стола по слоту (для зелёного предпросмотра).
				match slot:
						"single":
									return _bench_lilac_card
						"pair_0", "pair_1":
									var slot_index := 0 if slot == "pair_0" else 1
									return _bench_blue_cards[slot_index] if slot_index < _bench_blue_cards.size() else null
						_:
									return null

# --- v45: ЗЕЛЁНЫЙ ПРЕДПРОСМОТР МОДИФИКАТОРА ВО ВРЕМЯ ПЕРЕНОСА -------------------
# Пока значок тащат НАД картой (в коллекции или на столе), параметр, к которому
# относится бонус, подсвечивается ЗЕЛЁНЫМ и показывает значение, которое будет
# ПОСЛЕ наложения модификатора. «Смотри и учись» подсвечивает ЗЕЛЁНЫМ ШКАЛУ
# ОПЫТА с ожидаемым значением. Снятие — при уходе с карты и в конце переноса.
func _clear_drag_forecast() -> void:
				# v45: снимает зелёный предпросмотр: восстанавливает и подписи параметров
				# (clear_battle_forecast), и шкалу опыта (_refresh_progress_ui).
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
				# Зелёные значения: базовое значение карты + УЖЕ наложенные модификаторы
				# следующего боя + один новый значок.
				var values := {}
				if card_data == null:
						return values
				# v56: прогноз учитывает моды КОНКРЕТНОЙ копии плитки/слота.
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

func _preview_xp_on_card_visual(visual_card: Card, card_data: CardData, copy_uid: int) -> bool:
				# Зелёная шкала опыта: сколько опыта будет у копии после «Смотри и учись».
				# Возвращает true, если предпросмотр реально показан.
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
						visual_card.xp_bar_fill.size = Vector2(76.0 * clampf(float(expected) / float(threshold), 0.0, 1.0), 4.0)
						if is_instance_valid(visual_card.xp_bar):
									visual_card.xp_bar.tooltip_text = LocX.t("posle_smotri_i_uchis_d_d_opyta_d") % [expected, threshold, gain]
						return true
				return false

func _apply_bench_tile_visibility() -> void:
	# v74: ПЕРЕПИСАНО С НУЛЯ (см. CHANGES_v74). Копия, лежащая на столе,
	# больше НЕ исчезает из коллекции и никуда не двигается: её карточка
	# в списке ТОЛЬКО ЗАТЕМНЯЕТСЯ (alpha 0.45), а после возврата со стола
	# снова становится яркой. Невидимой плитку делает ТОЛЬКО поисковый
	# фильтр — скрытий, связанных со столом, больше нет совсем.
	for tiles in [_tile_panels, _frag_tile_panels]:
		if not (tiles is Dictionary):
			continue
		for key in (tiles as Dictionary).keys():
			var tile: Variant = (tiles as Dictionary)[key]
			if not (tile is Control and is_instance_valid(tile)):
				continue
			var tile_data: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
			var matches: bool = _search_query.is_empty() or _tile_matches_search(tile as Control, tile_data)
			var tile_copy_uid := _tile_copy_uid_for(str(key))
			# v77: затемняется ТОЛЬКО плитка ТОЙ копии, которая стоит на столе
			# (сравнение по uid копии): раньше _bench_card_on_desk гасил ВСЕ
			# плитки карты сразу — остальные копии должны оставаться яркими.
			var dimmed: bool = tile_data != null and tile_copy_uid > 0 and _bench_uid_busy(tile_data, tile_copy_uid)
			(tile as Control).visible = matches
			(tile as Control).modulate = Color(1.0, 1.0, 1.0, 0.45) if dimmed else Color.WHITE

func _on_bench_source_hover(kind: String, hovered: bool) -> void:
				if not _sacrifice_mode:
						return
				if kind != "pair_0" and kind != "pair_1":
						return
				_sacrifice_preview(0 if kind == "pair_0" else 1, hovered)

# v45: аргументы переставлены (event первым) — сигнал gui_input отдаёт
# InputEvent ПЕРВЫМ, а привязанный .bind(kind) добавляется ПОСЛЕ него.
# Старый порядок (kind, event) ронял обработчик ошибкой «Cannot convert
# argument 1 from Object to String» — из-за неё клик по карте в режиме
# «БУСТ ОПЫТА» не выбирал карту и засорял лог ошибками.
func _on_bench_source_input(event: InputEvent, kind: String) -> void:
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
						if _sacrifice_mode and (kind == "pair_0" or kind == "pair_1"):
									_sacrifice_confirm(0 if kind == "pair_0" else 1)

func _bench_sacrifice_pressed() -> void:
				# v44: БУСТ ОПЫТА — одна карта пары уничтожается и отдаёт опыт другой.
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
						# v45: оставляемая карта ПОДСВЕЧИВАЕТСЯ заметнее — яркая рамка-аура.
						kept_card.modulate = Color(1.12, 1.12, 1.02)
						if bool(preview.get("ok", false)) and is_instance_valid(kept_card.xp_bar_fill):
									# v44: ярко-зелёный индикатор опыта с ОЖИДАЕМЫМ значением.
									# v45: полоса толще (4px) и с подсветкой — её стало ВИДНО.
									kept_card.xp_bar_fill.color = Color(0.30, 0.95, 0.35)
									kept_card.xp_bar_fill.size = Vector2(76.0 * clampf(float(preview.get("progress", 0.0)), 0.0, 1.0), 4.0)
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
									if slot_card.has_meta("copy_uid"):
												slot_card._refresh_progress_ui()
									elif is_instance_valid(slot_card.xp_bar_fill):
												slot_card.xp_bar_fill.color = slot_card.get_visual_theme_color("xp_fill", Color(0.88, 0.72, 0.38))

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
				# Мигающая подсказка: появляется на 2.4 с и мягко гаснет.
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
				# v35: значок модификатора, брошенный ПРЯМО на карту в коллекции,
				# накладывается на эту карту (списывается из запаса, как и на панели).
				# v44: на карту кладутся усиления защиты, АТАКИ и «Смотри и учись»
				# (мгновенный опыт именно той копии, на плитку которой бросили).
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
				# v37: модификатор кладётся на УРОВНЕВУЮ сущность плитки (боевые
				# модификаторы хранятся на базовом ключе карты).
				if Global.get_card_copy_count_at(card_data, _card_level_by_key(key)) <= 0:
						_bench_flash_status(LocX.t("modifiers_go_onto_a_card_not_onto_a_fragment_assembly"))
						return
				if Global.get_card_modifier_item_count(kind) <= 0:
						_bench_flash_status(LocX.t("takih_znachkov_net_v_zapase_kupite_v_magazine"))
						return
				# v47: защиту усиливаем ТОЛЬКО при её наличии у карты (атаку — при атаке).
				if str(kind) == "defense_back" and int(card_data.def_back) <= 0:
						_bench_flash_status(LocX.t("u_karty_net_zadney_zaschity_etot_modifikator_ey_ne_podhodit"))
						return
				if str(kind) == "defense_front" and int(card_data.def_front) <= 0:
						_bench_flash_status(LocX.t("u_karty_net_peredney_zaschity_etot_modifikator_ey_ne_podhodit"))
						return
				if str(kind) == "attack" and int(card_data.attack) <= 0:
						_bench_flash_status(LocX.t("u_karty_net_ataki_etot_modifikator_ey_ne_podhodit"))
						return
				# v56: мод кладётся на КОНКРЕТНУЮ копию плитки (а не на карту целиком).
				if Global.add_card_battle_modifier(card_data, kind, _tile_copy_uid_for(key)):
						# v41: звук применения — ИЗ ПАПКИ модификатора, если он там есть
						# (assets/Pics/Modifiers/<код>/apply.ogg|wav|mp3), иначе стандартный.
						Global.play_card_modifier_apply_sound(kind, "defense")
						_bench_flash_status(LocX.t("modifier_applied_to_the_card_in_the_collection"))
						# v47: панель значков обновляется СРАЗУ — потраченный последний
						# модификатор исчезает, не дожидаясь перезахода в кабинет.
						_refresh_bench()
						var tile_visual: Variant = _tile_cards.get(key)
						if tile_visual is Card and is_instance_valid(tile_visual):
									# v54: параметры на плитке меняются сразу; v56 — моды ЕЁ копии.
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
				# v35: фильтр плиток по имени карты (подстрока, без учёта регистра).
				# v36: фильтрует ОБЕ группы — «КАРТЫ» и «ФРАГМЕНТЫ».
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
				# v147: сравнение с ПРЕДРАСЧИТАННЫМ нижним регистром имени (meta
				# «title_lower», ставится при создании плитки) — без LocX.t + to_lower
				# на каждую плитку при каждой букве запроса и каждом _refresh_bench.
				if card_data == null:
						return false
				var lowered := str(tile.get_meta("title_lower", "")) if tile != null else ""
				if not lowered.is_empty():
						return lowered.contains(_search_query)
				return LocX.t(card_data.title).to_lower().contains(_search_query)

func _filter_tile_group(tiles: Dictionary) -> int:
				# Показывает только плитки, имя которых содержит запрос; возвращает число
				# совпадений.
				var matched := 0
				for key in tiles.keys():
						var tile: Variant = tiles.get(key)
						if not (tile is Control and is_instance_valid(tile)):
									continue
						# v37: ключ плитки — уровневой сущности.
						var card_data: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
						var matches: bool = _search_query.is_empty() or _tile_matches_search(tile as Control, card_data)
						(tile as Control).visible = matches
						if matches:
									matched += 1
				return matched

func _tile_global_rect(tile_key: String) -> Rect2:
				# v36/v37: источник полёта ищем в ОБЕИХ группах по ключу плитки.
				for tiles in [_tile_panels, _frag_tile_panels]:
						var tile: Variant = tiles.get(str(tile_key))
						if tile is Control and is_instance_valid(tile):
									return (tile as Control).get_global_rect()
				return Rect2(get_global_rect().size * 0.5, Vector2.ZERO)

func _bench_send_from_tile(tile_key: String, force_assembly := false, take_all := false) -> void:
	# Двойной клик по плитке (или кнопка меню): карта перелетает на панель.
	# v36: с вкладки «ФРАГМЕНТЫ» (force_assembly) — сразу в режим сборки.
	# v37: плитка — уровневая сущность (ключ плитки несёт уровень).
	# v74: двойной клик кладёт ОДИН осколок; Shift+двойной клик — ВСЕ
	# доступные осколки этой карты (кроме уже лежащих на столе).
	var card_data: CardData = _card_data_by_key(tile_key)
	if card_data == null:
		return
	var level := _card_level_by_key(tile_key)
	if Global.get_card_copy_count_at(card_data, level) <= 0:
		if Global.get_card_fragment_count(card_data) > 0:
			# Копии нет, но есть осколки — на стол уходит стопка осколков
			# (v74: один или все с Shift; летят КУСКИ, не карта).
			_bench_drop_fragments(tile_key, 0 if take_all else 1)
			return
		_bench_flash_status(LocX.t("the_card_is_not_owned_and_there_are_no_fragments_nothing_to_asse"))
		return
	if force_assembly and Global.get_card_fragment_count(card_data) > 0:
		_bench_drop_fragments(tile_key, 0 if take_all else 1)
		return
	_bench_drop_card(tile_key, _tile_global_rect(tile_key))

func _bench_drop_card(key: String, from_rect: Rect2 = Rect2()) -> void:
				# v37: ключ — уровневой плитки; на панель кладётся КОНКРЕТНАЯ сущность.
				var card_data: CardData = _card_data_by_key(key)
				if card_data == null:
						return
				var level := _card_level_by_key(key)
				if _bench_pack_rarity >= 0:
						# v36: на панели лежит пак — карты не кладутся.
						_bench_flash_status(LocX.t("a_pack_is_on_the_panel_open_it_or_remove_it_first"))
						return
				if Global.get_card_copy_count_at(card_data, level) <= 0:
						if Global.get_card_fragment_count(card_data) > 0:
									# v74: копий нет, но осколки есть — на стол кладутся ВСЕ
									# доступные осколки этой карты (staging, см. _bench_drop_fragments).
									_bench_drop_fragments(key, 0)
						else:
									_bench_flash_status(LocX.t("the_card_is_not_owned_and_there_are_no_fragments_nothing_to_asse"))
						return
				if _bench_assembly != null:
						# В режиме сборки кладём только универсальные фрагменты.
						_bench_flash_status(LocX.t("a_fragment_assembly_is_in_progress_the_card_cannot_be_placed_cle"))
						return
				# v44: ВТОРАЯ ТАКАЯ ЖЕ карта (тот же вид; уровень может отличаться)
				# добавляется ВТОРОЙ на стол. ЛЮБАЯ ДРУГАЯ карта ЗАМЕНЯЕТ содержимое
				# стола — и одиночную карту, и ОБЕ карты пары.
				var same_entity: bool = _bench_single != null and _bench_single.get_progress_key() == card_data.get_progress_key()
				if _bench_pair.size() >= 2:
						if _bench_pair[0].get_progress_key() == card_data.get_progress_key():
									_bench_flash_status(LocX.t("na_stole_uzhe_dve_takie_karty_uluchshite_ih_ili_uberite"))
						else:
									# v71: карты, слетевшие со стола, возвращаются в коллекцию сразу.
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
						# ВТОРАЯ такая же карта: обе ПЕРЕЛЕТАЮТ на синие места.
						# v71: плитка карты прячется из коллекции сразу при переносе на стол.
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
				# Одиночная карта кладётся на СИРЕНЕВОЕ место с анимацией переноса.
				# v71: прежняя одиночная карта (другая) возвращается в коллекцию сразу,
				# плитка новой карты прячется из коллекции сразу при переносе на стол.
				if _bench_single != null and _bench_single.get_progress_key() != card_data.get_progress_key():
						_on_inventory_changed(_bench_single.get_progress_key())
				_bench_single = card_data
				_bench_single_level = level
				_bench_single_uid = _bench_uid_from_tile_key(card_data, level, key, [])
				_bench_single_mode = true
				_refresh_bench()
				_on_inventory_changed(card_data.get_progress_key())
				_bench_fly_card(card_data, from_rect, _bench_lilac_card, level)

# v74: СТОПКИ ОСКОЛКОВ НА СТОЛЕ --------------------------------------------
func _bench_assembly_piles() -> Array[Dictionary]:
	# Все стопки осколков на столе: [{"card": CardData, "count": int}].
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
	# Всего осколков на столе (без универсальных).
	var total := _bench_assembly_staged
	for extra_pile in _bench_assembly_extra:
		total += maxi(0, int((extra_pile as Dictionary).get("count", 0)))
	return total


func _bench_universals_total() -> int:
	# Универсальные фрагменты, лежащие на столе (ещё не списанные).
	var total := 0
	for universal_kind in _bench_assembly_universal_kinds.keys():
		total += maxi(0, int(_bench_assembly_universal_kinds[universal_kind]))
	return total

func _bench_staged_universal_count(kind: String) -> int:
	# v81: сколько универсальных фрагментов ЭТОГО вида сейчас лежит на столе.
	return maxi(0, int(_bench_assembly_universal_kinds.get(str(kind), 0)))


func _bench_staged_count_for(card_data: CardData) -> int:
	# Сколько осколков ЭТОЙ карты уже лежит на столе.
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
	# v74: перетащили ОСКОЛКИ — на стол кладётся СТОПКА штук: 1 по умолчанию,
	# Shift — все доступные (count <= 0 = все). Осколки РАЗНЫХ карт можно
	# класть вместе — сборка станет случайной картой (см. _bench_assemble_pressed).
	# Осколки при этом ещё НЕ списываются из инвентаря: списание — только
	# при сборке (или при провале 10%), отмена сборки ничего не теряет.
	var card_data: CardData = _card_data_by_key(key)
	if card_data == null:
		return
	if _bench_pack_rarity >= 0:
		_bench_flash_status(LocX.t("a_pack_is_on_the_panel_open_it_or_remove_it_first"))
		return
	# v77: порядковый номер следующего куска на столе = сколько кусков
	# уже лежит (все стопки + универсальные); новые ложатся СЛЕДУЮЩИМИ.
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
		# v74: СМЕШАННАЯ сборка — стопка другой карты. Универсальные
		# фрагменты в смешанной сборке не участвуют (привязаны к редкости
		# первой карты) — снимаются со стола; они не списывались, ничего
		# не теряется.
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

# v74: _bench_begin_assembly УДАЛЕНА — раскладка осколков теперь в
# _bench_drop_fragments: осколки кладутся СТОПКАМИ (в том числе разных
# карт) и НЕ списываются при переносе.

func _bench_fly_fragments(card_data: CardData, from_rect: Rect2 = Rect2(), count: int = 0, band_offset: int = 0) -> void:
	# v39: полёт КУСКОВ-фрагментов на сиреневое место сборки (вместо прежнего
	# полёта целой карты). По прилёте слой кусков появляется с лёгким «попом».
	# v74: летит ровно СТОЛЬКО кусков, сколько положили (1 без Shift).
	if not is_instance_valid(_fx_layer) or card_data == null:
		return
	var fragments := count if count > 0 else mini(5, Global.get_card_fragment_count(card_data))
	if fragments <= 0:
		return
	var stack: Control = _make_fragment_drag_ghost(card_data, fragments, band_offset)
	if stack == null:
		return
	var target_center := _bench_assembly_pieces_holder.get_global_rect().get_center() if is_instance_valid(_bench_assembly_pieces_holder) else _bench_lilac_card.get_global_rect().get_center()
	# Слой кусков скрыт, пока призрак летит — нет задвоения.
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

# --- Анимации переноса --------------------------------------------------------

func _bench_fly_card(card_data: CardData, from_rect: Rect2, to_slot: Control, level: int = 0) -> void:
				if not is_instance_valid(_fx_layer) or card_data == null or not is_instance_valid(to_slot):
						return
				var to_rect: Rect2 = to_slot.get_global_rect()
				var ghost := _make_bench_ghost_card(card_data, BENCH_CARD_SIZE, level)
				if ghost == null:
						return
				# v37: место на панели НЕ показывает карту, пока призрак летит — карта
				# появляется ровно в момент «приземления» (раньше она стояла там всё
				# время полёта и выглядела задвоенной/некорректно).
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
						# Приземление: показываем карту на месте с лёгким «попом».
						if is_instance_valid(to_slot) and to_slot.has_meta("bench_flight_pending"):
									to_slot.remove_meta("bench_flight_pending")
									to_slot.visible = true
									_bench_pop_slot(to_slot)
				)
				flight.chain().tween_property(ghost, "modulate:a", 0.0, 0.14)
				flight.chain().tween_callback(ghost.queue_free)

func _bench_pop_slot(slot_card: Card) -> void:
				# Лёгкий «поп» появившейся в квадрате карты.
				if not is_instance_valid(slot_card):
						return
				slot_card.pivot_offset = slot_card.size * 0.5
				slot_card.scale = Vector2(0.9, 0.9)
				var pop := slot_card.create_tween()
				pop.tween_property(slot_card, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

# --- Значки жёлтой зоны: модификаторы и универсальные фрагменты ---------------

func _bench_arm_modifier(kind: String) -> void:
				if _bench_assembly != null:
						_bench_flash_status(LocX.t("modifiers_go_onto_a_card_not_onto_a_fragment_assembly"))
						return
				if _bench_pack_rarity >= 0:
						# v36: пока на панели лежит пак, значки на него не кладутся.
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
	# v74: универсальный фрагмент ложится на стол как осколок. Он НЕ
	# списывается при переносе (списание — при ОБЪЕДИНИТЬ), поэтому отмена
	# сборки больше не теряет значки (в v70-v73 они пропадали молча).
	# В СМЕШАННОЙ сборке (стопки разных карт) универсальные не участвуют.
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


# --- Действия БЕЛОЙ полосы ----------------------------------------------------

func _bench_target_card() -> CardData:
				if _bench_single != null:
						return _bench_single
				if _bench_pair.size() > 0:
						return _bench_pair[0]
				return null

# --- v42: ПРИМЕНЕНИЕ ПЕРЕТАСКИВАНИЕМ БЕЗ ПОДТВЕРЖДЕНИЯ -------------------------

func _bench_apply_modifier_direct(kind: String, at_position: Vector2 = Vector2(1e9, 1e9)) -> void:
				# v42/v44: значок, брошенный на КАРТУ НА СТОЛЕ, применяется сразу.
				# v44: цель — КОНКРЕТНАЯ карта под курсором (одиночная или из пары);
				# «Смотри и учись» даёт копии мгновенный опыт; тихих отказов нет.
				var slot := _bench_hit_slot(at_position)
				var target := _bench_card_for_slot(slot)
				var target_uid := _bench_uid_for_slot(slot)
				if target == null:
						target = _bench_target_card()
						target_uid = _bench_uid_for_slot("")
				if target == null:
						# Карты на столе нет (сборка/пусто) — старое поведение: взвести.
						_bench_arm_modifier(kind)
						return
				if Global.get_card_modifier_item_count(str(kind)) <= 0:
						_bench_flash_status(LocX.t("takih_znachkov_net_v_zapase_kupite_v_magazine"))
						return
				if str(kind) == "xp":
						# v44: «Смотри и учись» — мгновенный опыт ЭТОЙ копии.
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
				# v56: мод получает КОНКРЕТНАЯ копия на слоте стола.
				if Global.add_card_battle_modifier(target, str(kind), int(target_uid)):
						Global.play_card_modifier_apply_sound(str(kind), "defense")
						_bench_flash_status(LocX.t("modifikator_nalozhen_na_kartu_na_stole"))
						# v47: значки на панели обновляются сразу.
						_refresh_bench()
						_bench_pop_bench_visuals()
				else:
						# v44: тихих отказов больше нет — объясняем, почему не легло.
						# v47: отдельные объяснения для карт без нужной защиты/атаки.
						if str(kind) == "defense_back" and int(target.def_back) <= 0:
									_bench_flash_status(LocX.t("u_karty_net_zadney_zaschity_etot_modifikator_ey_ne_podhodit"))
						elif str(kind) == "defense_front" and int(target.def_front) <= 0:
									_bench_flash_status(LocX.t("u_karty_net_peredney_zaschity_etot_modifikator_ey_ne_podhodit"))
						elif str(kind) == "attack" and int(target.attack) <= 0:
									_bench_flash_status(LocX.t("u_karty_net_ataki_etot_modifikator_ey_ne_podhodit"))
						else:
									_bench_flash_status(LocX.t("u_karty_uzhe_maksimum_takih_modifikatorov_d") % Global.CARD_MODIFIER_LIMIT)

func _bench_add_universal_to_card(kind: String, at_position: Vector2 = Vector2(1e9, 1e9)) -> void:
				# v42/v44: универсальный фрагмент переносом на КАРТУ НА СТОЛЕ —
				# добавляет карте один фрагмент (цель — карта под курсором).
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
						# v81: запас фрагментов на панели меняется сразу после переноса.
						_refresh_bench()

func _apply_universal_fragment_to_collection(kind: String, key: String) -> void:
				# v42: универсальный фрагмент переносом на карту/фрагменты в коллекции.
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
						# v81: запас фрагментов на панели меняется сразу после переноса.
						_refresh_bench()
						var tile_visual: Variant = _tile_cards.get(key)
						if tile_visual is Card and is_instance_valid(tile_visual):
									_bench_pop_slot(tile_visual as Card)

func _bench_pop_bench_visuals() -> void:
				# Лёгкий «поп» визуалам на панели действий (сиреневый + синие квадраты).
				for slot in [_bench_lilac_card, _bench_blue_cards[0], _bench_blue_cards[1]]:
						if slot != null and is_instance_valid(slot):
									_bench_pop_slot(slot)

func _bench_dismantle_pressed() -> void:
				# Распыление ОДИНОЧНОЙ карты на материю. v37: списывается копия
				# активного уровня сущности.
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
				# Продажа ОДИНОЧНОЙ карты за валюту её редкости. v37: списывается
				# копия активного уровня сущности.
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
				# Разделение ОДИНОЧНОЙ карты на 5 фрагментов (измельчение).
				# v36: карта СНАЧАЛА ЛЕТИТ К ЦЕНТРУ ЭКРАНА, и только там начинается
				# анимация измельчения. v37: измельчается копия АКТИВНОГО уровня сущности.
				var target := _bench_single
				if target == null:
						return
				var target_level := _bench_single_level
				if Global.get_card_copy_count_at(target, target_level) <= 0:
						return
				if not Global.remove_card_copy(target, target_level):
						return
				# v68: результат — из ОЧЕРЕДИ ПРЕДЗАГОТОВЛЕННЫХ (по редкости карты):
				# обложки её фрагментов уже расшифрованы в фоновых потоках, анимация
				# разрезания стартует БЕЗ синхронных расшифровок. Раньше здесь был
				# СЛУЧАЙНЫЙ бросок — прогретая очередь не совпадала с фактом, и перед
				# анимацией экран замирал на расшифровке 5 обложек. Потраченный слот
				# очереди пополняется сразу (внутри take_shred_result).
				var fragments := Global.take_shred_result(target)
				var bench_warmup: Array = [target]
				for bench_fragment in fragments:
					bench_warmup.append(bench_fragment)
				FragmentsFXScript.start_cover_warmup(bench_warmup)
				# v68: и ПОПОЛНЁННАЯ очередь прогревается сразу — следующий разрез
				# всегда стартует с уже расшифрованными обложками.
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
				# v61: ПРЕДЗАГРУЗКА ОБЛОЖЕК стартует ПРЯМО СЕЙЧАС, в фоновом потоке:
				# картинки расшифровываются ПАРАЛЛЕЛЬНО полёту карты к центру, и
				# анимация разделения начинается без паузы (раньше 6 картинок
				# расшифровывались синхронно в момент запуска — экран замирал).
				FragmentsFXScript.preload_shred_covers(target, fragments)
				_fly_object_to_center(target, origin, func() -> void:
						var fx: FragmentsFXScript = FragmentsFXScript.new()
						add_child(fx)
						fx.play_shred(target, fragments)
				, target_level)
				_sync_inventory()

func _fly_object_to_center(card_data: CardData, from_rect: Rect2, on_arrived: Callable, level: int = 0) -> void:
				# v36: общий полёт объекта (карты/сборки) К ЦЕНТРУ ЭКРАНА перед анимацией:
				# призрак карты перелетает из своего места на панели в центр, на месте
				# исчезает, и только тогда запускается настоящая анимация.
				# v37: level > 0 — летит уровневая сущность.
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
	# v74: защита от повторного нажатия, пока анимация ещё на экране.
	if is_instance_valid(_merge_overlay_ref):
		return
	# v72: улучшение пары. Для пары 3 уровня это БУСТ одной карты:
	# проверка опыта не нужна — достаточно двух копий 3 уровня.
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
	# v37: карты-источники ПРОПАДАЮТ СРАЗУ при старте анимации — их места
	# занимают обёртки анимации, которые улетают к центру экрана.
	for upgrade_slot in _bench_blue_cards:
		if is_instance_valid(upgrade_slot):
			upgrade_slot.remove_meta("bench_flight_pending")
			upgrade_slot.visible = false
	await _play_merge_animation(target, origin_a, origin_b, pair_level, is_boost)
	# v148: полный пересбор коллекции больше НЕ делается ДВАЖДЫ: _bench_clear()
	# уже вызывает _sync_inventory() (внутри него — _finish_inventory_refresh
	# с обновлением ресурсов). Точечное обновление плиток карты приходит и
	# раньше — по сигналу card_inventory_changed из upgrade/boost. Прокачка
	# серии карт больше не платит двойную цену пересборки за каждый уровень.
	_bench_clear()

func _bench_modify_pressed() -> void:
				# Кнопка «МОДИФИЦИРОВАТЬ»: применяет выбранный значок к карте в зоне.
				if _bench_mod_kind.is_empty():
						return
				var target := _bench_target_card()
				# v56: мод получает конкретная копия стола (одиночная или пара).
				if target != null and Global.add_card_battle_modifier(target, _bench_mod_kind, int(_bench_uid_for_slot(""))):
						# v41: звук применения — из папки модификатора (или стандартный).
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
	# v74: ОБЪЕДИНИТЬ — сборка осколков со стола (смесь разных карт разрешена).
	#   1) нужно 5 осколков (осколки стопок + универсальные);
	#   2) 10% — ПРОВАЛ: все осколки со стола уничтожаются, карты нет;
	#   3) v77: результат — ОДНА из карт, чьи осколки лежали на столе; шанс
	#      каждой карты пропорционален числу ЕЁ осколков на столе
	#      (3 осколка A + 2 осколка B -> 60% / 40%); одна стопка -> та карта;
	#   4) осколки списываются СО СВОИХ карт, универсальные добивают до 5,
	#      материя — по редкости результата.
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
	# --- РОЛЛ: 10% ПРОВАЛА ------------------------------------------------
	if randf() < 0.10:
		# Провал: ВСЕ осколки со стола уничтожаются (они ещё были в
		# инвентаре — списываем), универсальные гибнут вместе с ними.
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
	# --- v77: цель — одна из карт, чьи осколки лежали на столе; шанс каждой
	# карты пропорционален числу ЕЁ осколков (3 осколка A + 2 осколка B ->
	# 60% / 40%). Раньше бросалась редкость и бралась случайная карта пула.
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
			# Отказ на всякий случай — карта первой стопки.
			target = (piles[0] as Dictionary).get("card", null)
	else:
		target = _bench_assembly
	if target == null:
		return
	# --- Проверки цели (до этого места ничего не списано) ------------------
	# v79: диалог «ЛИМИТ КОПИЙ ЭТОЙ КАРТЫ ДОСТИГНУТ» при сборке УБРАН (он
	# остался только в магазине). Собранная копия сверх лимита автоматически
	# распадается на 5 фрагментов этой же карты (Global.add_card_copy), как
	# «лишние» копии из паков и наград миссий.
	var material_cost := Global.get_card_material_cost(target)
	if Global.player_material < material_cost:
		_bench_flash_status(LocX.t("not_enough_matter_for_assembly_d_m") % material_cost)
		return
	var missing := 5 - real_total
	if missing > 0 and Global.count_universal_fragments_for_card(target) < missing:
		_bench_flash_status(LocX.t("there_were_not_enough_suitable_universal_fragments"))
		return
	# --- Списание ---------------------------------------------------------
	for pile in piles:
		var spend_card: CardData = (pile as Dictionary).get("card", null)
		if spend_card != null and not Global.spend_card_fragments(spend_card, maxi(0, int((pile as Dictionary).get("count", 0)))):
			# Осколки исчезли из инвентаря под столом — откат уже списанных.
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
	# --- Анимация: полёт к центру + сборка карты из кусков -----------------
	_bench_clear()
	_refresh_resources()
	# v61: обложка собираемой карты готовится в фоновом потоке во время полёта.
	FragmentsFXScript.preload_shred_covers(target, [])
	_fly_object_to_center(target, origin, func() -> void:
		var fx: FragmentsFXScript = FragmentsFXScript.new()
		add_child(fx)
		fx.finished.connect(_on_craft_animation_finished)
		fx.play_assemble(target)
	, 1)


func _bench_assembly_failure_fx(origin: Rect2) -> void:
	# v74: ПРОВАЛ СБОРКИ (10%) — куски со стола краснеют и осыпаются вниз.
	# Данные уже списаны, это только анимация.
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

# --- Отрисовка серой панели и БЕЛОЙ полосы ------------------------------------

func _refresh_bench() -> void:
				# v81: счётчик панели фрагментов обновляется ВМЕСТЕ со столом — при
				# выкладывании осколков, их возврате и сборке количество меняется сразу.
				_refresh_counter()
				# Значки жёлтой зоны: количества и активность.
				for token in _bench_tokens:
						if is_instance_valid(token) and token.has_method("refresh_count"):
									token.refresh_count()
				var has_single: bool = _bench_single != null
				var has_pair: bool = _bench_pair.size() >= 2
				var assembling: bool = _bench_assembly != null
				var has_any := has_single or has_pair or assembling
				# v36: на панели может лежать ПАК (вместо карты).
				var pending_pack := _bench_pack_rarity >= 0
				if is_instance_valid(_bench_pack_layer):
						_bench_pack_layer.visible = pending_pack
				if pending_pack and is_instance_valid(_bench_pack_visual):
						# v36: показываем картинку лежащего пака (свой текстуры редкости).
						_bench_pack_visual.texture = CardDatabase.load_card_pack_texture(_bench_pack_rarity)
				# СИРЕНЕВОЕ место (центр поля): одиночная карта или сборка из фрагментов.
				if is_instance_valid(_bench_assembly_layer):
						# v38: сборка показывает ТОЛЬКО имеющиеся куски карты (яркие полосы
						# с обложкой), без тёмной части — сиреневая карта скрыта.
						_bench_assembly_layer.visible = assembling and not pending_pack
						if assembling and is_instance_valid(_bench_assembly_pieces_holder):
							# v77: куски ВСЕХ стопок лежат ОДНОЙ последовательной стопкой — как
							# собиралась бы одна карта (полоса за полосой снизу вверх), при этом
							# каждый кусок показывает обложку СВОЕЙ карты. Раньше стопки разных
							# карт ставились РЯДОМ друг с другом. Универсальные фрагменты
							# по-прежнему показаны кусками первой карты.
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
									# v37: сборка всегда делает карту 1 уровня. v38: сама карта не
									# рисуется — вместо неё слой кусочков выше.
									_bench_lilac_card.visible = false
						elif has_single:
									# v56: meta копии ДО пересборки — у карты на столе СВОЯ схема.
									if _bench_single_uid > 0:
												_bench_lilac_card.set_meta("copy_uid", _bench_single_uid)
									else:
												_bench_lilac_card.remove_meta("copy_uid")
									_bench_lilac_card.setup(_bench_single, false, false, false, clampi(_bench_single_level, 1, 3))
									# v54/v56: бонусы видны и на карте на столе — моды ЕЁ копии.
									_bench_lilac_card.set_collection_battle_mods(Global.get_card_battle_modifiers(_bench_single, int(_bench_single_uid)))
									_force_mouse_ignore_recursive(_bench_lilac_card)
									_bench_lilac_card.set_display_size(BENCH_CARD_SIZE)
									_bench_lilac_card.modulate = Color.WHITE
									FragmentsFXScript.apply_ownership_shading(_bench_lilac_card, 1, 0)
									_bench_lilac_card.visible = not pending_pack
						else:
									FragmentsFXScript.apply_ownership_shading(_bench_lilac_card, 1, 0)
									_bench_lilac_card.visible = false
						# v37: _refresh_bench сама управляет видимостью места — метка
						# «карта в полёте» в этих состояниях больше не нужна.
						if _bench_lilac_card.visible:
									_bench_lilac_card.remove_meta("bench_flight_pending")
				# СИНИЕ места (слева и справа от центра): пара одинаковых карт.
				for slot_index in 2:
						var slot_card: Card = _bench_blue_cards[slot_index]
						if not is_instance_valid(slot_card):
									continue
						if has_pair:
									var pair_slot_level := _bench_pair_levels[slot_index] if slot_index < _bench_pair_levels.size() else 1
									# v56: meta копии ДО пересборки — своя схема у каждой карты пары.
									var pair_slot_uid := int(_bench_pair_uids[slot_index]) if slot_index < _bench_pair_uids.size() else 0
									if pair_slot_uid > 0:
												slot_card.set_meta("copy_uid", pair_slot_uid)
									else:
												slot_card.remove_meta("copy_uid")
									slot_card.setup(_bench_pair[slot_index], false, false, false, clampi(pair_slot_level, 1, 3))
									# v54/v56: бонусы на картах пары — моды ИМЕННО этой копии.
									slot_card.set_collection_battle_mods(Global.get_card_battle_modifiers(_bench_pair[slot_index], pair_slot_uid))
									_force_mouse_ignore_recursive(slot_card)
									slot_card.set_display_size(BENCH_CARD_SIZE)
									slot_card.modulate = Color.WHITE
									slot_card.visible = not pending_pack
									if slot_card.visible:
												slot_card.remove_meta("bench_flight_pending")
						else:
									slot_card.visible = false
				# v38: ручки обратного перетаскивания активны, когда на месте есть
				# карта, сборка или пак.
				_set_bench_drag_source_active("single", has_single and not pending_pack)
				_set_bench_drag_source_active("pair_0", has_pair and not pending_pack)
				_set_bench_drag_source_active("pair_1", has_pair and not pending_pack)
				_set_bench_drag_source_active("assembly", assembling and not pending_pack)
				_set_bench_drag_source_active("pack", pending_pack)
				# Раскладка карт на поле и видимость подсказки/строки действий.
				# v74: обновить затемнение плиток копий, лежащих на столе (без скрытия).
				_apply_bench_tile_visibility()
				_bench_layout_cards()
				if is_instance_valid(_bench_hint_label):
						_bench_hint_label.visible = not has_any and not pending_pack
				if is_instance_valid(_bench_actions_holder):
						_bench_actions_holder.visible = has_any or pending_pack
				# Кнопки действий появляются ТОЛЬКО когда на панели есть карта или пак.
				if is_instance_valid(_bench_actions_bar):
						for child in _bench_actions_bar.get_children():
									child.queue_free()
						if pending_pack:
									# v36: лежащий пак — кнопки «ОТКРЫТЬ» и «УБРАТЬ» (как в прежней
									# зоне открытия паков).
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
									# v44: режим жертвы — только подсказка и отмена.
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
									# v44: ЖЕРТВА ОПЫТА — одна карта уничтожается и отдаёт опыт другой.
									var sacrifice_button := Button.new()
									sacrifice_button.text = LocX.t("bust_opyta")
									sacrifice_button.custom_minimum_size = Vector2(170, 46)
									sacrifice_button.add_theme_font_size_override("font_size", 16)
									sacrifice_button.tooltip_text = LocX.t("odna_karta_unichtozhaetsya_i_otdaet_ves_svoy_opyt_vtoroy_vyberit")
									sacrifice_button.pressed.connect(_bench_sacrifice_pressed)
									_bench_actions_bar.add_child(sacrifice_button)
									var upgrade_button := Button.new()
									# v72: пара 3 уровня — кнопка «БУСТ КАРТЫ» вместо «УЛУЧШИТЬ».
									var pair_check_level := _bench_pair_levels[0] if _bench_pair_levels.size() > 0 else 1
									var is_boost := pair_check_level >= 3
									upgrade_button.text = LocX.t("boost_card") if is_boost else LocX.t("upgrade")
									upgrade_button.custom_minimum_size = Vector2(190, 46)
									upgrade_button.add_theme_font_size_override("font_size", 16)
									# v37: проверка для УРОВНЕВОЙ сущности пары; v72: буст без проверки опыта.
									var check := Global.can_boost_card_with_copy(_bench_pair[0]) if is_boost else Global.can_upgrade_card_with_copy(_bench_pair[0], pair_check_level)
									upgrade_button.disabled = not bool(check.get("ok", false))
									upgrade_button.tooltip_text = LocX.t("boost_two_level3_hint") if is_boost else _bench_upgrade_hint(check)
									upgrade_button.pressed.connect(_bench_upgrade_pressed)
									# v145: анти-«лаг» прокачки (отзыв №2): пока пара стоит на синих квадратах и игрок
									# решает нажать — обложка СЛЕДУЮЩЕГО уровня карты греется фоновым потоком;
									# расшифровка не падает на главный поток в момент нажатия «УЛУЧШИТЬ».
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
									# v38: действия над фрагментами — ПРЯМО на панели сборки
									# (из меню по правому клику они убраны).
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
									# v39: кнопка ОБЪЕДИНИТЬ всегда нажимается — при нехватке осколков
									# или материи показывается ясная подсказка в строке статуса.
									# v74: у СМЕСИ стопок разных карт итоговая карта СЛУЧАЙНАЯ
									# (редкость по долям осколков), поэтому цена не показывается.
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


# v70/v72: страховка ЗАВИСАНИЯ анимации получения уровня. Оверлей слияния
# перехватывает всю мышь (MOUSE_FILTER_STOP): если внутри анимации
# случалась ошибка и await не завершался, кабинет оставался замороженным.
# v72: каждый await твина имеет собственный тайм-аут, а таймер страховки
# привязан к поколению анимации — устаревший таймер не может оборвать
# следующую анимацию.
var _merge_overlay_ref: Control = null
var _merge_finished := false
var _merge_generation: int = 0
# v148: КЛИК по оверлею слияния — мгновенный пропуск анимации прокачки.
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
	# v72: ждать твин не дольше max_wait. v74: возвращает true, если твин
	# реально закончился (false — тайм-аут или твин убит): анимация слияния
	# на каждом шаге решает, продолжать красивую часть или сразу закрываться.
	if not is_instance_valid(tween):
		return false
	var finished := [false]
	var callback := func() -> void:
		finished[0] = true
	tween.finished.connect(callback, CONNECT_ONE_SHOT)
	# v74: отсчёт КАДРАМИ, а не delta-временем: при паузе дерева или
	# аномальном delta=0 цикл «на времени» крутился бесконечно и не давал
	# анимации завершиться — это и была настоящая причина зависания.
	var frames_left := maxi(12, int(max_wait * 60.0) + 30)
	while not finished[0] and frames_left > 0:
		# v148: КЛИК игрока мгновенно завершает анимацию слияния: твин
		# убивается, шаг возвращает false — оверлей закроется через
		# _abort_merge_visuals; данные уже применены до косметики.
		if _merge_skip_requested:
			tween.kill()
			return false
		frames_left -= 1
		await get_tree().process_frame
		if not is_inside_tree():
			return false
	return bool(finished[0])

func _abort_merge_visuals(overlay: Control) -> void:
	# v74: мгновенное закрытие анимации слияния при СБОЕ любого шага.
	# Данные (уровень/буст) применяются ДО анимации, поэтому здесь только
# косметика: оверлей убирается сразу — кабинет не зависает даже на кадр.
	if is_instance_valid(overlay):
		overlay.queue_free()
	if _merge_overlay_ref == overlay:
		_merge_overlay_ref = null
		_merge_finished = true

func _play_merge_animation(card_data: CardData, origin_a: Rect2 = Rect2(), origin_b: Rect2 = Rect2(), level: int = 0, boost_only: bool = false) -> void:
	# v74: ДАННЫЕ ПРИМЕНЯЮТСЯ СРАЗУ — уровень/буст переносится ДО анимации,
	# поэтому даже при сбое любого шага результат у игрока не теряется.
	# v74: каждый косметический шаг имеет свой тайм-аут; ПЕРВЫЙ ЖЕ сбой
	# мгновенно закрывает оверлей (страховочный таймер сокращён 12с -> 4.5с).
	# Итог: кабинет физически не может зависнуть дольше ~1 секунды.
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
	# v148: КЛИК в любой точке оверлея мгновенно ЗАВЕРШАЕТ анимацию (прокачка
	# «слишком долгая», отзыв №1). Уровень/буст уже применены ДО косметики
	# (гарантия v74), поэтому пропуск ничего не теряет: оверлей закрывается,
	# кабинет синхронизируется обычным путём (как при сбое шага).
	_merge_skip_requested = false
	overlay.gui_input.connect(func(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed:
			_merge_skip_requested = true
	)
	var merge_generation := _merge_generation
	# v149: страховка ВОЗВРАЩЕНА к 4.5 с (как до v148): анимация снова
	# в полном темпе ~3.0 с — прежний запас на медленных машинах.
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
	# v149: подлёт ВОЗВРАЩЁН к 0.5 с (отзыв: анимацию улучшения вернуть
	# как было — лаг зависания устранён «тихим» сохранением v148).
	approach.tween_property(wrap_a, "position", center - wrap_size * 0.5, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	approach.tween_property(wrap_b, "position", center - wrap_size * 0.5, 0.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	# v146: ДАННЫЕ — ПОСЛЕ ПЕРВОГО КАДРА АНИМАЦИИ (отзыв №7: «карты просто лежат
	# в ожидании, пока начнётся анимация»): оверлей, обёртки и твин подлёта уже
	# ЗАПУЩЕНЫ и первый кадр анимации отрисован — тяжёлая работа (сохранения +
	# пересинхронизация плиток по сигналам) уходит на следующий кадр и больше
	# не создаёт «паузы перед анимацией». Гарантия v74 сохранена: данные
	# применены до косметики слияния — при сбое шагов результат не теряется.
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
			# v74: буст виден СРАЗУ на карте в анимации — моды (+1 и т.д.)
			# накладываются на копию, которая осталась.
			front_card.set_collection_battle_mods(Global.get_card_battle_modifiers(card_data, int(boost_result.get("kept_uid", 0))))
		front_card.set_display_size(wrap_size)
	var shake_tween := create_tween()
	for shake_index in range(6):
		var shake_offset := 7.0 if shake_index % 2 == 0 else -7.0
		# v149: шаг тряски ВОЗВРАЩЁН к 0.05 с (вся тряска ~0.35 с, как была).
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
	# v149: показ звёзд ВОЗВРАЩЁН к 0.9 с (анимация как была до v148).
	# Отсчёт — ПО ЧАСАМ, как у прежнего таймера: на медленных машинах кадры
	# длиннее, и «по кадрам» растянуло бы паузу; КЛИК по-прежнему пропускает.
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
	# v149: растворение ВОЗВРАЩЕНО к 0.25 с (анимация как была).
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
				back_style.bg_color = Color(0.055, 0.058, 0.075)
				back_style.border_color = UiStyle.COLOR_LINE_STRONG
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
	# Переворот через scale.x: 1 → 0 (смена лица/рубашки) → 1.
	# v74: возвращает true, если переворот успел целиком; генерация проверяется
	# после каждого ожидания — устаревшая анимация не мешает новой.
	if not is_instance_valid(merge_wrap):
		return false
	var close_tween := create_tween()
	# v149: полупереворот ВОЗВРАЩЁН к 0.16 с (анимация как была).
	close_tween.tween_property(merge_wrap, "scale:x", 0.0, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	if not await _await_tween_safe(close_tween, 1.0):
		return false
	if merge_generation >= 0 and merge_generation != _merge_generation:
		return false
	if not is_instance_valid(merge_wrap):
		return false
	# v70: meta могло не появиться (ошибка при сборке обёртки) — без
	# проверки get_meta ронял анимацию и оставлял замороженный оверлей.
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
						# v149: звёзды — прежний темп (0.25/0.1), как было до v148.
						star_tween.tween_property(star, "modulate:a", 1.0, 0.25).set_delay(0.1 * star_index)
						star_tween.parallel().tween_property(star, "position:y", star.position.y - 46.0, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT).set_delay(0.1 * star_index)
						star_tween.tween_property(star, "modulate:a", 0.0, 0.25).set_delay(0.15)

func _wrap_size_y_for_stars() -> float:
				return 336.0


# --- v52: СПИСОК КОПИЙ СЛЕВА ОТ ВЫДЕЛЕННОЙ КАРТЫ (ЛКМ) -------------------------

# ============================================================================
# v55: КОПИИ ПРЯМО В КОЛЛЕКЦИИ. У плитки группы — стопка «выглядывающих»
# копий справа (нейтрально/наведение/выделение) и круглая кнопка-
# треугольник: раскрытие копий прямо в сетку коллекции с анимацией вылета.
# ============================================================================

func _tile_key_is_main(key: String) -> bool:
	# v55: является ли ключ плитки ключом ГЛАВНОЙ плитки (копия-представитель).
	var card_data: CardData = _tile_data_by_key.get(str(key), _data_by_key.get(str(key)))
	if card_data == null:
						return false
	return str(key) == _tile_key_for(card_data, _display_copy_uid_for(card_data))

func _peek_extra_records(card_data: CardData) -> Array:
	# v55: дополнительные копии для стопки торцов (макс. 4). Копия-
	# представитель и копии на столе не показываются.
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

# v66: размер торцов ВЕРНУТ К ИСХОДНОМУ — 1.0, ровно карта («размеры до
# этого были идеальные»; 0.9 из v65 делал торцы мельче). Вместо размера
# компактнее стал РАЗЛЁТ — шаги углов в _apply_peek_stack_geometry.
const PEEK_CARD_SCALE := 1.0

func _apply_peek_stack_geometry(tile: Control, animated: bool) -> void:
	# v60/v64: у КАЖДОГО торца СВОЙ фиксированный угол (шаг 2.2°/2.6°/3.0° —
	# нейтрально/наведение/выделение): кромки расходятся вправо ровной
	# лестницей (~11px между кромками). v64: торцы стоят РОВНО НА МЕСТЕ
	# главной карты (0,0) и вращаются вокруг ЕЁ правого нижнего угла —
	# у карты и веера ОБЩИЙ ПРАВЫЙ УГОЛ (раньше торцы опускались ниже
	# карты на fan_drop 14–22px, и их правый угол «свисал» мимо угла карты).
	if not is_instance_valid(tile):
		return
	# v61/v64: meta «peek_nodes» читаем через get_meta со значением по
	# умолчанию и проверкой типа. ВАЖНО (v64): в Godot 4 default = null НЕ
	# подавляет ошибку get_meta — ERR_FAIL «The object does not have any
	# 'meta' values with the key 'peek_nodes'» срабатывает при ЛЮБОМ
	# NIL-значении по умолчанию, и явно переданный null — не исключение.
	# У плитки до первой сборки веера meta ещё нет, поэтому на каждый
	# _sync_inventory сыпалась пачка таких ошибок (стек: _finish_inventory_
	# refresh → _apply_selection_highlight → _refresh_tile_style).
	# Дефолт — настоящий ПУСТОЙ МАССИВ: двигать нечего, сразу выходим.
	var peek_meta: Variant = tile.get_meta("peek_nodes", [])
	if not (peek_meta is Array):
		return
	var selected := str(tile.get_meta("progress_key", "")) == _selected_key
	var hovered := bool(tile.get_meta("hovered", false))
	# v66: размер торцов снова 1:1 с картой (v65 уменьшал САМ РАЗМЕР — это
	# не понадобилось), поэтому РАЗЛЁТ чуть меньше: 1.4/1.7/2.0 вместо
	# 1.5/1.8/2.1. Максимум 8.0° при 4 торцах — вылет торца в сторону
	# соседей ~39px при зазоре до соседней карты ~44px: лесенка заметная,
	# до чужих карт веер не достаёт.
	var step_degrees := 1.4
	if selected:
		step_degrees = 2.0
	elif hovered:
		step_degrees = 1.7
	var nodes: Array = peek_meta
	var visible_count := 0
	for peek_node in nodes:
		if peek_node is Control and is_instance_valid(peek_node) and (peek_node as Control).visible:
			visible_count += 1
	if visible_count <= 0:
		return
	# v71: устаревший блок выравнивания кнопки «раскрыть копии» по правому краю
	# веера УДАЛЁН — он был недостижим (лишний отступ после «return» давал
	# предупреждение UNREACHABLE_CODE), а позиция кнопки с v70 задаётся один
	# раз при создании (на 30px левее края плитки).
	# v60: угол торца = шаг × номер (НЕ делится на количество торцов).
	var peek_index := 0
	for peek_node in nodes:
		if not (peek_node is Control and is_instance_valid(peek_node)):
			continue
		var peek_control := peek_node as Control
		if not peek_control.visible:
			continue
		peek_index += 1
		var target_degrees := step_degrees * float(peek_index)
		# v61: переменная переименована в _target_radians — предупреждение
		# UNUSED_VARIABLE (значение не используется: анимация крутит
		# rotation_degrees, а не rotation).
		var _target_radians := deg_to_rad(target_degrees)
		# Опора — правый нижний угол торца: вращение веером вправо.
		peek_control.pivot_offset = peek_control.size
		# v64: позиция торца = позиция карты (0,0) — ОБЩИЙ правый нижний
		# угол карты и торца (опора вращения pivot_offset = size).
		var target_position := Vector2.ZERO
		var existing_tween: Variant = null
		if peek_control.has_meta("peek_tween"):
			existing_tween = peek_control.get_meta("peek_tween")
		if existing_tween is Tween and (existing_tween as Tween).is_valid():
			(existing_tween as Tween).kill()
		if animated:
			var new_tween := create_tween()
			peek_control.set_meta("peek_tween", new_tween)
			new_tween.set_parallel(true)
			new_tween.tween_property(peek_control, "rotation_degrees", target_degrees, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			new_tween.tween_property(peek_control, "position", target_position, 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		else:
			peek_control.rotation_degrees = target_degrees
			peek_control.position = target_position
func _on_expand_btn_hover(node: Control, hovered: bool) -> void:
	# v55: подсветка круглой кнопки копий при наведении.
	if not is_instance_valid(node):
		return
	node.set_meta("btn_hovered", hovered)
	node.queue_redraw()

func _draw_expand_button(node: Control, base_key: String) -> void:
	# v55: отрисовка круглой кнопки копий: круг + равнобедренный треугольник.
	# Вершина ВПРАВО — раскрыть копии в коллекции, вершина ВЛЕВО — свернуть.
	if not is_instance_valid(node):
		return
	var card_data: CardData = _card_data_by_key(str(base_key))
	if card_data == null or Global.get_owned_card_count(card_data) < 2:
		return
	var expanded := _expanded_card_keys.has(str(base_key))
	var hovered := bool(node.get_meta("btn_hovered", false))
	var center := node.size * 0.5
	var radius := maxf(4.0, minf(node.size.x, node.size.y) * 0.5 - 1.0)
	var bg_color := Color(0.09, 0.09, 0.12, 0.9) if hovered else Color(0.09, 0.09, 0.12, 0.62)
	var ring_color := Color(0.88, 0.72, 0.38, 0.98) if hovered else Color(0.88, 0.72, 0.38, 0.6)
	node.draw_circle(center, radius, bg_color)
	node.draw_arc(center, radius, 0.0, TAU, 40, ring_color, 1.6, true)
	var tri_color := Color(0.96, 0.94, 0.87, 1.0) if hovered else Color(0.86, 0.84, 0.78, 0.95)
	# v61: треугольник масштабируется с кнопкой (кнопка теперь 44px, была 30px).
	var tri_scale := node.size.x / 30.0
	var points := PackedVector2Array()
	if expanded:
		# вершиной ВЛЕВО — свернуть копии обратно в стопку.
		points.append(center + Vector2(4.0, -6.0) * tri_scale)
		points.append(center + Vector2(4.0, 6.0) * tri_scale)
		points.append(center + Vector2(-6.0, 0.0) * tri_scale)
	else:
		# вершиной ВПРАВО — раскрыть копии в коллекцию.
		points.append(center + Vector2(-4.0, -6.0) * tri_scale)
		points.append(center + Vector2(-4.0, 6.0) * tri_scale)
		points.append(center + Vector2(6.0, 0.0) * tri_scale)
	node.draw_colored_polygon(points, tri_color)

func _on_expand_button_input(event: InputEvent, base_key: String) -> void:
	# v55: клик по круглой кнопке — раскрыть/свернуть копии в коллекции.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not event.double_click:
						AudioManager.play_sfx("click")
						_toggle_expanded_card(str(base_key))

func _toggle_expanded_card(base_key: String) -> void:
	# v55: копии раскрываются ПРЯМО В СЕТКУ коллекции: после плитки группы
	# встают полные плитки копий (свои параметры, уровень, опыт, полная
	# интеракция — драг, двойной клик, ПКМ). Вылет — с анимацией из карты,
	# сворачивание — обратно «в стопку».
	var card_data: CardData = _card_data_by_key(str(base_key))
	if card_data == null or Global.get_owned_card_count(card_data) < 2:
						return
	var was_expanded := _expanded_card_keys.has(str(base_key))
	if _expand_busy and not was_expanded:
						return
	if not was_expanded:
		# --- РАСКРЫТИЕ -----------------------------------------------------
		_expand_busy = true
		_expanded_card_keys.append(str(base_key))
		var known_keys: Array[String] = []
		for existing_key in _tile_panels.keys():
						known_keys.append(str(existing_key))
		_sync_card_tiles(card_data, false, true)
		_refresh_expand_button(str(base_key))
		# v81: бейдж «ГЛАВНАЯ КАРТА» появляется сразу после раскрытия копий.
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
						# «Вылет» копии ИЗ карты: масштаб растёт от точки главной плитки.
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
		# --- СВОРАЧИВАНИЕ ---------------------------------------------------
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
		# Сначала снимаем плитки с сетки (остальные карты сразу сдвигаются),
		# анимация «влёта» копий идёт поверх на fx-слое.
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
		# v81: в свёрнутом варианте бейдж «ГЛАВНАЯ КАРТА» снова скрыт.
		_apply_selection_highlight()
		_expand_busy = false

func _sync_card_tiles(card_data: CardData, fragment_mode := false, hide_new_tiles := false) -> void:
	# v55: точечная синхронизация ВСЕХ плиток ОДНОЙ карты (плитка группы +
	# плитки копий раскрытой карты): недостающие создаются, лишние удаляются,
	# порядок восстанавливается без полной пересборки сетки.
	# v68: вкладка «ФРАГМЕНТЫ» ещё не собрана (ленивая) — фрагментные плитки не
	# создаются точечными обновлениями, иначе ленивость ломается.
	if fragment_mode and not _frag_group_built:
		return
	if card_data == null:
						return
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
																	# плитка появится с анимацией вылета — до неё невидима.
																	new_tile.modulate = Color(1, 1, 1, 0)
												_order_tile_group(tiles, grid, _group_ordered_keys(tiles))
	var stale_keys: Array[String] = []
	for key_variant in tiles.keys():
						var key := str(key_variant)
						# v72: в «КАРТАХ» устаревшей считается и плитка с БАЗОВЫМ ключом
						# (без #C): когда все копии карты лежат на столе, представителя
						# нет и ключ группы становится базовым — раньше такая плитка
						# не удалялась и карта оставалась видимой в коллекции.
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
	# v55: перерисовать кнопку и пересобрать стопку плитки группы.
	var card_data: CardData = _card_data_by_key(str(base_key))
	if card_data == null:
						return
	var group_tile: Variant = _tile_panels.get(_tile_key_for(card_data, _display_copy_uid_for(card_data)))
	if group_tile is Control and is_instance_valid(group_tile):
						_update_tile_content(group_tile as Control, card_data, _display_copy_uid_for(card_data), false)
						var expand_btn: Variant = (group_tile as Control).get_meta("expand_btn", null)
						if expand_btn is Control and is_instance_valid(expand_btn):
												(expand_btn as Control).queue_redraw()

func _collapse_all_expanded(instant: bool) -> void:
	# v55: свернуть все раскрытые карты (смена вкладки — мгновенно, ESC — с анимацией).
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
				# v55: главная копия сменилась — коллекция пересобирается: рамка и
				# бейдж «главной» переезжают, раскрытые копии остаются на месте.
				# v150: до окончания отложенной сборки интерфейса пересборка не нужна
				# (сетки ещё не созданы): сразу после построения полную сборку делает
				# _sync_inventory_chunked с актуальными данными.
				if not _ui_built:
						return
				_sync_inventory()

func _make_popup_copy_main() -> void:
				# v54: кнопка «СДЕЛАТЬ ГЛАВНОЙ» в окне параметров — главной становится
				# ТУ копия, для которой окно открыто (ПКМ по копии из списка).
				if _popup_card == null or int(_popup_copy_uid) <= 0:
						return
				Global.set_main_copy_uid(_popup_card, int(_popup_copy_uid))
				_close_actions_popup()
				# v147: явный _sync_inventory УДАЛЁН — set_main_copy_uid эмитит
				# card_main_copy_changed, и _on_main_copy_changed уже делает ПОЛНЫЙ
				# sync (второй был двойной работой на каждый клик «СДЕЛАТЬ ГЛАВНОЙ»).

func _refresh_popup_make_main() -> void:
				# v54: видимость кнопки — окно открыто для конкретной НЕ-главной копии.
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
