# v165: ВОЗВРАТ В НАЧАТЫЙ БОЙ ЗАБЕГА/СТАВКИ — если бой начат (вышли из него в
# главное меню через паузу), пункты «ЗАБЕГ»/«КАЗИНО» открывают сцену боя ПРЯМО
# (раунд пересобирается с начала, как кнопка «ЗАНОВО» в паузе), а не меню до
# боя: Global хранит миссию, флаг боя, колоду забега и номер раунда.
# v150: ПРОГРЕВ СКРИПТА КАБИНЕТА ДО КЛИКА (_warm_player_room_script): PlayerRoom.gd (5600+ строк) с зависимостями компилируется ЗАРАНЕЕ — во время показа лого интро (если интро — статичная картинка) или сразу после интро/при появлении меню; раньше компиляция шла внутри load() ПРЯМО В КАДРЕ КЛИКА по кнопке «КОМНАТА ИГРОКА» и задерживала открытие экрана загрузки кабинета (лаг «до анимации загрузки»). Дополняет подзагрузку обложек v149 (prime_collection_cover_warmup при интро). Функционал не изменился.
# v99: ОТСТУПЫ — ТАБУЛЯЦИЯ (сняты предупреждения редактора Godot)
# v98: КАЗИНО — ОТДЕЛЬНЫЙ РЕЖИМ В ГЛАВНОМ МЕНЮ (новый пункт «КАЗИНО» рядом с «ЗАБЕГ»): экран ставки Casino.gd открывается в режиме ставки (Global.casino_screen_mode). # # v86: пункт меню КАЗИНО стал ЗАБЕГОМ (отдельный режим); ставки «КАЗИНО» теперь кнопкой В БОЮ.
# v84: в главном меню пункт КАЗИНО (ставка и забег); после боя казино экран казино открывается автоматически (auto_open_menu_screen == "casino").
# v80: ИНТРО: видео И КАРТИНКИ (assets/Intro) — единый плейлист ПО ПОРЯДКУ ФАЙЛОВ (.ogv/.png/.jpg/.jpeg/.webp по алфавиту имён); картинка висит INTRO_IMAGE_SECONDS=3 сек, скип как у видео (ПРОБЕЛ/ESC/ENTER/клик) без надписи; следующий файл интро предзагружается в кэш заранее.
# v75: hotfix — добавлены const MissionScript и var _menu_buttons (потерянные вставки v74): Godot 4.7.2 падал с «Identifier not declared».
# v74: кнопки главного меню запираются миссиями (locks_menu в редакторе миссий); обучение-реплики миссии снимают замок после показа всех этапов; пересчёт замков при возврате из под-экранов.
# v70: после победы в миссии кнопка «ПРОДОЛЖИТЬ» возвращает в главное меню и сразу открывает кампанию (Global.auto_open_menu_screen);
# v63: ОТСТУПЫ ПЕРЕВЕДЕНЫ НА ТАБУЛЯЦИЮ (ранговое отображение, структура парсера сохранена); v61: интро — ТОЛЬКО при первом входе в меню за запуск (Global.intro_played_this_launch); надпись «пропустить интро» удалена (скип пробелом/ESC/ENTER/кликом остался); музыка меню включается после интро, не во время видео;
# v59: ключи локализации — ЛАТИНСКИЕ snake_case (menu_* и русские фразы в пунктах меню заменены на латинские ключи); v52: ИНТРО-ВИДЕО при запуске — assets/Intro по алфавиту; скип ПРОБЕЛОМ/ESC/ENTER/кликом (Godot играет .ogv).; v54: исправлено затенение переменной background локальной переменной интро (SHADOWED_VARIABLE) — переименована в intro_background.
extends Control
## ГЛАВНОЕ МЕНЮ — блок слева.
## v27: тема применяется и к самому меню (apply + register_refresh);
## заголовок — menu_title из LocX (BLACKED.stone); пункт комнаты игрока
## переведён на ключ menu_room (КОМНАТА ИГРОКА, капсом).
## v26: строки меню берутся у автозагрузчика Loc (оригинальные
## переводы), при их отсутствии — из группированных файлов LocX
## (res://Translations/<язык>.json). Список языков — по файлам
## res://Translations (все 5 языков), папка res://Localization больше
## не сканируется: она принадлежит автозагрузчику Loc.
##   - Заголовок слева сверху, выровнен по левому краю.
##   - Пункты меню — КРУПНЫЕ БЕЛЫЕ БУКВЫ (без рамок и подложек): сама надпись
##     является кнопкой, при наведении подсвечивается золотом. Вертикальный
##     столбец у ЛЕВОГО края экрана.
##   - Кнопка смены языка — в ЛЕВОМ НИЖНЕМ углу, прижата к нижнему краю
##     окна якорями (не «висит» выше при растянутом окне).
##   - Фон — стандартная НЕПРОНИЦАЕМАЯ подложка (градиент + мягкий свет);
##     если в настройках фоновых рисунков выбрано своё изображение, оно
##     рисуется поверх стандартного фона.
## Старые принудительные правила интерфейса (InterfaceEditor, «монитонная»
## тема) удалены из Global — раскладка и стиль меню заданы только этим кодом
## и UiStyle.

var background: ColorRect
var title_label: Label
var menu_row: VBoxContainer
var language_box: HBoxContainer
var language_button: Button
var language_icon: TextureRect
var language_fallback_label: Label
var current_sub_menu: Control = null
# v74 (добавлено в v75): кнопки меню по action-именам — для замков.
var _menu_buttons: Dictionary = {}

