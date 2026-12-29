# v137: без изменений от v136 (маркер версии — для проверки замены файлов).
# v128: СПЕЦ-ПЕРКИ КОМАНДЫ — у каждой карты-участника ВЫПАДАЮЩИЙ СПИСОК «ПЕРК КОМАНДЫ» (TeamData.member_perks): назначается ОБЫЧНЫЙ перк игры («ЩИТ»/«МУЛЬТИБЛОК»/«2×ЛЕЧ»/«ПРОВОК»), которого у карты могло не быть без команды. Перк задаётся для КАЖДОЙ команды отдельно, в самом редакторе команд (не в забеге); выдаётся карте при активации её команды в любом бою. # v83: ГЛАВНАЯ ГАЛОЧКА «ПРИМЕНЯТЬ СКРЫТЫЕ ПАРАМЕТРЫ» (TeamData.use_hidden_perks) — включает/выключает подмену скрытых параметров команды целиком; когда снята, ряды перков участников скрыты, а в бою команда сохраняет картам их собственные параметры.
# v82: ВЫБОР ФОТОГРАФИЙ УБРАН (фотографии определяются папками) и ручные бонусы команды отменены — все карты команды автоматически получают +20 к тем параметрам, которые у них есть (Battle.gd); вместо них — РЕДАКТОР СКРЫТЫХ ПАРАМЕТРОВ (MILF/TEEN/CURVY/PETITE) для каждой карты-участника (TeamData.hidden_perks); сохранённые обложки прежних команд не затираются.
# v59: ключи локализации — ЛАТИНСКИЕ snake_case (весь текст редактора команд); v50: названия карт в редакторе команд локализуются через LocX (Translations).
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Control

signal closed

const TEAM_DATABASE_SCRIPT = preload("res://Scripts/TeamDatabase.gd")
const TEAM_DATA_SCRIPT = preload("res://Scripts/TeamData.gd")
# v127: доступные спец-перки команды; индекс в списке = индекс пункта меню
# (пустая строка — «без перка»). Перк — ОБЫЧНЫЙ перк игры, действует в бою.
const TEAM_PERK_SLOTS: Array[String] = ["", "shield", "multiblock", "multiheal", "provocation"]
# v129: бонусы игры для галочек «ПЕРКИ ПРИ УЧАСТИИ В КОМАНДЕ» и простые перки.
const TEAM_EDITOR_BUFF_KEYS: Array[String] = ["shield", "multiblock", "multiheal", "provocation"]
const TEAM_MEMBER_BINARY_TRAITS: Array = [
	int(CardData.CardTrait.AUTO_TARGET), int(CardData.CardTrait.RAMPING_DAMAGE),
	int(CardData.CardTrait.HAS_BACK_DEFENSE), int(CardData.CardTrait.HEAL_AS_FLANK),
	int(CardData.CardTrait.BUSHES), int(CardData.CardTrait.STAN_ALL), int(CardData.CardTrait.HARDCORE),
	int(CardData.CardTrait.TEAM_PLAYER), int(CardData.CardTrait.RAISED_DEFENSE),
	int(CardData.CardTrait.MONSTER), int(CardData.CardTrait.BOOBY_TRAPS), int(CardData.CardTrait.WET),
]


var teams: Array[Resource] = []
var available_cards: Array[CardData] = []
var editing_team: Resource = null
var editing_path := ""
var current_member_ids := PackedStringArray()
# v20c: позиция ОСОБОЙ карты в порядке выхода на стол (0..N; N = конец).
var current_deploy_order_index := -1
var loading_form := false

var team_list: ItemList
var team_order_up_button: Button
var team_order_down_button: Button
var team_name_input: LineEdit
var team_description_input: TextEdit
var minimum_members_spin: SpinBox
var player_deploy_option: OptionButton
var enemy_deploy_option: OptionButton
var member_rows: VBoxContainer
var member_search_input: LineEdit
var member_checks: Dictionary = {}
var current_hidden_perks: Dictionary = {}
# v127: спец-перки команды — card_id → ключ перка ("shield"/"multiblock"/
# "multiheal"/"provocation") и выпадающие списки в рядах участников.
var current_member_perks: Dictionary = {}
var member_perk_options: Dictionary = {}
# v83: главная галочка применения скрытых параметров команды.
var use_hidden_perks_check: CheckBox = null
var animation_order_box: VBoxContainer
var status_label: Label
var delete_dialog: ConfirmationDialog

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_load_available_cards()
	teams = TEAM_DATABASE_SCRIPT.get_teams()
	_save_team_order()
	teams = TEAM_DATABASE_SCRIPT.get_teams()
	_refresh_team_list()
	_create_new_team_form()

	ThemeManager.register_refresh(_refresh_screen_theme)
	ThemeManager.apply(self)

func _refresh_screen_theme() -> void:
	# v24: перекраска экрана при переключении светлой/тёмной темы.
	ThemeManager.apply(self)

