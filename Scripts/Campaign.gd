# v148: МИПМАПЫ крупных изображений (отзыв №3, паттерн v146): фон диалога перед миссией и фото говорящих получают фильтр TEXTURE_FILTER_LINEAR_WITH_MIPMAPS (мипмапы генерирует MissionData.load_texture). # v100: кампания — перед миссией сбрасываются колода-аренда забега и карты-аренды.
# v90: параметр tooltip_value/tooltip_name вместо tooltip_text — больше не затеняют свойство Control.tooltip_text (предупреждения SHADOWED_VARIABLE_BASE_CLASS в _make_icon_tile/_make_card_icon_tile). Игровая логика не менялась.
# v84: ИСПРАВЛЕНИЕ v83 — callable координатора больше НЕ биндит карту (bind + call(self) давали «Expected 1 argument(s)» и краш при выборе миссии); _on_map_detail_opened получает карту через аргумент call(self).
# v83: ОКНА МИССИЙ БОЛЬШЕ НЕ НАКЛАДЫВАЮТСЯ — при выборе другого кружка (в том числе в другой кампании) и при открытии любого другого окна (выбор карт, диалог, запуск миссии) предыдущее окно миссии закрывается; каждой картой назначен общий «координатор» закрытия (CampaignMap.detail_opened_callback + Campaign._map_canvases).
# v82: КАРТА ЗАДАНИЙ — миссии показываются КРУЖКАМИ, соединёнными линиями (цепочка и ветки кампании); запертые миссии видны с замком (больше не прячутся); наведение на кружок — краткое описание; клик — окно миссии с полным описанием, требованиями, врагами, наградой и кнопкой «НАЧАТЬ МИССИЮ»; клик по пустому месту или ESC закрывает окно.
# v80: кнопка СКИП убрана из меню выбора задания — в панели миссии осталась только кнопка начала миссии (пропуск обучения остался в меню паузы боя).
# v79: корень диалога миссии помечен tm_dialog_root — экранная тема не перекрашивает диалоговое окно при переключении инверсии диалогов.
# v78: экран кампании следует теме; запертые миссии скрыты с экрана, пока не откроются (миссии с СКИПОМ видны).
# v76: структурный ремонт отступов — блок «if where != "" ...» в _queue_menu_dialogues (:372) возвращён с 6 лишних табов на уровень тела for; логика не тронута.
# v74: экран кампании группирует миссии по кампаниям (заголовок + прогресс), ЛИНИИ-СВЯЗЬ только внутри кампании, разблокировка по «порядку» (ветки с одним номером открываются вместе), кнопка СКИП, реплики обучения несут id миссии.
# v73: аудит — удалены мёртвый _open_editor, _bench_flash_status_picker и константа EditorUi.
# v72: цепь миссий открывается последовательно; чит ownb пропускает следующую миссию; авто-запуск следующей миссии после «ПРОДОЛЖИТЬ»; плитка копии в пикере не уменьшается (200x280).
# v68: затухание невыбранных карт в пикере миссии СЛАБЕЕ (0.72 вместо 0.55) — единый формат с выбором карт перед боем.
# v68: затухание невыбранных карт в пикере миссии СЛАБЕЕ (0.72 вместо 0.55) — единый формат с выбором карт перед боем.
# v66: пикер миссии — карты размером КАК ПЕРЕД БОЕМ (200x280 вместо 150x210) и отступы внутри прокрутки: при наведении карта растёт на 5% и у ЛЕВОГО СТОЛБЦА больше не срезается краем прокрутки;
# v61: окно диалога миссии ИНВЕРСИРУЕТ тему (ThemeManager.dialog_window_style) + инверсный цвет текста; # v60: латинский ключ unknown_speaker вместо «???» в диалогах кампании; # v59: ключи локализации — ЛАТИНСКИЕ snake_case (весь текст кампании и пикера); v58: клик по КАРТЕ копии выбирает её (setup() возвращал карте STOP и съедал клики — выбор шёл только с подложки); копии в списке и плитка/крупная карта после замены показывают СВОЮ обложку и СВОЮ схему (meta copy_uid ДО setup); у копии в информации — ЕЁ опыт; ESC = НАЗАД (окно копии -> пикер -> редактор -> диалог -> в меню); v57: ПКМ по карте пикера — ВИЗУАЛЬНЫЙ СПИСОК КОПИЙ (картами, с уровнем и опытом): бой пойдёт той копией, на которую кликнули (выбор по UID, deck_card_copy_uids); v56: счётчик энергии сверху карты не показывается; ПКМ по карте открывает информацию.
# v47: сцена боя ПРЕДЗАГРУЖАЕТСЯ во время диалога до боя (быстрее старт боя).
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Control
## v41: ЭКРАН КАМПАНИИ — карта заданий (миссий) с фиксированными наградами,
## врагами и фоном. Миссии хранятся в GameData/missions.json и правятся
## «РЕДАКТОРОМ МИССИЙ» (кнопка на этом экране и пункт главного меню).
##
## «НАЧАТЬ» запускает диалоги миссии (если они есть и включены) и открывает
## бой: враги миссии, фон миссии, фиксированные награды за победу.

signal closed

const MissionScript := preload("res://Scripts/MissionData.gd")
const UiStyle := preload("res://Scripts/UiStyle.gd")
const CardCatalogGridScript := preload("res://Scripts/CardCatalogGrid.gd")   # v193: сетка карт с ленивой сборкой

var _missions: Array[MissionData] = []
var _map_canvases: Array[Control] = []
var _list_box: VBoxContainer = null
var _missions_scroll: ScrollContainer = null
var _editor: Control = null
# Оверлей диалогов: [{"name", "photo", "text"}], индекс текущей реплики.
var _dialogue_root: Control = null
# v47: предзагрузка сцены боя во время диалога до боя.
var _battle_preload_started := false
var _dialogue_lines: Array[Dictionary] = []
var _dialogue_index: int = 0
# v72: буфер ввода чита «ownb» и подпись его срабатывания.
var _cheat_buffer: String = ""
var _cheat_status_label: Label = null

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
				Global.register_ui_screen(self, "campaign", bg)
				# v78: экран кампании следует светлой/тёмной теме.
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
				back.text = LocX.t("to_menu")
				back.custom_minimum_size = Vector2(140, 44)
				back.pressed.connect(func() -> void:
								AudioManager.play_sfx("click")
								# v83: уход с экрана закрывает все окна миссий.
								_close_all_map_popups()
								closed.emit()
								# v42: экран ОБЯЗАН освободить себя — раньше оставался в дереве
								# и перекрывал главное меню после «выхода».
								queue_free()
				)
				header.add_child(back)
				var title := Label.new()
				title.text = LocX.t("campaign")
				title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				UiStyle.style_heading(title, 26)
				header.add_child(title)
				# v52: кнопка «РЕДАКТОР МИССИЙ» УБРАНА со страницы кампании — редактор открывается из главного меню.
				_missions_scroll = ScrollContainer.new()
				_missions_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_missions_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
				_missions_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
				_missions_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
				layout.add_child(_missions_scroll)
				_list_box = VBoxContainer.new()
				_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				_list_box.add_theme_constant_override("separation", 14)
				_missions_scroll.add_child(_list_box)
				_refresh_missions()
				# v72: «ПРОДОЛЖИТЬ» после победы — кампания сама запускает
				# следующую миссию цепочки.
				var auto_mission_id := Global.auto_start_campaign_mission_id
				Global.auto_start_campaign_mission_id = ""
				if not auto_mission_id.is_empty():
					call_deferred("_start_mission_by_id", auto_mission_id)

func _refresh_screen_theme() -> void:
	# v78: перекраска экрана при переключении светлой/тёмной темы.
	ThemeManager.apply(self)

func _refresh_missions() -> void:
	if not is_instance_valid(_list_box):
		return
	for child in _list_box.get_children():
		_list_box.remove_child(child)
		child.queue_free()
	_missions = MissionScript.load_all()
	if _missions.is_empty():
		var empty := Label.new()
		empty.text = LocX.t("no_missions_yet_create_them_in_the_mission_editor")
		empty.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UiStyle.style_muted(empty, 15)
		empty.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		empty.custom_minimum_size = Vector2(0, 80)
		_list_box.add_child(empty)
		return
	# v74: МУЛЬТИКАМПАНИИ. Миссии группируются по campaign_id: у каждой
	# кампании СВОЙ заголовок и СВОИ линии-связи (связи не выходят за
	# пределы кампании). Внутри кампании миссии идут по «порядку» из
	# редактора; миссии без кампании — общий список без связей.
	var groups: Array[Dictionary] = [] # {"id", "title", "missions"}
	var group_index_by_id := {}
	for mission in _missions:
		if mission == null:
			continue
		var campaign_id := mission.campaign_id.strip_edges()
		if not group_index_by_id.has(campaign_id):
			group_index_by_id[campaign_id] = groups.size()
			groups.append({"id": campaign_id, "title": "", "missions": []})
		var group: Dictionary = groups[int(group_index_by_id[campaign_id])]
		(group["missions"] as Array).append(mission)
		if not campaign_id.is_empty() and str(group["title"]).is_empty():
			group["title"] = mission.campaign_title.strip_edges()
	# v82: подсказка по управлению картой заданий.
	var map_hint := Label.new()
	map_hint.text = LocX.t("mission_map_hint")
	map_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiStyle.style_muted(map_hint, 11)
	map_hint.custom_minimum_size = Vector2(0, 26)
	_list_box.add_child(map_hint)
	# v83: список всех карт кампании — общий координатор закрывает окна миссий
	# на остальных картах при открытии нового окна (мультикампании).
	_map_canvases.clear()
	for group in groups:
		var missions_list: Array = MissionData.sorted_chain((group["missions"] as Array))
		var group_id := str(group["id"])
		if not group_id.is_empty():
			_list_box.add_child(_make_campaign_header(str(group["title"]), missions_list))
		# v82: КАРТА ЗАДАНИЙ — кружки миссий, соединённые линиями. Запертые
		# миссии БОЛЬШЕ НЕ СКРЫВАЮТСЯ: на карте они видны как заблокированные
		# кружки с замком (наведение — описание, клик — полное окно миссии).
		var map_canvas := CampaignMap.new()
		map_canvas.missions_chain = missions_list
		map_canvas.start_callback = _start_mission
		map_canvas.detail_opened_callback = Callable(self, "_on_map_detail_opened")
		map_canvas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_list_box.add_child(map_canvas)
		_map_canvases.append(map_canvas)
	# v78/v82: перерисовка под текущую тему (карта рисуется по палитре темы).
	ThemeManager.apply(self)

# v83: при открытии окна миссии на одной карте закрываем окна на всех остальных.
func _on_map_detail_opened(source_canvas: Control) -> void:
	for map_canvas_value in _map_canvases:
		if not is_instance_valid(map_canvas_value):
			continue
		if map_canvas_value == source_canvas:
			continue
		if map_canvas_value.has_method("close_popup"):
			map_canvas_value.call("close_popup")

# v83: закрыть окна миссий на всех картах (при открытии выбора карт, диалога,
# запуске миссии или уходе с экрана) — старые окна больше не остаются висеть.
func _close_all_map_popups() -> void:
	for map_canvas_value in _map_canvases:
		if not is_instance_valid(map_canvas_value):
			continue
		if map_canvas_value.has_method("close_popup"):
			map_canvas_value.call("close_popup")

# v74: заголовок кампании — название + прогресс «пройдено X из Y».
func _make_campaign_header(campaign_title: String, missions_list: Array) -> Control:
	var header := Label.new()
	var campaign_name := campaign_title.strip_edges()
	var campaign_text := LocX.t(campaign_name) if not campaign_name.is_empty() else LocX.t("campaign")
	var done_count := 0
	for mission in missions_list:
		if (mission as MissionData) != null and Global.is_campaign_mission_completed((mission as MissionData).id):
			done_count += 1
	campaign_text += "   ·   " + LocX.t("campaign_progress_d_of_d") % [done_count, missions_list.size()]
	header.text = campaign_text
	UiStyle.style_heading(header, 20)
	header.custom_minimum_size = Vector2(0, 34)
	return header