const DEFAULT_LANGUAGE_ORDER := ["ru", "en", "ar", "es", "zh"]

const UiStyle := preload("res://Scripts/UiStyle.gd")
# v74 (добавлено в v75): миссии с «замками меню» правятся в редакторе миссий.
const MissionScript := preload("res://Scripts/MissionData.gd")

const MENU_ITEMS := [
	# v42: КАМПАНИЯ и РЕДАКТОР МИССИЙ — наверх списка (режим стал основным).
	{"key": "campaign", "action": "campaign"},
	# v86: ЗАБЕГ — отдельный режим в главном меню (ставки «КАЗИНО» теперь В БОЮ).
	{"key": "menu_run", "action": "casino"},
	# v98: КАЗИНО — ОТДЕЛЬНЫЙ РЕЖИМ (отзыв): ставка → случайные карты игрока
	# против случайных карт врага + случайные дебафы; победа удваивает ставку.
	{"key": "menu_casino", "action": "casino_mode"},
	{"key": "menu_start", "action": "start"},
	# v179: ВЫЖИВАНИЕ — отдельный режим: одна бесконечная битва с фазами
	# (враг выкладывает всё больше карт за ход), награда растёт с фазой.
	{"key": "menu_survival", "action": "survival"},
	{"key": "menu_shop", "action": "shop"},
	{"key": "menu_collection", "action": "collection"},
	{"key": "menu_room", "action": "player_room"},
	{"key": "menu_editor", "action": "editor"},
	{"key": "menu_teams", "action": "teams"},
	# v44: РЕДАКТОР МИССИЙ опущен ВНИЗ — к редактору карт и команд.
	{"key": "mission_editor", "action": "mission_editor"},
	{"key": "menu_settings", "action": "settings"},
	{"key": "menu_exit", "action": "exit"}
]

func _ready() -> void:
	# v189: вход в главное меню — отложенные сохранения пишутся сразу.
	Global.flush_pending_saves()
	# v61: МУЗЫКА МЕНЮ запускается ПОСЛЕ решения об интро (см. _maybe_play_intro):
	# при запуске игры интро-видео идёт БЕЗ музыки, музыка включается только
	# когда игрок попадает в меню (после интро или сразу, если интро уже шло).
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiStyle.make_theme()
	_build_main_menu()
	# v27: перекрашиваем меню под текущую тему и подписываемся на её
	# смену — раньше главное меню оставалось в старой теме после
	# переключения в настройках или в меню паузы.
	ThemeManager.register_refresh(_refresh_theme)
	ThemeManager.apply(self)
	if not Loc.language_changed.is_connected(_refresh_language):
		Loc.language_changed.connect(_refresh_language)
	# v50: реплики обучения «В главном меню» показываются сразу после загрузки.
	call_deferred("_maybe_show_menu_dialogue")
	# v52: ИНТРО-ВИДЕО — до него реплики обучения ждут (см. _maybe_show_menu_dialogue).
	call_deferred("_maybe_play_intro")
	# v70: «ПРОДОЛЖИТЬ» после победы в миссии — сразу открываем кампанию.
	# v84: бой казино возвращает в КАЗИНО (Global.auto_open_menu_screen).
	if Global.auto_open_menu_screen == "campaign":
		Global.auto_open_menu_screen = ""
		call_deferred("_open_sub_menu", "res://Scripts/Campaign.gd", true)
	elif Global.auto_open_menu_screen == "casino":
		Global.auto_open_menu_screen = ""
		call_deferred("_open_sub_menu", "res://Scripts/Casino.gd", true)

func _maybe_show_menu_dialogue() -> void:
	# v52: пока идёт интро, реплики обучения ждут его окончания.
	if _intro_active:
		call_deferred("_maybe_show_menu_dialogue")
		return
	var dialogue_lines: Array = Global.take_menu_dialogues("menu")
	if dialogue_lines.is_empty():
		return
	MenuDialogueOverlay.show_over(self, dialogue_lines)

func _build_main_menu() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

	background = ColorRect.new()
	background.name = "MainMenuBackground"
	background.color = UiStyle.COLOR_BG
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.z_index = -20
	# Стандартная НЕПРОНИЦАЕМАЯ подложка: непрозрачный градиент + перехват
	# мыши (см. UiStyle.add_standard_background).
	UiStyle.add_standard_background(background)
	add_child(background)
	Global.register_ui_screen(self, "main_menu", background)

	title_label = Label.new()
	title_label.name = "MainMenuTitle"
	# v27: заголовок — из системы LocX, там задано имя игры BLACKED.stone.
	title_label.text = LocX.t("menu_title")
	title_label.position = Vector2(86, 56)
	title_label.size = Vector2(980, 96)
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiStyle.style_heading(title_label, 62)
	add_child(title_label)

	# Пункты меню — ВЕРТИКАЛЬНЫЙ СТОЛБЕЦ КРУПНЫХ БЕЛЫХ БУКВ У ЛЕВОГО КРАЯ.
	menu_row = VBoxContainer.new()
	menu_row.name = "MainMenuItems"
	menu_row.position = Vector2(86, 196)
	menu_row.size = Vector2(520, 560)
	# v179: пунктов стало 13 (добавлено «ВЫЖИВАНИЕ») — зазор 16 → 12, чтобы
	# столбец (13×54 + 12×12 = 846px от y=196 до 1042) помещался по высоте 1080.
	menu_row.add_theme_constant_override("separation", 12)
	add_child(menu_row)

	for item in MENU_ITEMS:
		_add_menu_item(str(item.key), str(item.action))

	language_box = HBoxContainer.new()
	language_box.name = "MainMenuLanguageSelector"
	# Прижата к ЛЕВОМУ НИЖНЕМУ углу ЯКОРЯМИ: при любом размере окна
	# флажок остаётся у самого низа, а не «висит» на фиксированной высоте.
	language_box.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	language_box.offset_left = 22.0
	language_box.offset_right = 102.0
	language_box.offset_top = -68.0
	language_box.offset_bottom = -24.0
	language_box.add_theme_constant_override("separation", 0)
	add_child(language_box)

	language_button = Button.new()
	language_button.name = "LanguageFlagButton"
	language_button.flat = true
	language_button.focus_mode = Control.FOCUS_NONE
	language_button.custom_minimum_size = Vector2(64, 38)
	language_button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for style_name in ["normal", "hover", "pressed", "focus", "disabled"]:
		language_button.add_theme_stylebox_override(style_name, StyleBoxEmpty.new())
	language_button.pressed.connect(_cycle_language)
	language_box.add_child(language_button)

	language_icon = TextureRect.new()
	language_icon.name = "ActiveLanguageFlag"
	language_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	language_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	language_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	language_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	language_icon.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	language_button.add_child(language_icon)

	language_fallback_label = Label.new()
	language_fallback_label.name = "LanguageCodeFallback"
	language_fallback_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	language_fallback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	language_fallback_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	language_fallback_label.add_theme_font_size_override("font_size", 18)
	language_fallback_label.add_theme_color_override("font_color", Color.WHITE)
	language_fallback_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	language_button.add_child(language_fallback_label)
	_refresh_language_button()

