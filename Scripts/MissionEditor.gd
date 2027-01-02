# v151: РЕДАКТОР УЧИТЫВАЕТ РЕЖИМЫ ЗАБЕГ И КАЗИНО: в списке «КНОПКИ МЕНЮ ПОД ЗАМКОМ» есть пункты ЗАБЕГ (casino) и КАЗИНО (casino_mode) — миссия может блокировать их в главном меню до своего выполнения; диалоги реплик и раньше можно ставить «В КАЗИНО» и «МЕЖДУ РАУНДАМИ ЗАБЕГА» (v135) — проверено и сохранено.
# v148: МИПМАПЫ крупных фонов миссий (отзыв №3, паттерн v146): предпросмотры получают фильтр TEXTURE_FILTER_LINEAR_WITH_MIPMAPS (мипмапы генерирует MissionData.load_texture).
# ЗАБЕГА (список мест берётся из Global.MENU_DIALOGUE_WHERE; показывает их
# экран казино — Casino.gd). Остальное — без изменений от v78.
# v78: редактор миссий: замки меню списком с галочками; экран следует теме.
# v75: hotfix — добавлены 5 пропущенных var-объявлений полей кампании редактора (_inp_campaign, _inp_campaign_title, _inp_order, _chk_skippable, _inp_locks): Godot 4.7.2 падал с «Identifier not declared».
# v74: в редакторе миссий поля кампании — ID, название, порядок, «разрешить СКИП», замки кнопок главного меню.
# v73: аудит — удалена неиспользуемая ALL_LANGUAGES.
# v63: ОТСТУПЫ ПЕРЕВЕДЕНЫ НА ТАБУЛЯЦИЮ (ранговое отображение, структура парсера сохранена); v61: КЛЮЧИ ЛОКАЛИЗАЦИИ МИССИЙ — mission_N, mission_N_description, mission_N_dialog_I_name/text, mission_N_battle_dialog_I_name/text; тексты пишутся в GameData/Translations; поля формы показывают перевод, ключи сохраняются;
# v60: латинские ключи кнопок редактора — remove_row («✕»), arrow_up («↑»), arrow_down («↓»); # v59: ключи локализации — ЛАТИНСКИЕ snake_case (весь текст редактора миссий); v58: метод request_close() — ESC на экране кампании закрывает редактор как кнопка «← НАЗАД» (с сохранением); v52: у реплики диалога — КАРТИНКА (поле image); при сохранении миссии создаются пустые слоты локализации в Translations/*.json.
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Control
## v41: РЕДАКТОР МИССИЙ РЕЖИМА «КАМПАНИЯ».
##
## Открывается из главного меню (пункт «РЕДАКТОР МИССИЙ») и с экрана
## кампании. Позволяет создавать, удалять и настраивать миссии:
##   - название, описание, ФОН боя;
##   - список врагов (карты врагов, любое количество копий);
##   - ФИКСИРОВАННЫЕ награды за победу (B-баксы, серебро, золото, материя);
##   - ДИАЛОГИ и их НАЛИЧИЕ: переключатель «использовать диалоги» и список
##     реплик (кто говорит, фото говорящего, текст реплики).
## Миссии хранятся в GameData/missions.json.

signal closed

const MissionScript := preload("res://Scripts/MissionData.gd")
const UiStyle := preload("res://Scripts/UiStyle.gd")

var _missions: Array[MissionData] = []
var _selected_index: int = -1

var _list_box: VBoxContainer = null
var _form_scroll: ScrollContainer = null
var _form_box: VBoxContainer = null
var _inp_title: LineEdit = null
var _inp_description: LineEdit = null
var _inp_background: LineEdit = null
var _background_preview: TextureRect = null
# v45: отдельный ФОН ДИАЛОГОВ (до боя и боевых).
var _inp_dialogue_background: LineEdit = null
var _dialogue_background_preview: TextureRect = null
var _enemy_picker: OptionButton = null
var _enemy_rows_box: VBoxContainer = null
# v49: награды — динамический список «тип + количество».
var _rewards_list_box: VBoxContainer = null
# Типы наград (надписи переводятся через LocX.t при показе).
const REWARD_TYPE_OPTIONS: Array = [
				{"type": "bbucks", "label": "B-баксы"},
				{"type": "silver", "label": "Серебро"},
				{"type": "gold", "label": "Золото"},
				{"type": "material", "label": "Материя"},
				{"type": "modifier", "label": "modifier"},
				{"type": "pack", "label": "Пак"},
				{"type": "fragment", "label": "Универсальный фрагмент"},
				{"type": "card_fragment", "label": "Фрагмент конкретной карты"},
				{"type": "card", "label": "Конкретная карта"},
]
var _chk_dialogues: CheckBox = null
# v44: строки редактора БОЕВЫХ диалогов (после хода).
var _battle_dialogue_rows_box: VBoxContainer = null
var _dialogue_rows_box: VBoxContainer = null
var _inp_music: LineEdit = null
# v74 (добавлено в v75): МУЛЬТИКАМПАНИИ — кампания, порядок, скип и замки меню.
var _inp_campaign: LineEdit = null
var _inp_campaign_title: LineEdit = null
var _inp_order: SpinBox = null
var _chk_skippable: CheckBox = null
var _locks_box: VBoxContainer = null
var _locks_checks: Dictionary = {}
var _locks_extra_stored: Array[String] = []
const MENU_ACTION_OPTIONS := [
	["campaign", "campaign"],
	# v151: РЕЖИМЫ ЗАБЕГ И КАЗИНО доступны замкам миссий (пункты
	# главного меню «ЗАБЕГ» и «КАЗИНО»; подписи — ключи menu_run/menu_casino).
	["casino", "menu_run"],
	["casino_mode", "menu_casino"],
	["start", "menu_start"],
	["shop", "menu_shop"],
	["collection", "menu_collection"],
	["player_room", "menu_room"],
	["editor", "menu_editor"],
	["teams", "menu_teams"],
	["mission_editor", "mission_editor"],
	["settings", "menu_settings"],
	["exit", "menu_exit"],
]
var _req_option: OptionButton = null
var _player_picker: OptionButton = null
var _player_rows_box: VBoxContainer = null
var _file_dialog: FileDialog = null
var _file_dialog_target: LineEdit = null

func _ready() -> void:
				set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				theme = UiStyle.make_theme()
				var bg := ColorRect.new()
				bg.color = UiStyle.COLOR_BG
				bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				bg.z_index = -5
				bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
				UiStyle.add_standard_background(bg)
				add_child(bg)
				Global.register_ui_screen(self, "mission_editor", bg)
				# v78: экран следует светлой/тёмной теме (раньше был всегда тёмным).
				ThemeManager.register_refresh(_refresh_screen_theme)
				ThemeManager.apply(self)
				var margin := MarginContainer.new()
				margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				for side in ["left", "top", "right", "bottom"]:
					margin.add_theme_constant_override("margin_" + side, 24)
				add_child(margin)
				var layout := VBoxContainer.new()
				layout.add_theme_constant_override("separation", 14)
				margin.add_child(layout)
				var header := HBoxContainer.new()
				header.add_theme_constant_override("separation", 16)
				layout.add_child(header)
				var back := Button.new()
				back.text = LocX.t("back_3")
				back.custom_minimum_size = Vector2(140, 44)
				back.pressed.connect(func() -> void:
					_save_all()
					AudioManager.play_sfx("click")
					closed.emit()
					# v42: экран ОБЯЗАН освободить себя — иначе оставался в дереве
					# и перекрывал главное меню после «выхода».
					queue_free()
				)
				header.add_child(back)
				var title := Label.new()
				title.text = LocX.t("mission_editor")
				title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				UiStyle.style_heading(title, 26)
				header.add_child(title)
				var save_button := Button.new()
				save_button.text = LocX.t("save_all")
				save_button.custom_minimum_size = Vector2(170, 44)
				save_button.pressed.connect(func() -> void:
					_save_all()
					AudioManager.play_sfx("upgrade")
				)
				header.add_child(save_button)
				# Левая колонка: список миссий; правая — форма выбранной миссии.
				var body := HBoxContainer.new()
				body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				body.size_flags_vertical = Control.SIZE_EXPAND_FILL
				body.add_theme_constant_override("separation", 18)
				layout.add_child(body)
				var left_column := VBoxContainer.new()
				left_column.custom_minimum_size.x = 280.0
				left_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
				left_column.add_theme_constant_override("separation", 10)
				body.add_child(left_column)
				var list_heading := Label.new()
				list_heading.text = LocX.t("missions")
				UiStyle.style_heading(list_heading, 18)
				left_column.add_child(list_heading)
				var list_scroll := ScrollContainer.new()
				list_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				list_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
				list_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
				list_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
				left_column.add_child(list_scroll)
				_list_box = VBoxContainer.new()
				_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_list_box.add_theme_constant_override("separation", 6)
				list_scroll.add_child(_list_box)
				var add_button := Button.new()
				add_button.text = LocX.t("new_mission")
				add_button.custom_minimum_size = Vector2(0, 44)
				add_button.pressed.connect(_create_mission)
				left_column.add_child(add_button)
				# Правая колонка: форма.
				_form_scroll = ScrollContainer.new()
				_form_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_form_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
				_form_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
				_form_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
				body.add_child(_form_scroll)
				_form_box = VBoxContainer.new()
				_form_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_form_box.add_theme_constant_override("separation", 12)
				_form_scroll.add_child(_form_box)
				_build_form()
				_missions = MissionScript.load_all()
				_refresh_list()
				_apply_selection()

