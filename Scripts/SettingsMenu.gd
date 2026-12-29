# v105: исправлена ошибка загрузки настроек «The variable type is being inferred from a Variant value (Warning treated as error)» (SettingsMenu.gd:192): weakref() в Godot возвращает Variant — тип переменной cb_weak задан ЯВНО (WeakRef).
# v83: галочка «СКРЫВАТЬ КАРТИНКИ КАРТ» (Ctrl+Shift+B) — включает/выключает SVG-заглушки (божья коровка/ромашка) вместо обложек; при срабатывании горячей клавиши из другого экрана открытая галочка обновляется сразу.
# v80: окно настроек — ТОЛЬКО экранная тема (UiStyle.make_theme + ThemeManager.panel_style, apply() возвращён): tm_dialog_root снят, цвет диалоговых окон и их инверсия на меню настроек не влияют; подтверждения сброса и окна сообщений остаются диалоговыми окнами.
# v79: подтверждения сброса прогресса и окна сообщений оформлены по теме (ThemeManager.make_dialog_theme — с учётом инверсии диалогов); окно настроек помечено tm_dialog_root и больше не перекрашивается экранной темой — переключение «инвертированные диалоги» не ломает цвета и возвращается обратно.
# v78: кнопка «СБРОСИТЬ ПРОГРЕСС КАМПАНИЙ» в настройках (с подтверждением) — все миссии снова запираются.
# v73: аудит — удалён мёртвый _confirm_reset_progress.
# v67: НОВЫЙ ПЕРЕКЛЮЧАТЕЛЬ «ЭФФЕКТ СМЕРТИ (КРОВЬ)» — кровь на погибших картах игрока (assets/Pics/Cards/Blood.png) включается/выключается (Global.death_blood_enabled);
# v61: окно настроек — диалоговая тема; ОДНА КНОПКА «ДИАЛОГИ: СТАНДАРТНЫЕ/ИНВЕРТИРОВАННЫЕ» (ThemeManager.set_dialogs_inverted);
# v59: ключи локализации — ЛАТИНСКИЕ snake_case (весь текст настроек); v56: редактор СТАНДАРТНЫХ схем переехал в РЕДАКТОР КАРТ (выберите схему, отредактируйте цвета, «СОХРАНИТЬ КАК СХЕМУ» без имени — автосохранение в саму схему); v52: стандартный вид панелей называется «КОМБО».
extends Control

signal closed

const UiStyle := preload("res://Scripts/UiStyle.gd")

var _wheel_lock_controls: Array[Control] = []
var _background_rect: ColorRect
var _card_typography_path_inputs: Dictionary = {}
var _card_font_dialog: FileDialog
var _font_path_target: LineEdit