func _add_menu_item(text_key: String, action_name: String) -> void:
	var button := Button.new()
	button.name = "MenuItem%s" % action_name.to_pascal_case()
	button.text = _menu_text(text_key)
	# КРУПНЫЕ БЕЛЫЕ БУКВЫ вместо кнопок с рамкой: без подложек и границ,
	# при наведении надпись подсвечивается (UiStyle.apply_text_button_style).
	button.custom_minimum_size = Vector2(0, 54)
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	button.focus_mode = Control.FOCUS_NONE
	button.alignment = HORIZONTAL_ALIGNMENT_LEFT
	UiStyle.apply_text_button_style(button, 30)
	# v74: кнопка запирается миссией (locks_menu в редакторе миссий):
	# замок снимается, когда миссия пройдена или её обучение-реплики
	# показаны целиком (см. _locked_menu_actions).
	_menu_buttons[action_name] = button
	_refresh_menu_locks()
	button.pressed.connect(func() -> void:
		AudioManager.play_sfx("click")
		_handle_menu_action(action_name)
	)
	menu_row.add_child(button)


# v74: пересчитать замки кнопок — вызывается при построении меню и при
# возврате из под-экранов (миссия могла быть пройдена/пропущена).
func _refresh_menu_locks() -> void:
	var locked := _locked_menu_actions()
	for action in _menu_buttons.keys():
		var button: Button = _menu_buttons[action]
		if not is_instance_valid(button):
			continue
		var is_locked: bool = locked.has(str(action))
		button.disabled = is_locked
		button.tooltip_text = LocX.t("menu_locked_until_mission") if is_locked else ""


# v74: какие кнопки меню заперты миссиями. Миссия БЕЗ врагов (обучение
# репликами) считается выполненной, когда все её реплики для экранов
# показаны (этапы в campaign_done.json); миссия с боем — после победы.
# v188: кэш замков на КАДР — _locked_menu_actions перебирает все миссии; в пределах кадра
# результат неизменен. Логика «миссия без врагов + все реплики показаны = замок снят» та же.
var _locked_menu_actions_cache: Dictionary = {}
var _locked_menu_actions_frame: int = -1

func _locked_menu_actions() -> Dictionary:
	var current_frame := Engine.get_process_frames()
	if _locked_menu_actions_frame == current_frame:
		return _locked_menu_actions_cache
	var locked := {}
	for mission in MissionScript.load_all():
		if mission == null or mission.locks_menu_actions.is_empty():
			continue
		var released := Global.is_campaign_mission_completed(mission.id)
		if not released and mission.enemy_ids.is_empty() and mission.use_dialogues:
			var menu_total := 0
			for dialogue_line in mission.dialogues:
				if not str(dialogue_line.get("where", "")).strip_edges().is_empty():
					menu_total += 1
			if menu_total > 0 and Global.get_campaign_mission_stages(mission.id) >= menu_total:
				released = true
		if released:
			continue
		for lock_action in mission.locks_menu_actions:
			var safe_action := str(lock_action).strip_edges()
			if not safe_action.is_empty():
				locked[safe_action] = true
	_locked_menu_actions_cache = locked
	_locked_menu_actions_frame = current_frame
	return locked