func _cheat_skip_next_mission() -> void:
	# v72: чит «ownb» — пропустить первую незавершённую миссию цепочки
	# (для теста последовательности заданий). Миссия отмечается пройденной,
	# следующая за ней открывается.
	# v74: «первая» — по цепочке кампаний (порядок из редактора).
	var chain: Array = MissionData.sorted_chain(_missions)
	for mission in chain:
		var chain_mission := mission as MissionData
		if chain_mission == null or Global.is_campaign_mission_completed(chain_mission.id):
			continue
		Global.mark_campaign_mission_completed(chain_mission.id)
		_refresh_missions()
		_show_cheat_status(LocX.t("mission_skip_cheat"))
		return

func _show_cheat_status(message: String) -> void:
	if not is_instance_valid(_cheat_status_label):
		_cheat_status_label = Label.new()
		_cheat_status_label.z_index = 50
		_cheat_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_cheat_status_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
		_cheat_status_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
		_cheat_status_label.position.y = 92.0
		add_child(_cheat_status_label)
	_cheat_status_label.text = message
	UiStyle.style_muted(_cheat_status_label, 14)
	_cheat_status_label.modulate.a = 1.0
	var status_tween := _cheat_status_label.create_tween()
	status_tween.tween_interval(1.6)
	status_tween.tween_property(_cheat_status_label, "modulate:a", 0.0, 0.4)

func _start_mission_by_id(mission_id: String) -> void:
	# v72: авто-запуск следующей миссии после «ПРОДОЛЖИТЬ».
	for mission in _missions:
		if mission != null and mission.id == mission_id:
			_start_mission(mission)
			return


# --- Запуск миссии -------------------------------------------------------------

func _start_mission(mission: MissionData) -> void:
				Global.campaign_mission = mission.to_dict()
				# v100: РАЗДЕЛЕНИЕ РЕЖИМОВ — кампания идёт по СВОИМ правилам:
				# сбрасываем колоду-аренду забега и казённые флаги (устаревший
				# override подменял бы колоду кампании, а флаги уводили результат
				# боя в казино).
				Global.battle_player_deck_override.clear()
				Global.casino_battle_active = false
				Global.casino_battle_meta = {}
				# v52: ВЫБОР ДОСТУПНЫХ КАРТ перед миссией — если в миссии НЕ заданы
				# жёсткие карты игрока, игрок собирает состав сам (с учётом
				# требований миссии: только MILF / только TEEN / одна карта).
				if mission.player_card_ids.is_empty():
								_show_card_picker(mission)
								return
				_launch_mission_preparation(mission)

func _launch_mission_preparation(mission: MissionData) -> void:
				# v83: старые окна миссий закрываются при запуске миссии.
				_close_all_map_popups()
				_ensure_player_deck()
				# v50: реплики «в меню / в пункте меню» складываются в очередь — их
				# покажут главный магазин, коллекция, комната и выбор колоды (обучение).
				_queue_menu_dialogues(mission)
				# v47: пока игрок читает диалоги до боя, сцена боя УЖЕ ГРУЗИТСЯ в фоне —
				# после «ДАЛЕЕ» бой открывается заметно быстрее.
				_preload_battle_scene()
				# Диалоги миссии (если включены и есть) показываются ПЕРЕД боем.
				# v50: реплики с «where» в бой не попадают — только «до боя».
				var battle_lines: Array[Dictionary] = []
				if mission.use_dialogues:
								for dialogue_line in mission.dialogues:
																if str(dialogue_line.get("where", "")).strip_edges() == "":
																								battle_lines.append(dialogue_line)
				if battle_lines.size() > 0:
								_show_dialogues(battle_lines.duplicate())
				else:
								_launch_battle()

func _queue_menu_dialogues(mission: MissionData) -> void:
				# v50: ОБУЧЕНИЕ — диалоги в меню и в пунктах меню. Реплика с полем
				# «where» (menu/shop/collection/room/deck) НЕ показывается перед боем:
				# она ждёт игрока на соответствующем экране меню.
				var menu_lines: Array = []
				for dialogue_line in mission.dialogues:
								var where := str(dialogue_line.get("where", "")).strip_edges()
								if where != "" and Global.MENU_DIALOGUE_WHERE.has(where):
									# v74: реплика несёт id миссии — Global отметит ЭТАП обучения,
									# когда экран покажет реплику (замки кнопок меню снимаются).
									var stage_line: Dictionary = dialogue_line.duplicate(true)
									stage_line["mission_id"] = mission.id
									menu_lines.append(stage_line)
				if not menu_lines.is_empty():
								Global.queue_menu_dialogues(menu_lines)


# --- v52: ВЫБОР КАРТ ПЕРЕД МИССИЕЙ ---------------------------------------------

var _picker_mission: MissionData = null
var _picker_selected: Array[CardData] = []
var _picker_max_cards: int = 12
var _picker_root: Control = null
# v56: выбранные для боя КОПИИ (ключ карты -> уровень 1..3) и слой окна
# информации по правому клику.
var _picker_copy_levels: Dictionary = {}
# v57: выбранная в списке копия (ключ карты -> uid копии); 0/нет — главная.
var _picker_copy_uids: Dictionary = {}
var _picker_preview_layer: Control = null

func _show_card_picker(mission: MissionData) -> void:
				# v83: открытие окна выбора карт закрывает окна миссий на карте.
				_close_all_map_popups()
				AudioManager.play_sfx("click")
				_picker_mission = mission
				_picker_selected = []
				# v56: выбор копий начинается заново.
				_picker_copy_levels.clear()
				_picker_copy_uids.clear()
				_picker_max_cards = 1 if mission.requirement == "single" else 12
				if is_instance_valid(_picker_root):
								_picker_root.queue_free()
				var root := Control.new()
				root.name = "MissionCardPicker"
				root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				root.z_index = 700
				var dimmer := ColorRect.new()
				dimmer.color = Color(0.0, 0.0, 0.0, 0.72)
				dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				root.add_child(dimmer)
				var panel := PanelContainer.new()
				panel.name = "PickerPanel"
				# v54: меню выбора карт — ВО ВЕСЬ ЭКРАН (было окно 920px по центру).
				panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				panel.offset_left = 14.0
				panel.offset_top = 14.0
				panel.offset_right = -14.0
				panel.offset_bottom = -14.0
				panel.add_theme_stylebox_override("panel", UiStyle.panel_style(UiStyle.COLOR_PANEL, 18, UiStyle.COLOR_LINE_STRONG))
				root.add_child(panel)
				var margin := MarginContainer.new()
				for side_constant in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
								margin.add_theme_constant_override(side_constant, 18)
				panel.add_child(margin)
				var box := VBoxContainer.new()
				box.add_theme_constant_override("separation", 10)
				# v54: содержимое растягивается на всю высоту экрана.
				box.size_flags_vertical = Control.SIZE_EXPAND_FILL
				margin.add_child(box)
				var title := Label.new()
				var mission_title := str(mission.title).strip_edges()
				title.text = LocX.t("squad") + (LocX.t(mission_title) if not mission_title.is_empty() else LocX.t("mission"))
				UiStyle.style_heading(title, 22)
				box.add_child(title)
				var requirement_note_text := ""
				if mission.requirement == "milf":
								requirement_note_text = LocX.t("mission_requirement_milf_only")
				elif mission.requirement == "teen":
								requirement_note_text = LocX.t("mission_requirement_teen_only")
				elif mission.requirement == "single":
								requirement_note_text = LocX.t("mission_requirement_one_player_card")
				if not requirement_note_text.is_empty():
								var note := Label.new()
								note.text = requirement_note_text
								UiStyle.style_muted(note, 14)
								box.add_child(note)
				var counter := Label.new()
				counter.name = "PickerCounter"
				UiStyle.style_muted(counter, 14)
				box.add_child(counter)
				var scroll := ScrollContainer.new()
				# v54: прокрутка занимает всю свободную высоту (было фикс 420px).
				scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
				scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
				box.add_child(scroll)
				# v66: отступ внутри прокрутки — при наведении карта увеличивается
				# на 5% и у ЛЕВОГО СТОЛБЦА срезалась краем области прокрутки.
				var grid_margin := MarginContainer.new()
				grid_margin.add_theme_constant_override("margin_left", 14)
				grid_margin.add_theme_constant_override("margin_right", 14)
				grid_margin.add_theme_constant_override("margin_top", 10)
				scroll.add_child(grid_margin)
				var grid := GridContainer.new()
				grid.name = "PickerGrid"
				grid.columns = 5
				grid.add_theme_constant_override("h_separation", 14)
				grid.add_theme_constant_override("v_separation", 10)
				grid_margin.add_child(grid)
				var buttons := HBoxContainer.new()
				buttons.add_theme_constant_override("separation", 12)
				box.add_child(buttons)
				var confirm := Button.new()
				confirm.name = "PickerConfirm"
				confirm.text = LocX.t("to_battle")
				confirm.custom_minimum_size = Vector2(170, 44)
				confirm.pressed.connect(func():
								AudioManager.play_sfx("click")
								if _picker_selected.is_empty():
												return
								Global.player_deck.clear()
								for picked_card in _picker_selected:
												Global.player_deck.append(picked_card)
								# v56: заменённые копии уходят в бой именно своим уровнем.
								# v57: выбор копии хранится по UID — бой и опыт идут именно той
								# копией/той копии, что показана на плитке пикера.
								Global.clear_deck_card_level_overrides()
								Global.clear_deck_card_copy_overrides()
								for copy_key in _picker_copy_uids.keys():
												Global.set_deck_card_copy_override(str(copy_key), int(_picker_copy_uids[copy_key]))
								for copy_key in _picker_copy_levels.keys():
												Global.set_deck_card_level_override(str(copy_key), int(_picker_copy_levels[copy_key]))
								var finished_mission := _picker_mission
								_close_card_picker()
								_launch_mission_preparation(finished_mission)
				)
				buttons.add_child(confirm)
				var cancel := Button.new()
				cancel.text = LocX.t("cancel")
				cancel.custom_minimum_size = Vector2(140, 44)
				cancel.pressed.connect(func():
								AudioManager.play_sfx("click")
								_close_card_picker()
				)
				buttons.add_child(cancel)
				add_child(root)
				_picker_root = root
				_populate_card_picker(grid, counter)

func _close_card_picker() -> void:
				# v56: окно информации о карте закрывается вместе с пикером.
				_close_picker_preview()
				if is_instance_valid(_picker_root):
								_picker_root.queue_free()
				_picker_root = null
				_picker_mission = null

func _picker_pool() -> Array[CardData]:
				# Доступные карты под требования миссии (владение, не командные, без защиты).
				var result: Array[CardData] = []
				var mission_dict: Dictionary = Global.campaign_mission if Global.campaign_mission is Dictionary else {}
				var requirement := str(mission_dict.get("requirement", "")).strip_edges()
				var wanted_trait := -1
				if requirement == "milf":
								wanted_trait = int(CardData.CardTrait.MILF)
				elif requirement == "teen":
								wanted_trait = int(CardData.CardTrait.TEEN)
				for card_data in CardDatabase.get_player_cards(true):
								if card_data == null or card_data.is_team_special or card_data.defense > 0:
												continue
								if Global.get_owned_card_count(card_data) <= 0:
												continue
								if wanted_trait >= 0 and not card_data.card_traits.has(wanted_trait):
												continue
								result.append(card_data)
				return result

