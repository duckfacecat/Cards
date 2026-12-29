# v109: ФОН СВЕТЛОЙ/ТЁМНОЙ ТЕМЫ — МЕТАЛЛИЧЕСКИЙ ГРАДИЕНТ (отзыв «фон слишком плоский»): обе палитры получили полосы металлического блика (6 остановок), синхронно с UiStyle.gd v109.
# v79: _walk пропускает поддеревья с meta «tm_dialog_root» (диалоговые окна больше не перекрашиваются экранной темой — исправлен баг «после переключения инвертированных диалогов цвета не возвращаются»); в тему добавлены стили Godot-окон (ConfirmationDialog/AcceptDialog: панель, рамка, цвет заголовка по палитре).
# v73: аудит — удалены мёртвые toggle/palette_name.
# v64: переименована локальная переменная dc в rich_dc (затеняла функцию dc(), SHADOWED_VARIABLE);
# v63: ОТСТУПЫ ПЕРЕВЕДЕНЫ НА ТАБУЛЯЦИЮ (ранговое отображение, структура парсера сохранена); v62: ВОССТАНОВЛЕНЫ dialog_window_style()/dialog_speaker_color()/dialog_text_color() — их вызывает окно диалога миссии (Campaign.gd), без них скрипт не компилировался. Реализованы через палитру диалогов (dc/dialog_panel_style) — инверсия диалоговых окон работает и в кампании.
# v61: ИНВЕРСИЯ ДИАЛОГОВЫХ ОКОН (dialogs_inverted + make_dialog_theme/dc/dialog_panel_style, сохраняется в настройках); всплывающие меню и подсказки — палитра диалогов;
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
class_name ThemeManager
extends RefCounted
## ThemeManager (v28) — светлая/тёмная тема интерфейса.
## v28: шрифты кнопок/надписей/полей читаются по ЭФФЕКТИВНОМУ цвету
## (переопределение -> тема UiStyle -> встроенный), поэтому светлый
## шрифт «из старой темы» больше не остаётся в светлой теме; текст
## наведения подбирается под фон стайлбокса.
## v27: смена темы ДВУСТОРОННЯЯ — перекрашенные элементы помечаются
## meta (tm_managed / tm_text_managed / tm_color_managed) и при каждом
## apply() приводятся к текущей палитре, в обе стороны. В светлой теме
## перекрашиваются и элементы со стилями из темы UiStyle, а стандартный
## тёмный градиент фона (TextureRect «StandardBackground») заменяется
## на светлый градиент.
## Хранит выбор игрока в GameData/settings.cfg (раздел ui, ключ light_theme),
## выдаёт цвета палитры, строит тему (Theme) и УМНО перекрашивает готовые
## деревья контролов (apply): переопределяет цвета текста, стили панелей и
## кнопок, не трогая игровые визуалы карт (Card) и узлы с meta «tm_skip».
## Переключение: set_light(true/false) — сохраняется и уведомляет открытые
## экраны через зарегистрированные колбэки (register_refresh).

const PALETTES := {
		"dark": {
			"bg": Color(0.043, 0.043, 0.047),
			"panel": Color(0.075, 0.075, 0.082),
			"panel2": Color(0.102, 0.102, 0.11),
			"line": Color(1.0, 1.0, 1.0, 0.08),
			"line_strong": Color(1.0, 1.0, 1.0, 0.22),
			"text": Color(0.965, 0.953, 0.925),
			"muted": Color(0.561, 0.541, 0.506),
			"outline": Color(0.0, 0.0, 0.0, 0.9),
			"button_bg": Color(0.0, 0.0, 0.0, 0.0),
			"button_hover_bg": Color(0.965, 0.953, 0.925),
			"button_hover_text": Color(0.043, 0.043, 0.047),
			"accent": Color(0.88, 0.72, 0.38),
		},
		"light": {
			"bg": Color(0.945, 0.945, 0.953),
			"panel": Color(0.996, 0.996, 1.0),
			"panel2": Color(0.925, 0.925, 0.937),
			"line": Color(0.0, 0.0, 0.0, 0.12),
			"line_strong": Color(0.0, 0.0, 0.0, 0.30),
			# v31: текст почти чёрный, приглушённый — заметно темнее прежнего.
			"text": Color(0.03, 0.03, 0.04),
			"muted": Color(0.27, 0.27, 0.315),
			"outline": Color(1.0, 1.0, 1.0, 0.85),
			"button_bg": Color(0.0, 0.0, 0.0, 0.0),
			"button_hover_bg": Color(0.06, 0.06, 0.07),
			"button_hover_text": Color(0.996, 0.996, 1.0),
			"accent": Color(0.52, 0.38, 0.13),
		},
}

