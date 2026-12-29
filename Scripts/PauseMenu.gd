# v80: меню паузы — ТОЛЬКО экранная тема (UiStyle.make_theme + палитра ThemeManager.c): tm_dialog_root снят, цвет диалоговых окон и их инверсия на паузу не влияют.
# v79: пункт «ПРОПУСТИТЬ ОБУЧЕНИЕ» в меню паузы (только для скипаемой непройденной миссии; после пропуска вся кампания пройдена, награды выданы, возврат на экран кампании); окно паузы помечено tm_dialog_root — экранный перекрасчик не портит диалоговую тему, инверсия диалогов больше не ломает меню.
# v61: меню паузы — палитра ДИАЛОГОВ (dc) и диалоговая тема: при инверсии окно противоположно теме экрана;
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends CanvasLayer
## v28: затемнение паузы следует теме (светлое в светлой теме, а не
## чёрное); строки кнопок берутся сначала из Translations/LocX, чтобы
## смена языка не зависела от файлов автозагрузчика Loc.
## v29: переключатель темы из меню паузы УБРАН (остался в настройках);
## после закрытия настроек пауза немедленно приводится к текущей теме.

var bg: ColorRect
var pause_panel: Control
var pause_box_panel: PanelContainer

const UiStyle := preload("res://Scripts/UiStyle.gd")

func _ready() -> void:
	layer = 200
	process_mode = Node.PROCESS_MODE_ALWAYS

	bg = ColorRect.new()
	# v28: затемнение следует теме и не делается непрозрачным общим
	# перекрасчиком («tm_keep_color»); цвет задаёт _apply_pause_theme.
	bg.set_meta("tm_keep_color", true)
	bg.color = _pause_dim_color()
	bg.z_index = -10
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# v31: при КАЖДОМ показе паузы затемнение приводится к теме заново.
	bg.visibility_changed.connect(func():
		if bg.visible:
			_apply_pause_theme()
	)
	add_child(bg)

	pause_panel = Control.new()
	pause_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_panel.theme = UiStyle.make_theme()
	add_child(pause_panel)

	# v23: рамка паузы ПОДГОНЯЕТСЯ ПО СОДЕРЖИМОМУ — PanelContainer внутри
	# CenterContainer тянется ровно на заголовок и кнопки (прежде рамка была
	# жёсткой 350x450 и контент в неё не влезал).
	var pause_center := CenterContainer.new()
	pause_center.name = "PauseMenuCenter"
	pause_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_panel.add_child(pause_center)

	var panel = PanelContainer.new()
	panel.name = "PauseMenuPanel"
	# v27: ПОЛУПРОЗРАЧНАЯ подложка. Мета «tm_keep_bg» запрещает
	# ThemeManager перекрашивать стильбокс в непрозрачный цвет;
	# прозрачность и цвета по теме задаёт _apply_pause_theme.
	pause_box_panel = panel
	panel.add_theme_stylebox_override("panel", _pause_panel_style())
	pause_center.add_child(panel)

	var pause_margin := MarginContainer.new()
	pause_margin.name = "PauseMenuMargin"
	pause_margin.add_theme_constant_override("margin_left", 30)
	pause_margin.add_theme_constant_override("margin_top", 30)
	pause_margin.add_theme_constant_override("margin_right", 30)
	pause_margin.add_theme_constant_override("margin_bottom", 30)
	panel.add_child(pause_margin)

	var vb = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 20)
	pause_margin.add_child(vb)

	var title := Label.new()
	title.name = "PauseMenuTitle"
	title.text = LocX.t("pause_title")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_heading(title, 34)
	vb.add_child(title)
	Global.register_ui_element(title, "pause_menu.title")

	var make_btn = func(text_key: String, callback: Callable, element_id: String):
		var btn = Button.new()
		btn.name = element_id.get_file().to_pascal_case()
		btn.text = _btn_text(text_key)
		btn.custom_minimum_size = Vector2(250, 60)
		btn.add_theme_font_size_override("font_size", 22)
		btn.pressed.connect(func():
			AudioManager.play_sfx("click")
			callback.call()
		)
		vb.add_child(btn)
		Global.register_ui_element(btn, element_id)

	make_btn.call("pause_continue", _on_continue_pressed, "pause_menu.button.continue")

	# v79: пункт «ПРОПУСТИТЬ ОБУЧЕНИЕ» — только в бою миссии, разрешённой
	# к пропуску и ещё не пройденной. После пропуска ВСЯ кампания текущей
	# миссии считается пройденной, награды всех пропущенных заданий
	# начисляются, игрок возвращается на экран кампании.
	var skip_visible := false
	if Global.campaign_mission is Dictionary:
		var pause_mission_dict := Global.campaign_mission as Dictionary
		var pause_mission_id := str(pause_mission_dict.get("id", ""))
		skip_visible = (not pause_mission_dict.is_empty()) and bool(pause_mission_dict.get("skippable", false)) and (not Global.is_campaign_mission_completed(pause_mission_id))
	var skip_btn := Button.new()
	skip_btn.name = "PauseMenuSkipTutorial"
	skip_btn.text = _btn_text("pause_skip_tutorial")
	skip_btn.custom_minimum_size = Vector2(250, 60)
	skip_btn.add_theme_font_size_override("font_size", 22)
	skip_btn.visible = skip_visible
	skip_btn.pressed.connect(func():
		AudioManager.play_sfx("click")
		_on_skip_tutorial_pressed()
	)
	vb.add_child(skip_btn)
	Global.register_ui_element(skip_btn, "pause_menu.button.skip_tutorial")
	make_btn.call("pause_restart", _on_restart_pressed, "pause_menu.button.restart")
	make_btn.call("menu_collection", _open_collection, "pause_menu.button.collection")
	make_btn.call("menu_settings", _open_settings, "pause_menu.button.settings")
	make_btn.call("pause_menu", _on_menu_pressed, "pause_menu.button.menu")

	# v29: переключатель темы ИЗ МЕНЮ ПАУЗЫ УБРАН — смена темы осталась
	# только в меню настроек. Тема применяется к паузе при создании
