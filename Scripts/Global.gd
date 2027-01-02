# v180: ПРОИЗВОДИТЕЛЬНОСТЬ (аудит «тяжёлых мест»): 1) «БИТА ЛИ КАРТИНКА» (_shop_picture_blank) — попиксельный скан ОДИН РАЗ на текстуру, вердикт кэшируется по текстуре: раньше проверка повторялась при КАЖДОЙ перерисовке фишки/сейфа/значка забега (2 GPU-readback + до 9216 get_pixel на иконку 96×96, _draw → load_shop_picture + shop_picture_blank); 2) _load_picture_file — попадание в кэш больше не пересканирует картинку, mtime файла читается через кэш на 3 с (CardDatabase.cached_cover_mtime, как обложки v147): было 3 stat-обращения к диску на каждую перерисовку фишки, стало 1.
# v171: ПРОКАЧКА ПРОГРЕССИИ — ТОЛЬКО ВНЕ ЗАБЕГА: заработанные в активном
# забеге фишки (победы раундов, классовые бонусы, кражи) копятся в
# ОТЛОЖЕННОМ счёте (casino_progression_pending, пишется в сейв) и
# зачисляются в трек при завершении забега — уход с наградой / поражение /
# отступление / сброс (Casino.gd) или загрузка профиля после выхода из игры.
# САППОРТ — 6-й уровень трека (был 8-й), ПРИЗЫВАТЕЛЬ — 9-й (был 10-й);
# реролл переехал на 8-й, «+1 защита стартовым картам» — на 10-й. Пороги
# фишек НЕ менялись.
# v168: ТРЕК ПРОГРЕССИИ ПЕРЕСОБРАН — 26 уровней: ЖЕТОНЫ КЛАССА УДАЛЕНЫ
# вместе с их уровнями (10-м и 22-м), «способность СТАН» снята с трека
# (стан — теперь БАЗОВАЯ кнопка боя: без лимита применений, 2 энергии,
# цель — только НЕСВЯЗАННЫЕ враги; см. Battle.gd). ПРИЗЫВАТЕЛЬ — 10-й
# уровень (был 15-й). Пороги фишек — прежняя ровная лестница 0…4000,
# награды после 10-го уровня сдвинулись на уровень раньше.
# casino_progression_class_tokens() удалена (жетонов больше нет).
# v166: ТРЕК ПРОГРЕССИИ ПЕРЕУПОРЯДОЧЕН — классы и ПЕРВЫЕ слоты ближе к началу:
# ТАНК теперь 4-й уровень (был 5-й), ХИЛЕР — 8-й (был 12-й), ПРИЗЫВАТЕЛЬ —
# 15-й (был 20-й); первый слот колоды — 3-й (был 4-й), витрины — 5-й (был 6-й);
# реролл перенесён на 6-й (был 3-й). Пороги фишек НЕ менялись. Новая runtime-
# переменная casino_progression_seen_level — «виденный» уровень для анимации
# разблокировки змейки прогрессии (Casino.gd, в сейв НЕ пишется).
# v151: РЕДАКТОР ФОНОВ УЧИТЫВАЕТ ЗАБЕГ И КАЗИНО: в DEFAULT_SCREEN_STYLES добавлены экраны «run» (забег) и «casino» (ставка), а также ранее зарегистрированные, но отсутствовавшие в дефолтах экраны (shop, player_room, shredder_room, campaign, mission_editor) — сброс фона в редакторе теперь работает для них единообразно.
# v165: ПРОГРЕССИЯ ЗАБЕГА — постоянные улучшения режима больше НЕ покупаются за ресурсы:
# трек CASINO_PROGRESSION_STEPS (29 уровней) открывается автоматически за ФИШКИ,
# ЗАРАБОТАННЫЕ в забегах (победы раундов, классовые бонусы, кражи; проигранный
# забег прогрессию не сбрасывает). casino_meta_level теперь ПРОИЗВОДИТСЯ от
# прогрессии (casino_progression_meta_level), add_casino_meta_level удалена;
# классы: домагер сразу, танк/хилер/призыватель — на уровнях трека; способности
# боя и жетоны класса — тоже уровни трека. Полный сброс профиля очищает и забег.
# Подробности: CHANGES_v165.txt.
# v148: МИПМАПЫ для остальных крупных изображений (отзыв №3, паттерн v146): картинки магазина (_load_picture_file) и фоны экранов интерфейса (_apply_background_image) получают мипмапы + фильтр TEXTURE_FILTER_LINEAR_WITH_MIPMAPS. # v147: КЭШ ГОТОВЫХ StyleBOX в make_metallic_stylebox.
# v146: (отзыв №2) СВОИ шрифты карты применяются ДАЖЕ при выключенном глобальном «шрифте карт» (раньше ранний return {} их отбрасывал — правки шрифта в редакторе «не работали»); (отзыв №1) ЗАБЕГ БЕРЁТ КОПИЮ ВМЕСТО ГЛАВНОЙ КАРТЫ: get_deck_card_copy_uid сначала смотрит override забега run["deck_copy_uids"], новая pick_spare_copy_uid(card) выбирает старшую НЕГЛАВНУЮ копию.
# v124: (из v122) ГОРИЗОНТАЛЬНЫЕ металлические панели (защит) — ОДНА широкая мягкая полоса блика вместо двух узких («полосок»): панели защит снова выглядят гладким металлом; вертикальные поверхности не изменились. # v101: _load_picture_file — res://-путь переводится в абсолютный перед Image.load_from_file.
# v101: _load_picture_file — res://-путь переводится в абсолютный перед Image.load_from_file: снято предупреждение «Loaded resource as image file, will not work on export» (Global.gd:363), чтение с диска МИМО кэша импорта сохранено.
# v99: ОТСТУПЫ — ТАБУЛЯЦИЯ (сняты предупреждения редактора Godot)
# v98: РЕЖИМ КАЗИНО — casino_screen_mode (отдельный режим в главном меню); проверка «битой» картинки усилена: белой (от 92% белых пикселей) и полностью прозрачной картинка считается отсутствующей + публичный shop_picture_blank для проверки при отрисовке. 
# v93: СЛОТЫ ЗАБЕГА: старт с 1 КАРТЫ, максимум 6 (было: база 12, макс 18);
# цепочка валют апгрейдов и экспоненциальные цены — в Casino.gd; загрузчик
# картинок магазина с диска без импорта — load_shop_picture.
# v90: КАЗИНО В БОЮ УДАЛЕНО (ставки — только как отдельный режим забега;
# кнопка ставки, окно валюты/суммы и разыгрыш ставок в бою убраны из Battle.gd,
# API ставок add_casino_battle_bet/casino_bets_total/resolve_casino_battle_bets
# и массив casino_battle_bets удалены). Забег: новые товары (расщепление карты,
# реролл витрины, модификаторы атаки/защиты карты, удача), уход за картами
# между раундами (массаж/лёд/покраска), затяжные ушибы врагов, тиры наград.
# v88: ИСПРАВЛЕНО ОКОНЧАТЕЛЬНО — блок чтения casino_meta (v86) имел сбитые уровни отступов («Expected indented block after for block», строка 1763): тело for выровнено на уровень глубже; весь файл приведён к табуляции проекта.
# v84: КАЗИНО — состояние ставки/забега (casino_battle_active, casino_battle_meta, casino_last_result + take_casino_result, casino_run, battle_player_deck_override для колоды забега).
# v83: СКРЫТИЕ КАРТИНОК КАРТ (Ctrl+Shift+B) — глобальный переключатель card_art_hidden: все обложки карт заменяются SVG-заглушками (божья коровка для карт игрока, ромашка для карт противника) в меню, кабинете, магазине, коллекции и бою; та же комбинация или галочка в настройках возвращает всё обратно. Настройка сохраняется в GameData/card_art.cfg.
# v78: reset_campaign_progress() — сброс прогресса всех кампаний (campaign_done.json).
# v74: мультикампании (этапы обучения в campaign_done.json), сборка из СМЕСИ осколков разных карт (списание по стопкам, случайная карта редкости по долям, 10% провал), выдача собранной карты.
# v73: аудит — удалены 17 мёртвых функций; ВАЖНО: load_campaign_progress() теперь вызывается при старте (раньше прогресс кампании не загружался); удалены неиспользуемые константы.
# v72: две копии 3 уровня -> БУСТ одной карты (перенос опыта и модификаторов + немного сверху, донор удаляется, проверка опыта не нужна); флаг auto_start_campaign_mission_id для запуска следующей миссии.
# v71: для апгрейда карты достаточно опыта ХОТЯ БЫ У ОДНОЙ копии уровня (вторая может быть совсем без опыта) — и проверка, и слияние: «старшей» становится копия с опытом;
# v70: лимит одновременных копий одной карты (MAX_CARD_COPIES = 7): лишние копии автоматически распадаются на 5 фрагментов этой же карты; сборка карты сверх лимита запрещена; флаг auto_open_menu_screen — «ПРОДОЛЖИТЬ» после победы в миссии открывает кампанию;
# v63: ОТСТУПЫ ПЕРЕВЕДЕНЫ НА ТАБУЛЯЦИЮ (ранговое отображение, структура парсера сохранена); v61: ИНТРО ИГРАЕТ ТОЛЬКО ОДИН РАЗ ЗА ЗАПУСК (intro_played_this_launch); жертва опыта РАЗРЕШЕНА ДЛЯ КАРТ 3 УРОВНЯ (бонус слияния: одна карта отдаёт весь опыт второй);
# v59: ВСЕ КЛЮЧИ ЛОКАЛИЗАЦИИ — ЛАТИНСКИЕ snake_case; build_card_info_bbcode умеет НЕ дублировать строку редкости (кабинет); v58: ПРОДАЖА МАТЕРИИ за Б$ в обменнике (sell_material_for_bbucks, 1 к 1 — пары обменника: Б$↔серебро, серебро↔золото, Б$↔материя); v57: обложка КОНКРЕТНОЙ копии (rec["cover"] — смена обложки в кабинете больше не переписывает обложки ВСЕХ копий); копия в бой выбирается по UID (deck_card_copy_uids, get_deck_card_battle_level); боевой опыт получает именно ТА копия, что ходила в бой; v56: КОПИИ — ПОЛНОЦЕННЫЕ КАРТЫ: у каждой копии СВОЁ оформление (rec["design"]) и СВОИ модификаторы (rec["mods"]); полный опыт копии делится между всеми копиями поровну.
# в главном меню и в пунктах меню (магазин/коллекция/комната/выбор колоды).
# v47: модификаторы защиты/атаки кладутся ТОЛЬКО на карту с таким параметром;
# выдача модификаторов/фрагментов и копий карт как НАГРАД (миссии).
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Node

signal energy_bar_config_changed
signal interface_config_changed
signal card_progress_changed(card_id: String, level: int)
signal card_inventory_changed(card_id: String)
signal card_main_copy_changed(card_id: String)  # v52: сменилась главная копия карты
signal game_balance_changed
signal card_visual_styles_changed
signal card_effect_layout_changed
signal combat_forecast_setting_changed
# v83: переключение видимости картинок карт (Ctrl+Shift+B / галочка настроек).
signal card_art_hidden_changed

var player_deck: Array[CardData] = []
# Три валюты игрока:
#   player_bbucks — «B-баксы», основные деньги (раньше ошибочно назывались «золотом»);
#   player_silver — серебро, валюта серебряных карт;
#   player_gold  — золото, валюта золотых карт.
var player_bbucks: int = 0
var player_silver: int = 0
var player_gold: int = 0
var player_material: int = 0
var owned_card_ids: Dictionary = {} # Совместимость и быстрый поиск владения
var owned_card_counts: Dictionary = {} # database progress key -> количество копий
# v37: КОПИИ КАРТ ХРАНЯТСЯ ПО УРОВНЯМ. Ключ -> {"1": n, "2": n, "3": n}.
# Карта 1 уровня — отдельная сущность, не равная карте 2 уровня: слияние
# двух копий одного уровня даёт ОДНУ карту следующего уровня.
var card_level_copies: Dictionary = {} # progress key -> {уровень: количество}
# v42: записи копий-объектов (uid/level/xp) — источник правды о копиях.
var card_copies: Dictionary = {}
# v56: уровни копий, выбранных в пикере миссии (ключ карты -> 1..3).
# Сессионные: заполняются при «В БОЙ», читаются боем при розыгрыше карт.
var deck_card_level_overrides: Dictionary = {}
# v52: ЯВНАЯ ГЛАВНАЯ копия карты: progress key -> uid копии. Главная копия —
# та, что считается «картой, которую ты выбираешь перед битвой»: её уровень
# и обложка используются в бою и в превью. Пусто/нет записи — главная
# вычисляется по-старому (старший уровень).
var card_main_copies: Dictionary = {}
var _level_copies_ready: bool = false
var card_fragments: Dictionary = {} # database progress key -> количество фрагментов
var player_packs: Dictionary = {} # редкость пака ("0"/"1"/"2") -> количество нераспечатанных паков

# --- v41: РЕЖИМ КАМПАНИИ ------------------------------------------------------
# campaign_mission — миссия, выбранная в кампании и ожидающая боя (словарь
# MissionData). Заполняется на экране кампании перед battle.tscn, очищается
# после боя. campaign_completed — список id уже пройденных миссий (persist).
var campaign_mission: Dictionary = {}
# v70: экран подменю главного меню, открываемый автоматически после боя
# («ПРОДОЛЖИТЬ» после победы в миссии — сразу в кампанию). Пусто — не открывать.
var auto_open_menu_screen: String = ""
# v72: id миссии, которую экран кампании запустит автоматически после
# возврата из боя («ПРОДОЛЖИТЬ» после победы). Пусто — не запускать.
var auto_start_campaign_mission_id: String = ""
var campaign_completed: Dictionary = {} # id миссии -> true

# v74: ЭТАПЫ ОБУЧЕНИЯ внутри миссии — сколько реплик этой миссии на
# экранах меню уже показано (id миссии -> счётчик). Хранится вместе с
# пройденными миссиями в GameData/campaign_done.json.
var campaign_stages: Dictionary = {} # id миссии -> показано реплик

const GAME_DATA_DIRECTORY_NAME := "GameData"
# Список вариантов дизайна карт (объявлен в UiStyle) используется при
# переключении варианта в настройках.
const UiStyleScript := preload("res://Scripts/UiStyle.gd")

const CURSOR_TEXTURE_PATH := "res://assets/CardIcons/Cursor.svg"
const HAND_CURSOR_TEXTURE_PATH := "res://assets/CardIcons/Cursor2.svg"
# v20: курсор для «запрещено» (красный кружок) — во время перетаскивания пака
# над зоной, не принимающей пак. Если файл не найден, используется обычный.
const FORBIDDEN_CURSOR_TEXTURE_PATH := "res://assets/CardIcons/Cursor1.svg"
const MAIN_FONT_PATH := "res://assets/Gotham-Medium1.ttf"
const BATTLE_BACKGROUND_DIRECTORY := "res://assets/Pics/background/battle"
var _main_font: Font = null
var _metallic_texture_cache: Dictionary = {}
# v147: КЭШ ГОТОВЫХ StyleBox (см. make_metallic_stylebox): ключ включает и
# content_padding. Все вызывающие коды присваивают бокс в theme-override и
# НЕ мутируют его (проверено по всем 28 вызовам) — разделять безопасно.
var _metallic_stylebox_cache: Dictionary = {}
var cursor_scale: float = 0.30
# Визуальное смещение изображения курсора относительно реальной точки указателя, в экранных пикселях.
var cursor_visual_offset: Vector2 = Vector2.ZERO
# v20: включение/выключение ГЛОБАЛЬНЫХ шрифтов карт (меню настроек). Когда
# выключено, карты используют свои штатные шрифты, а заданные пути игнорируются.
var card_typography_enabled: bool = true
# Совместимость со старыми обращениями к Global.cursor_size.
# Оба имени управляют одним масштабом курсора.
var cursor_size: float:
				get:
								return cursor_scale
				set(value):
								set_cursor_scale(value)

var energy_bar_config: Dictionary = {
				"position": Vector2(500, 650),
				"size": Vector2(300, 50),
				"bg_color": Color.BLACK,
				"border_width": 2,
				"border_color": Color.WHITE,
				"water_shield_size": Vector2(174.0, 46.0),
				"cells": [
								{"text": "Э", "font_path": "", "font_size": 24, "full": Color.WHITE, "empty": Color(0.3, 0.3, 0.3), "offset": Vector2.ZERO},
								{"text": "Н", "font_path": "", "font_size": 24, "full": Color.WHITE, "empty": Color(0.3, 0.3, 0.3), "offset": Vector2.ZERO},
								{"text": "Е", "font_path": "", "font_size": 24, "full": Color.WHITE, "empty": Color(0.3, 0.3, 0.3), "offset": Vector2.ZERO},
								{"text": "Р", "font_path": "", "font_size": 24, "full": Color.WHITE, "empty": Color(0.3, 0.3, 0.3), "offset": Vector2.ZERO},
								{"text": "Г", "font_path": "", "font_size": 24, "full": Color.WHITE, "empty": Color(0.3, 0.3, 0.3), "offset": Vector2.ZERO},
								{"text": "И", "font_path": "", "font_size": 24, "full": Color.WHITE, "empty": Color(0.3, 0.3, 0.3), "offset": Vector2.ZERO},
								{"text": "Я", "font_path": "", "font_size": 24, "full": Color.WHITE, "empty": Color(0.3, 0.3, 0.3), "offset": Vector2.ZERO},
								{"text": "В", "font_path": "", "font_size": 24, "full": Color.WHITE, "empty": Color(0.3, 0.3, 0.3), "offset": Vector2.ZERO},
								{"text": "С", "font_path": "", "font_size": 24, "full": Color.WHITE, "empty": Color(0.3, 0.3, 0.3), "offset": Vector2.ZERO},
								{"text": "Ь", "font_path": "", "font_size": 24, "full": Color.WHITE, "empty": Color(0.3, 0.3, 0.3), "offset": Vector2.ZERO}
				]
}

# Настройки интерфейса хранятся независимо от сцен в GameData (их применение временно отключено).
var interface_elements: Dictionary = {}
var interface_screens: Dictionary = {}
# Runtime registry of all controls inside registered screens.
var interface_registry: Dictionary = {}
var _typography_font_cache: Dictionary = {}

# Сохраняемые игровые настройки и опыт карт игрока.
var game_balance: Dictionary = {
				"starting_gold": 0,
				"xp_to_level_2": 90,
				"xp_to_level_3": 270,
				"xp_rewards": {
								"played": 10,
								"block": 5,
								"block_top": 2,
								"block_front": 2,
								"block_back": 2,
								"block_combo_2": 5,
								"block_combo_3": 9,
								"block_combo_top_front": 3,
								"block_combo_top_back": 3,
								"block_combo_front_back": 3,
								"block_combo_all_three": 8,
								"heal": 5,
								"healed": 2,
								"vampirism": 6,
								"counter_attack": 8,
								"flank_attack": 12,
								"enemy_damaged": 4,
								"player_damaged": 2,
								"enemy_killed": 18,
								"stun": 8,
								"dirty_defense": 2,
								"dirty_top": 1,
								"dirty_front": 1,
								"dirty_back": 1,
								"clean_dirty_defense": 3,
								"clean_dirty_top": 1,
								"clean_dirty_front": 1,
								"clean_dirty_back": 1,
								"player_death": 1,
								"survived_round": 3
				},
				"combat": {
								"raised_defense_multiplier": 2.0,
								"double_attack_hits": 2, "triple_attack_hits": 3, "penta_attack_hits": 5,
								"block_2_connections": 2, "block_3_connections": 3, "stan_all_connections": 3,
								"single_front_attack": 1.0, "single_top_attack": 0.75, "single_back_attack": 1.5,
								"single_front_taken": 1.0, "single_top_taken": 0.75, "single_back_taken": 1.5,
								"front_top_attack": 1.25, "top_back_attack": 1.75, "front_back_attack": 2.0, "front_top_back_attack": 3.0,
								"front_top_front_taken": 1.0, "front_top_top_taken": 1.0, "front_top_back_taken": 1.0,
								"top_back_front_taken": 1.0, "top_back_top_taken": 1.5, "top_back_back_taken": 1.5,
								"front_back_front_taken": 1.5, "front_back_top_taken": 0.75, "front_back_back_taken": 1.5,
								"triple_front_taken": 1.5, "triple_top_taken": 1.5, "triple_back_taken": 1.5,
								"counter_attack_multiplier": 1.0, "bushes_front_damage_multiplier": 0.5,
								"water_shield_damage_multiplier": 1.0, "water_shield_energy_cost": 2,
								"flank_attack_multiplier": 0.5, "enraged_damage_multiplier": 2.0,
								"enraged_counter_attack_multiplier": 0.5, "ramping_damage_per_turn": 2.0,
								"booby_traps_avoid_chance": 100.0, "booby_traps_counter_chance": 100.0,
								# v187: СПОСОБНОСТИ — цена энергии стана/очистки (были только в коде) и
								# шлепка (новый): цена и прибавка к защитам. Настраиваются в «Параметрах игры».
								"stun_energy_cost": 2, "cleanse_energy_cost": 2, "slap_energy_cost": 4, "slap_defense_amount": 6
				}
}
var card_progress: Dictionary = {}
var forecast_enabled_by_default := false
# v67: ЭФФЕКТ КРОВИ на погибших картах ИГРОКА (assets/Pics/Cards/Blood.png
# поверх карты и интерфейса). По умолчанию ВКЛЮЧЁН; выключается в настройках.
var death_blood_enabled := true
# v83: глобальное скрытие картинок карт (Ctrl+Shift+B). true — вместо обложек
# показываются SVG-заглушки (божья коровка / ромашка).
var card_art_hidden := false

# --- v84: КАЗИНО (ставка и забег) ----------------------------------------------
# casino_battle_active — текущий бой принадлежит казино (ставка/раунд забега):
# бой пишет результат в casino_last_result и возвращает игрока в казино.
# v95: награда забега в фишках — ЕДИНЫЙ источник для Battle.gd (экран
# результата: «+%d фишек забега» вместо пака) и Casino.gd (начисление).
# По отзыву фишек дают слишком мало: было 8 + 4×раунд, стало 14 + 7×раунд.
const CASINO_ROUND_CHIP_BASE := 14
const CASINO_ROUND_CHIP_PER_ROUND := 7
const CASINO_DIVIDEND_CHIPS := 3
var casino_battle_active := false
# Служебная информация боя забега (kind: "run", round).

var casino_battle_meta: Dictionary = {}
# Результат последнего боя забега: {"win", "kind", "round", "dead_ids"}.
# Читается и очищается экраном казино (take_casino_result).
var casino_last_result: Dictionary = {}
# v98: РЕЖИМ КАЗИНО — ОТДЕЛЬНЫЙ РЕЖИМ В ГЛАВНОМ МЕНЮ. "casino" — открыт экран
# ставки (случайные карты против случайных карт врага, случайные дебафы,
# победа удваивает ставку); "" или "run" — обычный экран забега. Ставится
# MainMenu.gd при выборе пункта меню и читается Casino.gd при построении.
var casino_screen_mode: String = ""
# Активный забег (раунды, фишки, колода, осложнения, несохранённая добыча).
# Живёт в памяти до конца забега; после закрытия игры забег не сохраняется.
var casino_run: Dictionary = {}
# v161: состав ПОСЛЕДНЕЙ колоды ЗАБЕГА (id карт в порядке колоды) — кнопка
# «ПОСЛЕДНЯЯ КОЛОДА» на вкладке карт забега; сохраняется в профиле.
var casino_last_run_deck: Array = []
# Колода забега для боя: не пуста — бой использует её вместо player_deck.
var battle_player_deck_override: Array[CardData] = []

# v179: РЕЖИМЫ ОБЫЧНОГО БОЯ (без миссии/забега). "standard" — «НАЧАТЬ ИГРУ»
# (короткий бой: маленькая колода, рука 6, у врага 6 карт); "survival" —
# «ВЫЖИВАНИЕ» (одна бесконечная битва: враг выкладывает по 1 карте за ход,
# каждые N ходов — новая ФАЗА с +1 картой за ход; колода игрока ограничена;
# награда растёт с числом прожитых ходов и фазой). Ставится MainMenu.gd перед
# открытием выбора карт, читается DeckBuilder.gd (лимит колоды) и Battle.gd
# (правила боя). Кампания/забег/казино ставят свои флаги и режим не смотрят.
var battle_mode: String = "standard"
# v179: ПАРАМЕТРЫ режимов — один источник для DeckBuilder.gd и Battle.gd.
# v181: обычный бой — МЕНЬШЕ карт у врага, но СИЛЬНЕЕ (6 → 4; множители к атаке
# и HP врагов); выживание — КОРОЧЕ колода игрока (10 → 6, рука 6 → 5). 1.0 у
# множителя = сила врагов как в v179.
# Меняйте числа здесь: выбор карт и бой пересчитаются сами.
const STANDARD_BATTLE := {
	"deck_max": 10,          # максимум карт в колоде (было 20)
	"hand_size": 6,          # рука игрока в начале хода (было 8)
	"enemy_cards": 4,        # всего карт у противника (v179: 6; v181: 4 — меньше, но сильнее)
	"enemy_start_hand": 2,   # карт у противника на старте (v179: 3; v181: 2)
	"enemy_hand_max": 3,      # до скольких карт враг добирает за ход (v179: 4; v181: 3)
	"enemy_attack_mult": 1.3, # v181: атака карт врага × (1.0 = как в v179)
	"enemy_hp_mult": 1.4,     # v181: HP карт врага ×
}
const SURVIVAL_BATTLE := {
	"deck_max": 6,                     # колода игрока — конечна (v179: 10; v181: 6 — короче и сложнее)
	"hand_size": 5,                    # рука игрока (v179: 6; v181: 5)
	"turns_per_phase": 5,              # ходов противника в одной фазе
	"max_cards_per_turn": 6,           # потолок карт за ход (9 слотов стола)
	"enemy_stat_mult_per_phase": 0.10, # +10% атака/HP врагов за каждую фазу после 1-й
	"enemy_start_hand": 2,             # рубашек в руке врага на старте (визуально)
	"reward_bbucks_per_turn": 8,       # B$ за каждый прожитый ход
	"reward_bbucks_per_phase": 25,     # B$ за каждую фазу после 1-й
	"reward_material_per_turn": 1,     # материя за ход
	"reward_material_per_phase": 3,    # материя за фазу после 1-й
	"pack_phase_common": 3,            # с какой фазы — обычный пак
	"pack_phase_silver": 5,            # с какой фазы — серебряный пак
	"pack_phase_gold": 7,              # с какой фазы — золотой пак
}

# v181: МЕТКИ УБИЙСТВ — эффект при смерти карты противника. Часть карт врага
# выходит на стол с МЕТКОЙ: пока метка активна (turns ходов игрока), убийство
# этой карты срабатывает эффект — полезный игроку или вредный. На карте метка
# видна как цветная рамка с подсветкой и значок с числом оставшихся ходов
# (зелёно-золотая — польза, красно-фиолетовая — вред). Меняется только здесь.
const KILL_BONUS := {
	"turns": 3,                  # сколько ходов игрока живёт метка (погасла — эффект не сработает)
	# шанс, что вышедшая карта врага получит метку (0.0 = меток в режиме нет):
	"chance_standard": 0.45,     #   обычный бой
	"chance_survival": 0.5,      #   выживание (+ chance_survival_per_phase × (фаза − 1))
	"chance_survival_per_phase": 0.05,
	"chance_run": 0.35,          #   забег (Casino.gd; миссии кампании и ставки — без меток)
	"positive_share": 0.55,      # доля ПОЛЕЗНЫХ меток среди выпавших
	"survival_negative_per_phase": 0.04,  # в выживании доля пользы падает на это за каждую фазу после 1-й
	# эффекты: weight — относительный шанс выпадения; остальные ключи — сила эффекта
	"effects": {
		# --- польза игроку ---
		"heal_killer":       {"weight": 3, "percent": 30},  # зоны убившей карты +30% своего максимума, грязь снята
		"attack_up":         {"weight": 3, "amount": 3},    # убившей карте +3 атаки до конца боя
		"heal_all":          {"weight": 3, "amount": 8},     # каждой своей карте на столе +8 к каждой зоне
		"stun_enemies":      {"weight": 2, "turns": 1},      # остальные враги на столе пропускают следующий ход
		"kill_random_enemy": {"weight": 1},                  # погибает случайный другой враг на столе
		"damage_all_enemies": {"weight": 2, "amount": 12},   # 12 урона всем остальным врагам на столе
		# --- вред игроку ---
		"dirty_killer":      {"weight": 4},                  # все зоны убившей карты загрязнены
		"stun_killer":       {"weight": 3, "turns": 1},     # убившая карта в стане: пропускает следующую контратаку и не связывается
		"damage_all_players": {"weight": 3, "amount": 8},    # 8 урона каждой своей карте на столе
	},
}

# v181: класс метки (true = польза игроку, false = вред) по ключу эффекта.
const KILL_BONUS_POSITIVE := {
	"heal_killer": true, "attack_up": true, "heal_all": true,
	"stun_enemies": true, "kill_random_enemy": true, "damage_all_enemies": true,
	"dirty_killer": false, "stun_killer": false, "damage_all_players": false,
}

# v181: СОХРАНЁННОЕ ВЫЖИВАНИЕ — снимок боя на момент выхода в меню. Не пусто —
# пункт «ВЫЖИВАНИЕ» предлагает продолжить с того же хода (Battle.gd восстанавливает
# стол, руку, колоду и фазу). Хранится в профиле (переживает перезапуск игры).
var survival_save: Dictionary = {}

# v181: НАГРАДА ЗА ВЫЖИВАНИЕ — одна формула для трёх мест: экран результата
# боя, завершение «в любой момент» и пункт меню (Battle.gd / MainMenu.gd).
# B$ = за ход × прожито ходов + за фазу × (фаза − 1); материя — то же со своими
# коэффициентами; пак — за достигнутую фазу (обычный с 3-й, серебряный с 5-й,
# золотой с 7-й). Все числа — SURVIVAL_BATTLE.
func survival_reward_breakdown(turns: int, phase: int) -> Dictionary:
	var params: Dictionary = SURVIVAL_BATTLE
	var safe_turns := maxi(0, turns)
	var phase_bonus := maxi(0, phase - 1)
	var bbucks := int(params.get("reward_bbucks_per_turn", 8)) * safe_turns + int(params.get("reward_bbucks_per_phase", 25)) * phase_bonus
	var material := int(params.get("reward_material_per_turn", 1)) * safe_turns + int(params.get("reward_material_per_phase", 3)) * phase_bonus
	var pack_rarity := -1
	if phase >= int(params.get("pack_phase_gold", 7)):
		pack_rarity = 2
	elif phase >= int(params.get("pack_phase_silver", 5)):
		pack_rarity = 1
	elif phase >= int(params.get("pack_phase_common", 3)):
		pack_rarity = 0
	return {"turns": safe_turns, "phase": maxi(1, phase), "bbucks": bbucks, "material": material, "pack_rarity": pack_rarity}