func _build_ui() -> void:
	var background := ColorRect.new()
	background.name = "TeamEditorBackground"
	background.color = Color(0.018, 0.022, 0.032, 0.99)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 14)
	add_child(margin)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	margin.add_child(root)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 10)
	root.add_child(header)
	var title := Label.new()
	title.text = LocX.t("team_editor")
	title.add_theme_font_size_override("font_size", 25)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var new_button := Button.new()
	new_button.text = LocX.t("new_team")
	new_button.custom_minimum_size = Vector2(150, 40)
	new_button.pressed.connect(_create_new_team_form)
	header.add_child(new_button)
	var save_button := Button.new()
	save_button.text = LocX.t("save")
	save_button.custom_minimum_size = Vector2(125, 40)
	save_button.pressed.connect(_save_team)
	header.add_child(save_button)
	var delete_button := Button.new()
	delete_button.text = LocX.t("delete")
	delete_button.custom_minimum_size = Vector2(105, 40)
	delete_button.pressed.connect(_confirm_delete_team)
	header.add_child(delete_button)
	var close_button := Button.new()
	close_button.text = LocX.t("close")
	close_button.custom_minimum_size = Vector2(110, 40)
	close_button.pressed.connect(_close_editor)
	header.add_child(close_button)

	status_label = Label.new()
	status_label.add_theme_font_size_override("font_size", 13)
	status_label.add_theme_color_override("font_color", Color(0.78, 0.80, 0.84))
	root.add_child(status_label)

	var columns := HBoxContainer.new()
	columns.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 12)
	root.add_child(columns)

	var list_panel := _make_panel(Vector2(230, 0))
	columns.add_child(list_panel)
	var list_margin := _make_panel_margin(list_panel, 10)
	var list_box := VBoxContainer.new()
	list_box.add_theme_constant_override("separation", 8)
	list_margin.add_child(list_box)
	var list_heading := _make_heading(LocX.t("team_priority"))
	list_box.add_child(list_heading)
	var priority_note := Label.new()
	priority_note.text = LocX.t("if_several_teams_activate_at_once_the_higher_one_wins_a_team_act")
	priority_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	priority_note.add_theme_font_size_override("font_size", 11)
	priority_note.add_theme_color_override("font_color", Color(0.72, 0.75, 0.80))
	list_box.add_child(priority_note)
	team_list = ItemList.new()
	team_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	team_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	team_list.item_selected.connect(_on_team_selected)
	list_box.add_child(team_list)
	var order_buttons := HBoxContainer.new()
	order_buttons.add_theme_constant_override("separation", 6)
	team_order_up_button = Button.new()
	team_order_up_button.text = LocX.t("up")
	team_order_up_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	team_order_up_button.pressed.connect(func(): _move_selected_team(-1))
	order_buttons.add_child(team_order_up_button)
	team_order_down_button = Button.new()
	team_order_down_button.text = LocX.t("down")
	team_order_down_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	team_order_down_button.pressed.connect(func(): _move_selected_team(1))
	order_buttons.add_child(team_order_down_button)
	list_box.add_child(order_buttons)

	var form_panel := _make_panel(Vector2(410, 0))
	columns.add_child(form_panel)
	var form_margin := _make_panel_margin(form_panel, 12)
	var form_scroll := ScrollContainer.new()
	form_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	form_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	form_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	form_margin.add_child(form_scroll)
	var form := VBoxContainer.new()
	form.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	form.add_theme_constant_override("separation", 9)
	form_scroll.add_child(form)

	form.add_child(_make_heading(LocX.t("team_parameters")))
	team_name_input = LineEdit.new()
	team_name_input.placeholder_text = LocX.t("team_name")
	team_name_input.custom_minimum_size.y = 34
	form.add_child(_field_row(LocX.t("title_2"), team_name_input))
	team_description_input = TextEdit.new()
	team_description_input.custom_minimum_size = Vector2(0, 72)
	team_description_input.placeholder_text = LocX.t("team_description_optional")
	form.add_child(_field_row(LocX.t("description_2"), team_description_input))
	minimum_members_spin = SpinBox.new()
	minimum_members_spin.min_value = 0
	minimum_members_spin.max_value = 9
	minimum_members_spin.step = 1
	minimum_members_spin.value = 0
	minimum_members_spin.custom_minimum_size.x = 90
	form.add_child(_field_row(LocX.t("member_threshold_0_all"), minimum_members_spin))

	player_deploy_option = OptionButton.new()
	player_deploy_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	form.add_child(_field_row(LocX.t("player_special_card"), player_deploy_option))
	enemy_deploy_option = OptionButton.new()
	enemy_deploy_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	form.add_child(_field_row(LocX.t("enemy_special_card"), enemy_deploy_option))
	# v20c: при смене особой карты список порядка обновляется сразу.
	player_deploy_option.item_selected.connect(func(_option_index: int): _refresh_animation_order())
	enemy_deploy_option.item_selected.connect(func(_option_index: int): _refresh_animation_order())
	var deploy_note := Label.new()
	deploy_note.text = LocX.t("when_the_team_activates_the_chosen_special_card_appears_on_a_fre")
	deploy_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	deploy_note.add_theme_font_size_override("font_size", 11)
	deploy_note.add_theme_color_override("font_color", Color(0.72, 0.75, 0.80))
	form.add_child(deploy_note)

	form.add_child(HSeparator.new())
	form.add_child(_make_heading(LocX.t("team_bonuses")))
	var bonus_note := Label.new()
	# v82: бонусы команды больше НЕ задаются вручную: при активации команды
	# каждая её карта автоматически получает +20 к имеющимся параметрам.
	bonus_note.text = LocX.t("team_auto_bonus_note")
	bonus_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bonus_note.add_theme_font_size_override("font_size", 12)
	bonus_note.add_theme_color_override("font_color", Color(0.72, 0.75, 0.80))
	form.add_child(bonus_note)

	var members_panel := _make_panel(Vector2(0, 0))
	members_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	columns.add_child(members_panel)
	var members_margin := _make_panel_margin(members_panel, 12)
	var members_layout := HBoxContainer.new()
	members_layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	members_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	members_layout.add_theme_constant_override("separation", 12)
	members_margin.add_child(members_layout)

	var member_list_box := VBoxContainer.new()
	member_list_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	member_list_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	member_list_box.add_theme_constant_override("separation", 8)
	members_layout.add_child(member_list_box)
	member_list_box.add_child(_make_heading(LocX.t("members_2")))
	var member_help := Label.new()
	member_help.text = LocX.t("team_hidden_perks_hint")
	member_help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	member_help.add_theme_font_size_override("font_size", 12)
	member_help.add_theme_color_override("font_color", Color(0.72, 0.75, 0.80))
	member_list_box.add_child(member_help)
	# v83: главная галочка — применять ли скрытые параметры команды вообще.
	use_hidden_perks_check = CheckBox.new()
	use_hidden_perks_check.text = LocX.t("apply_team_hidden_perks")
	use_hidden_perks_check.tooltip_text = LocX.t("apply_team_hidden_perks_hint")
	use_hidden_perks_check.add_theme_font_size_override("font_size", 12)
	use_hidden_perks_check.custom_minimum_size = Vector2(0, 26)
	use_hidden_perks_check.button_pressed = true
	use_hidden_perks_check.toggled.connect(func(_pressed: bool):
		AudioManager.play_sfx("click")
		_refresh_member_rows()
	)
	member_list_box.add_child(use_hidden_perks_check)
	member_search_input = LineEdit.new()
	member_search_input.placeholder_text = LocX.t("search_cards")
	member_search_input.clear_button_enabled = true
	member_search_input.text_changed.connect(_apply_member_search)
	member_list_box.add_child(member_search_input)
	# v20: ПОРЯДОК КАРТ НА СТОЛЕ ПРИ АКТИВАЦИИ КОМАНДЫ — задаётся тут,
	# кнопками вверх/вниз. Анимация активации раскладывает карты слева
	# направо ровно в этом порядке (он же сохраняется в member_card_ids).
	var order_heading := Label.new()
	order_heading.text = LocX.t("card_order_on_the_table_at_activation_left_to_right")
	order_heading.add_theme_font_size_override("font_size", 12)
	order_heading.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
	member_list_box.add_child(order_heading)
	animation_order_box = VBoxContainer.new()
	animation_order_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	animation_order_box.add_theme_constant_override("separation", 4)
	member_list_box.add_child(animation_order_box)
	var member_scroll := ScrollContainer.new()
	member_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	member_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	member_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	member_list_box.add_child(member_scroll)
	member_rows = VBoxContainer.new()
	member_rows.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	member_rows.add_theme_constant_override("separation", 7)
	member_scroll.add_child(member_rows)



	delete_dialog = ConfirmationDialog.new()
	delete_dialog.dialog_text = LocX.t("delete_the_selected_team")
	delete_dialog.confirmed.connect(_delete_team)
	add_child(delete_dialog)