func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		theme = UiStyle.make_theme()

		var bg = ColorRect.new()
		bg.name = "SettingsMenuBackground"
		# v28: цвет подложки задаёт _refresh_settings_theme в ОБЕ стороны
		# темы. «tm_keep_color» запрещает общему перекрасчику делать подложку
		# непрозрачной (раньше в светлой теме она оставалась тёмной/чёрной).
		bg.set_meta("tm_keep_color", true)
		bg.color = _settings_backdrop_color()
		_background_rect = bg
		bg.z_index = -10
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(bg)

		var center = Control.new()
		center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(center)

		var panel = Panel.new()
		panel.name = "SettingsMenuPanel"
		var viewport_size := get_viewport_rect().size
		var panel_size := Vector2(maxf(260.0, minf(760.0, viewport_size.x - 24.0)), maxf(240.0, minf(viewport_size.y * 0.94, viewport_size.y - 24.0)))
		panel.custom_minimum_size = panel_size
		panel.size = panel_size
		panel.position = (viewport_size - panel.size) * 0.5
		get_viewport().size_changed.connect(func():
				if is_instance_valid(panel):
						var s := get_viewport_rect().size
						var panel_size_after_resize := Vector2(maxf(260.0, minf(760.0, s.x - 24.0)), maxf(240.0, minf(s.y * 0.94, s.y - 24.0)))
						panel.custom_minimum_size = panel_size_after_resize
						panel.size = panel_size_after_resize
						panel.position = (s - panel.size) * 0.5
		)
		# v80: окно настроек — ТОЛЬКО экранная тема (UiStyle.make_theme):
		# цвет диалоговых окон и их инверсия на меню настроек не влияют.
		panel.theme = UiStyle.make_theme()
		var settings_panel_style := ThemeManager.panel_style(20)
		panel.add_theme_stylebox_override("panel", settings_panel_style)
		center.add_child(panel)

		# Скролл на случай, если элементов станет слишком много
		var scroll = ScrollContainer.new()
		scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		panel.add_child(scroll)

		var margin = MarginContainer.new()
		margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
		margin.add_theme_constant_override("margin_left", 16)
		margin.add_theme_constant_override("margin_top", 16)
		margin.add_theme_constant_override("margin_right", 16)
		margin.add_theme_constant_override("margin_bottom", 16)
		scroll.add_child(margin)

		var vb = VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.size_flags_vertical = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 12)
		margin.add_child(vb)

		var title = Label.new()
		title.name = "SettingsMenuTitle"
		title.text = LocX.t("settings_title")
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		UiStyle.style_heading(title, 26)
		vb.add_child(title)
		title.set_meta("ui_element_id", "settings_menu.title")

		# --- РАЗРЕШЕНИЕ ---
		var res_lbl = Label.new()
		res_lbl.text = LocX.t("settings_res")
		res_lbl.add_theme_font_size_override("font_size", 18)
		vb.add_child(res_lbl)

		# v50: СЕТКА РАЗРЕШЕНИЙ с сохранением пропорций экрана (все варианты 16:9):
		# 960x540, 1280x720, 1366x768, 1600x900, 1920x1080, 2560x1440 и 3840x2160.
		var res_flow = HFlowContainer.new()
		res_flow.add_theme_constant_override("h_separation", 8)
		res_flow.add_theme_constant_override("v_separation", 8)
		res_flow.alignment = FlowContainer.ALIGNMENT_CENTER
		vb.add_child(res_flow)

		var resolution_options: Array[Vector2i] = [
				Vector2i(960, 540), Vector2i(1280, 720), Vector2i(1366, 768),
				Vector2i(1600, 900), Vector2i(1920, 1080), Vector2i(2560, 1440), Vector2i(3840, 2160),
		]
		for resolution_option in resolution_options:
				var resolution_value := resolution_option
				var res_button := Button.new()
				res_button.text = "%d x %d" % [resolution_value.x, resolution_value.y]
				res_button.custom_minimum_size = Vector2(150, 44)
				res_button.pressed.connect(func(): AudioManager.play_sfx("click"); _set_resolution(resolution_value))
				res_flow.add_child(res_button)
				if resolution_value == Vector2i(1280, 720):
								res_button.set_meta("ui_element_id", "settings_menu.button.hd")
				elif resolution_value == Vector2i(1920, 1080):
								res_button.set_meta("ui_element_id", "settings_menu.button.fhd")

		# --- РЕЖИМ ЭКРАНА ---
		var mode_lbl = Label.new()
		mode_lbl.text = LocX.t("settings_mode")
		mode_lbl.add_theme_font_size_override("font_size", 18)
		vb.add_child(mode_lbl)

		var mode_btn = Button.new()
		mode_btn.name = "DisplayModeButton"
		mode_btn.custom_minimum_size = Vector2(0, 44)
		mode_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mode_btn.pressed.connect(_toggle_display_mode)
		_update_mode_btn_text(mode_btn)
		vb.add_child(mode_btn)
		mode_btn.set_meta("ui_element_id", "settings_menu.button.display_mode")

		# --- ПРОГНОЗ БОЕВЫХ ЗНАЧЕНИЙ ---
		var forecast_cb := CheckBox.new()
		forecast_cb.name = "ForecastEnabledByDefault"
		forecast_cb.text = LocX.t("show_damage_forecast_by_default")
		forecast_cb.button_pressed = Global.forecast_enabled_by_default
		forecast_cb.add_theme_font_size_override("font_size", 16)
		forecast_cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		forecast_cb.custom_minimum_size = Vector2(0.0, 42.0)
		forecast_cb.toggled.connect(func(enabled: bool):
				Global.set_forecast_enabled_by_default(enabled)
				AudioManager.play_sfx("click")
		)
		vb.add_child(forecast_cb)
		forecast_cb.set_meta("ui_element_id", "settings_menu.checkbox.forecast_default")

		# --- ЭФФЕКТ СМЕРТИ (КРОВЬ) на погибших картах игрока (v67) ---
		var death_blood_cb := CheckBox.new()
		death_blood_cb.name = "DeathBloodEffect"
		death_blood_cb.text = LocX.t("death_blood_effect")
		death_blood_cb.button_pressed = Global.death_blood_enabled
		death_blood_cb.add_theme_font_size_override("font_size", 16)
		death_blood_cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		death_blood_cb.custom_minimum_size = Vector2(0.0, 42.0)
		death_blood_cb.toggled.connect(func(enabled: bool):
				Global.set_death_blood_enabled(enabled)
				AudioManager.play_sfx("click")
		)
		vb.add_child(death_blood_cb)
		death_blood_cb.set_meta("ui_element_id", "settings_menu.checkbox.death_blood")

		# --- v83: СКРЫТИЕ КАРТИНОК КАРТ (Ctrl+Shift+B) ---
		var hide_card_art_cb := CheckBox.new()
		hide_card_art_cb.name = "HideCardArtCheckbox"
		hide_card_art_cb.text = LocX.t("hide_card_images")
		hide_card_art_cb.tooltip_text = LocX.t("hide_card_images_hint")
		hide_card_art_cb.button_pressed = Global.card_art_hidden
		hide_card_art_cb.add_theme_font_size_override("font_size", 16)
		hide_card_art_cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hide_card_art_cb.custom_minimum_size = Vector2(0.0, 42.0)
		hide_card_art_cb.toggled.connect(func(enabled: bool):
			Global.set_card_art_hidden(enabled)
			AudioManager.play_sfx("click")
		)
		vb.add_child(hide_card_art_cb)
		hide_card_art_cb.set_meta("ui_element_id", "settings_menu.checkbox.hide_card_art")
		# Горячая клавиша Ctrl+Shift+B меняет настройку и из других экранов —
		# открытая галочка настроек обновляется сразу.
		# v104: связь через WEAKREF: после закрытия меню настроек чекбокс
		# освобождается, и вызов лямбды при каждом Ctrl+Shift+B печатал
		# ошибку «Lambda capture at index 0 was freed» (Global.gd:723).
		# Слабая ссылка объект не держит — ошибка исчезает.
		var cb_weak: WeakRef = weakref(hide_card_art_cb)
		Global.card_art_hidden_changed.connect(func() -> void:
			var cb_object: Object = cb_weak.get_ref()
			if cb_object is CheckBox:
				(cb_object as CheckBox).set_pressed_no_signal(Global.card_art_hidden)
		)

		# --- ТЕМА ИНТЕРФЕЙСА (v24): светлая/тёмная ---
		var theme_lbl := Label.new()
		theme_lbl.text = LocX.t("interface_theme")
		theme_lbl.add_theme_font_size_override("font_size", 18)
		vb.add_child(theme_lbl)
		# v33: кнопка смены темы ОДНА — просто меняет название
		# («ТЕМА: СВЕТЛАЯ» <-> «ТЕМА: ТЁМНАЯ») и переключает тему.
		var theme_toggle_btn := Button.new()
		theme_toggle_btn.name = "ThemeToggleButton"
		theme_toggle_btn.custom_minimum_size = Vector2(0, 44)
		theme_toggle_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_child(theme_toggle_btn)
		var _apply_theme_toggle_text := func() -> void:
				theme_toggle_btn.text = LocX.t("theme_light") if ThemeManager.is_light else LocX.t("theme_dark")
		theme_toggle_btn.pressed.connect(func():
				AudioManager.play_sfx("click")
				ThemeManager.set_light(not ThemeManager.is_light)
				_apply_theme_toggle_text.call()
				# v29: перекрашиваем окно настроек СРАЗУ, не дожидаясь отложенного
				# вызова — фон больше не остаётся тёмным после переключения.
				_refresh_settings_theme()
		)
		_apply_theme_toggle_text.call()

		# --- v61: ИНВЕРСИЯ ДИАЛОГОВЫХ ОКОН — ОДНА КНОПКА ---
		# «ДИАЛОГИ: СТАНДАРТНЫЕ» <-> «ДИАЛОГИ: ИНВЕРТИРОВАННЫЕ». При инверсии
		# диалоговые окна (меню паузы, настройки, реплики, всплывающие меню,
		# подсказки) показываются в противоположной палитре.
		var dialogs_toggle_btn := Button.new()
		dialogs_toggle_btn.name = "DialogsToggleButton"
		dialogs_toggle_btn.custom_minimum_size = Vector2(0, 44)
		dialogs_toggle_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_child(dialogs_toggle_btn)
		var _apply_dialogs_toggle_text := func() -> void:
				dialogs_toggle_btn.text = LocX.t("dialogs_mode_inverted") if ThemeManager.dialogs_inverted else LocX.t("dialogs_mode_standard")
		dialogs_toggle_btn.pressed.connect(func():
				AudioManager.play_sfx("click")
				ThemeManager.set_dialogs_inverted(not ThemeManager.dialogs_inverted)
				_apply_dialogs_toggle_text.call()
				# Перекрашиваем окно настроек сразу — окно живёт в диалоговой палитре.
				_refresh_settings_theme()
		)
		_apply_dialogs_toggle_text.call()

		# --- ЦВЕТОВЫЕ СХЕМЫ КАРТ (v29) ---
		var scheme_lbl := Label.new()
		scheme_lbl.text = LocX.t("card_color_schemes")
		scheme_lbl.add_theme_font_size_override("font_size", 18)
		vb.add_child(scheme_lbl)
		var scheme_note := Label.new()
		scheme_note.text = LocX.t("frames_and_badge_styling_for_all_cards_card_look_updates_when_sc")
		scheme_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		UiStyle.style_muted(scheme_note, 12)
		vb.add_child(scheme_note)
		var scheme_row := HFlowContainer.new()
		scheme_row.add_theme_constant_override("h_separation", 8)
		scheme_row.add_theme_constant_override("v_separation", 8)
		vb.add_child(scheme_row)
		for variant_id in UiStyle.card_design_variant_order():
				var current_variant_id := str(variant_id)
				var variant_name := str(UiStyle.get_card_design_variant(current_variant_id).get("name", current_variant_id))
				var scheme_button := Button.new()
				scheme_button.text = LocX.t(variant_name)
				scheme_button.custom_minimum_size = Vector2(168, 40)
				scheme_button.focus_mode = Control.FOCUS_NONE
				scheme_button.set_meta("design_variant", current_variant_id)
				scheme_button.pressed.connect(func():
						AudioManager.play_sfx("click")
						Global.set_card_design_variant(current_variant_id)
						# v36: всплывающее окно при смене цветовой схемы убрано —
						# выбранная кнопка просто подсвечивается.
						_refresh_scheme_buttons(scheme_row)
				)
		_refresh_scheme_buttons(scheme_row)
		# v56: редактор СТАНДАРТНЫХ схем теперь живёт В РЕДАКТОРЕ КАРТ:
		# страница «ЦВЕТА ОФОРМЛЕНИЯ КАРТЫ» — выберите стандартную схему,
		# отредактируйте цвета и нажмите «СОХРАНИТЬ КАК СХЕМУ» без имени:
		# правка сохранится в саму схему автоматически.

		# --- ПАНЕЛИ АТАКИ И ЗАЩИТЫ (v29) ---
		var badges_lbl := Label.new()
		badges_lbl.text = LocX.t("attack_and_defense_panels")
		badges_lbl.add_theme_font_size_override("font_size", 18)
		vb.add_child(badges_lbl)
		# v33: ОДНА кнопка вида панелей — прокручивает цикл
		# «комбо -> круглые -> квадратные» и меняет название (v52: круг — по умолчанию).
		var badges_btn := Button.new()
		badges_btn.name = "StatBadgesModeButton"
		badges_btn.add_theme_font_size_override("font_size", 18)
		badges_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		badges_btn.custom_minimum_size = Vector2(0, 44)
		var _badges_mode_name := func(mode: int) -> String:
				match mode:
						1:
								return LocX.t("panels_round")
						2:
								return LocX.t("panels_square")
						_:
								return LocX.t("panels_combo")  # v52: прежнее «СТАНДАРТНЫЕ»
		badges_btn.text = _badges_mode_name.call(Global.get_card_stat_badges_mode())
		badges_btn.pressed.connect(func():
				AudioManager.play_sfx("click")
				var next_mode := (Global.get_card_stat_badges_mode() + 1) % 3
				Global.set_card_stat_badges_mode(next_mode)
				# v37: всплывающее окно при смене оформления панелей УБРАНО —
				# кнопка просто меняет название на следующий вид панелей.
				badges_btn.text = _badges_mode_name.call(next_mode)
		)
		vb.add_child(badges_btn)

		_build_card_typography_section(vb)

		# Меню разработчика: ручное изменение текущего золота игрока.
		var developer_separator := HSeparator.new()
		vb.add_child(developer_separator)
		var developer_title := Label.new()
		developer_title.text = LocX.t("developer_menu")
		developer_title.add_theme_font_size_override("font_size", 18)
		developer_title.add_theme_color_override("font_color", UiStyle.COLOR_MUTED)
		vb.add_child(developer_title)
		var bbucks_row := HBoxContainer.new()
		bbucks_row.add_theme_constant_override("separation", 10)
		vb.add_child(bbucks_row)
		var bbucks_icon := UiStyle.make_bbucks_icon(UiStyle.CURRENCY_ICON_SIZE)
		bbucks_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		bbucks_row.add_child(bbucks_icon)
		var bbucks_label := Label.new()
		bbucks_label.text = LocX.t("player_b_bucks")
		bbucks_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		bbucks_row.add_child(bbucks_label)
		var bbucks_spin := SpinBox.new()
		bbucks_spin.min_value = 0
		bbucks_spin.max_value = 999999
		bbucks_spin.step = 1
		bbucks_spin.value = Global.player_bbucks
		bbucks_spin.custom_minimum_size = Vector2(150, 38)
		bbucks_row.add_child(bbucks_spin)
		var bbucks_apply := Button.new()
		bbucks_apply.text = LocX.t("apply")
		bbucks_apply.pressed.connect(func():
				Global.set_player_bbucks(int(bbucks_spin.value))
				AudioManager.play_sfx("click")
		)
		bbucks_row.add_child(bbucks_apply)
		_wheel_lock_controls.append(bbucks_spin)

		var silver_row := HBoxContainer.new()
		silver_row.add_theme_constant_override("separation", 10)
		vb.add_child(silver_row)
		var silver_label := Label.new()
		silver_label.text = LocX.t("player_silver")
		silver_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		silver_row.add_child(silver_label)
		var silver_spin := SpinBox.new()
		silver_spin.min_value = 0
		silver_spin.max_value = 999999
		silver_spin.step = 1
		silver_spin.value = Global.player_silver
		silver_spin.custom_minimum_size = Vector2(150, 38)
		silver_row.add_child(silver_spin)
		var silver_apply := Button.new()
		silver_apply.text = LocX.t("apply")
		silver_apply.pressed.connect(func():
				Global.set_player_silver(int(silver_spin.value))
				AudioManager.play_sfx("click")
		)
		silver_row.add_child(silver_apply)
		_wheel_lock_controls.append(silver_spin)

		var gold_row := HBoxContainer.new()
		gold_row.add_theme_constant_override("separation", 10)
		vb.add_child(gold_row)
		var gold_label := Label.new()
		gold_label.text = LocX.t("player_gold_currency_of_gold_cards")
		gold_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		gold_row.add_child(gold_label)
		var gold_spin := SpinBox.new()
		gold_spin.min_value = 0
		gold_spin.max_value = 999999
		gold_spin.step = 1
		gold_spin.value = Global.player_gold
		gold_spin.custom_minimum_size = Vector2(150, 38)
		gold_row.add_child(gold_spin)
		var gold_apply := Button.new()
		gold_apply.text = LocX.t("apply")
		gold_apply.pressed.connect(func():
				Global.set_player_gold(int(gold_spin.value))
				AudioManager.play_sfx("click")
		)
		gold_row.add_child(gold_apply)
		_wheel_lock_controls.append(gold_spin)

		# Тестовое управление количеством материи (перенесено из главного меню).
		var material_row := HBoxContainer.new()
		material_row.add_theme_constant_override("separation", 10)
		vb.add_child(material_row)
		var material_label := Label.new()
		material_label.text = LocX.t("player_matter")
		material_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		material_row.add_child(material_label)
		var material_spin := SpinBox.new()
		material_spin.min_value = 0
		material_spin.max_value = 999999999
		material_spin.step = 1
		material_spin.value = Global.player_material
		material_spin.custom_minimum_size = Vector2(150, 38)
		material_row.add_child(material_spin)
		var material_apply := Button.new()
		material_apply.text = LocX.t("apply")
		material_apply.pressed.connect(func():
				Global.set_player_material(int(material_spin.value))
				AudioManager.play_sfx("click")
		)
		material_row.add_child(material_apply)
		_wheel_lock_controls.append(material_spin)

		# Размер системного курсора, применяется сразу и сохраняется между запусками.
		var cursor_size_label := Label.new()
		cursor_size_label.text = LocX.t("cursor_size_d") % roundi(Global.cursor_scale * 100.0)
		cursor_size_label.add_theme_font_size_override("font_size", 16)
		vb.add_child(cursor_size_label)
		var cursor_size_slider := HSlider.new()
		cursor_size_slider.name = "CursorSizeSlider"
		cursor_size_slider.min_value = 0.05
		cursor_size_slider.max_value = 1.20
		cursor_size_slider.step = 0.01
		cursor_size_slider.value = Global.cursor_scale
		cursor_size_slider.custom_minimum_size = Vector2(0, 28)
		cursor_size_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cursor_size_slider.value_changed.connect(func(value: float):
				Global.set_cursor_scale(value)
				cursor_size_label.text = LocX.t("cursor_size_d") % roundi(value * 100.0)
		)
		vb.add_child(cursor_size_slider)
		_wheel_lock_controls.append(cursor_size_slider)
		cursor_size_slider.set_meta("ui_element_id", "settings_menu.slider.cursor_size")

		# Смещение изображения курсора относительно фактической точки мыши.
		var cursor_offset_x_label := Label.new()
		cursor_offset_x_label.text = LocX.t("cursor_x_offset_d_px") % roundi(Global.cursor_visual_offset.x)
		cursor_offset_x_label.add_theme_font_size_override("font_size", 16)
		vb.add_child(cursor_offset_x_label)
		var cursor_offset_x_slider := HSlider.new()
		cursor_offset_x_slider.name = "CursorOffsetXSlider"
		cursor_offset_x_slider.min_value = -60.0
		cursor_offset_x_slider.max_value = 60.0
		cursor_offset_x_slider.step = 1.0
		cursor_offset_x_slider.value = Global.cursor_visual_offset.x
		cursor_offset_x_slider.custom_minimum_size = Vector2(0, 28)
		cursor_offset_x_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cursor_offset_x_slider.value_changed.connect(func(value: float):
				Global.set_cursor_visual_offset(Vector2(value, Global.cursor_visual_offset.y))
				cursor_offset_x_label.text = LocX.t("cursor_x_offset_d_px") % roundi(value)
		)
		vb.add_child(cursor_offset_x_slider)
		_wheel_lock_controls.append(cursor_offset_x_slider)
		cursor_offset_x_slider.set_meta("ui_element_id", "settings_menu.slider.cursor_offset_x")

		var cursor_offset_y_label := Label.new()
		cursor_offset_y_label.text = LocX.t("cursor_y_offset_d_px") % roundi(Global.cursor_visual_offset.y)
		cursor_offset_y_label.add_theme_font_size_override("font_size", 16)
		vb.add_child(cursor_offset_y_label)
		var cursor_offset_y_slider := HSlider.new()
		cursor_offset_y_slider.name = "CursorOffsetYSlider"
		cursor_offset_y_slider.min_value = -60.0
		cursor_offset_y_slider.max_value = 60.0
		cursor_offset_y_slider.step = 1.0
		cursor_offset_y_slider.value = Global.cursor_visual_offset.y
		cursor_offset_y_slider.custom_minimum_size = Vector2(0, 28)
		cursor_offset_y_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cursor_offset_y_slider.value_changed.connect(func(value: float):
				Global.set_cursor_visual_offset(Vector2(Global.cursor_visual_offset.x, value))
				cursor_offset_y_label.text = LocX.t("cursor_y_offset_d_px") % roundi(value)
		)
		vb.add_child(cursor_offset_y_slider)
		_wheel_lock_controls.append(cursor_offset_y_slider)
		cursor_offset_y_slider.set_meta("ui_element_id", "settings_menu.slider.cursor_offset_y")

		# --- РЕДАКТОР ШКАЛЫ ЭНЕРГИИ ---
		var energy_sep = HSeparator.new()
		vb.add_child(energy_sep)

		var energy_btn = Button.new()
		energy_btn.text = LocX.t("configure_the_energy_bar")
		energy_btn.custom_minimum_size = Vector2(0, 46)
		energy_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		energy_btn.add_theme_font_size_override("font_size", 20)
		energy_btn.add_theme_color_override("font_color", Color.WHITE)
		energy_btn.pressed.connect(func():
				AudioManager.play_sfx("click")
				var editor_script: Script = load("res://Scripts/EnergyBarEditor.gd") as Script
				if editor_script == null:
						push_error("Не удалось загрузить EnergyBarEditor.gd")
						return
				var energy_editor: Control = editor_script.new() as Control
				if energy_editor == null:
						push_error("EnergyBarEditor.gd должен наследоваться от Control")
						return
				get_parent().add_child(energy_editor)
				energy_editor.closed.connect(energy_editor.queue_free)
		)
		vb.add_child(energy_btn)
		energy_btn.set_meta("ui_element_id", "settings_menu.button.energy_editor")

		var menu_appearance_btn := Button.new()
		# Из всех настроек интерфейса остались только фоновые рисунки экранов.
		menu_appearance_btn.text = LocX.t("screen_background_images")
		menu_appearance_btn.custom_minimum_size = Vector2(0, 46)
		menu_appearance_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		menu_appearance_btn.add_theme_font_size_override("font_size", 19)
		menu_appearance_btn.pressed.connect(_open_menu_appearance_editor)
		vb.add_child(menu_appearance_btn)

		# Все новые карты и объединённая коллекция хранятся рядом с игрой.
		var storage_separator := HSeparator.new()
		vb.add_child(storage_separator)
		var storage_heading := Label.new()
		storage_heading.text = LocX.t("single_card_storage")
		storage_heading.add_theme_font_size_override("font_size", 18)
		storage_heading.add_theme_color_override("font_color", Color(0.88, 0.88, 0.88))
		vb.add_child(storage_heading)
		var storage_path_label := Label.new()
		storage_path_label.text = LocX.t("all_cards_are_stored_in_one_folder_automatically") + Global.get_game_data_path("Cards")
		storage_path_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		storage_path_label.add_theme_font_size_override("font_size", 12)
		vb.add_child(storage_path_label)
		var balance_btn := Button.new()
		balance_btn.text = LocX.t("game_balance_editor")
		balance_btn.custom_minimum_size = Vector2(0, 46)
		balance_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		balance_btn.pressed.connect(_open_game_balance_editor)
		vb.add_child(balance_btn)
		balance_btn.set_meta("ui_element_id", "settings_menu.button.game_balance")

		var reset_progress_btn := Button.new()
		reset_progress_btn.text = LocX.t("reset_all_game_progress")
		reset_progress_btn.custom_minimum_size = Vector2(0, 46)
		reset_progress_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		reset_progress_btn.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
		reset_progress_btn.pressed.connect(_confirm_reset_entire_progress)
		vb.add_child(reset_progress_btn)
		reset_progress_btn.set_meta("ui_element_id", "settings_menu.button.reset_entire_progress")
		# v78: сброс прогресса КАМПАНИЙ (всех) — отдельной кнопкой рядом
		# с полным сбросом игры.
		var reset_campaign_btn := Button.new()
		reset_campaign_btn.text = LocX.t("reset_campaigns_progress")
		reset_campaign_btn.custom_minimum_size = Vector2(0, 46)
		reset_campaign_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		reset_campaign_btn.add_theme_color_override("font_color", Color(0.8, 0.8, 0.8))
		reset_campaign_btn.pressed.connect(_confirm_reset_campaign_progress)
		vb.add_child(reset_campaign_btn)
		reset_campaign_btn.set_meta("ui_element_id", "settings_menu.button.reset_campaign_progress")

		# --- ЗВУК ---
		var audio_sep = HSeparator.new()
		vb.add_child(audio_sep)

		var music_lbl = Label.new()
		music_lbl.text = LocX.t("music_volume")
		music_lbl.add_theme_font_size_override("font_size", 20)
		vb.add_child(music_lbl)

		var music_slider = HSlider.new()
		music_slider.min_value = 0.0
		music_slider.max_value = 1.0
		music_slider.step = 0.05
		music_slider.value = AudioManager.music_volume
		music_slider.custom_minimum_size = Vector2(0, 28)
		music_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		music_slider.value_changed.connect(func(val): AudioManager.set_music_volume(val))
		vb.add_child(music_slider)
		_wheel_lock_controls.append(music_slider)

		var sfx_lbl = Label.new()
		sfx_lbl.text = LocX.t("sfx_volume")
		sfx_lbl.add_theme_font_size_override("font_size", 20)
		vb.add_child(sfx_lbl)

		var sfx_slider = HSlider.new()
		sfx_slider.min_value = 0.0
		sfx_slider.max_value = 1.0
		sfx_slider.step = 0.05
		sfx_slider.value = AudioManager.sfx_volume
		sfx_slider.custom_minimum_size = Vector2(0, 28)
		sfx_slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		sfx_slider.value_changed.connect(func(val): AudioManager.set_sfx_volume(val))
		vb.add_child(sfx_slider)
		_wheel_lock_controls.append(sfx_slider)

		var mute_cb = CheckBox.new()
		mute_cb.text = LocX.t("mute_sound_mute")
		mute_cb.button_pressed = AudioManager.is_muted
		mute_cb.add_theme_font_size_override("font_size", 20)
		mute_cb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		mute_cb.toggled.connect(func(val): 
				AudioManager.set_mute(val)
				AudioManager.play_sfx("click")
		)
		vb.add_child(mute_cb)

		# --- НАЗАД ---
		var spacer = Control.new()
		spacer.custom_minimum_size = Vector2(0, 10)
		vb.add_child(spacer)

		var back_btn = Button.new()
		back_btn.text = LocX.t("settings_back")
		back_btn.custom_minimum_size = Vector2(0, 48)
		back_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		back_btn.add_theme_font_size_override("font_size", 24)
		back_btn.pressed.connect(func(): AudioManager.play_sfx("click"); _close())
		vb.add_child(back_btn)
		back_btn.set_meta("ui_element_id", "settings_menu.button.back")
		_card_font_dialog = FileDialog.new()
		_card_font_dialog.title = LocX.t("choose_a_font_file")
		_card_font_dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		_card_font_dialog.access = FileDialog.ACCESS_FILESYSTEM
		_card_font_dialog.add_filter(LocX.t("ttf_otf_ttc_otc_woff_woff2_pfb_pfm_fonts"))
		_card_font_dialog.file_selected.connect(_on_card_font_file_selected)
		add_child(_card_font_dialog)

		bg.set_meta("ui_element_id", "settings_menu.background")
		center.set_meta("ui_element_id", "settings_menu.group")
		panel.set_meta("ui_element_id", "settings_menu.panel")
		scroll.set_meta("ui_element_id", "settings_menu.content")
		# v32: подложка НЕ регистрируется как фон экрана — старые
		# сохранённые «фоновые картинки» настроек больше не могут
		# закрыть светлую вуаль тёмным слоем.
		Global.register_ui_screen(self, "settings_menu")

		# v24: тема интерфейса применяется к окну настроек и обновляется при смене.
		ThemeManager.register_refresh(_refresh_settings_theme)
		_refresh_settings_theme()