# --- Построение формы -----------------------------------------------------------

# v58: закрытие редактора КОДОМ (ESC на экране кампании) — ровно то же, что
# делает кнопка «← НАЗАД»: сохранить всё и вернуться к списку миссий.
func request_close() -> void:
				_save_all()
				AudioManager.play_sfx("click")
				closed.emit()
				# v42: экран ОБЯЗАН освободить себя — иначе оставался в дереве
				# и перекрывал главное меню после «выхода».
				queue_free()

func _build_form() -> void:
				for child in _form_box.get_children():
					_form_box.remove_child(child)
					child.queue_free()
				var empty_hint := Label.new()
				empty_hint.name = "FormEmptyHint"
				empty_hint.text = LocX.t("vyberite_missiyu_sleva_ili_sozdayte_novuyu")
				UiStyle.style_muted(empty_hint, 14)
				_form_box.add_child(empty_hint)
				_form_box.add_child(_make_section_label(LocX.t("mission_title")))
				_inp_title = LineEdit.new()
				_inp_title.custom_minimum_size = Vector2(0, 40)
				_inp_title.text_changed.connect(_on_form_changed)
				_form_box.add_child(_inp_title)
				_form_box.add_child(_make_section_label(LocX.t("description")))
				_inp_description = LineEdit.new()
				_inp_description.custom_minimum_size = Vector2(0, 40)
				_inp_description.text_changed.connect(_on_form_changed)
				_form_box.add_child(_inp_description)
				_form_box.add_child(_make_section_label(LocX.t("battle_background_image_path")))
				var background_row := HBoxContainer.new()
				background_row.add_theme_constant_override("separation", 10)
				_form_box.add_child(background_row)
				_inp_background = LineEdit.new()
				_inp_background.custom_minimum_size = Vector2(0, 40)
				_inp_background.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_inp_background.placeholder_text = LocX.t("res_assets_pics_ili_gamedata")
				_inp_background.text_changed.connect(_on_form_changed)
				background_row.add_child(_inp_background)
				var background_browse := Button.new()
				background_browse.text = LocX.t("vybrat_fayl")
				background_browse.custom_minimum_size = Vector2(150, 40)
				background_browse.pressed.connect(_browse_background_file)
				background_row.add_child(background_browse)
				_background_preview = TextureRect.new()
				_background_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				_background_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				_background_preview.custom_minimum_size = Vector2(180, 100)
				_background_preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				background_row.add_child(_background_preview)
				# v45: ФОН ДИАЛОГОВ ДО БОЯ — отдельная картинка (если пусто — фон боя).
				_form_box.add_child(_make_section_label(LocX.t("fon_dialoga_do_boya_pusto_fon_boya")))
				var dialogue_background_row := HBoxContainer.new()
				dialogue_background_row.add_theme_constant_override("separation", 10)
				_form_box.add_child(dialogue_background_row)
				_inp_dialogue_background = LineEdit.new()
				_inp_dialogue_background.custom_minimum_size = Vector2(0, 40)
				_inp_dialogue_background.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_inp_dialogue_background.placeholder_text = LocX.t("res_assets_pics_ili_gamedata")
				_inp_dialogue_background.text_changed.connect(_on_form_changed)
				dialogue_background_row.add_child(_inp_dialogue_background)
				var dialogue_background_browse := Button.new()
				dialogue_background_browse.text = LocX.t("vybrat_fayl")
				dialogue_background_browse.custom_minimum_size = Vector2(150, 40)
				dialogue_background_browse.pressed.connect(_browse_dialogue_background_file)
				dialogue_background_row.add_child(dialogue_background_browse)
				_dialogue_background_preview = TextureRect.new()
				_dialogue_background_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				_dialogue_background_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				_dialogue_background_preview.custom_minimum_size = Vector2(180, 100)
				_dialogue_background_preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				dialogue_background_row.add_child(_dialogue_background_preview)
				_form_box.add_child(_make_section_label(LocX.t("vragi_missii")))
				var enemy_row := HBoxContainer.new()
				enemy_row.add_theme_constant_override("separation", 10)
				_form_box.add_child(enemy_row)
				_enemy_picker = OptionButton.new()
				_enemy_picker.custom_minimum_size = Vector2(360, 40)
				_enemy_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				enemy_row.add_child(_enemy_picker)
				var add_enemy_button := Button.new()
				add_enemy_button.text = LocX.t("add_enemy")
				add_enemy_button.custom_minimum_size = Vector2(190, 40)
				add_enemy_button.pressed.connect(_add_enemy_from_picker)
				enemy_row.add_child(add_enemy_button)
				_enemy_rows_box = VBoxContainer.new()
				_enemy_rows_box.add_theme_constant_override("separation", 4)
				_form_box.add_child(_enemy_rows_box)
				_form_box.add_child(_make_section_label(LocX.t("deck_requirements")))
				_req_option = OptionButton.new()
				_req_option.custom_minimum_size = Vector2(320, 40)
				_req_option.add_item(LocX.t("no_requirements"), 0)
				_req_option.add_item(LocX.t("milf_only"), 1)
				_req_option.add_item(LocX.t("teen_only"), 2)
				_req_option.add_item(LocX.t("only_one_player_card"), 3)
				_req_option.item_selected.connect(func(_index: int): _on_form_changed(""))
				_form_box.add_child(_req_option)
				_form_box.add_child(_make_section_label(LocX.t("muzyka_missii_pusto_standartnaya")))
				var music_row := HBoxContainer.new()
				music_row.add_theme_constant_override("separation", 10)
				_form_box.add_child(music_row)
				_inp_music = LineEdit.new()
				_inp_music.custom_minimum_size = Vector2(0, 40)
				_inp_music.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_inp_music.placeholder_text = LocX.t("gamedata_muzyka_ogg_res_ili_put_k_faylu")
				_inp_music.text_changed.connect(_on_form_changed)
				music_row.add_child(_inp_music)
				var music_browse := Button.new()
				music_browse.text = LocX.t("vybrat_fayl")
				music_browse.custom_minimum_size = Vector2(150, 40)
				music_browse.pressed.connect(_browse_music_file)
				music_row.add_child(music_browse)
				_form_box.add_child(_make_section_label(LocX.t("karty_igroka_v_missii_pusto_koloda_iz_kollektsii")))
				var player_row := HBoxContainer.new()
				player_row.add_theme_constant_override("separation", 10)
				_form_box.add_child(player_row)
				_player_picker = OptionButton.new()
				_player_picker.custom_minimum_size = Vector2(360, 40)
				_player_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				player_row.add_child(_player_picker)
				var add_player_button := Button.new()
				add_player_button.text = LocX.t("add_player_card")
				add_player_button.custom_minimum_size = Vector2(220, 40)
				add_player_button.pressed.connect(_add_player_card_from_picker)
				player_row.add_child(add_player_button)
				_player_rows_box = VBoxContainer.new()
				_player_rows_box.add_theme_constant_override("separation", 4)
				_form_box.add_child(_player_rows_box)
				_form_box.add_child(_make_section_label(LocX.t("victory_rewards_add_the_needed_ones")))
				# v49: награды — ДИНАМИЧЕСКИЙ СПИСОК «добавить награду → тип +
				# количество». Любые награды, НЕ взаимоисключающие: валюта,
				# модификатор, пак, универсальный фрагмент, ФРАГМЕНТ КОНКРЕТНОЙ
				# карты и сама карта — сколько угодно строк.
				var add_reward_button := Button.new()
				add_reward_button.text = LocX.t("dobavit_nagradu")
				add_reward_button.custom_minimum_size = Vector2(220, 40)
				add_reward_button.pressed.connect(_append_reward_row)
				_form_box.add_child(add_reward_button)
				_rewards_list_box = VBoxContainer.new()
				_rewards_list_box.add_theme_constant_override("separation", 6)
				_form_box.add_child(_rewards_list_box)
				_form_box.add_child(_make_section_label(LocX.t("dialogi")))
				_chk_dialogues = CheckBox.new()
				_chk_dialogues.text = LocX.t("ispolzovat_dialogi_pered_boem")
				_chk_dialogues.add_theme_font_size_override("font_size", 14)
				_chk_dialogues.toggled.connect(func(_pressed: bool) -> void: _on_form_changed(""))
				_form_box.add_child(_chk_dialogues)
				var add_dialogue_button := Button.new()
				add_dialogue_button.text = LocX.t("dobavit_repliku")
				add_dialogue_button.custom_minimum_size = Vector2(190, 40)
				add_dialogue_button.pressed.connect(_add_dialogue_line)
				_form_box.add_child(add_dialogue_button)
				_dialogue_rows_box = VBoxContainer.new()
				_dialogue_rows_box.add_theme_constant_override("separation", 8)
				_form_box.add_child(_dialogue_rows_box)
		# v44: БОЕВЫЕ ДИАЛОГИ — показываются в бою ПОСЛЕ указанного хода.
				_form_box.add_child(_make_section_label(LocX.t("boevye_dialogi_posle_hoda")))
				var add_battle_dialogue_button := Button.new()
				add_battle_dialogue_button.text = LocX.t("dobavit_dialog_posle_hoda")
				add_battle_dialogue_button.custom_minimum_size = Vector2(280, 40)
				add_battle_dialogue_button.pressed.connect(_add_battle_dialogue_line)
				_form_box.add_child(add_battle_dialogue_button)
				_battle_dialogue_rows_box = VBoxContainer.new()
				_battle_dialogue_rows_box.add_theme_constant_override("separation", 8)
				_form_box.add_child(_battle_dialogue_rows_box)
				# v74: МУЛЬТИКАМПАНИИ — группа полей «КАМПАНИЯ». Одинаковый campaign_id
				# объединяет миссии; порядок задаёт цепочку и ветки; скип разрешает
				# пропуск; замки меню запирают кнопки главного меню до выполнения.
				_form_box.add_child(_make_section_label(LocX.t("campaign_id_label")))
				_inp_campaign = LineEdit.new()
				_inp_campaign.custom_minimum_size = Vector2(0, 40)
				_inp_campaign.placeholder_text = LocX.t("campaign_id_hint")
				_inp_campaign.text_changed.connect(_on_form_changed)
				_form_box.add_child(_inp_campaign)
				_form_box.add_child(_make_section_label(LocX.t("campaign_title_label")))
				_inp_campaign_title = LineEdit.new()
				_inp_campaign_title.custom_minimum_size = Vector2(0, 40)
				_inp_campaign_title.placeholder_text = LocX.t("campaign_title_hint")
				_inp_campaign_title.text_changed.connect(_on_form_changed)
				_form_box.add_child(_inp_campaign_title)
				_form_box.add_child(_make_section_label(LocX.t("order_in_campaign_label")))
				_inp_order = SpinBox.new()
				_inp_order.custom_minimum_size = Vector2(160, 40)
				_inp_order.min_value = 0
				_inp_order.max_value = 999
				_inp_order.value_changed.connect(func(_value: float) -> void: _on_form_changed(""))
				_form_box.add_child(_inp_order)
				_chk_skippable = CheckBox.new()
				_chk_skippable.text = LocX.t("skippable_label")
				_chk_skippable.add_theme_font_size_override("font_size", 14)
				_chk_skippable.toggled.connect(func(_pressed: bool) -> void: _on_form_changed(""))
				_form_box.add_child(_chk_skippable)
				# v78: замки меню — СПИСОК С ГАЛОЧКАМИ вместо текста через запятую.
				_form_box.add_child(_make_section_label(LocX.t("locks_menu_list_label")))
				var locks_hint := Label.new()
				locks_hint.text = LocX.t("locks_menu_list_hint")
				UiStyle.style_muted(locks_hint, 12)
				locks_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				_form_box.add_child(locks_hint)
				_locks_box = VBoxContainer.new()
				_locks_box.add_theme_constant_override("separation", 4)
				_form_box.add_child(_locks_box)
				_refresh_locks_checks()