func _populate_card_picker(grid: GridContainer, counter: Label) -> void:
				# v54: колонок — сколько влезает по ширине ЭКРАНА (выбор карт теперь
				# во весь экран): карточка 150px + зазор 14px, максимум 12 колонок.
				var picker_screen_width := get_viewport_rect().size.x
				# v66: колонок — сколько влезает при НОВОМ размере карт 200x280
				# (как перед боем; раньше 150x210 — «слишком маленькие»).
				grid.columns = clampi(int((picker_screen_width - 140.0) / (Card.CARD_SIZE.x + 16.0)), 3, 8)
				var pool := _picker_pool()
				# Нет карт под требование — показываем все доступные (бой не блокируем).
				if pool.is_empty():
					for card_data in CardDatabase.get_player_cards(true):
						if card_data == null or card_data.is_team_special or card_data.defense > 0:
							continue
						if Global.get_owned_card_count(card_data) <= 0:
							continue
						pool.append(card_data)
				var preset_keys: Array[String] = []
				for deck_card in Global.player_deck:
					if deck_card != null:
						preset_keys.append(deck_card.get_progress_key())
				# v193: ленивая сборка пикера (Scripts/CardCatalogGrid.gd): состав из колоды
				# выбирается СРАЗУ для всех карт (счётчик в хвосте функции), за один кадр ставят
				# заглушки ФИНАЛЬНОГО размера с тоном выбранной/невыбранной карты, настоящие
				# Card собираются по бюджету кадра; тон задаётся СРАЗУ и заглушке, и плитке.
				for card_data in pool:
					if preset_keys.has(card_data.get_progress_key()) and _picker_selected.size() < _picker_max_cards:
						_picker_selected.append(card_data)
				var picker_tone := func(card_data: CardData) -> Color:
					return Color(1.0, 1.0, 1.0) if _picker_selected.has(card_data) else Color(1.0, 1.0, 1.0, 0.72)
				var build_stub := func(card_data: CardData) -> Control:
					var stub: Control = CardCatalogGridScript.make_stub(Card.CARD_SIZE, LocX.t(str(card_data.title)), 13, true)
					stub.modulate = picker_tone.call(card_data) as Color
					return stub
				var build_tile := func(card_data: CardData) -> Control:
					# v53: было var mini — затенение встроенной функции mini() (при
					# предупреждениях «как ошибка» ломало компиляцию Campaign.gd целиком,
					# поэтому НЕ ОТКРЫВАЛСЯ ВЫБОР КАРТ ПЕРЕД МИССИЕЙ).
					var picker_card := Card.new()
					# v56: флаг ДО setup — счётчик энергии сверху карты не появляется;
					# уровень — уровень ВЫБРАННОЙ копии (замена копией по ПКМ).
					picker_card.hide_price_and_energy = true
					picker_card.setup(card_data, false, false, false, _picker_level_for(card_data))
					# v188: плитка выбора карт — декоративная: не слушает кадры, физику и ввод.
					picker_card.set_process(false)
					picker_card.set_physics_process(false)
					picker_card.set_process_input(false)
					# v66: размер карт — как в выборе колоды перед боем.
					picker_card.set_display_size(Card.CARD_SIZE)
					picker_card.modulate = picker_tone.call(card_data) as Color
					# v53: Card.pressed эмитится С КАРТОЙ-аргументом — лямбда обязана
					# принимать параметр (иначе ошибка «Method expected 0 argument(s)»).
					picker_card.pressed.connect(func(_picked_card: Card):
						AudioManager.play_sfx("click")
						var picked_index := _picker_selected.find(card_data)
						if picked_index >= 0:
							_picker_selected.remove_at(picked_index)
							picker_card.modulate = Color(1.0, 1.0, 1.0, 0.72)
						elif _picker_selected.size() < _picker_max_cards:
							_picker_selected.append(card_data)
							picker_card.modulate = Color(1.0, 1.0, 1.0)
						_refresh_picker_counter(counter)
					)
					# v56: ПКМ по карте — информация (как в бою) и «ЗАМЕНИТЬ КОПИЕЙ».
					picker_card.preview_show.connect(_on_picker_preview_show.bind(picker_card, card_data))
					return picker_card
				var tile_signature := func(card_data: CardData) -> String:
					return "%s|%d|%d" % [card_data.get_progress_key(), _picker_level_for(card_data), Global.get_owned_card_count(card_data)]
				CardCatalogGridScript.populate(grid, pool, build_stub, build_tile, tile_signature)
				_refresh_picker_counter(counter)

# v58: все контролы декоративной карты пропускают мышь (как в кабинете):
# setup() каждый раз возвращает карте mouse_filter STOP, из-за чего клик по
# КАРТЕ копии не доходил до кнопки-подложки списка копий.
func _force_mouse_ignore_tree(node: Node) -> void:
	if node == null or not is_instance_valid(node):
		return
	if node is Control:
		(node as Control).mouse_filter = Control.MOUSE_FILTER_IGNORE
	for child in node.get_children():
		_force_mouse_ignore_tree(child)

# v58: ESC — «НАЗАД» на всех слоях кампании: окно копии -> пикер состава ->
# редактор миссий -> следующая реплика диалога -> выход в главное меню
# (как кнопка «← В МЕНЮ»).
func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	# v72: чит «ownb» — пропустить следующую миссию цепочки (для теста).
	var typed := String.chr(event.unicode) if event.unicode > 0 else ""
	if not typed.is_empty():
		var lowered := typed.to_lower()
		if lowered in ["o", "w", "n", "b"]:
			_cheat_buffer = (_cheat_buffer + lowered).right(8)
			if _cheat_buffer.ends_with("ownb"):
				_cheat_buffer = ""
				_cheat_skip_next_mission()
				get_viewport().set_input_as_handled()
				return
		else:
			_cheat_buffer = ""
	if event.keycode != KEY_ESCAPE:
		return
	# v82: ESC сначала закрывает окно миссии на карте заданий.
	var mission_popup_closed := false
	if is_instance_valid(_list_box):
		for list_child in _list_box.get_children():
			if list_child is CampaignMap:
				var campaign_map := list_child as CampaignMap
				if campaign_map.has_open_popup():
					campaign_map.close_popup()
					mission_popup_closed = true
	if mission_popup_closed:
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(_picker_preview_layer):
		_close_picker_preview()
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(_picker_root):
		AudioManager.play_sfx("click")
		_close_card_picker()
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(_editor):
		if _editor.has_method("request_close"):
			_editor.call("request_close")
		get_viewport().set_input_as_handled()
		return
	if is_instance_valid(_dialogue_root):
		_advance_dialogue()
		get_viewport().set_input_as_handled()
		return
	AudioManager.play_sfx("click")
	closed.emit()
	queue_free()
	get_viewport().set_input_as_handled()

func _refresh_picker_counter(counter: Label) -> void:
				if not is_instance_valid(counter):
								return
				counter.text = LocX.t("cards_selected_d_of_d") % [_picker_selected.size(), _picker_max_cards]

# --- v56: ПКМ-ИНФОРМАЦИЯ О КАРТЕ И ЗАМЕНА КОПИЕЙ В ПИКЕРЕ ----------------------

func _picker_level_for(card_data: CardData) -> int:
	# Уровень ВЫБРАННОЙ копии (замена по ПКМ) либо уровень главной копии.
	if card_data == null:
		return 1
	var key := card_data.get_progress_key()
	# v57: выбор копии по UID имеет приоритет над уровневой заменой v56.
	if _picker_copy_uids.has(key):
		var uid_record: Dictionary = Global.get_card_copy_record(card_data, int(_picker_copy_uids[key]))
		if not uid_record.is_empty():
			return clampi(int(uid_record.get("level", 1)), 1, 3)
	if _picker_copy_levels.has(key):
		return clampi(int(_picker_copy_levels[key]), 1, 3)
	return clampi(Global.get_card_display_level(card_data), 1, 3)

func _picker_hex(color_value: Color) -> String:
	return "#%02x%02x%02x" % [roundi(clampf(color_value.r, 0.0, 1.0) * 255.0), roundi(clampf(color_value.g, 0.0, 1.0) * 255.0), roundi(clampf(color_value.b, 0.0, 1.0) * 255.0)]

func _picker_info_bbcode(card_data: CardData, level_value: int, copy_uid: int = 0) -> String:
	# Информация о карте — ТОТ ЖЕ единый формат, что по правому клику в бою.
	# v58: copy_uid > 0 — опыт показывается ЗАПИСИ КОПИИ (у копий он отдельный).
	if card_data == null:
		return ""
	var safe_level := clampi(int(level_value), 1, 3)
	var level_data := card_data.get_level_data(safe_level)
	var xp_line := ""
	if card_data.defense <= 0:
		var progress_info: Dictionary = Global._card_progress_at_level(card_data, safe_level)
		var xp_now := maxi(0, int(progress_info.get("current_level_xp", 0)))
		var xp_need := maxi(1, int(progress_info.get("next_level_xp", 1)))
		if int(copy_uid) > 0:
			var xp_record: Dictionary = Global.get_card_copy_record(card_data, int(copy_uid))
			if not xp_record.is_empty():
				xp_now = maxi(0, int(xp_record.get("xp", 0)))
		xp_line = LocX.t("xp_d_d_d_to_the_next_level") % [xp_now, xp_now, xp_need] if safe_level < 3 else LocX.t("max_level_xp_d") % xp_now
	var perk_lines: Array[String] = []
	for trait_value in (level_data.get("card_traits", []) as Array):
		if CardData.HIDDEN_PARAM_TRAITS.has(int(trait_value)):
			continue
		perk_lines.append(LocX.trait_info(int(trait_value)))
	var description := LocX.t(card_data.description).replace("[", "[lb]").replace("]", "[rb]")
	return Global.build_card_info_bbcode(card_data, int(level_data.get("defense", 0)), int(level_data.get("def_top", 0)), int(level_data.get("def_front", 0)), int(level_data.get("def_back", 0)), card_data.cost, card_data.price, Global.get_rarity_name(card_data.rarity), xp_line, perk_lines, description, _picker_hex(ThemeManager.c("accent")), _picker_hex(ThemeManager.c("muted")), _picker_hex(ThemeManager.c("text")))

# v176: ГЕОМЕТРИЯ ВЕЕРА КОПИЙ в окне выбора кампании/обычной битвы — ТОЧНО
# ТАК ЖЕ, КАК В ПИКЕРЕ ЗАБЕГА И В КАБИНЕТЕ ИГРОКА (отзыв: «выбор из копий
# должен быть точно таким же, с использованием веера»): закрытый веер — торцы
# копий ЗА большой картой с общим правым нижним углом (лесенка 1.4° на копию);
# круглая кнопка-треугольник под общим углом раскрывает веер — копии плитками
# В СТОРОНУ (справа от карты, поток с переносом рядов, как сетка кабинета).
const PICKER_PREVIEW_FAN_WIDTH := 470.0
const PICKER_PREVIEW_FAN_HEIGHT := 516.0
const PICKER_PREVIEW_BIG_CARD_SIZE := Vector2(280, 392)
const PICKER_PREVIEW_BIG_CARD_POS := Vector2(60, 60)
const PICKER_PREVIEW_PEEK_STEP := 1.4
const PICKER_PREVIEW_PEEK_MAX := 14.0
const PICKER_PREVIEW_FLOW_WIDTH := 780.0
const PICKER_PREVIEW_FLOW_HEIGHT := 740.0
const PICKER_PREVIEW_FAN_COPY_SIZE := Vector2(242, 358)

