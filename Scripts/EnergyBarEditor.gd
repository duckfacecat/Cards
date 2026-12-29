# v81: X панели энергии не редактируется — панель прижата к правому краю с отступом 16px (как панель МЕНЮ слева); предпросмотр показывает реальное положение в бою;
extends Control

signal closed

const PANEL_COLOR := Color(0.1, 0.1, 0.15)
const PANEL_BORDER := Color(0.25, 0.25, 0.35)

var cell_list: VBoxContainer
var preview_host: Panel
var preview_bar: Panel
var preview_shield_button: Button
var preview_style: StyleBoxFlat
var position_x: SpinBox
var position_y: SpinBox
var width_spin: SpinBox
var height_spin: SpinBox
var background_picker: ColorPickerButton
var border_width_spin: SpinBox
var border_color_picker: ColorPickerButton
var cursor_size_spin: SpinBox
var shield_width_spin: SpinBox
var shield_height_spin: SpinBox
var _original_config: Dictionary = {}
var _saved := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_meta("ui_screen_id", "energy_editor")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	z_index = 100

	Global.load_energy_config()
	_original_config = Global.energy_bar_config.duplicate(true)
	_build_interface()
	_rebuild_cell_list()
	call_deferred("_update_preview")

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color(0.08, 0.09, 0.12)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var main := VBoxContainer.new()
	main.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	main.offset_left = 20
	main.offset_top = 20
	main.offset_right = -20
	main.offset_bottom = -20
	add_child(main)

	var header := HBoxContainer.new()
	main.add_child(header)

	var title := Label.new()
	title.text = "РЕДАКТОР ШКАЛЫ ЭНЕРГИИ"
	title.add_theme_font_size_override("font_size", 28)
	title.add_theme_color_override("font_color", Color.WHITE)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)

	var close_button := Button.new()
	close_button.text = "Закрыть (Esc)"
	close_button.custom_minimum_size = Vector2(150, 40)
	close_button.pressed.connect(_close)
	header.add_child(close_button)

	var content := HBoxContainer.new()
	content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 20)
	main.add_child(content)

	_build_cells_panel(content)
	_build_settings_panel(content)
	Global.register_ui_element(background, "energy_editor.background")
	Global.register_ui_element(main, "energy_editor.content")
	Global.register_ui_screen(self, "energy_editor", background)
func _build_cells_panel(parent: Control) -> void:
	var panel := _make_panel()
	panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(panel)

	var layout := VBoxContainer.new()
	layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layout.offset_left = 10
	layout.offset_top = 10
	layout.offset_right = -10
	layout.offset_bottom = -10
	panel.add_child(layout)

	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	layout.add_child(scroll)

	cell_list = VBoxContainer.new()
	cell_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cell_list.add_theme_constant_override("separation", 8)
	scroll.add_child(cell_list)

	var add_button := Button.new()
	add_button.text = "+ Добавить букву"
	add_button.custom_minimum_size.y = 40
	add_button.pressed.connect(_on_add_cell)
	layout.add_child(add_button)