func _make_section_label(text: String) -> Label:
				var label := Label.new()
				label.text = str(text)
				UiStyle.style_heading(label, 15)
				return label

# --- v49: НАГРАДЫ — динамический список «тип + количество» --------------------

func _append_reward_row() -> void:
				var mission := _selected_mission()
				if mission == null:
					return
				mission.rewards.append({"type": "bbucks", "count": 1})
				_refresh_reward_rows()
				AudioManager.play_sfx("click")

# Перестроить список наград из mission.rewards.
func _refresh_reward_rows() -> void:
				if not is_instance_valid(_rewards_list_box):
					return
				for child in _rewards_list_box.get_children():
					_rewards_list_box.remove_child(child)
					child.queue_free()
				var mission := _selected_mission()
				if mission == null:
					var hint := Label.new()
					hint.text = LocX.t("vyberite_missiyu_chtoby_zadat_nagrady")
					UiStyle.style_muted(hint, 13)
					_rewards_list_box.add_child(hint)
					return
				var reward_index := 0
				for reward_entry in mission.rewards:
					_rewards_list_box.add_child(_make_reward_entry_row(mission, reward_index, reward_entry))
					reward_index += 1

# Одна строка списка: [тип награды] [вид] [количество] [УДАЛИТЬ].
func _make_reward_entry_row(mission: MissionData, reward_index: int, entry: Dictionary) -> HBoxContainer:
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 8)
				var type_picker := OptionButton.new()
				type_picker.custom_minimum_size = Vector2(280, 36)
				for type_option in REWARD_TYPE_OPTIONS:
					type_picker.add_item(LocX.t(str(type_option["label"])))
				var current_type := str(entry.get("type", "bbucks"))
				var type_index := 0
				for option_index in REWARD_TYPE_OPTIONS.size():
					if str(REWARD_TYPE_OPTIONS[option_index]["type"]) == current_type:
						type_index = option_index
						break
				type_picker.select(type_index)
				type_picker.item_selected.connect(func(selected: int) -> void:
					var new_type := str(REWARD_TYPE_OPTIONS[selected]["type"])
					entry.clear()
					entry["type"] = new_type
					entry["count"] = 1
					match new_type:
						"modifier":
							entry["kind"] = "defense_back"
						"fragment":
							entry["kind"] = "frag_common"
						"pack":
							entry["rarity"] = 0
						"card_fragment", "card":
							entry["card_id"] = ""
					_refresh_reward_rows()
				)
				row.add_child(type_picker)
				# ВИД НАГРАДЫ (нужен модификатору, паку, фрагментам и картам).
				match current_type:
					"modifier", "fragment":
						var kind_picker := OptionButton.new()
						kind_picker.custom_minimum_size = Vector2(280, 36)
						for kind_option in _reward_kind_options(current_type):
							kind_picker.add_item(LocX.t(str(kind_option[1])))
							kind_picker.set_item_metadata(kind_picker.item_count - 1, str(kind_option[0]))
						_select_option_by_meta(kind_picker, str(entry.get("kind", "")))
						kind_picker.item_selected.connect(func(selected: int) -> void:
							entry["kind"] = str(kind_picker.get_item_metadata(selected))
							_refresh_list()
						)
						row.add_child(kind_picker)
					"pack":
						var pack_picker := OptionButton.new()
						pack_picker.custom_minimum_size = Vector2(280, 36)
						for pack_option in [["0", "common_pack"], ["1", "silver_pack"], ["2", "gold_pack"]]:
							pack_picker.add_item(LocX.t(str(pack_option[1])))
							pack_picker.set_item_metadata(pack_picker.item_count - 1, str(pack_option[0]))
						_select_option_by_meta(pack_picker, str(clampi(int(entry.get("rarity", 0)), 0, 2)))
						pack_picker.item_selected.connect(func(selected: int) -> void:
							entry["rarity"] = int(str(pack_picker.get_item_metadata(selected)))
							_refresh_list()
						)
						row.add_child(pack_picker)
					"card_fragment", "card":
						var card_picker := OptionButton.new()
						card_picker.custom_minimum_size = Vector2(280, 36)
						_fill_card_picker(card_picker, str(entry.get("card_id", "")))
						card_picker.item_selected.connect(func(selected: int) -> void:
							entry["card_id"] = str(card_picker.get_item_metadata(selected))
							_refresh_list()
						)
						row.add_child(card_picker)
				# КОЛИЧЕСТВО (у валют верхний предел выше).
				var count_spin := SpinBox.new()
				count_spin.min_value = 1
				count_spin.max_value = 1000000 if _reward_is_currency(current_type) else 999
				count_spin.step = 1
				count_spin.custom_minimum_size = Vector2(110, 36)
				count_spin.value = maxi(1, int(entry.get("count", 1)))
				count_spin.value_changed.connect(func(value: float) -> void:
					entry["count"] = int(value)
					_refresh_list()
				)
				row.add_child(count_spin)
				# УДАЛИТЬ СТРОКУ.
				var remove_button := Button.new()
				remove_button.text = LocX.t("remove_row")
				remove_button.custom_minimum_size = Vector2(48, 36)
				remove_button.pressed.connect(func() -> void:
					if reward_index >= 0 and reward_index < mission.rewards.size():
						mission.rewards.remove_at(reward_index)
					_refresh_reward_rows()
					_refresh_list()
				)
				row.add_child(remove_button)
				return row