static var is_light := false
# v61: ИНВЕРСИЯ ДИАЛОГОВЫХ ОКОН: при включении окна (меню паузы, настройки,
# реплики диалогов, всплывающие меню, подсказки) красуются в ПРОТИВОПОЛОЖНОЙ
# палитре: у тёмной темы — светлые окна, у светлой — тёмные.
static var dialogs_inverted := false
static var _loaded := false
static var _themes: Dictionary = {}
static var _standard_bg_textures: Dictionary = {}
static var _refresh_callbacks: Array[Callable] = []

# ---------------------------------------------------------------------------
# Хранение выбора
# ---------------------------------------------------------------------------

static func _settings_path() -> String:
		var path := "user://settings.cfg"
		if Engine.get_main_loop() is SceneTree:
			var root := (Engine.get_main_loop() as SceneTree).root
			if root != null and root.has_node("Global"):
				var global: Node = root.get_node("Global")
				if global.has_method("get_game_data_path"):
					path = str(global.call("get_game_data_path", "settings.cfg"))
		return path

static func _ensure_loaded() -> void:
		if _loaded:
			return
		var settings_path := _settings_path()
		if settings_path == "user://settings.cfg" and Engine.get_main_loop() is SceneTree:
			# Автозагрузчик Global ещё не в дереве — настоящий путь настроек
			# неизвестен. Не блокируем загрузку навсегда: попробуем позже.
			var root := (Engine.get_main_loop() as SceneTree).root
			if root == null or not root.has_node("Global"):
				return
		_loaded = true
		var config := ConfigFile.new()
		if config.load(settings_path) == OK:
			is_light = bool(config.get_value("ui", "light_theme", false))
			dialogs_inverted = bool(config.get_value("ui", "dialogs_inverted", false))

static func set_light(value: bool) -> void:
		is_light = value
		_themes.clear()
		Global.ensure_game_data_directory()
		var config := ConfigFile.new()
		config.load(_settings_path())
		config.set_value("ui", "light_theme", is_light)
		config.set_value("ui", "dialogs_inverted", dialogs_inverted)
		config.save(_settings_path())
		_notify_refresh()

static func set_dialogs_inverted(value: bool) -> void:
		# v61: переключатель «стандартные/инвертированные диалоги» (одна кнопка
		# в настройках). Перекрашивает диалоговые окна без перезапуска игры.
		dialogs_inverted = value
		_themes.clear()
		Global.ensure_game_data_directory()
		var config := ConfigFile.new()
		config.load(_settings_path())
		config.set_value("ui", "light_theme", is_light)
		config.set_value("ui", "dialogs_inverted", dialogs_inverted)
		config.save(_settings_path())
		_notify_refresh()


# ---------------------------------------------------------------------------
# Палитра и стили
# ---------------------------------------------------------------------------

static func backdrop_color(alpha: float) -> Color:
		# v31: ЕДИНЫЙ цвет затемнения под меню паузы/настроек. В светлой
		# теме — светлая полупрозрачная вуаль, в тёмной — тёмная.
		_ensure_loaded()
		if is_light:
			var light_dim := c("bg")
			light_dim.a = alpha
			return light_dim
		return Color(0.0, 0.0, 0.0, alpha)


static func dialog_palette_is_light() -> bool:
		# v61: палитра ДИАЛОГОВЫХ ОКОН. Стандартно совпадает с темой экрана;
		# при включённой инверсии — противоположна ей (у тёмной темы окна
		# светлые, у светлой — тёмные).
		_ensure_loaded()
		var dialog_light := is_light
		if dialogs_inverted:
			dialog_light = not is_light
		return dialog_light