func _build_settings_panel(parent: Control) -> void:
	var panel := _make_panel()
	panel.custom_minimum_size.x = 410
	parent.add_child(panel)

	var settings_scroll := ScrollContainer.new()
	settings_scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	settings_scroll.offset_left = 15
	settings_scroll.offset_top = 15
	settings_scroll.offset_right = -15
	settings_scroll.offset_bottom = -15
	settings_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	panel.add_child(settings_scroll)

	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 12)
	settings_scroll.add_child(layout)

	var preview_title := Label.new()
	preview_title.text = "ПРЕДПРОСМОТР"
	preview_title.add_theme_font_size_override("font_size", 16)
	layout.add_child(preview_title)

	preview_host = Panel.new()
	preview_host.name = "EnergyBarPreviewHost"
	preview_host.custom_minimum_size.y = 340
	preview_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var host_style := StyleBoxFlat.new()
	host_style.bg_color = Color(0.07, 0.07, 0.1)
	host_style.set_corner_radius_all(6)
	preview_host.add_theme_stylebox_override("panel", host_style)
	preview_host.clip_contents = true
	preview_host.resized.connect(_update_preview)
	layout.add_child(preview_host)
	Global.register_ui_element(preview_host, "energy_editor.preview")

	preview_bar = Panel.new()
	preview_host.add_child(preview_bar)
	preview_style = StyleBoxFlat.new()
	preview_style.set_corner_radius_all(0)
	preview_style.set_border_width_all(0)
	preview_bar.add_theme_stylebox_override("panel", preview_style)

	preview_shield_button = Button.new()
	preview_shield_button.name = "EnergyBarShieldPreview"
	preview_shield_button.text = ""
	preview_shield_button.icon = null
	preview_shield_button.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_shield_button.focus_mode = Control.FOCUS_NONE
	var shield_preview_style := StyleBoxEmpty.new()
	for state_name in ["normal", "hover", "pressed", "disabled", "focus"]:
		preview_shield_button.add_theme_stylebox_override(state_name, shield_preview_style)
	var preview_shield_icon := TextureRect.new()
	preview_shield_icon.name = "ShieldPreviewIcon"
	preview_shield_icon.texture = load("res://assets/CardIcons/Shield.svg") as Texture2D
	preview_shield_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	preview_shield_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	preview_shield_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview_shield_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview_shield_button.add_child(preview_shield_icon)
	preview_host.add_child(preview_shield_button)

	layout.add_child(HSeparator.new())
	_add_position_controls(layout)
	_add_size_controls(layout)
	_add_background_control(layout)
	_add_border_controls(layout)
	_add_cursor_and_shield_controls(layout)
	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_child(spacer)

	var save_button := Button.new()
	save_button.text = "ПРИМЕНИТЬ И СОХРАНИТЬ"
	save_button.custom_minimum_size.y = 50
	save_button.add_theme_color_override("font_color", Color.WHITE)
	save_button.pressed.connect(_save_and_close)
	layout.add_child(save_button)

func _add_position_controls(parent: Control) -> void:
	var title := Label.new()
	title.text = "Положение панели на экране"
	parent.add_child(title)

	var row := HBoxContainer.new()
	parent.add_child(row)
	# v81: координата X больше НЕ редактируется: панель энергии в бою прижата
	# к правому краю с отступом 16px (как панель МЕНЮ/КЛАДБИЩЕ слева).
	var x_note := _make_label("X — панель прижата к правому краю (отступ 16 px)")
	row.add_child(x_note)
	position_y = _make_spin(-5000, 5000, Global.energy_bar_config.position.y)
	_add_labeled_control(row, "Y", position_y)
	position_y.value_changed.connect(func(value: float):
		var panel_position: Vector2 = Global.energy_bar_config.position
		panel_position.y = value
		Global.energy_bar_config.position = panel_position
		_update_preview()
	)

func _add_size_controls(parent: Control) -> void:
	var title := Label.new()
	title.text = "Размер чёрного прямоугольника"
	parent.add_child(title)

	var row := HBoxContainer.new()
	parent.add_child(row)
	width_spin = _make_spin(80, 3000, Global.energy_bar_config["size"].x)
	height_spin = _make_spin(30, 1000, Global.energy_bar_config["size"].y)
	_add_labeled_control(row, "Ширина", width_spin)
	_add_labeled_control(row, "Высота", height_spin)
	width_spin.value_changed.connect(func(value: float):
		var bar_size: Vector2 = Global.energy_bar_config["size"]
		bar_size.x = value
		Global.energy_bar_config["size"] = bar_size
		_update_preview()
	)
	height_spin.value_changed.connect(func(value: float):
		var bar_size: Vector2 = Global.energy_bar_config["size"]
		bar_size.y = value
		Global.energy_bar_config["size"] = bar_size
		_update_preview()
	)

func _add_background_control(parent: Control) -> void:
	var row := HBoxContainer.new()
	row.add_child(_make_label("Цвет фона:"))
	background_picker = ColorPickerButton.new()
	background_picker.color = Global.energy_bar_config.bg_color
	background_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	background_picker.color_changed.connect(func(color: Color):
		Global.energy_bar_config.bg_color = color
		_update_preview()
	)
	row.add_child(background_picker)
	parent.add_child(row)