# v181: начислить награду выживания. dead_count > 0 — как при поражении,
# выдаётся фрагмент случайной карты. Возвращает словарь того же вида, что
# _grant_battle_rewards (его ждёт блок наград на экране результата).
func grant_survival_rewards(turns: int, phase: int, dead_count: int) -> Dictionary:
	var breakdown := survival_reward_breakdown(turns, phase)
	var bbucks := int(breakdown.get("bbucks", 0))
	var material := int(breakdown.get("material", 0))
	var pack_rarity := int(breakdown.get("pack_rarity", -1))
	if bbucks > 0:
		add_player_bbucks(bbucks)
	if material > 0:
		add_player_material(material)
	if pack_rarity >= 0:
		add_player_pack(pack_rarity, 1)
	var fragment_card: CardData = null
	var fragment_total := 0
	if dead_count > 0:
		var fragment_result: Dictionary = award_defeat_fragment()
		if bool(fragment_result.get("awarded", false)):
			fragment_card = fragment_result.get("card") as CardData
			fragment_total = maxi(1, int(fragment_result.get("fragments", 1)))
	return {
		"dead_count": 0,
		"dead_bbucks": 0,
		"dead_matter": 0,
		"alive_count": 0,
		"alive_bbucks": 0,
		"alive_matter": 0,
		"total_bbucks": bbucks,
		"total_matter": material,
		"pack": false,
		"buck_boost": false,
		"fragment_card": fragment_card,
		"fragments": fragment_total,
		"mission_rewards": [],
		"survival": breakdown,
	}

# v181: СОХРАНЁННОЕ ВЫЖИВАНИЕ — снимок боя (Battle.gd _survival_capture_snapshot).
# snapshot пуст → сохранение стирается (бой закончен). Запись в профиль сразу:
# продолжение переживает и выход в меню, и перезапуск игры.
func save_survival_snapshot(snapshot: Dictionary) -> void:
	survival_save = snapshot.duplicate(true) if not snapshot.is_empty() else {}
	save_player_profile()

func has_survival_save() -> bool:
	return not survival_save.is_empty()

# v181: строка «ход N · фаза P» для меню и подсказок.
func survival_save_summary() -> String:
	if not has_survival_save():
		return ""
	return LocX.t("survival_save_summary_d_d") % [int(survival_save.get("turn", 0)), int(survival_save.get("phase", 1))]

# v181: забрать снимок для продолжения (Global-копия снимается: бой,
# который не стал восстанавливаться, не оставит «висящего» сохранения).
func take_survival_snapshot() -> Dictionary:
	var snapshot: Dictionary = survival_save.duplicate(true) if survival_save is Dictionary else {}
	survival_save = {}
	return snapshot

func clear_survival_save() -> void:
	if survival_save.is_empty():
		return
	survival_save = {}
	save_player_profile()

# v165: ПРОГРЕССИЯ ЗАБЕГА — постоянные улучшения режима больше НЕ покупаются
# за ресурсы: уровни открываются автоматически за ФИШКИ, ЗАРАБОТАННЫЕ в
# забегах (победы раундов + классовые бонусы «фишки за победу» + кражи;
# проигранный забег прогрессию НЕ сбрасывает — заработанное учитывается).
# Каждый уровень трека открывает ОДНО продолжение:
#   stat_attack  — +1 АТАКА каждой СТАРТОВОЙ карте забега за уровень (до 3);
#   stat_defense — +1 ЗАЩИТА каждой СТАРТОВОЙ карте забега за уровень (до 3);
#   battle_chips — +1 фишка к награде за каждую ПОБЕДУ за уровень (до 3);
#   reroll      — открывает переброс товаров магазина забега;
#   lock        — «замок»: товар можно закрепить до следующего магазина;
#   shop_size   — +1 товар на витрине за уровень (база 3, до 6);
#   deck_slots  — +1 стартовая карта забега за уровень (база 1, до 6);
# v170: ПОРЯДОК ПЕРВЫХ НАГРАД ТРЕКА — КЛАСС «ТАНК» (2-й уровень), +1 СЛОТ
# (3-й), +1 АТАКА стартовым картам (4-й). v169: ЛИМИТ ЯЧЕЕК ПРЕДМЕТОВ УБРАН
# (предметы витрины копятся без ограничения), уровни item_cells сняты
# с трека; стартовый бонус фишек заменён «ФИШКАМИ ЗА БОЙ». v168: ЖЕТОНЫ
# УДАЛЕНЫ, «СТАН» снят с трека (стан — базовая кнопка боя, см. Battle.gd).
# Классы: домагер сразу, ТАНК (2), ХИЛЕР/саппорт (8), ПРИЗЫВАТЕЛЬ (10);
# первый слот колоды — 3-й уровень, витрины — 5-й; способности боя —
# КУВАЛДА (7), ДВОЙНИК (15), ВЫЗОВ КОМАНДЫ (20); реролл — 6-й, замок —
# 11-й. Порог фишек — кумулятивный «chips»; в начале забега ~1 уровень
# за забег.
# v171: САППОРТ — 6-й уровень (был 8-й), ПРИЗЫВАТЕЛЬ — 9-й (был 10-й);
# реролл переехал на 8-й (был 6-й), «+1 защита стартовым картам» — на
# 10-й (была 9-й). Пороги фишек НЕ менялись.
const CASINO_PROGRESSION_STEPS := [
	{"chips": 0},
	{"chips": 40, "class": "tank"},
	{"chips": 90, "meta": {"deck_slots": 1}},
	{"chips": 150, "meta": {"stat_attack": 1}},
	{"chips": 220, "meta": {"shop_size": 1}},
	{"chips": 300, "class": "support"},
	{"chips": 390, "ability": "nuke"},
	{"chips": 490, "meta": {"reroll": 1}},
	{"chips": 600, "class": "summoner"},
	{"chips": 720, "meta": {"stat_defense": 1}},
	{"chips": 850, "meta": {"lock": 1}},
	{"chips": 990, "meta": {"deck_slots": 2}},
	{"chips": 1140, "meta": {"shop_size": 2}},
	{"chips": 1300, "meta": {"battle_chips": 1}},
	{"chips": 1470, "ability": "clone"},
	{"chips": 1650, "meta": {"deck_slots": 3}},
	{"chips": 1840, "meta": {"stat_attack": 2}},
	{"chips": 2040, "meta": {"battle_chips": 2}},
	{"chips": 2250, "meta": {"shop_size": 3}},
	{"chips": 2470, "ability": "summon"},
	{"chips": 2700, "meta": {"deck_slots": 4}},
	{"chips": 2940, "meta": {"stat_defense": 2}},
	{"chips": 3190, "meta": {"battle_chips": 3}},
	{"chips": 3450, "meta": {"stat_attack": 3}},
	{"chips": 3720, "meta": {"stat_defense": 3}},
	{"chips": 4000, "meta": {"deck_slots": 5}},
]
# Заработанные за все забеги фишки (сумма, только растёт) и читовые уровни
# ownb (кнопка меню прогрессии; на игровой эффект не влияют, только тест).
var casino_progression_chips := 0
var casino_progression_bonus := 0
# v171: ОТЛОЖЕННЫЕ фишки прогрессии — заработанные в АКТИВНОМ забеге.
# Во время забега уровни и бонусы трека НЕ растут: фишки копятся здесь,
# а зачисляются в прогрессию при завершении забега
# (flush_casino_progression_pending — Casino.gd зовёт у всех выходов:
# уход с наградой, поражение, отступление, сброс забега).
var casino_progression_pending := 0
# Легаси-уровни покупок до v165: читаются/пишутся в профиль для совместимости,
# но на игру больше НЕ влияют — уровень улучшения даёт только трек прогрессии.
var casino_meta_upgrades: Dictionary = {"deck_slots": 0, "reroll": 0, "lock": 0, "shop_size": 0}
const CASINO_META_MAX := {"deck_slots": 5, "reroll": 1, "lock": 1, "shop_size": 3, "stat_attack": 3, "stat_defense": 3, "battle_chips": 3}
# v89: ФИШКИ ЗАБЕГА, СДАННЫЕ В СЕЙФ. Переживают отступление/поражение и выход
# из игры; после v165 покупок за них нет — сейф копит заработанное.
var casino_safe_chips: int = 0
# v93: ЗАБЕГ НАЧИНАЕТСЯ С ОДНОГО СЛОТА; слоты добираются прогрессией (до 6 карт).
const CASINO_RUN_DECK_BASE := 1

# v165: текущий уровень прогрессии забега (1..размер трека; ownb добавляет
# читовые уровни сверху; выше трека не даёт — все открытия уже сделаны).
func casino_progression_level() -> int:
				var level := 1
				for i in range(CASINO_PROGRESSION_STEPS.size()):
								if casino_progression_chips >= int(CASINO_PROGRESSION_STEPS[i].get("chips", 0)):
												level = i + 1
				return mini(level + maxi(0, casino_progression_bonus), CASINO_PROGRESSION_STEPS.size())

# v165: шаг трека по НОМЕРУ уровня (1-based); {} — номер вне трека.
func casino_progression_step(step_level: int) -> Dictionary:
				if step_level < 1 or step_level > CASINO_PROGRESSION_STEPS.size():
								return {}
				return CASINO_PROGRESSION_STEPS[step_level - 1]

# v165: уровень трека, открывающий КЛАСС (1 — сразу; домагер без записи).
func casino_class_progression_level(class_key: String) -> int:
				for i in range(CASINO_PROGRESSION_STEPS.size()):
								if str(CASINO_PROGRESSION_STEPS[i].get("class", "")) == class_key:
												return i + 1
				return 1

# v165: уровень трека для СПОСОБНОСТИ боя (нет в треке — «не открывается
# никогда»: номер выше максимального уровня).
func casino_ability_progression_level(ability_kind: String) -> int:
				for i in range(CASINO_PROGRESSION_STEPS.size()):
								if str(CASINO_PROGRESSION_STEPS[i].get("ability", "")) == ability_kind:
												return i + 1
				return CASINO_PROGRESSION_STEPS.size() + 1

# v165: уровень постоянного улучшения забега — ТОЛЬКО из трека прогрессии
# (максимальный «meta»-уровень среди пройденных уровней трека).
func casino_progression_meta_level(key: String) -> int:
				var result := 0
				for i in range(casino_progression_level()):
								var step: Dictionary = CASINO_PROGRESSION_STEPS[i]
								var meta: Variant = step.get("meta", {})
								if meta is Dictionary:
												result = maxi(result, int((meta as Dictionary).get(key, 0)))
				return result

# v166: «виденный» уровень прогрессии (runtime, НЕ в сейве): змейка в меню
# «ПРОГРЕССИЯ» сравнивает его с текущим и играет анимацию разблокировки
# только для уровней, открытых ПОСЛЕ последнего показа вкладки.
var casino_progression_seen_level := 0

# v165: начислить ЗАРАБОТАННЫЕ фишки в прогрессию (победа раунда, классовый
# бонус, кража в бою). save_now=false — прямо в бою (кражи): профиль пишется
# при обработке результата боя (Casino.gd) — без записи на диск в бою.
# v171: в АКТИВНОМ забеге фишки уходят в ОТЛОЖЕННЫЙ счёт (pending) —
# уровни и бонусы трека открываются только ПОСЛЕ завершения забега;
# вне забега фишки зачисляются сразу (как раньше).
func add_casino_progression_chips(amount: int, save_now := true) -> void:
				if amount <= 0:
								return
				if not casino_run.is_empty():
								casino_progression_pending += amount
				else:
								casino_progression_chips += amount
				if save_now:
								save_player_profile()

# v171: завершение забега — ОТЛОЖЕННЫЕ фишки зачисляются в прогрессию:
# уровни и бонусы трека открываются ВНЕ забега (забег уже закончился).
# Возвращает сумму зачисленного (0 — зачислять было нечего).
func flush_casino_progression_pending() -> int:
				var amount := casino_progression_pending
				if amount <= 0:
								return 0
				casino_progression_pending = 0
				casino_progression_chips += amount
				save_player_profile()
				return amount

# v165: СБРОС ПРОГРЕССИИ ЗАБЕГА (кнопка во вкладке «ПРОГРЕССИЯ»): уровни,
# классы, способности, улучшения и фишки СЕЙФА — к старту.
func reset_casino_progression() -> void:
				casino_progression_chips = 0
				casino_progression_bonus = 0
				casino_progression_pending = 0
				casino_meta_upgrades = {"deck_slots": 0, "reroll": 0, "lock": 0, "shop_size": 0}
				casino_safe_chips = 0
				save_player_profile()

# v165: уровень улучшения забега — ПРОИЗВОДНЫЙ от прогрессии; легаси-покупки
# (casino_meta_upgrades) больше не учитываются.
func casino_meta_level(key: String) -> int:
				return casino_progression_meta_level(key)

# v169: ПРИБАВКИ ПРОГРЕССИИ — статовые бонусы ВСЕМ СТАРТОВЫМ картам забега
# (трек «stat_attack»/«stat_defense»; применяются в Casino.gd —
# _launch_round + _casino_display_card_data, в бою — Battle.gd,
# модификатор «casino_start_card_bonuses»).
func casino_progression_stat_bonuses() -> Dictionary:
				return {
						"attack": maxi(0, casino_meta_level("stat_attack")),
						"defense": maxi(0, casino_meta_level("stat_defense")),
				}

# v169: «ФИШКИ ЗА БОЙ» — бонус к награде за каждую ПОБЕДУ в забеге (трек).
func casino_battle_chips_bonus() -> int:
				return maxi(0, casino_meta_level("battle_chips"))

func casino_run_deck_limit() -> int:
				return CASINO_RUN_DECK_BASE + casino_meta_level("deck_slots")

# v93: КАРТИНКИ МАГАЗИНА ЗАБЕГА — общий загрузчик: встроенный ресурс (после
# импорта в редакторе) ИЛИ файл прямо с диска (БЕЗ импорта: png/jpg/jpeg/
# webp/bmp — положили icon.png в папку, и он уже работает). Кэш сверяет
# время изменения файла: заменённая картинка подхватывается при следующем
# обращении (обновление экрана забега), перезапуск не нужен.
var _shop_picture_cache: Dictionary = {}
const SHOP_PICTURE_EXTS := ["png", "jpg", "jpeg", "webp", "bmp"]

# v94: «пустая» картинка — полностью белая (или испорченная): считается
# ОТСУТСТВУЮЩЕЙ, чтобы битый кэш импорта не рисовал белый квадрат вместо
# фишки/товара (замечено на фишке забега).
# v100: ПРИЧИНА «белых квадратов вместо значка фишек и картинку торговца»
# найдена до конца. 1) На Windows абсолютный путь от globalize_path НЕ
# начинается с «/» (это «C:/…»), поэтому ветка «файл с диска» в
# load_shop_picture не работала ВОВСЕ — игра всегда брала картинку из кэша
# импорта редактора, а он у игрока битый/белый. 2) get_pixel() на СЖАТОМ
# (VRAM) изображении возвращает ошибку и одну и ту же точку — белая сжатая
# картинка проходила проверку «битости» как «нормальная». Теперь: сжатое
# изображение распаковывается перед проверкой; мелкие картинки (иконки
# магазина 96×96) проверяются ПОПИКСЕЛЬНО; файл читается напрямую (см.
# load_shop_picture ниже).
# v180: ВЕРДИКТ «БИТА ЛИ КАРТИНКА» КЭШИРУЕТСЯ ПО ТЕКСТУРЕ. Текстура после
# создания не меняется, а скан повторялся при каждом обращении: _draw() фишки
# и сейфа в забеге делал ДВЕ проверки на перерисовку (load_shop_picture сверял
# кэш, публичный shop_picture_blank — ещё раз), каждая — GPU-readback (get_image)
# и до 9216 get_pixel на иконку 96×96. Теперь скан один раз на текстуру, дальше —
# поиск по словарю. Слабая ссылка не удерживает текстуру; мёртвые записи
# убираются при переполнении кэша.
var _shop_picture_blank_cache: Dictionary = {}
const SHOP_PICTURE_BLANK_CACHE_MAX: int = 128

func _shop_picture_blank(texture: Texture2D) -> bool:
	if texture == null:
		return true
	var cache_id := texture.get_instance_id()
	var cached: Variant = _shop_picture_blank_cache.get(cache_id, null)
	if cached is Array:
		var cached_ref: WeakRef = cached[0]
		var cached_object: Object = cached_ref.get_ref() if cached_ref != null else null
		if cached_object == texture:
			return bool(cached[1])
	var verdict := _shop_picture_blank_scan(texture)
	if _shop_picture_blank_cache.size() >= SHOP_PICTURE_BLANK_CACHE_MAX:
		_prune_shop_picture_blank_cache()
	_shop_picture_blank_cache[cache_id] = [weakref(texture), verdict]
	return verdict

func _prune_shop_picture_blank_cache() -> void:
	var dead_keys: Array = []
	for cache_key in _shop_picture_blank_cache.keys():
		var record: Variant = _shop_picture_blank_cache[cache_key]
		if record is Array:
			var record_ref: WeakRef = record[0]
			var record_object: Object = record_ref.get_ref() if record_ref != null else null
			if record_object != null:
				continue
		dead_keys.append(cache_key)
	for dead_key in dead_keys:
		_shop_picture_blank_cache.erase(dead_key)

func _shop_picture_blank_scan(texture: Texture2D) -> bool:
	# Сам скан (правила v94/v98/v100 без изменений) — вызывается один раз на текстуру.
	if texture == null:
		return true
	if texture.get_width() <= 0 or texture.get_height() <= 0:
		return true
	var image := texture.get_image()
	if image == null or image.is_empty():
		return true
	# v100: VRAM-сжатое изображение надо распаковать, иначе get_pixel() не
	# работает и проверка «видит» одну точку вместо пикселей.
	if image.is_compressed() and image.decompress() != OK:
		return true
	# v96: деление во float — чтобы не было предупреждения INTEGER_DIVISION.
	var step_x := maxi(1, int(image.get_width() / 16.0))
	var step_y := maxi(1, int(image.get_height() / 16.0))
	# v100: мелкие картинки (иконки магазина 96×96 и меньше) проверяем
	# ПОЛНОСТЬЮ, без сетки: у такой иконки мало пикселей, и сетка могла
	# промахнуться мимо редких не-белых точек.
	if image.get_width() <= 128 and image.get_height() <= 128:
		step_x = 1
		step_y = 1
	var checked := 0
	var white := 0
	var transparent := 0
	for px in range(0, int(image.get_width()), step_x):
		for py in range(0, int(image.get_height()), step_y):
			var pixel := image.get_pixel(px, py)
			checked += 1
			if pixel.a < 0.05:
				transparent += 1
			if pixel.r >= 0.96 and pixel.g >= 0.96 and pixel.b >= 0.96:
				white += 1
	if checked <= 0:
		return true
	# v94 (старое правило): полностью белая картинка = битая.
	if white == checked:
		return true
	# v98: ПОЧТИ ПОЛНОСТЬЮ БЕЛАЯ (от 92% белых пикселей) тоже считается битой:
	# белый файл с лёгким шумом/рамкой отбрасывается и рисуется запасной
	# векторный значок. Настоящие картинки белых пикселей почти не содержат.
	if float(white) / float(checked) >= 0.92:
		return true
	# Полностью прозрачная текстура бесполезна — считаем отсутствующей.
	if transparent == checked:
		return true
	return false

# v98: публичная проверка «бита ли картинка» — для мест ОТРИСОВКИ (ChipIcon,
# MerchantPortrait, значок товара): даже если белый квадрат каким-то путём
# попал в кэш/иерархию, при отрисовке он заменяется векторной заглушкой.
func shop_picture_blank(texture: Texture2D) -> bool:
	return _shop_picture_blank(texture)

# v100: чтение ОДНОГО файла картинки (по res:// или абсолютному пути) с кэшем
# по времени изменения. Работает И В РЕДАКТОРЕ, И В ЭКСПОРТЕ, МИМО кэша
# импорта: положили/заменили icon.png — картинка подхватывается сразу.
# v101: res://-путь ПЕРЕВОДИТСЯ в абсолютный перед чтением. Image.load_from_file
# с «res://»-путём печатал предупреждение «Loaded resource as image file, this
# will not work on export» (журнал: Global.gd:363) и в собранной игре не читал
# бы файл (там исходный png не лежит рядом с exe). Абсолютный путь читается
# тихо и в редакторе ВСЁ РАВНО берёт файл с диска МИМО кэша импорта; в
# экспорте чтение не удастся — load_shop_picture возьмёт импортированную
# текстуру через ResourceLoader (ветка 3).
func _load_picture_file(path: String) -> Texture2D:
	# v180: mtime файла — через кэш CardDatabase.cached_cover_mtime (TTL 3 с, как у
	# обложек v147): _draw() фишек вызывал эту функцию на КАЖДУЮ перерисовку и делал
	# 3 stat-обращения к диску. Заменённый снаружи файл подхватывается в течение 3 с.
	var file_mtime := CardDatabase.cached_cover_mtime(path)
	var cached: Variant = _shop_picture_cache.get(path, null)
	if cached is Dictionary and int(cached.get("mtime", -1)) == file_mtime:
		# v180: текстура попадает в кэш ТОЛЬКО после проверки «не бита» — повторный
		# попиксельный скан (и GPU-readback) при попадании в кэш не нужен.
		var cached_texture: Texture2D = cached.get("texture")
		if cached_texture != null:
			return cached_texture
	var read_path := path
	if read_path.begins_with("res://"):
		var absolute_read_path := ProjectSettings.globalize_path(read_path)
		if not absolute_read_path.strip_edges().is_empty():
			read_path = absolute_read_path
	var image := Image.load_from_file(read_path)
	if image == null or image.is_empty():
		return null
	# v148: МИПМАПЫ для крупных картинок магазина (паттерн обложек v146,
	# отзыв №3): фишки/сейф/значки товаров показываются в 24-64 px, а исходник
	# может быть в разы больше — без мипмапов уменьшение «рябит».
	CardDatabase.apply_mipmaps_if_large(image)
	var texture := ImageTexture.create_from_image(image)
	if _shop_picture_blank(texture):
		return null
	_shop_picture_cache[path] = {"mtime": file_mtime, "texture": texture}
	return texture

func load_shop_picture(folder: String, file_base := "icon") -> Texture2D:
	# v100: ПОРЯДОК ИСТОЧНИКОВ. 1) ФАЙЛ НАПРЯМУЮ по res://-пути: FileAccess
	# видит файлы проекта и в редакторе, и в собранной игре, а кэш импорта
	# редактора не участвует вовсе. Раньше эта ветка на Windows НЕ работала
	# (проверка begins_with("/") отсекала пути вида «C:/…»), и игра брала
	# битую картинку из импорта — отсюда белые квадраты вместо фишек и
	# торговца на скриншотах игрока.
	for ext_value in SHOP_PICTURE_EXTS:
		var res_path := folder + "/" + file_base + "." + str(ext_value)
		if not FileAccess.file_exists(res_path):
			continue
		var texture := _load_picture_file(res_path)
		if texture != null:
			return texture
	# 2) Абсолютный путь (запуск из папки проекта) — резерв; проверка годится
	# на ЛЮБОЙ ОС: старой «begins_with("/")» больше нет.
	var abs_folder := ProjectSettings.globalize_path(folder)
	if not abs_folder.strip_edges().is_empty() and abs_folder != folder:
		for ext_value in SHOP_PICTURE_EXTS:
			var abs_path := abs_folder + "/" + file_base + "." + str(ext_value)
			if not FileAccess.file_exists(abs_path):
				continue
			var texture := _load_picture_file(abs_path)
			if texture != null:
				return texture
	# 3) Встроенный ресурс (импортирован редактором) — только если исходного
	# файла на диске нет; белая/битая картинка отбрасывается и рисуется
	# запасной векторный значок.
	for ext_value in SHOP_PICTURE_EXTS:
		var res_path := folder + "/" + file_base + "." + str(ext_value)
		if ResourceLoader.exists(res_path, "Texture2D"):
			var res_texture := load(res_path) as Texture2D
			if not _shop_picture_blank(res_texture):
				return res_texture
	return null

# v90: API ставок боя (add_casino_battle_bet / casino_bets_total /
# resolve_casino_battle_bets) удален вместе с кнопкой ставки в бою.

func take_casino_result() -> Dictionary:
				var result := casino_last_result
				casino_last_result = {}
				return result
var card_typography: Dictionary = {
				"title": {"font_path": MAIN_FONT_PATH, "font_size": 15, "bold": true},
				"traits": {"font_path": "", "font_size": 10, "bold": false},
				"date": {"font_path": "", "font_size": 10, "bold": false}
}
var card_visual_styles: Dictionary = {
				"player": {"elements": {}},
				"enemy": {"elements": {}},
				"card_back_image": ""
}
# Кэш «собранного» стиля стороны (дефолты + сохранённые правки). get_card_visual_style
# вызывается при каждой перерисовке значков карт — без кэша каждый вызов
# копировал весь словарь дефолтов заново.
var _card_visual_style_cache: Dictionary = {}
# Общие настройки оверлеев на значках защит. Размер задаётся в процентах
# относительно размера значка, смещение — в пикселях от центрированного положения.
var card_effect_layout: Dictionary = {
				"dirty": {"width": 132.0, "height": 120.0, "offset_x": 0.0, "offset_y": 0.0},
				"water": {"width": 190.0, "height": 128.0, "offset_x": 0.0, "offset_y": 0.0}
}
# Общие расстояния между названием, датой и флагом на всех картах.
var card_identity_layout: Dictionary = {"name_date_gap": 1.0, "date_flag_gap": 1.0}
# Вариант дизайна карт (переосмысления оформления). Позиции и кнопки карт
# не меняются — только подложка, рамки, значки и цвета подписей.
var card_design_variant: String = "classic"
# v42: ПОЛЬЗОВАТЕЛЬСКИЕ СХЕМЫ ЦВЕТОВ КАРТ (id -> словарь цветов).
# Сохраняются в card_visual_styles.cfg и передаются в UiStyle для рендера.
var custom_card_schemes: Dictionary = {}
# v52: переопределения СТАНДАРТНЫХ схем (id -> словарь цветов): правка
# встроенных схем без потери оригинала.
var builtin_scheme_overrides: Dictionary = {}
# v52: персональная схема КОНКРЕТНОЙ карты из кабинета: "ключ|L<уровень>" -> id схемы.
var card_design_overrides: Dictionary = {}
# v29: круглые значки атаки/защиты на картах (вместо прямоугольных пластин).
# v33: ТРИ ВИДА панелей параметров — ОДНА настройка-цикл:
# 0 = стандартные (прямоугольные пластины), 1 = круглые, 2 = квадратные.
var card_stat_badges_mode: int = 1  # v52: КРУГЛЫЕ панели — оформление по умолчанию
# v29: инвентарь одноразовых модификаторов карт: {"defense": N, "attack": N}.
# v33: добавлены УНИВЕРСАЛЬНЫЕ ФРАГМЕНТЫ — frag_common (обычный: фрагмент
# любой ОБЫЧНОЙ карты), frag_silver (серебряный: обычной и серебряной),
# frag_gold (золотой: любой карты).
# v37: новый состав предметов модификаторов (старые defense/attack/buck
# больше не продаются; сохранённые «defense» мигрируют при загрузке).
# v45: в составе ЕСТЬ «attack» (усиление атаки) — раньше ключа не было в
# словаре по умолчанию, и при каждой загрузке купленные атаки СТИРАЛИСЬ.
var card_modifier_items: Dictionary = {"defense_back": 0, "defense_front": 0, "attack": 0, "xp": 0, "frag_common": 0, "frag_silver": 0, "frag_gold": 0}
const DEFAULT_CARD_IDENTITY_LAYOUT := {"name_date_gap": 1.0, "date_flag_gap": 1.0}
const DEFAULT_CARD_EFFECT_LAYOUT := {
				"dirty": {"width": 132.0, "height": 120.0, "offset_x": 0.0, "offset_y": 0.0},
				"water": {"width": 190.0, "height": 128.0, "offset_x": 0.0, "offset_y": 0.0}
}

# Стили экранов: остался только фоновый рисунок (и боевой фон с затемнением).
# Все прочие правила старого интерфейса (шрифты/цвета/рамки экранов) удалены:
# оформление каждой страницы задаёт её собственный код и UiStyle.
const DEFAULT_SCREEN_STYLES := {
				"battle": {"background_image": "", "battle_background_random": true, "battle_background_image": "", "battle_background_shading": {}},
				"main_menu": {"background_image": ""},
				"pause_menu": {"background_image": ""},
				"settings_menu": {"background_image": ""},
				"energy_editor": {"background_image": ""},
				"deck_builder": {"background_image": ""},
				"card_library": {"background_image": ""},
				"card_editor": {"background_image": ""},
				"graveyard": {"background_image": ""},
				"battle_result": {"background_image": ""},
				"game_balance_editor": {"background_image": ""},
				"team_editor": {"background_image": ""},
				"menu_appearance_editor": {"background_image": ""},
				# v151: экраны забега и казино — фоны настраиваются в редакторе фонов.
				"run": {"background_image": ""},
				"casino": {"background_image": ""},
				# v151: экраны, которые регистрировали фон, но не имели записи в дефолтах
				# (сброс фона в редакторе работал для них без дефолтов).
				"shop": {"background_image": ""},
				"player_room": {"background_image": ""},
				"shredder_room": {"background_image": ""},
				"campaign": {"background_image": ""},
				"mission_editor": {"background_image": ""}
}

func get_game_data_directory() -> String:
				# При запуске проекта из редактора сохраняем данные рядом с project.godot.
				# В экспортированной игре — рядом с исполняемым файлом, а не в профиле пользователя.
				var project_root := ProjectSettings.globalize_path("res://")
				var project_file := project_root.path_join("project.godot")
				var base_directory := project_root if FileAccess.file_exists(project_file) else OS.get_executable_path().get_base_dir()
				return base_directory.path_join(GAME_DATA_DIRECTORY_NAME)

func get_game_data_path(relative_path: String = "") -> String:
				var base_path := get_game_data_directory()
				if relative_path.strip_edges().is_empty():
								return base_path
				return base_path.path_join(relative_path).replace("\\", "/")

# Copy externally selected resources into the game's own data folder. Stored
# paths use a portable marker so the project can be moved without breaking fonts
# or menu backgrounds that were selected from the user's filesystem.
func copy_file_to_game_data(source_path: String, target_subdirectory: String = "MenuAssets") -> String:
				var normalized_source := source_path.strip_edges()
				if normalized_source.is_empty():
								return ""
				if normalized_source.begins_with("gamedata://") or normalized_source.begins_with("res://") or normalized_source.begins_with("uid://"):
								return normalized_source
				if normalized_source.begins_with("user://"):
								var relative_user_path := normalized_source.trim_prefix("user://")
								var migrated_path := get_game_data_path(relative_user_path)
								if FileAccess.file_exists(migrated_path):
										return "gamedata://" + relative_user_path.replace("\\", "/")
								normalized_source = ProjectSettings.globalize_path(normalized_source)
				normalized_source = normalized_source.simplify_path().replace("\\", "/")
				if not FileAccess.file_exists(normalized_source):
								return ""
				var game_data_directory := get_game_data_directory().simplify_path().replace("\\", "/").trim_suffix("/")
				var game_data_prefix := game_data_directory + "/"
				if normalized_source.begins_with(game_data_prefix):
								return "gamedata://" + normalized_source.trim_prefix(game_data_prefix)
				var destination_directory := get_game_data_path(target_subdirectory)
				var mkdir_error := DirAccess.make_dir_recursive_absolute(destination_directory)
				if mkdir_error != OK and mkdir_error != ERR_ALREADY_EXISTS:
								return ""
				var base_name := normalized_source.get_file()
				var destination := destination_directory.path_join(base_name)
				var extension := normalized_source.get_extension()
				var name_without_extension := normalized_source.get_basename().get_file()
				var suffix := 2
				while FileAccess.file_exists(destination):
								destination = destination_directory.path_join("%s_%d.%s" % [name_without_extension, suffix, extension])
								suffix += 1
				var source_file := FileAccess.open(normalized_source, FileAccess.READ)
				if source_file == null:
								return ""
				var bytes := source_file.get_buffer(source_file.get_length())
				source_file.close()
				var destination_file := FileAccess.open(destination, FileAccess.WRITE)
				if destination_file == null:
								return ""
				destination_file.store_buffer(bytes)
				destination_file.close()
				return "gamedata://" + target_subdirectory.path_join(destination.get_file()).replace("\\", "/")