func _load_available_cards() -> void:
	available_cards.clear()
	var player_cards: Array[CardData] = CardDatabase.get_player_cards(true)
	var enemy_cards: Array[CardData] = CardDatabase.get_enemy_cards(true)
	for data in player_cards + enemy_cards:
		if data == null or data.database_id.strip_edges().is_empty():
			continue
		var already_added := false
		for existing in available_cards:
			if existing.database_id == data.database_id:
				already_added = true
				break
		if not already_added:
			available_cards.append(data)
	available_cards.sort_custom(func(a: CardData, b: CardData) -> bool:
		var title_a := LocX.t(a.title).to_lower().replace("ё", "е")
		var title_b := LocX.t(b.title).to_lower().replace("ё", "е")
		return title_a < title_b
	)
	_refresh_member_rows()
	_populate_deploy_options()

func _populate_deploy_options() -> void:
	if is_instance_valid(player_deploy_option):
		player_deploy_option.clear()
		player_deploy_option.add_item(LocX.t("do_not_deploy"), 0)
		player_deploy_option.set_item_metadata(0, "")
	if is_instance_valid(enemy_deploy_option):
		enemy_deploy_option.clear()
		enemy_deploy_option.add_item(LocX.t("do_not_deploy"), 0)
		enemy_deploy_option.set_item_metadata(0, "")
	for data in available_cards:
		if data == null:
			continue
		if data.defense <= 0 and is_instance_valid(player_deploy_option):
			var player_index := player_deploy_option.item_count
			player_deploy_option.add_item(LocX.t(data.title), player_index)
			player_deploy_option.set_item_metadata(player_index, data.database_id)
		elif data.defense > 0 and is_instance_valid(enemy_deploy_option):
			var enemy_index := enemy_deploy_option.item_count
			enemy_deploy_option.add_item(LocX.t(data.title), enemy_index)
			enemy_deploy_option.set_item_metadata(enemy_index, data.database_id)

func _select_deploy_card(option: OptionButton, card_id: String) -> void:
	if not is_instance_valid(option):
		return
	for option_index in range(option.item_count):
		if str(option.get_item_metadata(option_index)) == card_id:
			option.select(option_index)
			return
	option.select(0)

func _make_panel(minimum_size: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = minimum_size
	panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.040, 0.052, 0.96)
	style.border_color = Color(0.48, 0.52, 0.60, 0.8)
	style.set_border_width_all(1)
	style.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _make_panel_margin(panel: Control, value: int) -> MarginContainer:
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, value)
	panel.add_child(margin)
	return margin

func _make_heading(text_value: String) -> Label:
	var label := Label.new()
	label.text = text_value
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color(0.90, 0.82, 0.62))
	return label

func _field_row(label_text: String, input: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var label := Label.new()
	label.text = label_text
	label.custom_minimum_size.x = 142
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 12)
	row.add_child(label)
	input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(input)
	return row

func _refresh_team_list() -> void:
	if not is_instance_valid(team_list):
		return
	team_list.clear()
	for team_index in range(teams.size()):
		var team: Resource = teams[team_index]
		var index := team_list.add_item("%02d  ·  %s" % [team_index + 1, str(team.get("title"))])
		team_list.set_item_metadata(index, str(team.resource_path))
	_update_team_order_buttons()

func _on_team_selected(index: int) -> void:
	if index < 0 or index >= team_list.item_count:
		return
	var selected_path := str(team_list.get_item_metadata(index))
	for team in teams:
		if team.resource_path == selected_path:
			_load_team_into_form(team)
			_update_team_order_buttons()
			return

func _update_team_order_buttons() -> void:
	if not is_instance_valid(team_order_up_button) or not is_instance_valid(team_order_down_button):
		return
	var selected := team_list.get_selected_items() if is_instance_valid(team_list) else PackedInt32Array()
	var selected_index := int(selected[0]) if not selected.is_empty() else -1
	team_order_up_button.disabled = selected_index <= 0
	team_order_down_button.disabled = selected_index < 0 or selected_index >= teams.size() - 1

func _save_team_order() -> int:
	for team_index in range(teams.size()):
		var team: Resource = teams[team_index]
		team.set("priority", team_index)
		var save_result: Dictionary = TEAM_DATABASE_SCRIPT.save_team(team, team.resource_path)
		var save_error := int(save_result.get("error", FAILED))
		if save_error != OK:
			return save_error
	return OK

func _move_selected_team(direction: int) -> void:
	if not is_instance_valid(team_list):
		return
	var selected := team_list.get_selected_items()
	if selected.is_empty():
		return
	var current_index := int(selected[0])
	var target_index := current_index + direction
	if target_index < 0 or target_index >= teams.size():
		return
	var moved_team: Resource = teams[current_index]
	teams[current_index] = teams[target_index]
	teams[target_index] = moved_team
	var save_error := _save_team_order()
	if save_error != OK:
		teams = TEAM_DATABASE_SCRIPT.get_teams()
		_refresh_team_list()
		status_label.text = LocX.t("failed_to_save_team_order") + error_string(save_error)
		return
	teams = TEAM_DATABASE_SCRIPT.get_teams()
	_refresh_team_list()
	team_list.select(target_index)
	_load_team_into_form(teams[target_index])
	_update_team_order_buttons()
	status_label.text = LocX.t("priority_changed_s_is_now_s") % [str(teams[target_index].get("title")), LocX.t("higher") if direction < 0 else LocX.t("lower")]

func _create_new_team_form() -> void:
	loading_form = true
	editing_team = null
	editing_path = ""
	current_member_ids = PackedStringArray()
	current_deploy_order_index = 0
	current_hidden_perks.clear()
	# v127: у новой команды спец-перков участников нет.
	current_member_perks.clear()
	# v83: новая команда начинается с ВЫКЛЮЧЕННОЙ галочкой — скрытые
	# параметры команды применяются только после её включения.
	if is_instance_valid(use_hidden_perks_check):
		use_hidden_perks_check.set_pressed_no_signal(false)
	loading_form = false
	if is_instance_valid(team_list):
		team_list.deselect_all()
	_update_team_order_buttons()
	_refresh_member_rows()
	status_label.text = LocX.t("new_team_pick_members_and_save_it")