static func dc(key: String) -> Color:
		# Цвет из палитры ДИАЛОГОВ (учитывает инверсию диалоговых окон).
		_ensure_loaded()
		var dialog_light := dialog_palette_is_light()
		var pal: Dictionary = PALETTES["light" if dialog_light else "dark"]
		return pal.get(key, Color.WHITE)

static func dialog_panel_style(radius: int = 14, border_key: String = "line", bg_key: String = "panel") -> StyleBoxFlat:
		# Стильбокс окна диалога: как panel_style, но цвета — из палитры диалогов.
		var style := StyleBoxFlat.new()
		style.bg_color = dc(bg_key)
		style.set_corner_radius_all(radius)
		style.set_border_width_all(1)
		style.border_color = dc(border_key)
		return style

static func dialog_window_style() -> StyleBoxFlat:
		# v62: окно диалога миссии (Campaign.gd) строит стиль этой функцией.
		# Радиус 18, рамка 1px, цвета — из ПАЛИТРЫ ДИАЛОГОВ, поэтому инверсия
		# (тёмная тема -> светлое окно и наоборот) работает и в кампании.
		return dialog_panel_style(18, "line_strong", "panel")

static func dialog_text_color() -> Color:
		# v62: цвет текста реплики — из палитры диалогов (инверсия учтена).
		return dc("text")

static func dialog_speaker_color() -> Color:
		# v62: цвет имени говорящего — из палитры диалогов (инверсия учтена).
		return dc("accent")

static func c(key: String) -> Color:
		_ensure_loaded()
		var pal: Dictionary = PALETTES["light" if is_light else "dark"]
		return pal.get(key, Color.WHITE)

static func panel_style(radius: int = 14, border_key: String = "line", bg_key: String = "panel") -> StyleBoxFlat:
		var style := StyleBoxFlat.new()
		style.bg_color = c(bg_key)
		style.set_corner_radius_all(radius)
		style.set_border_width_all(1)
		style.border_color = c(border_key)
		return style

static func button_stylebox(state: String) -> StyleBoxFlat:
		# Кнопки в духе UiStyle: прозрачный фон с тонкой рамкой, инверсия при наведении.
		var style := StyleBoxFlat.new()
		style.set_corner_radius_all(2)
		style.set_border_width_all(1)
		style.content_margin_left = 14.0
		style.content_margin_right = 14.0
		style.content_margin_top = 8.0
		style.content_margin_bottom = 8.0
		match state:
			"hover":
				style.bg_color = c("button_hover_bg")
				style.border_color = c("button_hover_bg")
			"pressed":
				style.bg_color = c("accent")
				style.border_color = c("accent")
			"disabled":
				style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
				style.border_color = c("line")
			_:
				style.bg_color = c("button_bg")
				style.border_color = c("line_strong")
		return style

static func make_theme() -> Theme:
		# Палитровая тема по мотивам UiStyle.make_theme(); кэш на каждую палитру.
		_ensure_loaded()
		var cache_key := "light" if is_light else "dark"
		if _themes.has(cache_key):
			return _themes[cache_key]
		var theme := _build_theme(c)
		_themes[cache_key] = theme
		return theme

static func make_dialog_theme() -> Theme:
		# v61: ТЕМА ДИАЛОГОВЫХ ОКОН. Стандартно совпадает с темой экрана; при
		# включённой инверсии диалогов строится из ПРОТИВОПОЛОЖНОЙ палитры —
		# у тёмной темы окна светлые, у светлой — тёмные. Кэшируется отдельно.
		_ensure_loaded()
		var cache_key := "dialog_light" if dialog_palette_is_light() else "dialog_dark"
		if _themes.has(cache_key):
			return _themes[cache_key]
		var theme := _build_theme(dc)
		_themes[cache_key] = theme
		return theme