func _add_border_controls(parent: Control) -> void:
	var border_row := HBoxContainer.new()
	var border_label := _make_label("Толщина белой рамки:")
	border_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	border_row.add_child(border_label)
	border_width_spin = _make_spin(0, 20, int(Global.energy_bar_config.get("border_width", 2)))
	border_row.add_child(border_width_spin)
	parent.add_child(border_row)
	border_width_spin.value_changed.connect(func(value: float):
		Global.energy_bar_config["border_width"] = int(value)
		_update_preview()
	)

	var color_row := HBoxContainer.new()
	color_row.add_child(_make_label("Цвет рамки:"))
	border_color_picker = _make_color_picker(Global.energy_bar_config.get("border_color", Color.WHITE), "Цвет рамки панели энергии")
	border_color_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	border_color_picker.color_changed.connect(func(value: Color):
		Global.energy_bar_config["border_color"] = value
		_update_preview()
	)
	color_row.add_child(border_color_picker)
	parent.add_child(color_row)


func _add_cursor_and_shield_controls(parent: Control) -> void:
	parent.add_child(HSeparator.new())
	var cursor_title := Label.new()
	cursor_title.text = "РАЗМЕР КУРСОРА"
	parent.add_child(cursor_title)
	var cursor_row := HBoxContainer.new()
	cursor_row.add_child(_make_label("Размер в пикселях:"))
	cursor_size_spin = _make_spin(1.0, 1000000.0, Global.cursor_size, 110.0)
	cursor_size_spin.allow_greater = true
	cursor_size_spin.allow_lesser = false
	cursor_size_spin.step = 1.0
	cursor_size_spin.value_changed.connect(func(value: float): Global.set_cursor_size(value))
	cursor_row.add_child(cursor_size_spin)
	parent.add_child(cursor_row)

	var shield_title := Label.new()
	shield_title.text = "РАЗМЕР ЗНАЧКА ВОДЯНОГО ЩИТА"
	parent.add_child(shield_title)
	var shield_size: Vector2 = Global.energy_bar_config.get("water_shield_size", Vector2(174.0, 46.0))
	var shield_size_row := HBoxContainer.new()
	shield_width_spin = _make_spin(1.0, 100000.0, shield_size.x, 95.0)
	shield_height_spin = _make_spin(1.0, 100000.0, shield_size.y, 95.0)
	shield_width_spin.allow_greater = true
	shield_height_spin.allow_greater = true
	_add_labeled_control(shield_size_row, "Ширина", shield_width_spin)
	_add_labeled_control(shield_size_row, "Высота", shield_height_spin)
	parent.add_child(shield_size_row)
	var update_shield := func(_value: float) -> void:
		Global.energy_bar_config["water_shield_size"] = Vector2(maxf(1.0, shield_width_spin.value), maxf(1.0, shield_height_spin.value))
		_update_preview()
		Global.energy_bar_config_changed.emit()
	shield_width_spin.value_changed.connect(update_shield)
	shield_height_spin.value_changed.connect(update_shield)