func _reward_is_currency(reward_type: String) -> bool:
				return reward_type in ["bbucks", "silver", "gold", "material"]

# Варианты «вида» для модификатора и универсального фрагмента.
func _reward_kind_options(reward_type: String) -> Array:
				if reward_type == "modifier":
					return [["defense_back", "back_defense_boost"], ["defense_front", "front_defense_boost"], ["attack", "usilenie_ataki"], ["xp", "smotri_i_uchis"]]
				return [["frag_common", "common"], ["frag_silver", "silver"], ["frag_gold", "gold"]]

# v49: заполнить пикер КОНКРЕТНОЙ карты (пул карт игрока) с выбором по id.
func _fill_card_picker(picker: OptionButton, selected_id: String) -> void:
				picker.clear()
				picker.add_item(LocX.t("vyberite_kartu"))
				picker.set_item_metadata(0, "")
				var index := 1
				for player_data in _player_card_pool():
					if player_data == null:
						continue
					picker.add_item(LocX.t(player_data.title))
					picker.set_item_metadata(index, str(player_data.database_id))
					if str(player_data.database_id) == selected_id:
						picker.select(index)
					index += 1

# --- Список миссий ---------------------------------------------------------------

func _refresh_list() -> void:
				if not is_instance_valid(_list_box):
					return
				for child in _list_box.get_children():
					_list_box.remove_child(child)
					child.queue_free()
				for index in _missions.size():
					var mission := _missions[index]
					var list_button := Button.new()
					var mission_title := str(mission.title).strip_edges()
					list_button.text = "%d. %s" % [index + 1, LocX.t(mission_title) if not mission_title.is_empty() else LocX.t("bez_nazvaniya")]
					list_button.custom_minimum_size = Vector2(0, 40)
					list_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
					if index == _selected_index:
						list_button.modulate = Color(1.25, 1.2, 1.0)
					list_button.pressed.connect(_select_mission.bind(index))
					# v44: кнопка удаления миссии рядом с её названием.
					var row := HBoxContainer.new()
					row.add_theme_constant_override("separation", 6)
					list_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					row.add_child(list_button)
					var delete_button := Button.new()
					delete_button.text = LocX.t("delete")
					delete_button.custom_minimum_size = Vector2(96, 40)
					delete_button.pressed.connect(_delete_mission.bind(index))
					row.add_child(delete_button)
					_list_box.add_child(row)

func _select_mission(index: int) -> void:
				AudioManager.play_sfx("click")
				_selected_index = index
				_refresh_list()
				_apply_selection()

func _create_mission() -> void:
				var mission: MissionData = MissionScript.new()
				mission.id = MissionScript.make_id()
				mission.title = LocX.t("novaya_missiya")
				_missions.append(mission)
				_selected_index = _missions.size() - 1
				_save_all()
				_refresh_list()
				_apply_selection()
				AudioManager.play_sfx("click")

func _delete_mission(index: int) -> void:
				if index < 0 or index >= _missions.size():
					return
				_missions.remove_at(index)
				_selected_index = clampi(_selected_index, 0, _missions.size() - 1)
				_save_all()
				_refresh_list()
				_apply_selection()
				AudioManager.play_sfx("click")

# --- Форма выбранной миссии -------------------------------------------------------

func _selected_mission() -> MissionData:
				if _selected_index < 0 or _selected_index >= _missions.size():
					return null
				return _missions[_selected_index]

# v187: пока форма ЗАПОЛНЯЕТСЯ из миссии, сигналы виджетов (toggled/value_changed
# от программной установки значений) не должны писать в модель СТАРЫЕ значения
# полей — иначе у выбранной миссии ЗАТИРАЛИСЬ кампания и порядок (чекбокс
# диалогов и счётчик порядка срабатывают раньше, чем обновлены эти поля).
var _applying_selection := false

func _apply_selection() -> void:
				var mission := _selected_mission()
				var has_mission := mission != null
				# v187: см. _applying_selection — заполнение формы не правит модель.
				_applying_selection = true
				for child in _form_box.get_children():
					child.visible = has_mission or child.name == "FormEmptyHint"
				if not has_mission:
					_applying_selection = false
					return
				# v61: поля показывают ЛОКАЛИЗОВАННЫЙ текст (если поле хранит
				# ключ mission_N — перевод по текущему языку), а в переменных
				# ниже сохраняются исходные значения полей — чтобы правка
				# ДРУГИХ полей не затирала ключ текстом перевода.
				_selected_title_stored = mission.title
				_selected_description_stored = mission.description
				_inp_title.text = LocX.t(mission.title)
				_inp_description.text = LocX.t(mission.description)
				_inp_background.text = mission.background_path
				_background_preview.texture = MissionScript.load_texture(mission.background_path)
				_background_preview.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				# v45: фон диалогов — в поле и в предпросмотр.
				_inp_dialogue_background.text = mission.dialogue_background_path
				_dialogue_background_preview.texture = MissionScript.load_texture(mission.dialogue_background_path)
				_dialogue_background_preview.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				_refresh_enemy_picker()
				_refresh_enemy_rows()
				# v49: награды — динамический список «тип + количество».
				_refresh_reward_rows()
				_chk_dialogues.button_pressed = mission.use_dialogues
				# v74: мультикампании — значения полей кампании в форму.
				_inp_campaign.text = mission.campaign_id
				_inp_campaign_title.text = mission.campaign_title
				_inp_order.value = float(mission.order)
				_chk_skippable.button_pressed = mission.skippable
				# v78: галочки замков меню по выбранной миссии.
				_store_locks_selection(mission)
				_inp_music.text = mission.music_path
				_req_option.select(_requirement_index(mission.requirement))
				_refresh_enemy_picker()
				_refresh_player_picker()
				_refresh_player_rows()
				_refresh_dialogue_rows()
				_refresh_battle_dialogue_rows()
				# v78: динамические строки формы перекрашиваются под текущую тему.
				ThemeManager.apply(self)
				_applying_selection = false   # v187: форма заполнена — правки снова пишутся в модель

# v47: выбрать в OptionButton элемент с заданной metadata ("" — «— нет —»).
func _select_option_by_meta(picker: OptionButton, meta_value: String) -> void:
				if not is_instance_valid(picker):
					return
				var wanted := str(meta_value)
				for index in picker.item_count:
					if str(picker.get_item_metadata(index)) == wanted:
						picker.select(index)
						return
				picker.select(0)

func _on_form_changed(_text: String = "") -> void:
				if _applying_selection:   # v187: форма заполняется из миссии — модель не трогаем
					return
				var mission := _selected_mission()
				if mission == null:
					return
				# v61: если поле не менялось (текст совпадает с переводом сохранённого
				# значения), в модель возвращается сохранённое значение — сам КЛЮЧ,
				# а не его перевод. Иначе каждый набор текста порождал бы новые ключи.
				mission.title = _field_value_or_stored(_inp_title.text, _selected_title_stored)
				mission.description = _field_value_or_stored(_inp_description.text, _selected_description_stored)
				mission.background_path = _inp_background.text.strip_edges()
				_background_preview.texture = MissionScript.load_texture(mission.background_path)
				_background_preview.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				# v45: фон диалогов сохраняется при правке поля.
				if is_instance_valid(_inp_dialogue_background):
					mission.dialogue_background_path = _inp_dialogue_background.text.strip_edges()
					if is_instance_valid(_dialogue_background_preview):
						_dialogue_background_preview.texture = MissionScript.load_texture(mission.dialogue_background_path)
						_dialogue_background_preview.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				# v49: награды хранятся в mission.rewards и пишутся строками списка.
				mission.use_dialogues = _chk_dialogues.button_pressed
				mission.music_path = _inp_music.text.strip_edges() if is_instance_valid(_inp_music) else mission.music_path
				mission.requirement = _requirement_value(_req_option.selected) if is_instance_valid(_req_option) else mission.requirement
				# v74: мультикампании — запись полей кампании в модель.
				if is_instance_valid(_inp_campaign):
					mission.campaign_id = _inp_campaign.text.strip_edges()
				if is_instance_valid(_inp_campaign_title):
					mission.campaign_title = _inp_campaign_title.text.strip_edges()
				if is_instance_valid(_inp_order):
					mission.order = int(_inp_order.value)
				if is_instance_valid(_chk_skippable):
					mission.skippable = _chk_skippable.button_pressed
				# v78: замки меню пишутся из галочек списка; сторонние действия
				# (не из стандартного списка) сохраняются как раньше.
				mission.locks_menu_actions.clear()
				for known_option in MENU_ACTION_OPTIONS:
					var known_check: CheckBox = _locks_checks.get(str(known_option[0]), null)
					if known_check != null and known_check.button_pressed:
						mission.locks_menu_actions.append(str(known_option[0]))
				for extra_action in _locks_extra_stored:
					if not mission.locks_menu_actions.has(extra_action):
						mission.locks_menu_actions.append(extra_action)
				_refresh_list()

