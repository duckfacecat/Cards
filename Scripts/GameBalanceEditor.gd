extends Control

signal closed

var starting_gold_spin: SpinBox
var xp_level_2_spin: SpinBox
var xp_level_3_spin: SpinBox
var reward_spins: Dictionary = {}
var combat_spins: Dictionary = {}

const REWARD_LABELS := {
	"played": "Разыграл карту",
	"block": "Заблокировал атаку (общая награда)",
	"block_top": "Защита верхом",
	"block_front": "Защита передом",
	"block_back": "Защита тылом",
	"block_combo_2": "Комбинация двух защит",
	"block_combo_3": "Комбинация трёх защит",
	"block_combo_top_front": "Комбинация: верх + перед",
	"block_combo_top_back": "Комбинация: верх + зад",
	"block_combo_front_back": "Комбинация: перед + зад",
	"block_combo_all_three": "Комбинация всех трёх защит",
	"heal": "Вылечил другую карту",
	"healed": "Получил лечение",
	"vampirism": "Вампиризм / обратное лечение",
	"counter_attack": "Контратаковал врага",
	"flank_attack": "Провёл тыловую атаку",
	"enemy_damaged": "Нанёс урон врагу",
	"player_damaged": "Получил урон от врага",
	"enemy_killed": "Уничтожил врага",
	"stun": "Применил стан",
	"dirty_defense": "Получил грязную защиту",
	"dirty_top": "Получил грязную верхнюю защиту",
	"dirty_front": "Получил грязную переднюю защиту",
	"dirty_back": "Получил грязную заднюю защиту",
	"clean_dirty_defense": "Очистил грязную защиту",
	"clean_dirty_top": "Очистил грязную верхнюю защиту",
	"clean_dirty_front": "Очистил грязную переднюю защиту",
	"clean_dirty_back": "Очистил грязную заднюю защиту",
	"player_death": "Карта игрока погибла",
	"survived_round": "Пережил раунд"
}

const REWARD_GROUPS := {
	"Основные действия": ["played", "enemy_damaged", "enemy_killed", "player_damaged", "player_death", "survived_round"],
	"Защита": ["block", "block_top", "block_front", "block_back", "block_combo_2", "block_combo_3", "block_combo_top_front", "block_combo_top_back", "block_combo_front_back", "block_combo_all_three"],
	"Лечение и тактика": ["heal", "healed", "vampirism", "counter_attack", "flank_attack", "stun"],
	"Грязная защита": ["dirty_defense", "dirty_top", "dirty_front", "dirty_back", "clean_dirty_defense", "clean_dirty_top", "clean_dirty_front", "clean_dirty_back"]
}