func _load_team_into_form(team: Resource) -> void:
	if team == null:
		return
	loading_form = true
	editing_team = team
	editing_path = team.resource_path
	team_name_input.text = str(team.get("title"))
	team_description_input.text = str(team.get("description"))
	minimum_members_spin.value = clampi(int(team.get("minimum_members")), 0, 9)
	_select_deploy_card(player_deploy_option, CardDatabase.translate_legacy_card_id(str(team.get("player_deploy_card_id"))))
	_select_deploy_card(enemy_deploy_option, CardDatabase.translate_legacy_card_id(str(team.get("enemy_deploy_card_id"))))
	# v82: скрытые параметры команды — замена собственных скрытых параметров
	# карты, пока команда активна (пусто — без замены).
	current_hidden_perks.clear()
	var hidden_perks_value: Variant = team.get("hidden_perks")
	if hidden_perks_value is Dictionary:
		for perk_card_id_value in (hidden_perks_value as Dictionary).keys():
			var perk_list_value: Variant = (hidden_perks_value as Dictionary)[str(perk_card_id_value)]
			var packed_perks := PackedInt32Array()
			if perk_list_value is PackedInt32Array or perk_list_value is Array:
				for perk_entry in perk_list_value:
					packed_perks.append(int(perk_entry))
			if not packed_perks.is_empty():
				current_hidden_perks[str(perk_card_id_value)] = packed_perks
	# v129: ПЕРКИ ПРИ УЧАСТИИ В КОМАНДЕ (старое строковое значение из v127 —
	# один перк-ключ — игнорируется; новый формат — словарь с buffs/traits).
	current_member_perks.clear()
	var member_perks_value: Variant = team.get("member_perks")
	if member_perks_value is Dictionary:
		for team_perk_card_id_value in (member_perks_value as Dictionary).keys():
			var entry_value: Variant = (member_perks_value as Dictionary).get(str(team_perk_card_id_value), {})
			if entry_value is Dictionary and not (entry_value as Dictionary).is_empty():
				var migrated_entry: Dictionary = (entry_value as Dictionary).duplicate(true)
				# v133: галочка «ПЕРКИ КОМАНДЫ» — по умолчанию ВКЛЮЧЕНА (записи без
				# ключа — настройки v129/v130 — применяются сразу).
				if not migrated_entry.has("enabled"):
					migrated_entry["enabled"] = true
				current_member_perks[str(team_perk_card_id_value)] = migrated_entry
	# v83: галочка применения скрытых параметров команды. У старых команд
	# поля нет — тогда она включена, если наборы уже заданы (поведение
	# сохраняется), иначе выключена.
	if is_instance_valid(use_hidden_perks_check):
		var use_value: Variant = team.get("use_hidden_perks")
		use_hidden_perks_check.set_pressed_no_signal(bool(use_value) if use_value != null else not current_hidden_perks.is_empty())
	current_member_ids = PackedStringArray()
	var members_value: Variant = team.get("member_card_ids")
	if members_value is PackedStringArray:
		current_member_ids = members_value.duplicate()
	elif members_value is Array:
		for card_id in members_value:
			current_member_ids.append(CardDatabase.translate_legacy_card_id(str(card_id)))
	# v16: наследные id участников переводятся на стандартные и при правке.
	var translated_members := PackedStringArray()
	for member_id in current_member_ids:
		translated_members.append(CardDatabase.translate_legacy_card_id(str(member_id)))
	current_member_ids = translated_members
	# v20c: порядковый номер особой карты (0 — первой, N — после последней;
	# у старых команд поля нет — особая карта идёт в конце, как раньше).
	# v23: у Resource.get() только один аргумент — значение по умолчанию
	# подставляем вручную (null = свойства нет, например у старых команд).
	var raw_deploy_value: Variant = team.get("deploy_order_index")
	var raw_deploy_index: int = int(raw_deploy_value) if raw_deploy_value != null else -1
	if raw_deploy_index < 0:
		current_deploy_order_index = current_member_ids.size()
	else:
		current_deploy_order_index = clampi(raw_deploy_index, 0, current_member_ids.size())
	loading_form = false
	_refresh_member_rows()
	status_label.text = LocX.t("editing_team_s") % str(team.get("title"))

func _apply_member_search(query: String) -> void:
	var normalized := query.strip_edges().to_lower().replace("ё", "е")
	if not is_instance_valid(member_rows):
		return
	for row_node in member_rows.get_children():
		var row := row_node as Control
		if not is_instance_valid(row):
			continue
		var card_id := str(row.get_meta("card_id", ""))
		var data := _find_card_data(card_id)
		var title := LocX.t(data.title).to_lower().replace("ё", "е") if data != null else card_id.to_lower()
		row.visible = normalized.is_empty() or title.contains(normalized) or card_id.to_lower().contains(normalized)