func _save_all() -> void:
				# Правки формы уже в модели (через _on_form_changed).
				# v61: перед записью файла тексты миссий переводятся на ключи
				# локализации (mission_N, mission_N_description, mission_N_dialog_I_text
				# и т.д.), а сами тексты пишутся в GameData/Translations/<язык>.json.
				_localize_mission_texts()
				var error: Error = MissionScript.save_all(_missions)
				if error != OK:
					push_error("Не удалось сохранить missions.json: %s" % error_string(error))

var _selected_title_stored := ""
var _selected_description_stored := ""

func _field_value_or_stored(field_text: String, stored_value: String) -> String:
				# v61: поле показывает перевод ключа; неизменённое поле отдаёт
				# сохранённое значение (ключ), изменённое — новый текст.
				if not stored_value.is_empty() and field_text == LocX.t(stored_value):
					return stored_value
				return field_text

# --- Враги -----------------------------------------------------------------------

func _enemy_card_pool() -> Array[CardData]:
				return CardDatabase.get_enemy_cards(true)

func _refresh_enemy_picker() -> void:
				if not is_instance_valid(_enemy_picker):
					return
				_enemy_picker.clear()
				var index := 0
				for enemy_data in _enemy_card_pool():
					if enemy_data == null:
						continue
					_enemy_picker.add_item(LocX.t(enemy_data.title))
					_enemy_picker.set_item_metadata(index, enemy_data.database_id)
					index += 1

func _add_enemy_from_picker() -> void:
				var mission := _selected_mission()
				if mission == null or not is_instance_valid(_enemy_picker):
					return
				var selected_index := _enemy_picker.selected
				if selected_index < 0:
					return
				var enemy_id := str(_enemy_picker.get_item_metadata(selected_index))
				if not enemy_id.is_empty():
					mission.enemy_ids.append(enemy_id)
					_refresh_enemy_rows()

func _refresh_enemy_rows() -> void:
				if not is_instance_valid(_enemy_rows_box):
					return
				for child in _enemy_rows_box.get_children():
					_enemy_rows_box.remove_child(child)
					child.queue_free()
				var mission := _selected_mission()
				if mission == null:
					return
				var id_to_title: Dictionary = {}
				for enemy_data in _enemy_card_pool():
					if enemy_data != null:
						id_to_title[str(enemy_data.database_id)] = LocX.t(enemy_data.title)
				for enemy_index in mission.enemy_ids.size():
					var enemy_id := str(mission.enemy_ids[enemy_index])
					_enemy_rows_box.add_child(_make_enemy_entry(mission, enemy_index, enemy_id, str(id_to_title.get(enemy_id, enemy_id))))
				if mission.enemy_ids.is_empty():
					var empty_label := Label.new()
					empty_label.text = LocX.t("vragi_ne_zadany_boy_proydet_so_sluchaynymi_vragami")
					UiStyle.style_muted(empty_label, 13)
					_enemy_rows_box.add_child(empty_label)

# v45: строка врага с БОНУСАМИ параметров (0 = как в карте; +N / −N — прибавка/убавка).
func _make_enemy_entry(mission: MissionData, enemy_index: int, enemy_id: String, enemy_title: String) -> Control:
				var entry := VBoxContainer.new()
				entry.add_theme_constant_override("separation", 2)
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 10)
				entry.add_child(row)
				var enemy_label := Label.new()
				enemy_label.text = "%d. %s" % [enemy_index + 1, enemy_title]
				enemy_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				enemy_label.add_theme_font_size_override("font_size", 14)
				row.add_child(enemy_label)
				var remove_button := Button.new()
				remove_button.text = LocX.t("remove_row")
				remove_button.custom_minimum_size = Vector2(40, 32)
				remove_button.pressed.connect(func() -> void:
					AudioManager.play_sfx("click")
					var current := _selected_mission()
					if current != null and enemy_index < current.enemy_ids.size():
						current.enemy_ids.remove_at(enemy_index)
						_refresh_enemy_rows()
				)
				row.add_child(remove_button)
				var stats_row := HBoxContainer.new()
				stats_row.add_theme_constant_override("separation", 6)
				entry.add_child(stats_row)
				var stat_captions := {"attack": "+ Атака:", "defense": "+ HP:", "def_top": "+ Защ. сверху:", "def_front": "+ Защ. спереди:", "def_back": "+ Защ. сзади:"}
				for stat_key in ["attack", "defense", "def_top", "def_front", "def_back"]:
					var stat_caption := Label.new()
					stat_caption.text = LocX.t(str(stat_captions.get(stat_key, stat_key)))
					UiStyle.style_muted(stat_caption, 11)
					stats_row.add_child(stat_caption)
					var stat_spin := SpinBox.new()
					stat_spin.min_value = -999
					stat_spin.max_value = 999
					stat_spin.step = 1
					stat_spin.custom_minimum_size = Vector2(74, 28)
					stat_spin.tooltip_text = LocX.t("n_0_kak_v_karte_n_pribavka_n_ubavka")
					var stat_value := 0
					var saved_stats: Variant = mission.enemy_stats.get(enemy_id, {})
					if saved_stats is Dictionary:
						stat_value = int((saved_stats as Dictionary).get(stat_key, 0))
					stat_spin.value = stat_value
					stat_spin.value_changed.connect(func(new_value: float): _set_enemy_stat(mission, enemy_id, stat_key, int(new_value)))
					stats_row.add_child(stat_spin)
				return entry

func _set_enemy_stat(mission: MissionData, enemy_id: String, stat_key: String, stat_value: int) -> void:
				# v45: бонус параметра атакующей карты миссии (0 — бонуса нет).
				if stat_value == 0:
					if mission.enemy_stats.has(enemy_id):
						var stats_dict: Variant = mission.enemy_stats[enemy_id]
						if stats_dict is Dictionary:
							(stats_dict as Dictionary).erase(stat_key)
							if (stats_dict as Dictionary).is_empty():
								mission.enemy_stats.erase(enemy_id)
					return
				var stats_for_id: Variant = mission.enemy_stats.get(enemy_id, {})
				if not (stats_for_id is Dictionary):
					stats_for_id = {}
				(stats_for_id as Dictionary)[stat_key] = stat_value
				mission.enemy_stats[enemy_id] = stats_for_id

func _add_dialogue_line() -> void:
				var mission := _selected_mission()
				if mission == null:
					return
				mission.dialogues.append({"name": "", "photo": "", "text": ""})
				if not mission.use_dialogues:
					mission.use_dialogues = true
					_chk_dialogues.button_pressed = true
				_refresh_dialogue_rows()
				_refresh_battle_dialogue_rows()
				AudioManager.play_sfx("click")

func _refresh_dialogue_rows() -> void:
				if not is_instance_valid(_dialogue_rows_box):
					return
				for child in _dialogue_rows_box.get_children():
					_dialogue_rows_box.remove_child(child)
					child.queue_free()
				var mission := _selected_mission()
				if mission == null:
					return
				for dialogue_index in mission.dialogues.size():
					_dialogue_rows_box.add_child(_make_dialogue_row(mission, dialogue_index))

func _add_battle_dialogue_line() -> void:
				var mission := _selected_mission()
				if mission == null:
					return
				mission.battle_dialogues.append({"after_turn": 1, "name": "", "photo": "", "text": "", "image": ""})
				_refresh_battle_dialogue_rows()
				AudioManager.play_sfx("click")

func _refresh_battle_dialogue_rows() -> void:
				if not is_instance_valid(_battle_dialogue_rows_box):
					return
				for child in _battle_dialogue_rows_box.get_children():
					_battle_dialogue_rows_box.remove_child(child)
					child.queue_free()
				var mission := _selected_mission()
				if mission == null:
					return
				for battle_index in mission.battle_dialogues.size():
					_battle_dialogue_rows_box.add_child(_make_battle_dialogue_row(mission, battle_index))