func _handle_menu_action(action_name: String) -> void:
	match action_name:
		"start":
			# v179: обычный бой — свои правила (колода 10, рука 6, у врага 6 карт).
			Global.battle_mode = "standard"
			_change_scene("res://DeckBuilder.tscn")
		# v179: ВЫЖИВАНИЕ — тот же экран выбора карт, что и перед обычным боем
		# (DeckBuilder), но бой идёт по правилам выживания (см. Battle.gd).
		"survival":
			# v181: есть сохранённое выживание — продолжить с того же хода или завершить с наградой.
			if Global.has_survival_save():
				_show_survival_resume_dialog()
				return
			Global.battle_mode = "survival"
			_change_scene("res://DeckBuilder.tscn")
		"shop":
			_change_scene("res://Shop.tscn")
		"player_room":
			_open_sub_menu("res://Scripts/PlayerRoom.gd", true)
		"collection":
			_open_sub_menu("res://CardLibrary.gd", true)
		"editor":
			_open_sub_menu("res://Scripts/CardEditor.gd", false)
		"teams":
			_open_sub_menu("res://Scripts/TeamEditor.gd", true)
		# v41: кампания и редактор миссий.
		"campaign":
			_open_sub_menu("res://Scripts/Campaign.gd", true)
		# v84: казино (ставка / забег).
		"casino":
			# v165: если бой забега/ставки НАЧАТ (вышли из боя в меню) — пункт
			# «ЗАБЕГ» возвращает ПРЯМО В БОЙ текущего раунда, а не в меню до него.
			if _try_resume_casino_battle():
				return
			_open_sub_menu("res://Scripts/Casino.gd", true)
		# v98: КАЗИНО — отдельный режим: экран ставки, случайные карты,
		# случайные дебафы. Экран тот же (Casino.gd), но открывается
		# в режиме ставки через Global.casino_screen_mode = "casino".
		"casino_mode":
			if _try_resume_casino_battle():
				return
			Global.casino_screen_mode = "casino"
			_open_sub_menu("res://Scripts/Casino.gd", true)
		"mission_editor":
			_open_sub_menu("res://Scripts/MissionEditor.gd", true)
		"settings":
			_open_sub_menu("res://Scripts/SettingsMenu.gd", true)
		"exit":
			# v189: выход из игры — отложенные сохранения пишутся до quit().
			Global.flush_pending_saves()
			get_tree().quit()

func _change_scene(scene_path: String) -> void:
	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("Не удалось открыть сцену %s: %s" % [scene_path, error_string(error)])

# v165: ВОЗВРАТ В НАЧАТЫЙ БОЙ ЗАБЕГА/СТАВКИ. Флаг Global.casino_battle_active
# снимается только ПОСЛЕ результата боя; при выходе из боя в меню паузой он
# остаётся поднятым, а Global хранит миссию боя и колоду забега. Тогда пункт
# «ЗАБЕГ»/«КАЗИНО» открывает сцену боя напрямую — как «ЗАНОВО» в паузе боя:
# раунд пересобирается Battle.gd из Global-состояния. Если сцена боя не
# открылась — флаг снимаем и открываем меню забега как раньше.
func _try_resume_casino_battle() -> bool:
	if not Global.casino_battle_active:
		return false
	var battle_mission: Dictionary = Global.campaign_mission if Global.campaign_mission is Dictionary else {}
	if not battle_mission.has("casino_modifiers"):
		return false
	var packed_scene: PackedScene = null
	if ResourceLoader.load_threaded_get_status("res://battle.tscn") == ResourceLoader.THREAD_LOAD_LOADED:
		packed_scene = ResourceLoader.load_threaded_get("res://battle.tscn")
	var error := OK
	if packed_scene != null:
		error = get_tree().change_scene_to_packed(packed_scene)
	else:
		error = get_tree().change_scene_to_file("res://battle.tscn")
	if error != OK:
		push_error("Не удалось вернуться в бой забега: %s" % error_string(error))
		Global.casino_battle_active = false
		return false
	return true

func _open_sub_menu(script_path: String, has_closed_signal: bool) -> void:
	if is_instance_valid(current_sub_menu):
		return
	menu_row.hide()
	language_box.hide()
	# v16: скрывается и заголовок — иначе он просвечивает над оверлеем
	# кабинета игрока и других подменю.
	if is_instance_valid(title_label):
		title_label.hide()
	var menu_script: Script = load(script_path) as Script
	if menu_script == null:
		push_error("Не удалось загрузить меню: " + script_path)
		menu_row.show()
		language_box.show()
		return
	current_sub_menu = menu_script.new() as Control
	if current_sub_menu == null:
		push_error("Скрипт меню должен наследоваться от Control: " + script_path)
		menu_row.show()
		language_box.show()
		return
	add_child(current_sub_menu)
	# v42: подписываемся на tree_exited ВСЕГДА — защита от экранов, которые
	# забыли освободить себя (баг выхода из кампании/редактора миссий):
	# при уходе с экрана меню гарантированно возвращается.
	current_sub_menu.tree_exited.connect(_on_sub_menu_closed)
	if has_closed_signal and current_sub_menu.has_signal("closed"):
		current_sub_menu.connect("closed", _on_sub_menu_closed)
	# v66: страховка от «приплюснутого» экрана: пресет «на всё окно»
	# переприменяется ПОСЛЕ кадра, когда родитель уже уложен. Раньше экран,
	# открытый в переходный момент разметки, мог застыть сплющенным до
	# ручного растягивания окна.
	call_deferred("_refit_sub_menu", current_sub_menu)

func _refit_sub_menu(menu: Control) -> void:
	if is_instance_valid(menu) and menu.is_inside_tree():
		menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _on_sub_menu_closed() -> void:
	# v42: экран мог остаться в дереве (кампания/редактор миссий не
	# освобождали себя) — освобождаем и сбрасываем состояние меню.
	# Обработчик идемпотентен: и closed, и tree_exited ведут сюда.
	if is_instance_valid(current_sub_menu):
		current_sub_menu.queue_free()
	current_sub_menu = null
	if is_inside_tree():
		menu_row.show()
		language_box.show()
		if is_instance_valid(title_label):
			title_label.show()
	# v74: после возврата из кампании/редактора пересчитать замки кнопок
	# (миссия могла быть пройдена, пропущена читом или кнопкой СКИП).
	_refresh_menu_locks()

