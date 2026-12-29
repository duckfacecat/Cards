# v147: ОПТИМИЗАЦИЯ — КЭШ ШРИФТОВ в get_custom_font: шрифт статов (ITC-Eras) раньше загружался заново при ПОСТРОЙКЕ КАЖДОЙ карты и на каждый всплывающий текст урона/статуса; теперь загрузка выполняется ОДИН раз на имя шрифта.
# v74: загрузка переводов починена — Loc берёт у LocX готовый ПЛОСКИЙ словарь
# (res://Translations/<язык>.json со слоя GameData/Translations, секции JSON
# раскрыты). Раньше путь был res://Localization (папки не существует) и файл
# с секциями не раскрывался — на каждом языке сыпало «Файл перевода не найден»,
# а Loc.get_text отдавал сырые ключи (TRAIT_... и т.п.).
extends Node

signal language_changed

var current_lang := "ru"
var translations := {}

func _ready() -> void:
	load_language("ru")
	_apply_global_font()

func load_language(lang_code: String) -> void:
	current_lang = lang_code
	# v74: единый источник переводов — LocX (секции JSON раскрыты, слой
	# GameData/Translations перекрывает res://Translations, кэш общий).
	translations = LocX.lang_dict(lang_code)
	language_changed.emit()

func get_text(key: String) -> String:
	if translations.has(key):
		return str(translations[key])
	return key

func _apply_global_font() -> void:
	var main_font_path = "res://assets/Gotham-Medium1.ttf"

	if ResourceLoader.exists(main_font_path):
		var font = load(main_font_path)
		var theme = Theme.new()
		theme.default_font = font
		theme.default_font_size = 16

		get_tree().root.theme = theme
	else:
		push_warning("Шрифт не найден: %s" % main_font_path)

# v147: КЭШ ШРИФТОВ. get_custom_font вызывается при ПОСТРОЙКЕ каждой карты
# (Card._build: шрифт статов) и на каждый всплывающий текст урона — раньше
# каждый вызов заново делал ResourceLoader.exists + load по двум путям.
var _custom_font_cache: Dictionary = {}

func get_custom_font(font_name: String) -> Font:
	if _custom_font_cache.has(font_name):
		return _custom_font_cache[font_name]
	var candidates := ["res://assets/" + font_name, "res://assets/Fonts/" + font_name]
	for path in candidates:
		if ResourceLoader.exists(path):
			var loaded_font := load(path) as Font
			if loaded_font != null:
				_custom_font_cache[font_name] = loaded_font
				return loaded_font
	# Шрифта нет — отрицательный результат тоже кэшируем (null), чтобы не
	# опрашивать ResourceLoader на каждой карте.
	_custom_font_cache[font_name] = null
	return null