func ensure_game_data_directory(relative_directory: String = "") -> Error:
				var directory_path := get_game_data_directory()
				if not relative_directory.strip_edges().is_empty():
								directory_path = directory_path.path_join(relative_directory)
				var error := DirAccess.make_dir_recursive_absolute(directory_path)
				return OK if error == ERR_ALREADY_EXISTS else error


func _copy_directory_contents(source_directory: String, destination_directory: String, stats: Dictionary) -> Error:
				var source := DirAccess.open(source_directory)
				if source == null:
								return ERR_CANT_OPEN
				var destination_error := DirAccess.make_dir_recursive_absolute(destination_directory)
				if destination_error != OK and destination_error != ERR_ALREADY_EXISTS:
								return destination_error
				source.list_dir_begin()
				var entry := source.get_next()
				while not entry.is_empty():
								if entry != "." and entry != "..":
										var source_path := source_directory.path_join(entry)
										var destination_path := destination_directory.path_join(entry)
										if source.current_is_dir():
												var nested_error := _copy_directory_contents(source_path, destination_path, stats)
												if nested_error != OK:
													source.list_dir_end()
													return nested_error
										elif not FileAccess.file_exists(destination_path):
												var input := FileAccess.open(source_path, FileAccess.READ)
												if input == null:
													source.list_dir_end()
													return ERR_CANT_OPEN
												var bytes := input.get_buffer(input.get_length())
												input.close()
												var output := FileAccess.open(destination_path, FileAccess.WRITE)
												if output == null:
													source.list_dir_end()
													return ERR_CANT_CREATE
												output.store_buffer(bytes)
												output.close()
												stats["copied"] = int(stats.get("copied", 0)) + 1
										else:
												# Уже существующие файлы в GameData не затираем.
												stats["skipped"] = int(stats.get("skipped", 0)) + 1
								entry = source.get_next()
				source.list_dir_end()
				return OK

func _game_data_file(file_name: String) -> String:
				return get_game_data_path(file_name)


func _ready() -> void:
				# v131: цены карт — по редкости (в памяти; .tres не трогаются): обычная 4,
				# редкая 7, золотая 12 (0 = «не продаётся» — остаётся), энергия 1/2.
				# Вызов отложен, чтобы не тормозить autoload.
				call_deferred("normalize_card_prices")
				process_mode = Node.PROCESS_MODE_ALWAYS
				var data_directory_error := ensure_game_data_directory()
				if data_directory_error != OK:
								push_error("Не удалось создать папку GameData: %s" % error_string(data_directory_error))
				var root_theme := get_tree().root.theme
				if root_theme == null:
								root_theme = Theme.new()
								_apply_main_font_to_theme(root_theme)
								get_tree().root.theme = root_theme
				load_energy_config()
				load_interface_config()
				load_game_balance()
				load_player_profile()
				load_card_progress()
				# v73: прогресс кампании (campaign_done.json) РАНЬШЕ НИКТО НЕ ЗАГРУЖАЛ:
				# load_campaign_progress существовала, но не вызывалась при старте.
				# Из-за этого цепь миссий и отметки «пройдено» сбрасывались после
				# перезапуска игры. Теперь загружается вместе с остальными сохранениями.
				load_campaign_progress()
				# v45: инвентарь модификаторов/фрагментов ЗАГРУЖАЕТСЯ при старте.
				# Раньше load_card_modifiers_config() вызывался только из
				# миграции user:// (которую никто не вызывает), поэтому после
				# перезапуска игры все купленные значки и фрагменты
				# «пропадали» — словарь оставался нулевым.
				load_card_modifiers_config()
				load_card_visual_styles()
				load_card_typography()
				load_combat_forecast_setting()
				# v67: настройка эффекта смерти (кровь) загружается при старте.
				load_death_blood_setting()
				# v83: настройка скрытия картинок карт (Ctrl+Shift+B).
				load_card_art_setting()
				load_cursor_settings()
				_apply_custom_cursor()
				# v68: ФОНОВЫЙ ПРОГРЕВ ОБЛОЖЕК — стартует сразу после запуска игры:
				# каталог карт читается и обложки расшифровываются В ФОНОВЫХ
				# ПОТОКАХ, пока игрок в главном меню. К открытию кабинета, магазина
				# и выбора колоды кэш уже полон — экраны открываются мгновенно, без
				# синхронных расшифровок PNG на главном потоке.
				get_tree().create_timer(0.6).timeout.connect(func() -> void:
					CardDatabase.prime_collection_cover_warmup()
				)

func save_energy_config() -> Error:
				ensure_game_data_directory()
				var config := ConfigFile.new()
				config.set_value("energy", "position", energy_bar_config.position)
				config.set_value("energy", "size", energy_bar_config["size"])
				config.set_value("energy", "bg_color", energy_bar_config.bg_color)
				config.set_value("energy", "border_width", int(energy_bar_config.get("border_width", 2)))
				config.set_value("energy", "border_color", energy_bar_config.get("border_color", Color.WHITE))
				config.set_value("energy", "water_shield_size", energy_bar_config.get("water_shield_size", Vector2(174.0, 46.0)))
				config.set_value("energy", "cells", energy_bar_config.cells)

				var error := config.save(_game_data_file("energy_bar.cfg"))
				if error == OK:
								if interface_elements.has("battle.energy_bar"):
										var element: Dictionary = interface_elements["battle.energy_bar"].duplicate(true)
										element["position"] = energy_bar_config.position
										element["size"] = energy_bar_config["size"]
										interface_elements["battle.energy_bar"] = element
								energy_bar_config_changed.emit()
				else:
								push_error("Не удалось сохранить настройки шкалы энергии: %s" % error_string(error))
				return error

func load_combat_forecast_setting() -> void:
				var config := ConfigFile.new()
				if config.load(_game_data_file("combat_forecast.cfg")) == OK:
								forecast_enabled_by_default = bool(config.get_value("forecast", "enabled_by_default", false))

# --- v67: НАСТРОЙКА «ЭФФЕКТ СМЕРТИ (КРОВЬ)» ------------------------------------
func load_death_blood_setting() -> void:
				var config := ConfigFile.new()
				if config.load(_game_data_file("death_effects.cfg")) == OK:
								death_blood_enabled = bool(config.get_value("death", "blood_enabled", true))

func set_death_blood_enabled(enabled: bool) -> void:
				death_blood_enabled = enabled
				ensure_game_data_directory()
				var config := ConfigFile.new()
				config.set_value("death", "blood_enabled", death_blood_enabled)
				var error := config.save(_game_data_file("death_effects.cfg"))
				if error != OK:
								push_error("Не удалось сохранить настройку эффекта смерти: %s" % error_string(error))

func set_forecast_enabled_by_default(enabled: bool) -> void:
				forecast_enabled_by_default = enabled
				ensure_game_data_directory()
				var config := ConfigFile.new()
				config.set_value("forecast", "enabled_by_default", forecast_enabled_by_default)
				var error := config.save(_game_data_file("combat_forecast.cfg"))
				if error != OK:
								push_error("Не удалось сохранить настройку прогноза: %s" % error_string(error))
				combat_forecast_setting_changed.emit()

# --- v83: СКРЫТИЕ КАРТИНОК КАРТ (Ctrl+Shift+B) --------------------------------
func load_card_art_setting() -> void:
				var config := ConfigFile.new()
				if config.load(_game_data_file("card_art.cfg")) == OK:
								card_art_hidden = bool(config.get_value("card_art", "hidden", false))
				CardDatabase.set_card_art_hidden(card_art_hidden)

func set_card_art_hidden(hidden_value: bool) -> void:
				if card_art_hidden == hidden_value:
								return
				card_art_hidden = hidden_value
				ensure_game_data_directory()
				var config := ConfigFile.new()
				config.set_value("card_art", "hidden", card_art_hidden)
				if config.save(_game_data_file("card_art.cfg")) != OK:
								push_error("Не удалось сохранить настройку скрытия картинок карт")
				CardDatabase.set_card_art_hidden(card_art_hidden)
				card_art_hidden_changed.emit()

func toggle_card_art_hidden() -> void:
				set_card_art_hidden(not card_art_hidden)

# SVG-заглушки: божья коровка для карт игрока, ромашка для карт противника.
var _card_placeholder_cache: Dictionary = {}
const PLAYER_CARD_PLACEHOLDER_PATH := "res://assets/CardIcons/player_card_placeholder.svg"
const ENEMY_CARD_PLACEHOLDER_PATH := "res://assets/CardIcons/enemy_card_placeholder.svg"

func get_card_placeholder_texture(is_enemy: bool) -> Texture2D:
				var cache_key := "enemy" if is_enemy else "player"
				if _card_placeholder_cache.has(cache_key):
								return _card_placeholder_cache[cache_key] as Texture2D
				var path := ENEMY_CARD_PLACEHOLDER_PATH if is_enemy else PLAYER_CARD_PLACEHOLDER_PATH
				var texture := load(path) as Texture2D
				if texture == null:
								push_warning("Не найдена SVG-заглушка карты: %s" % path)
				_card_placeholder_cache[cache_key] = texture
				return texture

# Ctrl+Shift+B — мгновенно скрыть/показать картинки карт везде (даже в меню).
func _input(event: InputEvent) -> void:
				if event is InputEventKey and event.pressed and not event.echo:
								if event.keycode == KEY_B and event.ctrl_pressed and event.shift_pressed:
												toggle_card_art_hidden()
												if get_viewport() != null:
																get_viewport().set_input_as_handled()

func load_energy_config() -> void:
				var config := ConfigFile.new()
				if config.load(_game_data_file("energy_bar.cfg")) == OK:
								energy_bar_config.position = config.get_value("energy", "position", Vector2(500, 650))
								energy_bar_config["size"] = config.get_value("energy", "size", Vector2(300, 50))
								energy_bar_config.bg_color = config.get_value("energy", "bg_color", Color.BLACK)
								energy_bar_config["border_width"] = config.get_value("energy", "border_width", 2)
								energy_bar_config["border_color"] = config.get_value("energy", "border_color", Color.WHITE)
								energy_bar_config["water_shield_size"] = config.get_value("energy", "water_shield_size", Vector2(174.0, 46.0))
								energy_bar_config.cells = config.get_value("energy", "cells", energy_bar_config.cells)
				_normalize_energy_config()

func _normalize_energy_config() -> void:
				energy_bar_config.position = energy_bar_config.get("position", Vector2(500, 650))
				energy_bar_config["size"] = energy_bar_config.get("size", Vector2(300, 50))
				energy_bar_config.bg_color = energy_bar_config.get("bg_color", Color.BLACK)
				energy_bar_config["border_width"] = clampi(int(energy_bar_config.get("border_width", 2)), 0, 20)
				energy_bar_config["border_color"] = energy_bar_config.get("border_color", Color.WHITE)
				energy_bar_config["water_shield_size"] = energy_bar_config.get("water_shield_size", Vector2(174.0, 46.0))
				var normalized_shield_size: Variant = energy_bar_config["water_shield_size"]
				if normalized_shield_size is Vector2:
								energy_bar_config["water_shield_size"] = Vector2(maxf(1.0, normalized_shield_size.x), maxf(1.0, normalized_shield_size.y))
				else:
								energy_bar_config["water_shield_size"] = Vector2(174.0, 46.0)

				var normalized_cells: Array[Dictionary] = []
				for source_cell in energy_bar_config.get("cells", []):
								var cell: Dictionary = source_cell.duplicate(true)
								cell["text"] = cell.get("text", "?")
								cell["font_path"] = cell.get("font_path", "")
								cell["font_size"] = cell.get("font_size", 24)
								cell["full"] = cell.get("full", Color.WHITE)
								cell["empty"] = cell.get("empty", Color(0.3, 0.3, 0.3))
								cell["offset"] = cell.get("offset", Vector2.ZERO)
								normalized_cells.append(cell)
				energy_bar_config.cells = normalized_cells


# Настраиваемый системный курсор. Масштаб сохраняется отдельно от настроек интерфейса.
func load_cursor_settings() -> void:
				var config := ConfigFile.new()
				if config.load(_game_data_file("cursor_settings.cfg")) == OK:
								# Диапазон курсора: нижняя граница 5%, увеличение не больше +20%.
								cursor_scale = clampf(float(config.get_value("cursor", "scale", 0.30)), 0.05, 1.20)
								var saved_offset: Variant = config.get_value("cursor", "visual_offset", Vector2.ZERO)
								if saved_offset is Vector2:
										cursor_visual_offset = saved_offset
								elif saved_offset is Vector2i:
										cursor_visual_offset = Vector2(saved_offset)
								else:
										cursor_visual_offset = Vector2.ZERO
				else:
								cursor_scale = 0.30
								cursor_visual_offset = Vector2.ZERO
				cursor_visual_offset.x = clampf(cursor_visual_offset.x, -60.0, 60.0)
				cursor_visual_offset.y = clampf(cursor_visual_offset.y, -60.0, 60.0)

func _save_cursor_settings() -> void:
				ensure_game_data_directory()
				var config := ConfigFile.new()
				config.set_value("cursor", "scale", cursor_scale)
				config.set_value("cursor", "visual_offset", cursor_visual_offset)
				var error := config.save(_game_data_file("cursor_settings.cfg"))
				if error != OK:
								push_warning("Не удалось сохранить настройки курсора: %s" % error_string(error))

func set_cursor_scale(value: float) -> void:
				# Диапазон курсора: нижняя граница 5%, увеличение не больше +20%.
				cursor_scale = clampf(value, 0.05, 1.20)
				_save_cursor_settings()
				_apply_custom_cursor()

func set_cursor_visual_offset(value: Vector2) -> void:
				cursor_visual_offset = Vector2(
								clampf(value.x, -60.0, 60.0),
								clampf(value.y, -60.0, 60.0)
				)
				_save_cursor_settings()
				_apply_custom_cursor()

# Публичная точка повторного применения курсоров: вызывается при переключении
# полноэкранного/оконного режима (в некоторых режимах ОС сбрасывает
# аппаратный курсор — без повторного применения он «исчезает»). 
func refresh_mouse_cursors() -> void:
				_apply_custom_cursor()

# Совместимость с редакторами, которые вызывают старое имя метода.
func set_cursor_size(value: float) -> void:
				set_cursor_scale(value)

func _load_svg_cursor_image(path: String) -> Image:
				if not FileAccess.file_exists(path):
								push_warning("Не найден SVG-курсор: %s" % path)
								return null
				var svg_bytes: PackedByteArray = FileAccess.get_file_as_bytes(path)
				if svg_bytes.is_empty():
								return null
				# Original cursor SVGs use a 16x16 viewBox. Render at 12.5x so the
				# established 200px reference-size setting remains unchanged.
				var image := Image.new()
				var error := image.load_svg_from_buffer(svg_bytes, 12.5)
				if error != OK or image.is_empty():
								push_warning("Не удалось растрировать SVG-курсор: %s" % path)
								return null
				return image

func _apply_custom_cursor() -> void:
				var arrow_image: Image = _load_svg_cursor_image(CURSOR_TEXTURE_PATH)
				if arrow_image == null or arrow_image.is_empty():
								return
				var hand_image: Image = _load_svg_cursor_image(HAND_CURSOR_TEXTURE_PATH)
				if hand_image == null or hand_image.is_empty():
								hand_image = arrow_image.duplicate()
				# v20: курсор «запрещено» (вместо системного красного кружка).
				var forbidden_image: Image = _load_svg_cursor_image(FORBIDDEN_CURSOR_TEXTURE_PATH)
				if forbidden_image == null or forbidden_image.is_empty():
								forbidden_image = arrow_image.duplicate()

				var reference_size := float(maxi(arrow_image.get_width(), arrow_image.get_height()))
				# Верхняя граница снижена до 256px: больше — аппаратный курсор не
				# создаётся на некоторых системах (особенно в полноэкранном режиме),
				# и курсор исчезает совсем.
				var target_max_size := clampi(roundi(reference_size * cursor_scale), 24, 256)
				var artwork_scale := float(target_max_size) / maxf(reference_size, 1.0)
				var padding_source := ceili(60.0 / maxf(artwork_scale, 0.001)) + 2
				var arrow_texture := _make_scaled_cursor_texture(arrow_image, target_max_size, padding_source)
				var hand_texture := _make_scaled_cursor_texture(hand_image, target_max_size, padding_source)
				var forbidden_texture := _make_scaled_cursor_texture(forbidden_image, target_max_size, padding_source)
				if arrow_texture == null or hand_texture == null:
								push_warning("Не удалось создать текстуру пользовательского курсора")
								return

				# The spade silhouette's intended pointer tip is the top apex of its outline.
				var arrow_tip := Vector2(float(arrow_image.get_width()) * 0.5, 0.0)
				var hand_tip := Vector2(float(hand_image.get_width()) * 0.5, 0.0)
				var arrow_scale := Vector2(
								float(arrow_texture.get_width()) / float(arrow_image.get_width() + padding_source * 2),
								float(arrow_texture.get_height()) / float(arrow_image.get_height() + padding_source * 2)
				)
				var hand_scale := Vector2(
								float(hand_texture.get_width()) / float(hand_image.get_width() + padding_source * 2),
								float(hand_texture.get_height()) / float(hand_image.get_height() + padding_source * 2)
				)
				var arrow_hotspot := (arrow_tip + Vector2(padding_source, padding_source)) * arrow_scale - cursor_visual_offset
				var hand_hotspot := (hand_tip + Vector2(padding_source, padding_source)) * hand_scale - cursor_visual_offset
				arrow_hotspot.x = clampf(arrow_hotspot.x, 0.0, float(arrow_texture.get_width() - 1))
				arrow_hotspot.y = clampf(arrow_hotspot.y, 0.0, float(arrow_texture.get_height() - 1))
				hand_hotspot.x = clampf(hand_hotspot.x, 0.0, float(hand_texture.get_width() - 1))
				hand_hotspot.y = clampf(hand_hotspot.y, 0.0, float(hand_texture.get_height() - 1))
				Input.set_custom_mouse_cursor(arrow_texture, Input.CURSOR_ARROW, arrow_hotspot)
				Input.set_custom_mouse_cursor(hand_texture, Input.CURSOR_POINTING_HAND, hand_hotspot)
				Input.set_custom_mouse_cursor(hand_texture, Input.CURSOR_HELP, hand_hotspot)
				# v20: перетаскивание (пак и т.д.) и «можно бросить» — своей рукой,
				# чтобы курсор не скакал на стандартную системную стрелку/ладонь.
				Input.set_custom_mouse_cursor(hand_texture, Input.CURSOR_DRAG, hand_hotspot)
				Input.set_custom_mouse_cursor(hand_texture, Input.CURSOR_CAN_DROP, hand_hotspot)
				if forbidden_texture != null:
								# Вместо красного кружка «нельзя» — Cursor1.svg.
								Input.set_custom_mouse_cursor(forbidden_texture, Input.CURSOR_FORBIDDEN, hand_hotspot)

func _make_scaled_cursor_texture(source_image: Image, target_max_size: int, padding_source: int) -> Texture2D:
				if source_image == null or source_image.is_empty():
								return null
				var source_size: Vector2i = source_image.get_size()
				var longest_side := maxi(source_size.x, source_size.y)
				if longest_side <= 0:
								return null
				var padded_size := Vector2i(source_size.x + padding_source * 2, source_size.y + padding_source * 2)
				var padded_image := Image.create(padded_size.x, padded_size.y, false, Image.FORMAT_RGBA8)
				padded_image.blit_rect(source_image, Rect2i(Vector2i.ZERO, source_size), Vector2i(padding_source, padding_source))
				var scale_factor := float(target_max_size) / float(longest_side)
				var target_size := Vector2i(
								maxi(1, roundi(float(padded_size.x) * scale_factor)),
								maxi(1, roundi(float(padded_size.y) * scale_factor))
				)
				padded_image.resize(target_size.x, target_size.y, Image.INTERPOLATE_BILINEAR)
				return ImageTexture.create_from_image(padded_image)

# -----------------------------------------------------------------------------
# Сохранение настроек интерфейса
# Из всех настроек интерфейса остались ТОЛЬКО фоновые рисунки экранов: любые
# прочие свойства (шрифты, цвета, позиции) отфильтровываются при загрузке и
# сохранении, поэтому старые записи больше не влияют на оформление.
# -----------------------------------------------------------------------------
const BACKGROUND_STYLE_KEYS: Array[String] = [
				"background_image",
				"battle_background_image",
				"battle_background_random",
				"battle_background_shading",
]

func filter_background_style(values: Dictionary) -> Dictionary:
				var result: Dictionary = {}
				for key in BACKGROUND_STYLE_KEYS:
								if values.has(key):
										result[key] = values[key]
				return result

func load_interface_config() -> void:
				var config := ConfigFile.new()
				if config.load(_game_data_file("interface_layout.cfg")) == OK:
								var saved_elements: Variant = config.get_value("interface", "elements", {})
								if saved_elements is Dictionary:
										interface_elements = saved_elements
								var saved_screens: Variant = config.get_value("interface", "screens", {})
								if saved_screens is Dictionary:
										for screen_id in saved_screens.keys():
												var values: Variant = saved_screens[screen_id]
												if values is Dictionary:
													interface_screens[str(screen_id)] = filter_background_style(values)
								# Однократный сброс фона главного меню: всё старое сохранённое
								# оформление меню удаляется, меню показывает стандартный красивый
								# фон (позже можно выбрать своё изображение в настройках фонов).
								if not bool(config.get_value("migration", "main_menu_background_reset", false)):
										interface_screens.erase("main_menu")
										config.set_value("migration", "main_menu_background_reset", true)
										config.set_value("interface", "elements", interface_elements)
										config.set_value("interface", "screens", interface_screens)
										config.save(_game_data_file("interface_layout.cfg"))
				else:
								# Файла ещё нет — сразу отмечаем сброс фона меню выполненным.
								config.set_value("migration", "main_menu_background_reset", true)
								config.save(_game_data_file("interface_layout.cfg"))

				# Файл шкалы энергии — основной источник её размеров и позиции.
				# Так изменения из EnergyBarEditor не перезаписываются старым layout-файлом.
				if interface_elements.has("battle.energy_bar"):
								var energy_element: Dictionary = interface_elements["battle.energy_bar"].duplicate(true)
								energy_element["position"] = energy_bar_config.position
								energy_element["size"] = energy_bar_config["size"]
								interface_elements["battle.energy_bar"] = energy_element

func save_interface_config() -> Error:
				ensure_game_data_directory()
				var config := ConfigFile.new()
				config.set_value("interface", "elements", interface_elements)
				var filtered_screens: Dictionary = {}
				for screen_id in interface_screens.keys():
								var values: Variant = interface_screens[screen_id]
								if values is Dictionary:
										filtered_screens[str(screen_id)] = filter_background_style(values)
				config.set_value("interface", "screens", filtered_screens)
				config.set_value("migration", "main_menu_background_reset", true)
				var error := config.save(_game_data_file("interface_layout.cfg"))
				if error != OK:
								push_error("Не удалось сохранить настройки интерфейса: %s" % error_string(error))
								return error
				interface_config_changed.emit()
				_apply_registered_screen_styles()
				return OK

func get_interface_element(element_id: String, defaults: Dictionary = {}) -> Dictionary:
				var result: Dictionary = defaults.duplicate(true)
				if interface_elements.has(element_id):
								result.merge(interface_elements[element_id], true)
				return result

func set_interface_element(element_id: String, values: Dictionary) -> void:
				interface_elements[element_id] = values.duplicate(true)
				if element_id == "battle.energy_bar":
								energy_bar_config.position = values.get("position", energy_bar_config.position)
								energy_bar_config["size"] = values.get("size", energy_bar_config["size"])
				interface_config_changed.emit()

func get_interface_screen(screen_id: String) -> Dictionary:
				var result: Dictionary = {}
				if DEFAULT_SCREEN_STYLES.has(screen_id):
								result = DEFAULT_SCREEN_STYLES[screen_id].duplicate(true)
				if interface_screens.has(screen_id):
								result.merge(interface_screens[screen_id], true)
				return result

func set_interface_screen(screen_id: String, values: Dictionary) -> void:
				interface_screens[screen_id] = values.duplicate(true)
				interface_config_changed.emit()
				_apply_registered_screen_style(screen_id)

func set_interface_screen_property(screen_id: String, property: String, value: Variant) -> void:
				if not interface_screens.has(screen_id):
								interface_screens[screen_id] = {}
				interface_screens[screen_id][property] = value
				interface_config_changed.emit()
				_apply_registered_screen_style(screen_id)


# Battle backgrounds are loaded from the project's dedicated folder. A blank
# fixed selection (or the random flag) means one image is chosen for every new battle.
func get_battle_background_paths() -> Array[String]:
				var paths: Array[String] = []
				var directory := DirAccess.open(BATTLE_BACKGROUND_DIRECTORY)
				if directory == null:
								return paths
				directory.list_dir_begin()
				var file_name := directory.get_next()
				while not file_name.is_empty():
								if not directory.current_is_dir():
										var extension := file_name.get_extension().to_lower()
										if extension in ["png", "jpg", "jpeg", "webp"]:
												paths.append(BATTLE_BACKGROUND_DIRECTORY.path_join(file_name))
								file_name = directory.get_next()
				directory.list_dir_end()
				paths.sort()
				return paths

func get_battle_background_for_match() -> String:
				var settings := get_interface_screen("battle")
				var image_path := str(settings.get("battle_background_image", "")).strip_edges()
				var use_random := bool(settings.get("battle_background_random", true))
				var available_paths := get_battle_background_paths()
				if not use_random and not image_path.is_empty() and available_paths.has(image_path) and (ResourceLoader.exists(image_path) or FileAccess.file_exists(image_path)):
								return image_path
				if available_paths.is_empty():
								return ""
				return available_paths.pick_random()

func get_battle_background_shading(image_path: String) -> float:
				var settings := get_interface_screen("battle")
				var shading_value: Variant = settings.get("battle_background_shading", {})
				if shading_value is Dictionary:
								return clampf(float(shading_value.get(image_path, 0.35)), 0.0, 1.0)
				return 0.35

func _apply_registered_screen_style(only_screen_id: String = "") -> void:
				if not is_inside_tree():
								return
				var pending: Array[Node] = [get_tree().root]
				while not pending.is_empty():
								var node: Node = pending.pop_back()
								if node.has_meta("ui_screen_id"):
										var current_id := str(node.get_meta("ui_screen_id"))
										if only_screen_id.is_empty() or current_id == only_screen_id:
												apply_screen_style(node, current_id)
								for child in node.get_children():
										pending.append(child)

func _apply_registered_screen_styles() -> void:
				_apply_registered_screen_style()

# -----------------------------------------------------------------------------
# Привязка и применение интерфейсных настроек
# -----------------------------------------------------------------------------
func register_ui_screen(root: Node, screen_id: String, background: Control = null) -> void:
				if not is_instance_valid(root):
								return
				# Screen-level appearance remains available, but the old per-control layout
				# editor is disabled: no saved positions, sizes or scale values are applied.
				root.set_meta("ui_screen_id", screen_id)
				if is_instance_valid(background):
								background.set_meta("ui_background_screen", screen_id)
								if not background.has_meta("ui_element_id"):
										background.set_meta("ui_element_id", screen_id + ".background")
								if background is ColorRect and not background.has_meta("ui_background_color_baseline"):
										background.set_meta("ui_background_color_baseline", (background as ColorRect).color)
				apply_screen_style(root, screen_id)

func get_interface_registry(screen_id: String) -> Array:
				var entries: Array = interface_registry.get(screen_id, [])
				return entries

func register_ui_element(control: Control, element_id: String) -> void:
				# Старый редактор интерфейса удалён: остаётся только мета-пометка.
				# Никакие сохранённые позиции, размеры и стили больше не применяются.
				if is_instance_valid(control):
								control.set_meta("ui_element_id", element_id)
func _sync_background_texture_for_control(background: Control) -> void:
				if not is_instance_valid(background):
								return
				var screen_id := str(background.get_meta("ui_element_id", "")).trim_suffix(".background")
				var texture_rect: TextureRect = null
				for child in background.get_children():
								if child is TextureRect and child.has_meta("ui_custom_background") and child.get_meta("ui_custom_background") == screen_id:
										texture_rect = child as TextureRect
										break
				if not is_instance_valid(texture_rect):
								return
				# The image is a child of the background control, so it inherits its geometry
				# and cannot be hidden behind the solid ColorRect fill.
				texture_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				texture_rect.scale = Vector2.ONE
				texture_rect.z_index = 0
				texture_rect.show_behind_parent = false
				texture_rect.visible = background.visible
				if texture_rect.get_index() != background.get_child_count() - 1:
								background.move_child(texture_rect, background.get_child_count() - 1)

func apply_screen_style(root: Node, screen_id: String) -> void:
				if not is_instance_valid(root):
								return
				# The customization panel is intended for menus and editors. Combat cards,
				# stat badges and the battlefield retain their dedicated gameplay palette.
				if screen_id == "battle":
								return
				# Из настроек интерфейса осталось ТОЛЬКО фоновое изображение: шрифты,
				# цвета текста и цвет фона из старых сохранённых настроек больше не
				# применяются — оформление экранов задаётся кодом. Экран без своего
				# изображения показывает стандартный красивый фон (градиент + свет,
				# см. UiStyle.add_standard_background).
				var style: Dictionary = get_interface_screen(screen_id)
				var background: Control = _find_screen_background(root, screen_id)
				if is_instance_valid(background):
								background.z_index = -10
								_apply_background_image(root, screen_id, str(style.get("background_image", "")))

func _find_screen_background(root: Node, screen_id: String) -> Control:
				for child in root.get_children():
								if child is Control and child.has_meta("ui_background_screen") and child.get_meta("ui_background_screen") == screen_id:
										return child
				return null

func _apply_background_image(root: Node, screen_id: String, image_path: String) -> void:
				var background := _find_screen_background(root, screen_id)
				if not is_instance_valid(background):
								return

				var texture_rect: TextureRect = null
				for child in background.get_children():
								if child is TextureRect and child.has_meta("ui_custom_background") and child.get_meta("ui_custom_background") == screen_id:
										texture_rect = child as TextureRect
										break

				if image_path.is_empty():
								if is_instance_valid(texture_rect):
										texture_rect.hide()
								return
				var loaded_texture: Texture2D = null
				if ResourceLoader.exists(image_path):
								# v148: мипмапы крупного фона экрана (паттерн v146, отзыв №3).
								loaded_texture = CardDatabase.texture_with_mipmaps(load(image_path) as Texture2D)
				else:
								var resolved_path := image_path
								if image_path.begins_with("gamedata://"):
										resolved_path = get_game_data_path(image_path.trim_prefix("gamedata://"))
								elif image_path.begins_with("user://"):
										var migrated_path := get_game_data_path(image_path.trim_prefix("user://"))
										resolved_path = migrated_path if FileAccess.file_exists(migrated_path) else ProjectSettings.globalize_path(image_path)
								if resolved_path.is_absolute_path() and FileAccess.file_exists(resolved_path):
										var image := Image.new()
										if image.load(resolved_path) == OK:
												# v148: мипмапы крупного фона экрана — до создания текстуры.
												CardDatabase.apply_mipmaps_if_large(image)
												loaded_texture = ImageTexture.create_from_image(image)
				if not is_instance_valid(loaded_texture):
								if is_instance_valid(texture_rect):
										texture_rect.hide()
								push_warning("Не удалось загрузить изображение фона: %s" % image_path)
								return

				if not is_instance_valid(texture_rect):
								texture_rect = TextureRect.new()
								texture_rect.name = "CustomInterfaceBackground"
								texture_rect.set_meta("ui_custom_background", screen_id)
								texture_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
								texture_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
								texture_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
								texture_rect.z_index = 0
								background.add_child(texture_rect)

				# v148: фильтр мипмап-выборки для фонового рисунка экрана (как у
				# обложек карт в v146): уменьшение крупной картинки плавное.
				texture_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				texture_rect.texture = loaded_texture
				texture_rect.show()
				_sync_background_texture_for_control(background)