func _on_picker_preview_show(_preview_card: Card, tile_card: Card, card_data: CardData) -> void:
	# v56: ПКМ по карте пикера — окно с крупной картой и информацией (как в бою).
	# v176: окно ПЕРЕСОБРАНО ПОД ВЕЕР КОПИЙ — один в один с пикером забега.
	if card_data == null or not is_instance_valid(tile_card):
		return
	AudioManager.play_sfx("click")
	_close_picker_preview()
	var layer := Control.new()
	layer.name = "PickerCardPreview"
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.z_index = 800
	var dimmer := ColorRect.new()
	dimmer.color = Color(0.0, 0.0, 0.0, 0.66)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_STOP
	dimmer.gui_input.connect(_on_picker_preview_input)
	layer.add_child(dimmer)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(1070, 0)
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
	# ЛЕВАЯ ЧАСТЬ — КАРТА С ВЕЕРОМ КОПИЙ (как в кабинете игрока): закрытый
	# веер — торцы ЗА большой картой с общим правым нижним углом; кнопка
	# под картой раскрывает веер — копии плитками В СТОРОНУ. Без копий ни
	# веера, ни кнопки.
	var fan_side := VBoxContainer.new()
	fan_side.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	fan_side.add_theme_constant_override("separation", 10)
	body.add_child(fan_side)
	var fan_zone := Control.new()
	fan_zone.name = "PickerFanZone"
	fan_zone.custom_minimum_size = Vector2(PICKER_PREVIEW_FAN_WIDTH, PICKER_PREVIEW_FAN_HEIGHT)
	fan_zone.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	fan_zone.clip_contents = false
	fan_side.add_child(fan_zone)
	var big_card := Card.new()
	big_card.hide_price_and_energy = true
	# v58: meta copy_uid ДО setup — крупная карта показывает обложку/схему
	# ВЫБРАННОЙ копии, а не главной.
	var big_uid := _picker_selected_uid(card_data)
	var big_main_uid := maxi(0, Global.get_main_copy_uid(card_data))
	if big_uid > 0 and big_uid != big_main_uid:
		big_card.set_meta("copy_uid", big_uid)
	big_card.setup(card_data, false, false, false, _picker_level_for(card_data))
	big_card.set_display_size(PICKER_PREVIEW_BIG_CARD_SIZE)
	big_card.price_panel_background_enabled = false
	big_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_force_mouse_ignore_tree(big_card)
	big_card.position = PICKER_PREVIEW_BIG_CARD_POS
	fan_zone.add_child(big_card)
	layer.set_meta("preview_fan_zone", fan_zone)
	layer.set_meta("preview_fan_expanded", false)
	layer.set_meta("preview_card", big_card)
	# v176: КРУГЛАЯ КНОПКА-ТРЕУГОЛЬНИК веера — как в кабинете игрока: 44px
	# под ОБЩИМ правым нижним углом карты и торцов; вершина ВПРАВО —
	# раскрыть, ВЛЕВО — свернуть. Видна только при наличии копий.
	var fan_toggle := Control.new()
	fan_toggle.name = "PickerFanToggle"
	fan_toggle.size = Vector2(44, 44)
	fan_toggle.position = PICKER_PREVIEW_BIG_CARD_POS + PICKER_PREVIEW_BIG_CARD_SIZE + Vector2(-30.0, 14.0)
	fan_toggle.mouse_filter = Control.MOUSE_FILTER_STOP
	fan_toggle.visible = false
	fan_toggle.set_meta("fan_toggle", true)
	fan_toggle.mouse_entered.connect(_on_picker_fan_toggle_hover.bind(fan_toggle, true))
	fan_toggle.mouse_exited.connect(_on_picker_fan_toggle_hover.bind(fan_toggle, false))
	fan_toggle.draw.connect(_draw_picker_fan_toggle.bind(fan_toggle, layer))
	fan_toggle.gui_input.connect(_on_picker_fan_toggle_input.bind(layer))
	fan_zone.add_child(fan_toggle)
	layer.set_meta("preview_fan_toggle", fan_toggle)
	# ПОТОК КОПИЙ В СТОРОНУ (раскрытый веер): копии плитками СПРАВА от
	# большой карты, рядами с переносом; ширина ограничена экраном, при
	# множестве копий — вертикальный скролл.
	var flow_width := clampf(get_viewport_rect().size.x - 1016.0, 256.0, PICKER_PREVIEW_FLOW_WIDTH)
	var copies_scroll := ScrollContainer.new()
	copies_scroll.name = "PickerCopiesScroll"
	copies_scroll.custom_minimum_size = Vector2(0.0, PICKER_PREVIEW_FLOW_HEIGHT)
	copies_scroll.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	copies_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	copies_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	copies_scroll.visible = false
	copies_scroll.modulate = Color(1.0, 1.0, 1.0, 0.0)
	body.add_child(copies_scroll)
	var copies_flow := HFlowContainer.new()
	copies_flow.name = "PickerCopiesFlow"
	copies_flow.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	copies_flow.add_theme_constant_override("h_separation", 14)
	copies_flow.add_theme_constant_override("v_separation", 12)
	copies_scroll.add_child(copies_flow)
	layer.set_meta("preview_copies_scroll", copies_scroll)
	layer.set_meta("preview_copies_flow", copies_flow)
	layer.set_meta("preview_flow_width", flow_width)
	layer.set_meta("preview_card_data", card_data)
	layer.set_meta("preview_tile_card", tile_card)
	# СПРАВА: название, уровень копии, информация, кнопки (список копий
	# заменён веером слева).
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
	var copy_label := Label.new()
	copy_label.name = "PickerCopyLabel"
	UiStyle.style_muted(copy_label, 13)
	info_side.add_child(copy_label)
	var info := RichTextLabel.new()
	info.bbcode_enabled = true
	info.fit_content = true
	info.scroll_active = false
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.custom_minimum_size = Vector2(430, 0)
	info.add_theme_font_size_override("normal_font_size", 13)
	info.add_theme_font_size_override("bold_font_size", 13)
	info.add_theme_color_override("default_color", ThemeManager.c("text"))
	info.text = _picker_info_bbcode(card_data, _picker_level_for(card_data), _picker_selected_uid(card_data))
	info_side.add_child(info)
	layer.set_meta("preview_info", info)
	var buttons := HBoxContainer.new()
	buttons.add_theme_constant_override("separation", 12)
	info_side.add_child(buttons)
	# v57: кнопка возвращает главную копию одним кликом; выбор копии — в веере.
	var reset_copy_button := Button.new()
	reset_copy_button.text = LocX.t("back_to_main")
	reset_copy_button.custom_minimum_size = Vector2(190, 40)
	reset_copy_button.pressed.connect(_reset_picker_copy.bind(layer))
	buttons.add_child(reset_copy_button)
	var close_button := Button.new()
	close_button.text = LocX.t("close")
	close_button.custom_minimum_size = Vector2(130, 40)
	close_button.pressed.connect(_close_picker_preview)
	buttons.add_child(close_button)
	_refresh_picker_copies(layer)
	_refresh_picker_preview_copy_label(layer)
	add_child(layer)
	_picker_preview_layer = layer

func _on_picker_preview_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed:
		_close_picker_preview()

func _close_picker_preview() -> void:
	if is_instance_valid(_picker_preview_layer):
		_picker_preview_layer.queue_free()
	_picker_preview_layer = null

func _refresh_picker_preview_copy_label(layer: Control) -> void:
	if not is_instance_valid(layer) or not layer.has_meta("preview_card_data"):
		return
	var card_data: CardData = layer.get_meta("preview_card_data")
	var copy_label: Variant = layer.find_child("PickerCopyLabel", true, false)
	if card_data == null or not (copy_label is Label) or not is_instance_valid(copy_label):
		return
	var level_value := _picker_level_for(card_data)
	var main_level := clampi(Global.get_card_display_level(card_data), 1, 3)
	var text := LocX.t("uroven_kopii_d") % level_value
	if level_value != main_level:
		text += LocX.t("vmesto_glavnoy_d_ur") % main_level
	(copy_label as Label).text = text

func _picker_selected_uid(card_data: CardData) -> int:
	# v57: uid копии, выбранной в списке пикера (0 — главная/авто).
	if card_data == null:
		return 0
	var key := card_data.get_progress_key()
	if _picker_copy_uids.has(key):
		return maxi(0, int(_picker_copy_uids[key]))
	return maxi(0, Global.get_main_copy_uid(card_data))

func _refresh_picker_copies(layer: Control) -> void:
	# v176: ВЕЕР КОПИЙ — как в пикере забега/кабинете игрока: закрытый — торцы
	# копии ЗА большой картой (общий правый нижний угол, лесенка 1.4°);
	# РАСКРЫТЫЙ — копии плитками В СТОРОНУ (поток справа от карты). Кнопка-
	# треугольник видна только при наличии копий. Пересобирается при смене
	# копии, сохраняя раскрытое состояние.
	if not is_instance_valid(layer) or not layer.has_meta("preview_card_data"):
		return
	var card_data: CardData = layer.get_meta("preview_card_data")
	var fan_zone: Variant = layer.get_meta("preview_fan_zone", null)
	if card_data == null or not (fan_zone is Control) or not is_instance_valid(fan_zone):
		return
	var zone := fan_zone as Control
	var big_card: Card = layer.get_meta("preview_card", null)
	var expanded := bool(layer.get_meta("preview_fan_expanded", false))
	for child in zone.get_children():
		if child == big_card:
			continue
		# Круглая кнопка веера живёт в зоне ПОСТОЯННО — при пересборке торцов
		# её нельзя удалить.
		if child is Control and (child as Control).has_meta("fan_toggle"):
			continue
		zone.remove_child(child)
		child.queue_free()
	var flow_scroll: Variant = layer.get_meta("preview_copies_scroll", null)
	var copies_flow: Variant = layer.get_meta("preview_copies_flow", null)
	if copies_flow is Container and is_instance_valid(copies_flow):
		for flow_child in (copies_flow as Container).get_children():
			(copies_flow as Container).remove_child(flow_child)
			flow_child.queue_free()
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
	var has_copies := entries.size() > 1
	var peek_index := 0
	for entry_index in range(1, entries.size()):
		var peek_card := _make_picker_peek_card(card_data, entries[entry_index])
		zone.add_child(peek_card)
		zone.move_child(peek_card, 0)  # торцы — ПОД большой картой
		peek_index += 1
		peek_card.rotation_degrees = _picker_peek_degrees(peek_index)
		peek_card.visible = has_copies and not expanded
	if copies_flow is Container and is_instance_valid(copies_flow):
		for entry in entries:
			(copies_flow as Container).add_child(_make_picker_fan_copy(layer, card_data, entry))
	if flow_scroll is Control and is_instance_valid(flow_scroll):
		var flow_width_target := float(layer.get_meta("preview_flow_width", PICKER_PREVIEW_FLOW_WIDTH))
		var flow_shown := expanded and has_copies
		(flow_scroll as Control).visible = flow_shown
		(flow_scroll as Control).custom_minimum_size = Vector2(flow_width_target if flow_shown else 0.0, PICKER_PREVIEW_FLOW_HEIGHT)
		(flow_scroll as Control).modulate = Color(1.0, 1.0, 1.0, 1.0 if flow_shown else 0.0)
	var toggle: Variant = layer.get_meta("preview_fan_toggle", null)
	if toggle is Control and is_instance_valid(toggle):
		(toggle as Control).visible = has_copies
		(toggle as Control).queue_redraw()

# v176: угол торца ЗАКРЫТОГО веера — 1.4° на копию (как в кабинете игрока),
# с потолком 14°: даже большая стопка копий не выезжает за пределы окна.
func _picker_peek_degrees(peek_index: int) -> float:
	return minf(PICKER_PREVIEW_PEEK_STEP * float(peek_index), PICKER_PREVIEW_PEEK_MAX)

# v176: торец ЗАКРЫТОГО веера — копия ТОГО ЖЕ РАЗМЕРА, что и большая карта,
# стоит на её месте и повёрнута вокруг ОБЩЕГО правого нижнего угла (как в
# кабинете игрока); торцы не перехватывают мышь — выбор только в потоке.
func _make_picker_peek_card(card_data: CardData, entry: Dictionary) -> Card:
	var copy_uid := int(entry.get("uid", 0))
	var copy_level := 1
	if bool(entry.get("is_main", false)):
		copy_level = clampi(Global.get_card_display_level(card_data), 1, 3)
	else:
		var copy_record: Dictionary = Global.get_card_copy_record(card_data, copy_uid)
		copy_level = clampi(int(copy_record.get("level", 1)), 1, 3)
	var peek_card := Card.new()
	peek_card.hide_price_and_energy = true
	if copy_uid > 0:
		peek_card.set_meta("copy_uid", copy_uid)
	peek_card.setup(card_data, false, false, false, copy_level)
	peek_card.set_display_size(PICKER_PREVIEW_BIG_CARD_SIZE)
	peek_card.price_panel_background_enabled = false
	peek_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_force_mouse_ignore_tree(peek_card)
	peek_card.set_meta("peek_copy", true)
	peek_card.position = PICKER_PREVIEW_BIG_CARD_POS
	peek_card.pivot_offset = PICKER_PREVIEW_BIG_CARD_SIZE
	return peek_card