func _refresh_member_rows() -> void:
	if not is_instance_valid(member_rows):
		return
	for child in member_rows.get_children():
		member_rows.remove_child(child)
		child.queue_free()
	member_checks.clear()
	# v127: ряды спец-перков пересобираются вместе с рядами участников.
	member_perk_options.clear()
	# v83: когда главная галочка снята, ряды скрытых параметров скрыты —
	# команда не будет подменять их в бою.
	var perks_enabled := is_instance_valid(use_hidden_perks_check) and use_hidden_perks_check.button_pressed
	var ordered_cards: Array = available_cards.duplicate()
	ordered_cards.sort_custom(func(a: CardData, b: CardData) -> bool:
		var a_is_member := current_member_ids.has(a.database_id)
		var b_is_member := current_member_ids.has(b.database_id)
		if a_is_member != b_is_member:
			return a_is_member
		var a_title := LocX.t(a.title).to_lower().replace("ё", "е")
		var b_title := LocX.t(b.title).to_lower().replace("ё", "е")
		if a_title == b_title:
			return a.database_id.to_lower() < b.database_id.to_lower()
		return a_title < b_title
	)
	for data in ordered_cards:
		var card_id: String = str(data.database_id)
		var row_panel := PanelContainer.new()
		row_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var row_style := StyleBoxFlat.new()
		row_style.bg_color = Color(0.065, 0.072, 0.088, 0.92)
		row_style.set_corner_radius_all(3)
		row_panel.add_theme_stylebox_override("panel", row_style)
		row_panel.set_meta("card_id", card_id)
		member_rows.add_child(row_panel)
		var row_margin := MarginContainer.new()
		for side in ["left", "top", "right", "bottom"]:
			row_margin.add_theme_constant_override("margin_" + side, 6)
		row_panel.add_child(row_margin)
		var row_box := VBoxContainer.new()
		row_box.add_theme_constant_override("separation", 4)
		row_margin.add_child(row_box)
		var header := HBoxContainer.new()
		header.add_theme_constant_override("separation", 6)
		row_box.add_child(header)
		var check := CheckBox.new()
		check.text = LocX.t(data.title)
		check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		check.button_pressed = current_member_ids.has(card_id)
		check.toggled.connect(func(pressed: bool): _on_member_toggled(card_id, pressed))
		header.add_child(check)
		var id_label := Label.new()
		id_label.text = card_id
		id_label.add_theme_font_size_override("font_size", 10)
		id_label.add_theme_color_override("font_color", Color(0.58, 0.62, 0.70))
		header.add_child(id_label)
		member_checks[card_id] = check
		# v82: СКРЫТЫЕ ПАРАМЕТРЫ КОМАНДЫ — вместо выбора командных фотографий.
		# Для каждой карты-участника можно активировать ДРУГИЕ скрытые параметры
		# (MILF/TEEN/CURVY/PETITE): пока команда активна, они заменяют её
		# собственные скрытые параметры. Ряд показывается только у участников.
		var is_member_card := current_member_ids.has(card_id)
		var perks_row := HBoxContainer.new()
		perks_row.add_theme_constant_override("separation", 8)
		row_box.add_child(perks_row)
		var perks_label := Label.new()
		perks_label.text = LocX.t("hidden_params_row")
		perks_label.add_theme_font_size_override("font_size", 11)
		perks_label.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
		perks_row.add_child(perks_label)
		for hidden_trait in CardData.HIDDEN_PARAM_TRAITS:
			var perk_check := CheckBox.new()
			perk_check.text = LocX.trait_short(int(hidden_trait))
			perk_check.add_theme_font_size_override("font_size", 11)
			perk_check.tooltip_text = LocX.t("invisible_card_parameter_not_a_perk_and_has_no_combat_effects")
			perk_check.button_pressed = _team_hidden_has(card_id, int(hidden_trait))
			perk_check.toggled.connect(func(pressed_value: bool): _set_team_hidden_perk(card_id, int(hidden_trait), pressed_value))
			perks_row.add_child(perk_check)
		perks_row.visible = is_member_card and perks_enabled
		for perk_child in perks_row.get_children():
			if perk_child is CheckBox:
				(perk_child as CheckBox).disabled = not perks_enabled
		row_panel.set_meta("perks_row", perks_row)
		# v127: СПЕЦ-ПЕРК КОМАНДЫ этой карты — ОБЫЧНЫЙ перк игры («ЩИТ»/
		# «МУЛЬТИБЛОК»/«2×ЛЕЧ»/«ПРОВОК»), назначаемый в редакторе команд и
		# выдаваемый карте при активации её команды в любом бою. Ряд виден
		# только у карт-участников (как ряд скрытых параметров).
		# v129: ПЕРКИ ПРИ УЧАСТИИ В КОМАНДЕ — как со скрытыми параметрами, только
		# со ВСЕМИ обычными перками: бонусы игры (щит/мультиблок/2×леч/провок) —
		# галочками (все сразу), УРОВНИ перков атаки (2×/3×/5×) и блока (2/3) —
		# списками, остальные простые перки — галочками. Пока команда активна,
		# настроенный набор ЗАМЕНЯЕТ собственные перки карты (Battle.gd,
		# _apply_team_member_perks). Ряд виден только у карт-участников.
		var perk_entry: Dictionary = _team_member_perk_entry(card_id)
		var team_perk_block := VBoxContainer.new()
		team_perk_block.add_theme_constant_override("separation", 4)
		row_box.add_child(team_perk_block)
		var team_perk_header := Label.new()
		team_perk_header.text = LocX.t("team_editor_member_perk_row")
		team_perk_header.add_theme_font_size_override("font_size", 11)
		team_perk_header.add_theme_color_override("font_color", Color(0.62, 0.85, 0.62))
		team_perk_block.add_child(team_perk_header)
		# v133: ГАЛОЧКА «ПЕРКИ КОМАНДЫ» УЧАСТНИКА — по умолчанию ВКЛЮЧЕНА:
		# выбранные перки применяются сразу; снята — карта играет только своими.
		var enabled_check := CheckBox.new()
		enabled_check.text = LocX.t("team_editor_member_perks_enabled")
		enabled_check.tooltip_text = LocX.t("team_editor_member_perks_enabled_hint")
		enabled_check.add_theme_font_size_override("font_size", 11)
		enabled_check.button_pressed = bool(perk_entry.get("enabled", true))
		enabled_check.toggled.connect(func(pressed_value: bool):
			var entry_dict := _team_member_perk_entry(card_id)
			entry_dict["enabled"] = pressed_value
			current_member_perks[card_id] = entry_dict
		)
		team_perk_block.add_child(enabled_check)
		var buffs_row := HBoxContainer.new()
		buffs_row.add_theme_constant_override("separation", 8)
		team_perk_block.add_child(buffs_row)
		var member_buffs_value: Variant = perk_entry.get("buffs", {})
		var member_buffs: Dictionary = member_buffs_value if member_buffs_value is Dictionary else {}
		for buff_key in TEAM_EDITOR_BUFF_KEYS:
			var buff_check := CheckBox.new()
			buff_check.text = _team_editor_perk_option_label(str(buff_key))
			buff_check.add_theme_font_size_override("font_size", 11)
			buff_check.button_pressed = bool(member_buffs.get(str(buff_key), false))
			buff_check.toggled.connect(func(pressed_value: bool): _set_team_member_buff(card_id, str(buff_key), pressed_value))
			buffs_row.add_child(buff_check)
		# v133: УРОВНИ атаки (2×/3×/5×) и блока (2/3) — теми же ГАЛОЧКАМИ в общем
		# списке перков: витрина перков участника теперь ПОЛНАЯ (17 боевых перков).
		var traits_flow := HFlowContainer.new()
		traits_flow.add_theme_constant_override("horizontal_separation", 6)
		traits_flow.add_theme_constant_override("vertical_separation", 4)
		team_perk_block.add_child(traits_flow)
		var member_traits_value: Variant = perk_entry.get("traits", [])
		var member_traits: Array = member_traits_value if member_traits_value is Array else []
		var all_member_traits: Array = [
			int(CardData.CardTrait.DOUBLE_ATTACK), int(CardData.CardTrait.TRIPLE_ATTACK), int(CardData.CardTrait.PENTA_ATTACK),
			int(CardData.CardTrait.BLOCK_2), int(CardData.CardTrait.BLOCK_3),
		]
		all_member_traits.append_array(TEAM_MEMBER_BINARY_TRAITS)
		for binary_trait in all_member_traits:
			var trait_check := CheckBox.new()
			trait_check.text = LocX.trait_short(int(binary_trait))
			trait_check.add_theme_font_size_override("font_size", 11)
			trait_check.tooltip_text = CardData.get_trait_info(int(binary_trait))
			# v133: перк, который у карты УЖЕ ЕСТЬ и без команды, — подсвечен зелёным.
			if data.card_traits.has(int(binary_trait)):
				trait_check.add_theme_color_override("font_color", Color(0.45, 0.85, 0.55))
				trait_check.tooltip_text += "\n" + LocX.t("team_editor_member_perk_own")
			trait_check.button_pressed = member_traits.has(int(binary_trait))
			trait_check.toggled.connect(func(pressed_value: bool): _set_team_member_trait(card_id, int(binary_trait), pressed_value))
			traits_flow.add_child(trait_check)
		team_perk_block.visible = is_member_card
		row_panel.set_meta("team_perk_row", team_perk_block)
	_apply_member_search(member_search_input.text if is_instance_valid(member_search_input) else "")
	_refresh_animation_order()