func _refresh_settings_theme() -> void:
		# v80: окно настроек снова перекрашивается ЭКРАННОЙ темой
		# (UiStyle.make_theme) и общим перекрасчиком ThemeManager.apply —
		# цвет диалоговых окон и «инвертированные диалоги» на него не влияют.
		theme = UiStyle.make_theme()
		ThemeManager.apply(self)
		# v28: подложка окна настроек следует теме: светлая — светлая
		# полупрозрачная, тёмная — тёмная (раньше оставалась чёрной).
		if is_instance_valid(_background_rect):
				_background_rect.color = _settings_backdrop_color()

func _settings_backdrop_color() -> Color:
		# v31: единый цвет затемнения из ThemeManager — светлая вуаль в
		# светлой теме, тёмная в тёмной; чёрной подложки не осталось.
		return ThemeManager.backdrop_color(0.96)

func _notification(what: int) -> void:
		# v31: при КАЖДОМ показе настроек тема применяется к окну заново.
		if what == NOTIFICATION_VISIBILITY_CHANGED and is_visible_in_tree():
				_refresh_settings_theme()

func _build_card_typography_section(parent: VBoxContainer) -> void:
		var separator := HSeparator.new()
		parent.add_child(separator)
		var heading := Label.new()
		heading.text = LocX.t("global_card_fonts")
		heading.add_theme_font_size_override("font_size", 18)
		heading.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
		parent.add_child(heading)
		var note := Label.new()
		note.text = LocX.t("separate_settings_for_title_perks_and_date_individual_exceptions")
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.add_theme_font_size_override("font_size", 12)
		parent.add_child(note)
		# v20: включение/выключение глобальных шрифтов карт. Когда выключено —
		# карты рисуются штатными шрифтами проекта, заданные пути игнорируются.
		var enabled_row := HBoxContainer.new()
		parent.add_child(enabled_row)
		var enabled_check := CheckBox.new()
		enabled_check.text = LocX.t("use_shared_fonts_for_cards")
		enabled_check.button_pressed = Global.card_typography_enabled
		enabled_check.toggled.connect(_on_card_typography_enabled_toggled)
		enabled_row.add_child(enabled_check)
		for element_id in ["title", "traits", "date"]:
				var current_element_id := str(element_id)
				var config: Dictionary = Global.card_typography.get(current_element_id, {}).duplicate(true)
				var element_title := str({"title": LocX.t("title"), "traits": LocX.t("perks_3"), "date": LocX.t("date")}.get(current_element_id, current_element_id))
				var caption := Label.new()
				caption.text = element_title
				caption.add_theme_font_size_override("font_size", 14)
				parent.add_child(caption)
				var path_row := HBoxContainer.new()
				path_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var path_input := LineEdit.new()
				path_input.placeholder_text = LocX.t("font_path_empty_default_font")
				path_input.text = str(config.get("font_path", ""))
				path_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				path_input.focus_exited.connect(_on_card_typography_path_focus_exited.bind(path_input))
				_card_typography_path_inputs[current_element_id] = path_input
				var browse_button := Button.new()
				browse_button.text = LocX.t("specify")
				browse_button.custom_minimum_size.x = 82
				browse_button.pressed.connect(_on_card_font_browse_pressed.bind(path_input))
				path_row.add_child(browse_button)
				path_row.add_child(path_input)
				parent.add_child(path_row)

				var options := HBoxContainer.new()
				options.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var size_label := Label.new()
				size_label.text = LocX.t("size")
				options.add_child(size_label)
				var size_spin := SpinBox.new()
				size_spin.min_value = 6
				size_spin.max_value = 48
				size_spin.step = 1
				size_spin.value = int(config.get("font_size", 14))
				size_spin.custom_minimum_size.x = 90
				size_spin.value_changed.connect(_on_card_typography_size_changed.bind(current_element_id))
				options.add_child(size_spin)
				var bold_check := CheckBox.new()
				bold_check.text = LocX.t("bold")
				bold_check.button_pressed = bool(config.get("bold", false))
				bold_check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				bold_check.toggled.connect(_on_card_typography_bold_toggled.bind(current_element_id))
				options.add_child(bold_check)
				parent.add_child(options)

