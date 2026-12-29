# v151: РЕДАКТОР ФОНОВ УЧИТЫВАЕТ НОВЫЕ РЕЖИМЫ: в списке экранов есть «Забег» (run) и «Казино» (casino) — каждому можно назначить свой фоновый рисунок (экран один, режимы разные; Casino.gd регистрирует фон с нужным именем после выбора режима).
extends Control
## ФОНОВЫЕ РИСУНКИ ЭКРАНОВ — единственная оставшаяся настройка интерфейса.
## Для каждого экрана можно выбрать своё фоновое изображение (или убрать его —
## тогда показывается стандартный красивый фон). Для боевой арены дополнительно
## работают прежние настройки фонов битвы (случайный/фиксированный фон и
## затемнение) — они не тронуты.
## Все прочие настройки интерфейса (шрифты, цвета текста, цвет фона,
## перемещение элементов) удалены: раскладка и оформление задаются только кодом.

signal closed

const SCREEN_IDS: Array[String] = [
	"main_menu",
	"battle",
	"pause_menu",
	"settings_menu",
	"deck_builder",
	"card_library",
	"card_editor",
	"shop",
	"player_room",
	"shredder_room",
	"energy_editor",
	"game_balance_editor",
	"team_editor",
	"graveyard",
	"battle_result",
	# v151: РЕЖИМЫ ЗАБЕГ И КАЗИНО — фоны каждого режима настраиваются отдельно.
	"run",
	"casino"
]
const SCREEN_TITLES: Dictionary = {
	"main_menu": "Главное меню",
	"battle": "Боевая арена",
	"pause_menu": "Меню паузы",
	"settings_menu": "Настройки",
	"deck_builder": "Сборка колоды",
	"card_library": "Коллекция карт",
	"card_editor": "Редактор карт",
	"shop": "Магазин",
	"player_room": "Комната игрока",
	"shredder_room": "Измельчитель карт",
	"energy_editor": "Редактор шкалы энергии",
	"game_balance_editor": "Редактор баланса",
	"team_editor": "Редактор команд",
	"graveyard": "Кладбище",
	"battle_result": "Результат боя",
	# v151: подписи новых экранов редактора фонов.
	"run": "Забег",
	"casino": "Казино"
}

var screen_picker: OptionButton
var background_path_input: LineEdit
var background_dialog: FileDialog
var status_label: Label
var background_section: VBoxContainer
var battle_background_section: VBoxContainer
var battle_background_mode_picker: OptionButton
var battle_shading_picker: OptionButton
var battle_shading_slider: HSlider
var battle_shading_value_label: Label
var _battle_background_paths: Array[String] = []
var _battle_shading_current_path := ""
var _selected_screen_id: String = "main_menu"
var _loading_controls := false
var _background_control: ColorRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_interface()
	_load_screen_values(_selected_screen_id)
	Global.register_ui_screen(self, "menu_appearance_editor", _background_control)