# --- Порядок карт на столе при активации команды (v20) ---------------------------

func _refresh_animation_order() -> void:
	if not is_instance_valid(animation_order_box):
		return
	for child in animation_order_box.get_children():
		animation_order_box.remove_child(child)
		child.queue_free()
	# v20c: в порядке участвует и ОСОБАЯ карта команды — у неё свой
	# порядковый номер (current_deploy_order_index). Если на столе для особой
	# карты нет свободного места, бой отправляет её в руку и расставляет
	# остальные карты, игнорируя её позицию в веере.
	var special_cards := _get_chosen_deploy_cards()
	if current_member_ids.is_empty() and special_cards.is_empty():
		var empty_label := Label.new()
		empty_label.text = LocX.t("no_members_selected")
		empty_label.add_theme_font_size_override("font_size", 11)
		empty_label.add_theme_color_override("font_color", Color(0.58, 0.62, 0.70))
		animation_order_box.add_child(empty_label)
		return
	var insert_at := clampi(current_deploy_order_index, 0, current_member_ids.size())
	var order_rows: Array = []
	var fill_index := 0
	for member_id in current_member_ids:
		if fill_index == insert_at:
			for special_card in special_cards:
				order_rows.append(special_card)
		order_rows.append({"id": str(member_id), "special": false, "side": ""})
		fill_index += 1
	if insert_at >= current_member_ids.size():
		for special_card in special_cards:
			order_rows.append(special_card)
	var display_index := 0
	var member_index := 0
	for row_data in order_rows:
		var is_special := bool(row_data.get("special", false))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		var number_label := Label.new()
		number_label.text = "%d." % (display_index + 1)
		number_label.custom_minimum_size.x = 26.0
		number_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		number_label.add_theme_font_size_override("font_size", 12)
		number_label.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
		row.add_child(number_label)
		var data := _find_card_data(str(row_data.get("id", "")))
		var title_label := Label.new()
		if is_special:
			title_label.text = LocX.t("s_special_s") % [LocX.t(data.title) if data != null else str(row_data.get("id", "")), str(row_data.get("side", ""))]
			title_label.add_theme_color_override("font_color", Color(0.98, 0.84, 0.5))
		else:
			title_label.text = LocX.t(data.title) if data != null else str(row_data.get("id", ""))
		title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		title_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		title_label.clip_text = true
		title_label.add_theme_font_size_override("font_size", 12)
		row.add_child(title_label)
		var up_button := Button.new()
		up_button.text = "↑"
		up_button.custom_minimum_size = Vector2(30, 24)
		up_button.focus_mode = Control.FOCUS_NONE
		up_button.tooltip_text = LocX.t("higher_in_the_deploy_order")
		var down_button := Button.new()
		down_button.text = "↓"
		down_button.custom_minimum_size = Vector2(30, 24)
		down_button.focus_mode = Control.FOCUS_NONE
		down_button.tooltip_text = LocX.t("lower_in_the_deploy_order")
		if is_special:
			up_button.disabled = insert_at <= 0
			down_button.disabled = insert_at >= current_member_ids.size()
			up_button.pressed.connect(_move_deploy_order.bind(-1))
			down_button.pressed.connect(_move_deploy_order.bind(1))
		else:
			up_button.disabled = member_index == 0
			down_button.disabled = member_index >= current_member_ids.size() - 1
			up_button.pressed.connect(_move_member_order.bind(str(row_data.get("id", "")), -1))
			down_button.pressed.connect(_move_member_order.bind(str(row_data.get("id", "")), 1))
			member_index += 1
		row.add_child(up_button)
		row.add_child(down_button)
		animation_order_box.add_child(row)
		display_index += 1

func _move_deploy_order(delta: int) -> void:
	# v20c: сдвиг особой карты команды по порядку выхода на стол.
	var limit := current_member_ids.size()
	current_deploy_order_index = clampi(current_deploy_order_index + delta, 0, limit)
	_refresh_animation_order()

func _get_chosen_deploy_cards() -> Array:
	# Выбранные особые карты команды (игрок и/или противник).
	var result: Array = []
	var player_deploy_id := _get_selected_deploy_card_id(player_deploy_option)
	if not player_deploy_id.is_empty():
		result.append({"id": player_deploy_id, "special": true, "side": LocX.t("player")})
	var enemy_deploy_id := _get_selected_deploy_card_id(enemy_deploy_option)
	if not enemy_deploy_id.is_empty():
		result.append({"id": enemy_deploy_id, "special": true, "side": LocX.t("enemy")})
	return result

func _move_member_order(card_id: String, delta: int) -> void:
	# Сдвиг участника вверх/вниз в порядке выхода карт на стол.
	var ids := PackedStringArray(current_member_ids)
	var index := ids.find(card_id)
	if index < 0:
		return
	var target := clampi(index + delta, 0, ids.size() - 1)
	if target == index:
		return
	ids.remove_at(index)
	ids.insert(target, card_id)
	current_member_ids = ids
	_refresh_animation_order()

