# v73: аудит — удалены мёртвые _on_text_style_changed/_on_screen_style_changed.
extends Control

signal closed

const PREVIEW_SIZE := Vector2(1280, 720)
const SCREEN_TITLES := {
	"battle": "Боевая сцена",
	"main_menu": "Главное меню",
	"pause_menu": "Меню паузы",
	"settings_menu": "Настройки",
	"energy_editor": "Редактор шкалы энергии",
	"deck_builder": "Сборка колоды",
	"card_library": "Коллекция карт",
	"card_editor": "Редактор карт",
	"graveyard": "Кладбище",
	"battle_result": "Окно победы / поражения",
	"game_balance_editor": "Баланс игры"
}

const ELEMENTS := {
	"battle": [
		{"id": "battle.background", "title": "Фон боя", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "battle.board_area", "title": "Стол: общая область", "position": Vector2(0, 20), "size": Vector2(1280, 380)},
		{"id": "battle.enemy_board", "title": "Стол: ряд противника", "position": Vector2.ZERO, "size": Vector2(1280, 280)},
		{"id": "battle.player_board", "title": "Стол: ряд игрока", "position": Vector2.ZERO, "size": Vector2(1280, 280)},
		{"id": "battle.enemy_hand", "title": "Колода / рука противника", "position": Vector2(0, 10), "size": Vector2(1280, 280)},
		{"id": "battle.player_hand", "title": "Рука игрока", "position": Vector2(0, 430), "size": Vector2(1280, 290)},
		{"id": "battle.turn_counter", "title": "Счётчик хода", "position": Vector2(0, 80), "size": Vector2(1280, 40)},
		{"id": "battle.energy_bar", "title": "Шкала энергии / нажатие завершает ход", "position": Vector2(500, 650), "size": Vector2(300, 50)},
		{"id": "battle.log", "title": "Журнал боя", "position": Vector2(250, 520), "size": Vector2(550, 120)},
		{"id": "battle.menu_button", "title": "Кнопка меню", "position": Vector2(1160, 20), "size": Vector2(100, 40)},
		{"id": "battle.graveyard_button", "title": "Кнопка кладбища", "position": Vector2(10, 10), "size": Vector2(170, 40)},
		{"id": "battle.enemy_discard", "title": "Сброс противника", "position": Vector2(10, 50), "size": Vector2(220, 250)},
		{"id": "battle.player_discard", "title": "Сброс игрока", "position": Vector2(10, 420), "size": Vector2(220, 250)},
		{"id": "battle.card_preview", "title": "Всплывающее окно карты", "position": Vector2(440, 250), "size": Vector2(400, 220)}
	],
	"main_menu": [
		{"id": "main_menu.background", "title": "Фон главного меню", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "main_menu.title", "title": "Заголовок игры", "position": Vector2(0, 50), "size": Vector2(1280, 80), "has_text": true, "original_text": "КАРТОЧНЫЙ БАТТЛЕР"},
		{"id": "main_menu.buttons", "title": "Группа кнопок меню", "position": Vector2(490, 180), "size": Vector2(300, 360)},
		{"id": "main_menu.button.start", "title": "Главное меню: Начать игру", "position": Vector2(490, 180), "size": Vector2(300, 60), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Начать игру"},
		{"id": "main_menu.button.collection", "title": "Главное меню: Коллекция карт", "position": Vector2(490, 255), "size": Vector2(300, 60), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Коллекция карт"},
		{"id": "main_menu.button.editor", "title": "Главное меню: Редактор карт", "position": Vector2(490, 330), "size": Vector2(300, 60), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Редактор карт"},
		{"id": "main_menu.button.settings", "title": "Главное меню: Настройки", "position": Vector2(490, 405), "size": Vector2(300, 60), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Настройки"},
		{"id": "main_menu.button.exit", "title": "Главное меню: Выход", "position": Vector2(490, 480), "size": Vector2(300, 60), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Выход"}
	],
	"pause_menu": [
		{"id": "pause_menu.background", "title": "Затемнение / фон", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "pause_menu.group", "title": "Группа окна паузы", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "pause_menu.panel", "title": "Окно паузы", "position": Vector2(465, 135), "size": Vector2(350, 450)},
		{"id": "pause_menu.buttons", "title": "Содержимое окна паузы", "position": Vector2(30, 30), "size": Vector2(290, 390)},
		{"id": "pause_menu.title", "title": "Заголовок паузы", "position": Vector2(30, 30), "size": Vector2(290, 45), "has_text": true, "original_text": "ПАУЗА", "layout_managed": true},
		{"id": "pause_menu.button.continue", "title": "Пауза: Продолжить", "position": Vector2(465, 220), "size": Vector2(250, 60), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Продолжить"},
		{"id": "pause_menu.button.restart", "title": "Пауза: Рестарт", "position": Vector2(465, 300), "size": Vector2(250, 60), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Рестарт"},
		{"id": "pause_menu.button.collection", "title": "Пауза: Коллекция", "position": Vector2(465, 380), "size": Vector2(250, 60), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Коллекция карт"},
		{"id": "pause_menu.button.settings", "title": "Пауза: Настройки", "position": Vector2(465, 460), "size": Vector2(250, 60), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Настройки"},
		{"id": "pause_menu.button.menu", "title": "Пауза: В главное меню", "position": Vector2(465, 540), "size": Vector2(250, 60), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "В главное меню"}
	],
	"settings_menu": [
		{"id": "settings_menu.background", "title": "Фон настроек", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "settings_menu.group", "title": "Группа окна настроек", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "settings_menu.panel", "title": "Окно настроек", "position": Vector2(390, 10), "size": Vector2(500, 700)},
		{"id": "settings_menu.content", "title": "Область содержимого настроек", "position": Vector2.ZERO, "size": Vector2(500, 700)},
		{"id": "settings_menu.title", "title": "Заголовок настроек", "position": Vector2(0, 0), "size": Vector2(440, 40), "has_text": true, "original_text": "НАСТРОЙКИ", "layout_managed": true},
		{"id": "settings_menu.button.hd", "title": "Настройки: HD", "position": Vector2(390, 180), "size": Vector2(200, 50), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "HD (1280x720)"},
		{"id": "settings_menu.button.fhd", "title": "Настройки: FHD", "position": Vector2(600, 180), "size": Vector2(200, 50), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "FHD (1920x1080)"},
		{"id": "settings_menu.button.display_mode", "title": "Настройки: Режим экрана", "position": Vector2(430, 250), "size": Vector2(420, 50), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true},
		{"id": "settings_menu.button.energy_editor", "title": "Настройки: Редактор энергии", "position": Vector2(430, 320), "size": Vector2(420, 50), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Настроить шкалу энергии"},
		{"id": "settings_menu.button.interface_editor", "title": "Настройки: Редактор интерфейса", "position": Vector2(430, 390), "size": Vector2(420, 54), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Редактор всего интерфейса"},
		{"id": "settings_menu.button.back", "title": "Настройки: Назад", "position": Vector2(540, 620), "size": Vector2(200, 60), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Назад"}
	],
	"energy_editor": [
		{"id": "energy_editor.background", "title": "Фон редактора энергии", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "energy_editor.preview", "title": "Предпросмотр шкалы", "position": Vector2(440, 120), "size": Vector2(400, 340)},
		{"id": "energy_editor.content", "title": "Область редактора энергии", "position": Vector2(20, 20), "size": Vector2(1240, 680)}
	],
	"deck_builder": [
		{"id": "deck_builder.background", "title": "Фон сборки колоды", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "deck_builder.title", "title": "Заголовок", "position": Vector2(0, 30), "size": Vector2(1280, 40)},
		{"id": "deck_builder.shop", "title": "Магазин карт", "position": Vector2(50, 100), "size": Vector2(1180, 320)},
		{"id": "deck_builder.selected", "title": "Выбранная колода", "position": Vector2(0, 440), "size": Vector2(1280, 260)},
		{"id": "deck_builder.budget", "title": "Бюджет и количество", "position": Vector2(20, 80), "size": Vector2(400, 30)},
		{"id": "deck_builder.start", "title": "Кнопка начала боя", "position": Vector2(1080, 650), "size": Vector2(180, 50)},
		{"id": "deck_builder.clear", "title": "Кнопка очистки", "position": Vector2(20, 650), "size": Vector2(130, 50)},
		{"id": "deck_builder.back", "title": "Кнопка возврата", "position": Vector2(20, 20), "size": Vector2(130, 40)}
	],
	"card_library": [
		{"id": "card_library.background", "title": "Фон коллекции", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "card_library.content", "title": "Область коллекции", "position": Vector2(40, 70), "size": Vector2(1200, 610)},
		{"id": "card_library.cards", "title": "Список карточек", "position": Vector2(0, 0), "size": Vector2(740, 610)},
		{"id": "card_library.info", "title": "Панель информации о карте", "position": Vector2(760, 0), "size": Vector2(440, 610)},
		{"id": "card_library.close", "title": "Кнопка закрытия коллекции", "position": Vector2(1110, 20), "size": Vector2(130, 40)}
	],
	"card_editor": [
		{"id": "card_editor.background", "title": "Фон редактора карт", "position": Vector2.ZERO, "size": Vector2(1280, 720)}
	],
	"graveyard": [
		{"id": "graveyard.background", "title": "Фон кладбища", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "graveyard.panel", "title": "Окно кладбища", "position": Vector2(140, 60), "size": Vector2(1000, 600)},
		{"id": "graveyard.content", "title": "Колонки карт кладбища", "position": Vector2(20, 20), "size": Vector2(960, 560)},
		{"id": "graveyard.close", "title": "Кнопка закрытия кладбища", "position": Vector2(1130, 10), "size": Vector2(140, 40)}
	],
	"battle_result": [
		{"id": "battle_result.background", "title": "Затемнение окна результата", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "battle_result.group", "title": "Область окна результата", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "battle_result.panel", "title": "Окно победы / поражения", "position": Vector2(440, 210), "size": Vector2(400, 300), "is_panel": true, "can_element_style": true},
		{"id": "battle_result.content", "title": "Содержимое окна результата", "position": Vector2(440, 210), "size": Vector2(400, 300), "layout_managed": true},
		{"id": "battle_result.win_title", "title": "Текст победы", "position": Vector2(470, 250), "size": Vector2(340, 60), "has_text": true, "original_text": "ПОБЕДА!"},
		{"id": "battle_result.lose_title", "title": "Текст поражения", "position": Vector2(470, 250), "size": Vector2(340, 60), "has_text": true, "original_text": "ПОРАЖЕНИЕ"},
		{"id": "battle_result.play_again", "title": "Кнопка Играть снова", "position": Vector2(530, 350), "size": Vector2(220, 50), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "Играть ещё раз"},
		{"id": "battle_result.menu", "title": "Кнопка Главное меню", "position": Vector2(530, 420), "size": Vector2(220, 50), "has_text": true, "is_button": true, "can_background_image": true, "can_element_style": true, "layout_managed": true, "original_text": "В главное меню"}
	],

	"game_balance_editor": [
		{"id": "game_balance_editor.background", "title": "Фон редактора баланса", "position": Vector2.ZERO, "size": Vector2(1280, 720)},
		{"id": "game_balance_editor.title", "title": "Заголовок редактора баланса", "position": Vector2(30, 20), "size": Vector2(700, 45)},
		{"id": "game_balance_editor.gold_panel", "title": "Панель стартового золота", "position": Vector2(30, 100), "size": Vector2(500, 100)},
		{"id": "game_balance_editor.save", "title": "Сохранение баланса", "position": Vector2(950, 650), "size": Vector2(220, 46), "has_text": true, "is_button": true, "can_element_style": true}
	]
}

var screen_select: OptionButton
var element_select: OptionButton
var pos_x: SpinBox
var pos_y: SpinBox
var width_spin: SpinBox
var height_spin: SpinBox
var scale_x: SpinBox
var scale_y: SpinBox
var layer_spin: SpinBox
var font_path_edit: LineEdit
var font_size_spin: SpinBox
var text_color: ColorPickerButton
var outline_color: ColorPickerButton
var outline_size_spin: SpinBox
var background_color: ColorPickerButton
var background_path_edit: LineEdit
# Per-element content and appearance controls.
var text_override_enabled: CheckBox
var text_override_edit: LineEdit
var element_visible_check: CheckBox
var element_font_enabled: CheckBox
var element_font_path_edit: LineEdit
var element_font_size_spin: SpinBox
var element_text_color: ColorPickerButton
var element_outline_color: ColorPickerButton
var element_outline_size_spin: SpinBox
var element_image_path_edit: LineEdit
var element_image_mode: OptionButton
var hide_text_for_image: CheckBox
var element_style_enabled: CheckBox
var element_bg_color: ColorPickerButton
var border_enabled: CheckBox
var border_width_spin: SpinBox
var border_color_picker: ColorPickerButton
var corner_radius_spin: SpinBox
var button_flat_check: CheckBox
var element_layout_note: Label
var _loading_element_controls := false
var _pending_screen_text_properties: Dictionary = {}
var _pending_screen_background_properties: Dictionary = {}
var _visual_debounce: Timer
var _screen_style_debounce: Timer
var preview_canvas: Control
var preview_host: Control
var preview_texture: TextureRect
var preview_screen_color: ColorRect
var _original_elements: Dictionary
var _original_screens: Dictionary
var _original_energy: Dictionary
var _screen_id := "battle"
var _element_id := "battle.board_area"
var _is_closing := false
var _preview_drag_active := false
var _preview_resize_active := false
var _preview_drag_element_id := ""
var _preview_drag_start_mouse := Vector2.ZERO
var _preview_drag_start_position := Vector2.ZERO
var _preview_drag_start_size := Vector2.ZERO
var _preview_drag_start_marker_position := Vector2.ZERO
var _preview_drag_start_marker_size := Vector2.ZERO
var _preview_scale := Vector2.ONE
var _preview_drag_marker: Control
var _preview_update_queued := false
var _preview_resource_cache: Dictionary = {}

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	name = "InterfaceEditor"
	set_meta("ui_screen_id", "interface_editor")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_original_elements = Global.interface_elements.duplicate(true)
	_original_screens = Global.interface_screens.duplicate(true)
	_original_energy = Global.energy_bar_config.duplicate(true)
	# Scan the live scene once on editor open. Re-scanning and re-applying every
	# screen on each selector change caused visible pauses and repeated layout work.
	Global._refresh_live_ui_registries()
	_visual_debounce = Timer.new()
	_visual_debounce.one_shot = true
	_visual_debounce.wait_time = 0.12
	_visual_debounce.timeout.connect(_on_element_visual_changed)
	add_child(_visual_debounce)
	_screen_style_debounce = Timer.new()
	_screen_style_debounce.one_shot = true
	_screen_style_debounce.wait_time = 0.12
	_screen_style_debounce.timeout.connect(_commit_screen_style_controls)
	add_child(_screen_style_debounce)
	_build_ui()
	_populate_screens()
	var active_screen := _find_active_screen_id(get_tree().current_scene)
	var initial_index := _find_screen_index(active_screen)
	screen_select.select(initial_index)
	_on_screen_changed(initial_index)

func _build_ui() -> void:
	var shade := ColorRect.new()
	shade.color = Color(0.025, 0.03, 0.05, 0.98)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(shade)

	var main := VBoxContainer.new()
	main.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main.offset_left = 16
	main.offset_top = 12
	main.offset_right = -16
	main.offset_bottom = -12
	main.add_theme_constant_override("separation", 10)
	add_child(main)

	var header := HBoxContainer.new()
	main.add_child(header)
	var title := Label.new()
	title.text = "РЕДАКТОР ИНТЕРФЕЙСА ИГРЫ"
	title.add_theme_font_size_override("font_size", 27)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close_button := Button.new()
	close_button.text = "Отмена / Esc"
	close_button.custom_minimum_size = Vector2(150, 42)
	close_button.pressed.connect(_cancel_and_close)
	header.add_child(close_button)

	var split := HSplitContainer.new()
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.split_offset = 410
	main.add_child(split)

	var settings_panel := _make_panel()
	settings_panel.custom_minimum_size.x = 390
	split.add_child(settings_panel)
	var settings_scroll := ScrollContainer.new()
	settings_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_scroll.offset_left = 12
	settings_scroll.offset_top = 12
	settings_scroll.offset_right = -12
	settings_scroll.offset_bottom = -12
	settings_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	settings_panel.add_child(settings_scroll)
	var settings := VBoxContainer.new()
	settings.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	settings.add_theme_constant_override("separation", 8)
	settings_scroll.add_child(settings)

	_add_section_title(settings, "РАЗДЕЛ И ЭЛЕМЕНТ")
	screen_select = OptionButton.new()
	settings.add_child(_row("Экран", screen_select))
	element_select = OptionButton.new()
	settings.add_child(_row("Элемент", element_select))
	screen_select.item_selected.connect(_on_screen_changed)
	element_select.item_selected.connect(_on_element_changed)

	_add_section_title(settings, "ПОЛОЖЕНИЕ, РАЗМЕР И СЛОЙ")
	pos_x = _make_spin(-5000, 5000, 0, 1)
	pos_y = _make_spin(-5000, 5000, 0, 1)
	width_spin = _make_spin(0, 5000, 0, 1)
	height_spin = _make_spin(0, 5000, 0, 1)
	scale_x = _make_spin(0.1, 5.0, 1.0, 0.05)
	scale_y = _make_spin(0.1, 5.0, 1.0, 0.05)
	layer_spin = _make_spin(-1000, 1000, 0, 1)
	settings.add_child(_row("X", pos_x))
	settings.add_child(_row("Y", pos_y))
	settings.add_child(_row("Ширина", width_spin))
	settings.add_child(_row("Высота", height_spin))
	settings.add_child(_row("Масштаб X", scale_x))
	settings.add_child(_row("Масштаб Y", scale_y))
	settings.add_child(_row("Высота слоя / Z", layer_spin))
	element_layout_note = Label.new()
	element_layout_note.text = "Перетаскивай элемент прямо в предпросмотре. Потяни за нижний правый угол, чтобы изменить размер. Изменения сразу применяются в игре."
	element_layout_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	element_layout_note.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
	settings.add_child(element_layout_note)
	for spin in [pos_x, pos_y, width_spin, height_spin, scale_x, scale_y, layer_spin]:
		spin.value_changed.connect(_on_geometry_changed)

	var reset_element := Button.new()
	reset_element.text = "Сбросить этот элемент"
	reset_element.pressed.connect(_reset_element)
	settings.add_child(reset_element)

	_add_section_title(settings, "СТИЛЬ ТЕКСТА ЭТОГО ЭКРАНА")
	font_path_edit = LineEdit.new()
	font_path_edit.placeholder_text = "res://путь/к/шрифту.ttf"
	font_path_edit.text_changed.connect(func(value: String): _queue_screen_text_property("font_path", value.strip_edges()))
	var font_row := HBoxContainer.new()
	font_row.add_child(font_path_edit)
	font_path_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var font_pick := Button.new()
	font_pick.text = "..."
	font_pick.pressed.connect(_pick_font)
	font_row.add_child(font_pick)
	settings.add_child(_row("Шрифт", font_row))
	font_size_spin = _make_spin(6, 100, 18, 1)
	font_size_spin.value_changed.connect(func(value: float): _apply_screen_style_property("font_size", int(value)))
	settings.add_child(_row("Размер текста", font_size_spin))
	text_color = ColorPickerButton.new()
	text_color.color = Color.WHITE
	text_color.color_changed.connect(func(value: Color): _queue_screen_text_property("text_color", value))
	settings.add_child(_row("Цвет текста", text_color))
	outline_color = ColorPickerButton.new()
	outline_color.color = Color.BLACK
	outline_color.color_changed.connect(func(value: Color): _queue_screen_text_property("outline_color", value))
	settings.add_child(_row("Цвет обводки", outline_color))
	outline_size_spin = _make_spin(0, 16, 0, 1)
	outline_size_spin.value_changed.connect(func(value: float): _apply_screen_style_property("outline_size", int(value)))
	settings.add_child(_row("Толщина обводки", outline_size_spin))

	_add_section_title(settings, "ФОН ЭТОГО ЭКРАНА")
	background_color = ColorPickerButton.new()
	background_color.color = Color(0.08, 0.09, 0.12)
	background_color.color_changed.connect(func(value: Color): _queue_screen_background_property("background_color", value))
	settings.add_child(_row("Цвет фона", background_color))
	background_path_edit = LineEdit.new()
	background_path_edit.placeholder_text = "res://assets/background.png"
	background_path_edit.text_changed.connect(func(value: String): _queue_screen_background_property("background_image", value.strip_edges()))
	var image_row := HBoxContainer.new()
	image_row.add_child(background_path_edit)
	background_path_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var image_pick := Button.new()
	image_pick.text = "..."
	image_pick.pressed.connect(_pick_background)
	image_row.add_child(image_pick)
	settings.add_child(_row("Картинка фона", image_row))

	_add_section_title(settings, "ТЕКСТ И ВИД ОТДЕЛЬНОГО ЭЛЕМЕНТА")
	text_override_enabled = CheckBox.new()
	text_override_enabled.text = "Заменить исходный текст"
	text_override_enabled.toggled.connect(_on_element_visual_changed)
	settings.add_child(text_override_enabled)
	text_override_edit = LineEdit.new()
	text_override_edit.placeholder_text = "Новый текст кнопки / надписи"
	text_override_edit.text_changed.connect(_queue_element_visual_update)
	settings.add_child(_row("Текст", text_override_edit))
	element_visible_check = CheckBox.new()
	element_visible_check.text = "Элемент видим"
	element_visible_check.button_pressed = true
	element_visible_check.toggled.connect(_on_element_visual_changed)
	settings.add_child(element_visible_check)

	element_font_enabled = CheckBox.new()
	element_font_enabled.text = "Свои настройки текста элемента"
	element_font_enabled.toggled.connect(_on_element_visual_changed)
	settings.add_child(element_font_enabled)
	element_font_path_edit = LineEdit.new()
	element_font_path_edit.placeholder_text = "res://Fonts/font.ttf"
	element_font_path_edit.text_changed.connect(_queue_element_visual_update)
	var element_font_row := HBoxContainer.new()
	element_font_row.add_child(element_font_path_edit)
	element_font_path_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var element_font_pick := Button.new()
	element_font_pick.text = "..."
	element_font_pick.pressed.connect(_pick_element_font)
	element_font_row.add_child(element_font_pick)
	settings.add_child(_row("Шрифт элемента", element_font_row))
	element_font_size_spin = _make_spin(6, 120, 18, 1)
	element_font_size_spin.value_changed.connect(_on_element_visual_changed)
	settings.add_child(_row("Размер текста", element_font_size_spin))
	element_text_color = ColorPickerButton.new()
	element_text_color.color = Color.WHITE
	element_text_color.color_changed.connect(_on_element_visual_changed)
	settings.add_child(_row("Цвет текста", element_text_color))
	element_outline_color = ColorPickerButton.new()
	element_outline_color.color = Color.BLACK
	element_outline_color.color_changed.connect(_on_element_visual_changed)
	settings.add_child(_row("Цвет обводки текста", element_outline_color))
	element_outline_size_spin = _make_spin(0, 16, 0, 1)
	element_outline_size_spin.value_changed.connect(_on_element_visual_changed)
	settings.add_child(_row("Обводка текста", element_outline_size_spin))

	_add_section_title(settings, "ИЗОБРАЖЕНИЕ ЭЛЕМЕНТА / КНОПКИ")
	element_image_path_edit = LineEdit.new()
	element_image_path_edit.placeholder_text = "res://Images/button.png"
	element_image_path_edit.text_changed.connect(_queue_element_visual_update)
	var element_image_row := HBoxContainer.new()
	element_image_row.add_child(element_image_path_edit)
	element_image_path_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var element_image_pick := Button.new()
	element_image_pick.text = "..."
	element_image_pick.pressed.connect(_pick_element_image)
	element_image_row.add_child(element_image_pick)
	settings.add_child(_row("Картинка", element_image_row))
	element_image_mode = OptionButton.new()
	element_image_mode.add_item("Без картинки")
	element_image_mode.set_item_metadata(0, "none")
	element_image_mode.add_item("Фон кнопки / панели")
	element_image_mode.set_item_metadata(1, "background")
	element_image_mode.add_item("Иконка кнопки")
	element_image_mode.set_item_metadata(2, "icon")
	element_image_mode.item_selected.connect(_on_element_visual_changed)
	settings.add_child(_row("Режим картинки", element_image_mode))
	hide_text_for_image = CheckBox.new()
	hide_text_for_image.text = "Скрыть текст (кнопка только с картинкой)"
	hide_text_for_image.toggled.connect(_on_element_visual_changed)
	settings.add_child(hide_text_for_image)

	_add_section_title(settings, "ФОН И РАМКА ЭЛЕМЕНТА")
	element_style_enabled = CheckBox.new()
	element_style_enabled.text = "Настраивать фон и рамку"
	element_style_enabled.toggled.connect(_on_element_visual_changed)
	settings.add_child(element_style_enabled)
	element_bg_color = ColorPickerButton.new()
	element_bg_color.color = Color(0.12, 0.12, 0.18, 1.0)
	element_bg_color.color_changed.connect(_on_element_visual_changed)
	settings.add_child(_row("Цвет элемента", element_bg_color))
	border_enabled = CheckBox.new()
	border_enabled.text = "Показывать рамку"
	border_enabled.button_pressed = true
	border_enabled.toggled.connect(_on_element_visual_changed)
	settings.add_child(border_enabled)
	border_width_spin = _make_spin(0, 20, 1, 1)
	border_width_spin.value_changed.connect(_on_element_visual_changed)
	settings.add_child(_row("Толщина рамки", border_width_spin))
	border_color_picker = ColorPickerButton.new()
	border_color_picker.color = Color(0.3, 0.34, 0.45)
	border_color_picker.color_changed.connect(_on_element_visual_changed)
	settings.add_child(_row("Цвет рамки", border_color_picker))
	corner_radius_spin = _make_spin(0, 80, 0, 1)
	corner_radius_spin.value_changed.connect(_on_element_visual_changed)
	settings.add_child(_row("Скругление углов", corner_radius_spin))
	button_flat_check = CheckBox.new()
	button_flat_check.text = "Плоская кнопка (без стандартной подложки)"
	button_flat_check.toggled.connect(_on_element_visual_changed)
	settings.add_child(button_flat_check)

	var reset_style := Button.new()
	reset_style.text = "Сбросить стиль этого экрана"
	reset_style.pressed.connect(_reset_screen_style)
	settings.add_child(reset_style)

	var save_button := Button.new()
	save_button.text = "ПРИМЕНИТЬ И СОХРАНИТЬ ВСЁ"
	save_button.custom_minimum_size.y = 48
	save_button.add_theme_color_override("font_color", Color.WHITE)
	save_button.pressed.connect(_save_and_close)
	settings.add_child(save_button)

	var preview_panel := _make_panel()
	preview_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.add_child(preview_panel)
	# The preview is rendered at its logical 1280x720 size, then uniformly
	# scaled to fit the available panel. This avoids a huge empty scroll area
	# and keeps every preview marker visible at common window sizes.
	preview_host = Control.new()
	preview_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview_host.offset_left = 10
	preview_host.offset_top = 10
	preview_host.offset_right = -10
	preview_host.offset_bottom = -10
	preview_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	preview_host.size_flags_vertical = Control.SIZE_EXPAND_FILL
	preview_host.clip_contents = true
	preview_panel.add_child(preview_host)
	preview_canvas = Control.new()
	preview_canvas.size = PREVIEW_SIZE
	preview_canvas.clip_contents = true
	preview_host.add_child(preview_canvas)
	preview_host.resized.connect(_fit_preview_canvas)
	call_deferred("_fit_preview_canvas")
	preview_screen_color = ColorRect.new()
	preview_screen_color.z_index = -1000
	preview_screen_color.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview_canvas.add_child(preview_screen_color)
	preview_texture = TextureRect.new()
	preview_texture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_texture.stretch_mode = TextureRect.STRETCH_SCALE
	preview_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_texture.z_index = -999
	preview_canvas.add_child(preview_texture)
	var preview_bounds := Panel.new()
	preview_bounds.name = "PreviewScreenBounds"
	preview_bounds.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview_bounds.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_bounds.z_index = 1000
	preview_bounds.set_meta("preview_screen_bounds", true)
	var bounds_style := StyleBoxFlat.new()
	bounds_style.bg_color = Color(0, 0, 0, 0)
	bounds_style.set_border_width_all(2)
	bounds_style.border_color = Color(0.25, 0.85, 1.0, 0.95)	
	preview_bounds.add_theme_stylebox_override("panel", bounds_style)
	preview_canvas.add_child(preview_bounds)


func _fit_preview_canvas() -> void:
	if not is_instance_valid(preview_host) or not is_instance_valid(preview_canvas):
		return
	var available := preview_host.size - Vector2(12, 12)
	if available.x <= 0.0 or available.y <= 0.0:
		return
	var fit_scale := minf(available.x / PREVIEW_SIZE.x, available.y / PREVIEW_SIZE.y)
	fit_scale = clampf(fit_scale, 0.1, 1.0)
	preview_canvas.scale = Vector2.ONE * fit_scale
	preview_canvas.position = (preview_host.size - PREVIEW_SIZE * fit_scale) * 0.5


func _find_active_screen_id(root: Node) -> String:
	if not is_instance_valid(root):
		return ""
	var best_id := ""
	var best_depth := -1
	var pending: Array[Dictionary] = [{"node": root, "depth": 0}]
	while not pending.is_empty():
		var item: Dictionary = pending.pop_back()
		var node: Node = item["node"]
		var depth: int = int(item["depth"])
		if node.has_meta("ui_screen_id"):
			var screen_id := str(node.get_meta("ui_screen_id"))
			if screen_id != "interface_editor" and depth >= best_depth:
				best_id = screen_id
				best_depth = depth
		for child in node.get_children():
			pending.append({"node": child, "depth": depth + 1})
	return best_id

func _find_screen_index(screen_id: String) -> int:
	for index in range(screen_select.item_count):
		if str(screen_select.get_item_metadata(index)) == screen_id:
			return index
	return 0

func _queue_element_visual_update(_value: String = "") -> void:
	if _loading_element_controls or not is_instance_valid(_visual_debounce):
		return
	_visual_debounce.start()

func _queue_screen_text_property(property: String, value: Variant) -> void:
	if _loading_element_controls or not is_instance_valid(_screen_style_debounce):
		return
	_pending_screen_text_properties[property] = value
	_screen_style_debounce.start()

func _queue_screen_background_property(property: String, value: Variant) -> void:
	if _loading_element_controls or not is_instance_valid(_screen_style_debounce):
		return
	_pending_screen_background_properties[property] = value
	_screen_style_debounce.start()

func _apply_screen_style_property(property: String, value: Variant) -> void:
	if _loading_element_controls:
		return
	var style: Dictionary = Global.interface_screens.get(_screen_id, {}).duplicate(true)
	style[property] = value
	Global.set_interface_screen(_screen_id, style)
	_update_preview()

func _commit_screen_style_controls() -> void:
	if _pending_screen_text_properties.is_empty() and _pending_screen_background_properties.is_empty():
		return
	var style: Dictionary = Global.interface_screens.get(_screen_id, {}).duplicate(true)
	for property in _pending_screen_text_properties:
		style[property] = _pending_screen_text_properties[property]
	for property in _pending_screen_background_properties:
		style[property] = _pending_screen_background_properties[property]
	_pending_screen_text_properties.clear()
	_pending_screen_background_properties.clear()
	Global.set_interface_screen(_screen_id, style)
	_update_preview()

func _populate_screens() -> void:
	screen_select.clear()
	for screen_id in SCREEN_TITLES:
		screen_select.add_item(SCREEN_TITLES[screen_id])
		screen_select.set_item_metadata(screen_select.item_count - 1, screen_id)

func _on_screen_changed(index: int) -> void:
	# Flush edits for the screen being left before changing _screen_id.
	if is_instance_valid(_screen_style_debounce) and _screen_style_debounce.time_left > 0.0:
		_screen_style_debounce.stop()
		_commit_screen_style_controls()
	if is_instance_valid(_visual_debounce) and _visual_debounce.time_left > 0.0:
		_visual_debounce.stop()
		_on_element_visual_changed()
	_screen_id = str(screen_select.get_item_metadata(index))
	element_select.clear()
	var screen_elements: Array = ELEMENTS.get(_screen_id, [])
	var registered_ids: Dictionary = {}
	for item in screen_elements:
		element_select.add_item(item.title)
		element_select.set_item_metadata(element_select.item_count - 1, item.id)
		registered_ids[item.id] = true
	# Add individual labels, buttons, and nested controls found in the actual scene.
	for entry in Global.get_interface_registry(_screen_id):
		var entry_id := str(entry.get("id", ""))
		if entry_id.is_empty() or registered_ids.has(entry_id):
			continue
		element_select.add_item(str(entry.get("title", entry_id)))
		element_select.set_item_metadata(element_select.item_count - 1, entry_id)
		registered_ids[entry_id] = true
	if element_select.item_count > 0:
		element_select.select(0)
		_on_element_changed(0)
	else:
		_update_preview()
	_load_screen_style_controls()

func _on_element_changed(index: int) -> void:
	if is_instance_valid(_visual_debounce) and _visual_debounce.time_left > 0.0:
		_visual_debounce.stop()
		_on_element_visual_changed()
	_loading_element_controls = true
	_element_id = str(element_select.get_item_metadata(index))
	var defaults := _get_element_defaults(_element_id)
	var config := Global.get_interface_element(_element_id, defaults)
	pos_x.set_value_no_signal(config.position.x)
	pos_y.set_value_no_signal(config.position.y)
	width_spin.set_value_no_signal(config.size.x)
	height_spin.set_value_no_signal(config.size.y)
	scale_x.set_value_no_signal(config.get("scale_x", 1.0))
	scale_y.set_value_no_signal(config.get("scale_y", 1.0))
	layer_spin.set_value_no_signal(config.get("z_index", 0))
	text_override_enabled.button_pressed = bool(config.get("text_override_enabled", false))
	text_override_edit.text = str(config.get("text_override", _get_registered_original_text(_element_id)))
	element_visible_check.button_pressed = bool(config.get("visible", _get_registered_element(_element_id).get("original_visible", true)))
	element_font_enabled.button_pressed = config.has("element_font_size") or config.has("element_text_color") or config.has("element_font_path") or config.has("element_outline_size")
	element_font_path_edit.text = str(config.get("element_font_path", ""))
	element_font_size_spin.set_value_no_signal(float(config.get("element_font_size", 18)))
	element_text_color.color = config.get("element_text_color", Color.WHITE)
	element_outline_color.color = config.get("element_outline_color", Color.BLACK)
	element_outline_size_spin.set_value_no_signal(float(config.get("element_outline_size", 0)))
	element_image_path_edit.text = str(config.get("image_path", ""))
	_select_option_by_metadata(element_image_mode, str(config.get("image_mode", "none")))
	hide_text_for_image.button_pressed = bool(config.get("hide_text_for_image", false))
	element_style_enabled.button_pressed = config.has("element_background_color") or config.has("border_enabled") or config.has("border_width") or config.has("border_color") or config.has("corner_radius")
	element_bg_color.color = config.get("element_background_color", Color(0.12, 0.12, 0.18, 1.0))
	border_enabled.button_pressed = bool(config.get("border_enabled", true))
	border_width_spin.set_value_no_signal(float(config.get("border_width", 1)))
	border_color_picker.color = config.get("border_color", Color(0.3, 0.34, 0.45))
	corner_radius_spin.set_value_no_signal(float(config.get("corner_radius", 0)))
	var registry_entry := _get_registered_element(_element_id)
	var supports_text := bool(registry_entry.get("has_text", false))
	text_override_enabled.disabled = not supports_text
	text_override_edit.editable = supports_text
	text_override_edit.placeholder_text = "Только для кнопок и надписей" if not supports_text else "Введите новый текст"
	var is_button_element := bool(registry_entry.get("is_button", false))
	button_flat_check.button_pressed = bool(config.get("button_flat", registry_entry.get("original_flat", false)))
	var is_styled_panel := bool(registry_entry.get("is_panel", false))
	var can_background_image := bool(registry_entry.get("can_background_image", is_button_element or is_styled_panel))
	var can_element_style := bool(registry_entry.get("can_element_style", is_button_element or is_styled_panel))
	hide_text_for_image.disabled = not is_button_element
	button_flat_check.disabled = not is_button_element
	element_image_mode.get_popup().set_item_disabled(1, not can_background_image)
	element_image_mode.get_popup().set_item_disabled(2, not is_button_element)
	if not can_background_image and element_image_mode.selected == 1:
		element_image_mode.select(0)
	if not is_button_element and element_image_mode.selected == 2:
		element_image_mode.select(0)
	element_style_enabled.disabled = not can_element_style
	element_font_enabled.disabled = not supports_text
	var layout_managed := bool(registry_entry.get("layout_managed", false))
	pos_x.editable = registry_entry.is_empty() or not layout_managed
	pos_y.editable = registry_entry.is_empty() or not layout_managed
	element_layout_note.visible = layout_managed
	_loading_element_controls = false
	_update_preview()

func _get_element_defaults(element_id: String) -> Dictionary:
	var viewport := get_viewport_rect().size
	if viewport.x <= 0.0 or viewport.y <= 0.0:
		viewport = Vector2(1280, 720)
	# Live controls are the source of truth when their scene is currently open.
	for entry in Global.get_interface_registry(_screen_id):
		if str(entry.get("id", "")) == element_id:
			return {
				"position": entry.get("position", Vector2.ZERO),
				"size": entry.get("size", Vector2(100, 36)),
				"scale_x": entry.get("scale_x", 1.0),
				"scale_y": entry.get("scale_y", 1.0),
				"z_index": entry.get("z_index", 0)
			}
	for screen_id in ELEMENTS:
		for item in ELEMENTS[screen_id]:
			if item.id == element_id:
				var default_position: Vector2 = item.position
				var default_size: Vector2 = item.size
				if element_id == "battle.energy_bar":
					default_position = Global.energy_bar_config.position
					default_size = Global.energy_bar_config.get("size", Vector2(300, 50))
				if default_size.x == 1280.0:
					default_size.x = viewport.x
				if default_size.y == 720.0:
					default_size.y = viewport.y
				if element_id in ["main_menu.background", "battle.background", "pause_menu.background", "settings_menu.background", "energy_editor.background", "deck_builder.background", "card_library.background", "card_editor.background"]:
					default_size = viewport
				elif element_id == "battle.turn_counter" or element_id == "main_menu.title":
					default_size.x = viewport.x
				if element_id == "battle.menu_button":
					default_position = Vector2(viewport.x - 120, 20)
				elif element_id == "battle.log":
					default_position = Vector2(250, viewport.y - 200)
				elif element_id == "main_menu.buttons":
					default_position = (viewport - default_size) * 0.5
				elif element_id == "pause_menu.panel":
					default_position = (viewport - default_size) * 0.5
				elif element_id == "settings_menu.panel":
					default_position = (viewport - default_size) * 0.5
				elif element_id == "deck_builder.shop":
					default_size = Vector2(viewport.x - 100.0, viewport.y - 400.0)
				elif element_id == "deck_builder.selected":
					default_position = Vector2(0, viewport.y - 280.0)
					default_size = Vector2(viewport.x, 260)
				elif element_id == "deck_builder.start":
					default_position = Vector2(viewport.x - 200.0, viewport.y - 70.0)
				elif element_id == "deck_builder.clear":
					default_position = Vector2(20, viewport.y - 70.0)
				elif element_id == "card_library.content":
					default_size = viewport - Vector2(80, 110)
				elif element_id == "card_library.cards":
					default_size = Vector2(maxf(300.0, viewport.x - 540.0), viewport.y - 110.0)
				elif element_id == "card_library.info":
					default_position = Vector2(viewport.x - 520.0, 0)
					default_size = Vector2(440, viewport.y - 110.0)
				elif element_id == "card_library.close":
					default_position = Vector2(viewport.x - 170.0, 20)
				elif element_id == "battle.player_hand":
					default_position = Vector2(0, viewport.y - 290.0)
					default_size = Vector2(viewport.x, 290.0)
				elif element_id == "battle.player_discard":
					default_position = Vector2(10, viewport.y - 300.0)
				elif element_id == "battle.card_preview":
					default_position = (viewport - default_size) * 0.5
				elif element_id == "deck_builder.back":
					default_position = Vector2(20, 20)
				elif element_id == "settings_menu.content":
					default_position = Vector2.ZERO
					default_size = Vector2(500, 700)
				elif element_id == "card_editor.content":
					default_position = Vector2(20, 12)
					default_size = viewport - Vector2(40, 27)
				elif element_id == "graveyard.panel":
					default_position = (viewport - default_size) * 0.5
				elif element_id == "graveyard.content":
					default_position = Vector2(20, 20)
				elif element_id == "graveyard.close":
					default_position = Vector2(viewport.x - 150.0, 10)
				var default_z := 0
				if element_id.ends_with("background"):
					default_z = -10
				elif element_id == "battle.enemy_board" or element_id == "battle.player_board":
					default_z = 20
				elif element_id == "battle.player_hand":
					default_z = 50
				return {"position": default_position, "size": default_size, "scale_x": 1.0, "scale_y": 1.0, "z_index": default_z}
	for entry in Global.get_interface_registry(_screen_id):
		if str(entry.get("id", "")) == element_id:
			return {
				"position": entry.get("position", Vector2.ZERO),
				"size": entry.get("size", Vector2(100, 36)),
				"scale_x": entry.get("scale_x", 1.0),
				"scale_y": entry.get("scale_y", 1.0),
				"z_index": entry.get("z_index", 0)
			}
	return {"position": Vector2.ZERO, "size": viewport, "scale_x": 1.0, "scale_y": 1.0, "z_index": 0}

func _get_registered_element(element_id: String) -> Dictionary:
	for entry in Global.get_interface_registry(_screen_id):
		if str(entry.get("id", "")) == element_id:
			return entry
	for screen_id in ELEMENTS:
		for item in ELEMENTS[screen_id]:
			if str(item.get("id", "")) == element_id:
				return item
	return {}

func _get_registered_original_text(element_id: String) -> String:
	return str(_get_registered_element(element_id).get("original_text", ""))

func _select_option_by_metadata(option: OptionButton, value: String) -> void:
	for index in range(option.item_count):
		if str(option.get_item_metadata(index)) == value:
			option.select(index)
			return
	option.select(0)

func _load_screen_style_controls() -> void:
	_loading_element_controls = true
	var style := Global.get_interface_screen(_screen_id)
	font_path_edit.text = str(style.get("font_path", ""))
	font_size_spin.set_value_no_signal(float(style.get("font_size", 18)))
	text_color.color = style.get("text_color", Color.WHITE)
	outline_color.color = style.get("outline_color", Color.BLACK)
	outline_size_spin.set_value_no_signal(float(style.get("outline_size", 0)))
	background_color.color = style.get("background_color", Color(0.08, 0.09, 0.12))
	background_path_edit.text = str(style.get("background_image", ""))
	_loading_element_controls = false
	_pending_screen_text_properties.clear()
	_pending_screen_background_properties.clear()

func _on_geometry_changed(_value: float = 0.0) -> void:
	var config := Global.get_interface_element(_element_id, _get_element_defaults(_element_id))
	config["position"] = Vector2(pos_x.value, pos_y.value)
	config["size"] = Vector2(width_spin.value, height_spin.value)
	config["scale_x"] = scale_x.value
	config["scale_y"] = scale_y.value
	config["z_index"] = int(layer_spin.value)
	Global.set_interface_element(_element_id, config)
	if _element_id == "battle.energy_bar":
		Global.energy_bar_config_changed.emit()
	_update_preview()



func _on_element_visual_changed(_value: Variant = null) -> void:
	if _loading_element_controls or _element_id.is_empty():
		return
	# Visual settings must not write default geometry. Previously this merged
	# position/size defaults into every style change and unexpectedly moved controls.
	var config := Global.get_interface_element(_element_id, {})
	config["text_override_enabled"] = text_override_enabled.button_pressed
	config["text_override"] = text_override_edit.text
	config["visible"] = element_visible_check.button_pressed
	config["image_path"] = element_image_path_edit.text.strip_edges()
	config["image_mode"] = str(element_image_mode.get_item_metadata(element_image_mode.selected))
	config["hide_text_for_image"] = hide_text_for_image.button_pressed

	if element_font_enabled.button_pressed:
		config["element_font_path"] = element_font_path_edit.text.strip_edges()
		config["element_font_size"] = int(element_font_size_spin.value)
		config["element_text_color"] = element_text_color.color
		config["element_outline_color"] = element_outline_color.color
		config["element_outline_size"] = int(element_outline_size_spin.value)
	else:
		for key in ["element_font_path", "element_font_size", "element_text_color", "element_outline_color", "element_outline_size"]:
			config.erase(key)

	if element_style_enabled.button_pressed:
		config["element_background_color"] = element_bg_color.color
		config["border_enabled"] = border_enabled.button_pressed
		config["border_width"] = int(border_width_spin.value)
		config["border_color"] = border_color_picker.color
		config["corner_radius"] = int(corner_radius_spin.value)
	else:
		for key in ["element_background_color", "border_enabled", "border_width", "border_color", "corner_radius"]:
			config.erase(key)
	if button_flat_check.disabled:
		config.erase("button_flat")
	else:
		config["button_flat"] = button_flat_check.button_pressed

	Global.set_interface_element(_element_id, config)
	_update_preview()

func _pick_element_font() -> void:
	_pick_resource("*.ttf, *.otf", "Шрифты", func(path: String):
		element_font_path_edit.text = path
		element_font_enabled.button_pressed = true
		_on_element_visual_changed()
	)

func _pick_element_image() -> void:
	_pick_resource("*.png, *.jpg, *.jpeg, *.webp", "Изображения", func(path: String):
		element_image_path_edit.text = path
		if element_image_mode.selected == 0:
			element_image_mode.select(1)
		_on_element_visual_changed()
	)

func _get_screen_preview_items() -> Array:
	var result: Array = ELEMENTS.get(_screen_id, []).duplicate(true)
	var known: Dictionary = {}
	for index in range(result.size()):
		known[str(result[index].get("id", ""))] = index

	# Merge live bounds into the static descriptors. This gives the preview the
	# real screen position of elements inside VBox/HBox/Grid containers.
	for entry in Global.get_interface_registry(_screen_id):
		var entry_id := str(entry.get("id", ""))
		if entry_id.is_empty():
			continue
		if known.has(entry_id):
			var index: int = int(known[entry_id])
			var merged: Dictionary = result[index].duplicate(true)
			for key in ["position", "size", "screen_position", "screen_size", "layout_managed", "scale_x", "scale_y", "z_index"]:
				if entry.has(key):
					merged[key] = entry[key]
			result[index] = merged
		else:
			var preview_entry: Dictionary = entry.duplicate(true)
			preview_entry["id"] = entry_id
			preview_entry["title"] = str(entry.get("title", entry_id))
			result.append(preview_entry)
			known[entry_id] = result.size() - 1
	return result

func _get_cached_preview_resource(resource_path: String) -> Resource:
	if resource_path.is_empty() or not ResourceLoader.exists(resource_path):
		return null
	if _preview_resource_cache.has(resource_path):
		return _preview_resource_cache[resource_path] as Resource
	var loaded_resource := ResourceLoader.load(resource_path)
	if is_instance_valid(loaded_resource):
		_preview_resource_cache[resource_path] = loaded_resource
	return loaded_resource

func _update_preview() -> void:
	if not is_instance_valid(preview_canvas) or _preview_update_queued:
		return
	_preview_update_queued = true
	call_deferred("_rebuild_preview")

func _rebuild_preview() -> void:
	_preview_update_queued = false
	if not is_instance_valid(preview_canvas):
		return
	var style := Global.get_interface_screen(_screen_id)
	preview_screen_color.color = style.get("background_color", Color(0.08, 0.09, 0.12))
	var image_path: String = style.get("background_image", "")
	preview_texture.texture = _get_cached_preview_resource(image_path) as Texture2D
	for child in preview_canvas.get_children():
		if child != preview_screen_color and child != preview_texture and not child.has_meta("preview_screen_bounds"):
			child.free()

	var viewport := get_viewport_rect().size
	if viewport.x <= 0.0 or viewport.y <= 0.0:
		viewport = Vector2(1280, 720)
	var sx := PREVIEW_SIZE.x / viewport.x
	var sy := PREVIEW_SIZE.y / viewport.y
	_preview_scale = Vector2(sx, sy)
	for item in _get_screen_preview_items():
		if item.id.ends_with("background"):
			continue
		var config := Global.get_interface_element(item.id, _get_element_defaults(item.id))
		var marker := Panel.new()
		var is_layout_managed := bool(item.get("layout_managed", false))
		var preview_position: Vector2 = config.position
		if item.has("screen_position"):
			if is_layout_managed:
				preview_position = item.get("screen_position", config.position)
			else:
				var parent_offset: Vector2 = item.get("screen_position", Vector2.ZERO) - item.get("position", Vector2.ZERO)
				preview_position = config.position + parent_offset
		var preview_size: Vector2 = config.size
		marker.position = Vector2(preview_position.x * sx, preview_position.y * sy)
		marker.size = Vector2(maxf(20.0, preview_size.x * sx), maxf(16.0, preview_size.y * sy))
		marker.scale = Vector2(config.get("scale_x", 1.0), config.get("scale_y", 1.0))
		marker.z_index = int(config.get("z_index", 0))
		marker.mouse_filter = Control.MOUSE_FILTER_STOP
		marker.gui_input.connect(_on_preview_marker_input.bind(str(item.id), marker))
		var box_style := StyleBoxFlat.new()
		box_style.bg_color = config.get("element_background_color", Color(0.2, 0.55, 0.85, 0.42) if item.id == _element_id else Color(0.2, 0.28, 0.38, 0.55))
		box_style.border_color = config.get("border_color", Color(0.65, 0.9, 1.0) if item.id == _element_id else Color(0.45, 0.55, 0.7))
		var preview_border_width := 2 if item.id == _element_id else 1
		if config.has("border_enabled") and not bool(config["border_enabled"]):
			preview_border_width = 0
		elif config.has("border_width"):
			preview_border_width = int(config["border_width"])
		box_style.set_border_width_all(preview_border_width)
		box_style.set_corner_radius_all(int(config.get("corner_radius", 4)))
		marker.add_theme_stylebox_override("panel", box_style)
		preview_canvas.add_child(marker)
		var marker_label := Label.new()
		marker_label.text = str(config.get("text_override", item.title)) if bool(config.get("text_override_enabled", false)) else str(item.title)
		marker_label.visible = not (str(config.get("image_mode", "none")) == "icon" and bool(config.get("hide_text_for_image", false)))
		marker_label.position = Vector2(5, 2)
		marker_label.size = marker.size - Vector2(10, 4)
		marker_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		marker_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		marker_label.add_theme_font_size_override("font_size", mini(16, int(config.get("element_font_size", style.get("font_size", 18)))))
		marker_label.add_theme_color_override("font_color", style.get("text_color", Color.WHITE))
		marker_label.add_theme_color_override("font_outline_color", config.get("element_outline_color", style.get("outline_color", Color.BLACK)))
		marker_label.add_theme_constant_override("outline_size", int(config.get("element_outline_size", style.get("outline_size", 0))))
		var preview_font_path: String = str(config.get("element_font_path", style.get("font_path", "")))
		if config.has("element_text_color"):
			marker_label.add_theme_color_override("font_color", config["element_text_color"])
		if not preview_font_path.is_empty() and ResourceLoader.exists(preview_font_path):
			var preview_font := _get_cached_preview_resource(preview_font_path) as Font
			if is_instance_valid(preview_font):
				marker_label.add_theme_font_override("font", preview_font)
		marker.add_child(marker_label)
		var element_image_path := str(config.get("image_path", ""))
		var preview_image_mode := str(config.get("image_mode", "none"))
		if preview_image_mode != "none" and not element_image_path.is_empty() and ResourceLoader.exists(element_image_path):
			var image_preview := TextureRect.new()
			image_preview.texture = _get_cached_preview_resource(element_image_path) as Texture2D
			image_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
			image_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			image_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if preview_image_mode == "icon" else TextureRect.STRETCH_SCALE
			if preview_image_mode == "icon":
				image_preview.set_anchors_preset(Control.PRESET_CENTER)
				image_preview.position = Vector2(marker.size.x * 0.25, marker.size.y * 0.25)
				image_preview.size = marker.size * 0.5
				image_preview.z_index = 2
			else:
				image_preview.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				image_preview.z_index = 0
			marker.add_child(image_preview)
			if preview_image_mode == "background":
				marker.move_child(image_preview, 0)

func _on_preview_marker_input(event: InputEvent, element_id: String, marker: Control) -> void:
	if not (event is InputEventMouseButton) or event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		var index := -1
		for item_index in range(element_select.item_count):
			if str(element_select.get_item_metadata(item_index)) == element_id:
				index = item_index
				break
		if index >= 0:
			element_select.select(index)
			_on_element_changed(index)
		_preview_drag_active = true
		_preview_drag_element_id = element_id
		_preview_drag_marker = marker
		_preview_drag_start_mouse = preview_canvas.get_local_mouse_position()
		_preview_drag_start_marker_position = marker.position
		_preview_drag_start_marker_size = marker.size
		var config: Dictionary = Global.get_interface_element(element_id, _get_element_defaults(element_id))
		_preview_drag_start_position = config.get("position", Vector2.ZERO)
		_preview_drag_start_size = config.get("size", Vector2(100, 40))
		var local_mouse: Vector2 = event.position
		_preview_resize_active = local_mouse.x >= marker.size.x - 22.0 and local_mouse.y >= marker.size.y - 22.0
		get_viewport().set_input_as_handled()
	else:
		_preview_drag_active = false
		_preview_resize_active = false

func _input(event: InputEvent) -> void:
	if not _preview_drag_active:
		return
	if event is InputEventMouseMotion:
		var preview_delta: Vector2 = preview_canvas.get_local_mouse_position() - _preview_drag_start_mouse
		var actual_delta := Vector2(
			preview_delta.x / maxf(_preview_scale.x, 0.001),
			preview_delta.y / maxf(_preview_scale.y, 0.001)
		)
		var config: Dictionary = Global.get_interface_element(_preview_drag_element_id, _get_element_defaults(_preview_drag_element_id))
		if _preview_resize_active:
			config["size"] = Vector2(
				maxf(8.0, _preview_drag_start_size.x + actual_delta.x),
				maxf(8.0, _preview_drag_start_size.y + actual_delta.y)
			)
		else:
			config["position"] = _preview_drag_start_position + actual_delta
		Global.set_interface_element(_preview_drag_element_id, config)
		var element_position: Vector2 = config.get("position", Vector2.ZERO)
		var element_size: Vector2 = config.get("size", Vector2(100, 40))
		if is_instance_valid(_preview_drag_marker):
			if _preview_resize_active:
				_preview_drag_marker.size = Vector2(
					maxf(20.0, _preview_drag_start_marker_size.x + preview_delta.x),
					maxf(16.0, _preview_drag_start_marker_size.y + preview_delta.y)
				)
			else:
				_preview_drag_marker.position = _preview_drag_start_marker_position + preview_delta
		pos_x.set_value_no_signal(element_position.x)
		pos_y.set_value_no_signal(element_position.y)
		width_spin.set_value_no_signal(element_size.x)
		height_spin.set_value_no_signal(element_size.y)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and not event.pressed:
		_preview_drag_active = false
		_preview_resize_active = false
		_preview_drag_marker = null

func _pick_font() -> void:
	_pick_resource("*.ttf, *.otf", "Шрифты", func(path: String):
		font_path_edit.text = path
		_queue_screen_text_property("font_path", path.strip_edges())
	)

func _pick_background() -> void:
	_pick_resource("*.png, *.jpg, *.jpeg, *.webp", "Изображения", func(path: String):
		background_path_edit.text = path
		_queue_screen_background_property("background_image", path.strip_edges())
	)

func _pick_resource(filter: String, filter_name: String, callback: Callable) -> void:
	var dialog := FileDialog.new()
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog.access = FileDialog.ACCESS_RESOURCES
	dialog.add_filter(filter, filter_name)
	dialog.size = Vector2i(850, 600)
	dialog.file_selected.connect(func(path: String):
		callback.call(path)
		dialog.queue_free()
	)
	dialog.canceled.connect(func(): dialog.queue_free())
	add_child(dialog)
	dialog.popup_centered()

func _reset_element() -> void:
	Global.interface_elements.erase(_element_id)
	if _element_id == "battle.energy_bar":
		Global.energy_bar_config.position = Vector2(500, 650)
		Global.energy_bar_config["size"] = Vector2(300, 50)
		Global.energy_bar_config_changed.emit()
	Global.apply_all_interface_settings()
	Global._refresh_live_ui_registries()
	_on_element_changed(element_select.selected)

func _reset_screen_style() -> void:
	Global.interface_screens.erase(_screen_id)
	Global.apply_all_interface_settings()
	_load_screen_style_controls()
	_update_preview()

func _save_and_close() -> void:
	if is_instance_valid(_visual_debounce):
		_visual_debounce.stop()
	if is_instance_valid(_screen_style_debounce):
		_screen_style_debounce.stop()
	# Commit text fields even if the user clicked Save without pressing Enter.
	_on_element_visual_changed()
	_commit_screen_style_controls()
	if Global.save_energy_config() != OK:
		return
	if Global.save_interface_config() != OK:
		return
	_is_closing = true
	closed.emit()
	queue_free()

func _cancel_and_close() -> void:
	if _is_closing:
		return
	Global.interface_elements = _original_elements.duplicate(true)
	Global.interface_screens = _original_screens.duplicate(true)
	Global.energy_bar_config = _original_energy.duplicate(true)
	Global.apply_all_interface_settings()
	Global.energy_bar_config_changed.emit()
	_is_closing = true
	closed.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_cancel_and_close()
		get_viewport().set_input_as_handled()

func _make_panel() -> Panel:
	var panel := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.11, 0.16)
	style.set_corner_radius_all(8)
	style.set_border_width_all(1)
	style.border_color = Color(0.3, 0.34, 0.45)
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _make_spin(minimum: float, maximum: float, value: float, step: float) -> SpinBox:
	var spin := SpinBox.new()
	spin.min_value = minimum
	spin.max_value = maximum
	spin.step = step
	spin.value = value
	spin.custom_minimum_size.x = 100
	return spin

func _row(label_text: String, control: Control) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	var label := Label.new()
	label.text = label_text + ":"
	label.custom_minimum_size.x = 112
	row.add_child(label)
	control.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(control)
	return row

func _add_section_title(parent: VBoxContainer, title_text: String) -> void:
	var label := Label.new()
	label.text = title_text
	label.add_theme_font_size_override("font_size", 15)
	label.add_theme_color_override("font_color", Color.WHITE)
	parent.add_child(HSeparator.new())
	parent.add_child(label)