func get_main_font() -> Font:
				if is_instance_valid(_main_font):
								return _main_font
				if ResourceLoader.exists(MAIN_FONT_PATH):
								_main_font = load(MAIN_FONT_PATH) as Font
				return _main_font

func _apply_main_font_to_theme(theme: Theme) -> void:
				var font := get_main_font()
				if font != null:
								theme.default_font = font
								theme.default_font_size = 16

# Creates a reusable nine-patch surface with vertical or horizontal metallic reflection,
# darker lower edge and a separately shaded metallic frame.

func make_metallic_stylebox(fill_color: Color, frame_color: Color, frame_width: int = 2, corner_radius: int = 8, content_padding: int = 5, horizontal: bool = false, _metallic_mode: int = 0, shine_boost: float = 1.0) -> StyleBox:
				# v42: металлический блик НЕОТКЛЮЧАЕМ для ВСЕХ цветовых схем, включая
				# чёрно-белые и сохранённые игроком. Аргумент metallic_mode (0/1/2 из
				# старого редактора) больше не отключает металл и оставлен только для
				# совместимости вызовов; «плоские» правила v38/v40 убраны.
				# v83: shine_boost > 1 усиливает блик — используется золотой и
				# серебряной схемами карт, чтобы металл читался ярче.
				var safe_width: int = clampi(frame_width, 1, 8)
				var safe_radius: int = clampi(corner_radius, 2, 22)
				var safe_boost: float = clampf(shine_boost, 0.35, 2.2)
				# v147: ключ расширен content_padding и служит кэшем ГОТОВОГО StyleBox:
				# create_tween-подобные пересоздания боксов на каждый update_stats карт
				# ушли — бокс собирается один раз на комбинацию параметров.
				var cache_key: String = "%s|%s|%d|%d|%d|%s|%.2f" % [fill_color.to_html(true), frame_color.to_html(true), safe_width, safe_radius, int(content_padding), str(horizontal), safe_boost]
				var cached_style: Variant = _metallic_stylebox_cache.get(cache_key, null)
				if cached_style is StyleBox:
								return cached_style as StyleBox
				var texture: Texture2D = _metallic_texture_cache.get(cache_key) as Texture2D
				if not is_instance_valid(texture):
								texture = _create_metallic_surface_texture(fill_color, frame_color, safe_width, safe_radius, horizontal, safe_boost)
								_metallic_texture_cache[cache_key] = texture
				var style := StyleBoxTexture.new()
				style.texture = texture
				style.draw_center = true
				# Keep the rounded corners and bevel intact while stretching the center.
				var stretch_margin: float = float(safe_radius + safe_width + 1)
				style.texture_margin_left = stretch_margin
				style.texture_margin_right = stretch_margin
				style.texture_margin_top = stretch_margin
				style.texture_margin_bottom = stretch_margin
				style.content_margin_left = content_padding
				style.content_margin_right = content_padding
				style.content_margin_top = content_padding
				style.content_margin_bottom = content_padding
				_metallic_stylebox_cache[cache_key] = style
				return style

func _create_metallic_surface_texture(fill_color: Color, frame_color: Color, frame_width: int, corner_radius: int, horizontal: bool = false, shine_boost: float = 1.0) -> Texture2D:
				const TEXTURE_SIZE: int = 64
				var boost: float = clampf(shine_boost, 0.35, 2.2)
				var image := Image.create(TEXTURE_SIZE, TEXTURE_SIZE, false, Image.FORMAT_RGBA8)
				var center := Vector2(TEXTURE_SIZE * 0.5, TEXTURE_SIZE * 0.5)
				var half := Vector2(TEXTURE_SIZE * 0.5, TEXTURE_SIZE * 0.5)
				var radius: float = float(corner_radius)
				var frame: float = float(frame_width)
				for y in range(TEXTURE_SIZE):
								for x in range(TEXTURE_SIZE):
										# Horizontal stat plates use a subtle diagonal sweep; regular menu
										# buttons retain the vertical metallic direction.
										var axis_value: float = (float(x) * 0.78 + float(y) * 0.22) / float(TEXTURE_SIZE - 1) if horizontal else float(y) / float(TEXTURE_SIZE - 1)
										# v39: металлический блик стал ЗАМЕТНО ДЕЛИКАТНЕЕ — мягкая
										# вертикальная растяжка света вместо яркого «пластика».
										var fill_light: float = lerpf(1.07, 0.82, axis_value)
										var fill_reflection: float
										var frame_light: float = lerpf(1.10, 0.84, axis_value)
										var frame_reflection: float
										if horizontal:
											# v122: ГОРИЗОНТАЛЬНЫЕ панели защит — ОДНА широкая мягкая полоса блика
											# вместо двух узких: узкие полосы читались как «полоски», а не металл
											# (отзыв). Панели защит снова выглядят металлом.
											fill_reflection = boost * 0.115 * exp(-pow((axis_value - 0.34) / 0.21, 2.0))
											frame_reflection = boost * 0.10 * exp(-pow((axis_value - 0.30) / 0.20, 2.0))
										else:
											fill_reflection = boost * (0.16 * exp(-pow((axis_value - 0.17) / 0.105, 2.0)) + 0.045 * exp(-pow((axis_value - 0.50) / 0.12, 2.0)))
											frame_reflection = boost * 0.13 * exp(-pow((axis_value - 0.15) / 0.11, 2.0))
										var point := Vector2(float(x) + 0.5, float(y) + 0.5)
										var q: Vector2 = (point - center).abs() - (half - Vector2(radius, radius))
										var outside := Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0))
										var distance: float = outside.length() + minf(maxf(q.x, q.y), 0.0) - radius
										var coverage: float = clampf(0.5 - distance, 0.0, 1.0)
										if coverage <= 0.0:
												continue
										var is_frame: bool = distance > -frame
										var source: Color = frame_color if is_frame else fill_color
										var light: float = frame_light if is_frame else fill_light
										var reflection: float = frame_reflection if is_frame else fill_reflection
										var reflected := Color(
												clampf(source.r * light, 0.0, 1.0),
												clampf(source.g * light, 0.0, 1.0),
												clampf(source.b * light, 0.0, 1.0),
												source.a
										)
										var highlight_color: Color = source.lerp(Color(1.0, 1.0, 1.0, source.a), 0.42)
										var final_color: Color = reflected.lerp(highlight_color, clampf(reflection, 0.0, 0.6))
										# v39: мягкий контраст блика; на светлых заливках — лёгкий тёмный
										# «мокрый» оттенок, чтобы металл читался без резкости.
										var fill_luminance := source.r * 0.299 + source.g * 0.587 + source.b * 0.114
										var shine_contrast := 1.0 + 0.55 * absf(0.5 - fill_luminance)
										final_color = reflected.lerp(highlight_color, clampf(reflection * shine_contrast, 0.0, 0.5))
										if fill_luminance > 0.62:
												var dark_sheen: float = 0.18 * exp(-pow((axis_value - 0.55) / 0.11, 2.0))
												final_color = final_color.lerp(Color(0.45, 0.47, 0.50, final_color.a), dark_sheen)
										var pixel := Color(final_color.r, final_color.g, final_color.b, source.a * coverage)
										image.set_pixel(x, y, pixel)
				return ImageTexture.create_from_image(image)

# -----------------------------------------------------------------------------
# Стили лицевой стороны карт и рубашка карт.
# Позиции хранятся в логических координатах базовой карты 200x280.
# -----------------------------------------------------------------------------
const DEFAULT_CARD_ELEMENT_LAYOUT := {
				"background": {"position": Vector2(0, 0), "size": Vector2(200, 280), "visible": true, "fill_color": Color(0.025, 0.025, 0.025), "border_color": Color(0.78, 0.62, 0.28), "border_width": 3, "corner_radius": 10},
				"artwork": {"position": Vector2(8, 64), "size": Vector2(56, 82), "visible": true},
				"title": {"position": Vector2(18, 186), "size": Vector2(164, 22), "font_size": 13, "font_path": "", "font_color": Color(0.88, 0.72, 0.38), "visible": true},
				"description": {"position": Vector2(18, 212), "size": Vector2(164, 20), "font_size": 14, "font_path": "", "font_color": Color(0.88, 0.72, 0.38), "visible": true},
				"description_right": {"position": Vector2(126, 190), "size": Vector2(62, 14), "font_size": 8, "font_path": "", "font_color": Color.WHITE, "visible": true},
				"attack": {"position": Vector2(10, 230), "size": Vector2(40, 40), "font_size": 21, "font_path": "", "font_color": Color(0.025, 0.025, 0.025), "visible": true},
				"cost": {"position": Vector2(156, 50), "size": Vector2(34, 34), "font_size": 18, "font_path": "", "font_color": Color(0.025, 0.025, 0.025), "visible": true},
				"def_top": {"position": Vector2(10, 10), "size": Vector2(34, 34), "font_size": 19, "font_path": "", "font_color": Color(0.025, 0.025, 0.025), "visible": true},
				"def_front": {"position": Vector2(10, 230), "size": Vector2(40, 40), "font_size": 19, "font_path": "", "font_color": Color(0.025, 0.025, 0.025), "visible": true},
				"def_back": {"position": Vector2(150, 230), "size": Vector2(40, 40), "font_size": 19, "font_path": "", "font_color": Color(0.025, 0.025, 0.025), "visible": true},
				"hp": {"position": Vector2(150, 230), "size": Vector2(40, 40), "font_size": 20, "font_path": "", "font_color": Color(0.025, 0.025, 0.025), "visible": true},
				"price": {"position": Vector2(56, 10), "size": Vector2(88, 26), "font_size": 15, "font_path": "", "font_color": Color(0.88, 0.72, 0.38), "visible": true},
				"traits": {"position": Vector2(10, 42), "size": Vector2(52, 84), "font_size": 10, "font_path": "", "font_color": Color(0.88, 0.72, 0.38), "visible": true},
				"xp_bar": {"position": Vector2(50, 270), "size": Vector2(100, 2), "visible": true}
}

func load_card_typography() -> void:
				var config := ConfigFile.new()
				if config.load(_game_data_file("card_typography.cfg")) != OK:
								return
				# v20: включённость глобальных шрифтов карт сохраняется в том же файле.
				card_typography_enabled = bool(config.get_value("typography", "enabled", true))
				var saved_settings: Variant = config.get_value("typography", "settings", {})
				if saved_settings is Dictionary:
								for element_id in ["title", "traits", "date"]:
										var saved_value: Variant = saved_settings.get(element_id, {})
										if saved_value is Dictionary:
												var merged: Dictionary = card_typography.get(element_id, {}).duplicate(true)
												merged.merge(saved_value, true)
												card_typography[element_id] = merged

func save_card_typography() -> Error:
				ensure_game_data_directory()
				var config := ConfigFile.new()
				config.set_value("typography", "enabled", card_typography_enabled)
				config.set_value("typography", "settings", card_typography)
				var error := config.save(_game_data_file("card_typography.cfg"))
				if error == OK:
								card_visual_styles_changed.emit()
				else:
								push_error("Не удалось сохранить типографику карт: %s" % error_string(error))
				return error

func set_card_typography_enabled(enabled: bool) -> void:
				# Кнопка в настройках «общие шрифты карт»: выключение полностью
				# отключает действие заданных шрифтов (карты рисуются штатно).
				card_typography_enabled = enabled
				save_card_typography()

func get_card_typography(element_id: String, card_data: CardData = null) -> Dictionary:
				# v146: СВОИ ШРИФТЫ КАРТЫ больше НЕ зависят от глобального выключателя
				# «шрифтов карт» (отзыв №2): раньше при выключенной общей типографии ранний
				# return {} отбрасывал и пер-картовые переопределения — правка шрифта в
				# редакторе «не работала». База (общие настройки) берётся только при
				# включённом глобальном шрифте, переопределения карты применяются ВСЕГДА.
				var safe_id := element_id if element_id in ["title", "traits", "date"] else "title"
				var result: Dictionary = {}
				if card_typography_enabled:
					result = card_typography.get(safe_id, {}).duplicate(true)
				if card_data != null and card_data.typography_override_enabled and card_data.typography_overrides is Dictionary:
					var entry_value: Variant = (card_data.typography_overrides as Dictionary).get(safe_id, {})
					if entry_value is Dictionary:
						var entry: Dictionary = entry_value
						if str(entry.get("font_path", "")).strip_edges() != "":
							result["font_path"] = str(entry.get("font_path"))
						if int(entry.get("font_size", 0)) > 0:
							result["font_size"] = int(entry.get("font_size"))
						if entry.has("bold"):
							result["bold"] = bool(entry.get("bold"))
				return result

func make_typography_font(font_path: String, bold: bool) -> Font:
				var resolved_path := font_path.strip_edges()
				if resolved_path.is_empty():
								return null
				if resolved_path.begins_with("gamedata://"):
								resolved_path = get_game_data_path(resolved_path.trim_prefix("gamedata://"))
				elif resolved_path.begins_with("user://"):
								var migrated_font_path := get_game_data_path(resolved_path.trim_prefix("user://"))
								if FileAccess.file_exists(migrated_font_path):
										resolved_path = migrated_font_path
								else:
										resolved_path = ProjectSettings.globalize_path(resolved_path)
				var cache_key := resolved_path + ("|bold" if bold else "|regular")
				if _typography_font_cache.has(cache_key):
								var cached_font: Variant = _typography_font_cache[cache_key]
								if cached_font is Font:
										return cached_font as Font
								return null
				var source_font: Font = null
				if resolved_path.begins_with("res://") or resolved_path.begins_with("uid://"):
								if ResourceLoader.exists(resolved_path):
										source_font = load(resolved_path) as Font
				else:
								# Файлы шрифтов выбираются через системный диалог и могут лежать вне проекта.
								var font_file := FontFile.new()
								var extension := resolved_path.get_extension().to_lower()
								var font_error := ERR_FILE_UNRECOGNIZED
								if extension in ["ttf", "otf", "ttc", "otc", "woff", "woff2", "pfb", "pfm"]:
										font_error = font_file.load_dynamic_font(resolved_path)
								elif extension in ["fnt", "font"]:
										font_error = font_file.load_bitmap_font(resolved_path)
								if font_error == OK and not font_file.data.is_empty():
										source_font = font_file
				if source_font == null:
								_typography_font_cache[cache_key] = null
								return null
				if not bold:
								_typography_font_cache[cache_key] = source_font
								return source_font
				var variation := FontVariation.new()
				variation.base_font = source_font
				variation.variation_embolden = 0.8
				_typography_font_cache[cache_key] = variation
				return variation

func load_card_visual_styles() -> void:
				var config := ConfigFile.new()
				var config_loaded := config.load(_game_data_file("card_visual_styles.cfg")) == OK
				var saved_layout_version := int(config.get_value("card_style", "layout_version", 0)) if config_loaded else 0
				# v29: цветовая схема карт снова выбирается в настройках; сохранённый
				# вариант читается из файла (неизвестный откатывается к классическому).
				var saved_variant := "classic"
				if config_loaded:
								saved_variant = str(config.get_value("card_style", "design_variant", "classic"))
				# v42: пользовательские схемы карт (id -> словарь цветов). Читаются ДО
				# проверки сохранённой схемы — схема может быть пользовательской.
				custom_card_schemes = {}
				if config_loaded:
								var saved_custom: Variant = config.get_value("custom_schemes", "schemes", {})
								if saved_custom is Dictionary:
										for scheme_key in saved_custom.keys():
												var scheme_value: Variant = saved_custom[scheme_key]
												if scheme_value is Dictionary:
													custom_card_schemes[str(scheme_key)] = scheme_value
				UiStyleScript.set_custom_schemes(custom_card_schemes)
				# v52: правки СТАНДАРТНЫХ схем (id -> словарь цветов).
				builtin_scheme_overrides = {}
				if config_loaded:
						var saved_builtin: Variant = config.get_value("builtin_overrides", "overrides", {})
						if saved_builtin is Dictionary:
								builtin_scheme_overrides = saved_builtin
				UiStyleScript.set_builtin_scheme_overrides(builtin_scheme_overrides)
				# v52: персональные схемы конкретных карт (кабинет, по уровням).
				card_design_overrides = {}
				if config_loaded:
						var saved_overrides: Variant = config.get_value("design_overrides", "overrides", {})
						if saved_overrides is Dictionary:
								card_design_overrides = saved_overrides
				# v52: режим «ПО ФОНУ КАРТ» убран — сохранённый «auto» откатывается к классике.
				if saved_variant == "auto":
						saved_variant = "classic"
				var known_variants: Array = UiStyleScript.CARD_DESIGN_VARIANT_ORDER
				var variant_known: bool = known_variants.has(saved_variant) or custom_card_schemes.has(saved_variant)
				card_design_variant = saved_variant if variant_known else "classic"
				# v33: вид панелей параметров — одна настройка-цикл 0/1/2. Старое
				# логическое «stat_badges_round» мигрирует: true -> круглые (1).
				var saved_mode: Variant = config.get_value("card_style", "stat_badges_mode", -1) if config_loaded else -1
				if int(saved_mode) < 0:
								var legacy_round := bool(config.get_value("card_style", "stat_badges_round", false)) if config_loaded else false
								card_stat_badges_mode = 1 if legacy_round else 0
				else:
								card_stat_badges_mode = clampi(int(saved_mode), 0, 2)
				card_identity_layout = DEFAULT_CARD_IDENTITY_LAYOUT.duplicate(true)
				if config_loaded:
								var saved_identity_layout: Variant = config.get_value("card_style", "identity_layout", DEFAULT_CARD_IDENTITY_LAYOUT)
								if saved_identity_layout is Dictionary:
										card_identity_layout.merge(saved_identity_layout, true)
								card_visual_styles = config.get_value("card_style", "styles", card_visual_styles)
								card_visual_styles["card_back_image"] = str(config.get_value("card_style", "card_back_image", card_visual_styles.get("card_back_image", "")))
								var saved_effect_layout: Variant = config.get_value("card_style", "effect_layout", DEFAULT_CARD_EFFECT_LAYOUT)
								card_effect_layout = DEFAULT_CARD_EFFECT_LAYOUT.duplicate(true)
								if saved_effect_layout is Dictionary:
										for effect_key in ["dirty", "water"]:
												var saved_effect: Variant = saved_effect_layout.get(effect_key, {})
												if saved_effect is Dictionary:
													var merged_effect: Dictionary = card_effect_layout[effect_key]
													merged_effect.merge(saved_effect, true)
													card_effect_layout[effect_key] = merged_effect
				for side in ["player", "enemy"]:
								if not card_visual_styles.has(side):
										card_visual_styles[side] = {"elements": {}}
								var side_style: Dictionary = card_visual_styles[side]
								var saved_elements: Dictionary = side_style.get("elements", {})
								var merged_elements: Dictionary = {}
								for element_id in DEFAULT_CARD_ELEMENT_LAYOUT:
										var element_config: Dictionary = DEFAULT_CARD_ELEMENT_LAYOUT[element_id].duplicate(true)
										if saved_elements.has(element_id):
												element_config.merge(saved_elements[element_id], true)
												# One-time migration: keep user fonts, colors and artwork, but replace
												# old geometry with the shared player/enemy card layout.
												if saved_layout_version < 3:
													for geometry_key in ["position", "size"]:
														element_config[geometry_key] = DEFAULT_CARD_ELEMENT_LAYOUT[element_id].get(geometry_key, element_config.get(geometry_key))
												if saved_layout_version < 6 and element_id in ["title", "description", "description_right", "traits", "xp_bar"]:
													for geometry_key in ["position", "size"]:
														element_config[geometry_key] = DEFAULT_CARD_ELEMENT_LAYOUT[element_id].get(geometry_key, element_config.get(geometry_key))
													if element_id == "description":
														element_config["font_size"] = 14
												if saved_layout_version < 8 and element_id in ["title", "description", "description_right"]:
													for geometry_key in ["position", "size"]:
														element_config[geometry_key] = DEFAULT_CARD_ELEMENT_LAYOUT[element_id].get(geometry_key, element_config.get(geometry_key))
												# Version 9: move the card title down by the same 32 px as the
												# description was moved, without resetting unrelated custom styles.
												if saved_layout_version < 9 and element_id == "title":
													element_config["position"] = DEFAULT_CARD_ELEMENT_LAYOUT["title"]["position"]
												# v42: ЕДИНЫЕ ОТСТУПЫ ПАНЕЛЕЙ ОТ КРАЁВ КАРТЫ (10 px):
												# один раз переносим панели параметров на новые позиции.
												if saved_layout_version < 10 and element_id in ["attack", "def_top", "def_front", "def_back", "hp", "cost"]:
													element_config["position"] = DEFAULT_CARD_ELEMENT_LAYOUT[element_id]["position"]
										merged_elements[element_id] = element_config
								side_style["elements"] = merged_elements
								card_visual_styles[side] = side_style
				_card_visual_style_cache.clear()
				if saved_layout_version < 10:
								config.set_value("card_style", "styles", card_visual_styles)
								config.set_value("card_style", "card_back_image", str(card_visual_styles.get("card_back_image", "")))
								config.set_value("card_style", "layout_version", 10)
								config.save(_game_data_file("card_visual_styles.cfg"))

func save_card_visual_styles(quiet: bool = false) -> Error:
				ensure_game_data_directory()
				_card_visual_style_cache.clear()
				var config := ConfigFile.new()
				config.set_value("card_style", "styles", card_visual_styles)
				config.set_value("card_style", "card_back_image", str(card_visual_styles.get("card_back_image", "")))
				config.set_value("card_style", "design_variant", card_design_variant)
				# v33: новый ключ вида панелей + старый логический (для отката версии).
				config.set_value("card_style", "stat_badges_mode", card_stat_badges_mode)
				config.set_value("card_style", "stat_badges_round", card_stat_badges_mode == 1)
				config.set_value("card_style", "effect_layout", card_effect_layout)
				config.set_value("card_style", "identity_layout", card_identity_layout)
				config.set_value("card_style", "layout_version", 9)
				# v42: пользовательские схемы карт — в тот же файл.
				config.set_value("custom_schemes", "schemes", custom_card_schemes)
				UiStyleScript.set_custom_schemes(custom_card_schemes)
				# v52: правки стандартных схем и персональные схемы карт.
				config.set_value("builtin_overrides", "overrides", builtin_scheme_overrides)
				UiStyleScript.set_builtin_scheme_overrides(builtin_scheme_overrides)
				config.set_value("design_overrides", "overrides", card_design_overrides)
				var error := config.save(_game_data_file("card_visual_styles.cfg"))
				if error == OK and not quiet:
								# v148: quiet=True — сохранение БЕЗ глобального сигнала: сигнал
								# перестраивает КАЖДУЮ карту (плитки, торцы, стол — сотни Card,
								# ~2 с на полной коллекции). Слияние при прокачке меняет оформление
								# ТОЛЬКО одной карты — её плитки обновляет точечный
								# card_inventory_changed из upgrade_card_level_with_copy.
								card_visual_styles_changed.emit()
				else:
								push_error("Не удалось сохранить стиль карт: %s" % error_string(error))
				return error

func get_card_visual_style(side: String) -> Dictionary:
				var safe_side := "enemy" if side == "enemy" else "player"
				if _card_visual_style_cache.has(safe_side):
								return _card_visual_style_cache[safe_side]
				var result: Dictionary = {"elements": {}}
				var defaults: Dictionary = DEFAULT_CARD_ELEMENT_LAYOUT.duplicate(true)
				var saved_side: Dictionary = card_visual_styles.get(safe_side, {})
				var saved_elements: Dictionary = saved_side.get("elements", {})
				for element_id in defaults:
								var element_config: Dictionary = defaults[element_id].duplicate(true)
								if saved_elements.has(element_id):
										element_config.merge(saved_elements[element_id], true)
								result.elements[element_id] = element_config
				_card_visual_style_cache[safe_side] = result
				return result


func get_card_back_image_path() -> String:
				return str(card_visual_styles.get("card_back_image", ""))

func get_card_design_variant() -> String:
				return card_design_variant

func set_card_design_variant(variant_id: String) -> Error:
				# v29: схема карт снова выбирается в настройках; неизвестные значения
				# откатываются к классическому варианту. v42: разрешены и пользовательские
				# схемы (id начинается с «custom_»).
				var known_variants: Array = UiStyleScript.CARD_DESIGN_VARIANT_ORDER
				var variant_id_str := str(variant_id)
				var variant_valid: bool = known_variants.has(variant_id_str) or custom_card_schemes.has(variant_id_str)
				card_design_variant = variant_id_str if variant_valid else "classic"
				return save_card_visual_styles()

# --- v52: ГЛАВНАЯ КОПИЯ КАРТЫ ------------------------------------------------

func get_main_copy_uid(card: CardData) -> int:
				# Явно выбранная главная копия (0 — не выбрана, главная вычисляется по-старому).
				if card == null:
								return 0
				return maxi(0, int(card_main_copies.get(card.get_progress_key(), 0)))

func set_main_copy_uid(card: CardData, copy_uid: int) -> void:
				# Назначает главную копию. uid <= 0 — сброс на автоматический выбор
				# (старший уровень). Главная копия определяет уровень карты для боя.
				if card == null:
								return
				var key := card.get_progress_key()
				var safe_uid := maxi(0, int(copy_uid))
				if safe_uid > 0 and get_card_copy_record(card, safe_uid).is_empty():
								return  # несуществующий uid игнорируется
				if safe_uid > 0:
								card_main_copies[key] = safe_uid
				else:
								card_main_copies.erase(key)
				save_player_profile()
				card_main_copy_changed.emit(key)

# --- v56: УРОВЕНЬ КОПИИ КАРТЫ В КОЛОДЕ (пикер миссии) ------------------------

func get_deck_card_level_override(card: CardData) -> int:
	# Какой копией карты идти в бой (0 — обычный порядок: главная копия).
	if card == null:
		return 0
	return clampi(int(deck_card_level_overrides.get(card.get_progress_key(), 0)), 0, 3)

func set_deck_card_level_override(progress_key: String, level: int) -> void:
	# level <= 0 — сброс на главную копию.
	var safe_key := str(progress_key).strip_edges()
	if safe_key.is_empty():
		return
	var safe_level := clampi(int(level), 0, 3)
	if safe_level <= 0:
		deck_card_level_overrides.erase(safe_key)
	else:
		deck_card_level_overrides[safe_key] = safe_level

func clear_deck_card_level_overrides() -> void:
	deck_card_level_overrides.clear()


# --- v57: КОПИЯ КАРТЫ В КОЛОДЕ ПО UID (пикер миссии) -------------------------

var deck_card_copy_uids: Dictionary = {}

func get_deck_card_copy_uid(card: CardData) -> int:
	# Какая КОНКРЕТНАЯ копия карты идёт в бой (0 — обычный порядок: главная).
	# v146: ЗАБЕГ БЕРЁТ КОПИЮ ВМЕСТО ГЛАВНОЙ КАРТЫ (отзыв №1): пока идёт забег,
	# сначала проверяется его override (run["deck_copy_uids"] — Casino._start_run
	# назначает ЗАПАСНУЮ копию каждой карте, у которой есть неглавная копия).
	# v160: (1) копия забега, СЛАБЕЕ главной по уровню, в бой НЕ идёт — прокачанная
	# главная копия не появляется в бою «1-м уровнем» (лечит и забеги, начатые
	# ДО v160: старые uid лежат в run["deck_copy_uids"]); (2) override пикера
	# миссий действует только ВНЕ забега — выбор копии в пикере про МИССИЮ,
	# к колоде забега он отношения не имеет.
	if card == null:
		return 0
	var run_dict: Variant = casino_run
	if run_dict is Dictionary and not (run_dict as Dictionary).is_empty():
		var run_overrides: Variant = (run_dict as Dictionary).get("deck_copy_uids", {})
		if run_overrides is Dictionary:
			var run_uid := maxi(0, int((run_overrides as Dictionary).get(card.get_progress_key(), 0)))
			if run_uid > 0:
				# v161: ЯВНЫЙ выбор копии в ПКМ-меню забега (run["deck_copy_picked"])
				# — в бой идёт выбранная копия ЛЮБОГО уровня (как выбор копии
				# перед обычной битвой); автозапасная — по-прежнему «не хуже главной».
				var picked_keys: Variant = (run_dict as Dictionary).get("deck_copy_picked", {})
				if picked_keys is Dictionary and (picked_keys as Dictionary).has(card.get_progress_key()):
					return run_uid
				if _run_copy_not_worse_than_main(card, run_uid):
					return run_uid
			return 0
	return maxi(0, int(deck_card_copy_uids.get(card.get_progress_key(), 0)))

# v160: годится ли копия забега в бой: не слабее ГЛАВНОЙ копии по уровню
# (равная запасная по-прежнему защищает главную, как в v146; СЛАБЕЕ — в бой
# идёт сама главная). Несуществующая запись тоже отклоняется.
func _run_copy_not_worse_than_main(card: CardData, copy_uid: int) -> bool:
	var run_record := get_card_copy_record(card, copy_uid)
	if run_record.is_empty():
		return false
	var main_uid := _main_battle_copy_uid(card)
	if main_uid <= 0 or main_uid == copy_uid:
		return true
	var main_record := get_card_copy_record(card, main_uid)
	if main_record.is_empty():
		return true
	return int(run_record.get("level", 1)) >= int(main_record.get("level", 1))

func set_deck_card_copy_override(progress_key: String, copy_uid: int) -> void:
	# copy_uid <= 0 — сброс на главную копию.
	var safe_key := str(progress_key).strip_edges()
	if safe_key.is_empty():
		return
	var safe_uid := maxi(0, int(copy_uid))
	if safe_uid <= 0:
		deck_card_copy_uids.erase(safe_key)
	else:
		deck_card_copy_uids[safe_key] = safe_uid

func clear_deck_card_copy_overrides() -> void:
	deck_card_copy_uids.clear()


# v146: ЗАПАСНАЯ копия для ЗАБЕГА (отзыв №1): старшая НЕГЛАВНАЯ копия карты
# (uid != главной). 0 — неглавных копий нет, в бой идёт главная как раньше.
# Выбор «лучшего запасного» — по УРОВНЮ: чем выше, тем сильнее карта в забеге.
# v160: запасная берётся, только если она НЕ СЛАБЕЕ главной копии (равная —
# защищает главную, как в v146; слабее — в бой идёт сама ГЛАВНАЯ: карта,
# прокачанная до 3-го уровня, не «откатывается» на запасную 1-го).
func pick_spare_copy_uid(card: CardData) -> int:
	if card == null:
		return 0
	_ensure_level_copies()
	var main_uid := _main_battle_copy_uid(card)
	var main_level := 0
	if main_uid > 0:
		var main_record := get_card_copy_record(card, main_uid)
		if not main_record.is_empty():
			main_level = clampi(int(main_record.get("level", 1)), 1, 3)
	var best_uid := 0
	var best_level := -1
	for rec in get_card_copy_records(card):
		if not (rec is Dictionary):
			continue
		var rec_uid := int((rec as Dictionary).get("uid", 0))
		if rec_uid <= 0 or rec_uid == main_uid:
			continue
		var rec_level := clampi(int((rec as Dictionary).get("level", 1)), 1, 3)
		if rec_level < main_level:
			continue
		if rec_level > best_level:
			best_uid = rec_uid
			best_level = rec_level
	return best_uid