func _rebuild_cell_list() -> void:
	for child in cell_list.get_children():
		child.queue_free()

	for index in range(Global.energy_bar_config.cells.size()):
		var cell: Dictionary = Global.energy_bar_config.cells[index]
		var cell_index := index
		var item := VBoxContainer.new()
		item.add_theme_constant_override("separation", 3)
		cell_list.add_child(item)

		var main_row := HBoxContainer.new()
		main_row.add_theme_constant_override("separation", 6)
		item.add_child(main_row)

		var text_edit := LineEdit.new()
		text_edit.text = cell.text
		text_edit.placeholder_text = "Буква"
		text_edit.custom_minimum_size.x = 55
		text_edit.text_changed.connect(func(value: String):
			cell.text = value
			_update_preview()
		)
		main_row.add_child(text_edit)

		var font_edit := LineEdit.new()
		font_edit.text = cell.font_path
		font_edit.placeholder_text = "Путь к файлу шрифта"
		font_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		font_edit.text_changed.connect(func(value: String):
			cell.font_path = value
			_update_preview()
		)
		var font_button := Button.new()
		font_button.text = "Указать"
		font_button.custom_minimum_size.x = 76
		font_button.pressed.connect(func(): _pick_font(cell_index))
		main_row.add_child(font_button)
		main_row.add_child(font_edit)

		var font_size := _make_spin(8, 100, cell.font_size, 58)
		font_size.value_changed.connect(func(value: float):
			cell.font_size = int(value)
			_update_preview()
		)
		main_row.add_child(font_size)

		var full_color := _make_color_picker(cell.full, "Цвет при наличии энергии")
		full_color.color_changed.connect(func(value: Color):
			cell.full = value
			_update_preview()
		)
		main_row.add_child(full_color)

		var empty_color := _make_color_picker(cell.empty, "Цвет при отсутствии энергии")
		empty_color.color_changed.connect(func(value: Color):
			cell.empty = value
			_update_preview()
		)
		main_row.add_child(empty_color)

		var delete_button := Button.new()
		delete_button.text = "X"
		delete_button.custom_minimum_size.x = 30
		delete_button.disabled = Global.energy_bar_config.cells.size() <= 1
		delete_button.pressed.connect(func(): _delete_cell(cell_index))
		main_row.add_child(delete_button)

		var offset_row := HBoxContainer.new()
		offset_row.add_theme_constant_override("separation", 6)
		item.add_child(offset_row)
		var offset: Vector2 = cell.get("offset", Vector2.ZERO)
		var offset_x := _make_spin(-1000, 1000, offset.x, 90)
		var offset_y := _make_spin(-1000, 1000, offset.y, 90)
		_add_labeled_control(offset_row, "Смещение X", offset_x)
		_add_labeled_control(offset_row, "Смещение Y", offset_y)
		offset_x.value_changed.connect(func(value: float):
			var updated: Vector2 = cell.get("offset", Vector2.ZERO)
			updated.x = value
			cell.offset = updated
			_update_preview()
		)
		offset_y.value_changed.connect(func(value: float):
			var updated: Vector2 = cell.get("offset", Vector2.ZERO)
			updated.y = value
			cell.offset = updated
			_update_preview()
		)

		var separator := HSeparator.new()
		item.add_child(separator)

func _update_preview() -> void:
	if not is_instance_valid(preview_bar) or not is_instance_valid(preview_host):
		return

	var bar_size: Vector2 = Global.energy_bar_config["size"]
	bar_size.x = maxf(bar_size.x, 80.0)
	bar_size.y = maxf(bar_size.y, 30.0)
	preview_bar.size = bar_size
	preview_bar.custom_minimum_size = bar_size
	preview_style.bg_color = Global.energy_bar_config.bg_color
	preview_style.set_border_width_all(int(Global.energy_bar_config.get("border_width", 2)))
	preview_style.border_color = Global.energy_bar_config.get("border_color", Color.WHITE)

	var viewport_size := get_viewport_rect().size
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		viewport_size = Vector2(1280, 720)
	var available := preview_host.size - Vector2(20, 20)
	if available.x <= 0.0 or available.y <= 0.0:
		available = Vector2(370, 200)
	var scale_factor := minf(available.x / viewport_size.x, available.y / viewport_size.y)
	preview_bar.scale = Vector2.ONE * scale_factor
	# v81: предпросмотр показывает РЕАЛЬНОЕ положение в бою: панель прижата
	# к правому краю с отступом 16px (как панель МЕНЮ/КЛАДБИЩЕ слева).
	var battle_position := Vector2(viewport_size.x - bar_size.x - 16.0, Global.energy_bar_config.position.y)
	preview_bar.position = Vector2(10, 10) + battle_position * scale_factor

	if is_instance_valid(preview_shield_button):
		var shield_size: Vector2 = Global.energy_bar_config.get("water_shield_size", Vector2(174.0, 46.0))
		shield_size = Vector2(maxf(1.0, shield_size.x), maxf(1.0, shield_size.y))
		# v81: значок щита — СЛЕВА от панели (панель у правого края — справа значок
		# ушёл бы за границу предпросмотра и был бы обрезан).
		preview_shield_button.position = Vector2(10.0, 10.0) + (battle_position + Vector2(-shield_size.x - 16.0, 0.0)) * scale_factor
		preview_shield_button.size = shield_size * scale_factor
		preview_shield_button.custom_minimum_size = preview_shield_button.size

	for child in preview_bar.get_children():
		child.queue_free()

	var cells: Array = Global.energy_bar_config.cells
	if cells.is_empty():
		return

	var slot_width := bar_size.x / float(cells.size())
	for index in range(cells.size()):
		var cell: Dictionary = cells[index]
		var letter := Label.new()
		letter.text = cell.text
		letter.position = Vector2(slot_width * index, 0) + cell.get("offset", Vector2.ZERO)
		letter.size = Vector2(slot_width, bar_size.y)
		letter.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letter.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		letter.add_theme_font_size_override("font_size", int(cell.font_size))
		letter.add_theme_color_override("font_color", cell.full)
		letter.add_theme_color_override("font_outline_color", Color.BLACK)
		letter.add_theme_constant_override("outline_size", 4)
		_apply_cell_font(letter, cell.font_path)
		letter.mouse_filter = Control.MOUSE_FILTER_IGNORE
		preview_bar.add_child(letter)