func _on_card_typography_enabled_toggled(pressed: bool) -> void:
		# v20: кнопка включения/выключения общих шрифтов карт.
		Global.set_card_typography_enabled(pressed)
		_show_settings_message(LocX.t("shared_card_fonts_s_card_look_refreshes_when_screens_are_rebuilt") % (LocX.t("enabled") if pressed else LocX.t("disabled")))

func _on_card_typography_path_focus_exited(path_input: LineEdit) -> void:
		if not is_instance_valid(path_input):
				return
		var element_id := ""
		for key in _card_typography_path_inputs:
				if _card_typography_path_inputs[key] == path_input:
						element_id = str(key)
						break
		if not element_id.is_empty():
				_set_card_typography_value(element_id, "font_path", path_input.text.strip_edges())

func _on_card_font_browse_pressed(path_input: LineEdit) -> void:
		if not is_instance_valid(path_input) or not is_instance_valid(_card_font_dialog):
				return
		_font_path_target = path_input
		_card_font_dialog.popup_centered_ratio(0.75)

func _on_card_typography_size_changed(value: float, element_id: String) -> void:
		_set_card_typography_value(element_id, "font_size", int(value))

func _on_card_typography_bold_toggled(value: bool, element_id: String) -> void:
		_set_card_typography_value(element_id, "bold", value)