func get_deck_card_battle_level(card: CardData) -> int:
	# Уровень копии, которая идёт в бой: выбранная в пикере копия (по UID),
	# затем уровневая замена (v56), затем уровень ГЛАВНОЙ копии — ПО ОПЫТУ
	# карты (v159: раньше здесь был 0, бой считал его 1-м уровнем, а меню
	# между битвами показывало 3-й — прокачанные карты входили в бой 1-ми).
	if card == null:
		return 0
	var copy_uid := get_deck_card_copy_uid(card)
	if copy_uid > 0:
		var copy_record := get_card_copy_record(card, copy_uid)
		if not copy_record.is_empty():
			return clampi(int(copy_record.get("level", 1)), 1, 3)
		deck_card_copy_uids.erase(card.get_progress_key())
	# v160: уровневая замена пикера миссий — только ВНЕ забега (как и выбор
	# копии): в забеге уровень карты определяют копия забега и ГЛАВНАЯ копия,
	# а не прошлый выбор в пикере миссии.
	var override_level := clampi(int(get_deck_card_level_override(card)), 0, 3)
	if override_level > 0 and casino_run.is_empty():
		return override_level
	return clampi(int(get_card_progress(card).get("level", 1)), 1, 3)

# --- v52: СХЕМА КОНКРЕТНОЙ КАРТЫ (кабинет, по уровням) -----------------------

func _design_override_key(key: String, level: int) -> String:
				return "%s|L%d" % [str(key), clampi(int(level), 1, 3)]

func get_card_design_override(card: CardData, level: int) -> String:
				if card == null:
								return ""
				return str(card_design_overrides.get(_design_override_key(card.get_progress_key(), level), ""))

func set_card_design_override(card: CardData, level: int, variant_id: String) -> Error:
				# Персональная схема карты для уровня (кабинет). Пустой id — сброс.
				if card == null:
								return OK
				var safe_id := str(variant_id).strip_edges()
				if not safe_id.is_empty():
						var known_variants: Array = UiStyleScript.CARD_DESIGN_VARIANT_ORDER
						if not (known_variants.has(safe_id) or custom_card_schemes.has(safe_id)):
								return OK  # неизвестная схема игнорируется
				var override_key := _design_override_key(card.get_progress_key(), level)
				if safe_id.is_empty():
								card_design_overrides.erase(override_key)
				else:
								card_design_overrides[override_key] = safe_id
				return save_card_visual_styles()

# --- v56: СХЕМА КОНКРЕТНОЙ КОПИИ (у каждой копии своё оформление) ------------

func get_card_copy_design_override(card: CardData, copy_uid: int) -> String:
	if card == null or int(copy_uid) <= 0:
		return ""
	return str(get_card_copy_record(card, int(copy_uid)).get("design", "")).strip_edges()

func set_card_copy_design_override(card: CardData, copy_uid: int, variant_id: String) -> Error:
	# Оформление КОНКРЕТНОЙ копии: остальные копии и карта в целом не меняются.
	# Пустой id — сброс на общее оформление.
	if card == null or int(copy_uid) <= 0:
		return OK
	var safe_id := str(variant_id).strip_edges()
	if not safe_id.is_empty():
		var known_variants: Array = UiStyleScript.CARD_DESIGN_VARIANT_ORDER
		if not (known_variants.has(safe_id) or custom_card_schemes.has(safe_id)):
			return OK
	var changed := false
	for rec in get_card_copy_records(card):
		if not (rec is Dictionary):
			continue
		if int((rec as Dictionary).get("uid", 0)) != int(copy_uid):
			continue
		if safe_id.is_empty():
			if (rec as Dictionary).has("design"):
				(rec as Dictionary).erase("design")
				changed = true
		else:
			if str((rec as Dictionary).get("design", "")) != safe_id:
				(rec as Dictionary)["design"] = safe_id
				changed = true
		break
	if changed:
		save_player_profile()
	return OK

# --- v52: ПРАВКА СТАНДАРТНЫХ СХЕМ --------------------------------------------

func set_builtin_scheme_override(scheme_id: String, colors: Dictionary) -> Error:
				var safe_id := str(scheme_id).strip_edges()
				if safe_id.is_empty() or safe_id.begins_with("custom_"):
								return OK
				var stored: Dictionary = {}
				for color_key in colors.keys():
						var value: Variant = colors[color_key]
						if value is Color:
								stored[str(color_key)] = value
				if stored.is_empty():
								builtin_scheme_overrides.erase(safe_id)
				else:
								builtin_scheme_overrides[safe_id] = stored
				return save_card_visual_styles()

func clear_builtin_scheme_override(scheme_id: String) -> Error:
				builtin_scheme_overrides.erase(str(scheme_id).strip_edges())
				return save_card_visual_styles()

# --- v42: СОХРАНЁННЫЕ ИГРОКОМ СХЕМЫ ЦВЕТОВ КАРТ ----------------------------

func save_custom_card_scheme(scheme_id: String, scheme_name: String, colors: Dictionary) -> String:
				# Сохраняет (или перезаписывает) пользовательскую схему. Возвращает
				# фактический id схемы. Хранятся ТОЛЬКО цвета; имя — рядом.
				var safe_id := str(scheme_id).strip_edges()
				if safe_id.is_empty():
								safe_id = "custom_%d_%04d" % [Time.get_unix_time_from_system(), randi() % 10000]
				elif not safe_id.begins_with("custom_"):
								safe_id = "custom_" + safe_id
				var stored: Dictionary = {"name": str(scheme_name).strip_edges().to_upper()}
				if stored["name"].is_empty():
								stored["name"] = safe_id.trim_prefix("custom_").to_upper()
				for color_key in colors.keys():
								var value: Variant = colors[color_key]
								if value is Color:
										stored[str(color_key)] = value
				custom_card_schemes[safe_id] = stored
				UiStyleScript.set_custom_schemes(custom_card_schemes)
				var save_error := save_card_visual_styles()
				if save_error != OK:
								push_error("Не удалось сохранить пользовательскую схему: %s" % error_string(save_error))
				return safe_id

func delete_custom_card_scheme(scheme_id: String) -> void:
				var safe_id := str(scheme_id).strip_edges()
				if custom_card_schemes.has(safe_id):
								custom_card_schemes.erase(safe_id)
								UiStyleScript.set_custom_schemes(custom_card_schemes)
								if card_design_variant == safe_id:
										card_design_variant = "classic"
								save_card_visual_styles()


func get_card_stat_badges_mode() -> int:
				# v33: вид панелей параметров: 0 стандартные / 1 круглые / 2 квадратные.
				return clampi(card_stat_badges_mode, 0, 2)

func set_card_stat_badges_mode(mode: int) -> Error:
				# v33: единая настройка вида панелей (цикл стандартные -> круглые -> квадратные).
				card_stat_badges_mode = clampi(int(mode), 0, 2)
				return save_card_visual_styles()


func get_card_identity_layout() -> Dictionary:
				var result: Dictionary = DEFAULT_CARD_IDENTITY_LAYOUT.duplicate(true)
				result.merge(card_identity_layout, true)
				return result


func get_card_effect_layout(effect_key: String) -> Dictionary:
				var safe_key := "water" if effect_key == "water" else "dirty"
				var result: Dictionary = DEFAULT_CARD_EFFECT_LAYOUT[safe_key].duplicate(true)
				var saved: Variant = card_effect_layout.get(safe_key, {})
				if saved is Dictionary:
								result.merge(saved, true)
				return result

func save_card_effect_layout() -> Error:
				ensure_game_data_directory()
				var config := ConfigFile.new()
				var load_error := config.load(_game_data_file("card_visual_styles.cfg"))
				if load_error != OK and load_error != ERR_FILE_NOT_FOUND:
								push_error("Не удалось прочитать настройки оформления карт: %s" % error_string(load_error))
								return load_error
				config.set_value("card_style", "effect_layout", card_effect_layout)
				var error := config.save(_game_data_file("card_visual_styles.cfg"))
				if error == OK:
								card_effect_layout_changed.emit()
				else:
								push_error("Не удалось сохранить размеры жидких эффектов: %s" % error_string(error))
				return error

# -----------------------------------------------------------------------------
# Баланс игры и сохранение опыта карт.
# -----------------------------------------------------------------------------
func load_game_balance() -> void:
				var config := ConfigFile.new()
				if config.load(_game_data_file("game_balance.cfg")) != OK:
								return
				game_balance["starting_gold"] = maxi(0, int(config.get_value("balance", "starting_gold", game_balance.starting_gold)))
				game_balance["xp_to_level_2"] = maxi(1, int(config.get_value("balance", "xp_to_level_2", game_balance.get("xp_to_level_2", 100))))
				game_balance["xp_to_level_3"] = maxi(int(game_balance["xp_to_level_2"]) + 1, int(config.get_value("balance", "xp_to_level_3", game_balance.get("xp_to_level_3", 300))))
				var saved_rewards: Dictionary = config.get_value("balance", "xp_rewards", {})
				var rewards: Dictionary = game_balance.xp_rewards.duplicate(true)
				rewards.merge(saved_rewards, true)
				for action in rewards.keys():
								rewards[action] = maxi(0, int(rewards[action]))
				game_balance["xp_rewards"] = rewards
				var saved_combat: Dictionary = config.get_value("balance", "combat", {})
				var combat: Dictionary = game_balance.get("combat", {}).duplicate(true)
				combat.merge(saved_combat, true)
				game_balance["combat"] = combat

func save_game_balance() -> Error:
				ensure_game_data_directory()
				var config := ConfigFile.new()
				config.set_value("balance", "starting_gold", maxi(0, int(game_balance.get("starting_gold", 50))))
				config.set_value("balance", "xp_to_level_2", maxi(1, int(game_balance.get("xp_to_level_2", 100))))
				config.set_value("balance", "xp_to_level_3", maxi(int(game_balance.get("xp_to_level_2", 100)) + 1, int(game_balance.get("xp_to_level_3", 300))))
				config.set_value("balance", "xp_rewards", game_balance.get("xp_rewards", {}))
				config.set_value("balance", "combat", game_balance.get("combat", {}))
				var error := config.save(_game_data_file("game_balance.cfg"))
				if error == OK:
								game_balance_changed.emit()
				else:
								push_error("Не удалось сохранить баланс игры: %s" % error_string(error))
				return error

func get_combat_balance(key: String, fallback: float = 1.0) -> float:
				var combat: Dictionary = game_balance.get("combat", {})
				return float(combat.get(key, fallback))

func get_xp_reward(action: String) -> int:
				var rewards: Dictionary = game_balance.get("xp_rewards", {})
				return maxi(0, int(rewards.get(action, 0)))

# v179: ШКАЛА СТАТОВ v179 (действует вместо «±5% индивидуальности» v131):
# карты игрока нормализованы по БЮДЖЕТУ (атака 13–18, зоны 44–66; см. константы
# CARD_BUDGET_* и apply_card_balance), сырые .tres переписаны под ту же шкалу
# скриптом rebalance_cards.py — редактор и бой показывают одни числа. Карты
# врагов идут в бой СЫРЫМИ (формула врагов не применяет) и переписаны под новую
# силу игрока: мелкие 15–20 HP, средние 40, тяжёлые 55, танки 70–90.
# v129: НОВАЯ БАЗА БАЛАНСА КАРТ — ребаланс всех карт сразу, КОДОМ (файлы .tres
# не трогаются: новые карты пользователя автоматически попадают под формулу).
# Статы карты пересчитываются из её СЫРЫХ значений уровня с учётом:
# 1) РЕДКОСТИ: обычная (rarity 0) чуть слабее, редкая (1) — база, золотая (2)
#    чуть сильнее; разброс небольшой, обычными картами тоже можно играть.
# 2) СКРЫТЫХ ПЕРКОВ: teen/petite → повышенная атака и пониженная защита;
#    curvy/milf → наоборот. Эффекты НЕ суммируются: teen+petite дают ОДИН
#    бонус атаки, milf+curvy — ОДИН бонус защиты, наличие обеих сторон —
#    берётся сторона атаки.
# 3) Сжатие разброса: сырые статы (атака 1–99, зоны 0–100) линейно сжимаются
#    в узкий диапазон (атака игрока 6–22 до множителей), сохраняя порядок.
# Ориентир: средняя карта игрока (атака ~15) убивает среднего противника
# (очки ~60–80) за 3–5 ходов. Вызывается из Card.gd (_apply_level_data —
# настройка и смена уровня) и из Battle.gd (активация команды, когда её
# скрытые параметры заменяют собственные). data — боевая копия, source —
# исходная карта с сырьями; level — уровень карты (1–3, тиры учитываются).
# v131: РЕБАЛАНС v131 — средние примерно равны: база от УРОВНЯ (+20% за
# уровень), редкость: обычная −7%, редкая — база, золотая +7% (золотые ВСЕГДА
# сильнее обычных: даже худший золотой 1.07×0.95 > лучшего обычного 0.93×1.05).
# Сырые статы дают лишь ±5% индивидуальности. Скрытые перки — ФИКСИРОВАННЫЕ
# ±17%: teen/petite = атака +17%, защита −17%; curvy/milf — наоборот;
# эффекты НЕ суммируются. Задняя защита, ВПЕРВЫЕ появившаяся на новом
# уровне, равна передней защите ПРОШЛОГО уровня. Цена/энергия — по редкости.
# v131: ЦЕНЫ КАРТ ПО РЕДКОСТИ — один раз нормализуем в памяти все карты базы
# (метка не даёт менять повторно).
# v133: ЦЕНЫ КАРТ — ПО КАЧЕСТВУ: база по редкости (4/7/12) × множитель
# качества карты (сырые статы высшего заданного уровня + БОЕВЫЕ перки):
# заметно лучшая карта той же редкости стоит ДОРОЖЕ, похуже — ДЕШЕВЛЕ.
# «0» = «не продаётся» сохраняется. Считается в памяти при запуске — все
# окна (магазин/коллекция) видят одинаковые цены.
# v179: ШКАЛА СТАТОВ КАРТ ИГРОКА — бюджет в пунктах защиты (атака стоит 3.5 пункта).
# Базовая карта 15/55/55 = 162.5; карта с задней защитой 195 (+20% на третью зону).
# Доля атаки карты (атака против защит) задаёт ТИР атаки 13–18: ±0.02 доли = ±1 атака;
# остаток бюджета делится между зонами. См. apply_card_balance и rebalance_cards.py.
const CARD_ATTACK_WEIGHT := 3.5
const CARD_BUDGET_TWO_ZONES := 162.5
const CARD_BUDGET_THREE_ZONES := 195.0
const CARD_ATTACK_TIER_MIN := 13
const CARD_ATTACK_TIER_MAX := 18
const CARD_ATTACK_TIER_SPREAD := 50.0
const CARD_ZONE_SHARE_FLOOR_TWO := 0.40
const CARD_ZONE_SHARE_FLOOR_THREE := 0.35

const CARD_TRAIT_PRICE_BONUS := {
	int(CardData.CardTrait.DOUBLE_ATTACK): 0.14, int(CardData.CardTrait.TRIPLE_ATTACK): 0.20, int(CardData.CardTrait.PENTA_ATTACK): 0.28,
	int(CardData.CardTrait.BLOCK_2): 0.09, int(CardData.CardTrait.BLOCK_3): 0.13, int(CardData.CardTrait.WET): 0.07,
	int(CardData.CardTrait.AUTO_TARGET): 0.07, int(CardData.CardTrait.RAMPING_DAMAGE): 0.09, int(CardData.CardTrait.HEAL_AS_FLANK): 0.07,
	int(CardData.CardTrait.BUSHES): 0.05, int(CardData.CardTrait.STAN_ALL): 0.12, int(CardData.CardTrait.HARDCORE): 0.09,
	int(CardData.CardTrait.TEAM_PLAYER): 0.05, int(CardData.CardTrait.RAISED_DEFENSE): 0.06, int(CardData.CardTrait.MONSTER): 0.07,
	int(CardData.CardTrait.BOOBY_TRAPS): 0.06, int(CardData.CardTrait.HAS_BACK_DEFENSE): 0.05,
}

func card_quality_price_factor(card_data: CardData) -> float:
	if card_data == null:
		return 1.0
	# статы ВЫСШЕГО заданного уровня (сырьё)
	var tier_level := 1
	if int(card_data.get("level_3_attack")) > 0 or int(card_data.get("level_3_def_front")) > 0 or int(card_data.get("level_3_def_top")) > 0 or int(card_data.get("level_3_def_back")) > 0:
		tier_level = 3
	elif int(card_data.get("level_2_attack")) > 0 or int(card_data.get("level_2_def_front")) > 0 or int(card_data.get("level_2_def_top")) > 0 or int(card_data.get("level_2_def_back")) > 0:
		tier_level = 2
	var tier := card_data.get_level_data(tier_level)
	var raw_power := int(tier.get("attack", card_data.attack)) * 2 + int(tier.get("def_front", card_data.def_front)) + int(tier.get("def_top", card_data.def_top)) + int(tier.get("def_back", card_data.def_back))
	var stat_score := clampf(float(raw_power) / 320.0, 0.0, 1.0)
	var trait_bonus := 0.0
	for trait_value in card_data.card_traits:
		var trait_id := int(trait_value)
		if CARD_TRAIT_PRICE_BONUS.has(trait_id):
			trait_bonus += float(CARD_TRAIT_PRICE_BONUS[trait_id])
	return clampf(1.0 + 0.3 * stat_score + minf(0.45, trait_bonus), 1.0, 1.75)

func normalize_card_prices() -> void:
	for card_data in CardDatabase.get_player_cards(true):
		if card_data == null or card_data.has_meta("price_v131"):
			continue
		card_data.set_meta("price_v131", true)
		var rarity := clampi(int(card_data.rarity), 0, 2)
		if int(card_data.cost) > 0:
			card_data.cost = 2 if rarity >= 2 else 1
		if int(card_data.price) > 0:
			card_data.price = clampi(roundi(float([4, 7, 12][rarity]) * card_quality_price_factor(card_data)), 2, 22)

func apply_card_balance(data: CardData, source: CardData, is_enemy: bool, level: int = 1) -> void:
	if data == null or source == null:
		return
	var rarity := clampi(int(source.rarity), 0, 2)
	var rarity_mult: float = [0.93, 1.0, 1.07][rarity]
	var safe_level := clampi(level, 1, 3)
	var level_mult: float = pow(1.2, float(safe_level - 1))
	# Скрытые перки — «сторона» карты (эффекты не суммируются).
	var trait_attack_side := false
	var trait_defense_side := false
	for trait_value in data.card_traits:
		var trait_id := int(trait_value)
		if trait_id == int(CardData.CardTrait.TEEN) or trait_id == int(CardData.CardTrait.PETITE):
			trait_attack_side = true
		elif trait_id == int(CardData.CardTrait.CURVY) or trait_id == int(CardData.CardTrait.MILF):
			trait_defense_side = true
	if trait_attack_side and trait_defense_side:
		trait_defense_side = false
	var atk_trait_mult: float = 1.17 if trait_attack_side else (0.83 if trait_defense_side else 1.0)
	var def_trait_mult: float = 0.83 if trait_attack_side else (1.17 if trait_defense_side else 1.0)
	var tier: Dictionary = source.get_level_data(safe_level)
	var raw_attack := int(tier.get("attack", source.attack))
	# v179: ветка врага — только дляпредпросмотра с уровнем (Card._apply_level_data для врагов
	# не вызывается: в бой враги ходят с СЫРЫМИ статами .tres, см. шкалу выше).
	if is_enemy:
		data.attack = clampi(roundi((6.0 + 18.0 * clampf((float(raw_attack) - 2.0) / 48.0, 0.0, 1.0)) * rarity_mult * atk_trait_mult), 4, 28)
		var raw_hp := int(tier.get("defense", source.defense))
		var hp_norm := clampf((float(raw_hp) - 5.0) / 95.0, 0.0, 1.0)
		var hp_trait: float = 1.17 if trait_defense_side else (0.83 if trait_attack_side else 1.0)
		data.defense = clampi(roundi((40.0 + 70.0 * hp_norm) * rarity_mult * hp_trait), 25, 130)
		return
	# v179: КАРТА ИГРОКА — СТАТЫ ПО БЮДЖЕТУ. Сырые значения карт базы нормализованы
	# скриптом ребаланса v179 на единую шкалу (базовая карта 15/55/55; «атакующие»
	# 17–18 атаки при 50–52 защитых, «защитные» 13–14 при 57–59; задняя защита —
	# +20% бюджета на три зоны). Формула повторяет ту же нормализацию по ФОРМЕ
	# карты (доля атаки против защит и число зон), поэтому для карт базы то, что
	# видно в редакторе на 1-м уровне у редкой карты без скрытой стороны, равно
	# бою, а новая карта пользователя с любыми сырыми числами попадает на ту же
	# шкалу («99/100/100/100» не сильнее других). Уровень ×1.2 за уровень, редкость
	# ×0.93/1.0/1.07 и скрытая сторона ±17% — как в v131. Карта без статов (нули)
	# получает базовую форму 15/55/55. Пустая зона остаётся пустой.
	var raw_front := int(tier.get("def_front", source.def_front))
	var raw_top := int(tier.get("def_top", source.def_top))
	var raw_back := int(tier.get("def_back", source.def_back))
	var statless := raw_attack <= 0 and raw_front <= 0 and raw_top <= 0 and raw_back <= 0
	var zone_count := 3 if raw_back > 0 else 2
	var budget: float = CARD_BUDGET_THREE_ZONES if zone_count == 3 else CARD_BUDGET_TWO_ZONES
	var raw_zone_sum := raw_front + raw_top + raw_back
	var share_ref := CARD_ATTACK_WEIGHT * 15.0 / budget
	var share := share_ref
	if raw_zone_sum > 0:
		share = float(raw_attack) / maxf(1.0, float(raw_attack) + float(raw_zone_sum) / CARD_ATTACK_WEIGHT)
	var attack_tier := clampi(roundi(15.0 + (share - share_ref) * CARD_ATTACK_TIER_SPREAD), CARD_ATTACK_TIER_MIN, CARD_ATTACK_TIER_MAX)
	data.attack = clampi(roundi(float(attack_tier) * level_mult * rarity_mult * atk_trait_mult), 4, 60)
	# Защиты: бюджет делится между существующими зонами по сырым пропорциям;
	# перекос не сильнее 60/40 (две зоны) или 35/35/30 (три зоны).
	var zone_total := budget - CARD_ATTACK_WEIGHT * float(attack_tier)
	var zone_props: Array[String] = ["def_front", "def_top", "def_back"]
	var zone_raws: Array[int] = [raw_front, raw_top, raw_back]
	var zone_exists: Array[bool] = [raw_front > 0, raw_top > 0, raw_back > 0]
	if statless:
		zone_exists = [true, true, false]
		zone_raws = [1, 1, 0]
		raw_zone_sum = 2
	var floor_share: float = CARD_ZONE_SHARE_FLOOR_THREE if zone_count == 3 else CARD_ZONE_SHARE_FLOOR_TWO
	var weights: Array[float] = [0.0, 0.0, 0.0]
	var weights_sum := 0.0
	for zone_index in range(3):
		if not zone_exists[zone_index]:
			continue
		weights[zone_index] = maxf(floor_share, float(zone_raws[zone_index]) / float(raw_zone_sum))
		weights_sum += weights[zone_index]
	for zone_index in range(3):
		if not zone_exists[zone_index]:
			data.set(zone_props[zone_index], 0)
			continue
		var zone_weight: float = weights[zone_index] / maxf(0.001, weights_sum)
		var zone_value := roundi(zone_total * zone_weight * level_mult * rarity_mult * def_trait_mult)
		data.set(zone_props[zone_index], clampi(zone_value, 20, 150))
	# Цена в энергии и валюте — по редкости и КАЧЕСТВУ (v133); 0 = «не продаётся».
	if int(source.cost) <= 0:
		data.cost = 0
	else:
		data.cost = 2 if rarity >= 2 else 1
	if int(source.price) <= 0:
		data.price = 0
	else:
		data.price = clampi(roundi(float([4, 7, 12][rarity]) * card_quality_price_factor(source)), 2, 22)


func load_card_progress() -> void:
				var config := ConfigFile.new()
				if config.load(_game_data_file("card_progress.cfg")) == OK:
								card_progress = config.get_value("progress", "cards", {})
				else:
								card_progress = {}
				# v16: ключи прогресса тоже переносятся на стандартные database_id
				# (запуск идемпотентный, порядок загрузки профиля/прогресса не важен).
				migrate_card_id_keys()

func save_card_progress() -> Error:
				ensure_game_data_directory()
				var config := ConfigFile.new()
				config.set_value("progress", "cards", card_progress)
				var error := config.save(_game_data_file("card_progress.cfg"))
				if error != OK:
								push_error("Не удалось сохранить опыт карт: %s" % error_string(error))
				return error


# -----------------------------------------------------------------------------
# Профиль игрока: золото и владение картами. Хранится в GameData рядом с игрой.
# -----------------------------------------------------------------------------
func load_player_profile() -> void:
				var config := ConfigFile.new()
				var path := _game_data_file("player_profile.cfg")
				owned_card_ids.clear()
				owned_card_counts.clear()
				card_fragments.clear()
				player_packs.clear()
				survival_save = {}   # v181
				casino_last_run_deck.clear()
				if config.load(path) == OK:
								# Миграция: прежнее «золото» стало B-баксами. Если в профиле ещё
								# нет ключа bbucks — переносим старый баланс «gold» в B-баксы.
								player_bbucks = maxi(0, int(config.get_value("profile", "bbucks", config.get_value("profile", "gold", 0))))
								player_silver = maxi(0, int(config.get_value("profile", "silver", 0)))
								player_gold = maxi(0, int(config.get_value("profile", "gold_coins", 0)))
								player_material = maxi(0, int(config.get_value("profile", "material", 0)))
								# v86: постоянные улучшения забега (уровни обрезаются лимитом).
								casino_meta_upgrades = {"deck_slots": 0, "reroll": 0, "lock": 0, "shop_size": 0}
								var saved_casino_meta: Variant = config.get_value("casino_meta", "upgrades", {})
								if saved_casino_meta is Dictionary:
									for meta_key in (saved_casino_meta as Dictionary).keys():
										var meta_key_str := str(meta_key)
										if not casino_meta_upgrades.has(meta_key_str):
											continue
										casino_meta_upgrades[meta_key_str] = clampi(int((saved_casino_meta as Dictionary)[meta_key]), 0, int(CASINO_META_MAX.get(meta_key_str, 0)))
										# v89: фишки, сданные в сейф в прошлых забегах.
										casino_safe_chips = maxi(0, int(config.get_value("casino_meta", "safe_chips", 0)))
								# v165: прогрессия забега — заработанные за все забеги фишки и
								# читовые уровни ownb (старые сейвы без ключей = чистый старт).
								casino_progression_chips = maxi(0, int(config.get_value("casino_meta", "progression_chips", 0)))
								casino_progression_bonus = maxi(0, int(config.get_value("casino_meta", "progression_bonus", 0)))
								# v171: выход из игры во время забега = завершение забега:
								# отложенные фишки последнего забега зачисляются при загрузке.
								casino_progression_chips += maxi(0, int(config.get_value("casino_meta", "progression_pending", 0)))
								casino_progression_pending = 0
								# v161: последняя использованная колода забега (кнопка
								# «ПОСЛЕДНЯЯ КОЛОДА» на вкладке карт забега).
								var saved_last_run_deck: Variant = config.get_value("casino_meta", "last_run_deck", [])
								if saved_last_run_deck is Array:
									for deck_id_value in (saved_last_run_deck as Array):
										var deck_id_str := str(deck_id_value).strip_edges()
										if not deck_id_str.is_empty():
											casino_last_run_deck.append(deck_id_str)
								# v181: СОХРАНЁННОЕ ВЫЖИВАНИЕ — снимок боя (продолжение с того же хода).
								var saved_survival: Variant = config.get_value("profile", "survival_save", {})
								survival_save = saved_survival if saved_survival is Dictionary else {}
								# v37: уровневые копии (если файл уже сохранён новой версией).
								_level_copies_ready = false
								card_level_copies.clear()
								var saved_level_copies: Variant = config.get_value("profile", "card_level_copies", {})
								if saved_level_copies is Dictionary:
										for card_key in (saved_level_copies as Dictionary).keys():
												var buckets: Variant = (saved_level_copies as Dictionary)[card_key]
												if not (buckets is Dictionary):
													continue
												var clean_buckets: Dictionary = {}
												for level_value in (buckets as Dictionary).keys():
													var bucket_count := maxi(0, int((buckets as Dictionary)[level_value]))
													if bucket_count > 0:
														clean_buckets[clampi(int(str(level_value).to_int()), 1, 3)] = bucket_count
												if not clean_buckets.is_empty():
													card_level_copies[str(card_key)] = clean_buckets
													_level_copies_ready = true
								# v42: копии как отдельные объекты (uid/level/xp на копию).
								card_copies.clear()
								var saved_copies: Variant = config.get_value("profile", "card_copies", {})
								if saved_copies is Dictionary:
									for copy_key in (saved_copies as Dictionary).keys():
										var copy_list: Variant = (saved_copies as Dictionary)[copy_key]
										if copy_list is Array:
											card_copies[str(copy_key)] = copy_list
								var saved_counts: Variant = config.get_value("profile", "owned_card_counts", {})
								if saved_counts is Dictionary:
										for card_key in saved_counts.keys():
												var count := maxi(0, int(saved_counts[card_key]))
												if count > 0:
													owned_card_counts[str(card_key)] = count
													owned_card_ids[str(card_key)] = true
								# Migrate profiles from the previous single-copy ownership format.
								var saved_ids: Variant = config.get_value("profile", "owned_card_ids", [])
								if saved_ids is Array:
										for card_id in saved_ids:
												var key := str(card_id)
												if not owned_card_counts.has(key):
													owned_card_counts[key] = 1
													owned_card_ids[key] = true
								var saved_fragments: Variant = config.get_value("profile", "card_fragments", {})
								if saved_fragments is Dictionary:
										for card_key in saved_fragments.keys():
												var count := maxi(0, int(saved_fragments[card_key]))
												if count > 0:
													card_fragments[str(card_key)] = count
								var saved_packs: Variant = config.get_value("profile", "card_packs", {})
								if saved_packs is Dictionary:
										for pack_rarity in saved_packs.keys():
												var pack_count := maxi(0, int(saved_packs[pack_rarity]))
												if pack_count > 0:
													player_packs[str(clampi(int(str(pack_rarity).to_int()), 0, 2))] = pack_count
				else:
								player_bbucks = 0
								player_silver = 0
								player_gold = 0
								player_material = 0
								owned_card_ids.clear()
								owned_card_counts.clear()
								card_level_copies.clear()
								card_copies.clear()
								_level_copies_ready = false
								card_fragments.clear()
								player_packs.clear()
				# v16: прежний блок СТИРАЛ владение стартовыми картами (base:player_shield,
				# base:player_bush_guard) при каждой загрузке профиля. Настоящие карты с теми
				# же database_id (Lily_Rader — player_shield, Brandi_Love — player_bush_guard)
				# теряли копии при каждом запуске игры — «проблемная карта, которая
				# пропадает». Стирание убрано; ключи переносятся на стандартные id
				# (см. CardDatabase.LEGACY_CARD_ID_REMAP) — владение больше не теряется.
				migrate_card_id_keys()
				# v37: если сохранённых уровневых копий не было — миграция старого
				# плоского счётчика происходит ЛЕНИВО при первом обращении (после
				# загрузки card_progress, чтобы копии легли на ТЕКУЩИЙ уровень карты).
				save_player_profile()