func _build_interface() -> void:
	_background_control = ColorRect.new()
	_background_control.name = "BackgroundsEditorBackground"
	_background_control.color = Color(0.025, 0.025, 0.03, 0.97)
	_background_control.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_background_control.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(_background_control)

	var panel := Panel.new()
	panel.name = "BackgroundsEditorPanel"
	panel.anchor_left = 0.035
	panel.anchor_top = 0.035
	panel.anchor_right = 0.965
	panel.anchor_bottom = 0.965
	add_child(panel)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.035, 0.035, 0.04, 0.99)
	style.border_color = Color(0.78, 0.78, 0.80)
	style.set_border_width_all(2)
	style.set_corner_radius_all(8)
	panel.add_theme_stylebox_override("panel", style)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 14)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 14)
	panel.add_child(margin)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 12)
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(layout)

	var header := HBoxContainer.new()
	layout.add_child(header)
	var title := Label.new()
	title.text = "ФОНЫ ЭКРАНОВ"
	title.add_theme_font_size_override("font_size", 26)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_button := Button.new()
	close_button.text = "Закрыть (Esc)"
	close_button.custom_minimum_size = Vector2(150.0, 42.0)
	close_button.pressed.connect(_close)
	header.add_child(close_button)

	var note := Label.new()
	note.text = "Выбери экран и укажи для него фоновый рисунок. Если рисунок не задан — показывается стандартный красивый фон. Фоны боевой арены настраиваются отдельно."
	note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	note.add_theme_font_size_override("font_size", 13)
	layout.add_child(note)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	scroll.add_child(content)

	_add_heading(content, "ЭКРАН")
	screen_picker = OptionButton.new()
	screen_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	for screen_id in SCREEN_IDS:
		screen_picker.add_item(str(SCREEN_TITLES.get(screen_id, screen_id)))
	screen_picker.item_selected.connect(_on_screen_selected)
	content.add_child(screen_picker)

	background_section = VBoxContainer.new()
	background_section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	background_section.add_theme_constant_override("separation", 12)
	content.add_child(background_section)
	background_section.add_child(HSeparator.new())
	_add_heading(background_section, "ФОНОВЫЙ РИСУНОК")
	var image_row := HBoxContainer.new()
	image_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var image_browse := Button.new()
	image_browse.text = "Выбрать фон"
	image_browse.custom_minimum_size.x = 138.0
	image_browse.pressed.connect(_open_background_dialog)
	image_row.add_child(image_browse)
	background_path_input = LineEdit.new()
	background_path_input.placeholder_text = "Изображение фона (пусто — стандартный красивый фон)"
	background_path_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	background_path_input.text_submitted.connect(_on_background_path_submitted)
	image_row.add_child(background_path_input)
	var clear_background := Button.new()
	clear_background.text = "Убрать"
	clear_background.pressed.connect(func():
		background_path_input.text = ""
		_save_screen_property("background_image", "")
	)
	image_row.add_child(clear_background)
	background_section.add_child(image_row)
	var background_note := Label.new()
	background_note.text = "Выбранная картинка копируется в GameData/MenuAssets и сохраняется между запусками."
	background_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	background_note.add_theme_font_size_override("font_size", 12)
	background_section.add_child(background_note)

	battle_background_section = VBoxContainer.new()
	battle_background_section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battle_background_section.add_theme_constant_override("separation", 12)
	battle_background_section.visible = false
	content.add_child(battle_background_section)
	battle_background_section.add_child(HSeparator.new())
	_add_heading(battle_background_section, "ФОН БОЕВОЙ АРЕНЫ")
	var battle_background_note := Label.new()
	battle_background_note.text = "Изображения берутся из assets/Pics/background/battle. Режим случайного выбора меняет фон при каждом новом бою."
	battle_background_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	battle_background_note.add_theme_font_size_override("font_size", 13)
	battle_background_section.add_child(battle_background_note)

	var battle_mode_row := HBoxContainer.new()
	battle_mode_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battle_mode_row.add_child(_make_label("Фон для боёв:"))
	battle_background_mode_picker = OptionButton.new()
	battle_background_mode_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battle_background_mode_picker.item_selected.connect(_on_battle_background_mode_selected)
	battle_mode_row.add_child(battle_background_mode_picker)
	battle_background_section.add_child(battle_mode_row)

	var battle_shading_row := HBoxContainer.new()
	battle_shading_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battle_shading_row.add_child(_make_label("Настроить затемнение:"))
	battle_shading_picker = OptionButton.new()
	battle_shading_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battle_shading_picker.item_selected.connect(_on_battle_shading_background_selected)
	battle_shading_row.add_child(battle_shading_picker)
	battle_background_section.add_child(battle_shading_row)

	battle_shading_value_label = _make_label("Затемнение: 35%")
	battle_background_section.add_child(battle_shading_value_label)
	battle_shading_slider = HSlider.new()
	battle_shading_slider.min_value = 0.0
	battle_shading_slider.max_value = 1.0
	battle_shading_slider.step = 0.01
	battle_shading_slider.value = 0.35
	battle_shading_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	battle_shading_slider.value_changed.connect(_on_battle_shading_value_changed)
	battle_background_section.add_child(battle_shading_slider)

	var footer := HBoxContainer.new()
	layout.add_child(footer)
	var reset_button := Button.new()
	reset_button.text = "Сбросить фон этого экрана"
	reset_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	reset_button.custom_minimum_size.y = 42.0
	reset_button.pressed.connect(_reset_selected_screen)
	footer.add_child(reset_button)
	status_label = Label.new()
	status_label.text = "Изменения сохраняются автоматически"
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	footer.add_child(status_label)

	background_dialog = FileDialog.new()
	background_dialog.title = "Выберите изображение фона"
	background_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	background_dialog.access = FileDialog.ACCESS_FILESYSTEM
	background_dialog.add_filter("*.png, *.jpg, *.jpeg, *.webp ; Изображения")
	background_dialog.file_selected.connect(_on_background_file_selected)
	add_child(background_dialog)