func _set_card_typography_value(element_id: String, key: String, value: Variant) -> void:
		var config: Dictionary = Global.card_typography.get(element_id, {}).duplicate(true)
		config[key] = value
		Global.card_typography[element_id] = config
		Global.save_card_typography()

func _on_card_font_file_selected(path: String) -> void:
		if not is_instance_valid(_font_path_target):
				return
		var stored_path := Global.copy_file_to_game_data(path, "Fonts")
		if stored_path.is_empty():
				push_warning("Не удалось скопировать выбранный шрифт в GameData: %s" % path)
				return
		_font_path_target.text = stored_path
		var target_element_id := ""
		for element_id in _card_typography_path_inputs:
				if _card_typography_path_inputs[element_id] == _font_path_target:
						target_element_id = str(element_id)
						break
		if not target_element_id.is_empty():
				_set_card_typography_value(target_element_id, "font_path", stored_path)
		_font_path_target = null

func _open_menu_appearance_editor() -> void:
		AudioManager.play_sfx("click")
		var editor_script: Script = load("res://Scripts/MenuAppearanceEditor.gd") as Script
		if editor_script == null:
				push_error("Не удалось загрузить MenuAppearanceEditor.gd")
				return
		var editor: Control = editor_script.new() as Control
		if editor == null:
				push_error("MenuAppearanceEditor.gd должен наследоваться от Control")
				return
		get_parent().add_child(editor)
		if editor.has_signal("closed"):
				editor.connect("closed", Callable(editor, "queue_free"))