func migrate_card_id_keys() -> void:
				# v16: перенос ключей владения/фрагментов/прогресса со старых database_id
				# на стандартные (например, base:player_bush_guard -> base:custom_Brandi_Love).
				# Идемпотентно: запускается после загрузки профиля и прогресса; целевой
				# ключ никогда не перезаписывается существующим значением.
				var remap_table: Dictionary = CardDatabase.LEGACY_CARD_ID_REMAP if CardDatabase != null else {}
				if remap_table.is_empty():
								return
				# ВАЖНО: профиль и прогресс сохраняются РАЗДЕЛЬНО и только если их
				# ключи реально менялись. Функция вызывается и из load_player_profile
				# (когда card_progress ещё не загружен), и из load_card_progress —
				# сохранение пустого прогресса стёрло бы card_progress.cfg.
				var profile_changed := false
				profile_changed = _migrate_key_dictionary(owned_card_counts, remap_table) or profile_changed
				profile_changed = _migrate_key_dictionary(owned_card_ids, remap_table) or profile_changed
				profile_changed = _migrate_key_dictionary(card_fragments, remap_table) or profile_changed
				profile_changed = _migrate_key_dictionary(card_level_copies, remap_table) or profile_changed
				profile_changed = _migrate_key_dictionary(card_copies, remap_table) or profile_changed
				var progress_changed := _migrate_key_dictionary(card_progress, remap_table)
				if profile_changed:
								save_player_profile()
				if progress_changed:
								save_card_progress()

func _migrate_key_dictionary(source: Dictionary, remap_table: Dictionary) -> bool:
				# Переименовывает ключи вида "base:<старый_id>" в "base:<новый_id>".
				var moved: Array = []
				for key in source.keys():
								var key_text := str(key)
								if not key_text.begins_with("base:"):
										continue
								var raw_id := key_text.substr(5)
								if not remap_table.has(raw_id):
										continue
								var new_key := "base:" + str(remap_table[raw_id])
								if source.has(new_key):
										continue
								moved.append([key_text, new_key])
				if moved.is_empty():
								return false
				for pair in moved:
								source[pair[1]] = source[pair[0]]
								source.erase(pair[0])
				return true

func save_player_profile() -> Error:
				ensure_game_data_directory()
				# v37: плоский счётчик копий синхронизируется с уровневыми бакетами
				# (старые читатели профиля продолжают видеть общее количество).
				_sync_owned_counts_from_buckets()
				var config := ConfigFile.new()
				config.set_value("profile", "bbucks", maxi(0, player_bbucks))
				config.set_value("profile", "silver", maxi(0, player_silver))
				config.set_value("profile", "gold_coins", maxi(0, player_gold))
				config.set_value("profile", "material", maxi(0, player_material))
				var ids: Array[String] = []
				for card_id in owned_card_counts.keys():
								var count := maxi(0, int(owned_card_counts[card_id]))
								if count > 0:
										ids.append(str(card_id))
				ids.sort()
				config.set_value("profile", "owned_card_ids", ids)
				config.set_value("profile", "owned_card_counts", owned_card_counts)
				config.set_value("profile", "card_level_copies", card_level_copies)
				config.set_value("profile", "card_copies", card_copies)
				config.set_value("profile", "card_fragments", card_fragments)
				config.set_value("profile", "card_packs", player_packs)
				# v86: постоянные улучшения забега сохраняются в профиле.
				config.set_value("casino_meta", "upgrades", casino_meta_upgrades)
				config.set_value("casino_meta", "safe_chips", casino_safe_chips)
				# v165: прогрессия забега (заработанные фишки + читовые уровни ownb).
				config.set_value("casino_meta", "progression_chips", casino_progression_chips)
				config.set_value("casino_meta", "progression_bonus", casino_progression_bonus)
				# v171: отложенные фишки активного забега — тоже в сейв (зачислятся
				# при следующей загрузке, если забег не завершён через меню).
				config.set_value("casino_meta", "progression_pending", casino_progression_pending)
				# v161: последняя использованная колода забега.
				config.set_value("casino_meta", "last_run_deck", casino_last_run_deck)
				# v181: сохранённое выживание (снимок боя) — вместе с профилем.
				config.set_value("profile", "survival_save", survival_save)
				return config.save(_game_data_file("player_profile.cfg"))

# v189: МОДУЛЬ ОТЛОЖЕННОГО СОХРАНЕНИЯ (Scripts/SaveService.gd): узел создаётся ЛЕНИВО при
# первом запросе и живёт под автозагрузчиком (наследует PROCESS_MODE_ALWAYS — таймер
# идёт и на паузе). Горячий путь (опыт копий) зовёт request_*, редкие операции —
# по-прежнему save_player_profile / save_card_progress сразу.
const SaveServiceScript := preload("res://Scripts/SaveService.gd")
var _save_service_node: Node = null


func _save_service() -> Node:
				if _save_service_node == null or not is_instance_valid(_save_service_node):
					_save_service_node = SaveServiceScript.new()
					add_child(_save_service_node)
				return _save_service_node


# v189: ПРОКСИ к SaveService — сам фасад сохранений (save_player_profile / save_card_progress) не изменился.
func request_save_profile() -> void:
				_save_service().call("request_save_profile")


func request_save_progress() -> void:
				_save_service().call("request_save_progress")


func flush_pending_saves() -> void:
				# v189: принудительный сброс отложенных сохранений (итог боя, результат казино,
				# главное меню, выход из игры). Сервиса ещё нет — ни одного отложенного запроса не было.
				if _save_service_node == null or not is_instance_valid(_save_service_node):
					return
				_save_service_node.call("flush_pending_saves")

func get_owned_card_count(card: CardData) -> int:
				# v37: ОБЩЕЕ количество копий карты по всем уровням.
				if card == null:
								return 0
				_ensure_level_copies()
				var total := _total_copies_for_key(card.get_progress_key())
				if total > 0:
								return total
				return maxi(0, int(owned_card_counts.get(card.get_progress_key(), 0)))

func get_card_copy_count_at(card: CardData, level: int) -> int:
				# v37: копии карты КОНКРЕТНОГО уровня (уровневые сущности раздельны).
				if card == null:
								return 0
				_ensure_level_copies()
				var buckets: Variant = card_level_copies.get(card.get_progress_key(), {})
				if not (buckets is Dictionary):
								return 0
				return maxi(0, int((buckets as Dictionary).get(clampi(level, 1, 3), 0)))

func get_card_display_level(card: CardData) -> int:
				# v37: уровень карты для боя/колоды — самый высокий уровень, копии
				# которого есть у игрока. v52: если игрок ЯВНО выбрал главную копию
				# (кабинет), используется уровень ГЛАВНОЙ копии.
				if card == null:
								return 1
				_ensure_level_copies()
				var main_uid := get_main_copy_uid(card)
				if main_uid > 0:
						var main_record := get_card_copy_record(card, main_uid)
						if not main_record.is_empty():
								return clampi(int(main_record.get("level", 1)), 1, 3)
				var buckets: Variant = card_level_copies.get(card.get_progress_key(), {})
				if buckets is Dictionary:
								for owned_level in [3, 2, 1]:
										if int((buckets as Dictionary).get(owned_level, 0)) > 0:
												return owned_level
				var record: Variant = card_progress.get(card.get_progress_key(), {})
				if record is Dictionary:
								return clampi(int((record as Dictionary).get("level", 1)), 1, 3)
				return 1

func _total_copies_for_key(key: String) -> int:
				var buckets: Variant = card_level_copies.get(str(key), {})
				if not (buckets is Dictionary):
								return 0
				var total := 0
				for level_value in (buckets as Dictionary).keys():
								total += maxi(0, int((buckets as Dictionary)[level_value]))
				return total

func _ensure_level_copies() -> void:
				# v37: миграция старого профиля при первом обращении: копии попадают
				# на ТЕКУЩИЙ уровень карты (раньше уровень у копий был общим).
				if _level_copies_ready:
								return
				_level_copies_ready = true
				card_level_copies.clear()
				for card_key in owned_card_counts.keys():
								var count := maxi(0, int(owned_card_counts[card_key]))
								if count <= 0:
										continue
								var record: Variant = card_progress.get(str(card_key), {})
								var copy_level := 1
								if record is Dictionary:
										copy_level = clampi(int((record as Dictionary).get("level", 1)), 1, 3)
								var buckets: Dictionary = card_level_copies.get(str(card_key), {})
								if not (buckets is Dictionary):
										buckets = {}
								buckets[copy_level] = maxi(0, int(buckets.get(copy_level, 0))) + count
								card_level_copies[str(card_key)] = buckets
# --- v42: КОПИИ КАК ОТДЕЛЬНЫЕ ОБЪЕКТЫ ------------------------------------------
# card_copies[key] — массив записей {"uid", "level", "xp"}: у каждой копии
# СВОЙ уровень и СВОЙ опыт (прокачиваются независимо). card_level_copies —
# зеркало-счётчики по уровням (для старых читателей), xp_by_level в record —
# зеркало опыта «старшей» (первой) копии каждого уровня.


func _reconcile_copy_records(key: String) -> void:
		# Приводит записи копий к уровневым счётчикам: чистка мусора, добавление
		# недостающих копий (первая копия уровня мигрирует опыт из xp_by_level),
		# удаление лишних с конца.
		var buckets: Variant = card_level_copies.get(key, {})
		if not (buckets is Dictionary):
					buckets = {}
		var records: Variant = card_copies.get(key, [])
		var clean: Array = []
		var seen_uids: Dictionary = {}
		if records is Array:
					for rec in records:
						if not (rec is Dictionary):
								continue
						var rec_uid := int((rec as Dictionary).get("uid", 0))
						if rec_uid <= 0 or seen_uids.has(rec_uid):
								continue
						seen_uids[rec_uid] = true
						(rec as Dictionary)["level"] = clampi(int((rec as Dictionary).get("level", 1)), 1, 3)
						(rec as Dictionary)["xp"] = maxi(0, int((rec as Dictionary).get("xp", 0)))
						clean.append(rec)
		var counts := {1: 0, 2: 0, 3: 0}
		for rec in clean:
					var rec_level := clampi(int((rec as Dictionary).get("level", 1)), 1, 3)
					counts[rec_level] = int(counts[rec_level]) + 1
		var xp_mirror: Variant = {}
		var saved_record: Variant = card_progress.get(key, {})
		# v55: раньше пустой ДЕФОЛТ {} проходил проверку «is Dictionary», и строка
		# ниже делала прямой доступ ["xp_by_level"] по карте БЕЗ прогресса —
		# рантайм-ошибка «Invalid access» сыпалась при каждом пересчёте копий.
		if saved_record is Dictionary and (saved_record as Dictionary).has("xp_by_level") and (saved_record as Dictionary).get("xp_by_level", {}) is Dictionary:
					xp_mirror = (saved_record as Dictionary)["xp_by_level"]
		for level in [1, 2, 3]:
					while int(counts[level]) < maxi(0, int((buckets as Dictionary).get(level, 0))):
						var seeded_xp := 0
						if int(counts[level]) == 0 and (xp_mirror is Dictionary):
								seeded_xp = maxi(0, int((xp_mirror as Dictionary).get(level, 0)))
						clean.append({"uid": _next_copy_uid(key, clean), "level": int(level), "xp": seeded_xp})
						counts[level] = int(counts[level]) + 1
		for level in [3, 2, 1]:
					while int(counts[level]) > maxi(0, int((buckets as Dictionary).get(level, 0))):
						for rec_index in range(clean.size() - 1, -1, -1):
							if clampi(int((clean[rec_index] as Dictionary).get("level", 1)), 1, 3) == level:
								clean.remove_at(rec_index)
								counts[level] = int(counts[level]) - 1
								break
		if clean.is_empty():
					card_copies.erase(key)
		else:
					card_copies[key] = clean

func _next_copy_uid(key: String, records: Array) -> int:
		var next_uid := 1
		for rec in records:
					if rec is Dictionary:
						next_uid = maxi(next_uid, int((rec as Dictionary).get("uid", 0)) + 1)
		var saved_records: Variant = card_copies.get(key, [])
		if saved_records is Array:
					for rec in saved_records:
						if rec is Dictionary:
							next_uid = maxi(next_uid, int((rec as Dictionary).get("uid", 0)) + 1)
		return next_uid

func _sync_copies_mirror(card: CardData) -> void:
		# Пересобирает зеркала после изменения копий: уровневые счётчики,
		# плоский счётчик и xp_by_level (опыт «старшей» копии уровня).
		if card == null:
					return
		var key := card.get_progress_key()
		var records: Variant = card_copies.get(key, [])
		var buckets: Dictionary = {}
		var lead_xp: Dictionary = {}
		if records is Array:
					for rec in records:
						if not (rec is Dictionary):
								continue
						var rec_level := clampi(int((rec as Dictionary).get("level", 1)), 1, 3)
						buckets[rec_level] = maxi(0, int(buckets.get(rec_level, 0))) + 1
						if not lead_xp.has(rec_level):
								lead_xp[rec_level] = maxi(0, int((rec as Dictionary).get("xp", 0)))
		if buckets.is_empty():
					card_level_copies.erase(key)
					card_copies.erase(key)
		else:
					card_level_copies[key] = buckets
					card_copies[key] = records
		owned_card_counts[key] = _total_copies_for_key(key)
		if int(owned_card_counts.get(key, 0)) > 0:
					owned_card_ids[key] = true
		else:
					owned_card_counts.erase(key)
					owned_card_ids.erase(key)
		var record: Variant = card_progress.get(key, {})
		var record_dict: Dictionary = (record as Dictionary).duplicate(true) if record is Dictionary else {}
		record_dict["xp_by_level"] = lead_xp
		card_progress[key] = record_dict
		_sync_record_xp_fields(card)

func get_card_copy_records(card: CardData) -> Array:
		if card == null:
					return []
		var key := card.get_progress_key()
		_ensure_level_copies()
		_reconcile_copy_records(key)
		var records: Variant = card_copies.get(key, [])
		return records if records is Array else []

func get_card_copy_record(card: CardData, copy_uid: int) -> Dictionary:
		for rec in get_card_copy_records(card):
					if rec is Dictionary and int((rec as Dictionary).get("uid", 0)) == int(copy_uid):
						return rec
		return {}

func _lowest_xp_copy_uid(card: CardData, target_level: int) -> int:
		# v42: копия УРОВНЯ с наименьшим опытом (бой качает одну копию, а не все).
		var best_uid := 0
		var best_xp := -1
		for rec in get_card_copy_records(card):
					if not (rec is Dictionary):
							continue
					if clampi(int((rec as Dictionary).get("level", 1)), 1, 3) != clampi(int(target_level), 1, 3):
							continue
					var rec_xp := maxi(0, int((rec as Dictionary).get("xp", 0)))
					if best_xp < 0 or rec_xp < best_xp:
							best_xp = rec_xp
							best_uid = int((rec as Dictionary).get("uid", 0))
		return best_uid

func add_copy_xp(card: CardData, copy_uid: int, amount: int = 100) -> Dictionary:
		# v42: опыт КОНКРЕТНОЙ копии (её плитки в кабинете).
		var result := {"gained": 0, "level": 1}
		if card == null or amount <= 0:
					return result
		var key := card.get_progress_key()
		for rec in get_card_copy_records(card):
					if not (rec is Dictionary):
							continue
					if int((rec as Dictionary).get("uid", 0)) != int(copy_uid):
							continue
					(rec as Dictionary)["xp"] = maxi(0, int((rec as Dictionary).get("xp", 0))) + amount
					result["gained"] = amount
					result["level"] = clampi(int((rec as Dictionary).get("level", 1)), 1, 3)
					_sync_copies_mirror(card)
					# v189: горячий путь — опыт копии копится в SaveService и пишется позже (1.5 с / flush).
					request_save_profile()
					request_save_progress()
					card_progress_changed.emit(key, int(result["level"]))
					return result
		return result

func _sync_owned_counts_from_buckets() -> void:
				# v37: плоский счётчик = сумма бакетов (для сохранения и старых читателей).
				if not _level_copies_ready:
								return
				for card_key in owned_card_counts.keys():
								if not card_level_copies.has(str(card_key)):
										continue
								var total := _total_copies_for_key(str(card_key))
								if total > 0:
										owned_card_counts[str(card_key)] = total
								else:
										owned_card_counts.erase(str(card_key))
										owned_card_ids.erase(str(card_key))

func is_card_owned(card: CardData) -> bool:
				return get_owned_card_count(card) > 0

func get_card_fragment_count(card: CardData) -> int:
				if card == null:
								return 0
				return maxi(0, int(card_fragments.get(card.get_progress_key(), 0)))

# v70: ЛИМИТ ОДНОВРЕМЕННЫХ КОПИЙ ОДНОЙ КАРТЫ В ИНВЕНТАРЕ. Запрошенный
# диапазон 5..10, выбрано 7: хватает на максимум прокачки (4 копии до
# 3 уровня) и на запас, и не даёт копить копии бесконечно.
const MAX_CARD_COPIES := 7

func get_card_copy_limit_left(card: CardData) -> int:
		# v70: сколько ещё копий этой карты можно иметь (>= 0).
		if card == null:
					return 0
		return maxi(0, MAX_CARD_COPIES - get_owned_card_count(card))

func add_card_copy(card: CardData, amount: int = 1, level: int = 1) -> void:
		# v37/v42: новая копия — ОТДЕЛЬНЫЙ ОБЪЕКТ со своим уровнем и опытом
		# (по умолчанию уровень 1: покупные и выпавшие из паков карты).
		# v70: ЛИМИТ КОПИЙ. Сверх лимита копия НЕ выдаётся: каждая «лишняя»
		# сразу распадается на 5 фрагментов ЭТОЙ ЖЕ карты (как при разрезании).
		if card == null or amount <= 0:
					return
		var key := card.get_progress_key()
		_ensure_level_copies()
		var copy_level := clampi(level, 1, 3)
		_reconcile_copy_records(key)
		var records: Array = card_copies.get(key, [])
		var granted := mini(get_card_copy_limit_left(card), amount)
		for copy_index in range(granted):
					records.append({"uid": _next_copy_uid(key, records), "level": copy_level, "xp": 0})
		var shredded_extra := maxi(0, amount - granted)
		if shredded_extra > 0:
					add_card_fragments(card, 5 * shredded_extra)
		card_copies[key] = records
		_sync_copies_mirror(card)
		_sync_record_level(card)
		save_player_profile()
		save_card_progress()
		card_inventory_changed.emit(key)

func _sync_record_level(card: CardData) -> void:
				# v37: record["level"] всегда равен уровню «активной» сущности карты
				# (самому высокому уровню с копиями) — бой и колода читают его.
				if card == null:
								return
				var key := card.get_progress_key()
				var record: Variant = card_progress.get(key, {})
				var record_dict: Dictionary = (record as Dictionary).duplicate(true) if record is Dictionary else {}
				record_dict["level"] = get_card_display_level(card)
				card_progress[key] = record_dict

func remove_card_copy(card: CardData, level: int = 0) -> bool:
		# Убирает одну копию карты из коллекции (без материалов) — используется
		# отменой покупок в магазине. v42: копии — отдельные объекты: уходит
		# КОНКРЕТНАЯ копия (уровень>0 — этого уровня; 0 — самая высокая занятая).
		if card == null:
					return false
		var key := card.get_progress_key()
		_ensure_level_copies()
		_reconcile_copy_records(key)
		var records: Array = card_copies.get(key, [])
		var target_level := clampi(int(level), 1, 3) if level > 0 else get_card_display_level(card)
		var remove_index := -1
		for record_index in range(records.size() - 1, -1, -1):
					var rec: Dictionary = records[record_index]
					if clampi(int(rec.get("level", 1)), 1, 3) == target_level:
							remove_index = record_index
							break
		if remove_index < 0:
					return false
		records.remove_at(remove_index)
		_sync_copies_mirror(card)
		_sync_record_level(card)
		save_player_profile()
		card_inventory_changed.emit(key)
		return true

func _remove_card_copy_by_uid(card: CardData, copy_uid: int) -> bool:
		# v44: удалить КОНКРЕТНУЮ копию по uid (жертва опыта и т.п.).
		if card == null:
				return false
		var key := card.get_progress_key()
		_ensure_level_copies()
		_reconcile_copy_records(key)
		var records: Array = card_copies.get(key, [])
		for record_index in range(records.size()):
				var rec: Dictionary = records[record_index]
				if int(rec.get("uid", 0)) == int(copy_uid):
					records.remove_at(record_index)
					card_copies[key] = records
					_sync_copies_mirror(card)
					_sync_record_level(card)
					save_player_profile()
					save_card_progress()
					return true
		return false

func grant_xp_item_to_copy(card: CardData, copy_uid: int) -> Dictionary:
		# v44: предмет «Смотри и учись» переносится НА КАРТУ на столе кабинета:
		# эта копия СРАЗУ получает опыт (CARD_XP_ITEM_SHARE от нормы до
		# следующего уровня её текущего уровня), предмет расходуется.
		var result := {"ok": false, "gained": 0, "level": 1, "reason": ""}
		if card == null:
				result["reason"] = "card_missing"
				return result
		if get_card_modifier_item_count("xp") <= 0:
				result["reason"] = "no_item"
				return result
		if card.defense > 0:
				result["reason"] = "hp_card"
				return result
		var safe_uid := int(copy_uid)
		if safe_uid <= 0:
				# v44: uid не указан — опыт получает копия с наименьшим опытом.
				safe_uid = _lowest_xp_copy_uid(card, get_card_display_level(card))
		var rec := get_card_copy_record(card, safe_uid)
		if rec.is_empty():
				result["reason"] = "copy_missing"
				return result
		var copy_level := clampi(int(rec.get("level", 1)), 1, 3)
		if copy_level >= 3:
				result["reason"] = "max_level"
				return result
		var threshold := maxi(1, int(_card_progress_at_level(card, copy_level).get("next_level_xp", 100)))
		var gain := maxi(10, roundi(float(threshold) * CARD_XP_ITEM_SHARE))
		var add_result := add_copy_xp(card, safe_uid, gain)
		card_modifier_items["xp"] = maxi(0, get_card_modifier_item_count("xp") - 1)
		save_card_modifiers_config()
		result["ok"] = true
		result["gained"] = int(add_result.get("gained", 0))
		result["level"] = int(add_result.get("level", copy_level))
		play_card_modifier_apply_sound("xp", "attack")
		return result

func get_card_copy_progress(card: CardData, copy_uid: int) -> Dictionary:
				# v44: прогресс КОНКРЕТНОЙ копии (уровень, опыт, норма следующего уровня).
				# Нужен плиткам копий в кабинете — чтобы опыт копий не «сливался» в общий.
				var result := {"xp": 0, "level": 1, "current_level_xp": 0, "next_level_xp": 1, "progress": 0.0, "can_upgrade": false}
				if card == null:
						return result
				var rec := get_card_copy_record(card, copy_uid)
				if rec.is_empty():
						return result
				var level := clampi(int(rec.get("level", 1)), 1, 3)
				var xp := maxi(0, int(rec.get("xp", 0)))
				var threshold := maxi(1, int(_card_progress_at_level(card, level).get("next_level_xp", 1)))
				result["xp"] = xp
				result["level"] = level
				result["current_level_xp"] = xp
				result["next_level_xp"] = threshold
				result["progress"] = 1.0 if level >= 3 else clampf(float(xp) / float(threshold), 0.0, 1.0)
				result["can_upgrade"] = level < 3 and xp >= threshold
				return result

func preview_sacrifice_experience(card: CardData, kept_uid: int, sacrificed_uid: int) -> Dictionary:
		# v44: ПРЕДПРОСМОТР жертвы (наведение на оставляемую копию): сколько
		# опыта будет у копии после жертвы и как заполнится её индикатор опыта.
		var result := {"ok": false, "xp": 0, "next_level_xp": 1, "level": 1, "progress": 0.0}
		if card == null:
				return result
		var kept := get_card_copy_record(card, kept_uid)
		var lost := get_card_copy_record(card, sacrificed_uid)
		if kept.is_empty() or lost.is_empty():
				return result
		var level := clampi(int(kept.get("level", 1)), 1, 3)
		var threshold := maxi(1, int(_card_progress_at_level(card, level).get("next_level_xp", 1)))
		var xp := maxi(0, int(kept.get("xp", 0))) + maxi(0, int(lost.get("xp", 0)))
		result["ok"] = true
		result["xp"] = xp
		result["level"] = level
		result["next_level_xp"] = threshold
		result["progress"] = clampf(float(xp) / float(threshold), 0.0, 1.0)
		return result

func sacrifice_card_copy_for_experience(card: CardData, kept_uid: int, sacrificed_uid: int) -> Dictionary:
		# v44: ЖЕРТВА ОПЫТА на столе кабинета: уничтоженная копия отдаёт ВЕСЬ
		# накопленный опыт оставшейся копии той же карты и исчезает.
		var result := {"ok": false, "reason": "", "gained": 0, "kept_level": 1, "kept_xp": 0}
		if card == null:
				result["reason"] = "card_missing"
				return result
		if int(kept_uid) <= 0 or int(sacrificed_uid) <= 0 or int(kept_uid) == int(sacrificed_uid):
				result["reason"] = "bad_uids"
				return result
		var kept := get_card_copy_record(card, kept_uid)
		var lost := get_card_copy_record(card, sacrificed_uid)
		if kept.is_empty() or lost.is_empty():
				result["reason"] = "copy_missing"
				return result
		var kept_level := clampi(int(kept.get("level", 1)), 1, 3)
		# v61: ЖЕРТВА РАЗРЕШЕНА И ДЛЯ КАРТ 3-ГО УРОВНЯ. Раньше для копии
		# 3 уровня жертва возвращала «max_level» — а по задумке именно
		# две карты 3 уровня при совмещении дают бонус: одна уничтожается
		# и отдаёт ВЕСЬ свой опыт оставшейся (уровень дальше не растёт,
		# но опыт копии накапливается и виден в кабинете).
		var transferred := maxi(0, int(lost.get("xp", 0)))
		if transferred > 0:
				add_copy_xp(card, kept_uid, transferred)
		if not _remove_card_copy_by_uid(card, sacrificed_uid):
				result["reason"] = "remove_failed"
				return result
		result["ok"] = true
		result["gained"] = transferred
		result["kept_level"] = kept_level
		result["kept_xp"] = int(get_card_copy_record(card, kept_uid).get("xp", 0))
		card_inventory_changed.emit(card.get_progress_key())
		play_card_modifier_apply_sound("xp", "attack")
		return result

func add_card_fragments(card: CardData, amount: int = 1) -> void:
				if card == null or amount <= 0:
								return
				var key := card.get_progress_key()
				card_fragments[key] = maxi(0, int(card_fragments.get(key, 0))) + amount
				save_player_profile()
				card_inventory_changed.emit(key)



func add_player_bbucks(amount: int) -> void:
				player_bbucks = maxi(0, player_bbucks + amount)
				save_player_profile()

func set_player_bbucks(amount: int) -> void:
				player_bbucks = maxi(0, amount)
				save_player_profile()

func add_player_silver(amount: int) -> void:
				player_silver = maxi(0, player_silver + amount)
				save_player_profile()

func set_player_silver(amount: int) -> void:
				player_silver = maxi(0, amount)
				save_player_profile()

func add_player_gold(amount: int) -> void:
				# «Золото» — валюта золотых карт (не путать с прежним общим золотом,
				# которое теперь называется B-баксы).
				player_gold = maxi(0, player_gold + amount)
				save_player_profile()

func set_player_gold(amount: int) -> void:
				player_gold = maxi(0, amount)
				save_player_profile()

func get_card_sale_currency_kind(card: CardData) -> String:
				# Серебряные карты продаются за серебро, золотые — за золото, обычные —
				# за B-баксы (симметрично покупке в магазине).
				if card == null:
								return "bbucks"
				match clampi(card.rarity, 0, 2):
								1:
										return "silver"
								2:
										return "gold"
								_:
										return "bbucks"

func sell_card_for_currency(card: CardData, level: int = 0) -> int:
				# Продажа одной копии карты: половина цены в валюте редкости карты.
				# v37: списывается копия активного уровня (или указанного уровнем).
				if card == null:
								return 0
				if not remove_card_copy(card, level):
								return 0
				var payout := maxi(1, roundi(float(maxi(0, card.price)) * 0.5))
				match get_card_sale_currency_kind(card):
								"silver":
										player_silver += payout
								"gold":
										player_gold += payout
								_:
										player_bbucks += payout
				save_player_profile()
				return payout

func exchange_bbucks_to_silver(amount: int) -> bool:
				# Обмен B-баксов на серебро: 2 B -> 1 серебро (затраченной валюты
				# вдвое больше, чем полученной).
				var spend := maxi(0, amount)
				if player_bbucks < spend:
								return false
				player_bbucks -= spend
				player_silver += floori(spend / 2.0)
				save_player_profile()
				return true

func exchange_bbucks_to_material(spend: int, receive: int) -> bool:
		# v42: покупка МАТЕРИИ за B-баксы (v58: курс 1 К 1 — 100 B$ -> 100 материи).
		var safe_spend := maxi(0, int(spend))
		var safe_receive := maxi(0, int(receive))
		if safe_spend <= 0 or safe_receive <= 0 or player_bbucks < safe_spend:
					return false
		player_bbucks -= safe_spend
		player_material += safe_receive
		save_player_profile()
		return true

func exchange_silver_to_gold(amount: int) -> bool:
				# Обмен серебра на золото: 2 серебра -> 1 золото (затраченной валюты
				# вдвое больше, чем полученной).
				var spend := maxi(0, amount)
				if player_silver < spend:
								return false
				player_silver -= spend
				player_gold += floori(spend / 2.0)
				save_player_profile()
				return true

func sell_silver_for_bbucks(amount: int) -> bool:
				# v44: ОБРАТНАЯ ПРОДАЖА — серебро возвращается в B-баксы по тому же
				# курсу, что и обмен (2:1): 50 серебра -> 100 B-баксов.
				var spend := maxi(0, amount)
				if player_silver < spend:
						return false
				player_silver -= spend
				player_bbucks += spend * 2
				save_player_profile()
				return true

func sell_gold_for_silver(amount: int) -> bool:
				# v44: обратная продажа золота за серебро по тому же курсу (2:1):
				# 50 золота -> 100 серебра.
				var spend := maxi(0, amount)
				if player_gold < spend:
						return false
				player_gold -= spend
				player_silver += spend * 2
				save_player_profile()
				return true

func sell_material_for_bbucks(amount: int) -> bool:
				# v58: ПРОДАЖА МАТЕРИИ за B-баксы — курс 1 К 1 (магазин: 100 материи
				# -> 100 B-баксов; обратная покупка тоже 1 к 1).
				var spend := maxi(0, amount)
				if player_material < spend:
						return false
				player_material -= spend
				player_bbucks += spend
				save_player_profile()
				return true

# -----------------------------------------------------------------------------
# Паки карт: покупаются в магазине (пак падает в инвентарь), открываются
# в Комнате игрока во вкладке «ОТКРЫТЬ ПАКИ».
# -----------------------------------------------------------------------------
func get_player_pack_count(pack_rarity: int) -> int:
				return maxi(0, int(player_packs.get(str(clampi(pack_rarity, 0, 2)), 0)))

func add_player_pack(pack_rarity: int, amount: int = 1) -> void:
				if amount == 0:
								return
				var key := str(clampi(pack_rarity, 0, 2))
				var count := maxi(0, int(player_packs.get(key, 0))) + amount
				if count > 0:
								player_packs[key] = count
				else:
								player_packs.erase(key)
				save_player_profile()