static func _build_theme(get_color: Callable) -> Theme:
	# Единая сборка темы: get_color возвращает цвет из нужной палитры
	# (экранной для make_theme, диалоговой для make_dialog_theme).
	var theme := Theme.new()
	theme.set_stylebox("normal", "Button", button_stylebox("normal"))
	theme.set_stylebox("hover", "Button", button_stylebox("hover"))
	theme.set_stylebox("pressed", "Button", button_stylebox("pressed"))
	theme.set_stylebox("disabled", "Button", button_stylebox("disabled"))
	theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	theme.set_color("font_color", "Button", get_color.call("text"))
	theme.set_color("font_hover_color", "Button", get_color.call("button_hover_text"))
	theme.set_color("font_pressed_color", "Button", get_color.call("button_hover_text"))
	theme.set_color("font_focus_color", "Button", get_color.call("text"))
	theme.set_color("font_disabled_color", "Button", get_color.call("muted"))
	theme.set_color("font_color", "Label", get_color.call("text"))
	theme.set_color("font_color", "CheckBox", get_color.call("text"))
	theme.set_color("font_hover_color", "CheckBox", get_color.call("text"))
	theme.set_stylebox("panel", "Panel", _palette_panel_style(get_color, 14, "line", "panel"))
	theme.set_stylebox("panel", "PanelContainer", _palette_panel_style(get_color, 14, "line", "panel"))
	# v61: ВСПЛЫВАЮЩИЕ МЕНЮ И ПОДСКАЗКИ ВСЕГДА строятся из палитры ДИАЛОГОВ:
	# при включённой инверсии диалогов они противоположны теме экрана —
	# у тёмной темы светлое окно, у светлой темы тёмное.
	var popup_panel := dialog_panel_style(8, "line", "panel2")
	popup_panel.content_margin_top = 6.0
	popup_panel.content_margin_bottom = 6.0
	theme.set_stylebox("panel", "PopupMenu", popup_panel)
	var popup_hover := StyleBoxFlat.new()
	popup_hover.bg_color = dc("line")
	theme.set_stylebox("hover", "PopupMenu", popup_hover)
	theme.set_color("font_color", "PopupMenu", dc("text"))
	theme.set_color("font_hover_color", "PopupMenu", dc("text"))
	theme.set_color("font_disabled_color", "PopupMenu", dc("muted"))
	var edit_normal := _palette_panel_style(get_color, 4, "line", "panel2")
	edit_normal.content_margin_left = 10.0
	edit_normal.content_margin_right = 10.0
	edit_normal.content_margin_top = 7.0
	edit_normal.content_margin_bottom = 7.0
	theme.set_stylebox("normal", "LineEdit", edit_normal)
	var edit_focus := edit_normal.duplicate() as StyleBoxFlat
	edit_focus.border_color = get_color.call("line_strong")
	theme.set_stylebox("focus", "LineEdit", edit_focus)
	theme.set_color("font_color", "LineEdit", get_color.call("text"))
	theme.set_color("caret_color", "LineEdit", get_color.call("text"))
	theme.set_color("font_placeholder_color", "LineEdit", get_color.call("muted"))
	theme.set_color("default_color", "RichTextLabel", get_color.call("text"))
	theme.set_color("font_color", "TooltipLabel", dc("text"))
	theme.set_stylebox("panel", "TooltipPanel", dialog_panel_style(6, "line_strong", "panel2"))
	var separator := StyleBoxFlat.new()
	separator.bg_color = get_color.call("line")
	separator.content_margin_top = 7.0
	separator.content_margin_bottom = 7.0
	theme.set_stylebox("separator", "HSeparator", separator)
	theme.set_stylebox("separator", "VSeparator", separator)
	for scrollbar_type in ["VScrollBar", "HScrollBar"]:
		var track := StyleBoxFlat.new()
		track.bg_color = get_color.call("line")
		track.set_corner_radius_all(5)
		theme.set_stylebox("scroll", scrollbar_type, track)
		var grabber := StyleBoxFlat.new()
		grabber.bg_color = get_color.call("line_strong")
		grabber.set_corner_radius_all(5)
		theme.set_stylebox("grabber", scrollbar_type, grabber)
		var grabber_highlight := grabber.duplicate() as StyleBoxFlat
		grabber_highlight.bg_color = get_color.call("muted")
		theme.set_stylebox("grabber_highlight", scrollbar_type, grabber_highlight)
	# v79: стили Godot-окон (ConfirmationDialog/AcceptDialog в настройках):
	# панель, рамка встроенного окна и цвет заголовка — по палитре темы,
	# а не стандартный серый вид.
	var window_panel := _palette_panel_style(get_color, 10, "line", "panel")
	window_panel.content_margin_left = 14.0
	window_panel.content_margin_top = 10.0
	window_panel.content_margin_right = 14.0
	window_panel.content_margin_bottom = 12.0
	theme.set_stylebox("panel", "Window", window_panel)
	theme.set_stylebox("embedded_border", "Window", window_panel)
	theme.set_stylebox("embedded_unfocused_border", "Window", window_panel)
	theme.set_color("title_color", "Window", get_color.call("text"))
	theme.set_color("font_color", "Window", get_color.call("text"))
	return theme