func _on_member_toggled(card_id: String, pressed: bool) -> void:
	if pressed:
		if not current_member_ids.has(card_id):
			current_member_ids.append(card_id)
	else:
		current_member_ids.erase(card_id)
	# v82: ряд скрытых параметров виден ТОЛЬКО у карт-участников.
	_set_member_row_perks_visible(card_id, pressed)
	# v127: ряд спец-перка команды виден только у карт-участников.
	_set_member_row_team_perk_visible(card_id, pressed)
	_sort_member_row_nodes()
	_refresh_animation_order()

# v82: СКРЫТЫЕ ПАРАМЕТРЫ КОМАНДЫ — состояние выбранных перков участников
# (card_id -> PackedInt32Array из CardData.HIDDEN_PARAM_TRAITS).
func _team_hidden_has(card_id: String, trait_id: int) -> bool:
	var stored: Variant = current_hidden_perks.get(card_id, null)
	if stored is PackedInt32Array or stored is Array:
		return stored.has(trait_id)
	return false

func _set_team_hidden_perk(card_id: String, trait_id: int, pressed_value: bool) -> void:
	var packed := PackedInt32Array()
	var stored: Variant = current_hidden_perks.get(card_id, null)
	if stored is PackedInt32Array or stored is Array:
		for perk_entry in stored:
			packed.append(int(perk_entry))
	if pressed_value and not packed.has(trait_id):
		packed.append(trait_id)
	elif not pressed_value:
		packed.erase(trait_id)
	if packed.is_empty():
		current_hidden_perks.erase(card_id)
	else:
		current_hidden_perks[card_id] = packed

func _set_member_row_perks_visible(card_id: String, visible_value: bool) -> void:
	if not is_instance_valid(member_rows):
		return
	for row_node in member_rows.get_children():
		var row := row_node as Control
		if is_instance_valid(row) and str(row.get_meta("card_id", "")) == card_id:
			var perks_row_value: Variant = row.get_meta("perks_row", null)
			if perks_row_value is Control and is_instance_valid(perks_row_value):
				(perks_row_value as Control).visible = visible_value
			return

# v127: СПЕЦ-ПЕРК КОМАНДЫ — подпись пункта меню (пустой ключ — «без перка»).
func _team_editor_perk_option_label(perk_key: String) -> String:
	if perk_key.is_empty():
		return LocX.t("team_editor_perk_none")
	match perk_key:
		"multiblock":
			return LocX.t("casino_badge_multiblock")
		"multiheal":
			return LocX.t("casino_badge_multiheal")
		"provocation":
			return LocX.t("casino_badge_provocation")
	return LocX.t("casino_badge_shield")

# v129: ПЕРКИ ПРИ УЧАСТИИ В КОМАНДЕ — доступ к набору перков карты-участника
# (current_member_perks[card_id] = {"buffs": {...}, "traits": [...]}).
func _team_member_perk_entry(card_id: String) -> Dictionary:
	var entry_value: Variant = current_member_perks.get(card_id, {})
	return entry_value if entry_value is Dictionary else {}

func _team_member_traits_list(entry: Dictionary) -> Array:
	var traits_value: Variant = entry.get("traits", [])
	var result: Array = []
	if traits_value is Array:
		for trait_value in traits_value:
			result.append(int(trait_value))
	return result

func _set_team_member_buff(card_id: String, perk_key: String, pressed_value: bool) -> void:
	var entry := _team_member_perk_entry(card_id)
	var buffs_value: Variant = entry.get("buffs", {})
	var buffs: Dictionary = buffs_value if buffs_value is Dictionary else {}
	if pressed_value:
		buffs[perk_key] = true
	else:
		buffs.erase(perk_key)
	entry["buffs"] = buffs
	current_member_perks[card_id] = entry

func _set_team_member_trait(card_id: String, trait_id: int, pressed_value: bool) -> void:
	var entry := _team_member_perk_entry(card_id)
	var traits: Array = []
	for trait_value in _team_member_traits_list(entry):
		if int(trait_value) != trait_id:
			traits.append(int(trait_value))
	if pressed_value:
		traits.append(trait_id)
	entry["traits"] = traits
	current_member_perks[card_id] = entry

func _set_member_row_team_perk_visible(card_id: String, visible_value: bool) -> void:
	if not is_instance_valid(member_rows):
		return
	for row_node in member_rows.get_children():
		var row := row_node as Control
		if is_instance_valid(row) and str(row.get_meta("card_id", "")) == card_id:
			var team_perk_row_value: Variant = row.get_meta("team_perk_row", null)
			if team_perk_row_value is Control and is_instance_valid(team_perk_row_value):
				(team_perk_row_value as Control).visible = visible_value
			return

func _sort_member_row_nodes() -> void:
	if not is_instance_valid(member_rows):
		return
	var ordered_cards: Array = available_cards.duplicate()
	ordered_cards.sort_custom(func(a: CardData, b: CardData) -> bool:
		var a_is_member := current_member_ids.has(a.database_id)
		var b_is_member := current_member_ids.has(b.database_id)
		if a_is_member != b_is_member:
			return a_is_member
		var a_title := LocX.t(a.title).to_lower().replace("ё", "е")
		var b_title := LocX.t(b.title).to_lower().replace("ё", "е")
		if a_title == b_title:
			return a.database_id.to_lower() < b.database_id.to_lower()
		return a_title < b_title
	)
	var rows_by_card: Dictionary = {}
	for row_node in member_rows.get_children():
		var row := row_node as Control
		if is_instance_valid(row):
			rows_by_card[str(row.get_meta("card_id", ""))] = row
	for target_index in range(ordered_cards.size()):
		var card_id := str(ordered_cards[target_index].database_id)
		if rows_by_card.has(card_id):
			var row_to_move := rows_by_card[card_id] as Control
			if is_instance_valid(row_to_move):
				member_rows.move_child(row_to_move, target_index)

func _find_card_data(card_id: String) -> CardData:
	for data in available_cards:
		if data.database_id == card_id:
			return data
	return null

func _make_team_id(title: String) -> String:
	var base := title.to_lower().strip_edges().replace(" ", "_")
	for invalid_char in ["/", "\\", ":", "*", "?", "\"", "<", ">", "|"]:
		base = base.replace(invalid_char, "_")
	if base.is_empty():
		base = "team"
	var candidate := base
	var suffix := 2
	while FileAccess.file_exists(Global.get_game_data_path("teams/" + candidate + ".tres")):
		candidate = base + "_" + str(suffix)
		suffix += 1
	return candidate