func consume_player_packs(pack_rarity: int, amount: int) -> int:
				# Списывает СРАЗУ несколько паков (открытие по несколько паков за раз).
				# Возвращает, сколько паков реально списано (0 — нет ни одного).
				var key := str(clampi(pack_rarity, 0, 2))
				var available := maxi(0, int(player_packs.get(key, 0)))
				var consumed := mini(available, clampi(amount, 1, 99))
				if consumed <= 0:
								return 0
				var rest := available - consumed
				if rest > 0:
								player_packs[key] = rest
				else:
								player_packs.erase(key)
				save_player_profile()
				return consumed

func add_player_material(amount: int) -> void:
				player_material = maxi(0, player_material + amount)
				save_player_profile()

func set_player_material(amount: int) -> void:
				player_material = maxi(0, amount)
				save_player_profile()

func get_rarity_name(rarity: int) -> String:
				match clampi(rarity, 0, 2):
								1:
										return LocX.t("silver_2")
								2:
										return LocX.t("gold_2")
								_:
										return LocX.t("common_2")

func get_card_material_cost(card: CardData) -> int:
				if card == null:
								return 150
				return [150, 300, 600][clampi(card.rarity, 0, 2)]

func get_fragment_material_value(card: CardData) -> int:
				if card == null:
								return 25
				return [25, 50, 100][clampi(card.rarity, 0, 2)]

func dismantle_card(card: CardData, level: int = 0) -> bool:
				if card == null:
								return false
				# v37: списывается копия активного уровня (или указанного уровнем).
				if not remove_card_copy(card, level):
								return false
				player_material += roundi(float(get_card_material_cost(card)) * 0.5)
				save_player_profile()
				return true

func dismantle_fragment(card: CardData) -> bool:
				if card == null:
								return false
				var key := card.get_progress_key()
				var count := maxi(0, int(card_fragments.get(key, 0)))
				if count <= 0:
								return false
				if count == 1:
								card_fragments.erase(key)
				else:
								card_fragments[key] = count - 1
				player_material += roundi(float(get_fragment_material_value(card)) * 0.5)
				save_player_profile()
				card_inventory_changed.emit(key)
				return true

func craft_card(card: CardData) -> bool:
				if card == null:
								return false
				var key := card.get_progress_key()
				var shards := maxi(0, int(card_fragments.get(key, 0)))
				var cost := get_card_material_cost(card)
				if shards < 5 or player_material < cost:
								return false
				# v70: лимит копий — сборка сверх лимита запрещена (кабинет
				# показывает «copy_limit_reached»).
				if get_card_copy_limit_left(card) <= 0:
								return false
				card_fragments[key] = shards - 5
				if int(card_fragments[key]) <= 0:
								card_fragments.erase(key)
				player_material -= cost
				add_card_copy(card, 1)
				save_player_profile()
				return true

# v23: фрагмент ЗА ПОРАЖЕНИЕ (прежде был «бонус победы»). Выдаётся, когда
# бой проигран и погибла хотя бы одна карта игрока; карта-владелец
# выбирается из обычных карт игрока, как раньше.

# v74: списать заданное ЧИСЛО осколков карты. Сборка из СМЕСИ осколков
# разных карт списывает каждую стопку отдельно (craft_card умеет только
# «ровно 5 осколков ЭТОЙ карты»).
func spend_card_fragments(card: CardData, amount: int) -> bool:
	if card == null or amount <= 0:
		return false
	var key := card.get_progress_key()
	var shards := maxi(0, int(card_fragments.get(key, 0)))
	if shards < amount:
		return false
	var left := shards - amount
	if left <= 0:
		card_fragments.erase(key)
	else:
		card_fragments[key] = left
	card_inventory_changed.emit(key)
	return true


# v74: случайная карта заданной редкости из каталога — для сборки из
# СМЕСИ осколков разных карт. Пул как у паков: карты игрока без
# командных и без защитных.
func get_random_card_of_rarity(rarity: int) -> CardData:
	var wanted := clampi(int(rarity), 0, 2)
	var pool: Array[CardData] = []
	for card in CardDatabase.get_player_cards(true):
		if card == null or card.is_team_special or card.defense > 0:
			continue
		if clampi(card.rarity, 0, 2) == wanted:
			pool.append(card)
	if pool.is_empty():
		return null
	return pool[randi() % pool.size()]


# v74: сколько УНИВЕРСАЛЬНЫХ фрагментов в инвентаре подходят карте.
func count_universal_fragments_for_card(card: CardData) -> int:
	var total := 0
	for kind in UNIVERSAL_FRAGMENT_KINDS:
		if can_use_universal_fragment(str(kind), card):
			total += maxi(0, get_card_modifier_item_count(str(kind)))
	return total


# v74: списать до amount подходящих универсальных фрагментов (от
# простого к редкому). Возвращает, сколько реально списано.
func consume_universal_fragments_for_card(card: CardData, amount: int) -> int:
	var consumed := 0
	for kind in UNIVERSAL_FRAGMENT_KINDS:
		if consumed >= amount:
			break
		var safe_kind := str(kind)
		while consumed < amount and can_use_universal_fragment(safe_kind, card) and get_card_modifier_item_count(safe_kind) > 0:
			if not consume_universal_fragment(safe_kind):
				break
			consumed += 1
	return consumed


# v74: выдать СОБРАННУЮ карту (случайную или целевую). Материя и лимит
# копий проверяются ДО вызова, осколки списываются отдельно — здесь
# только оплата материи и добавление копии 1 уровня.
func grant_assembled_card(card: CardData) -> void:
	if card == null:
		return
	player_material = maxi(0, player_material - get_card_material_cost(card))
	add_card_copy(card, 1)
	save_player_profile()


# v23: фрагмент ЗА ПОРАЖЕНИЕ (прежде был «бонус победы»). Выдаётся, когда
# бой проигран и погибла хотя бы одна карта игрока; карта-владелец
# выбирается из обычных карт игрока, как раньше.
func award_defeat_fragment() -> Dictionary:
				var cards: Array[CardData] = CardDatabase.get_player_cards(true)
				var eligible: Array[CardData] = []
				for card in cards:
								if card != null and not card.is_team_special and card.defense <= 0:
										eligible.append(card)
				if eligible.is_empty():
								return {"awarded": false}
				var reward_card: CardData = eligible[randi_range(0, eligible.size() - 1)]
				add_card_fragments(reward_card, 1)
				return {"awarded": true, "card": reward_card, "fragments": get_card_fragment_count(reward_card)}

func open_card_pack(pack_rarity: int) -> Array[CardData]:
				var cards: Array[CardData] = CardDatabase.get_player_cards(true)
				var rarity_groups: Array = [[], [], []]
				var eligible: Array[CardData] = []
				for card in cards:
								if card == null or card.is_team_special or card.defense > 0:
										continue
								eligible.append(card)
								rarity_groups[clampi(card.rarity, 0, 2)].append(card)
				var results: Array[CardData] = []
				if eligible.is_empty():
								return results
				var pack_weights: Array[int] = [80, 18, 2]
				match clampi(pack_rarity, 0, 2):
								1:
										pack_weights = [0, 80, 20]
								2:
										pack_weights = [0, 0, 100]
				for _index in range(5):
								var available_rarities: Array[int] = []
								var available_weights: Array[int] = []
								var total_weight := 0
								for rarity_index in range(3):
										if rarity_groups[rarity_index].size() > 0 and pack_weights[rarity_index] > 0:
												available_rarities.append(rarity_index)
												available_weights.append(pack_weights[rarity_index])
												total_weight += pack_weights[rarity_index]
								if available_rarities.is_empty():
										# Пока в каталоге нет карт нужной редкости, временно выдаём любую доступную.
										var fallback_card: CardData = eligible[randi_range(0, eligible.size() - 1)]
										results.append(fallback_card)
										add_card_copy(fallback_card, 1)
										continue
								var roll := randi_range(1, maxi(1, total_weight))
								var selected_rarity := available_rarities[0]
								for rarity_position in range(available_rarities.size()):
										roll -= available_weights[rarity_position]
										if roll <= 0:
												selected_rarity = available_rarities[rarity_position]
												break
								var selected_group: Array = rarity_groups[selected_rarity]
								var selected_card: CardData = selected_group[randi_range(0, selected_group.size() - 1)]
								results.append(selected_card)
								add_card_copy(selected_card, 1)
				return results

# -----------------------------------------------------------------------------
# Измельчитель карт (магазин): крошка целой карты выдаёт фрагменты СЛУЧАЙНЫХ
# карт. Шансы редкости фрагментов — как при открытии паков той же редкости:
# обычная карта -> [80, 18, 2] (в основном обычные, немного серебряных,
# редкий шанс золотой), серебряная -> [0, 80, 20], золотая -> [0, 0, 100].
# -----------------------------------------------------------------------------
const SHRED_RARITY_WEIGHTS: Array[int] = [80, 18, 2]

func roll_shred_fragments(source_card: CardData, amount: int = 5) -> Array[CardData]:
				var cards: Array[CardData] = CardDatabase.get_player_cards(true)
				var rarity_groups: Array = [[], [], []]
				var eligible: Array[CardData] = []
				for card in cards:
								if card == null or card.is_team_special or card.defense > 0:
										continue
								eligible.append(card)
								rarity_groups[clampi(card.rarity, 0, 2)].append(card)
				var results: Array[CardData] = []
				if eligible.is_empty():
								return results
				var weights: Array[int] = [0, 0, 0]
				var source_rarity := clampi(source_card.rarity, 0, 2) if source_card != null else 0
				match source_rarity:
								1:
										weights = [0, 80, 20]
								2:
										weights = [0, 0, 100]
								_:
										weights.assign(SHRED_RARITY_WEIGHTS)
				for _index in range(maxi(0, amount)):
								var available_rarities: Array[int] = []
								var available_weights: Array[int] = []
								var total_weight := 0
								for rarity_index in range(3):
										if rarity_groups[rarity_index].size() > 0 and weights[rarity_index] > 0:
												available_rarities.append(rarity_index)
												available_weights.append(weights[rarity_index])
												total_weight += weights[rarity_index]
								if available_rarities.is_empty():
										# Каталог ещё не заполнен нужными редкостями — выдаём любую доступную.
										results.append(eligible[randi_range(0, eligible.size() - 1)])
										continue
								var roll := randi_range(1, maxi(1, total_weight))
								var selected_rarity := available_rarities[0]
								for rarity_position in range(available_rarities.size()):
										roll -= available_weights[rarity_position]
										if roll <= 0:
												selected_rarity = available_rarities[rarity_position]
												break
								var selected_group: Array = rarity_groups[selected_rarity]
								results.append(selected_group[randi_range(0, selected_group.size() - 1)])
				return results

# --- v67: ОЧЕРЕДЬ ГОТОВЫХ РЕЗУЛЬТАТОВ РАЗДЕЛЕНИЯ (измельчитель) ----------------
# Пока игрок сидит в кабинете, заранее готовятся результаты разделения ПО
# ОДНОМУ НА РЕДКОСТЬ (обычная 0 / серебряная 1 / золотая 2): выпавшие
# фрагменты + фоновая расшифровка их обложек (CardFragmentsFX.start_cover_
# warmup — те же потоки, что в v61/v66). При разделении карты берётся
# ГОТОВЫЙ результат её редкости, и СРАЗУ готовится следующий — очередь
# всегда полная, анимация разрезания стартует без расшифровок.
const SHRED_QUEUE_RARITIES: Array[int] = [0, 1, 2]
var _shred_result_queue: Dictionary = {}

func prime_shred_result_queue() -> void:
				# Заполняет недостающие слоты очереди (вызов: кабинет готов, открытие измельчителя).
				for rarity in SHRED_QUEUE_RARITIES:
						if not _shred_result_queue.has(rarity):
								_refill_shred_result_slot(rarity)

func _refill_shred_result_slot(rarity: int) -> void:
				var slot := clampi(rarity, 0, 2)
				var sample_card := _random_owned_shreddable_card(slot)
				var fragments: Array[CardData] = []
				if sample_card != null:
						fragments = roll_shred_fragments(sample_card, 5)
				_shred_result_queue[slot] = fragments

func _random_owned_shreddable_card(rarity: int) -> CardData:
				var candidates: Array[CardData] = []
				for card in CardDatabase.get_player_cards(true):
						if card == null or card.is_team_special or card.defense > 0:
								continue
						if clampi(card.rarity, 0, 2) != rarity:
								continue
						if get_owned_card_count(card) <= 0:
								continue
						candidates.append(card)
				if candidates.is_empty():
						return null
				return candidates[randi_range(0, candidates.size() - 1)]

func take_shred_result(source_card: CardData) -> Array[CardData]:
				var rarity := clampi(source_card.rarity, 0, 2) if source_card != null else 0
				var fragments: Array[CardData] = []
				if _shred_result_queue.has(rarity):
						var queued: Variant = _shred_result_queue[rarity]
						if queued is Array:
								for fragment_variant in (queued as Array):
										var fragment := fragment_variant as CardData
										if fragment != null:
												fragments.append(fragment)
						if fragments.size() != 5:
								fragments.clear()
				_shred_result_queue.erase(rarity)
				# Готовый результат потрачен — СРАЗУ готовим следующий для этой редкости,
				# чтобы очередь всегда была прогружена («при разделении сразу грузится
				# следующая»).
				call_deferred("_refill_shred_result_slot", rarity)
				if fragments.is_empty():
						# Очередь ещё не успела подготовиться (нет карт такой редкости и т.п.) —
						# обычный бросок, как раньше.
						fragments = roll_shred_fragments(source_card, 5)
				return fragments

func get_shred_queue_fragments() -> Array:
		# v67: все ЗАГОТОВЛЕННЫЕ фрагменты очереди — вызывающий (кабинет,
		# измельчитель) прогревает их обложки через CardFragmentsFX сам.
		var all_fragments: Array = []
		for rarity_key in _shred_result_queue.keys():
				var queued: Variant = _shred_result_queue[rarity_key]
				if queued is Array:
						all_fragments.append_array(queued)
		return all_fragments

# --- v29: МОДИФИКАТОРЫ КАРТ (одноразовые бустеры следующего боя) ---
# v33: в инвентаре модификаторов теперь и УНИВЕРСАЛЬНЫЕ ФРАГМЕНТЫ:
# frag_common — обычный (фрагмент любой ОБЫЧНОЙ карты), frag_silver —
# серебряный (обычной и серебряной), frag_gold — золотой (любой карты).
# v37: состав модификаторов: «усиление задней защиты» (defense_back),
# «усиление передней защиты» (defense_front), «усиление опыта» (xp) и
# УНИВЕРСАЛЬНЫЕ ФРАГМЕНТЫ КАРТ (три уровня: обычные — чёрные, серебряные —
# серебряные, золотые — золотые).
# v44: «усиление атаки» (attack) СНОВА ПРОДАЁТСЯ и накладывается на карту
# (картинка — assets/Pics/Modifiers/attack/icon.png); «усиление опыта»
# переименовано в «Смотри и учись» и теперь накладывается на карту на столе
# кабинета: копия сразу получает опыт. Старые виды «defense»/«buck»
# по-прежнему не продаются (сохранённые предметы мигрируют).
# v133: цены модификаторов — ПО СИЛЕ эффекта (атака дороже, задняя защита дешевле).
const CARD_MODIFIER_COSTS := {"defense_back": 110, "defense_front": 135, "attack": 170, "xp": 160, "frag_common": 50, "frag_silver": 160, "frag_gold": 450}
# v37: цвета уровней универсальных фрагментов — форма фрагмента карты,
# окрашенная в цвет уровня (обычные — чёрный, серебряные — серебро, золотые — золото).
const UNIVERSAL_FRAGMENT_LEVEL_COLORS := {
				"frag_common": Color(0.11, 0.11, 0.13),
				"frag_silver": Color(0.80, 0.85, 0.92),
				"frag_gold": Color(0.95, 0.78, 0.35),
}
const UNIVERSAL_FRAGMENT_KINDS: Array[String] = ["frag_common", "frag_silver", "frag_gold"]
# v37: виды, которые НАКЛАДЫВАЮТСЯ на карту.
# v44: добавлено «attack» — усиление атаки; «xp» стал накладываемым предметом
# «Смотри и учись»: даёт копии карты мгновенный опыт (CARD_XP_ITEM_SHARE от
# нормы до следующего уровня); на следующий бой не сгорает (опыт уже начислен).
const CARD_APPLY_MODIFIER_KINDS: Array[String] = ["defense_back", "defense_front", "attack"]
# v44: доля нормы опыта следующего уровня, которую даёт предмет «Смотри и учись».
const CARD_XP_ITEM_SHARE := 0.5
const CARD_MODIFIER_LIMIT := 5
# v32: боевой буст награды — расходник «усиление опыта», тратится на ЦЕЛЫЙ
# бой при его старте. v37: «валюта ×2» убрана из продажи (состав модификаторов
# сокращён); сохранённые предметы «buck» при загрузке больше не читаются.
const BATTLE_BOOST_KINDS: Array[String] = ["xp"]
var battle_boosts_active: Dictionary = {"xp": false}

func activate_battle_boosts() -> void:
				var changed := false
				for kind in BATTLE_BOOST_KINDS:
								var active := get_card_modifier_item_count(kind) > 0
								if active:
										card_modifier_items[kind] = get_card_modifier_item_count(kind) - 1
										changed = true
								battle_boosts_active[kind] = active
				if changed:
								save_card_modifiers_config()

func is_battle_boost_active(kind: String) -> bool:
				return bool(battle_boosts_active.get(kind, false))

func end_battle_boosts() -> void:
				battle_boosts_active = {"xp": false}

func get_card_modifier_item_count(kind: String) -> int:
				# v32: любые виды из CARD_MODIFIER_COSTS; v33 — и универсальные фрагменты.
				# v37: неизвестный вид возвращает 0 (старая подмена на "defense" убрана).
				var safe_kind := str(kind)
				if not CARD_MODIFIER_COSTS.has(safe_kind):
								return 0
				return maxi(0, int(card_modifier_items.get(safe_kind, 0)))

# --- v41: ЗВУК ПРИМЕНЕНИЯ МОДИФИКАТОРА ИЗ ЕГО ПАПКИ ---------------------------
# У каждого модификатора своя папка assets/Pics/Modifiers/<код>/. В папке
# лежат картинка (icon.png) и, по желанию, ЗВУК ПРИМЕНЕНИЯ — apply.ogg,
# apply.wav или apply.mp3. Если звука в папке нет (или папки нет), функция
# возвращает пустую строку — вызывающий код играет СТАНДАРТНЫЙ звук.
const CARD_MODIFIER_APPLY_SOUND_NAMES: PackedStringArray = ["apply.ogg", "apply.wav", "apply.mp3"]

func get_card_modifier_apply_sound(kind: String) -> String:
				var safe_kind := str(kind).strip_edges()
				if safe_kind.is_empty() or safe_kind.contains("/") or safe_kind.contains("\\") or safe_kind.contains(".."):
								return ""
				var folder_path := "res://assets/Pics/Modifiers/%s" % safe_kind
				if not DirAccess.dir_exists_absolute(folder_path):
								return ""
				for sound_name in CARD_MODIFIER_APPLY_SOUND_NAMES:
								var full_path := folder_path.path_join(str(sound_name))
								if FileAccess.file_exists(full_path) or ResourceLoader.exists(full_path):
										return full_path
				return ""

# v41: звук применения модификатора — из папки модификатора, если он там
# есть; иначе СТАНДАРТНЫЙ звук (standard_key, обычно "defense").
func play_card_modifier_apply_sound(kind: String, standard_key: String = "defense") -> void:
				var custom_path := get_card_modifier_apply_sound(kind)
				if not custom_path.is_empty():
								AudioManager.play_sfx_path(custom_path)
				else:
								AudioManager.play_sfx(standard_key)

# --- v42: ТЕСТОВЫЙ ОПЫТ ПО SHIFT+КЛИК (кабинет игрока) ------------------------
# Shift+ЛКМ по плитке копии начисляет опыт ИМЕННО ЭТОЙ КОПИИ (у каждой копии
# свой xp). Без uid опыт получает копия уровня отображения с наименьшим опытом.
func add_card_test_experience(card: CardData, amount: int = 100, copy_uid: int = 0) -> Dictionary:
	# Shift+ЛКМ по плитке копии начисляет опыт ИМЕННО ЭТОЙ КОПИИ (v42: у
# каждой копии свой xp). Без uid опыт получает копия уровня отображения
# с наименьшим опытом. v56: если копия-получатель набрала максимум —
# опыт делится между всеми копиями поровну.
	if card == null or amount <= 0:
		return {"gained": 0, "level": 1}
	var target_uid := int(copy_uid)
	if target_uid <= 0:
		target_uid = _lowest_xp_copy_uid(card, get_card_display_level(card))
	if target_uid <= 0:
		return {"gained": 0, "level": get_card_display_level(card)}
	var target_rec := get_card_copy_record(card, target_uid)
	if not target_rec.is_empty() and _copy_xp_maxed(card, target_rec):
		return _distribute_card_xp_evenly(card, int(amount))
	return add_copy_xp(card, target_uid, int(amount))

func universal_fragment_max_rarity(kind: String) -> int:
				# v33: наивысшая редкость карты, которую закрывает универсальный фрагмент.
				match str(kind):
								"frag_silver":
										return 1
								"frag_gold":
										return 2
								_:
										return 0

func can_use_universal_fragment(kind: String, card: CardData) -> bool:
				# v33: применим ли универсальный фрагмент к карте этой редкости.
				if card == null or not UNIVERSAL_FRAGMENT_KINDS.has(str(kind)):
								return false
				return clampi(card.rarity, 0, 2) <= universal_fragment_max_rarity(str(kind))

func consume_universal_fragment(kind: String) -> bool:
				# v33: списать ОДИН универсальный фрагмент при сборке карты.
				var safe_kind := str(kind)
				if not UNIVERSAL_FRAGMENT_KINDS.has(safe_kind):
								return false
				if get_card_modifier_item_count(safe_kind) <= 0:
								return false
				card_modifier_items[safe_kind] = get_card_modifier_item_count(safe_kind) - 1
				save_player_profile()
				save_card_modifiers_config()
				return true


func sell_card_fragment(card: CardData) -> int:
				# v38: продать ОДИН фрагмент карты за валюту её редкости
				# (половина «материальной» ценности фрагмента).
				if card == null:
								return 0
				var key := card.get_progress_key()
				var count := maxi(0, int(card_fragments.get(key, 0)))
				if count <= 0:
								return 0
				if count == 1:
								card_fragments.erase(key)
				else:
								card_fragments[key] = count - 1
				var payout := maxi(1, roundi(float(get_fragment_material_value(card)) * 0.5))
				match get_card_sale_currency_kind(card):
								"silver":
										player_silver += payout
								"gold":
										player_gold += payout
								_:
										player_bbucks += payout
				save_player_profile()
				card_inventory_changed.emit(key)
				return payout

func save_card_modifiers_config() -> void:
				ensure_game_data_directory()
				var config := ConfigFile.new()
				config.set_value("modifiers", "items", card_modifier_items)
				config.save(_game_data_file("card_modifiers.cfg"))

func load_card_modifiers_config() -> void:
				var config := ConfigFile.new()
				if config.load(_game_data_file("card_modifiers.cfg")) == OK:
								var saved: Variant = config.get_value("modifiers", "items", {})
								if saved is Dictionary:
										# v32: сохраняются все четыре вида предметов.
										# v33: универсальные фрагменты читаются с сохранением старых
										# значений, если файл ещё не содержит новых ключей.
										# v37: старый общий модификатор «defense» мигрирует: каждая
										# половина нового состава (задняя и передняя защита) получает
										# по одному предмету за каждый старый.
										var loaded_items: Dictionary = {}
										for item_kind in card_modifier_items.keys():
												loaded_items[str(item_kind)] = maxi(0, int((saved as Dictionary).get(str(item_kind), 0)))
										var legacy_defense := maxi(0, int((saved as Dictionary).get("defense", 0)))
										if legacy_defense > 0:
												loaded_items["defense_back"] = maxi(0, int(loaded_items.get("defense_back", 0))) + legacy_defense
												loaded_items["defense_front"] = maxi(0, int(loaded_items.get("defense_front", 0))) + legacy_defense
										card_modifier_items = loaded_items

func get_card_battle_modifiers(card: CardData, copy_uid: int = 0) -> Dictionary:
	# v56: модификаторы — У КОНКРЕТНОЙ КОПИИ (rec["mods"]). copy_uid > 0 — моды
	# этой копии (плитка кабинета); 0 — моды главной копии (в бою дерётся
	# именно она, либо копия выбранного уровня). Старые общие battle_mods
	# карты один раз мигрируют в моды главной копии.
	var empty := {"defense_back": 0, "defense_front": 0, "defense": 0, "attack": 0}
	if card == null:
		return empty.duplicate()
	_migrate_legacy_battle_mods(card)
	var target_uid := int(copy_uid)
	if target_uid <= 0:
		target_uid = _main_battle_copy_uid(card)
	if target_uid <= 0:
		return empty.duplicate()
	var rec := get_card_copy_record(card, target_uid)
	if rec.is_empty():
		return empty.duplicate()
	var mods: Variant = rec.get("mods", {})
	if not (mods is Dictionary):
		return empty.duplicate()
	return {
		"defense_back": clampi(maxi(0, int((mods as Dictionary).get("defense_back", 0))), 0, CARD_MODIFIER_LIMIT),
		"defense_front": clampi(maxi(0, int((mods as Dictionary).get("defense_front", 0))), 0, CARD_MODIFIER_LIMIT),
		"defense": clampi(maxi(0, int((mods as Dictionary).get("defense", 0))), 0, CARD_MODIFIER_LIMIT),
		"attack": clampi(maxi(0, int((mods as Dictionary).get("attack", 0))), 0, CARD_MODIFIER_LIMIT),
	}

func _main_battle_copy_uid(card: CardData) -> int:
	# Главная копия: явно выбранная игроком либо старшая по уровню.
	var main_uid := get_main_copy_uid(card)
	if main_uid > 0 and not get_card_copy_record(card, main_uid).is_empty():
		return main_uid
	var best_uid := 0
	var best_level := 0
	for rec in get_card_copy_records(card):
		if not (rec is Dictionary):
			continue
		var rec_uid := int((rec as Dictionary).get("uid", 0))
		var rec_level := clampi(int((rec as Dictionary).get("level", 1)), 1, 3)
		if rec_uid > 0 and rec_level > best_level:
			best_uid = rec_uid
			best_level = rec_level
	return best_uid

func _migrate_legacy_battle_mods(card: CardData) -> void:
	# Однократный перенос старых ОБЩИХ battle_mods карты в моды главной копии:
	# раньше моды хранились на карте и потому светились на всех копиях сразу.
	var key := card.get_progress_key()
	var record: Variant = card_progress.get(key, {})
	if not (record is Dictionary):
		return
	var legacy: Variant = (record as Dictionary).get("battle_mods", {})
	if not (legacy is Dictionary) or (legacy as Dictionary).is_empty():
		return
	var clean_legacy: Dictionary = (legacy as Dictionary).duplicate(true)
	(record as Dictionary).erase("battle_mods")
	card_progress[key] = record
	var main_uid := _main_battle_copy_uid(card)
	if main_uid <= 0:
		save_card_progress()
		return
	var rec := get_card_copy_record(card, main_uid)
	if rec.is_empty():
		save_card_progress()
		return
	rec["mods"] = clean_legacy
	save_card_progress()
	save_player_profile()

func build_card_info_bbcode(card: CardData, hp: int, top_def: int, front_def: int, back_def: int, cost: int, price_value: int, rarity_line: String, xp_line: String, perk_lines: Array[String], description: String, accent_hex: String, muted_hex: String, text_hex: String, include_rarity_line: bool = true) -> String:
				# v44: ЕДИНЫЙ формат справки о карте — правый клик в бою и в кабинете
				# показывают ОДНУ И ТУ ЖЕ структурированную информацию (BBCode).
				if card == null:
						return ""
				# v59: в кабинете редкость уже есть под именем карты — там дубль строки убран.
				var bb := "[color=%s]%s[/color]\n\n" % [accent_hex, rarity_line] if include_rarity_line else ""
				if hp > 0:
						bb += "[color=%s]HP[/color]  [color=%s][b]%d[/b][/color]\n" % [muted_hex, text_hex, hp]
				else:
						bb += "[color=%s]%s[/color] [color=%s][b]%d[/b][/color]   [color=%s]%s[/color] [color=%s][b]%d[/b][/color]   [color=%s]%s[/color] [color=%s][b]%d[/b][/color]\n" % [
									muted_hex, LocX.t("top"), text_hex, top_def,
									muted_hex, LocX.t("front"), text_hex, front_def,
									muted_hex, LocX.t("back"), text_hex, back_def]
				bb += "[color=%s]%s[/color] [color=%s][b]%d[/b][/color]   [color=%s]%s[/color] [color=%s][b]%dG[/b][/color]\n" % [
									muted_hex, LocX.t("stoimost"), text_hex, cost,
									muted_hex, LocX.t("tsena"), text_hex, price_value]
				if not xp_line.is_empty():
						bb += "[color=%s]%s[/color]\n" % [muted_hex, xp_line]
				if not perk_lines.is_empty():
						bb += "\n[color=%s][b]%s[/b][/color]\n" % [accent_hex, LocX.t("perks_2")]
						for perk_text in perk_lines:
									bb += "[color=%s]•[/color] %s\n" % [muted_hex, perk_text]
				if not description.strip_edges().is_empty():
						bb += "\n[color=%s]%s[/color]" % [text_hex, description]
				return bb

func add_card_battle_modifier(card: CardData, kind: String, copy_uid: int = 0) -> bool:
	# Наложить ОДИН модификатор из инвентаря на карту. Временный: действует
	# только на следующий бой и снимается после него.
	# v44: усиление задней/передней защиты и атаки; предмет «Смотри и учись»
	# (xp) на карту боя НЕ кладётся (grant_xp_item_to_copy).
	# v47: модификатор кладётся ТОЛЬКО на карту, у которой этот параметр есть.
	# v56: мод кладётся на КОНКРЕТНУЮ КОПИЮ (плитка копии); без uid — на
	# главную копию. У других копий модов больше НЕТ.
	if card == null:
		return false
	if not CARD_APPLY_MODIFIER_KINDS.has(str(kind)):
		return false
	if str(kind) == "defense_back" and int(card.def_back) <= 0:
		return false
	if str(kind) == "defense_front" and int(card.def_front) <= 0:
		return false
	if str(kind) == "attack" and int(card.attack) <= 0:
		return false
	var safe_kind := kind
	if get_card_modifier_item_count(safe_kind) <= 0:
		return false
	_migrate_legacy_battle_mods(card)
	var target_uid := int(copy_uid)
	if target_uid <= 0:
		target_uid = _main_battle_copy_uid(card)
	if target_uid <= 0:
		return false
	var rec := get_card_copy_record(card, target_uid)
	if rec.is_empty():
		return false
	var mods: Variant = rec.get("mods", {})
	var mods_dict: Dictionary = (mods as Dictionary).duplicate(true) if mods is Dictionary else {}
	var new_value := clampi(maxi(0, int(mods_dict.get(safe_kind, 0))) + 1, 0, CARD_MODIFIER_LIMIT)
	if new_value == int(mods_dict.get(safe_kind, 0)):
		return false
	mods_dict[safe_kind] = new_value
	rec["mods"] = mods_dict
	card_modifier_items[safe_kind] = get_card_modifier_item_count(safe_kind) - 1
	save_player_profile()
	save_card_modifiers_config()
	card_progress_changed.emit(card.get_progress_key(), int(get_card_progress(card).get("level", 1)))
	return true