static func _palette_panel_style(get_color: Callable, radius: int, border_key: String, bg_key: String) -> StyleBoxFlat:
	# panel_style, но цвет берётся из переданной палитры (экранной/диалоговой).
	var style := StyleBoxFlat.new()
	style.bg_color = get_color.call(bg_key)
	style.set_corner_radius_all(radius)
	style.set_border_width_all(1)
	style.border_color = get_color.call(border_key)
	return style

static func _standard_background_texture() -> GradientTexture2D:
		# Светлый/тёмный градиент стандартного фона экранов. Тёмные цвета
		# повторяют UiStyle.standard_background_texture(); светлые — её светлый
		# аналог. Результат кэшируется на каждую палитру.
		var cache_key := "light" if is_light else "dark"
		if _standard_bg_textures.has(cache_key):
			return _standard_bg_textures[cache_key]
		var gradient := Gradient.new()
		gradient.offsets = PackedFloat32Array([0.0, 0.08, 0.18, 0.40, 0.65, 1.0])
		# v109: ФОН — МЕТАЛЛИЧЕСКИЙ (отзыв «фон слишком плоский»): полосы
		# блика в тёмной И светлой теме (синхронно с UiStyle.gd v109).
		if is_light:
			gradient.colors = PackedColorArray([
				Color(0.99, 0.99, 1.0),
				Color(0.965, 0.965, 0.975),
				Color(0.975, 0.975, 0.985),
				Color(0.935, 0.935, 0.945),
				Color(0.912, 0.912, 0.925),
				Color(0.888, 0.888, 0.902),
			])
		else:
			gradient.colors = PackedColorArray([
				Color(0.108, 0.108, 0.140),
				Color(0.086, 0.086, 0.114),
				Color(0.098, 0.098, 0.128),
				Color(0.058, 0.058, 0.079),
				Color(0.040, 0.040, 0.056),
				Color(0.022, 0.022, 0.032),
			])
		var texture := GradientTexture2D.new()
		texture.gradient = gradient
		texture.fill_from = Vector2(0.0, 0.0)
		texture.fill_to = Vector2(0.0, 1.0)
		texture.width = 64
		texture.height = 64
		_standard_bg_textures[cache_key] = texture
		return texture

# ---------------------------------------------------------------------------
# Уведомление открытых экранов
# ---------------------------------------------------------------------------

static func register_refresh(callback: Callable) -> void:
		if not _refresh_callbacks.has(callback):
			_refresh_callbacks.append(callback)

static func _notify_refresh() -> void:
		# v29: перекраска открытых экранов происходит СРАЗУ при нажатии
		# кнопки темы, плюс отложенный проход для контролов, которые ещё
		# не завершили раскладку.
		notify_now()
		for callback in _refresh_callbacks:
			if callback.is_valid():
				callback.call_deferred()

static func notify_now() -> void:
		for callback in _refresh_callbacks:
			if callback.is_valid():
				callback.call()