func _apply_cell_font(label: Label, font_path: String) -> void:
	if not font_path.is_empty():
		var selected_font := Global.make_typography_font(font_path, false)
		if selected_font != null:
			label.add_theme_font_override("font", selected_font)

func _pick_font(index: int) -> void:
	var dialog := FileDialog.new()
	dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.add_filter("*.ttf, *.otf, *.ttc, *.otc, *.woff, *.woff2, *.pfb, *.pfm", "Fonts")
	dialog.size = Vector2i(700, 500)
	dialog.file_selected.connect(func(path: String):
		if index < Global.energy_bar_config.cells.size():
			var stored_path := _copy_font_to_game_data(path)
			if stored_path.is_empty():
				push_warning("Не удалось скопировать шрифт в GameData: %s" % path)
				return
			Global.energy_bar_config.cells[index].font_path = stored_path
			dialog.queue_free()
			_rebuild_cell_list()
			_update_preview()
	)
	dialog.canceled.connect(func(): dialog.queue_free())
	add_child(dialog)
	dialog.popup_centered()

func _copy_font_to_game_data(source_path: String) -> String:
	return Global.copy_file_to_game_data(source_path, "Fonts")

func _on_add_cell() -> void:
	Global.energy_bar_config.cells.append({
		"text": "?",
		"font_path": "",
		"font_size": 24,
		"full": Color.WHITE,
		"empty": Color(0.3, 0.3, 0.3),
		"offset": Vector2.ZERO
	})
	_rebuild_cell_list()
	_update_preview()

func _delete_cell(index: int) -> void:
	if Global.energy_bar_config.cells.size() <= 1:
		return
	Global.energy_bar_config.cells.remove_at(index)
	_rebuild_cell_list()
	_update_preview()

func _save_and_close() -> void:
	if Global.save_energy_config() != OK:
		return
	_saved = true
	_close()

func _close() -> void:
	if not _saved:
		Global.energy_bar_config = _original_config.duplicate(true)
		Global.energy_bar_config_changed.emit()
	closed.emit()
	queue_free()

func _make_panel() -> Panel:
	var panel := Panel.new()
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL_COLOR
	style.set_corner_radius_all(10)
	style.set_border_width_all(2)
	style.border_color = PANEL_BORDER
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _make_label(value: String) -> Label:
	var label := Label.new()
	label.text = value
	return label

func _make_spin(minimum: float, maximum: float, value: float, width: float = 78.0) -> SpinBox:
	var spin := SpinBox.new()
	spin.min_value = minimum
	spin.max_value = maximum
	spin.step = 1
	spin.value = value
	spin.custom_minimum_size.x = width
	return spin

func _make_color_picker(value: Color, hint: String) -> ColorPickerButton:
	var picker := ColorPickerButton.new()
	picker.color = value
	picker.custom_minimum_size = Vector2(38, 30)
	picker.tooltip_text = hint
	return picker

func _add_labeled_control(parent: Control, label_text: String, control: Control) -> void:
	var group := HBoxContainer.new()
	group.add_child(_make_label(label_text))
	group.add_child(control)
	parent.add_child(group)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_close()
		get_viewport().set_input_as_handled()