# и обновляется при переключении в настройках через ThemeManager.
	ThemeManager.register_refresh(_apply_pause_theme)
	_apply_pause_theme()
	Global.register_ui_element(bg, "pause_menu.background")
	Global.register_ui_element(pause_panel, "pause_menu.group")
	Global.register_ui_element(panel, "pause_menu.panel")
	Global.register_ui_element(vb, "pause_menu.buttons")
	# v32: подложка НЕ регистрируется как фон экрана (см. SettingsMenu).
	Global.register_ui_screen(self, "pause_menu")

func _btn_text(key: String) -> String:
	# v28: приоритет у файлов Translations/LocX — они не зависят от того,
	# нашёл ли автозагрузчик Loc свои файлы локализации. Loc — резерв.
	var x_text := LocX.t(key)
	if not x_text.is_empty() and x_text != key:
		return x_text
	var loc_text = Loc.get_text(key)
	if loc_text != null and str(loc_text) != key and not str(loc_text).is_empty():
		return str(loc_text)
	return x_text

func _pause_panel_style() -> StyleBoxFlat:
	# v27: полупрозрачная подложка меню паузы. v80: цвета — из ЭКРАННОЙ
	# палитры (ThemeManager.c): меню паузы следует только теме интерфейса
	# и не зависит от цвета/инверсии диалоговых окон.
	var style := StyleBoxFlat.new()
	var bg_color := ThemeManager.c("panel")
	bg_color.a = 0.86
	style.bg_color = bg_color
	style.set_corner_radius_all(20)
	style.set_border_width_all(1)
	style.border_color = ThemeManager.c("line")
	style.set_meta("tm_keep_bg", true)
	return style

func _apply_pause_theme() -> void:
	if is_instance_valid(pause_panel):
		# v80: меню паузы — ТОЛЬКО экранная тема (UiStyle.make_theme): цвет
		# диалоговых окон и их инверсия на паузу больше не влияют.
		pause_panel.theme = UiStyle.make_theme()
	# v27: возвращаем панели полупрозрачную подложку текущей темы
	# (ThemeManager красит панели в непрозрачный цвет палитры).
	if is_instance_valid(pause_box_panel):
		pause_box_panel.add_theme_stylebox_override("panel", _pause_panel_style())
	# v28: затемнение экрана тоже следует теме — в светлой теме оно
	# светлое и полупрозрачное, а не чёрное.
	if is_instance_valid(bg):
		bg.color = _pause_dim_color()

func _pause_dim_color() -> Color:
	# v31: единый цвет затемнения из ThemeManager: в светлой теме —
	# светлая полупрозрачная вуаль, в тёмной — тёмная. Больше ничего
	# не может остаться чёрным вне зависимости от темы.
	return ThemeManager.backdrop_color(0.9)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		if pause_panel.visible: 
			_on_continue_pressed()
			get_viewport().set_input_as_handled()

func _open_collection() -> void:
	bg.hide()
	pause_panel.hide()
	var library_script: Script = load("res://CardLibrary.gd") as Script
	if library_script == null:
		push_error("Не удалось загрузить CardLibrary.gd")
		bg.show()
		pause_panel.show()
		return
	var library: Control = library_script.new() as Control
	if library == null:
		push_error("CardLibrary.gd должен наследоваться от Control")
		bg.show()
		pause_panel.show()
		return
	add_child(library)
	library.closed.connect(func():
		library.queue_free()
		bg.show()
		pause_panel.show()
	)

func _open_settings() -> void:
	bg.hide()
	pause_panel.hide()
	var settings_script: Script = load("res://Scripts/SettingsMenu.gd") as Script
	if settings_script == null:
		push_error("Не удалось загрузить SettingsMenu.gd")
		bg.show()
		pause_panel.show()
		return
	var settings: Control = settings_script.new() as Control
	if settings == null:
		push_error("SettingsMenu.gd должен наследоваться от Control")
		bg.show()
		pause_panel.show()
		return
	add_child(settings)
	settings.closed.connect(func():
		settings.queue_free()
		bg.show()
		pause_panel.show()
		# v29: после возврата из настроек приводим паузу к АКТУАЛЬНОЙ теме
		# (тема могла измениться, пока пауза была скрыта).
		_apply_pause_theme()
	)

func _on_skip_tutorial_pressed() -> void:
	# v79: пропуск обучения: кампания текущей миссии целиком отмечается
	# пройденной (награды — см. Battle.skip_current_campaign_tutorial),
	# затем бой закрывается и открывается экран кампании.
	var battle_node := get_parent()
	if battle_node != null and battle_node.has_method("skip_current_campaign_tutorial"):
		battle_node.call("skip_current_campaign_tutorial")
	get_tree().paused = false
	Global.auto_open_menu_screen = "campaign"
	Global.auto_start_campaign_mission_id = ""
	get_tree().change_scene_to_file("res://MainMenu.tscn")

func _on_continue_pressed() -> void:
	get_tree().paused = false
	queue_free()

func _on_restart_pressed() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene() # <--- ПЕРЕЗАПУСК ТЕКУЩЕЙ СЦЕНЫ БОЯ

func _on_menu_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://MainMenu.tscn")