# ---------------------------------------------------------------------------
# Применение темы к построенному дереву контролов
# ---------------------------------------------------------------------------
# Перекрашивается только «хром» интерфейса: тёмные фоны панелей,
# прозрачные кнопки и светлый текст. Акцентные цвета (золото, редкости,
# цветные плитки карт) сохраняются — они читаются на обеих темах.
# Элементы, перекрашенные ранее, помечены meta «tm_managed» (стильбоксы),
# «tm_text_managed» / «tm_outline_managed» (цвета текста) и
# «tm_color_managed» (ColorRect) — они приводятся к текущей палитре при
# КАЖДОМ apply(), поэтому тема переключается в обе стороны. В светлой
# теме дополнительно перекрашиваются «тёмные» стили, взятые из темы
# UiStyle (панели/кнопки без собственных переопределений).

static func _is_dark_chrome(color: Color) -> bool:
		# Прозрачный фон — это рамочный «хром»; очень тёмный фон — тоже.
		if color.a < 0.05:
			return true
		return color.get_luminance() < 0.16

static func _hover_text_follows_theme(button: Button) -> bool:
		# Кнопка считается «текстовой», когда ни в одном из основных
		# состояний нет непустого фона (крупные надписи-кнопки меню).
		var has_solid_background := false
		for state_name in ["normal", "hover", "pressed"]:
			var box := button.get_theme_stylebox(state_name)
			if box is StyleBoxFlat and (box as StyleBoxFlat).bg_color.a >= 0.05:
				has_solid_background = true
		return not has_solid_background

static func _is_light_text(color: Color) -> bool:
		return color.get_luminance() > 0.6

# v31: блёкло-серые средние тексты (UiStyle.COLOR_MUTED и подобные) в
# светлой теме перекрашиваются в ТЁМНЫЙ приглушённый цвет — шрифты
# становятся контрастнее, иерархия «основной/приглушённый» сохраняется.
static func _is_grayish_mid(color: Color) -> bool:
		if color.a < 0.05:
			return false
		var max_c := maxf(color.r, maxf(color.g, color.b))
		var min_c := minf(color.r, minf(color.g, color.b))
		var saturation := 0.0 if max_c <= 0.0 else (max_c - min_c) / max_c
		var luminance := color.get_luminance()
		return saturation < 0.18 and luminance > 0.14 and luminance < 0.85

static func _readable_text_color(color: Color) -> Color:
		# v32: перекраска управляемых текстов работает В ОБЕ СТОРОНЫ.
		# Светлая тема: светлые тексты -> основной, блёкло-серые -> тёмный muted.
		if is_light:
			if _is_light_text(color):
				return c("text")
			if _is_grayish_mid(color):
				return c("muted")
			return color
		# Тёмная тема: тёмный или блёкло-серый текст, оставшийся от светлой
		# темы (мы сами перекрасили его меткой tm_text_managed), возвращается
		# к светлому цвету темы. Насыщенные тёмные цвета (например, красный)
		# не трогаем.
		if _is_grayish_mid(color) or color.get_luminance() < 0.32:
			return c("text")
		return color

static func apply(root: Node) -> void:
		if root == null or not is_instance_valid(root):
			return
		_walk(root)

static func _walk(node: Node) -> void:
		if not is_instance_valid(node):
			return
		# Карты и их содержимое — игровой визуал, тему не трогаем.
		if node is Card:
			return
		if node.has_meta("tm_skip"):
			return
		# v79: поддеревья на ДИАЛОГОВОЙ палитре (настройки, пауза, реплики)
		# не перекрашиваются экранной темой: раньше проход apply по родителю
		# перекрашивал их стилибоксы и после переключения «стандартные/
		# инвертированные диалоги» цвета не возвращались обратно.
		if node is Control and (node as Control).has_meta("tm_dialog_root"):
			return
		if node is PopupMenu:
			# PopupMenu в Godot 4 наследуется от Window, а не от Control —
			# поэтому обрабатывается до общей ветки Control.
			_style_popup_menu(node as PopupMenu)
		elif node is Control:
			_style_control(node as Control)
		for child in node.get_children():
			_walk(child)