func _get_selected_deploy_card_id(option: OptionButton) -> String:
	if not is_instance_valid(option) or option.selected < 0 or option.selected >= option.item_count:
		return ""
	return str(option.get_item_metadata(option.selected))

func _save_team() -> void:
	var title := team_name_input.text.strip_edges()
	if title.is_empty():
		status_label.text = LocX.t("enter_the_team_name")
		return
	var member_ids := PackedStringArray()
	# v82: выбор фотографий убран — фотографии определяются папками;
	# сохранённые обложки прежних команд не трогаются (см. ниже).
	for card_id_variant in member_checks.keys():
		var card_id := str(card_id_variant)
		if not bool((member_checks[card_id] as CheckBox).button_pressed):
			continue
		member_ids.append(card_id)
	# v20: участники сохраняются В ПОРЯДКЕ АНИМАЦИИ (список выше) — он же
	# задаёт порядок карт на столе при активации команды.
	var ordered_ids := PackedStringArray()
	for card_id_variant in current_member_ids:
		var card_id := str(card_id_variant)
		if member_ids.has(card_id):
			ordered_ids.append(card_id)
	for card_id in member_ids:
		if not ordered_ids.has(card_id):
			ordered_ids.append(card_id)
	member_ids = ordered_ids
	if member_ids.size() < 2:
		status_label.text = LocX.t("a_team_requires_at_least_two_members")
		return
	var team: Resource = null
	if editing_team != null:
		team = editing_team.duplicate(true) as Resource
	else:
		team = TEAM_DATA_SCRIPT.new() as Resource
	if team == null:
		status_label.text = LocX.t("failed_to_create_team_data")
		return
	var team_id := str(team.get("team_id"))
	if editing_team == null or team_id.is_empty():
		team_id = _make_team_id(title)
	team.set("team_id", team_id)
	team.set("title", title)
	team.set("description", team_description_input.text.strip_edges())
	team.set("minimum_members", clampi(int(minimum_members_spin.value), 0, 9))
	team.set("player_deploy_card_id", _get_selected_deploy_card_id(player_deploy_option))
	team.set("enemy_deploy_card_id", _get_selected_deploy_card_id(enemy_deploy_option))
	team.set("priority", int(editing_team.get("priority")) if editing_team != null else teams.size())
	team.set("member_card_ids", member_ids)
	# v83: галочка применения скрытых параметров команды.
	team.set("use_hidden_perks", is_instance_valid(use_hidden_perks_check) and use_hidden_perks_check.button_pressed)
	# v20c: позиция особой карты в порядке выхода на стол.
	team.set("deploy_order_index", clampi(current_deploy_order_index, 0, member_ids.size()))
	# v82: ручные бонусы команды отменены (+20 начисляется автоматически в бою),
	# поле bonuses больше не перезаписывается; сохранённые обложки прежних
	# команд НЕ затираются — фотографии определяются папками.
	var stored_covers: Variant = team.get("alternate_covers")
	team.set("alternate_covers", stored_covers if stored_covers is Dictionary else {})
	# v82: скрытые параметры участников (для не-участников не сохраняются).
	var hidden_perks_save: Dictionary = {}
	for perk_card_id_value in current_hidden_perks.keys():
		var perk_card_id := str(perk_card_id_value)
		if member_ids.has(perk_card_id):
			hidden_perks_save[perk_card_id] = current_hidden_perks[perk_card_id]
	team.set("hidden_perks", hidden_perks_save)
	# v129: ПЕРКИ ПРИ УЧАСТИИ В КОМАНДЕ — сохраняются только для карт-участников
	# и только непустые наборы (buffs — словарь ключ→true, traits — список перков).
	var member_perks_save: Dictionary = {}
	for team_perk_card_id_value in current_member_perks.keys():
		var team_perk_card_id := str(team_perk_card_id_value)
		if not member_ids.has(team_perk_card_id):
			continue
		var entry_value: Variant = current_member_perks.get(team_perk_card_id, {})
		if not (entry_value is Dictionary):
			continue
		var entry: Dictionary = entry_value
		var clean_entry: Dictionary = {}
		clean_entry["enabled"] = bool(entry.get("enabled", true))
		var buffs_value: Variant = entry.get("buffs", {})
		if buffs_value is Dictionary and not (buffs_value as Dictionary).is_empty():
			clean_entry["buffs"] = buffs_value
		var traits_value: Variant = entry.get("traits", [])
		if traits_value is Array and not (traits_value as Array).is_empty():
			var clean_traits: Array = []
			for trait_value in traits_value:
				clean_traits.append(int(trait_value))
			clean_entry["traits"] = clean_traits
		if not clean_entry.is_empty():
			member_perks_save[team_perk_card_id] = clean_entry
	team.set("member_perks", member_perks_save)
	var save_result: Dictionary = TEAM_DATABASE_SCRIPT.save_team(team, editing_path)
	var save_error := int(save_result.get("error", FAILED))
	if save_error != OK:
		status_label.text = LocX.t("save_error") + error_string(save_error)
		return
	editing_path = str(save_result.get("path", ""))
	editing_team = team
	teams = TEAM_DATABASE_SCRIPT.get_teams()
	var order_error := _save_team_order()
	teams = TEAM_DATABASE_SCRIPT.get_teams()
	_refresh_team_list()
	for index in range(team_list.item_count):
		if str(team_list.get_item_metadata(index)) == editing_path:
			team_list.select(index)
			break
	_update_team_order_buttons()
	_refresh_member_rows()
	if order_error != OK:
		status_label.text = LocX.t("team_saved_but_failed_to_write_the_order") + error_string(order_error)
	else:
		status_label.text = LocX.t("team_s_saved_members_d") % [title, member_ids.size()]

func _confirm_delete_team() -> void:
	if editing_team == null or editing_path.is_empty():
		status_label.text = LocX.t("select_a_saved_team_first")
		return
	delete_dialog.dialog_text = LocX.t("delete_team_s") % str(editing_team.get("title"))
	delete_dialog.popup_centered()

func _delete_team() -> void:
	var delete_error := TEAM_DATABASE_SCRIPT.delete_team(editing_path)
	if delete_error != OK:
		status_label.text = LocX.t("delete_error") + error_string(delete_error)
		return
	teams = TEAM_DATABASE_SCRIPT.get_teams()
	_save_team_order()
	teams = TEAM_DATABASE_SCRIPT.get_teams()
	_refresh_team_list()
	_create_new_team_form()
	status_label.text = LocX.t("team_deleted")

func _close_editor() -> void:
	closed.emit()
	queue_free()