func _refresh_language() -> void:
	# Обновляем уже созданные элементы. Пересборка всего дерева меню при смене
	# языка создавала второй набор контролов до queue_free() старого и давала
	# заметное мерцание/лишнюю нагрузку при открытии меню.
	if is_instance_valid(title_label):
		title_label.text = LocX.t("menu_title")
	if is_instance_valid(menu_row):
		for index in range(mini(menu_row.get_child_count(), MENU_ITEMS.size())):
			var button := menu_row.get_child(index) as Button
			if button != null:
				var menu_key := str(MENU_ITEMS[index].key)
				button.text = _menu_text(menu_key)
	_refresh_language_button()

func _refresh_theme() -> void:
	# v27: перекраска главного меню при смене светлой/тёмной темы.
	ThemeManager.apply(self)

func _menu_text(key: String) -> String:
	# v28: приоритет у группированных файлов Translations и встроенного
	# словаря LocX — они не зависят от наличия файлов у автозагрузчика
	# Loc. Сам Loc используется как резерв для незнакомых ключей.
	var x_text := LocX.t(key)
	if not x_text.is_empty() and x_text != key:
		return x_text
	var loc_text = Loc.get_text(key)
	if loc_text != null and str(loc_text) != key and not str(loc_text).is_empty():
		return str(loc_text)
	return x_text

func _get_supported_languages() -> Array[String]:
	# v28: переключатель языка больше НЕ требует файлов локализации.
	# Пять штатных языков (ru, en, ar, es, zh) доступны всегда — их
	# переводы встроены в LocX, а файлы res://Translations/<lang>.json
	# служат необязательным обновлением строк. Дополнительные .json из
	# папки Translations по-прежнему подхватываются в конец списка.
	var languages: Array[String] = []
	for preferred in DEFAULT_LANGUAGE_ORDER:
		languages.append(str(preferred))
	if DirAccess.dir_exists_absolute("res://Translations"):
		var language_files := DirAccess.get_files_at("res://Translations")
		language_files.sort()
		for file_name in language_files:
			if not str(file_name).to_lower().ends_with(".json"):
				continue
			var code := str(file_name).get_basename().to_lower()
			if not code.is_empty() and not languages.has(code):
				languages.append(code)
	return languages

func _cycle_language() -> void:
	var languages := _get_supported_languages()
	if languages.is_empty():
		return
	var current_index := languages.find(str(Loc.current_lang).to_lower())
	if current_index < 0:
		current_index = 0
	var next_language := languages[(current_index + 1) % languages.size()]
	AudioManager.play_sfx("click")
	Loc.load_language(next_language)
	# v28: если у автозагрузчика Loc нет СВОИХ файлов локализации
	# (например, удалена старая папка Localization) — он может не сменить
	# язык. Тогда ставим язык принудительно: все строки меню, паузы и
	# прочих экранов берутся из Translations/LocX и переводятся и без
	# файлов Loc.
	if str(Loc.get("current_lang")).to_lower() != next_language:
		Loc.set("current_lang", next_language)
	_refresh_language()

func _refresh_language_button() -> void:
	if not is_instance_valid(language_button):
		return
	var language_code := str(Loc.current_lang).to_lower()
	var flag_path := "res://assets/Localizations/%s.png" % language_code
	var flag_texture: Texture2D = null
	if ResourceLoader.exists(flag_path):
		flag_texture = load(flag_path) as Texture2D
	if is_instance_valid(language_icon):
		language_icon.texture = flag_texture
		language_icon.visible = is_instance_valid(flag_texture)
	if is_instance_valid(language_fallback_label):
		language_fallback_label.text = language_code.to_upper()
		language_fallback_label.visible = not is_instance_valid(flag_texture)
	language_button.tooltip_text = "%s — %s" % [_menu_text("settings_lang"), language_code.to_upper()]

func _unhandled_input(event: InputEvent) -> void:
	# v52: ИНТРО скипается ПРОБЕЛОМ / ESC / ENTER или кликом мыши;
	# ESC во время интро НЕ закрывает игру (только скипает видео).
	if _intro_active:
		var skip_requested := false
		if event is InputEventKey and event.pressed and not event.echo:
				skip_requested = event.keycode == KEY_SPACE or event.keycode == KEY_ESCAPE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER
		elif event is InputEventMouseButton and event.pressed:
				skip_requested = true
		if skip_requested:
				get_viewport().set_input_as_handled()
				_skip_intro()
				return
	# v187: САМОПРОВЕРКА — F8 в главном меню (не во время интро и без открытого подэкрана):
	# тесты чистых формул боя (Scripts/SelfTest.gd). Отчёт GameData/selftest_report.txt,
	# baseline формул GameData/formula_baseline.json (первый запуск его записывает).
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F8 and not _intro_active and current_sub_menu == null:
		var menu_viewport := get_viewport()
		if menu_viewport != null:
			menu_viewport.set_input_as_handled()
		var selftest_script: GDScript = load("res://Scripts/SelfTest.gd") as GDScript
		if selftest_script != null:
			var counts: Variant = selftest_script.call("run_formula_tests")
			if counts is Dictionary:
				_show_toast(str((counts as Dictionary).get("summary", "")))
		return
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE and current_sub_menu == null:
		# Вьюпорт сохраняем ДО quit(): узел может покинуть дерево.
		var viewport := get_viewport()
		if viewport != null:
			viewport.set_input_as_handled()
		# v189: выход из игры по ESC — отложенные сохранения пишутся до quit().
		Global.flush_pending_saves()
		get_tree().quit()