static func _restyle_flat(box: StyleBox, bg: Color, border: Color) -> StyleBoxFlat:
		var flat: StyleBoxFlat
		if box is StyleBoxFlat:
			flat = (box as StyleBoxFlat).duplicate() as StyleBoxFlat
		else:
			flat = StyleBoxFlat.new()
		flat.bg_color = bg
		flat.border_color = border
		# У StyleBoxFlat НЕТ метода get_border_width_all — в Godot 4 есть
		# только сеттеры *_all (set_border_width_all). Проверяем стороны
		# напрямую через свойства, иначе runtime-ошибка на каждом экране.
		if flat.border_width_left == 0 and flat.border_width_top == 0 and flat.border_width_right == 0 and flat.border_width_bottom == 0:
			flat.set_border_width_all(1)
		flat.set_meta("tm_managed", true)
		return flat

static func _style_popup_menu(popup: PopupMenu) -> void:
		if popup.has_theme_color_override("font_color") or popup.has_meta("tm_text_managed"):
			var pfc := popup.get_theme_color("font_color")
			if _is_light_text(pfc) or popup.has_meta("tm_text_managed"):
				popup.add_theme_color_override("font_color", c("text"))
				popup.add_theme_color_override("font_hover_color", c("text"))
				popup.set_meta("tm_text_managed", true)