func _add_heading(parent: Control, value: String) -> void:
	var heading := Label.new()
	heading.text = value
	heading.add_theme_font_size_override("font_size", 17)
	heading.add_theme_color_override("font_color", Color(0.86, 0.86, 0.88))
	parent.add_child(heading)

func _make_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label

func _refresh_battle_background_controls(settings: Dictionary) -> void:
	_battle_background_paths = Global.get_battle_background_paths()
	if is_instance_valid(battle_background_mode_picker):
		battle_background_mode_picker.clear()
		battle_background_mode_picker.add_item("Случайный фон каждый бой")
		var selected_index := 0
		var selected_path := str(settings.get("battle_background_image", ""))
		var use_random := bool(settings.get("battle_background_random", true))
		for path in _battle_background_paths:
			battle_background_mode_picker.add_item(path.get_file())
			var item_index := battle_background_mode_picker.item_count - 1
			battle_background_mode_picker.set_item_metadata(item_index, path)
			if not use_random and path == selected_path:
				selected_index = item_index
		battle_background_mode_picker.select(selected_index)
	if is_instance_valid(battle_shading_picker):
		battle_shading_picker.clear()
		for path in _battle_background_paths:
			battle_shading_picker.add_item(path.get_file())
			battle_shading_picker.set_item_metadata(battle_shading_picker.item_count - 1, path)
		var preferred_path := str(settings.get("battle_background_image", ""))
		var shading_index := 0
		if not preferred_path.is_empty() and _battle_background_paths.has(preferred_path):
			shading_index = _battle_background_paths.find(preferred_path)
		if battle_shading_picker.item_count == 0:
			battle_shading_picker.add_item("Нет изображений в папке battle")
			battle_shading_picker.select(0)
			battle_shading_picker.disabled = true
			_battle_shading_current_path = ""
		else:
			battle_shading_picker.select(shading_index)
			battle_shading_picker.disabled = false
			_battle_shading_current_path = str(battle_shading_picker.get_item_metadata(shading_index))
	_refresh_selected_battle_shading(settings)

func _refresh_selected_battle_shading(settings: Dictionary) -> void:
	var has_image := not _battle_shading_current_path.is_empty()
	if is_instance_valid(battle_shading_slider):
		battle_shading_slider.editable = has_image
	var shading := 0.35
	var saved_shading: Variant = settings.get("battle_background_shading", {})
	if has_image and saved_shading is Dictionary:
		shading = clampf(float(saved_shading.get(_battle_shading_current_path, 0.35)), 0.0, 1.0)
	if is_instance_valid(battle_shading_slider):
		battle_shading_slider.value = shading
	if is_instance_valid(battle_shading_value_label):
		battle_shading_value_label.text = "Затемнение выбранного изображения: %d%%" % roundi(shading * 100.0)

func _on_battle_background_mode_selected(index: int) -> void:
	if _loading_controls or not is_instance_valid(battle_background_mode_picker):
		return
	var settings := Global.get_interface_screen("battle")
	if index <= 0:
		settings["battle_background_random"] = true
		settings["battle_background_image"] = ""
	else:
		var path := str(battle_background_mode_picker.get_item_metadata(index))
		if path.is_empty():
			return
		settings["battle_background_random"] = false
		settings["battle_background_image"] = path
	Global.set_interface_screen("battle", settings)
	_loading_controls = true
	_refresh_battle_background_controls(settings)
	_loading_controls = false
	var save_error := Global.save_interface_config()
	if is_instance_valid(status_label):
		status_label.text = "Сохранено" if save_error == OK else "Ошибка сохранения: %s" % error_string(save_error)