# --- v52: ИНТРО-ВИДЕО (assets/Intro, по алфавиту); v80: видео И КАРТИНКИ ------

var _intro_layer: CanvasLayer = null
var _intro_player: VideoStreamPlayer = null
var _intro_items: Array[Dictionary] = [] # v80: [{path, kind}] — видео и картинки одним плейлистом по порядку файлов
var _intro_index: int = 0
var _intro_active := false
# v80: слой картинки интро, счётчик поколения показа и длительность показа
var _intro_image_rect: TextureRect = null
var _intro_image_seq: int = 0
const INTRO_IMAGE_SECONDS := 3.0

func _maybe_play_intro() -> void:
	# v61: интро — ТОЛЬКО при ПЕРВОМ входе в меню за запуск игры. MainMenu
	# пересоздаётся при каждом выходе из кабинета/боя/магазина, и раньше
	# интро играло заново при каждом возврате в меню. Флаг в автозагрузке
	# Global сбрасывается только при перезапуске игры.
	if Global.intro_played_this_launch:
		_start_menu_music()
		return
	_intro_items = _scan_intro_files()
	Global.intro_played_this_launch = true
	if _intro_items.is_empty():
		_start_menu_music()
		return
	_intro_active = true
	_intro_layer = CanvasLayer.new()
	_intro_layer.layer = 1000
	add_child(_intro_layer)
	# v54: локальная переменная background затеняла ПОЛЕ КЛАССА background
	# (строка 25) — SHADOWED_VARIABLE, при предупреждениях «как ошибка»
	# MainMenu.gd не компилировался. Переименована в intro_background.
	var intro_background := ColorRect.new()
	intro_background.color = Color.BLACK
	intro_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_layer.add_child(intro_background)
	_intro_player = VideoStreamPlayer.new()
	_intro_player.expand = true
	_intro_player.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_layer.add_child(_intro_player)
	# v80: слой КАРТИНОК интро — кадр на весь экран, висит несколько секунд.
	_intro_image_rect = TextureRect.new()
	_intro_image_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_intro_image_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_intro_image_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_intro_image_rect.visible = false
	_intro_layer.add_child(_intro_image_rect)
	# v61: надпись «пропустить интро…» УБРАНА (по запросу). Скип остаётся:
	# ПРОБЕЛ / ESC / ENTER / клик мышью — см. _unhandled_input.
	# v149: ПОДЗАГРУЗКА КАБИНЕТА ВО ВРЕМЯ ИНТРО (отзыв №1: «пусть подзагрузка
	# кабинета игрока идёт во время интро при входе, пока показывается лого»):
	# фоновый поток расшифровывает обложки коллекции, ПОКА ЛОГО НА ЭКРАНЕ —
	# Global._process (идёт всегда) складывает готовые текстуры в общий кэш
	# CardDatabase. К моменту входа в кабинет обложки уже расшифрованы:
	# вход не ждёт PNG — а расшифровка на главном потоке и была главной
	# частью «лага» запуска кабинета. Повторный вызов безопасен: уже
	# поставленное в очередь не дублируется, готовое в кэше пропускается.
	CardDatabase.prime_collection_cover_warmup()
	_intro_player.finished.connect(_on_intro_clip_finished)
	_play_intro_item()
	# v150: если интро начинается со СТАТИЧНОЙ КАРТИНКИ (лого) — скрипт
	# кабинета компилируется прямо во время показа лого (это незаметно:
	# картинка статична). Для ВИДЕО-интро прогрев откладывается до конца
	# интро (_stop_intro) — компиляция не заикает первые кадры видео.
	if not _intro_items.is_empty() and String(_intro_items[0]["kind"]) == "image":
		_warm_player_room_script()

var _menu_music_started := false

func _start_menu_music() -> void:
	# v61: музыка меню включается ОДИН раз при попадании в меню — не во время
	# видео-интро и не заново при каждом возврате в меню (AudioManager сам не
	# дублирует трек, но перезапускать его вызовом play_music не нужно).
	if _menu_music_started:
		return
	_menu_music_started = true
	AudioManager.play_music("menu_music")
	# v150: меню показано (или вот-вот покажется после интро) — прогреваем
	# скрипт кабинета заранее, пока игрок смотрит кнопки: клик по кнопке
	# «КОМНАТА ИГРОКА» получит готовый скрипт из кэша мгновенно.
	_warm_player_room_script()

func _warm_player_room_script() -> void:
	# v150: ПРОГРЕВ СКРИПТА КАБИНЕТА ДО КЛИКА — устраняет «лаг ДО открытия
	# анимации загрузки» при ПЕРВОМ входе в кабинет за запуск игры.
	# PlayerRoom.gd — крупнейший скрипт проекта (5600+ строк), а вместе с
	# зависимостями (PackOpeningZone.gd, CardFragmentsFX.gd, PackItem.gd,
	# DragVisual.gd) — ~8300 строк. Раньше всё это компилировалось внутри
	# load() ПРЯМО В КАДРЕ КЛИКА по кнопке «КОМНАТА ИГРОКА» (_open_sub_menu):
	# пока идёт компиляция, экран загрузки кабинета физически не может
	# появиться. Теперь скрипт компилируется ЗАРАНЕЕ — пока игрок смотрит
	# лого интро или кнопки меню; клик берёт скрипт из кэша мгновенно.
	# Идемпотентно: повторный load() возвращает закэшированный ресурс.
	# Гонок с _open_sub_menu нет: и клик, и прогрев — главный поток.
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if load("res://Scripts/PlayerRoom.gd") == null:
		return
	# v188: дальше — по одному тяжёлому скрипту за кадр (Casino.gd, Campaign.gd, CardLibrary.gd):
	# раньше каждый из них компилировался в кадре ПЕРВОГО открытия своего экрана.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if load("res://Scripts/Casino.gd") == null:
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if load("res://Scripts/Campaign.gd") == null:
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if load("res://CardLibrary.gd") == null:
		return