const COMBAT_SETTING_GROUPS := {
	"Перки и атаки": [
		{"key": "raised_defense_multiplier", "label": "Контратака · общий множитель", "min": 1.0, "max": 5.0, "step": 0.1},
		{"key": "double_attack_hits", "label": "Двойная атака · число ударов", "min": 1.0, "max": 10.0, "step": 1.0},
		{"key": "triple_attack_hits", "label": "Тройная атака · число ударов", "min": 1.0, "max": 10.0, "step": 1.0},
		{"key": "penta_attack_hits", "label": "Пятерная атака · число ударов", "min": 1.0, "max": 15.0, "step": 1.0},
		{"key": "ramping_damage_per_turn", "label": "Рост урона · за ход", "min": 0.0, "max": 100.0, "step": 0.5},
		{"key": "bushes_front_damage_multiplier", "label": "Кусты · получаемый урон", "min": 0.0, "max": 3.0, "step": 0.05},
		{"key": "flank_attack_multiplier", "label": "Тыловая атака · множитель", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "counter_attack_multiplier", "label": "Контратака · множитель", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "enraged_damage_multiplier", "label": "Ярость · множитель урона", "min": 0.0, "max": 5.0, "step": 0.1},
		{"key": "enraged_counter_attack_multiplier", "label": "Ярость · контратака", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "booby_traps_avoid_chance", "label": "Ловушки · шанс избежать урона (%)", "min": 0.0, "max": 100.0, "step": 1.0},
		{"key": "booby_traps_counter_chance", "label": "Ловушки · шанс контратаки (%)", "min": 0.0, "max": 100.0, "step": 1.0}
	],
	"Количество связей и атака за связи": [
		{"key": "block_2_connections", "label": "Двойной блок · макс. связей", "min": 1.0, "max": 3.0, "step": 1.0},
		{"key": "block_3_connections", "label": "Тройной блок · макс. связей", "min": 1.0, "max": 5.0, "step": 1.0},
		{"key": "stan_all_connections", "label": "Стан · макс. связей", "min": 1.0, "max": 5.0, "step": 1.0},
		{"key": "single_front_attack", "label": "1 связь · передняя атака", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "single_top_attack", "label": "1 связь · верхняя атака", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "single_back_attack", "label": "1 связь · задняя атака", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "front_top_attack", "label": "Перед + верх · атака", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "top_back_attack", "label": "Верх + зад · атака", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "front_back_attack", "label": "Перед + зад · атака", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "front_top_back_attack", "label": "Три связи · атака", "min": 0.0, "max": 8.0, "step": 0.05}
	],
	"Получаемый урон по защитам": [
		{"key": "single_front_taken", "label": "1 связь · передняя защита", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "single_top_taken", "label": "1 связь · верхняя защита", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "single_back_taken", "label": "1 связь · задняя защита", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "front_top_front_taken", "label": "Перед + верх · урон переду", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "front_top_top_taken", "label": "Перед + верх · урон верху", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "front_top_back_taken", "label": "Перед + верх · урон заду", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "top_back_front_taken", "label": "Верх + зад · урон переду", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "top_back_top_taken", "label": "Верх + зад · урон верху", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "top_back_back_taken", "label": "Верх + зад · урон заду", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "front_back_front_taken", "label": "Перед + зад · урон переду", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "front_back_top_taken", "label": "Перед + зад · урон верху", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "front_back_back_taken", "label": "Перед + зад · урон заду", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "triple_front_taken", "label": "3 связи · урон переду", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "triple_top_taken", "label": "3 связи · урон верху", "min": 0.0, "max": 5.0, "step": 0.05},
		{"key": "triple_back_taken", "label": "3 связи · урон заду", "min": 0.0, "max": 5.0, "step": 0.05}
	],
	"Водяной щит": [
		{"key": "water_shield_energy_cost", "label": "Стоимость щита · энергия", "min": 0.0, "max": 20.0, "step": 1.0},
		{"key": "water_shield_damage_multiplier", "label": "Щит · множитель получаемого урона", "min": 0.0, "max": 3.0, "step": 0.05}
	],
	# v187: СПОСОБНОСТИ ИГРОКА — цена энергии (стан/очистка/шлепок) и сила шлепка.
	"Способности игрока": [
		{"key": "stun_energy_cost", "label": "Стан · энергия", "min": 0.0, "max": 20.0, "step": 1.0},
		{"key": "cleanse_energy_cost", "label": "Очистка · энергия", "min": 0.0, "max": 20.0, "step": 1.0},
		{"key": "slap_energy_cost", "label": "Шлепок · энергия", "min": 0.0, "max": 20.0, "step": 1.0},
		{"key": "slap_defense_amount", "label": "Шлепок · прибавка к защите", "min": 1.0, "max": 50.0, "step": 1.0}
	]
}

var root_layout: VBoxContainer

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_meta("ui_screen_id", "game_balance_editor")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_ui()