static func _style_control(control: Control) -> void:
		if control is TextureRect and control.name == "StandardBackground":
			# Стандартный градиент фона (UiStyle.add_standard_background):
			# в светлой теме заменяем тёмный градиент на светлый, в тёмной —
			# возвращаем тёмный.
			(control as TextureRect).texture = _standard_background_texture()
			return
		if control is Label:
			var label := control as Label
			# v28: смотрим ЭФФЕКТИВНЫЙ цвет (переопределение -> тема UiStyle ->
			# встроенный цвет Godot). Раньше светлый шрифт, заданный темой
			# UiStyle, не замечался — в светлой теме надписи оставались белыми.
			var fc := label.get_theme_color("font_color")
			if _is_light_text(fc) or _is_grayish_mid(fc) or label.has_meta("tm_text_managed"):
				label.add_theme_color_override("font_color", _readable_text_color(fc))
				label.set_meta("tm_text_managed", true)
			if label.has_theme_color_override("font_outline_color") or label.has_meta("tm_outline_managed"):
				var oc := label.get_theme_color("font_outline_color")
				if not _is_light_text(oc) or label.has_meta("tm_outline_managed"):
					label.add_theme_color_override("font_outline_color", c("outline"))
					label.set_meta("tm_outline_managed", true)
			return
		if control is Button:
			var button := control as Button
			for state in ["normal", "hover", "pressed", "disabled"]:
				var box := button.get_theme_stylebox(state)
				if box is StyleBoxFlat:
					var flat := box as StyleBoxFlat
					if flat.has_meta("tm_managed") or (is_light and _is_dark_chrome(flat.bg_color)):
						var bg := c("panel2")
						var border := c("line_strong")
						if state == "hover":
							bg = c("button_hover_bg")
						elif state == "pressed":
							bg = c("accent")
						elif state == "disabled":
							bg = c("panel")
							border = c("line")
						button.add_theme_stylebox_override(state, _restyle_flat(flat, bg, border))
			# v28: как у надписей — эффективный цвет шрифта. Кнопки, чей белый
			# шрифт приходит из общей темы UiStyle (без переопределений), теперь
			# тоже перекрашиваются в светлой теме, а не остаются со светлым текстом.
			var bfc := button.get_theme_color("font_color")
			if _is_light_text(bfc) or _is_grayish_mid(bfc) or button.has_meta("tm_text_managed"):
				button.add_theme_color_override("font_color", _readable_text_color(bfc))
				button.set_meta("tm_text_managed", true)
				if _is_light_text(button.get_theme_color("font_focus_color")):
					button.add_theme_color_override("font_focus_color", c("text"))
			# v29: выделение при наведении и цвет текста наведения/нажатия
			# подстраиваются под тему В ОБЕ СТОРОНЫ (метка tm_hover_managed).
			#   - обычная кнопка: фон наведения перекрашивается палитрой, а
			#     текст подгоняется под него (пара фон/текст из палитры);
			#   - «текстовая» кнопка без подложек (пункты меню): в тёмной теме —
			#     золотой ховер, в светлой — акцентный тёмный.
			if button.has_meta("tm_hover_managed") or _hover_text_follows_theme(button):
				button.set_meta("tm_hover_managed", true)
				for hstate in ["hover", "pressed"]:
					var hkey := "font_hover_color" if hstate == "hover" else "font_pressed_color"
					var hbox := button.get_theme_stylebox(hstate)
					if hbox is StyleBoxEmpty:
						button.add_theme_color_override(hkey, c("accent"))
					else:
						button.add_theme_color_override(hkey, c("button_hover_text"))
			return
		if control is Panel or control is PanelContainer:
			var panel := control as Control
			var box := panel.get_theme_stylebox("panel")
			if box is StyleBoxFlat:
				var flat := box as StyleBoxFlat
				if not flat.has_meta("tm_keep_bg") and (flat.has_meta("tm_managed") or (is_light and _is_dark_chrome(flat.bg_color))):
					panel.add_theme_stylebox_override("panel", _restyle_flat(flat, c("panel"), c("line")))
			return
		if control is RichTextLabel:
			var rich := control as RichTextLabel
			# v28: эффективный цвет вместо только переопределений (см. Label).
			# v64: локальная переменная переименована rich_dc — имя «dc» затеняло
			# статическую функцию ThemeManager.dc() (SHADOWED_VARIABLE на строке 551).
			var rich_dc := rich.get_theme_color("default_color")
			if _is_light_text(rich_dc) or _is_grayish_mid(rich_dc) or rich.has_meta("tm_text_managed"):
				rich.add_theme_color_override("default_color", _readable_text_color(rich_dc))
				rich.set_meta("tm_text_managed", true)
			var rbox := rich.get_theme_stylebox("normal")
			if rbox is StyleBoxFlat:
				var rflat := rbox as StyleBoxFlat
				if rflat.has_meta("tm_managed") or (is_light and _is_dark_chrome(rflat.bg_color)):
					rich.add_theme_stylebox_override("normal", _restyle_flat(rflat, c("panel2"), c("line")))
			return
		if control is LineEdit or control is TextEdit:
			var edit := control as Control
			for state in ["normal", "focus"]:
				var ebox := edit.get_theme_stylebox(state)
				if ebox is StyleBoxFlat:
					var eflat := ebox as StyleBoxFlat
					if eflat.has_meta("tm_managed") or (is_light and _is_dark_chrome(eflat.bg_color)):
						edit.add_theme_stylebox_override(state, _restyle_flat(eflat, c("panel2"), c("line")))
			# v28: эффективный цвет вместо только переопределений (см. Label).
			var efc := edit.get_theme_color("font_color")
			if _is_light_text(efc) or _is_grayish_mid(efc) or edit.has_meta("tm_text_managed"):
				edit.add_theme_color_override("font_color", _readable_text_color(efc))
				edit.set_meta("tm_text_managed", true)
				edit.add_theme_color_override("caret_color", c("text"))
			return
		if control is CheckBox or control is CheckButton:
			var check := control as Control
			# v28: эффективный цвет вместо только переопределений (см. Label).
			var cfc := check.get_theme_color("font_color")
			if _is_light_text(cfc) or _is_grayish_mid(cfc) or check.has_meta("tm_text_managed"):
				check.add_theme_color_override("font_color", _readable_text_color(cfc))
				check.set_meta("tm_text_managed", true)
				check.add_theme_color_override("font_hover_color", c("text"))
			return
		if control is ColorRect:
			var rect := control as ColorRect
			if not rect.has_meta("tm_keep_color") and (rect.has_meta("tm_color_managed") or _is_dark_chrome(rect.color)):
				rect.color = c("bg")
				rect.set_meta("tm_color_managed", true)
			return
		if control is HSeparator or control is VSeparator:
			var sep := control as Control
			var sbox := sep.get_theme_stylebox("separator")
			if sbox is StyleBoxFlat:
				var sflat := sbox as StyleBoxFlat
				if sflat.has_meta("tm_managed") or (is_light and _is_dark_chrome(sflat.bg_color)):
					sep.add_theme_stylebox_override("separator", _restyle_flat(sflat, c("line"), c("line")))
			return
		# Примечание: PopupMenu здесь не обрабатывается — он не является
		# Control (см. _walk и _style_popup_menu).