func _scan_intro_files() -> Array[Dictionary]:
	# v52: видео из assets/Intro играют ПО АЛФАВИТУ. Godot воспроизводит
	# Theora (.ogv) — как перевести mp4/webm в .ogv, написано в CHANGES.txt.
	# v80: в плейлист интро добавлены КАРТИНКИ (.png/.jpg/.jpeg/.webp) из той
	# же папки; порядок проигрывания и прогрузки — ПО ПОРЯДКУ ФАЙЛОВ (по
	# алфавиту имён), тип файла роли не играет.
	var result: Array[Dictionary] = []
	var intro_dir := DirAccess.open("res://assets/Intro")
	if intro_dir == null:
		return result
	intro_dir.list_dir_begin()
	var file_name := intro_dir.get_next()
	while file_name != "":
		if not intro_dir.current_is_dir():
			var lower_name := file_name.to_lower()
			var item_path := "res://assets/Intro/" + file_name
			if lower_name.ends_with(".ogv"):
				result.append({"path": item_path, "kind": "video"})
			elif (lower_name.ends_with(".png") or lower_name.ends_with(".jpg")
						or lower_name.ends_with(".jpeg") or lower_name.ends_with(".webp")):
				result.append({"path": item_path, "kind": "image"})
		file_name = intro_dir.get_next()
	intro_dir.list_dir_end()
	result.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return String(a["path"]) < String(b["path"])
	)
	return result

func _play_intro_item() -> void:
	# v80: ПРИОРИТЕТ ПРОГРУЗКИ ПО ПОРЯДКУ ФАЙЛОВ — следующий файл интро
	# заранее подгружается в кэш, пока играет/висит текущий.
	_preload_intro_item(_intro_index + 1)
	if _intro_index >= _intro_items.size():
		_stop_intro()
		return
	var item: Dictionary = _intro_items[_intro_index]
	if String(item["kind"]) == "image":
		_play_intro_image(String(item["path"]))
	else:
		_play_intro_video(String(item["path"]))

func _play_intro_video(path: String) -> void:
	var stream := load(path) as VideoStream
	if stream == null:
		_intro_index += 1
		_play_intro_item()
		return
	if is_instance_valid(_intro_image_rect):
		_intro_image_rect.visible = false
	_intro_player.stream = stream
	_intro_player.play()

func _play_intro_image(path: String) -> void:
	# v80: картинка висит несколько секунд; скип — как у видео
	# (ПРОБЕЛ/ESC/ENTER/клик), без надписи. Таймер гасится счётчиком
	# поколения при выходе/скипе интро.
	var tex := load(path) as Texture2D
	if tex == null:
		_intro_index += 1
		_play_intro_item()
		return
	if is_instance_valid(_intro_player):
		_intro_player.stop()
	if is_instance_valid(_intro_image_rect):
		_intro_image_rect.texture = tex
		_intro_image_rect.visible = true
	_intro_image_seq += 1
	var image_seq := _intro_image_seq
	get_tree().create_timer(INTRO_IMAGE_SECONDS).timeout.connect(func() -> void:
		if _intro_active and image_seq == _intro_image_seq:
			_on_intro_clip_finished()
	)

func _preload_intro_item(index: int) -> void:
	if index < 0 or index >= _intro_items.size():
		return
	var preload_path := String(_intro_items[index]["path"])
	if ResourceLoader.has_cached(preload_path):
		return
	load(preload_path)

func _on_intro_clip_finished() -> void:
	_intro_index += 1
	if _intro_index >= _intro_items.size():
		_stop_intro()
	else:
		_play_intro_item()

func _stop_intro() -> void:
	_intro_active = false
	_intro_image_seq += 1 # v80: гасим таймер показа картинки
	if is_instance_valid(_intro_player):
		_intro_player.stop()
	if is_instance_valid(_intro_layer):
		_intro_layer.queue_free()
	_intro_layer = null
	_intro_player = null
	_intro_image_rect = null
	# v61: интро закончилось (доигралось или скипнуто) — теперь включается
	# музыка меню.
	_start_menu_music()

func _skip_intro() -> void:
	if not _intro_active:
		return
	AudioManager.play_sfx("click")
	_stop_intro()

# v181: СОХРАНЁННОЕ ВЫЖИВАНИЕ — пункт «ВЫЖИВАНИЕ» предлагает продолжить с того же
# хода (Battle.gd восстанавливает снимок) или завершить забег с наградой.
var _survival_dialog_layer: Control = null