func _build_ui() -> void:
	var background := ColorRect.new()
	background.name = "BalanceEditorBackground"
	background.color = Color(0.02, 0.02, 0.02)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.z_index = -10
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var margins := MarginContainer.new()
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margins.add_theme_constant_override("margin_" + side, 10)
	add_child(margins)

	root_layout = VBoxContainer.new()
	root_layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_layout.add_theme_constant_override("separation", 6)
	margins.add_child(root_layout)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	root_layout.add_child(header)
	var title_box := VBoxContainer.new()
	title_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_box.add_theme_constant_override("separation", 2)
	header.add_child(title_box)
	var title := Label.new()
	title.text = "ПАРАМЕТРЫ ИГРЫ"
	title.add_theme_font_size_override("font_size", 21)
	title.add_theme_color_override("font_color", Color.WHITE)
	title_box.add_child(title)
	var subtitle := Label.new()
	subtitle.text = "Боевые перки, связи, щиты, экономика и опыт карт"
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	title_box.add_child(subtitle)
	var close_button := Button.new()
	close_button.text = "ЗАКРЫТЬ  Esc"
	close_button.custom_minimum_size = Vector2(145, 42)
	close_button.pressed.connect(_close)
	header.add_child(close_button)

	var gold_panel := PanelContainer.new()
	root_layout.add_child(gold_panel)
	var gold_row := HBoxContainer.new()
	gold_row.add_theme_constant_override("separation", 8)
	gold_panel.add_child(gold_row)
	var gold_text := VBoxContainer.new()
	gold_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gold_text.add_theme_constant_override("separation", 2)
	gold_row.add_child(gold_text)
	gold_panel.custom_minimum_size.y = 52
	var gold_title := Label.new()
	gold_title.text = "СТАРТОВОЕ ЗОЛОТО"
	gold_title.add_theme_font_size_override("font_size", 13)
	gold_text.add_child(gold_title)
	var gold_hint := Label.new()
	gold_hint.text = "Золото игрока перед битвой."
	gold_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	gold_hint.add_theme_font_size_override("font_size", 10)
	gold_hint.add_theme_color_override("font_color", Color(0.72, 0.72, 0.72))
	gold_text.add_child(gold_hint)
	starting_gold_spin = _make_spin(0, 9999, int(Global.game_balance.get("starting_gold", 0)))
	starting_gold_spin.custom_minimum_size = Vector2(160, 42)
	gold_row.add_child(starting_gold_spin)

	var progression_panel := PanelContainer.new()
	progression_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_layout.add_child(progression_panel)
	var progression_box := VBoxContainer.new()
	progression_box.add_theme_constant_override("separation", 3)
	progression_panel.add_child(progression_box)
	var progression_heading := Label.new()
	progression_heading.text = "ОПЫТ ДЛЯ ПОВЫШЕНИЯ УРОВНЯ"
	progression_heading.add_theme_font_size_override("font_size", 13)
	progression_box.add_child(progression_heading)
	var progression_row := HBoxContainer.new()
	progression_row.add_theme_constant_override("separation", 18)
	progression_box.add_child(progression_row)
	var level_2_box := VBoxContainer.new()
	level_2_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	progression_row.add_child(level_2_box)
	var level_2_label := Label.new()
	level_2_label.text = "Всего опыта для уровня 2"
	level_2_box.add_child(level_2_label)
	xp_level_2_spin = _make_spin(1, 100000, int(Global.game_balance.get("xp_to_level_2", 100)))
	xp_level_2_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_2_box.add_child(xp_level_2_spin)
	var level_3_box := VBoxContainer.new()
	level_3_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	progression_row.add_child(level_3_box)
	var level_3_label := Label.new()
	level_3_label.text = "Всего опыта для уровня 3"
	level_3_box.add_child(level_3_label)
	xp_level_3_spin = _make_spin(2, 200000, int(Global.game_balance.get("xp_to_level_3", 300)))
	xp_level_3_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	level_3_box.add_child(xp_level_3_spin)
	xp_level_2_spin.value_changed.connect(func(value: float): xp_level_3_spin.min_value = value + 1.0)

	var rewards_scroll := ScrollContainer.new()
	rewards_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rewards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	rewards_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rewards_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	root_layout.add_child(rewards_scroll)
	var scroll_content := VBoxContainer.new()
	scroll_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_content.add_theme_constant_override("separation", 8)
	rewards_scroll.add_child(scroll_content)
	var combat_heading := Label.new()
	combat_heading.text = "БОЕВЫЕ ПАРАМЕТРЫ · ПЕРКИ, СВЯЗИ И ЗАЩИТА"
	combat_heading.add_theme_font_size_override("font_size", 18)
	combat_heading.add_theme_color_override("font_color", Color(0.86, 0.80, 0.66))
	scroll_content.add_child(combat_heading)
	var saved_combat: Dictionary = Global.game_balance.get("combat", {})
	for group_name in COMBAT_SETTING_GROUPS:
		var group_heading := Label.new()
		group_heading.text = str(group_name)
		group_heading.add_theme_font_size_override("font_size", 14)
		group_heading.add_theme_color_override("font_color", Color(0.74, 0.82, 0.88))
		scroll_content.add_child(group_heading)
		var combat_grid := GridContainer.new()
		combat_grid.columns = 4
		combat_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		combat_grid.add_theme_constant_override("h_separation", 7)
		combat_grid.add_theme_constant_override("v_separation", 5)
		scroll_content.add_child(combat_grid)
		for setting in COMBAT_SETTING_GROUPS[group_name]:
			_add_combat_setting(combat_grid, setting, saved_combat)

	var rewards_heading := Label.new()
	rewards_heading.text = "ОПЫТ ЗА ДЕЙСТВИЯ"
	rewards_heading.add_theme_font_size_override("font_size", 18)
	rewards_heading.add_theme_color_override("font_color", Color.WHITE)
	scroll_content.add_child(rewards_heading)
	var rewards_grid := GridContainer.new()
	rewards_grid.columns = 4
	rewards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	rewards_grid.add_theme_constant_override("h_separation", 7)
	rewards_grid.add_theme_constant_override("v_separation", 5)
	scroll_content.add_child(rewards_grid)
	var saved_rewards: Dictionary = Global.game_balance.get("xp_rewards", {})
	for group_name in REWARD_GROUPS:
		for action in REWARD_GROUPS[group_name]:
			if REWARD_LABELS.has(action):
				_add_reward_card(rewards_grid, str(action), saved_rewards)

	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 10)
	root_layout.add_child(footer)
	var save_hint := Label.new()
	save_hint.text = "Боевые коэффициенты, стоимость щита, награды и пороги уровней сохраняются отдельно от накопленного опыта карт."
	save_hint.add_theme_font_size_override("font_size", 12)
	save_hint.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	save_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(save_hint)
	var save_button := Button.new()
	save_button.text = "СОХРАНИТЬ ИЗМЕНЕНИЯ"
	save_button.custom_minimum_size = Vector2(190, 38)
	save_button.pressed.connect(_save)
	footer.add_child(save_button)

	Global.register_ui_element(background, "game_balance_editor.background")
	Global.register_ui_element(gold_panel, "game_balance_editor.gold_panel")
	Global.register_ui_element(title, "game_balance_editor.title")
	Global.register_ui_element(save_button, "game_balance_editor.save")
	Global.register_ui_screen(self, "game_balance_editor", background)