func _open_game_balance_editor() -> void:
		AudioManager.play_sfx("click")
		var editor_script: Script = load("res://Scripts/GameBalanceEditor.gd") as Script
		if editor_script == null:
				push_error("Не удалось загрузить GameBalanceEditor.gd")
				return
		var editor: Control = editor_script.new() as Control
		if editor == null:
				push_error("GameBalanceEditor.gd должен наследоваться от Control")
				return
		get_parent().add_child(editor)


func _confirm_reset_entire_progress() -> void:
		var confirmation := ConfirmationDialog.new()
		confirmation.process_mode = Node.PROCESS_MODE_ALWAYS
		# v79: окно оформлено по текущей теме (палитра диалогов — с учётом
		# инверсии), а не стандартной серой темой Godot.
		confirmation.theme = ThemeManager.make_dialog_theme()
		confirmation.title = LocX.t("full_game_reset")
		confirmation.dialog_text = LocX.t("delete_all_game_progress_gold_purchased_cards_card_xp_and_levels")
		confirmation.confirmed.connect(func():
				var error := Global.reset_entire_player_progress()
				if error == OK:
						AudioManager.play_sfx("click")
						_show_settings_message(LocX.t("all_game_progress_has_been_reset_the_player_now_has_0_gold_and_n"))
				else:
						push_error("Не удалось сбросить прогресс: %s" % error_string(error))
				confirmation.queue_free()
		)
		confirmation.canceled.connect(confirmation.queue_free)
		add_child(confirmation)
		confirmation.popup_centered()