func _show_survival_resume_dialog() -> void:
	if _survival_dialog_layer != null and is_instance_valid(_survival_dialog_layer):
		return
	var dialog_layer := Control.new()
	dialog_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dialog_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_layer.z_index = 120
	var dim := Panel.new()
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim_style := StyleBoxFlat.new()
	dim_style.bg_color = ThemeManager.backdrop_color(0.45)
	dim_style.set_border_width_all(0)
	dim_style.set_corner_radius_all(0)
	dim.add_theme_stylebox_override("panel", dim_style)
	dialog_layer.add_child(dim)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	dialog_layer.add_child(center)
	var panel := PanelContainer.new()
	var panel_bg := ThemeManager.c("panel")
	panel_bg.a = 0.98
	panel.add_theme_stylebox_override("panel", Global.make_metallic_stylebox(panel_bg, ThemeManager.c("accent"), 2, 12, 12))
	center.add_child(panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 12)
	column.custom_minimum_size = Vector2(420, 0)
	panel.add_child(column)
	var title := Label.new()
	title.text = LocX.t("survival_resume_title")
	UiStyle.style_heading(title, 22)
	title.add_theme_color_override("font_color", ThemeManager.c("accent"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(title)
	var saved_turns := int(Global.survival_save.get("turns_survived", 0))
	var saved_phase := int(Global.survival_save.get("phase", 1))
	var body := Label.new()
	body.text = LocX.t("survival_resume_body_d_d") % [saved_turns, saved_phase]
	body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body.custom_minimum_size = Vector2(390, 0)
	body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_muted(body, 15)
	body.add_theme_color_override("font_color", ThemeManager.c("text"))
	column.add_child(body)
	var breakdown := Global.survival_reward_breakdown(saved_turns, saved_phase)
	var reward_line: String = LocX.t("survival_resume_reward_d_d") % [int(breakdown.get("bbucks", 0)), int(breakdown.get("material", 0))]
	var pack_rarity := int(breakdown.get("pack_rarity", -1))
	if pack_rarity >= 0:
		reward_line += " · " + LocX.t("survival_resume_pack_s") % LocX.t(["common_2", "silver_2", "gold_2"][clampi(pack_rarity, 0, 2)])
	var reward_label := Label.new()
	reward_label.text = reward_line
	reward_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	reward_label.custom_minimum_size = Vector2(390, 0)
	reward_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_muted(reward_label, 14)
	reward_label.add_theme_color_override("font_color", ThemeManager.c("accent"))
	column.add_child(reward_label)
	var make_dialog_button := func(text_value: String, callback: Callable):
		var btn := Button.new()
		btn.text = text_value
		btn.custom_minimum_size = Vector2(360, 46)
		btn.add_theme_font_size_override("font_size", 18)
		btn.pressed.connect(func():
			AudioManager.play_sfx("click")
			callback.call()
		)
		column.add_child(btn)
	make_dialog_button.call(LocX.t("survival_resume_continue_d_d") % [saved_turns, saved_phase], _survival_dialog_resume)
	make_dialog_button.call(LocX.t("survival_resume_finish"), _survival_dialog_finish_with_reward)
	make_dialog_button.call(LocX.t("cancel_2"), _close_survival_dialog)
	add_child(dialog_layer)
	_survival_dialog_layer = dialog_layer

func _close_survival_dialog() -> void:
	if _survival_dialog_layer != null and is_instance_valid(_survival_dialog_layer):
		_survival_dialog_layer.queue_free()
	_survival_dialog_layer = null

# Продолжить: снимок остаётся в Global, колоду/копии восстанавливает Battle.gd.
func _survival_dialog_resume() -> void:
	_close_survival_dialog()
	Global.battle_mode = "survival"
	# v100: как перед обычным боем — чистые флаги миссии/забега.
	Global.campaign_mission = {}
	Global.battle_player_deck_override.clear()
	Global.casino_battle_active = false
	Global.casino_battle_meta = {}
	_open_battle_scene()

# Завершить сохранённый забег с наградой (та же формула, что в бою).
func _survival_dialog_finish_with_reward() -> void:
	var snapshot := Global.take_survival_snapshot()
	var dead_raw: Variant = snapshot.get("dead", [])
	var reward := Global.grant_survival_rewards(int(snapshot.get("turns_survived", 0)), int(snapshot.get("phase", 1)), (dead_raw as Array).size() if dead_raw is Array else 0)
	_close_survival_dialog()
	_show_toast(LocX.t("survival_finished_toast_d_d") % [int(reward.get("total_bbucks", 0)), int(reward.get("total_matter", 0))])

func _open_battle_scene() -> bool:
	var packed_scene: PackedScene = null
	if ResourceLoader.load_threaded_get_status("res://battle.tscn") == ResourceLoader.THREAD_LOAD_LOADED:
		packed_scene = ResourceLoader.load_threaded_get("res://battle.tscn")
	var error := OK
	if packed_scene != null:
		error = get_tree().change_scene_to_packed(packed_scene)
	else:
		error = get_tree().change_scene_to_file("res://battle.tscn")
	if error != OK:
		push_error("Не удалось открыть бой выживания: %s" % error_string(error))
		return false
	return true

# v181: короткое сообщение поверх меню (награда за завершённый забег).
func _show_toast(text_value: String) -> void:
	var toast := PanelContainer.new()
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.z_index = 300
	var panel_bg := ThemeManager.c("panel")
	panel_bg.a = 0.96
	toast.add_theme_stylebox_override("panel", Global.make_metallic_stylebox(panel_bg, ThemeManager.c("accent"), 2, 10, 10))
	var label := Label.new()
	label.text = text_value
	UiStyle.style_heading(label, 18)
	label.add_theme_color_override("font_color", ThemeManager.c("accent"))
	toast.add_child(label)
	add_child(toast)
	await get_tree().process_frame
	if not is_instance_valid(toast):
		return
	toast.position = Vector2((size.x - toast.size.x) * 0.5, 90.0)
	var tween := create_tween()
	tween.tween_interval(5.0)
	tween.tween_property(toast, "modulate:a", 0.0, 0.8)
	tween.tween_callback(toast.queue_free)