func _add_combat_setting(parent: GridContainer, setting: Dictionary, saved_combat: Dictionary) -> void:
	var key := str(setting.get("key", ""))
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 50)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	panel.add_child(row)
	var label := Label.new()
	label.text = str(setting.get("label", key))
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.add_theme_font_size_override("font_size", 11)
	row.add_child(label)
	var spin := SpinBox.new()
	spin.min_value = float(setting.get("min", 0.0))
	spin.max_value = float(setting.get("max", 10.0))
	spin.step = float(setting.get("step", 0.05))
	spin.value = float(saved_combat.get(key, 1.0))
	spin.custom_minimum_size = Vector2(82, 32)
	spin.size_flags_horizontal = Control.SIZE_SHRINK_END
	spin.allow_greater = false
	spin.allow_lesser = false
	spin.rounded = false
	spin.get_line_edit().add_theme_font_size_override("font_size", 11)
	row.add_child(spin)
	combat_spins[key] = spin

func _add_reward_card(parent: GridContainer, action: String, saved_rewards: Dictionary) -> void:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(0, 48)
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 5)
	panel.add_child(row)
	var label := Label.new()
	label.text = str(REWARD_LABELS[action])
	label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.autowrap_mode = TextServer.AUTOWRAP_OFF
	label.add_theme_font_size_override("font_size", 11)
	label.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	row.add_child(label)
	var spin := _make_spin(0, 10000, int(saved_rewards.get(action, 0)))
	spin.custom_minimum_size = Vector2(76, 32)
	row.add_child(spin)
	reward_spins[action] = spin

func _make_spin(minimum: float, maximum: float, value: int) -> SpinBox:
	var spin := SpinBox.new()
	spin.min_value = minimum
	spin.max_value = maximum
	spin.step = 1
	spin.value = value
	spin.custom_minimum_size.x = 120
	return spin

func _save() -> void:
	Global.game_balance["starting_gold"] = int(starting_gold_spin.value)
	Global.game_balance["xp_to_level_2"] = int(xp_level_2_spin.value)
	Global.game_balance["xp_to_level_3"] = maxi(int(xp_level_2_spin.value) + 1, int(xp_level_3_spin.value))
	var rewards: Dictionary = Global.game_balance.get("xp_rewards", {}).duplicate(true)
	for action in reward_spins:
		var spin: SpinBox = reward_spins[action] as SpinBox
		rewards[action] = int(spin.value)
	Global.game_balance["xp_rewards"] = rewards
	var combat: Dictionary = Global.game_balance.get("combat", {}).duplicate(true)
	for key in combat_spins:
		var spin: SpinBox = combat_spins[key] as SpinBox
		combat[str(key)] = spin.value
	Global.game_balance["combat"] = combat
	if Global.save_game_balance() == OK:
		_show_message("Боевые параметры, экономика и опыт сохранены.")
	else:
		_show_message("Не удалось сохранить настройки. Проверь папку GameData рядом с игрой.")

func _show_message(value: String) -> void:
	var popup := AcceptDialog.new()
	popup.dialog_text = value
	popup.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(popup)
	popup.confirmed.connect(popup.queue_free)
	popup.popup_centered()

func _close() -> void:
	closed.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		_close()