func _on_battle_shading_background_selected(index: int) -> void:
	if _loading_controls or not is_instance_valid(battle_shading_picker) or index < 0 or index >= battle_shading_picker.item_count:
		return
	_battle_shading_current_path = str(battle_shading_picker.get_item_metadata(index))
	_refresh_selected_battle_shading(Global.get_interface_screen("battle"))

func _on_battle_shading_value_changed(value: float) -> void:
	if _loading_controls or _battle_shading_current_path.is_empty():
		return
	var settings := Global.get_interface_screen("battle")
	var saved_shading: Variant = settings.get("battle_background_shading", {})
	var shading: Dictionary = saved_shading.duplicate(true) if saved_shading is Dictionary else {}
	shading[_battle_shading_current_path] = clampf(value, 0.0, 1.0)
	settings["battle_background_shading"] = shading
	Global.set_interface_screen("battle", settings)
	var save_error := Global.save_interface_config()
	if is_instance_valid(battle_shading_value_label):
		battle_shading_value_label.text = "Затемнение выбранного изображения: %d%%" % roundi(value * 100.0)
	if is_instance_valid(status_label):
		status_label.text = "Сохранено" if save_error == OK else "Ошибка сохранения: %s" % error_string(save_error)

func _on_screen_selected(index: int) -> void:
	if index < 0 or index >= SCREEN_IDS.size():
		return
	_selected_screen_id = SCREEN_IDS[index]
	_load_screen_values(_selected_screen_id)

func _load_screen_values(screen_id: String) -> void:
	_loading_controls = true
	var style: Dictionary = Global.get_interface_screen(screen_id)
	var is_battle_screen := screen_id == "battle"
	if is_instance_valid(battle_background_section):
		battle_background_section.visible = is_battle_screen
	if is_instance_valid(background_path_input):
		background_path_input.text = str(style.get("background_image", ""))
	if is_battle_screen:
		_refresh_battle_background_controls(style)
	_loading_controls = false
	if is_instance_valid(status_label):
		status_label.text = "Экран: %s" % str(SCREEN_TITLES.get(screen_id, screen_id))

func _save_screen_property(property: String, value: Variant) -> void:
	Global.set_interface_screen_property(_selected_screen_id, property, value)
	var save_error := Global.save_interface_config()
	if is_instance_valid(status_label):
		status_label.text = "Сохранено" if save_error == OK else "Ошибка сохранения: %s" % error_string(save_error)

func _on_background_path_submitted(path: String) -> void:
	_save_screen_property("background_image", path.strip_edges())

func _open_background_dialog() -> void:
	if is_instance_valid(background_dialog):
		background_dialog.popup_centered_ratio(0.78)

func _on_background_file_selected(path: String) -> void:
	var stored_path := _copy_asset_to_game_data(path)
	if stored_path.is_empty():
		_show_asset_error("Не удалось скопировать изображение фона в GameData.")
		return
	background_path_input.text = stored_path
	_save_screen_property("background_image", stored_path)

func _copy_asset_to_game_data(source_path: String) -> String:
	return Global.copy_file_to_game_data(source_path, "MenuAssets")

func _reset_selected_screen() -> void:
	# Сброс фона выбранного экрана: возвращаются пустые значения, экран
	# снова показывает стандартный красивый фон.
	var defaults: Dictionary = Global.DEFAULT_SCREEN_STYLES.get(_selected_screen_id, {}).duplicate(true)
	defaults["background_image"] = ""
	Global.set_interface_screen(_selected_screen_id, defaults)
	var save_error := Global.save_interface_config()
	_load_screen_values(_selected_screen_id)
	if is_instance_valid(status_label):
		status_label.text = "Фон сброшен" if save_error == OK else "Ошибка сохранения: %s" % error_string(save_error)

func _show_asset_error(message: String) -> void:
	var dialog := AcceptDialog.new()
	dialog.dialog_text = message
	dialog.confirmed.connect(dialog.queue_free)
	add_child(dialog)
	dialog.popup_centered()

func _close() -> void:
	closed.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_close()
		get_viewport().set_input_as_handled()