func _confirm_reset_campaign_progress() -> void:
		# v78: сброс прогресса ВСЕХ кампаний с подтверждением.
		var confirmation := ConfirmationDialog.new()
		confirmation.process_mode = Node.PROCESS_MODE_ALWAYS
		# v79: окно оформлено по текущей теме (см. _confirm_reset_entire_progress).
		confirmation.theme = ThemeManager.make_dialog_theme()
		confirmation.title = LocX.t("reset_campaigns_progress")
		confirmation.dialog_text = LocX.t("reset_campaigns_progress_confirm")
		confirmation.confirmed.connect(func():
				Global.reset_campaign_progress()
				AudioManager.play_sfx("click")
				_show_settings_message(LocX.t("campaigns_progress_reset"))
				confirmation.queue_free()
		)
		confirmation.canceled.connect(confirmation.queue_free)
		add_child(confirmation)
		confirmation.popup_centered()

func _show_settings_message(message: String) -> void:
		var dialog := AcceptDialog.new()
		dialog.theme = ThemeManager.make_dialog_theme() # v79: по теме (палитра диалогов).
		dialog.dialog_text = message
		dialog.process_mode = Node.PROCESS_MODE_ALWAYS
		dialog.confirmed.connect(dialog.queue_free)
		add_child(dialog)
		dialog.popup_centered()