func _make_battle_dialogue_row(mission: MissionData, battle_index: int) -> Control:
				var frame := PanelContainer.new()
				var frame_style := UiStyle.panel_style(UiStyle.COLOR_PANEL_2, 10)
				frame_style.content_margin_left = 10.0
				frame_style.content_margin_top = 8.0
				frame_style.content_margin_right = 10.0
				frame_style.content_margin_bottom = 8.0
				frame.add_theme_stylebox_override("panel", frame_style)
				var top_row := HBoxContainer.new()
				top_row.add_theme_constant_override("separation", 8)
				frame.add_child(top_row)
				var turn_caption := Label.new()
				turn_caption.text = LocX.t("posle_hoda_0_srazu_v_boyu")
				UiStyle.style_muted(turn_caption, 13)
				top_row.add_child(turn_caption)
				var turn_spin := SpinBox.new()
				# v47: ход 0 = реплика показывается СРАЗУ при входе на экран боя.
				turn_spin.min_value = 0
				turn_spin.max_value = 99
				turn_spin.step = 1
				turn_spin.custom_minimum_size = Vector2(90, 34)
				turn_spin.tooltip_text = LocX.t("n_0_pokazat_srazu_pri_vhode_v_boy_n_posle_n_go_hoda_protivnika")
				turn_spin.value = maxi(0, int(mission.battle_dialogues[battle_index].get("after_turn", 1)))
				turn_spin.value_changed.connect(func(value: float) -> void:
					if battle_index < mission.battle_dialogues.size():
						mission.battle_dialogues[battle_index]["after_turn"] = maxi(0, int(value))
				)
				top_row.add_child(turn_spin)
				var fields := VBoxContainer.new()
				fields.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				fields.add_theme_constant_override("separation", 4)
				top_row.add_child(fields)
				var name_row := HBoxContainer.new()
				name_row.add_theme_constant_override("separation", 8)
				fields.add_child(name_row)
				var name_caption := Label.new()
				name_caption.text = LocX.t("kto_govorit")
				UiStyle.style_muted(name_caption, 13)
				name_row.add_child(name_caption)
				var name_input := LineEdit.new()
				name_input.custom_minimum_size = Vector2(0, 34)
				name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				# v61: показываем перевод (если поле — ключ mission_N_...).
				var battle_stored_name := str(mission.battle_dialogues[battle_index].get("name", ""))
				name_input.text = LocX.t(battle_stored_name)
				name_input.text_changed.connect(func(text_value: String) -> void:
					if battle_index < mission.battle_dialogues.size():
						mission.battle_dialogues[battle_index]["name"] = _field_value_or_stored(text_value, battle_stored_name)
				)
				name_row.add_child(name_input)
				var text_row := HBoxContainer.new()
				text_row.add_theme_constant_override("separation", 8)
				fields.add_child(text_row)
				var text_caption := Label.new()
				text_caption.text = LocX.t("tekst")
				UiStyle.style_muted(text_caption, 13)
				text_row.add_child(text_caption)
				var text_input := LineEdit.new()
				text_input.custom_minimum_size = Vector2(0, 34)
				text_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				# v61: показываем перевод (если поле — ключ mission_N_...).
				var battle_stored_text := str(mission.battle_dialogues[battle_index].get("text", ""))
				text_input.text = LocX.t(battle_stored_text)
				text_input.text_changed.connect(func(text_value: String) -> void:
					if battle_index < mission.battle_dialogues.size():
						mission.battle_dialogues[battle_index]["text"] = _field_value_or_stored(text_value, battle_stored_text)
				)
				text_row.add_child(text_input)
				var photo_row := HBoxContainer.new()
				photo_row.add_theme_constant_override("separation", 8)
				fields.add_child(photo_row)
				var photo_caption := Label.new()
				photo_caption.text = LocX.t("foto_put")
				UiStyle.style_muted(photo_caption, 13)
				photo_row.add_child(photo_caption)
				var photo_input := LineEdit.new()
				photo_input.custom_minimum_size = Vector2(0, 34)
				photo_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				photo_input.text = str(mission.battle_dialogues[battle_index].get("photo", ""))
				photo_input.text_changed.connect(func(text_value: String) -> void:
					if battle_index < mission.battle_dialogues.size():
						mission.battle_dialogues[battle_index]["photo"] = text_value
				)
				photo_row.add_child(photo_input)
				# v45: у фото БОЕВОГО диалога тоже есть ВЫБОР ФАЙЛА (как у диалога до боя).
				var photo_browse := Button.new()
				photo_browse.text = LocX.t("fayl")
				photo_browse.custom_minimum_size = Vector2(110, 34)
				photo_browse.pressed.connect(_browse_photo_file.bind(photo_input))
				photo_row.add_child(photo_browse)
				# v47: отдельная КАРТИНКА реплики — большая картинка над окном диалога.
				var image_row := HBoxContainer.new()
				image_row.add_theme_constant_override("separation", 8)
				fields.add_child(image_row)
				var image_caption := Label.new()
				image_caption.text = LocX.t("kartinka_put")
				UiStyle.style_muted(image_caption, 13)
				image_row.add_child(image_caption)
				var image_input := LineEdit.new()
				image_input.custom_minimum_size = Vector2(0, 34)
				image_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				image_input.placeholder_text = LocX.t("bolshaya_kartinka_repliki_neobyazatelno")
				image_input.text = str(mission.battle_dialogues[battle_index].get("image", ""))
				image_input.text_changed.connect(func(text_value: String) -> void:
					if battle_index < mission.battle_dialogues.size():
						mission.battle_dialogues[battle_index]["image"] = text_value
				)
				image_row.add_child(image_input)
				var image_browse := Button.new()
				image_browse.text = LocX.t("fayl")
				image_browse.custom_minimum_size = Vector2(110, 34)
				image_browse.pressed.connect(_browse_photo_file.bind(image_input))
				image_row.add_child(image_browse)
				var remove_button := Button.new()
				remove_button.text = LocX.t("remove_row")
				remove_button.custom_minimum_size = Vector2(40, 40)
				remove_button.pressed.connect(func() -> void:
					if battle_index < mission.battle_dialogues.size():
						mission.battle_dialogues.remove_at(battle_index)
						_refresh_battle_dialogue_rows()
				)
				top_row.add_child(remove_button)
				return frame