func grant_card_modifier_item(kind: String, amount: int = 1) -> void:
				# v47: выдать игроку предметы инвентаря модификаторов БЕЗ ОПЛАТЫ —
				# награды миссий. Подходит любой вид из CARD_MODIFIER_COSTS,
				# включая универсальные фрагменты (frag_common/silver/gold).
				var safe_kind := str(kind)
				var safe_amount := maxi(0, int(amount))
				if not CARD_MODIFIER_COSTS.has(safe_kind) or safe_amount <= 0:
								return
				card_modifier_items[safe_kind] = get_card_modifier_item_count(safe_kind) + safe_amount
				save_player_profile()
				save_card_modifiers_config()

func grant_reward_card(database_id: String, amount: int = 1) -> bool:
				# v47: награда миссии — КОНКРЕТНАЯ КАРТА (database_id): выдаёт
				# amount копий 1-го уровня (как из пака), без оплаты.
				var wanted_id := str(database_id).strip_edges()
				if wanted_id.is_empty() or maxi(0, int(amount)) <= 0:
								return false
				for card_data in CardDatabase.get_player_cards(true):
								if card_data != null and str(card_data.database_id) == wanted_id:
									add_card_copy(card_data, maxi(1, int(amount)), 1)
									return true
				return false

func consume_all_card_battle_modifiers(used_keys: Array) -> void:
	# Одноразовость: после боя наложенные модификаторы снимаются.
	# v56: моды теперь у КОПИЙ — после боя стираются у всех копий ключа
	# (бой применяет моды той копии, которой дерётся).
	var changed := false
	for key in used_keys:
		var clean_key := str(key)
		var record: Variant = card_progress.get(clean_key, {})
		if record is Dictionary and (record as Dictionary).has("battle_mods"):
			(record as Dictionary).erase("battle_mods")
			changed = true
		for rec in get_card_copy_records_by_key(clean_key):
			if rec is Dictionary and (rec as Dictionary).has("mods"):
				(rec as Dictionary).erase("mods")
				changed = true
	if changed:
		save_card_progress()
		save_player_profile()

func get_card_copy_records_by_key(key: String) -> Array:
	# v56: записи копий по «сырому» ключу карты (для чистки после боя).
	var safe_key := str(key)
	_ensure_level_copies()
	_reconcile_copy_records(safe_key)
	var records: Variant = card_copies.get(safe_key, [])
	return records if records is Array else []

# --- v29: ПОВЫШЕНИЕ УРОВНЯ ТРЕБУЕТ КОПИЮ ТОЙ ЖЕ КАРТЫ ----------------
# --- v37: опыт и уровни карт — ПО УРОВНЯМ --------------------------------
# Каждая уровневая сущность карты (1, 2, 3) хранит свой опыт в
# record["xp_by_level"] = {уровень: опыт}. record["level"] — уровень
# «активной» сущности (самый высокий уровень с копиями); record["xp"] —
# её опыт (поля-дублёры для старых читателей).

func _card_progress_at_level(card: CardData, level: int) -> Dictionary:
				var safe_level := clampi(int(level), 1, 3)
				var result := {"xp": 0, "level": safe_level, "current_level_xp": 0, "next_level_xp": 1, "progress": 0.0, "can_upgrade": false}
				if card == null:
								return result
				var key := card.get_progress_key()
				var record: Variant = card_progress.get(key, {})
				if not (record is Dictionary):
								return result
				var record_dict := record as Dictionary
				var xp_by_level: Dictionary = record_dict.get("xp_by_level", {}) if record_dict.get("xp_by_level", {}) is Dictionary else {}
				var xp := maxi(0, int(xp_by_level.get(safe_level, 0)))
				if xp_by_level.is_empty() and record_dict.has("xp"):
								# v37: старый профиль без xp_by_level — накопленный опыт принадлежит
								# текущему уровню карты (запись ещё не мигрировала).
								var legacy_level := clampi(int(record_dict.get("level", 1)), 1, 3)
								if legacy_level == safe_level:
										xp = maxi(0, int(record_dict.get("xp", 0)))
				var level_2 := maxi(1, card.xp_to_level_2 if card.xp_to_level_2 > 0 else int(game_balance.get("xp_to_level_2", 100)))
				var level_3_total := maxi(level_2 + 1, card.xp_to_level_3 if card.xp_to_level_3 > 0 else int(game_balance.get("xp_to_level_3", 300)))
				var next_threshold := 1
				if safe_level == 1:
								next_threshold = level_2
				elif safe_level == 2:
								next_threshold = maxi(1, level_3_total - level_2)
				else:
								next_threshold = 1
				var progress := 1.0 if safe_level >= 3 else clampf(float(xp) / float(next_threshold), 0.0, 1.0)
				result["xp"] = xp
				result["current_level_xp"] = xp
				result["next_level_xp"] = next_threshold
				result["progress"] = progress
				result["can_upgrade"] = safe_level < 3 and xp >= next_threshold
				return result



func _sync_record_xp_fields(card: CardData) -> void:
				# Поля-дублёры record["level"]/record["xp"] для старых читателей.
				if card == null:
								return
				var key := card.get_progress_key()
				var display_level := get_card_display_level(card)
				var record: Variant = card_progress.get(key, {})
				var record_dict: Dictionary = (record as Dictionary).duplicate(true) if record is Dictionary else {}
				record_dict["level"] = display_level
				var xp_by_level: Dictionary = record_dict.get("xp_by_level", {}) if record_dict.get("xp_by_level", {}) is Dictionary else {}
				record_dict["xp"] = maxi(0, int(xp_by_level.get(display_level, 0)))
				card_progress[key] = record_dict

func can_upgrade_card_with_copy(card: CardData, level: int = 0) -> Dictionary:
				# Условия слияния: опыт НА ЭТОМ УРОВНЕ, ДВЕ копии ЭТОГО ЖЕ УРОВНЯ
				# (v37: карта 1 уровня не равна карте 2 уровня), валюта.
				var result := {"ok": false, "reason": ""}
				if card == null:
								result["reason"] = "card_missing"
								return result
				var target_level := clampi(int(level), 1, 3) if level > 0 else get_card_display_level(card)
				# v71: достаточно, чтобы опыт для прокачки был ХОТЯ БЫ У ОДНОЙ копии
				# этого уровня — вторая копия может быть совсем без опыта.
				if not _copy_xp_ready_at_level(card, target_level):
								result["reason"] = "need_xp"
								return result
				if get_card_copy_count_at(card, target_level) < 2:
								result["reason"] = "need_copy"
								return result
				var cost := get_card_level_upgrade_cost(card)
				if player_bbucks < int(cost.get("gold", 100)):
								result["reason"] = "need_gold"
								return result
				if player_material < int(cost.get("material", 0)):
								result["reason"] = "need_material"
								return result
				result["ok"] = true
				return result

func upgrade_card_level_with_copy(card: CardData, level: int = 0) -> bool:
				# Слияние ДВУХ копий ОДНОГО уровня: обе расходуются, появляется ОДНА
				# копия следующего уровня. v42: копии — отдельные объекты; расходуются
				# «старшая» копия (её заполненный опыт даёт право на слияние) и последняя
				# из оставшихся копий этого же уровня. Обложка сбрасывается на стандартную.
				if not bool(can_upgrade_card_with_copy(card, level).get("ok", false)):
						return false
				var from_level := clampi(int(level), 1, 3) if level > 0 else get_card_display_level(card)
				var to_level := clampi(from_level + 1, 1, 3)
				var key := card.get_progress_key()
				_ensure_level_copies()
				_reconcile_copy_records(key)
				var records: Array = card_copies.get(key, [])
				# v71: «старшей» (lead) становится копия с ДОСТАТОЧНЫМ опытом — именно
				# её опыт даёт право на слияние; вторая копия может быть без опыта.
				var from_threshold := maxi(1, int(_card_progress_at_level(card, from_level).get("next_level_xp", 100)))
				var lead_index := -1
				var tail_index := -1
				var lead_best_xp := -1
				for record_index in range(records.size()):
						var rec: Dictionary = records[record_index]
						if clampi(int(rec.get("level", 1)), 1, 3) != from_level:
								continue
						var rec_xp := maxi(0, int(rec.get("xp", 0)))
						if rec_xp >= from_threshold and rec_xp > lead_best_xp:
								# копия с достаточным опытом — кандидат в «старшие»;
								# прежняя «старшая» уходит в напарники (tail).
								if lead_index >= 0 and tail_index < 0:
										tail_index = lead_index
								lead_index = record_index
								lead_best_xp = rec_xp
						elif lead_index < 0:
								lead_index = record_index
						elif tail_index < 0:
								tail_index = record_index
				if lead_index < 0 or tail_index < 0:
						return false
				# v54: ОСТАТОК опыта обеих расходуемых копий (сверх нормы уровня)
				# СУММИРУЕТСЯ и переходит на копию следующего уровня — как при
				# перекачивании опыта. Бонусы модификаторов (battle_mods) хранятся
				# на ключе карты и остаются у оставшейся карты как были.
				var lead_rec: Dictionary = records[lead_index]
				var tail_rec: Dictionary = records[tail_index]
				var merge_from_threshold := maxi(1, int(_card_progress_at_level(card, from_level).get("next_level_xp", 100)))
				var merge_carry_xp := maxi(0, int(lead_rec.get("xp", 0)) - merge_from_threshold) + maxi(0, int(tail_rec.get("xp", 0)) - merge_from_threshold)
				var merge_to_threshold := maxi(1, int(_card_progress_at_level(card, to_level).get("next_level_xp", 100)))
				records.remove_at(maxi(lead_index, tail_index))
				records.remove_at(mini(lead_index, tail_index))
				records.append({"uid": _next_copy_uid(key, records), "level": to_level, "xp": mini(merge_carry_xp, merge_to_threshold)})
				card_copies[key] = records
				_sync_copies_mirror(card)
				# Опыт уровня потрачен; новая копия следующего уровня — без опыта.
				clear_selected_card_cover(card)
				# v52: при повышении уровня ставится СТАНДАРТНОЕ оформление уровня —
				# персональная схема (кабинет) нового уровня сбрасывается.
				card_design_overrides.erase(_design_override_key(key, to_level))
				# v148: ТИХОЕ сохранение: сброс персональной схемы уровня меняет вид
				# ТОЛЬКО этой карты, а глобальный сигнал перестраивал бы ВСЕ карты
				# кабинета (~2 с на полной коллекции) — это и была задержка «прокачки».
				save_card_visual_styles(true)
				save_player_profile()
				save_card_progress()
				card_inventory_changed.emit(key)
				card_progress_changed.emit(key, to_level)
				return true


func can_boost_card_with_copy(card: CardData) -> Dictionary:
	# v72: две копии 3 уровня -> БУСТ одной карты. Проверка опыта НЕ нужна:
	# достаточно двух копий 3 уровня.
	var result := {"ok": false, "reason": ""}
	if card == null:
		result["reason"] = "card_missing"
		return result
	if get_card_copy_count_at(card, 3) < 2:
		result["reason"] = "need_copy"
		return result
	result["ok"] = true
	return result

func boost_card_with_copy(card: CardData) -> Dictionary:
	# v72/v74: слияние ДВУХ копий 3 уровня. Копия-донор отдаёт оставшейся ВСЕ
	# свои бонусы (опыт и модификаторы) и «немного сверху» (+1 к каждому
	# перенесённому модификатору), после чего удаляется. Уровень не растёт.
	# v74: если у донора модов не было, оставшаяся копия всё равно получает
	# +1 к каждому СВОЕМУ базовому параметру — буст всегда виден на плитке.
	var result := {"ok": false, "reason": "", "kept_uid": 0, "gained_xp": 0}
	if card == null:
		result["reason"] = "card_missing"
		return result
	var key := card.get_progress_key()
	_ensure_level_copies()
	_reconcile_copy_records(key)
	var records: Array = card_copies.get(key, [])
	var keeper_index := -1
	var donor_index := -1
	var main_uid := _main_battle_copy_uid(card)
	for record_index in range(records.size()):
		var rec: Dictionary = records[record_index]
		if clampi(int(rec.get("level", 1)), 1, 3) != 3:
			continue
		if keeper_index < 0:
			keeper_index = record_index
		elif donor_index < 0:
			donor_index = record_index
	# Главная копия 3 уровня (если есть) становится той, что остаётся.
	if main_uid > 0:
		for record_index in range(records.size()):
			var main_rec: Dictionary = records[record_index]
			if int(main_rec.get("uid", 0)) == main_uid and clampi(int(main_rec.get("level", 1)), 1, 3) == 3:
				if keeper_index != record_index:
					donor_index = keeper_index
					keeper_index = record_index
				break
	if keeper_index < 0 or donor_index < 0:
		result["reason"] = "need_copy"
		return result
	var keeper: Dictionary = records[keeper_index]
	var donor: Dictionary = records[donor_index]
	var kept_uid := int(keeper.get("uid", 0))
	var gained := maxi(0, int(donor.get("xp", 0)))
	if gained > 0:
		keeper["xp"] = maxi(0, int(keeper.get("xp", 0))) + gained
	var kept_mods_raw: Variant = keeper.get("mods", {})
	var donor_mods_raw: Variant = donor.get("mods", {})
	var kept_mods: Dictionary = (kept_mods_raw as Dictionary).duplicate(true) if kept_mods_raw is Dictionary else {}
	var donor_mods: Dictionary = (donor_mods_raw as Dictionary).duplicate(true) if donor_mods_raw is Dictionary else {}
	for mod_kind in ["attack", "defense", "defense_front", "defense_back"]:
		var donor_value := maxi(0, int(donor_mods.get(mod_kind, 0)))
		# v74: буст ВСЕГДА даёт видимый прирост. Если у донора не было ни
		# одного мода (донор_value == 0), оставшаяся копия всё равно получает
		# +1 к каждому параметру, который ЕСТЬ у карты: раньше слияние двух
		# «чистых» карт 3 уровня меняло 0 параметров, и буст выглядел сломанным.
		if donor_value <= 0:
			var base_has := false
			match mod_kind:
				"attack":
					base_has = int(card.attack) > 0
				"defense_front":
					base_has = int(card.def_front) > 0
				"defense_back":
					base_has = int(card.def_back) > 0
				"defense":
					# v74: общий «defense» в базовых параметрах не существует —
					# виден только если он уже был у копии (старые сохранения).
					base_has = maxi(0, int(kept_mods.get(mod_kind, 0))) > 0
			if not base_has:
				continue
			kept_mods[mod_kind] = clampi(maxi(0, int(kept_mods.get(mod_kind, 0))) + 1, 0, CARD_MODIFIER_LIMIT)
			continue
		var merged_value := clampi(maxi(0, int(kept_mods.get(mod_kind, 0))) + donor_value + 1, 0, CARD_MODIFIER_LIMIT)
		kept_mods[mod_kind] = merged_value
	keeper["mods"] = kept_mods
	records.remove_at(donor_index)
	card_copies[key] = records
	_sync_copies_mirror(card)
	save_player_profile()
	save_card_progress()
	card_inventory_changed.emit(key)
	card_progress_changed.emit(key, 3)
	result["ok"] = true
	result["kept_uid"] = kept_uid
	result["gained_xp"] = gained
	# v74: итоговые моды копии — анимация слияния показывает их сразу.
	result["mods"] = kept_mods.duplicate(true)
	return result

func _copy_xp_ready_at_level(card: CardData, level: int) -> bool:
				# v71: есть ли среди копий УРОВНЯ копия с достаточным для слияния опытом
				# (для апгрейда достаточно ОДНОЙ такой копии — вторая может быть пустой).
				if card == null:
								return false
				var safe_level := clampi(int(level), 1, 3)
				if safe_level >= 3:
								return false
				var threshold := maxi(1, int(_card_progress_at_level(card, safe_level).get("next_level_xp", 100)))
				for rec in get_card_copy_records(card):
								if not (rec is Dictionary):
												continue
								if clampi(int((rec as Dictionary).get("level", 1)), 1, 3) != safe_level:
												continue
								if maxi(0, int((rec as Dictionary).get("xp", 0))) >= threshold:
												return true
				return false

func get_card_progress(card: CardData) -> Dictionary:
				if card == null:
								return {"xp": 0, "level": 1, "current_level_xp": 0, "next_level_xp": 1, "progress": 0.0, "can_upgrade": false}
				var key := card.get_progress_key()
				var display_level := get_card_display_level(card)
				# v37: миграция старой записи — накопленный опыт принадлежит текущему
				# уровню; дальше опыт хранится ПО УРОВНЯМ (xp_by_level).
				var record: Variant = card_progress.get(key, {})
				if record is Dictionary and not (record as Dictionary).has("xp_by_level"):
								var migrated: Dictionary = (record as Dictionary).duplicate(true)
								migrated["xp_by_level"] = {display_level: maxi(0, int(migrated.get("xp", 0)))}
								card_progress[key] = migrated
				var progress := _card_progress_at_level(card, display_level)
				progress["level"] = display_level
				return progress

func get_card_level_upgrade_cost(card: CardData) -> Dictionary:
				return {"gold": 100, "material": roundi(float(get_card_material_cost(card)) * 0.5)}



func add_card_experience(card: CardData, action: String, fight_level_override: int = 0, copy_uid_override: int = 0) -> Dictionary:
	if card == null or card.defense > 0:
		return {"gained": 0, "level": 1, "level_up": false}
	var reward := get_xp_reward(action)
	# v32/v37: буст «усиление опыта» удваивает опыт, получаемый картами за бой.
	if is_battle_boost_active("xp"):
		reward *= 2
	var previous := get_card_progress(card)
	if reward <= 0:
		return {"gained": 0, "level": int(previous.get("level", 1)), "level_up": false}
	# v42: опыт получает ОДНА КОНКРЕТНАЯ КОПИЯ — та, у которой меньше всего
	# опыта на уровне боя (копии качаются НЕЗАВИСИМО, а не все разом).
	# v56: если в бой ушла копия НИЖНЕГО уровня (выбор в пикере миссии),
	# опыт получает именно ЕЁ уровень (fight_level_override).
	# v57: в бой ушла КОНКРЕТНАЯ копия (выбор списка копий по UID) — опыт
	# получает ИМЕННО ОНА, а не первая попавшаяся копия того же уровня.
	var fight_level := clampi(int(fight_level_override), 0, 3)
	if fight_level <= 0:
		fight_level = int(previous.get("level", 1))
	var target_uid := maxi(0, int(copy_uid_override))
	if target_uid <= 0:
		target_uid = _lowest_xp_copy_uid(card, fight_level)
	if target_uid <= 0:
		return {"gained": 0, "level": fight_level, "level_up": false}
	# v57: ранний выход «главный уровень 3» убран — он блокировал прокачку
	# копии низкого уровня, когда главная копия уже на максимуме: у копии
	# СВОЙ максимум опыта, максимум копии проверяется ниже.
	# v56: копия УЖЕ НАБРАЛА максимум опыта — новый опыт делится между ВСЕМИ
	# копиями карты равномерно (а не копится сверх нормы в одной копии).
	var target_rec := get_card_copy_record(card, target_uid)
	if target_rec.is_empty():
		return {"gained": 0, "level": fight_level, "level_up": false}
	if _copy_xp_maxed(card, target_rec):
		return _distribute_card_xp_evenly(card, reward)
	var add_result := add_copy_xp(card, target_uid, reward)
	var updated := get_card_progress(card)
	return {"gained": int(add_result.get("gained", 0)), "level": int(updated.get("level", fight_level)), "level_up": false, "can_upgrade": bool(updated.get("can_upgrade", false))}

func _copy_xp_maxed(card: CardData, rec: Dictionary) -> bool:
	# v56: набрала ли копия максимум опыта (норма уровня или 3-й уровень).
	var rec_level := clampi(int(rec.get("level", 1)), 1, 3)
	if rec_level >= 3:
		return true
	var threshold := maxi(1, int(_card_progress_at_level(card, rec_level).get("next_level_xp", 100)))
	return maxi(0, int(rec.get("xp", 0))) >= threshold

func _distribute_card_xp_evenly(card: CardData, amount: int) -> Dictionary:
	# v56: опыт делится между ВСЕМИ копиями карты поровну; остаток от деления
	# получают первые копии списка. Один пересчёт зеркал и одно сохранение.
	var result := {"gained": 0, "level": int(get_card_display_level(card)), "level_up": false, "distributed": true}
	var targets: Array = []
	for rec in get_card_copy_records(card):
		if rec is Dictionary:
			targets.append(rec)
	var count := targets.size()
	if count <= 0 or int(amount) <= 0:
		return result
	var base := floori(float(amount) / float(count))
	var remainder := int(amount) % count
	for rec_index in range(count):
		var rec: Dictionary = targets[rec_index]
		var share := base + (1 if rec_index < remainder else 0)
		if share <= 0:
			continue
		rec["xp"] = maxi(0, int(rec.get("xp", 0))) + share
		result["gained"] = int(result["gained"]) + share
	_sync_copies_mirror(card)
	# v189: горячий путь — один отложенный запрос вместо двух записей на диск.
	request_save_profile()
	request_save_progress()
	card_progress_changed.emit(card.get_progress_key(), int(result["level"]))
	return result

# --- v41: КАМПАНИЯ — завершённые миссии ---------------------------------------
# Список пройденных миссий хранится рядом с остальными сохранениями
# (GameData/campaign_done.json), чтобы галочки не сбрасывались между заходами.
func load_campaign_progress() -> void:
				campaign_completed.clear()
				var path := _game_data_file("campaign_done.json")
				if not FileAccess.file_exists(path):
								return
				var file := FileAccess.open(path, FileAccess.READ)
				if file == null:
								return
				var parsed: Variant = JSON.parse_string(file.get_as_text())
				file.close()
				if parsed is Array:
					for entry in parsed:
						# v74: запись — строка (id пройденной миссии) или словарь
						# {"id": ..., "done": bool, "stages": N} — миссия с начатыми
						# этапами обучения.
						if entry is Dictionary:
							var stage_entry: Dictionary = entry
							var stage_id := str(stage_entry.get("id", "")).strip_edges()
							if stage_id.is_empty():
								continue
							if bool(stage_entry.get("done", false)):
								campaign_completed[stage_id] = true
								campaign_stages[stage_id] = maxi(0, int(stage_entry.get("stages", 0)))
								continue
						var mission_id := str(entry).strip_edges()
						if not mission_id.is_empty():
							campaign_completed[mission_id] = true

func mark_campaign_mission_completed(mission_id: String) -> void:
	var safe_id := str(mission_id).strip_edges()
	if safe_id.is_empty() or campaign_completed.has(safe_id):
		return
	campaign_completed[safe_id] = true
	save_campaign_progress_records()

func is_campaign_mission_completed(mission_id: String) -> bool:
	return campaign_completed.has(str(mission_id).strip_edges())


# v74: единая запись прогресса кампании — и пройденные миссии, и начатые
# этапы обучения (реплики меню), в один файл campaign_done.json.
func save_campaign_progress_records() -> void:
	var file := FileAccess.open(_game_data_file("campaign_done.json"), FileAccess.WRITE)
	if file == null:
		return
	var records: Array = []
	for done_id in campaign_completed.keys():
		records.append({"id": str(done_id), "done": true, "stages": maxi(0, int(campaign_stages.get(str(done_id), 0)))})
	for stage_id in campaign_stages.keys():
		var safe_stage := str(stage_id)
		if campaign_completed.has(safe_stage):
			continue
		records.append({"id": safe_stage, "done": false, "stages": maxi(0, int(campaign_stages.get(safe_stage, 0)))})
	file.store_string(JSON.stringify(records))
	file.close()


# v78: сброс прогресса ВСЕХ кампаний (галочки миссий и этапы обучения).
# Золото, карты и уровни карт не трогаются.
func reset_campaign_progress() -> void:
	campaign_completed.clear()
	campaign_stages.clear()
	save_campaign_progress_records()


# v74: ЭТАП ОБУЧЕНИЯ показан — счётчик реплик миссии растёт (persist).
# Экраны меню вызывают это через take_menu_dialogues(), когда показывают
# реплику миссии; замки кнопок меню снимаются, когда все реплики показаны.
func mark_campaign_mission_stage(mission_id: String) -> void:
	var safe_id := str(mission_id).strip_edges()
	if safe_id.is_empty():
		return
	campaign_stages[safe_id] = maxi(0, int(campaign_stages.get(safe_id, 0))) + 1
	save_campaign_progress_records()


func get_campaign_mission_stages(mission_id: String) -> int:
	return maxi(0, int(campaign_stages.get(str(mission_id).strip_edges(), 0)))

# Выбор обложки карты в комнате игрока. Хранится в записи прогресса карты как
# относительный путь "уровень/файл" внутри папки обложек (assets/Pics/Cards/<карта>).
func get_selected_card_cover(card: CardData) -> String:
				if card == null:
								return ""
				var saved_record: Variant = card_progress.get(card.get_progress_key(), {})
				if saved_record is Dictionary:
								return str(saved_record.get("cover", "")).strip_edges()
				return ""

func set_selected_card_cover(card: CardData, relative_path: String) -> void:
				if card == null:
								return
				var key := card.get_progress_key()
				var existing: Variant = card_progress.get(key, {})
				var record: Dictionary = existing.duplicate(true) if existing is Dictionary else {}
				record["cover"] = relative_path.strip_edges()
				card_progress[key] = record
				save_card_progress()

func clear_selected_card_cover(card: CardData) -> void:
				if card == null:
								return
				var key := card.get_progress_key()
				var existing: Variant = card_progress.get(key, {})
				if not (existing is Dictionary) or not existing.has("cover"):
								return
				var record: Dictionary = existing.duplicate(true)
				record.erase("cover")
				card_progress[key] = record
				save_card_progress()

# --- v57: ОБЛОЖКА КОНКРЕТНОЙ КОПИИ (кабинет) ----------------------------------

func get_card_copy_cover(card: CardData, copy_uid: int) -> String:
				# Своя обложка копии; пусто — используется общая обложка карты.
				if card == null or int(copy_uid) <= 0:
						return ""
				return str(get_card_copy_record(card, int(copy_uid)).get("cover", "")).strip_edges()

func set_card_copy_cover(card: CardData, copy_uid: int, relative_path: String) -> void:
				# Пишет обложку ТОЛЬКО в запись ЭТОЙ копии: обложки остальных копий
				# и общая обложка карты не трогаются. Пустой путь — сброс на общую.
				if card == null or int(copy_uid) <= 0:
						return
				var safe_path := str(relative_path).strip_edges()
				var changed := false
				for copy_record in get_card_copy_records(card):
						if not (copy_record is Dictionary):
								continue
						if int((copy_record as Dictionary).get("uid", 0)) != int(copy_uid):
								continue
						if safe_path.is_empty():
								if (copy_record as Dictionary).has("cover"):
									(copy_record as Dictionary).erase("cover")
									changed = true
						else:
								if str((copy_record as Dictionary).get("cover", "")) != safe_path:
									(copy_record as Dictionary)["cover"] = safe_path
									changed = true
						break
				if changed:
						save_player_profile()

func reset_entire_player_progress() -> Error:
				player_bbucks = 0
				player_silver = 0
				player_gold = 0
				player_material = 0
				owned_card_ids.clear()
				owned_card_counts.clear()
				# v37: сброс затрагивает и уровневые копии.
				card_level_copies.clear()
				_level_copies_ready = false
				card_fragments.clear()
				player_packs.clear()
				card_progress.clear()
				player_deck.clear()
				# v165: полный сброс чистит и РЕЖИМ ЗАБЕГА: прогрессия (уровни/классы/
				# способности), легаси-улучшения и фишки сейфа обнуляются.
				casino_progression_chips = 0
				casino_progression_bonus = 0
				casino_progression_pending = 0
				casino_meta_upgrades = {"deck_slots": 0, "reroll": 0, "lock": 0, "shop_size": 0}
				casino_safe_chips = 0
				var first_error := save_player_profile()
				var progress_error := save_card_progress()
				if first_error != OK:
								return first_error
				if progress_error != OK:
								return progress_error
				# Удаляем дополнительные файлы прогресса, если они были созданы предыдущими версиями.
				for file_name in ["selected_deck.cfg", "player_progress.cfg", "campaign_progress.cfg"]:
								var path := _game_data_file(file_name)
								if FileAccess.file_exists(path):
										DirAccess.remove_absolute(path)
				card_progress_changed.emit("", 1)
				return OK



# --- v50: ДИАЛОГИ ОБУЧЕНИЯ В МЕНЮ И В ПУНКТАХ МЕНЮ ------------------------------
# Миссия может помечать реплики диалога «где показать»: «» (до боя, как было),
# «menu», «shop», «collection», «room», «deck». Реплики с непустым «where» НЕ
# показываются перед боем: кампания складывает их в очередь, а соответствующий
# экран меню проигрывает их при открытии (обучение: «выйди в меню», «открой
# магазин» и так далее).

const MENU_DIALOGUE_WHERE: Array = ["", "menu", "shop", "collection", "room", "deck",
	# v135: реплики можно ставить и в КАЗИНО, и МЕЖДУ РАУНДАМИ ЗАБЕГА
	# (редактор миссий предлагает оба места, показывает их экран казино).
	"casino", "run_round"]

var menu_dialogue_queue: Array[Dictionary] = []

func queue_menu_dialogues(lines: Array) -> void:
	for raw_line in lines:
		if raw_line is Dictionary:
			menu_dialogue_queue.append((raw_line as Dictionary).duplicate(true))


func take_menu_dialogues(where: String) -> Array:
	# v52: ПОРЯДОК ОБУЧЕНИЯ. Экран получает только реплики В ГОЛОВЕ очереди,
	# адресованные ему. Если голова ждёт другой экран — ничего не выдаётся:
	# «диалог 1 в меню» -> «диалог 2 в магазине» -> «диалог 3 снова в меню» —
	# каждый следующий показывается после проигрывания предыдущего, когда
	# игрок открыл нужный экран. Подряд идущие реплики одного экрана
	# выдаются одним списком и проигрываются друг за другом.
	var result: Array = []
	while not menu_dialogue_queue.is_empty():
		var head: Dictionary = menu_dialogue_queue[0]
		if str(head.get("where", "")) != where:
			break
		var taken_line: Dictionary = menu_dialogue_queue.pop_front()
		# v74: реплика обучения = ЭТАП миссии — отмечаем показ. Замки
		# кнопок меню, запертые этой миссией, снимаются, когда показаны
		# все её реплики для экранов.
		var stage_mission := str(taken_line.get("mission_id", "")).strip_edges()
		if not stage_mission.is_empty():
			mark_campaign_mission_stage(stage_mission)
		result.append(taken_line)
	return result

# v67: 1) ЭФФЕКТ КРОВИ на погибших картах игрока — настройка death_blood_enabled (вкл/выкл в меню настроек, GameData/death_effects.cfg); 2) ОЧЕРЕДЬ ГОТОВЫХ РЕЗУЛЬТАТОВ РАЗДЕЛЕНИЯ карты (измельчитель): пока игрок в кабинете, заранее готовятся результаты по одному на редкость (обычная/серебряная/золотая) с фоновой расшифровкой обложек; при разделении берётся готовый результат и СРАЗУ готовится следующий — очередь никогда не пустеет;
# v61: ИНТРО ИГРАЕТ ТОЛЬКО ОДИН РАЗ ЗА ЗАПУСК ИГРЫ. Global — автозагрузка,
# живёт до выхода из игры: значение сбрасывается само при перезапуске.
# Раньше MainMenu._ready() запускал интро при КАЖДОЙ загрузке меню, и после
# выхода из кабинета/боя/магазина видео начиналось снова.
var intro_played_this_launch: bool = false


# v68: главный поток превращает готовые Image фоновой расшифровки обложек в
# текстуры (потоки GPU не трогают) — см. CardDatabase.poll_collection_cover_warmup.
func _process(_delta: float) -> void:
	CardDatabase.poll_collection_cover_warmup()