# v176: плитка копии в РАСКРЫТОМ веере (потоке) — кнопка с картой копии и
# подписью уровня/опыта; выбранная копия — в золотой рамке. Один в один
# с плитками пикера забега.
func _make_picker_fan_copy(layer: Control, card_data: CardData, entry: Dictionary) -> Button:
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
	var selected := copy_uid == _picker_selected_uid(card_data)
	var copy_button := Button.new()
	copy_button.custom_minimum_size = PICKER_PREVIEW_FAN_COPY_SIZE
	copy_button.focus_mode = Control.FOCUS_NONE
	var style := StyleBoxFlat.new()
	style.bg_color = Color(1.0, 1.0, 1.0, 0.03)
	style.set_corner_radius_all(10)
	style.set_border_width_all(2 if selected else 1)
	style.border_color = ThemeManager.c("accent") if selected else ThemeManager.c("line")
	style.content_margin_left = 6.0
	style.content_margin_right = 6.0
	style.content_margin_top = 6.0
	style.content_margin_bottom = 6.0
	var hover_style: StyleBoxFlat = style.duplicate()
	hover_style.bg_color = Color(1.0, 1.0, 1.0, 0.08)
	if not selected:
		var hover_border := ThemeManager.c("accent")
		hover_border.a = 0.8
		hover_style.border_color = hover_border
	copy_button.add_theme_stylebox_override("normal", style)
	copy_button.add_theme_stylebox_override("hover", hover_style)
	copy_button.add_theme_stylebox_override("pressed", style)
	copy_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	copy_button.pressed.connect(_select_picker_copy.bind(layer, copy_uid))
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 4)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	copy_button.add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var copy_card := Card.new()
	copy_card.hide_price_and_energy = true
	if not is_main:
		copy_card.set_meta("copy_uid", copy_uid)
	copy_card.setup(card_data, false, false, false, copy_level)
	copy_card.set_display_size(Vector2(230, 322))
	copy_card.price_panel_background_enabled = false
	copy_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_force_mouse_ignore_tree(copy_card)
	copy_card.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	box.add_child(copy_card)
	var caption := Label.new()
	caption.text = caption_text
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_muted(caption, 11)
	if selected:
		caption.add_theme_color_override("font_color", ThemeManager.c("accent"))
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(caption)
	return copy_button