func _make_dialogue_row(mission: MissionData, dialogue_index: int) -> Control:
				var frame := PanelContainer.new()
				var frame_style := UiStyle.panel_style(UiStyle.COLOR_PANEL_2, 10)
				frame_style.content_margin_left = 10.0
				frame_style.content_margin_top = 8.0
				frame_style.content_margin_right = 10.0
				frame_style.content_margin_bottom = 8.0
				frame.add_theme_stylebox_override("panel", frame_style)
				var top_row := HBoxContainer.new()
				top_row.add_theme_constant_override("separation", 8)
				frame.add_child(top_row)
				var number_label := Label.new()
				number_label.text = "%d." % (dialogue_index + 1)
				number_label.add_theme_font_size_override("font_size", 14)
				number_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				top_row.add_child(number_label)
				# Фото говорящего (мини-превью) + путь.
				var photo := TextureRect.new()
				photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				photo.custom_minimum_size = Vector2(64, 80)
				photo.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				top_row.add_child(photo)
				var fields := VBoxContainer.new()
				fields.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				fields.add_theme_constant_override("separation", 4)
				top_row.add_child(fields)
				var name_row := HBoxContainer.new()
				name_row.add_theme_constant_override("separation", 8)
				fields.add_child(name_row)
				var name_caption := Label.new()
				name_caption.text = LocX.t("kto_govorit")
				UiStyle.style_muted(name_caption, 13)
				name_row.add_child(name_caption)
				var name_input := LineEdit.new()
				name_input.custom_minimum_size = Vector2(0, 34)
				name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				# v61: показываем перевод (если поле — ключ mission_N_...).
				var dialogue_stored_name := str(mission.dialogues[dialogue_index].get("name", ""))
				name_input.text = LocX.t(dialogue_stored_name)
				name_row.add_child(name_input)
				var photo_row := HBoxContainer.new()
				photo_row.add_theme_constant_override("separation", 8)
				fields.add_child(photo_row)
				var photo_caption := Label.new()
				photo_caption.text = LocX.t("foto")
				UiStyle.style_muted(photo_caption, 13)
				photo_row.add_child(photo_caption)
				var photo_input := LineEdit.new()
				photo_input.custom_minimum_size = Vector2(0, 34)
				photo_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				photo_input.placeholder_text = LocX.t("put_k_foto_govoryaschego")
				photo_input.text = str(mission.dialogues[dialogue_index].get("photo", ""))
				photo_row.add_child(photo_input)
				var photo_browse := Button.new()
				photo_browse.text = LocX.t("fayl")
				photo_browse.custom_minimum_size = Vector2(110, 34)
				photo_browse.pressed.connect(_browse_photo_file.bind(photo_input))
				photo_row.add_child(photo_browse)
				# v52: КАРТИНКА РЕПЛИКИ (показывается в диалогах обучения меню).
				var image_row := HBoxContainer.new()
				image_row.add_theme_constant_override("separation", 8)
				fields.add_child(image_row)
				var image_caption := Label.new()
				image_caption.text = LocX.t("line_image")
				UiStyle.style_muted(image_caption, 13)
				image_row.add_child(image_caption)
				var image_input := LineEdit.new()
				image_input.custom_minimum_size = Vector2(0, 34)
				image_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				image_input.placeholder_text = LocX.t("path_to_the_line_image")
				image_input.text = str(mission.dialogues[dialogue_index].get("image", ""))
				image_row.add_child(image_input)
				var image_browse := Button.new()
				image_browse.text = LocX.t("fayl")
				image_browse.custom_minimum_size = Vector2(110, 34)
				image_browse.pressed.connect(_browse_photo_file.bind(image_input))
				image_row.add_child(image_browse)
				var text_input := LineEdit.new()
				text_input.custom_minimum_size = Vector2(0, 34)
				text_input.placeholder_text = LocX.t("tekst_repliki")
				# v61: показываем перевод (если поле — ключ mission_N_...).
				var dialogue_stored_text := str(mission.dialogues[dialogue_index].get("text", ""))
				text_input.text = LocX.t(dialogue_stored_text)
				fields.add_child(text_input)

				# v50: ГДЕ ПОКАЗАТЬ РЕПЛИКУ — до боя или в меню/пункте меню (обучение).
				var where_row := HBoxContainer.new()
				where_row.add_theme_constant_override("separation", 8)
				fields.add_child(where_row)
				var where_caption := Label.new()
				where_caption.text = LocX.t("where_to_show")
				UiStyle.style_muted(where_caption, 13)
				where_row.add_child(where_caption)
				var where_picker := OptionButton.new()
				where_picker.custom_minimum_size = Vector2(320, 34)
				for where_option in Global.MENU_DIALOGUE_WHERE:
						where_picker.add_item(LocX.t(_where_label(str(where_option))))
				var current_where := str(mission.dialogues[dialogue_index].get("where", "")).strip_edges()
				var where_index: int = Global.MENU_DIALOGUE_WHERE.find(current_where)
				where_picker.selected = where_index if where_index >= 0 else 0
				where_picker.item_selected.connect(func(item_index: int) -> void:
					if dialogue_index < mission.dialogues.size():
						mission.dialogues[dialogue_index]["where"] = str(Global.MENU_DIALOGUE_WHERE[clampi(item_index, 0, Global.MENU_DIALOGUE_WHERE.size() - 1)])
				)
				where_row.add_child(where_picker)
				# Кнопки строки: вверх / вниз / удалить.
				var buttons := VBoxContainer.new()
				buttons.add_theme_constant_override("separation", 4)
				top_row.add_child(buttons)
				var move_up := Button.new()
				move_up.text = LocX.t("arrow_up")
				move_up.custom_minimum_size = Vector2(36, 30)
				move_up.pressed.connect(func() -> void:
					var current := _selected_mission()
					if current != null and dialogue_index > 0:
						var line: Dictionary = current.dialogues[dialogue_index]
						current.dialogues.remove_at(dialogue_index)
						current.dialogues.insert(dialogue_index - 1, line)
						_refresh_dialogue_rows()
						_refresh_battle_dialogue_rows()
				)
				buttons.add_child(move_up)
				var move_down := Button.new()
				move_down.text = LocX.t("arrow_down")
				move_down.custom_minimum_size = Vector2(36, 30)
				move_down.pressed.connect(func() -> void:
					var current := _selected_mission()
					if current != null and dialogue_index < current.dialogues.size() - 1:
						var line: Dictionary = current.dialogues[dialogue_index]
						current.dialogues.remove_at(dialogue_index)
						current.dialogues.insert(dialogue_index + 1, line)
						_refresh_dialogue_rows()
						_refresh_battle_dialogue_rows()
				)
				buttons.add_child(move_down)
				var remove_line := Button.new()
				remove_line.text = LocX.t("remove_row")
				remove_line.custom_minimum_size = Vector2(36, 30)
				remove_line.pressed.connect(func() -> void:
					var current := _selected_mission()
					if current != null and dialogue_index < current.dialogues.size():
						current.dialogues.remove_at(dialogue_index)
						_refresh_dialogue_rows()
						_refresh_battle_dialogue_rows()
				)
				buttons.add_child(remove_line)
				# Обновление модели и мини-превью фото.
				var commit := func() -> void:
					if dialogue_index < mission.dialogues.size():
						mission.dialogues[dialogue_index] = {
							# v61: неизменённые текстовые поля отдают сохранённый КЛЮЧ,
							# изменённые — новый текст (ключ появится при сохранении).
							"name": _field_value_or_stored(name_input.text, dialogue_stored_name),
							"photo": photo_input.text.strip_edges(),
							"text": _field_value_or_stored(text_input.text, dialogue_stored_text),
							"where": str(mission.dialogues[dialogue_index].get("where", "")),
							"image": image_input.text.strip_edges(),
						}
						photo.texture = MissionScript.load_texture(photo_input.text.strip_edges())
				name_input.text_changed.connect(func(_text: String) -> void: commit.call())
				photo_input.text_changed.connect(func(_text: String) -> void: commit.call())
				text_input.text_changed.connect(func(_text: String) -> void: commit.call())
				image_input.text_changed.connect(func(_text: String) -> void: commit.call())
				photo.texture = MissionScript.load_texture(str(mission.dialogues[dialogue_index].get("photo", "")))
				return frame


# --- v42: ТРЕБОВАНИЯ, МУЗЫКА, КАРТЫ ИГРОКА, ВЫБОР ФАЙЛОВ -----------------------

func _requirement_index(requirement: String) -> int:
				match str(requirement).strip_edges():
					"milf":
						return 1
					"teen":
						return 2
					"single":
						return 3
					_:
						return 0

func _requirement_value(index: int) -> String:
				match int(index):
					1:
						return "milf"
					2:
						return "teen"
					3:
						return "single"
					_:
						return ""

func _player_card_pool() -> Array[CardData]:
				var pool: Array[CardData] = []
				for card_data in CardDatabase.get_player_cards(true):
					if card_data != null and not card_data.is_team_special and card_data.defense <= 0:
						pool.append(card_data)
				return pool

func _refresh_player_picker() -> void:
				if not is_instance_valid(_player_picker):
					return
				var selected_id := ""
				if _player_picker.selected >= 0:
					selected_id = str(_player_picker.get_item_metadata(_player_picker.selected))
				_player_picker.clear()
				var index := 0
				for player_data in _player_card_pool():
					if player_data == null:
						continue
					_player_picker.add_item(LocX.t(player_data.title))
					_player_picker.set_item_metadata(index, player_data.database_id)
					if str(player_data.database_id) == selected_id:
						_player_picker.select(index)
					index += 1

func _add_player_card_from_picker() -> void:
				var mission := _selected_mission()
				if mission == null or not is_instance_valid(_player_picker):
					return
				var selected_index := _player_picker.selected
				if selected_index < 0:
					return
				var card_id := str(_player_picker.get_item_metadata(selected_index))
				if not card_id.is_empty():
					mission.player_card_ids.append(card_id)
					_refresh_player_rows()
					AudioManager.play_sfx("click")

func _refresh_player_rows() -> void:
				if not is_instance_valid(_player_rows_box):
					return
				for child in _player_rows_box.get_children():
					_player_rows_box.remove_child(child)
					child.queue_free()
				var mission := _selected_mission()
				if mission == null:
					return
				var id_to_title: Dictionary = {}
				for player_data in _player_card_pool():
					if player_data != null:
						id_to_title[str(player_data.database_id)] = LocX.t(player_data.title)
				for card_index in mission.player_card_ids.size():
					var card_id := str(mission.player_card_ids[card_index])
					var row := HBoxContainer.new()
					row.add_theme_constant_override("separation", 10)
					var card_label := Label.new()
					card_label.text = "%d. %s" % [card_index + 1, str(id_to_title.get(card_id, card_id))]
					card_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					card_label.add_theme_font_size_override("font_size", 14)
					row.add_child(card_label)
					var remove_button := Button.new()
					remove_button.text = LocX.t("remove_row")
					remove_button.custom_minimum_size = Vector2(40, 32)
					remove_button.pressed.connect(func() -> void:
						var current := _selected_mission()
						if current != null and card_index < current.player_card_ids.size():
							current.player_card_ids.remove_at(card_index)
							_refresh_player_rows()
					)
					row.add_child(remove_button)
					_player_rows_box.add_child(row)

func _browse_file(target: LineEdit, filters: PackedStringArray) -> void:
				# v42: путь к фото/фону/музыке выбирается ДИАЛОГОМ ФАЙЛА, не вручную.
				if is_instance_valid(_file_dialog):
					_file_dialog.queue_free()
				_file_dialog = FileDialog.new()
				_file_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
				_file_dialog.access = FileDialog.ACCESS_FILESYSTEM
				_file_dialog.min_size = Vector2(760, 500)
				_file_dialog.filters = filters
				_file_dialog_target = target
				var start_dir := Global.get_game_data_directory()
				if not DirAccess.dir_exists_absolute(start_dir):
					start_dir = ProjectSettings.globalize_path("res://")
				_file_dialog.current_dir = start_dir
				_file_dialog.file_selected.connect(_on_file_selected)
				add_child(_file_dialog)
				_file_dialog.popup_centered()

func _on_file_selected(selected_path: String) -> void:
				if is_instance_valid(_file_dialog_target):
					var chosen_path := _normalize_chosen_path(selected_path)
					_file_dialog_target.text = chosen_path
					# v45: программная установка .text НЕ вызывает text_changed —
					# из-за этого выбранный через диалог файл НЕ попадал в модель
					# (особенно у фото реплик: текст обновлялся, а миссия — нет).
					_file_dialog_target.text_changed.emit(chosen_path)
					_on_form_changed("")