func _input(event: InputEvent) -> void:
		if not (event is InputEventMouseButton):
				return
		var mouse_event := event as InputEventMouseButton
		if not mouse_event.pressed or mouse_event.button_index not in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
				return
		var mouse_position := get_global_mouse_position()
		for control in _wheel_lock_controls:
				if is_instance_valid(control) and control.get_global_rect().has_point(mouse_position):
						get_viewport().set_input_as_handled()
						return

func _unhandled_input(event: InputEvent) -> void:
		if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
				_close()
				get_viewport().set_input_as_handled()


func _refresh_scheme_buttons(row: HFlowContainer) -> void:
				# v29: подсветка выбранной цветовой схемы карт (кнопка отключается).
				if not is_instance_valid(row):
						return
				var current_variant := Global.get_card_design_variant()
				for child in row.get_children():
						if child is Button and (child as Button).has_meta("design_variant"):
								(child as Button).disabled = str((child as Button).get_meta("design_variant")) == current_variant

func _close() -> void:
		closed.emit()
		queue_free()

func _set_resolution(resolution: Vector2i) -> void:
		# Разрешение применяется к реальному окну, а не только к настройкам viewport.
		await _apply_windowed_resolution(resolution)
		var mode_button := find_child("DisplayModeButton", true, false) as Button
		if is_instance_valid(mode_button):
				_update_mode_btn_text(mode_button)

func _apply_windowed_resolution(resolution: Vector2i) -> void:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		await get_tree().process_frame
		var screen_size: Vector2i = DisplayServer.screen_get_size()
		var centered_position := Vector2i(
				floori((float(screen_size.x) - float(resolution.x)) * 0.5),
				floori((float(screen_size.y) - float(resolution.y)) * 0.5)
		)
		var window := get_window()
		if is_instance_valid(window):
				window.size = resolution
				window.position = centered_position

func _toggle_display_mode() -> void:
		AudioManager.play_sfx("click")
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
				# v20: ПОГРАНИЧНЫЙ полноэкранный режим вместо exclusive. В
				# exclusive fullscreen ОС часто сбрасывает аппаратный курсор
				# (он исчезал целиком) — в borderless режиме курсор работает.
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		else:
				await _apply_windowed_resolution(Vector2i(1280, 720))
		# После смены режима заново применяем кастомные курсоры: ОС может
		# сбросить их при переключении (страховка от «пропавшего» курсора).
		await get_tree().process_frame
		await get_tree().process_frame
		Global.refresh_mouse_cursors()
		var mode_button := find_child("DisplayModeButton", true, false) as Button
		if is_instance_valid(mode_button):
				_update_mode_btn_text(mode_button)

func _update_mode_btn_text(btn: Button) -> void:
		if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_WINDOWED:
				btn.text = LocX.t("settings_windowed")
		else:
				btn.text = LocX.t("settings_fullscreen")