# v176: переключение веера: копии складываются в торцы ЗА большой картой /
# выезжают ПЛИТКАМИ В СТОРОНУ (поток справа) — с плавной анимацией разлёта.
func _toggle_picker_fan(layer: Control) -> void:
	if not is_instance_valid(layer):
		return
	var expanded := not bool(layer.get_meta("preview_fan_expanded", false))
	layer.set_meta("preview_fan_expanded", expanded)
	var card_data: Variant = layer.get_meta("preview_card_data", null)
	var has_copies := false
	if card_data is CardData:
		has_copies = not Global.get_card_copy_records(card_data as CardData).is_empty()
	var fan_zone: Variant = layer.get_meta("preview_fan_zone", null)
	var flow_scroll: Variant = layer.get_meta("preview_copies_scroll", null)
	if layer.has_meta("preview_flow_tween"):
		var old_tween: Variant = layer.get_meta("preview_flow_tween")
		if old_tween is Tween and (old_tween as Tween).is_valid():
			(old_tween as Tween).kill()
	if expanded and has_copies:
		# Торцы прячутся, копии выезжают В СТОРОНУ потоком плиток.
		if fan_zone is Control and is_instance_valid(fan_zone):
			for zone_child in (fan_zone as Control).get_children():
				if zone_child is Control and (zone_child as Control).has_meta("peek_copy"):
					(zone_child as Control).visible = false
		if flow_scroll is Control and is_instance_valid(flow_scroll):
			var scroll := flow_scroll as Control
			var target_width := float(layer.get_meta("preview_flow_width", PICKER_PREVIEW_FLOW_WIDTH))
			scroll.custom_minimum_size = Vector2(0.0, PICKER_PREVIEW_FLOW_HEIGHT)
			scroll.visible = true
			var tween := layer.create_tween()
			layer.set_meta("preview_flow_tween", tween)
			tween.set_parallel(true)
			tween.tween_property(scroll, "custom_minimum_size:x", target_width, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tween.tween_property(scroll, "modulate:a", 1.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	elif not expanded:
		if flow_scroll is Control and is_instance_valid(flow_scroll):
			var scroll := flow_scroll as Control
			var tween := layer.create_tween()
			layer.set_meta("preview_flow_tween", tween)
			tween.set_parallel(true)
			tween.tween_property(scroll, "custom_minimum_size:x", 0.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tween.tween_property(scroll, "modulate:a", 0.0, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			tween.chain().tween_callback(func() -> void:
				if is_instance_valid(scroll):
					scroll.visible = false
			)
		if fan_zone is Control and is_instance_valid(fan_zone):
			for zone_child in (fan_zone as Control).get_children():
				if zone_child is Control and (zone_child as Control).has_meta("peek_copy"):
					(zone_child as Control).visible = true
	# Состояние кнопки-треугольника рисуется по meta preview_fan_expanded.
	var toggle: Variant = layer.get_meta("preview_fan_toggle", null)
	if toggle is Control and is_instance_valid(toggle):
		(toggle as Control).queue_redraw()

# v176: подсветка круглой кнопки веера при наведении (как в кабинете игрока).
func _on_picker_fan_toggle_hover(node: Control, hovered: bool) -> void:
	if not is_instance_valid(node):
		return
	node.set_meta("btn_hovered", hovered)
	node.queue_redraw()

# v176: отрисовка круглой кнопки-треугольника веера — ПОРТ из кабинета игрока
# (PlayerRoom._draw_expand_button): тёмный круг с золотым кольцом, вершина
# ВПРАВО — раскрыть веер копий, ВЛЕВО — свернуть обратно в торцы.
func _draw_picker_fan_toggle(node: Control, layer: Control) -> void:
	if not is_instance_valid(node) or not is_instance_valid(layer):
		return
	var expanded := bool(layer.get_meta("preview_fan_expanded", false))
	var hovered := bool(node.get_meta("btn_hovered", false))
	var center := node.size * 0.5
	var radius := maxf(4.0, minf(node.size.x, node.size.y) * 0.5 - 1.0)
	var bg_color := Color(0.09, 0.09, 0.12, 0.9) if hovered else Color(0.09, 0.09, 0.12, 0.62)
	var ring_color := Color(0.88, 0.72, 0.38, 0.98) if hovered else Color(0.88, 0.72, 0.38, 0.6)
	node.draw_circle(center, radius, bg_color)
	node.draw_arc(center, radius, 0.0, TAU, 40, ring_color, 1.6, true)
	var tri_color := Color(0.96, 0.94, 0.87, 1.0) if hovered else Color(0.86, 0.84, 0.78, 0.95)
	var tri_scale := node.size.x / 30.0
	var points := PackedVector2Array()
	if expanded:
		# Вершина ВЛЕВО — свернуть копии обратно в стопку-торцы.
		points.append(center + Vector2(4.0, -6.0) * tri_scale)
		points.append(center + Vector2(4.0, 6.0) * tri_scale)
		points.append(center + Vector2(-6.0, 0.0) * tri_scale)
	else:
		# Вершина ВПРАВО — раскрыть веер копий В СТОРОНУ.
		points.append(center + Vector2(-4.0, -6.0) * tri_scale)
		points.append(center + Vector2(-4.0, 6.0) * tri_scale)
		points.append(center + Vector2(6.0, 0.0) * tri_scale)
	node.draw_colored_polygon(points, tri_color)

func _on_picker_fan_toggle_input(event: InputEvent, layer: Control) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT and not event.double_click:
		AudioManager.play_sfx("click")
		_toggle_picker_fan(layer)

func _select_picker_copy(layer: Control, copy_uid: int) -> void:
	# v57: бой пойдёт ВЫБРАННОЙ копией; клик по «ГЛАВНАЯ» — сброс замены.
	if not is_instance_valid(layer) or not layer.has_meta("preview_card_data"):
		return
	AudioManager.play_sfx("click")
	var card_data: CardData = layer.get_meta("preview_card_data")
	if card_data == null:
		return
	var key := card_data.get_progress_key()
	var main_uid := maxi(0, Global.get_main_copy_uid(card_data))
	if int(copy_uid) <= 0 or int(copy_uid) == main_uid:
		_picker_copy_uids.erase(key)
		_picker_copy_levels.erase(key)
	else:
		var chosen_record: Dictionary = Global.get_card_copy_record(card_data, int(copy_uid))
		if chosen_record.is_empty():
			return
		_picker_copy_uids[key] = int(copy_uid)
		_picker_copy_levels[key] = clampi(int(chosen_record.get("level", 1)), 1, 3)
	_apply_picker_copy_choice(layer, card_data)

func _reset_picker_copy(layer: Control) -> void:
	# v57: «ВЕРНУТЬ ГЛАВНУЮ» — сброс замены копии для этой карты.
	if not is_instance_valid(layer) or not layer.has_meta("preview_card_data"):
		return
	var card_data: CardData = layer.get_meta("preview_card_data")
	if card_data == null:
		return
	AudioManager.play_sfx("click")
	var key := card_data.get_progress_key()
	_picker_copy_uids.erase(key)
	_picker_copy_levels.erase(key)
	_apply_picker_copy_choice(layer, card_data)

func _apply_picker_copy_choice(layer: Control, card_data: CardData) -> void:
	# v57: общий пересчёт после выбора копии — плитка, крупная карта,
	# информация и сам список (рамка выделения переезжает).
	if not is_instance_valid(layer):
		return
	var preview_level := _picker_level_for(card_data)
	var tile_card: Card = layer.get_meta("preview_tile_card")
	var chosen_uid := _picker_selected_uid(card_data)
	var chosen_main_uid := maxi(0, Global.get_main_copy_uid(card_data))
	var shows_copy := chosen_uid > 0 and chosen_uid != chosen_main_uid
	if tile_card != null and is_instance_valid(tile_card):
		# v58: meta copy_uid ДО setup — плитка показывает обложку/схему копии.
		if shows_copy:
			tile_card.set_meta("copy_uid", chosen_uid)
		else:
			tile_card.remove_meta("copy_uid")
		# v72: плитка после замены копии остаётся ТОГО ЖЕ размера, что и в
		# сетке пикера (200x280, Card.CARD_SIZE). Раньше здесь стояло
		# 150x210 — при смене карты на копию плитка визуально уменьшалась.
		tile_card.setup(card_data, false, false, false, preview_level)
		tile_card.set_display_size(Card.CARD_SIZE)
		tile_card.modulate = Color(1.0, 1.0, 1.0) if _picker_selected.has(card_data) else Color(1.0, 1.0, 1.0, 0.72)
	var big_card: Card = layer.get_meta("preview_card")
	if big_card != null and is_instance_valid(big_card):
		if shows_copy:
			big_card.set_meta("copy_uid", chosen_uid)
		else:
			big_card.remove_meta("copy_uid")
		big_card.setup(card_data, false, false, false, preview_level)
		big_card.set_display_size(PICKER_PREVIEW_BIG_CARD_SIZE)
		# v58: флаги после setup — без фона панели цены и без перехвата мыши.
		big_card.price_panel_background_enabled = false
		big_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_force_mouse_ignore_tree(big_card)
	var info: Variant = layer.get_meta("preview_info", null)
	if info is RichTextLabel and is_instance_valid(info):
		(info as RichTextLabel).text = _picker_info_bbcode(card_data, preview_level, chosen_uid)
	_refresh_picker_copies(layer)
	_refresh_picker_preview_copy_label(layer)


func _ensure_player_deck() -> void:
		# Колода игрока: последняя собранная в «В БОЙ»; если пуста — собираем
		# из карт коллекции. v42: миссия может ЗАДАВАТЬ карты игрока и
		# ТРЕБОВАНИЯ к колоде (только MILF / только TEEN / одна карта игрока).
		var mission_dict: Dictionary = Global.campaign_mission if Global.campaign_mission is Dictionary else {}
		var requirement := str(mission_dict.get("requirement", "")).strip_edges()
		var specified_ids: Variant = mission_dict.get("player_cards", [])
		var deck: Array[CardData] = []
		var pool := CardDatabase.get_player_cards(true)
		if specified_ids is Array and not (specified_ids as Array).is_empty():
				# v42: колода из карт, заданных В МИССИИ.
				for card_id_value in specified_ids:
						var wanted_id := str(card_id_value).strip_edges()
						for card_data in pool:
								if card_data != null and card_data.database_id == wanted_id:
										deck.append(card_data)
										break
		if deck.is_empty():
				# v187: карты, заданные В МИССИИ, имеют ПРИОРИТЕТ над последней собранной колодой
				# (раньше колода миссии применялась, только если игрок ещё ни разу не собирал колоду).
				# Без заданных карт — как раньше: последняя собранная колода, иначе — из коллекции.
				if not Global.player_deck.is_empty():
							return
				for card_data in pool:
						if card_data == null or card_data.is_team_special or card_data.defense > 0:
								continue
						if Global.get_owned_card_count(card_data) <= 0:
								continue
						deck.append(card_data)
						if deck.size() >= 12:
								break
		# v42: ТРЕБОВАНИЯ МИССИИ к составу колоды.
		var filtered_deck: Array[CardData] = []
		if requirement == "milf" or requirement == "teen":
				var wanted_trait := int(CardData.CardTrait.MILF) if requirement == "milf" else int(CardData.CardTrait.TEEN)
				for card_data in deck:
						if card_data != null and card_data.card_traits.has(wanted_trait):
								filtered_deck.append(card_data)
				if filtered_deck.is_empty():
						# Подходящих карт нет — не блокируем бой, играем как есть.
						filtered_deck = deck
		else:
				filtered_deck = deck
		if requirement == "single" and filtered_deck.size() > 1:
				filtered_deck = [filtered_deck[0]]
		Global.player_deck = filtered_deck

func _preload_battle_scene() -> void:
				# v47: фоновая загрузка battle.tscn (один раз за запуск миссии).
				if _battle_preload_started or not ResourceLoader.exists("res://battle.tscn"):
								return
				_battle_preload_started = true
				ResourceLoader.load_threaded_request("res://battle.tscn")

func _launch_battle() -> void:
				# v47: если фоновая загрузка успела — открываем ГОТОВУЮ сцену мгновенно;
				# иначе обычная загрузка (как было).
				if ResourceLoader.load_threaded_get_status("res://battle.tscn") == ResourceLoader.THREAD_LOAD_LOADED:
								var packed := ResourceLoader.load_threaded_get("res://battle.tscn") as PackedScene
								if packed != null:
												var packed_error := get_tree().change_scene_to_packed(packed)
												if packed_error == OK:
																return
				var scene_error := get_tree().change_scene_to_file("res://battle.tscn")
				if scene_error != OK:
								push_error("Не удалось открыть сцену боя: %s" % error_string(scene_error))

# --- Диалоги: текстовое окно + фото того, кто говорит ---------------------------

func _show_dialogues(lines: Array[Dictionary]) -> void:
				# v83: окно диалога закрывает окна миссий на карте.
				_close_all_map_popups()
				_dialogue_lines = lines
				_dialogue_index = 0
				if is_instance_valid(_dialogue_root):
								_dialogue_root.queue_free()
				var root := Control.new()
				root.name = "MissionDialogue"
				root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				root.z_index = 800
				# v79: диалог миссии на палитре диалогов — экранная тема кампании
				# не перекрашивает его (инверсия диалогов работает в обе стороны).
				root.set_meta("tm_dialog_root", true)
				# v45: ФОН ДИАЛОГОВ — отдельное поле миссии «фон диалога»; если оно
				# пусто — фон боя миссии (поведение v44).
				var bg_image := TextureRect.new()
				bg_image.name = "MissionBackground"
				bg_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				bg_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				bg_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				var mission_dict := Global.campaign_mission if Global.campaign_mission is Dictionary else {}
				var dialogue_background := str(mission_dict.get("dialogue_background", "")).strip_edges()
				if dialogue_background.is_empty():
								dialogue_background = str(mission_dict.get("background", ""))
				if not dialogue_background.is_empty():
								bg_image.texture = MissionScript.load_texture(dialogue_background)
								# v148: мипмапы крупного фона диалога (отзыв №3).
								bg_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				root.add_child(bg_image)
				var dimmer := ColorRect.new()
				dimmer.color = Color(0.0, 0.0, 0.0, 0.72)
				dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				# Клик по затемнению — следующая реплика (или старт боя).
				dimmer.gui_input.connect(_on_dialogue_gui_input)
				root.add_child(dimmer)
				var window := PanelContainer.new()
				var window_style := ThemeManager.dialog_window_style()
				window_style.content_margin_left = 22.0
				window_style.content_margin_top = 18.0
				window_style.content_margin_right = 22.0
				window_style.content_margin_bottom = 18.0
				window.add_theme_stylebox_override("panel", window_style)
				window.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
				window.offset_left = 120.0
				window.offset_right = -120.0
				window.offset_top = -260.0
				window.offset_bottom = -36.0
				window.grow_vertical = Control.GROW_DIRECTION_BEGIN
				root.add_child(window)
				var window_row := HBoxContainer.new()
				window_row.add_theme_constant_override("separation", 18)
				window.add_child(window_row)
				# v44: фото говорящего — НАД ОКНОМ диалога: нижняя грань фото совпадает
				# с верхней гранью окна (окно: offset_top = -260).
				var photo := TextureRect.new()
				photo.name = "SpeakerPhoto"
				photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				photo.custom_minimum_size = Vector2(165, 220)
				photo.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
				photo.offset_left = 122.0
				photo.offset_right = 122.0 + 165.0
				photo.offset_bottom = -260.0
				photo.offset_top = -260.0 - 220.0
				photo.grow_vertical = Control.GROW_DIRECTION_BEGIN
				root.add_child(photo)
				var text_column := VBoxContainer.new()
				text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				text_column.add_theme_constant_override("separation", 8)
				window_row.add_child(text_column)
				var speaker_label := Label.new()
				speaker_label.name = "SpeakerName"
				UiStyle.style_heading(speaker_label, 18)
				# v61: инверсное окно — имя и текст перекрашиваются под окно.
				speaker_label.add_theme_color_override("font_color", ThemeManager.dialog_speaker_color())
				text_column.add_child(speaker_label)
				var text_label := Label.new()
				text_label.name = "SpeakerText"
				text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				text_label.add_theme_font_size_override("font_size", 17)
				text_label.add_theme_color_override("font_color", ThemeManager.dialog_text_color())
				text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
				text_column.add_child(text_label)
				# v52: кнопка «ДАЛЕЕ» УБРАНА — реплика листается кликом по окну
				# диалога, по затемнению (вне окна) и ПРОБЕЛОМ/ENTER.
				window.gui_input.connect(_on_dialogue_gui_input)
				add_child(root)
				_dialogue_root = root
				_apply_current_dialogue()

func _on_dialogue_gui_input(event: InputEvent) -> void:
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
								_advance_dialogue()

func _apply_current_dialogue() -> void:
				if not is_instance_valid(_dialogue_root) or _dialogue_index >= _dialogue_lines.size():
								return
				var entry := _dialogue_lines[_dialogue_index]
				var speaker_name := str(entry.get("name", "")).strip_edges()
				var text := str(entry.get("text", ""))
				var speaker_label := _dialogue_root.find_child("SpeakerName", true, false) as Label
				speaker_label.text = LocX.t(speaker_name) if not speaker_name.is_empty() else LocX.t("unknown_speaker")
				var text_label := _dialogue_root.find_child("SpeakerText", true, false) as Label
				# v50: реплика локализуется через LocX (ключ — исходный русский текст).
				text_label.text = LocX.t(text)
				var photo := _dialogue_root.find_child("SpeakerPhoto", true, false) as TextureRect
				photo.texture = MissionScript.load_texture(str(entry.get("photo", "")))
				# v148: мипмапы крупных фото говорящих (отзыв №3).
				photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				if photo.texture == null:
								photo.modulate = Color(0.5, 0.5, 0.55)
				else:
								photo.modulate = Color.WHITE
				AudioManager.play_sfx("click")

func _advance_dialogue() -> void:
				_dialogue_index += 1
				if _dialogue_index >= _dialogue_lines.size():
								if is_instance_valid(_dialogue_root):
												_dialogue_root.queue_free()
												_dialogue_root = null
								_launch_battle()
				else:
								_apply_current_dialogue()


class CampaignMap extends Control:
	# v82: КАРТА ЗАДАНИЙ — кружки миссий, соединённые линиями (цепочка кампании,
	# ветки с одним «порядком» открываются вместе и стоят рядом). Запертые
	# миссии видны с замком; наведение на кружок — краткое описание; клик —
	# полное окно миссии (описание, требования, враги, награда и кнопка
	# «НАЧАТЬ МИССИЮ»); клик по пустому месту карты закрывает окно.
	const UI_STYLE := preload("res://Scripts/UiStyle.gd")
	const NODE_RADIUS := 30.0
	const COL_SPACING := 186.0
	const ROW_SPACING := 126.0
	const MAP_MARGIN := 44.0

	var missions_chain: Array = []
	var start_callback: Callable = Callable()
	var _nodes: Array[Dictionary] = [] # {"mission": MissionData, "center": Vector2}
	var _links: Array[Vector2i] = [] # индексы узлов «из» -> «в» (между кластерами)
	var _selected_id := ""
	var _hovered_id := ""
	var _tooltip_panel: PanelContainer = null
	var _detail_panel: PanelContainer = null
	# v83: координатор закрытия окон миссий на остальных картах кампании.
	var detail_opened_callback: Callable = Callable()

	func _ready() -> void:
		mouse_filter = Control.MOUSE_FILTER_PASS # клики видны карте, колесо — прокрутке
		gui_input.connect(_on_map_gui_input)
		_build_map()

	# --- построение карты: кластеры, «змейка», связи, кнопки и подписи ------
	func _build_map() -> void:
		var clusters: Array = []
		for mission_value in missions_chain:
			var mission := mission_value as MissionData
			if mission == null:
				continue
			var mission_campaign := mission.campaign_id.strip_edges()
			var in_branch := not mission_campaign.is_empty() and mission.order > 0
			var placed := false
			if in_branch and not clusters.is_empty():
				var last_cluster: Array = clusters[clusters.size() - 1]
				var last_mission: MissionData = last_cluster[0]
				if last_mission.campaign_id.strip_edges() == mission_campaign and last_mission.order == mission.order:
					last_cluster.append(mission)
					placed = true
			if not placed:
				clusters.append([mission])
		var usable_width := get_viewport_rect().size.x - 48.0
		var columns := clampi(int((usable_width - 2.0 * MAP_MARGIN) / COL_SPACING), 3, 8)
		var cell_index := 0
		for cluster_value in clusters:
			var cluster: Array = cluster_value
			for cluster_mission_value in cluster:
				var cluster_mission := cluster_mission_value as MissionData
				var row := floori(float(cell_index) / float(columns))
				var cell_in_row := cell_index % columns
				var col := cell_in_row if row % 2 == 0 else columns - 1 - cell_in_row
				var center := Vector2(MAP_MARGIN + NODE_RADIUS + float(col) * COL_SPACING, MAP_MARGIN + NODE_RADIUS + float(row) * ROW_SPACING)
				_nodes.append({"mission": cluster_mission, "center": center})
				cell_index += 1
		var cluster_sizes: Array[int] = []
		for cluster_value in clusters:
			cluster_sizes.append((cluster_value as Array).size())
		var link_cursor := 0
		for size_index in range(cluster_sizes.size() - 1):
			var from_count := cluster_sizes[size_index]
			var to_count := cluster_sizes[size_index + 1]
			var to_begin := link_cursor + from_count
			for a_index in range(from_count):
				for b_index in range(to_count):
					_links.append(Vector2i(link_cursor + a_index, to_begin + b_index))
			link_cursor = to_begin
		var rows := ceili(float(maxi(cell_index, 1)) / float(columns))
		var canvas_width := 2.0 * MAP_MARGIN + float(columns) * COL_SPACING
		var canvas_height := 2.0 * MAP_MARGIN + float(rows) * ROW_SPACING + 54.0
		custom_minimum_size = Vector2(canvas_width, canvas_height)
		for node_index in range(_nodes.size()):
			var map_node: Dictionary = _nodes[node_index]
			var map_mission: MissionData = map_node["mission"]
			var map_center: Vector2 = map_node["center"]
			var mission_id := map_mission.id
			var node_button := Button.new()
			node_button.focus_mode = Control.FOCUS_NONE
			node_button.mouse_filter = Control.MOUSE_FILTER_STOP
			node_button.add_theme_stylebox_override("normal", StyleBoxEmpty.new())
			node_button.add_theme_stylebox_override("hover", StyleBoxEmpty.new())
			node_button.add_theme_stylebox_override("pressed", StyleBoxEmpty.new())
			node_button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
			var button_half := NODE_RADIUS + 10.0
			node_button.position = map_center - Vector2(button_half, button_half)
			node_button.size = Vector2(button_half * 2.0, button_half * 2.0)
			node_button.mouse_entered.connect(func(): _on_node_hover(mission_id, true))
			node_button.mouse_exited.connect(func(): _on_node_hover(mission_id, false))
			node_button.pressed.connect(func(): _select_node(mission_id))
			add_child(node_button)
			var name_label := Label.new()
			var mission_title := str(map_mission.title).strip_edges()
			name_label.text = LocX.t(mission_title) if not mission_title.is_empty() else LocX.t("mission")
			name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
			name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			name_label.add_theme_font_size_override("font_size", 12)
			name_label.add_theme_color_override("font_color", ThemeManager.c("text"))
			var label_width := COL_SPACING - 26.0
			name_label.position = map_center + Vector2(-label_width * 0.5, NODE_RADIUS + 6.0)
			name_label.size = Vector2(label_width, 42)
			add_child(name_label)

	# --- рисование: линии-связи и кружки -------------------------------------
	func _draw() -> void:
		var done_color := Color(0.42, 0.86, 0.42, 0.9)
		var open_color := ThemeManager.c("accent")
		var locked_color := ThemeManager.c("muted")
		for link in _links:
			var from_node: Dictionary = _nodes[link.x]
			var to_node: Dictionary = _nodes[link.y]
			var from_mission: MissionData = from_node["mission"]
			var to_mission: MissionData = to_node["mission"]
			var from_center: Vector2 = from_node["center"]
			var to_center: Vector2 = to_node["center"]
			var link_state := _link_state(from_mission, to_mission)
			var link_color := done_color if link_state == "done" else (open_color if link_state == "open" else locked_color)
			_draw_connection(from_center, to_center, link_color)
		for node_index in range(_nodes.size()):
			_draw_node(_nodes[node_index])

	func _draw_connection(from_center: Vector2, to_center: Vector2, color_value: Color) -> void:
		# Линия-связь: в одном ряду — прямая; между рядами — «шлагбаум» из трёх
		# пунктиров (вниз, поперёк, вниз), как дорожка на карте кампании.
		if absf(from_center.y - to_center.y) < 2.0:
			draw_dashed_line(from_center, to_center, color_value, 3.0, 7.0)
			return
		var mid_y := (from_center.y + to_center.y) * 0.5
		draw_dashed_line(from_center, Vector2(from_center.x, mid_y), color_value, 3.0, 7.0)
		draw_dashed_line(Vector2(from_center.x, mid_y), Vector2(to_center.x, mid_y), color_value, 3.0, 7.0)
		draw_dashed_line(Vector2(to_center.x, mid_y), to_center, color_value, 3.0, 7.0)

	func _draw_node(node_info: Dictionary) -> void:
		var node_mission: MissionData = node_info["mission"]
		var node_center: Vector2 = node_info["center"]
		var mission_id := node_mission.id
		var locked := _mission_locked(node_mission)
		var done := _mission_done(node_mission)
		var hovered := _hovered_id == mission_id
		var selected := _selected_id == mission_id
		var accent := ThemeManager.c("accent")
		var muted := ThemeManager.c("muted")
		var done_color := Color(0.42, 0.86, 0.42)
		var fill_color := ThemeManager.c("bg") if locked else ThemeManager.c("panel2")
		draw_circle(node_center, NODE_RADIUS, fill_color)
		var ring_color := done_color if done else (muted if locked else accent)
		var ring_width := 4.0 if (hovered or selected or done) else 2.5
		draw_arc(node_center, NODE_RADIUS - 2.0, 0.0, TAU, 48, ring_color, ring_width, true)
		if hovered:
			var hover_color := Color(ring_color.r, ring_color.g, ring_color.b, 0.55)
			draw_arc(node_center, NODE_RADIUS + 4.0, 0.0, TAU, 48, hover_color, 2.0, true)
		if selected:
			draw_arc(node_center, NODE_RADIUS + 7.0, 0.0, TAU, 48, accent, 2.0, true)
		if done:
			draw_line(node_center + Vector2(-9.0, 0.0), node_center + Vector2(-2.0, 8.0), done_color, 3.5, true)
			draw_line(node_center + Vector2(-2.0, 8.0), node_center + Vector2(10.0, -8.0), done_color, 3.5, true)
		elif locked:
			draw_rect(Rect2(node_center + Vector2(-8.0, -1.0), Vector2(16.0, 13.0)), muted, true)
			draw_arc(node_center + Vector2(0.0, -2.5), 6.5, PI, TAU, 20, muted, 2.5, true)
		else:
			var number_text := str(node_mission.order) if node_mission.order > 0 else ""
			if not number_text.is_empty():
				var font := get_theme_default_font()
				draw_string(font, node_center + Vector2(-24.0, -12.0), number_text, HORIZONTAL_ALIGNMENT_CENTER, 48.0, 22, accent)
			else:
				draw_circle(node_center, 5.0, accent)

	# --- состояние миссий -----------------------------------------------------
	func _mission_done(mission: MissionData) -> bool:
		return Global.is_campaign_mission_completed(mission.id)

	func _mission_locked(mission: MissionData) -> bool:
		if _mission_done(mission):
			return false
		var campaign_id := mission.campaign_id.strip_edges()
		if campaign_id.is_empty() or mission.order <= 0:
			return false
		for other_value in missions_chain:
			var other_mission := other_value as MissionData
			if other_mission == null or other_mission == mission:
				continue
			if other_mission.campaign_id.strip_edges() != campaign_id:
				continue
			if other_mission.order <= 0 or other_mission.order >= mission.order:
				continue
			if not _mission_done(other_mission):
				return true
		return false

	func _link_state(from_mission: MissionData, to_mission: MissionData) -> String:
		if _mission_done(from_mission) and _mission_done(to_mission):
			return "done"
		if not _mission_locked(from_mission) or not _mission_locked(to_mission):
			return "open"
		return "locked"

	func _find_mission(mission_id: String) -> MissionData:
		for node_info in _nodes:
			var node_mission: MissionData = node_info["mission"]
			if node_mission != null and node_mission.id == mission_id:
				return node_mission
		return null

	func _node_center(mission_id: String) -> Vector2:
		for node_info in _nodes:
			var node_mission: MissionData = node_info["mission"]
			if node_mission != null and node_mission.id == mission_id:
				return node_info["center"]
		return Vector2.ZERO

	# --- наведение: краткое описание ------------------------------------------
	func _on_node_hover(mission_id: String, entered: bool) -> void:
		if entered:
			_hovered_id = mission_id
			_show_tooltip(mission_id)
		else:
			if _hovered_id == mission_id:
				_hovered_id = ""
			_hide_tooltip()
		queue_redraw()

	func _show_tooltip(mission_id: String) -> void:
		if _selected_id == mission_id:
			return
		_hide_tooltip()
		var tip_mission := _find_mission(mission_id)
		if tip_mission == null:
			return
		var tip_panel := PanelContainer.new()
		tip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tip_panel.add_theme_stylebox_override("panel", UI_STYLE.panel_style(ThemeManager.c("panel2"), 10, ThemeManager.c("line_strong")))
		var tip_box := VBoxContainer.new()
		tip_box.add_theme_constant_override("separation", 4)
		tip_panel.add_child(tip_box)
		var tip_title := Label.new()
		var tip_title_text := str(tip_mission.title).strip_edges()
		tip_title.text = LocX.t(tip_title_text) if not tip_title_text.is_empty() else LocX.t("mission")
		tip_title.add_theme_font_size_override("font_size", 14)
		tip_title.add_theme_color_override("font_color", ThemeManager.c("text"))
		tip_box.add_child(tip_title)
		var tip_desc := Label.new()
		tip_desc.text = LocX.t(tip_mission.description)
		tip_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		tip_desc.custom_minimum_size = Vector2(360, 0)
		tip_desc.add_theme_font_size_override("font_size", 12)
		tip_desc.add_theme_color_override("font_color", ThemeManager.c("muted"))
		tip_box.add_child(tip_desc)
		add_child(tip_panel)
		tip_panel.reset_size()
		var anchor := _node_center(mission_id)
		var tip_pos := anchor + Vector2(NODE_RADIUS + 16.0, -tip_panel.size.y * 0.5)
		tip_pos.x = clampf(tip_pos.x, 4.0, size.x - tip_panel.size.x - 4.0)
		tip_pos.y = clampf(tip_pos.y, 4.0, size.y - tip_panel.size.y - 4.0)
		tip_panel.position = tip_pos
		_tooltip_panel = tip_panel

	func _hide_tooltip() -> void:
		if is_instance_valid(_tooltip_panel):
			_tooltip_panel.queue_free()
		_tooltip_panel = null

	# --- выделение: полное окно миссии ----------------------------------------
	func _select_node(mission_id: String) -> void:
		AudioManager.play_sfx("click")
		if _selected_id == mission_id:
			_selected_id = ""
			_close_detail()
			queue_redraw()
			return
		_selected_id = mission_id
		_hide_tooltip()
		if detail_opened_callback.is_valid():
			detail_opened_callback.call(self)
		_show_detail(mission_id)
		queue_redraw()

	func _show_detail(mission_id: String) -> void:
		_close_detail()
		var detail_mission := _find_mission(mission_id)
		if detail_mission == null:
			return
		var detail_panel := PanelContainer.new()
		detail_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		detail_panel.add_theme_stylebox_override("panel", UI_STYLE.panel_style(ThemeManager.c("panel2"), 14, ThemeManager.c("line_strong"), 2))
		add_child(detail_panel)
		var detail_margin := MarginContainer.new()
		for side_name in ["left", "top", "right", "bottom"]:
			detail_margin.add_theme_constant_override("margin_" + side_name, 14)
		detail_panel.add_child(detail_margin)
		var detail_box := VBoxContainer.new()
		detail_box.add_theme_constant_override("separation", 8)
		detail_margin.add_child(detail_box)
		var detail_title := Label.new()
		var detail_title_text := str(detail_mission.title).strip_edges()
		detail_title.text = LocX.t(detail_title_text) if not detail_title_text.is_empty() else LocX.t("mission")
		detail_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail_title.custom_minimum_size = Vector2(380, 0)
		detail_title.add_theme_font_size_override("font_size", 18)
		detail_title.add_theme_color_override("font_color", ThemeManager.c("text"))
		detail_box.add_child(detail_title)
		if detail_mission.order > 0 and not detail_mission.campaign_id.strip_edges().is_empty():
			var step_label := Label.new()
			step_label.text = LocX.t("campaign_step_d") % detail_mission.order
			step_label.add_theme_font_size_override("font_size", 12)
			step_label.add_theme_color_override("font_color", ThemeManager.c("muted"))
			detail_box.add_child(step_label)
		var detail_desc := Label.new()
		detail_desc.text = LocX.t(detail_mission.description)
		detail_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		detail_desc.custom_minimum_size = Vector2(380, 0)
		detail_desc.add_theme_font_size_override("font_size", 13)
		detail_desc.add_theme_color_override("font_color", ThemeManager.c("muted"))
		detail_box.add_child(detail_desc)
		var requirement_text := _requirement_text(detail_mission)
		if not requirement_text.is_empty():
			var requirement_label := Label.new()
			requirement_label.text = requirement_text
			requirement_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			requirement_label.custom_minimum_size = Vector2(380, 0)
			requirement_label.add_theme_font_size_override("font_size", 12)
			requirement_label.add_theme_color_override("font_color", ThemeManager.c("accent"))
			detail_box.add_child(requirement_label)
		var enemies_text := _enemies_summary(detail_mission)
		if not enemies_text.is_empty():
			var enemies_label := Label.new()
			enemies_label.text = enemies_text
			enemies_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			enemies_label.custom_minimum_size = Vector2(380, 0)
			enemies_label.add_theme_font_size_override("font_size", 12)
			enemies_label.add_theme_color_override("font_color", ThemeManager.c("text"))
			detail_box.add_child(enemies_label)
			# v87: КАРТИНКИ ВРАГОВ — миниатюры под текстовым списком.
			var enemy_entries := _collect_mission_enemy_entries(detail_mission)
			if not enemy_entries.is_empty():
				detail_box.add_child(_make_card_icon_row(enemy_entries, true))
		# v87: жёсткий состав игрока (если задан в миссии) — тоже картинками.
		if not detail_mission.player_card_ids.is_empty():
			var player_entries := _collect_mission_player_entries(detail_mission)
			if not player_entries.is_empty():
				var player_cards_label := Label.new()
				player_cards_label.text = LocX.t("mission_player_cards_title")
				player_cards_label.add_theme_font_size_override("font_size", 12)
				player_cards_label.add_theme_color_override("font_color", ThemeManager.c("muted"))
				detail_box.add_child(player_cards_label)
				detail_box.add_child(_make_card_icon_row(player_entries, false))
		var rewards_label := Label.new()
		rewards_label.text = LocX.t("reward") + detail_mission.rewards_summary()
		rewards_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		rewards_label.custom_minimum_size = Vector2(380, 0)
		rewards_label.add_theme_font_size_override("font_size", 13)
		rewards_label.add_theme_color_override("font_color", ThemeManager.c("accent"))
		detail_box.add_child(rewards_label)
		# v87: КАРТИНКИ НАГРАД — карты/паки миниатюрами, валюты — плашками.
		var reward_icons := _make_reward_icons_row(detail_mission)
		if reward_icons.get_child_count() > 0:
			detail_box.add_child(reward_icons)
		var locked := _mission_locked(detail_mission)
		if _mission_done(detail_mission):
			var done_label := Label.new()
			done_label.text = LocX.t("completed")
			done_label.add_theme_font_size_override("font_size", 13)
			done_label.add_theme_color_override("font_color", Color(0.42, 0.86, 0.42))
			detail_box.add_child(done_label)
		elif locked:
			var locked_label := Label.new()
			locked_label.text = LocX.t("mission_map_locked_note")
			locked_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			locked_label.add_theme_font_size_override("font_size", 12)
			locked_label.add_theme_color_override("font_color", ThemeManager.c("muted"))
			detail_box.add_child(locked_label)
		var start_button := Button.new()
		start_button.text = LocX.t("start_mission")
		start_button.custom_minimum_size = Vector2(200, 46)
		start_button.disabled = locked
		if locked:
			start_button.tooltip_text = LocX.t("mission_locked_complete_previous")
		start_button.pressed.connect(func(): _on_start_pressed(detail_mission))
		detail_box.add_child(start_button)
		detail_panel.reset_size()
		var anchor := _node_center(mission_id)
		var detail_pos := anchor + Vector2(NODE_RADIUS + 20.0, -40.0)
		detail_pos.x = clampf(detail_pos.x, 6.0, size.x - detail_panel.size.x - 6.0)
		detail_pos.y = clampf(detail_pos.y, 6.0, size.y - detail_panel.size.y - 6.0)
		detail_panel.position = detail_pos
		_detail_panel = detail_panel

	func _requirement_text(mission: MissionData) -> String:
		if mission.requirement == "milf":
			return LocX.t("mission_requirement_milf_only")
		if mission.requirement == "teen":
			return LocX.t("mission_requirement_teen_only")
		if mission.requirement == "single":
			return LocX.t("mission_requirement_one_player_card")
		return ""

	func _enemies_summary(mission: MissionData) -> String:
		if mission.enemy_ids.is_empty():
			return ""
		var enemy_records: Dictionary = {}
		var enemy_order: Array[String] = []
		var enemy_pool: Array[CardData] = CardDatabase.get_enemy_cards(true)
		for enemy_id_value in mission.enemy_ids:
			var enemy_id := str(enemy_id_value).strip_edges()
			if enemy_id.is_empty():
				continue
			if not enemy_records.has(enemy_id):
				var enemy_title := enemy_id
				for enemy_data in enemy_pool:
					if enemy_data != null and enemy_data.database_id == enemy_id:
						enemy_title = LocX.t(enemy_data.title)
						break
				enemy_records[enemy_id] = {"title": enemy_title, "count": 0}
				enemy_order.append(enemy_id)
			var record: Dictionary = enemy_records[enemy_id]
			record["count"] = int(record.get("count", 0)) + 1
		var parts: Array[String] = []
		for listed_id in enemy_order:
			var listed_record: Dictionary = enemy_records[listed_id]
			var listed_count := int(listed_record.get("count", 0))
			var listed_title := str(listed_record.get("title", listed_id))
			parts.append("%s ×%d" % [listed_title, listed_count] if listed_count > 1 else listed_title)
		if parts.is_empty():
			return ""
		return LocX.t("enemies_list") % ", ".join(parts)

	# --- v87: миниатюры карт и наград в окне миссии ---------------------------
	func _find_card_data_anywhere(wanted_id: String) -> CardData:
		var wanted := wanted_id.strip_edges()
		if wanted.is_empty():
			return null
		for pools in [CardDatabase.get_player_cards(true), CardDatabase.get_enemy_cards(true)]:
			for candidate in pools:
				if candidate != null and candidate.database_id == wanted:
					return candidate
		return null

	func _make_card_art_texture(card: CardData, is_enemy: bool) -> Texture2D:
		# v87: как в кабинете — авто-обложка уровня -> image_path -> заглушка.
		# При включённом скрытии картинок сразу заглушка (своя для врагов).
		if card != null and not CardDatabase.card_art_hidden:
			var cover_path := CardDatabase.get_card_auto_cover_path(card, 1)
			if not cover_path.is_empty():
				var cover_texture := CardDatabase.load_cover_texture(cover_path, false)
				if cover_texture != null:
					return cover_texture
			if not card.image_path.strip_edges().is_empty():
				var face_texture := CardDatabase.load_cover_texture(card.image_path, false)
				if face_texture != null:
					return face_texture
		return CardDatabase.get_card_placeholder_texture(is_enemy)

	# v90: параметр tooltip_value вместо tooltip_text — больше не затеняет
	# свойство Control.tooltip_text (предупреждение SHADOWED_VARIABLE_BASE_CLASS).
	func _make_icon_tile(texture: Texture2D, tooltip_value: String, count: int) -> Control:
		var tile := VBoxContainer.new()
		tile.add_theme_constant_override("separation", 2)
		var frame := PanelContainer.new()
		var frame_box := StyleBoxFlat.new()
		frame_box.bg_color = Color(0.0, 0.0, 0.0, 0.35)
		frame_box.set_corner_radius_all(8)
		frame_box.set_border_width_all(1)
		frame_box.border_color = ThemeManager.c("line_strong")
		frame.add_theme_stylebox_override("panel", frame_box)
		var image := TextureRect.new()
		image.texture = texture
		image.custom_minimum_size = Vector2(58, 58)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		image.tooltip_text = tooltip_value
		frame.add_child(image)
		tile.add_child(frame)
		if count > 1:
			var count_label := Label.new()
			count_label.text = "×%d" % count
			count_label.add_theme_font_size_override("font_size", 11)
			count_label.add_theme_color_override("font_color", ThemeManager.c("muted"))
			count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tile.add_child(count_label)
		return tile

	func _make_card_icon_tile(card: CardData, is_enemy: bool, count: int) -> Control:
		# v90: tooltip_name вместо tooltip_text — больше не затеняет свойство Control.
		var tooltip_name := ""
		if card != null:
			tooltip_name = LocX.t(card.title)
		return _make_icon_tile(_make_card_art_texture(card, is_enemy), tooltip_name, count)

	func _make_card_icon_row(entries: Array, is_enemy: bool) -> Control:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		for entry_variant in entries:
			var entry: Dictionary = entry_variant
			row.add_child(_make_card_icon_tile(entry.get("data") as CardData, is_enemy, maxi(1, int(entry.get("count", 1)))))
		return row

	func _collect_mission_enemy_entries(mission: MissionData) -> Array:
		var entries: Array = []
		var seen: Dictionary = {}
		var enemy_pool: Array[CardData] = CardDatabase.get_enemy_cards(true)
		for enemy_id_value in mission.enemy_ids:
			var enemy_id := str(enemy_id_value).strip_edges()
			if enemy_id.is_empty():
				continue
			var enemy_data: CardData = null
			for enemy_candidate in enemy_pool:
				if enemy_candidate != null and enemy_candidate.database_id == enemy_id:
					enemy_data = enemy_candidate
					break
			if not seen.has(enemy_id):
				seen[enemy_id] = {"data": enemy_data, "count": 0}
				entries.append(seen[enemy_id])
			seen[enemy_id]["count"] = int(seen[enemy_id]["count"]) + 1
		return entries

	func _collect_mission_player_entries(mission: MissionData) -> Array:
		var entries: Array = []
		var seen: Dictionary = {}
		for card_id_value in mission.player_card_ids:
			var card_id := str(card_id_value).strip_edges()
			if card_id.is_empty():
				continue
			var card_data := _find_card_data_anywhere(card_id)
			if not seen.has(card_id):
				seen[card_id] = {"data": card_data, "count": 0}
				entries.append(seen[card_id])
			seen[card_id]["count"] = int(seen[card_id]["count"]) + 1
		return entries

	func _make_currency_chip_tile(chip_kind: String, chip_count: int) -> Control:
		var chip := PanelContainer.new()
		var chip_color := Color(0.72, 0.76, 0.85)
		var chip_text := "×%d" % chip_count
		match chip_kind:
			"bbucks":
				chip_color = Color(0.42, 0.62, 1.0)
				chip_text = "%d Б$" % chip_count
			"silver":
				chip_color = Color(0.78, 0.82, 0.9)
				chip_text = "%d Ag" % chip_count
			"gold":
				chip_color = Color(1.0, 0.82, 0.35)
				chip_text = "%d Au" % chip_count
			"material":
				chip_color = Color(1.0, 0.6, 0.32)
				chip_text = "%d М" % chip_count
			"modifier":
				chip_color = Color(0.75, 0.5, 1.0)
				chip_text = LocX.t("modifikator_d") % chip_count
			"fragment":
				chip_color = Color(0.55, 0.9, 0.75)
				chip_text = LocX.t("un_fragment_d") % chip_count
		var chip_box := StyleBoxFlat.new()
		chip_box.bg_color = Color(chip_color.r, chip_color.g, chip_color.b, 0.22)
		chip_box.set_corner_radius_all(10)
		chip_box.set_border_width_all(1)
		chip_box.border_color = chip_color
		chip.add_theme_stylebox_override("panel", chip_box)
		var chip_margin := MarginContainer.new()
		for side_name in ["left", "top", "right", "bottom"]:
			chip_margin.add_theme_constant_override("margin_" + side_name, 7)
		var chip_label := Label.new()
		chip_label.text = chip_text
		chip_label.add_theme_font_size_override("font_size", 13)
		chip_label.add_theme_color_override("font_color", ThemeManager.c("text"))
		chip_margin.add_child(chip_label)
		chip.add_child(chip_margin)
		return chip

	func _make_reward_icons_row(mission: MissionData) -> Control:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		for reward_variant in mission.rewards:
			var reward: Dictionary = reward_variant
			var reward_kind := str(reward.get("type", ""))
			var reward_count := maxi(0, int(reward.get("count", 0)))
			if reward_count <= 0:
				continue
			match reward_kind:
				"card", "card_fragment":
					var reward_card := _find_card_data_anywhere(str(reward.get("card_id", "")))
					if reward_card != null:
						row.add_child(_make_card_icon_tile(reward_card, false, reward_count))
					else:
						# v87: карта без конкретного id (или не найдена) — рубашка карты.
						var fallback_text := LocX.t("karta_d") % reward_count
						row.add_child(_make_icon_tile(CardDatabase.get_card_back_texture(), fallback_text, reward_count))
				"pack":
					var pack_rarity := clampi(int(reward.get("rarity", 0)), 0, 2)
					var pack_text := LocX.t("pak_d") % reward_count
					row.add_child(_make_icon_tile(CardDatabase.load_card_pack_texture(pack_rarity), pack_text, reward_count))
				"bbucks", "silver", "gold", "material", "modifier", "fragment":
					row.add_child(_make_currency_chip_tile(reward_kind, reward_count))
		return row

	# --- закрытие окна: клик по пустому месту, ESC, повторный клик ------------
	func _close_detail() -> void:
		if is_instance_valid(_detail_panel):
			_detail_panel.queue_free()
		_detail_panel = null

	func _on_start_pressed(start_mission: MissionData) -> void:
		AudioManager.play_sfx("click")
		if start_callback.is_valid():
			start_callback.call(start_mission)

	func _on_map_gui_input(event: InputEvent) -> void:
		if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			if _selected_id != "" or is_instance_valid(_detail_panel):
				_selected_id = ""
				_close_detail()
				if detail_opened_callback.is_valid():
					detail_opened_callback.call(self)
				queue_redraw()

	func has_open_popup() -> bool:
		return not _selected_id.is_empty() or is_instance_valid(_detail_panel)

	func close_popup() -> void:
		_selected_id = ""
		_close_detail()
		_hide_tooltip()
		queue_redraw()