func _normalize_chosen_path(chosen_path: String) -> String:
				# Переносимые пути: под папкой проекта — res://, под GameData — gamedata://,
				# остальное — абсолютный путь (его игра тоже умеет читать).
				var path := str(chosen_path).strip_edges()
				var res_global := ProjectSettings.globalize_path("res://")
				if not res_global.is_empty() and path.begins_with(res_global):
					return "res://" + path.substr(res_global.length())
				var game_dir := Global.get_game_data_directory()
				if not game_dir.is_empty() and path.begins_with(game_dir):
					return "gamedata://" + path.substr(game_dir.length()).lstrip("/")
				return path

func _browse_background_file() -> void:
				_browse_file(_inp_background, PackedStringArray(["*.png ; PNG картинки", "*.jpg, *.jpeg ; JPG картинки", "*.webp ; WebP картинки"]))

func _browse_dialogue_background_file() -> void:
				# v45: выбор файла для фона диалога до боя.
				_browse_file(_inp_dialogue_background, PackedStringArray(["*.png ; PNG картинки", "*.jpg, *.jpeg ; JPG картинки", "*.webp ; WebP картинки"]))

func _browse_music_file() -> void:
				_browse_file(_inp_music, PackedStringArray(["*.ogg ; Ogg аудио", "*.mp3 ; MP3 аудио", "*.wav ; WAV аудио"]))

func _browse_photo_file(target: LineEdit) -> void:
				_browse_file(target, PackedStringArray(["*.png ; PNG картинки", "*.jpg, *.jpeg ; JPG картинки", "*.webp ; WebP картинки"]))

func _where_label(where: String) -> String:
				# v50: подписи выбора «ГДЕ ПОКАЗАТЬ» у реплики диалога до боя.
				match str(where).strip_edges():
					"menu":
						return LocX.t("in_the_main_menu")
					"shop":
						return LocX.t("in_the_shop")
					"collection":
						return LocX.t("in_the_collection")
					"room":
						return LocX.t("in_the_player_room")
					"deck":
						return LocX.t("in_the_deck_builder")
					# v135: казино и забег — новые места показа реплики.
					"casino":
						return LocX.t("in_the_casino")
					"run_round":
						return LocX.t("between_run_rounds")
					_:
						return LocX.t("before_battle")
# --- v61: КЛЮЧИ ЛОКАЛИЗАЦИИ ДЛЯ ТЕКСТОВ МИССИЙ ---------------------------------
# Пользователь называет миссию по-русски, а в файлах локализации появляются
# ключи: mission_1 (название), mission_1_description (описание),
# mission_1_dialog_1_name / mission_1_dialog_1_text (диалоги до боя),
# mission_1_battle_dialog_1_name / mission_1_battle_dialog_1_text (боевые
# диалоги). Сами тексты пишутся в GameData/Translations/<язык>.json — папка
# рядом с игрой, доступна на запись и в экспортированном билде. Номер миссии
# выдаётся один раз и сохраняется (ключи хранятся прямо в полях миссии),
# поэтому тексты не «переезжают» между ключами при повторных сохранениях.
# Все экраны (кампания, бой, диалоги) уже показывают тексты через LocX.t(),
# поэтому подстановка перевода работает без правок других файлов.

const MISSION_KEY_PATTERN := "^mission_[0-9]+(_[a-z0-9_]+)?$"

func _is_mission_key(value: String) -> bool:
	# Похоже ли значение на ключ миссии (mission_5, mission_5_dialog_2_text…).
	var regex := RegEx.new()
	regex.compile(MISSION_KEY_PATTERN)
	return regex.search(value.strip_edges()) != null

func _key_number(value: String) -> int:
	var regex := RegEx.new()
	regex.compile("^mission_([0-9]+)(_|$)")
	var found := regex.search(value.strip_edges())
	if found != null:
		return int(found.get_string(1))
	return 0

func _existing_mission_key_number(mission: MissionData) -> int:
	# Номер ключа, уже назначенный миссии (по любому из её ключей).
	for value in [mission.title, mission.description]:
		var number := _key_number(str(value))
		if number > 0:
			return number
	for dialogue_line in mission.dialogues:
		for field in ["name", "text"]:
			var number := _key_number(str(dialogue_line.get(field, "")))
			if number > 0:
				return number
	for battle_line in mission.battle_dialogues:
		for field in ["name", "text"]:
			var number := _key_number(str(battle_line.get(field, "")))
			if number > 0:
				return number
	return 0

func _next_mission_key_number() -> int:
	# Следующий свободный номер: больше всех занятых (номера не переиспользуются).
	var max_number := 0
	for mission in _missions:
		if mission == null:
			continue
		max_number = maxi(max_number, _existing_mission_key_number(mission))
	return max_number + 1

func _localize_plain_text(mission: MissionData, field: String, key: String) -> bool:
	# Название/описание: сырой текст -> ключ локализации + запись во все языки.
	var value := str(mission.get(field)).strip_edges()
	if value.is_empty():
		return false
	if _is_mission_key(value):
		return false
	if LocX.has_game_key(value) or LocX.t(value) != value:
		# Значение уже является готовым ключом локализации (старые миссии).
		return false
	LocX.set_game_translation(key, value)
	mission.set(field, key)
	return true

func _localize_dialog_text(line: Dictionary, field: String, key: String) -> bool:
	# Имя говорящего/текст реплики: сырой текст -> ключ + запись во все языки.
	var value := str(line.get(field, "")).strip_edges()
	if value.is_empty():
		return false
	if _is_mission_key(value):
		return false
	if LocX.has_game_key(value) or LocX.t(value) != value:
		return false
	LocX.set_game_translation(key, value)
	line[field] = key
	return true

func _localize_mission_texts() -> void:
	var next_number := _next_mission_key_number()
	var created_any := false
	for mission in _missions:
		if mission == null:
			continue
		var number := _existing_mission_key_number(mission)
		if number <= 0:
			# Новая (или ещё не ключёванная) миссия получает свой номер.
			number = next_number
			next_number += 1
		var base := "mission_%d" % number
		created_any = _localize_plain_text(mission, "title", base) or created_any
		created_any = _localize_plain_text(mission, "description", base + "_description") or created_any
		for dialogue_index in mission.dialogues.size():
			var dialogue_line: Dictionary = mission.dialogues[dialogue_index]
			created_any = _localize_dialog_text(dialogue_line, "name", "%s_dialog_%d_name" % [base, dialogue_index + 1]) or created_any
			created_any = _localize_dialog_text(dialogue_line, "text", "%s_dialog_%d_text" % [base, dialogue_index + 1]) or created_any
		for battle_index in mission.battle_dialogues.size():
			var battle_line: Dictionary = mission.battle_dialogues[battle_index]
			created_any = _localize_dialog_text(battle_line, "name", "%s_battle_dialog_%d_name" % [base, battle_index + 1]) or created_any
			created_any = _localize_dialog_text(battle_line, "text", "%s_battle_dialog_%d_text" % [base, battle_index + 1]) or created_any
	if created_any:
		# Свежие строки видны всем экранам сразу, без перезапуска.
		LocX.clear_cache()

# --- v78: ЗАМКИ МЕНЮ СПИСКОМ С ГАЛОЧКАМИ ---------------------------------------

func _refresh_screen_theme() -> void:
	# v78: перекраска экрана при переключении светлой/тёмной темы.
	ThemeManager.apply(self)

func _store_locks_selection(mission: MissionData) -> void:
	# Запоминаем сторонние действия замков (не из стандартного списка),
	# затем строим галочки по выбранной миссии.
	_locks_extra_stored.clear()
	if mission != null:
		for lock_action in mission.locks_menu_actions:
			var safe_action := str(lock_action).strip_edges()
			var known := false
			for known_option in MENU_ACTION_OPTIONS:
				if str(known_option[0]) == safe_action:
					known = true
					break
			if not known and not safe_action.is_empty():
				_locks_extra_stored.append(safe_action)
	_refresh_locks_checks()

func _refresh_locks_checks() -> void:
	if not is_instance_valid(_locks_box):
		return
	_locks_checks.clear()
	for child in _locks_box.get_children():
		_locks_box.remove_child(child)
		child.queue_free()
	var mission := _selected_mission()
	for action_option in MENU_ACTION_OPTIONS:
		var action_name := str(action_option[0])
		var check := CheckBox.new()
		check.text = LocX.t(str(action_option[1]))
		check.add_theme_font_size_override("font_size", 14)
		check.button_pressed = mission != null and mission.locks_menu_actions.has(action_name)
		check.toggled.connect(func(_pressed: bool) -> void: _on_form_changed(""))
		_locks_checks[action_name] = check
		_locks_box.add_child(check)
	if _locks_extra_stored.size() > 0:
		var extras_label := Label.new()
		extras_label.text = LocX.t("locks_menu_extra_actions") + " " + ", ".join(_locks_extra_stored)
		UiStyle.style_muted(extras_label, 12)
		_locks_box.add_child(extras_label)
