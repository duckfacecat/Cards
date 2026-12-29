# v147: ОПТИМИЗАЦИЯ — КЭШ РАЗРЕШЁННЫХ ВАРИАНТОВ ДИЗАЙНА в get_card_design_variant: раньше КАЖДОЕ чтение цвета карты (до ~20 раз на перерисовку статов одной карты) делало duplicate(true) словаря схемы + merge правок; теперь вариант собирается один раз на идентификатор (сброс при смене схем: set_custom_schemes/set_builtin_scheme_overrides/set_draft_scheme).
# v109: ФОН ЭКРАНОВ — МЕТАЛЛИЧЕСКИЙ ГРАДИЕНТ (отзыв: «металлический эффект должен быть на панелях, особенно для фона — он слишком плоский»): 6 остановок с полосами блика. Блик панелей был и остаётся во ВСЕХ схемах (make_metallic_stylebox); с КАРТ металлический глянец убран (Card.gd v109).
# v83: ЗОЛОТАЯ и СЕРЕБРЯНАЯ цветовые схемы — более насыщенные металлические цвета (тёмная бронза/графит подложка, яркие золотые и бело-голубые рамки, тёплый/холодный пергамент защиты); в Card.gd для этих схем добавлен анимированный блик-глянец и усилен металлический блик рамок/панелей.
# v73: аудит — удалены мёртвые make_currency_amount/item_style и 3 неиспользуемые константы.
# v59: сияние-аура СТОИТ РОВНО ПО ЦЕНТРУ КАРТИНКИ — halo/core переведены на EXPAND_IGNORE_SIZE: раньше минимальный размер TextureRect равнялся размеру градиентной текстуры (128/96px), внутри обёртки магазина 96px сияние «раздувалось» вниз-вправо и его центр уходил на +16px от рисунка; рисунок icon.png БОЛЬШЕ НЕ ПЕРЕСОБИРАЕТСЯ — вместо этого центр ауры вычисляется по видимому содержимому и под него сдвигается САМО свечение; v57: исправлена ошибка «Dictionary is in read-only state» в get_card_design_variant; v53: аура без срезов краёв.
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends RefCounted
## Единый визуальный стиль интерфейса в духе референса «BLACKEDstone»:
## глубокий чёрный фон, тёмные панели с тонкими светлыми рамками, мягкий
## свет «лампы» по углам, элегантный serif для заголовков (Cormorant
## Garamond) и лёгкий гротеск для текста (Inter).
## Шрифты лежат в assets/Fonts; если их нет — используются штатные
## шрифты проекта (Collegiate / Gotham Rounded Light).

const COLOR_BG := Color(0.043, 0.043, 0.047)
const COLOR_PANEL := Color(0.075, 0.075, 0.082)
const COLOR_PANEL_2 := Color(0.102, 0.102, 0.11)
const COLOR_LINE := Color(1.0, 1.0, 1.0, 0.08)
const COLOR_LINE_STRONG := Color(1.0, 1.0, 1.0, 0.22)
const COLOR_TEXT := Color(0.965, 0.953, 0.925)
const COLOR_MUTED := Color(0.561, 0.541, 0.506)

# Редкости и их цвета: обычная — спокойный серый, серебряная — светлое
# серебро, золотая — золото.
const RARITY_COLORS: Array[Color] = [
		Color(0.62, 0.67, 0.75),
		Color(0.80, 0.84, 0.92),
		Color(0.95, 0.75, 0.28),
]

static func rarity_color(rarity: int) -> Color:
		return RARITY_COLORS[clampi(rarity, 0, 2)]

static func style_rarity_label(label: Label, rarity: int, font_size: int = 13) -> void:
		# Подпись редкости окрашивается в цвет редкости.
		if label == null:
				return
		label.add_theme_font_size_override("font_size", font_size)
		label.add_theme_color_override("font_color", rarity_color(rarity))

const HEADING_FONT_PATHS: Array[String] = [
		"res://assets/Fonts/CormorantGaramond-SemiBold.ttf",
		"res://assets/Fonts/CormorantGaramond-Medium.ttf",
		"res://assets/CollegiateBlackFLF.ttf",
		"res://assets/Collegiate.ttf",
]
const BODY_FONT_PATHS: Array[String] = [
		"res://assets/Fonts/Inter-Regular.ttf",
		"res://assets/Fonts/Inter-Light.ttf",
		"res://assets/gotham-rounded-light-opentype-2_ufonts.com.otf",
]
const BODY_LIGHT_FONT_PATHS: Array[String] = [
		"res://assets/Fonts/Inter-Light.ttf",
		"res://assets/Fonts/Inter-Regular.ttf",
		"res://assets/gotham-rounded-light-opentype-2_ufonts.com.otf",
]

static var _heading_font: Font = null
static var _body_font: Font = null
static var _body_light_font: Font = null
static var _theme: Theme = null

static func _load_first_font(paths: Array[String]) -> Font:
		for path in paths:
				if ResourceLoader.exists(path):
						var font := load(path) as Font
						if font != null:
								return font
		return null

static func heading_font() -> Font:
		if _heading_font == null:
				_heading_font = _load_first_font(HEADING_FONT_PATHS)
		return _heading_font

static func body_font() -> Font:
		if _body_font == null:
				_body_font = _load_first_font(BODY_FONT_PATHS)
		return _body_font

static func body_light_font() -> Font:
		if _body_light_font == null:
				_body_light_font = _load_first_font(BODY_LIGHT_FONT_PATHS)
		return _body_light_font

static func style_heading(label: Label, font_size: int = 26) -> void:
		# Заголовок: serif-шрифт, тёплый белый цвет.
		if label == null:
				return
		var font := heading_font()
		if font != null:
				label.add_theme_font_override("font", font)
		label.add_theme_font_size_override("font_size", font_size)
		label.add_theme_color_override("font_color", COLOR_TEXT)

static func style_muted(label: Label, font_size: int = 12) -> void:
		# Второстепенный текст: приглушённый серо-бежевый цвет.
		if label == null:
				return
		label.add_theme_font_size_override("font_size", font_size)
		label.add_theme_color_override("font_color", COLOR_MUTED)

# v178: АДАПТИВНЫЕ ШРИФТЫ ЗАБЕГА — общий множитель размера шрифта от ширины
# окна (референс 1600px): 1920 → ×1.2, 2560 и шире → ×1.4 (потолок); уже
# БАЗОВОГО размера не ужимается. Используется экраном забега (Casino.gd).
const RUN_FONT_REF_WIDTH := 1600.0
const RUN_FONT_SCALE_MAX := 1.4

static func run_font_scale() -> float:
		var width := 1280.0
		var loop := Engine.get_main_loop()
		if loop is SceneTree:
				var root_viewport := (loop as SceneTree).root
				if root_viewport != null:
						width = root_viewport.get_visible_rect().size.x
		return clampf(width / RUN_FONT_REF_WIDTH, 1.0, RUN_FONT_SCALE_MAX)

static func run_fs(base: int) -> int:
		# base — уже увеличенный базовый размер (v178); итог не меньше base.
		return maxi(base, int(round(float(base) * run_font_scale())))

static func apply_text_button_style(button: Button, font_size: int = 30) -> void:
		# КРУПНЫЕ БЕЛЫЕ БУКВЫ вместо кнопок с рамкой: ни подложки, ни границ.
		# Сама надпись и является кнопкой; при наведении подсвечивается тёплым
		# золотом, лёгкая тень сохраняет читаемость на любом фоне.
		if button == null:
				return
		for state_name in ["normal", "hover", "pressed", "focus", "disabled"]:
				button.add_theme_stylebox_override(state_name, StyleBoxEmpty.new())
		var font := heading_font()
		if font != null:
				button.add_theme_font_override("font", font)
		button.add_theme_font_size_override("font_size", font_size)
		button.add_theme_color_override("font_color", Color.WHITE)
		button.add_theme_color_override("font_hover_color", Color(1.0, 0.87, 0.55))
		button.add_theme_color_override("font_pressed_color", Color(0.95, 0.78, 0.45))
		button.add_theme_color_override("font_focus_color", Color.WHITE)
		button.add_theme_color_override("font_disabled_color", COLOR_MUTED)
		button.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.55))
		button.add_theme_constant_override("outline_size", 6)

# --- Значки валют -------------------------------------------------------------
# Единый стиль: цветной круг с буквой по центру (шрифт Gotham Medium 1).
# v44: у серебра кайма — ТЁМНО-СЕРЫЙ серебристый контур, у золота —
# ТЁМНО-ЗОЛОТАЯ; буква металлических монет — с ВЕРТИКАЛЬНЫМ ГРАДИЕНТОМ
# (белый верх — тон металла низ) через canvas_item-шейдер на Label.
# B-баксы — чёрный круг с белой каймой и «B», материя — тёмно-зелёный
# круг с «M» (без градиента).
const CURRENCY_FONT_PATHS: Array[String] = [
		"res://assets/Gotham-Medium1.ttf",
		"res://assets/Gotham-Medium.ttf",
]
const CURRENCY_BBUCKS_COLOR := Color(0.02, 0.02, 0.024)
# Серебро — светлое металлное серебро, золото — насыщенное золото.
const CURRENCY_SILVER_COLOR := Color(0.74, 0.79, 0.87)
const CURRENCY_GOLD_COLOR := Color(0.93, 0.72, 0.20)
# v44/v49: цвет КАЙМЫ металлических монет — тёмный контур вместо
# белого; в v49 кайма и буквы сделаны ЗАМЕТНО ТЕМНЕЕ ради контраста
# на светлом металле (серебро — почти чёрный стальной, золото —
# тёмно-бронзовый).
const CURRENCY_SILVER_RIM := Color(0.16, 0.19, 0.24)
const CURRENCY_GOLD_RIM := Color(0.30, 0.19, 0.02)
# v44: градиент буквы металлических монет: верх почти белый, низ — тон металла.
const CURRENCY_SILVER_LETTER_TOP := Color(0.68, 0.73, 0.80)
const CURRENCY_SILVER_LETTER_BOTTOM := Color(0.16, 0.20, 0.27)
const CURRENCY_GOLD_LETTER_TOP := Color(0.80, 0.62, 0.18)
const CURRENCY_GOLD_LETTER_BOTTOM := Color(0.33, 0.19, 0.02)
# v16: материя Заметно отличается от монет — яркий изумрудно-зелёный круг
# с белой буквой «M» (монеты — чёрная/серебристая/золотая с буквой «B»).
const CURRENCY_MATERIAL_COLOR := Color(0.13, 0.58, 0.42)
const CURRENCY_LETTER_OUTLINE := Color(0.10, 0.11, 0.14, 0.9)
# v19: размеры значков увеличены в 1.5 раза (было 26/20/16): в шапках
# экранов 39px, в строках цен и обменнике 30px, во внутренних подписях 24px.
# Значок — ВСЕГДА идеальный круг (радиус = половина стороны), а сам Control
# значка больше не растягивается контейнерами по высоте строки (SHRINK_CENTER
# по обеим осям в make_currency_icon) — раньше в высоких строках обменника и
# ценников круг вытягивался в овал.
const CURRENCY_ICON_SIZE := 39.0
const CURRENCY_ICON_SIZE_PRICE := 30.0
const CURRENCY_ICON_SIZE_SMALL := 24.0
static var _currency_font: Font = null
# v47: НЕЙТРАЛЬНАЯ подложка значков модификаторов и универсальных фрагментов:
# как золотая, но МЕНЕЕ НАСЫЩЕННАЯ и БОЛЕЕ БЕЛАЯ. Один и тот же цвет в
# магазине (подложка строки покупки) и в кабинете (кружок значка).
const MODIFIER_BACKING_BG := Color(0.91, 0.88, 0.78, 0.20)
const MODIFIER_BACKING_BORDER := Color(0.75, 0.70, 0.56, 0.75)
# v44: шейдер вертикального градиента для буквы на металлических монетах.
# VERTEX.y в vertex()-фазе — локальная координата глифа внутри Label,
# поэтому переход считается по реальной высоте буквы, а не по атласу шрифта.
const CURRENCY_LETTER_GRADIENT_SHADER := "shader_type canvas_item;\nuniform vec4 top_color : source_color = vec4(1.0, 1.0, 1.0, 1.0);\nuniform vec4 bottom_color : source_color = vec4(0.6, 0.6, 0.65, 1.0);\nuniform float glyph_top = 0.0;\nuniform float glyph_height = 20.0;\nvarying float v_ratio;\nvoid vertex() {\n\tv_ratio = clamp((VERTEX.y - glyph_top) / max(glyph_height, 1.0), 0.0, 1.0);\n}\nvoid fragment() {\n\tvec4 tex = texture(TEXTURE, UV);\n\tCOLOR = vec4(mix(top_color.rgb, bottom_color.rgb, v_ratio), tex.a * COLOR.a);\n}"
static var _letter_gradient_shader: Shader = null

static func _letter_gradient_material(top_color: Color, bottom_color: Color, glyph_top: float, glyph_height: float) -> ShaderMaterial:
		# Отдельный материал на каждый значок: uniform-ы геометрии глифа зависят
		# от размера монеты (39px в шапках, 30px в ценах, 24px в подписях).
		if _letter_gradient_shader == null:
			_letter_gradient_shader = Shader.new()
			_letter_gradient_shader.code = CURRENCY_LETTER_GRADIENT_SHADER
		var mat := ShaderMaterial.new()
		mat.shader = _letter_gradient_shader
		mat.set_shader_parameter("top_color", top_color)
		mat.set_shader_parameter("bottom_color", bottom_color)
		mat.set_shader_parameter("glyph_top", glyph_top)
		mat.set_shader_parameter("glyph_height", glyph_height)
		return mat

static func _currency_letter_material(body_color: Color, icon_size: float) -> ShaderMaterial:
		# Градиент буквы по цвету монеты: белый верх — тон металла внизу.
		var font_metrics := currency_font() if currency_font() != null else ThemeDB.fallback_font
		var letter_size := clampi(roundi(icon_size * 0.62), 8, 64)
		var ascent := font_metrics.get_ascent(letter_size)
		var descent := font_metrics.get_descent(letter_size)
		var cap_height := letter_size * 0.72
		# Буква центрирована в круге: верх заглавной = (высота - строка)/2 + подъём - высота заглавной.
		var glyph_top := (icon_size - ascent - descent) * 0.5 + ascent - cap_height
		var top_color := CURRENCY_SILVER_LETTER_TOP
		var bottom_color := CURRENCY_SILVER_LETTER_BOTTOM
		if body_color == CURRENCY_GOLD_COLOR:
			top_color = CURRENCY_GOLD_LETTER_TOP
			bottom_color = CURRENCY_GOLD_LETTER_BOTTOM
		return _letter_gradient_material(top_color, bottom_color, glyph_top, cap_height)

static func currency_font() -> Font:
		if _currency_font == null:
				_currency_font = _load_first_font(CURRENCY_FONT_PATHS)
		return _currency_font

# v52: ЖИВОЙ БЛЕСК металлических монет — бегущая световая полоса по маске
# круга (шейдер поверх статичного блика v29).
const CURRENCY_SHINE_SHADER := "shader_type canvas_item;\n" \
	+ "uniform float speed = 0.35;\n" \
	+ "uniform float strength = 0.32;\n" \
	+ "void fragment() {\n" \
	+ "\tvec2 uv = UV - vec2(0.5);\n" \
	+ "\tfloat r = length(uv);\n" \
	+ "\tfloat circle_mask = 1.0 - smoothstep(0.46, 0.5, r);\n" \
	+ "\tfloat band = fract(UV.x * 0.75 + UV.y * 0.42 - TIME * speed);\n" \
	+ "\tfloat glint = smoothstep(0.60, 0.70, band) * (1.0 - smoothstep(0.70, 0.88, band));\n" \
	+ "\tCOLOR = vec4(vec3(1.0), glint * strength * circle_mask);\n" \
	+ "}";

static var _currency_shine_material_cache: ShaderMaterial = null

static func _currency_shine_material() -> ShaderMaterial:
		if _currency_shine_material_cache != null:
				return _currency_shine_material_cache
		var shader := Shader.new()
		shader.code = CURRENCY_SHINE_SHADER
		var material := ShaderMaterial.new()
		material.shader = shader
		_currency_shine_material_cache = material
		return material
# v52: КРУГ-АУРА ПОД ПРЕДМЕТОМ (модификаторы/фрагменты) — вместо однородной
# подложки: яркое ядро + мягкий ореол со слегка смещённым центром, свечение
# выглядит живым. Возвращает Control (wrapper) с иконкой по центру.
static func wrap_item_icon_with_aura(icon: Control, aura_size: Vector2, tint: Color) -> Control:
		var wrapper := Control.new()
		wrapper.custom_minimum_size = aura_size
		wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var halo := TextureRect.new()
		# v53: альфа ДОХОДИТ ДО НУЛЯ внутри текстуры (раньше fill_to = 1.05
		# «выходил» за край и ореол видимо СРЕЗАЛСЯ границей круга).
		var halo_gradient := Gradient.new()
		halo_gradient.set_color(0, Color(tint.r, tint.g, tint.b, 0.30))
		halo_gradient.set_color(1, Color(tint.r, tint.g, tint.b, 0.0))
		halo_gradient.add_point(0.55, Color(tint.r, tint.g, tint.b, 0.12))
		var halo_texture := GradientTexture2D.new()
		halo_texture.gradient = halo_gradient
		halo_texture.fill = GradientTexture2D.FILL_RADIAL
		# v53: строго центрированный радиальный градиент — круг без срезов.
		halo_texture.fill_from = Vector2(0.5, 0.5)
		halo_texture.fill_to = Vector2(0.5, 1.0)
		halo_texture.width = 128
		halo_texture.height = 128
		halo.texture = halo_texture
		# v59: БЕЗ учёта минимального размера по текстуре — иначе GradientTexture2D
		# 128px «распирает» ореол внутри 96px-обёртки и центр уезжает вниз-вправо.
		halo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		halo.stretch_mode = TextureRect.STRETCH_SCALE
		halo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrapper.add_child(halo)
		var core := TextureRect.new()
		var core_gradient := Gradient.new()
		# v53: ядро тоже без среза — затухание до нуля внутри своей текстуры.
		core_gradient.set_color(0, Color(tint.r, tint.g, tint.b, 0.50))
		core_gradient.set_color(1, Color(tint.r, tint.g, tint.b, 0.0))
		core_gradient.add_point(0.62, Color(tint.r, tint.g, tint.b, 0.16))
		var core_texture := GradientTexture2D.new()
		core_texture.gradient = core_gradient
		core_texture.fill = GradientTexture2D.FILL_RADIAL
		core_texture.fill_from = Vector2(0.5, 0.5)
		core_texture.fill_to = Vector2(0.5, 1.0)
		core_texture.width = 96
		core_texture.height = 96
		core.texture = core_texture
		# v59: то же для яркого ядра — раньше минимальные 96px текстуры ломали
		# анкоры 0.14..0.86 и ядро съезжало вниз-вправо.
		core.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		core.stretch_mode = TextureRect.STRETCH_SCALE
		core.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		# v54: ядро СИММЕТРИЧНО (0.14..0.86 по ОБЕИМ осям; было 0.10 сверху) —
		# центр сияния совпадает с центром иконки, в магазине больше
		# не «съезжает» вверх.
		core.anchor_left = 0.14
		core.anchor_right = 0.86
		core.anchor_top = 0.14
		core.anchor_bottom = 0.86
		core.offset_bottom = 0.0
		core.offset_top = 0.0
		core.offset_left = 0.0
		core.offset_right = 0.0
		core.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wrapper.add_child(core)
		wrapper.add_child(icon)
		# v53: ЦЕНТРИРОВАНИЕ ИКОНКИ. Обёртка — обычный Control, size_flags в
		# нём не работают: в магазине значок 72px застревал в ЛЕВОМ ВЕРХНЕМ
		# углу ауры 96px. Центрируем анкорами 0.5 по минимальному размеру.
		var icon_min := icon.get_combined_minimum_size()
		icon.anchor_left = 0.5
		icon.anchor_top = 0.5
		icon.anchor_right = 0.5
		icon.anchor_bottom = 0.5
		icon.offset_left = -icon_min.x * 0.5
		icon.offset_top = -icon_min.y * 0.5
		icon.offset_right = icon_min.x * 0.5
		icon.offset_bottom = icon_min.y * 0.5
		icon.grow_horizontal = Control.GROW_DIRECTION_BOTH
		icon.grow_vertical = Control.GROW_DIRECTION_BOTH
		# v57: СИЯНИЕ СТОИТ РОВНО ПО ЦЕНТРУ РИСУНКА. Раньше сдвигался сам
		# прямоугольник картинки по данным used_rect — это ломалось, когда
		# get_image() недоступен, и давало остаточное смещение. Теперь
		# сама ТЕКСТУРА пересобирается: видимое содержимое переносится на
		# новый холст ТОЧНО в центр. Центр ауры (анкор-центрирование выше)
		# всегда совпадает с центром видимого рисунка — магазин, жёлтая
		# панель кабинета, все фрагменты и модификаторы.
		# v59: рисунок icon.png ОСТАЁТСЯ КАК НАРИСОВАНО (никаких пересборок
		# текстуры). Вместо этого вычисляем центр ВИДИМОГО содержимого и
		# сдвигаем САМО СИЯНИЕ (halo + core) так, чтобы его центр совпал с
		# центром рисунка: магазин, жёлтая панель кабинета, все фрагменты
		# и модификаторы.
		var aura_shift := Vector2.ZERO
		if icon is TextureRect and (icon as TextureRect).texture != null:
				aura_shift = _aura_shift_for_texture((icon as TextureRect).texture, icon_min)
		if halo != null:
				halo.offset_left += aura_shift.x
				halo.offset_right += aura_shift.x
				halo.offset_top += aura_shift.y
				halo.offset_bottom += aura_shift.y
		if core != null:
				core.offset_left += aura_shift.x
				core.offset_right += aura_shift.x
				core.offset_top += aura_shift.y
				core.offset_bottom += aura_shift.y
		return wrapper

static func _aura_shift_for_texture(source_texture: Texture2D, drawn_size: Vector2) -> Vector2:
		# v59: сдвиг СИЯНИЯ (в пикселях обёртки), чтобы центр ауры совпал
		# с центром ВИДИМОГО содержимого картинки (все непрозрачные пиксели).
		# Сама картинка не изменяется. Если содержимое уже по центру холста
		# или картинка пуста/не читается — сдвиг нулевой.
		if source_texture == null:
			return Vector2.ZERO
		var canvas_w := source_texture.get_width()
		var canvas_h := source_texture.get_height()
		if canvas_w <= 0 or canvas_h <= 0 or drawn_size.x <= 0.0 or drawn_size.y <= 0.0:
			return Vector2.ZERO
		var used_image: Image = source_texture.get_image()
		if used_image == null:
			return Vector2.ZERO
		if used_image.is_compressed() and used_image.decompress() != OK:
			return Vector2.ZERO
		var used_rect: Rect2i = used_image.get_used_rect()
		if used_rect.size.x <= 0 or used_rect.size.y <= 0:
			return Vector2.ZERO
		# центр видимого содержимого в долях холста...
		var fx := (float(used_rect.position.x) + float(used_rect.size.x) * 0.5) / float(canvas_w)
		var fy := (float(used_rect.position.y) + float(used_rect.size.y) * 0.5) / float(canvas_h)
		# ...переводим в пиксели того прямоугольника, в который рисунок вписан:
		# иконка центрируется в обёртке, поэтому смещение центра рисунка от
		# центра обёртки = (доля центра - 0.5) * размер иконки
		return Vector2((fx - 0.5) * drawn_size.x, (fy - 0.5) * drawn_size.y)


static func make_currency_icon(letter: String, body_color: Color, icon_size: float = CURRENCY_ICON_SIZE, outline_letter: bool = false, shiny: bool = false, rim_color: Color = Color.WHITE, letter_material: ShaderMaterial = null) -> Control:
		# Возвращает готовый Control: круг с каймой и буквой по центру.
		# v19: SHRINK_CENTER по обеим осям — значок НЕ растягивается до высоты
		# строки, в которой лежит (в обменнике и ценниках строки выше значка,
		# и раньше из круга получался овал). Контейнер сам квадратный, поэтому
		# круг с радиусом «половина стороны» остаётся идеальной окружностью.
		# v44: rim_color — цвет каймы (у серебра/золота тёмный контур металла),
		# letter_material — ShaderMaterial вертикального градиента буквы.
		var holder := Control.new()
		holder.custom_minimum_size = Vector2(icon_size, icon_size)
		holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var circle := Panel.new()
		circle.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var circle_style := StyleBoxFlat.new()
		circle_style.bg_color = body_color
		circle_style.border_color = rim_color
		# v29: кайма В ДВА РАЗА ТОНЬШЕ (было 0.11 размера) — монета выглядит
		# аккуратнее, и блик не съедается толстой белой полосой по краю.
		circle_style.set_border_width_all(maxi(1, roundi(icon_size * 0.05)))
		circle_style.set_corner_radius_all(roundi(icon_size * 0.5))
		circle.add_theme_stylebox_override("panel", circle_style)
		circle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# v29: БЛЕСК металлических монет (серебро, золото): светлый полумесяц
		# сверху, точечный отблеск и мягкая тень снизу. Рисуется прямо в круге
		# через draw-сигнал — никакие текстуры не нужны.
		if shiny:
				circle.resized.connect(circle.queue_redraw)
				circle.draw.connect(func() -> void:
						var radius := minf(circle.size.x, circle.size.y) * 0.5
						if radius <= 2.0:
								return
						var center := circle.size * 0.5
						# Нижняя глубина: тёмный полумесяц по нижнему краю.
						circle.draw_circle(center + Vector2(0.0, radius * 0.16), radius * 0.86, body_color.darkened(0.18))
						circle.draw_circle(center + Vector2(0.0, radius * 0.10), radius * 0.84, body_color)
						# Верхний блик: светлый полумесяц по верхнему краю.
						circle.draw_circle(center + Vector2(0.0, -radius * 0.22), radius * 0.60, Color(1.0, 1.0, 1.0, 0.30))
						circle.draw_circle(center + Vector2(0.0, -radius * 0.13), radius * 0.57, body_color)
						# Точечный отблеск.
						circle.draw_circle(center + Vector2(-radius * 0.38, -radius * 0.42), radius * 0.11, Color(1.0, 1.0, 1.0, 0.6))
				)
		holder.add_child(circle)
		if shiny:
				# v52: живой БЛЕСК — бегущая световая полоса по маске круга.
				var shine_rect := ColorRect.new()
				shine_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				shine_rect.material = _currency_shine_material()
				shine_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
				holder.add_child(shine_rect)
		var letter_label := Label.new()
		letter_label.text = letter
		letter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		letter_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		letter_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		var font := currency_font()
		if font != null:
				letter_label.add_theme_font_override("font", font)
		var letter_font_size := clampi(roundi(icon_size * 0.62), 8, 64)
		letter_label.add_theme_font_size_override("font_size", letter_font_size)
		letter_label.add_theme_color_override("font_color", Color.WHITE)
		# v37: буква ЦЕНТРИРУЕТСЯ ПО ВИЗИУАЛЬНОМУ ЦЕНТРУ ЗНАКА. Label центрирует
		# строку (подъём + спуск шрифта), а у ЗАГЛАВНОЙ буквы «хвостовая» часть
		# строки пустая — знак «B» съезжает вверх мимо центра монеты. Сдвигаем
		# строку вниз на (спуск - подъём + высота заглавной) / 2.
		var metrics_font := font if font != null else ThemeDB.fallback_font
		var ascent := metrics_font.get_ascent(letter_font_size)
		var descent := metrics_font.get_descent(letter_font_size)
		var cap_height := letter_font_size * 0.72
		var letter_shift := (descent - ascent + cap_height) * 0.5
		letter_shift = clampf(letter_shift, -icon_size * 0.2, icon_size * 0.2)
		letter_label.offset_top = letter_shift
		letter_label.offset_bottom = letter_shift
		if outline_letter:
				# На светлом металле (серебро, золото) буква с тёмной окантовкой.
				letter_label.add_theme_color_override("font_outline_color", CURRENCY_LETTER_OUTLINE)
				letter_label.add_theme_constant_override("outline_size", maxi(2, roundi(icon_size * 0.14)))
		letter_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# v45: ШЕЙДЕРНЫЙ МАТЕРИАЛ БУКВЫ теперь РЕАЛЬНО применяется:
		# раньше параметр letter_material принимался, но нигде не
		# использовался — из-за этого «цвета монет не поменялись».
		if letter_material != null:
				letter_label.material = letter_material
		holder.add_child(letter_label)
		return holder

# v37: универсальный фрагмент карты — ДИАГОНАЛЬНАЯ ПОЛОСА (форма фрагмента
# на разметке карты), окрашенная в цвет уровня: обычные — чёрный,
# серебряные — серебро, золотые — золото. Никаких текстур не нужно.
# v39: форма ПРАВИЛЬНАЯ — обе диагональные границы ПАРАЛЛЕЛЬНЫ (как полосы
# разметки карты: поднимаются вправо на 26px при ширине 200), пропорции
# соответствуют полосе карты 200x280 (пять полос на карту).
static func make_fragment_shape_icon(tint: Color, icon_size: Vector2 = Vector2(78.0, 34.0)) -> Control:
		var holder := Control.new()
		holder.custom_minimum_size = icon_size
		holder.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		holder.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.draw.connect(func() -> void:
				var w := holder.size.x
				var h := holder.size.y
				if w <= 2.0 or h <= 2.0:
						return
				var margin := maxf(2.0, h * 0.12)
				# Наклон диагонали — как у полосы разметки карты: 26px на 200px ширины.
				var slope := w * 0.13
				var y_top := margin
				var y_bottom := h - margin
				var left := w * 0.08
				var right := maxf(left + slope + 4.0, w * 0.92 - slope)
				var points := PackedVector2Array([
						Vector2(left, y_bottom),
						Vector2(left + slope, y_top),
						Vector2(right + slope, y_top),
						Vector2(right, y_bottom),
				])
				# Диагональная полоса фрагмента с тёмной окантовкой по контуру.
				holder.draw_polygon(points, PackedColorArray([tint]))
				var outline := PackedVector2Array(points)
				outline.append(points[0])
				holder.draw_polyline(outline, Color(1.0, 1.0, 1.0, 0.55), 1.6, true)
		)
		holder.resized.connect(holder.queue_redraw)
		return holder

static func make_bbucks_icon(icon_size: float = CURRENCY_ICON_SIZE) -> Control:
		# B-баксы: чёрный круг, белая «B», белая кайма.
		return make_currency_icon("B", CURRENCY_BBUCKS_COLOR, icon_size)

static func make_silver_icon(icon_size: float = CURRENCY_ICON_SIZE) -> Control:
		# Серебро: серебристый металлический круг С БЛЕСКОМ (v29), тёмная
		# серебряная кайма и СЕРЕБРЯНЫЙ ГРАДИЕНТ буквы (v45 — оформление
		# из задания: тёмно-серый/серебряный контур + градиентная буква).
		return make_currency_icon("B", CURRENCY_SILVER_COLOR, icon_size, true, true, CURRENCY_SILVER_RIM, _currency_letter_material(CURRENCY_SILVER_COLOR, icon_size))

static func make_gold_icon(icon_size: float = CURRENCY_ICON_SIZE) -> Control:
		# Золото: золотой металлический круг С БЛЕСКОМ (v29), ТЁМНАЯ ЗОЛОТАЯ
		# кайма и ЗОЛОТОЙ ГРАДИЕНТ буквы (v45 — оформление из задания).
		return make_currency_icon("B", CURRENCY_GOLD_COLOR, icon_size, true, true, CURRENCY_GOLD_RIM, _currency_letter_material(CURRENCY_GOLD_COLOR, icon_size))

static func make_material_icon(icon_size: float = CURRENCY_ICON_SIZE) -> Control:
		# Материя: тёмно-зелёный круг, белая «M», белая кайма.
		return make_currency_icon("M", CURRENCY_MATERIAL_COLOR, icon_size)


static func panel_style(bg: Color = COLOR_PANEL, radius: int = 20, border: Color = COLOR_LINE, border_width: int = 1) -> StyleBoxFlat:
		var style := StyleBoxFlat.new()
		style.bg_color = bg
		style.set_corner_radius_all(radius)
		style.set_border_width_all(border_width)
		style.border_color = border
		return style


static func add_lamp(parent: Control, top_right: bool, radius: float, strength: float = 0.06) -> void:
		# Мягкий свет «лампы» у края экрана — как radial-gradient в референсе.
		if parent == null:
				return
		var glow := TextureRect.new()
		var gradient := Gradient.new()
		gradient.colors = PackedColorArray([Color(1.0, 0.965, 0.895, strength), Color(1.0, 0.965, 0.895, 0.0)])
		var texture := GradientTexture2D.new()
		texture.gradient = gradient
		texture.fill = GradientTexture2D.FILL_RADIAL
		texture.fill_from = Vector2(0.5, 0.5)
		texture.fill_to = Vector2(0.5, 0.0)
		texture.width = 256
		texture.height = 256
		glow.texture = texture
		glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		glow.stretch_mode = TextureRect.STRETCH_SCALE
		glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		glow.z_index = -4
		var span := radius * 2.0
		glow.size = Vector2(span, span)
		if top_right:
				glow.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
				glow.offset_left = -span * 0.9
				glow.offset_right = span * 0.9
				glow.offset_top = -span * 0.75
				glow.offset_bottom = span * 0.75
		else:
				glow.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
				glow.offset_left = -span * 0.75
				glow.offset_right = span * 0.75
				glow.offset_top = -span * 0.8
				glow.offset_bottom = span * 0.8
		parent.add_child(glow)

# --- Стандартный красивый фон экранов ----------------------------------------
# Вертикальный градиент глубокого графита с тёплым светом у верхнего правого
# угла и холодным — у нижнего левого (мотив «лампы»). Фон ставится ПОД
# содержимое экрана; если пользователь выбрал своё фоновое изображение,
# оно рисуется поверх градиента (см. Global._apply_background_image).
static var _standard_background_texture: GradientTexture2D = null

static func standard_background_texture() -> GradientTexture2D:
		if _standard_background_texture == null:
				var gradient := Gradient.new()
				# v109: ФОН — МЕТАЛЛИЧЕСКИЙ (отзыв «металлический эффект — на панелях,
				# и на фоне, он слишком плоский»): полосы металлического блика
				# (верх-свет → блик-полоса → тёмный низ), 6 остановок вместо 3.
				gradient.offsets = PackedFloat32Array([0.0, 0.08, 0.18, 0.40, 0.65, 1.0])
				gradient.colors = PackedColorArray([
						Color(0.108, 0.108, 0.140),
						Color(0.086, 0.086, 0.114),
						Color(0.098, 0.098, 0.128),
						Color(0.058, 0.058, 0.079),
						Color(0.040, 0.040, 0.056),
						Color(0.022, 0.022, 0.032),
				])
				gradient.colors = PackedColorArray([
						Color(0.086, 0.086, 0.11),
						Color(0.055, 0.055, 0.075),
						Color(0.024, 0.024, 0.034),
				])
				var texture := GradientTexture2D.new()
				texture.gradient = gradient
				texture.fill_from = Vector2(0.0, 0.0)
				texture.fill_to = Vector2(0.0, 1.0)
				texture.width = 64
				texture.height = 64
				_standard_background_texture = texture
		return _standard_background_texture

static func add_standard_background(background_control: Control) -> void:
		# Кладёт стандартный красивый фон внутрь подложки экрана. Вызывать сразу
		# после создания подложки и ДО register_ui_screen: выбранное пользователем
		# изображение добавится поверх градиента.
		# Подложка НЕПРОНИЦАЕМА: градиент полностью непрозрачный, а мышь
		# перехватывается — клики не «просачиваются» к экранам под текущим.
		if background_control == null:
				return
		background_control.mouse_filter = Control.MOUSE_FILTER_STOP
		var gradient_rect := TextureRect.new()
		gradient_rect.name = "StandardBackground"
		gradient_rect.texture = standard_background_texture()
		gradient_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gradient_rect.stretch_mode = TextureRect.STRETCH_SCALE
		gradient_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		gradient_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		gradient_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		background_control.add_child(gradient_rect)
		add_lamp(background_control, true, 420.0, 0.06)
		add_lamp(background_control, false, 380.0, 0.035)

static func make_theme() -> Theme:
		# Тема по умолчанию для всех меню: монохромные прозрачные кнопки с
		# тонкой рамкой (инверсия при наведении), светлый текст, тёмные панели,
		# строгие вкладки, минималистичные скроллбары и поля ввода.
		if _theme != null:
				return _theme
		var theme := Theme.new()
		var body := body_font()
		var light := body_light_font()
		if body != null:
				theme.default_font = body
		theme.default_font_size = 15

		# --- Button: НОВЫЙ ЕДИНЫЙ ДИЗАЙН КНОПОК ВСЕЙ ИГРЫ ---
		# Тёмная «пилюля» с мягкой тенью; при наведении — тёплое золотое
		# свечение рамки, при нажатии — глубокий прижим. Прежние стили
		# (прозрачные рамки и «металлические пластины») полностью убраны.
		var button_normal := StyleBoxFlat.new()
		button_normal.bg_color = Color(0.10, 0.10, 0.125)
		button_normal.set_border_width_all(1)
		button_normal.border_color = Color(1.0, 1.0, 1.0, 0.16)
		button_normal.set_corner_radius_all(10)
		button_normal.content_margin_left = 18.0
		button_normal.content_margin_right = 18.0
		button_normal.content_margin_top = 9.0
		button_normal.content_margin_bottom = 9.0
		button_normal.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
		button_normal.shadow_size = 6
		button_normal.shadow_offset = Vector2(0.0, 2.0)
		theme.set_stylebox("normal", "Button", button_normal)
		var button_hover := button_normal.duplicate() as StyleBoxFlat
		button_hover.bg_color = Color(0.165, 0.145, 0.10)
		button_hover.border_color = Color(1.0, 0.82, 0.42, 0.9)
		theme.set_stylebox("hover", "Button", button_hover)
		var button_pressed := button_normal.duplicate() as StyleBoxFlat
		button_pressed.bg_color = Color(0.05, 0.05, 0.07)
		button_pressed.border_color = Color(1.0, 0.72, 0.30, 0.8)
		button_pressed.shadow_color = Color(0.0, 0.0, 0.0, 0.2)
		theme.set_stylebox("pressed", "Button", button_pressed)
		var button_disabled := button_normal.duplicate() as StyleBoxFlat
		button_disabled.bg_color = Color(0.075, 0.075, 0.09)
		button_disabled.border_color = Color(1.0, 1.0, 1.0, 0.07)
		button_disabled.shadow_color = Color(0.0, 0.0, 0.0, 0.0)
		theme.set_stylebox("disabled", "Button", button_disabled)
		theme.set_stylebox("focus", "Button", StyleBoxEmpty.new())
		theme.set_color("font_color", "Button", COLOR_TEXT)
		theme.set_color("font_hover_color", "Button", Color(1.0, 0.87, 0.55))
		theme.set_color("font_pressed_color", "Button", Color(0.95, 0.78, 0.45))
		theme.set_color("font_focus_color", "Button", COLOR_TEXT)
		theme.set_color("font_disabled_color", "Button", COLOR_MUTED)
		theme.set_font_size("font_size", "Button", 14)

		# --- Label ---
		if light != null:
				theme.set_font("font", "Label", light)
		theme.set_color("font_color", "Label", COLOR_TEXT)
		theme.set_font_size("font_size", "Label", 15)

		# --- Panel / PanelContainer ---
		theme.set_stylebox("panel", "Panel", panel_style())
		theme.set_stylebox("panel", "PanelContainer", panel_style())

		# --- LineEdit ---
		var edit_normal := StyleBoxFlat.new()
		edit_normal.bg_color = COLOR_PANEL_2
		edit_normal.set_corner_radius_all(4)
		edit_normal.set_border_width_all(1)
		edit_normal.border_color = COLOR_LINE
		edit_normal.content_margin_left = 10.0
		edit_normal.content_margin_right = 10.0
		edit_normal.content_margin_top = 7.0
		edit_normal.content_margin_bottom = 7.0
		theme.set_stylebox("normal", "LineEdit", edit_normal)
		var edit_focus := edit_normal.duplicate() as StyleBoxFlat
		edit_focus.border_color = COLOR_LINE_STRONG
		theme.set_stylebox("focus", "LineEdit", edit_focus)
		theme.set_color("font_color", "LineEdit", COLOR_TEXT)
		theme.set_color("caret_color", "LineEdit", COLOR_TEXT)
		theme.set_color("font_placeholder_color", "LineEdit", COLOR_MUTED)

		# --- ProgressBar: тонкая линия ---
		var progress_background := StyleBoxFlat.new()
		progress_background.bg_color = COLOR_PANEL_2
		progress_background.set_corner_radius_all(4)
		progress_background.set_border_width_all(1)
		progress_background.border_color = COLOR_LINE
		theme.set_stylebox("background", "ProgressBar", progress_background)
		var progress_fill := StyleBoxFlat.new()
		progress_fill.bg_color = COLOR_TEXT
		progress_fill.set_corner_radius_all(4)
		theme.set_stylebox("fill", "ProgressBar", progress_fill)

		# --- TabContainer: вкладки с нижним подчёркиванием (как в референсе) ---
		theme.set_stylebox("panel", "TabContainer", StyleBoxEmpty.new())
		var tab_selected := StyleBoxFlat.new()
		tab_selected.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		tab_selected.border_color = COLOR_TEXT
		tab_selected.border_width_bottom = 2
		tab_selected.content_margin_left = 14.0
		tab_selected.content_margin_right = 14.0
		tab_selected.content_margin_top = 8.0
		tab_selected.content_margin_bottom = 10.0
		theme.set_stylebox("tab_selected", "TabContainer", tab_selected)
		var tab_unselected := tab_selected.duplicate() as StyleBoxFlat
		tab_unselected.border_color = Color(1.0, 1.0, 1.0, 0.0)
		theme.set_stylebox("tab_unselected", "TabContainer", tab_unselected)
		var tab_hovered := tab_unselected.duplicate() as StyleBoxFlat
		tab_hovered.border_color = COLOR_LINE_STRONG
		theme.set_stylebox("tab_hovered", "TabContainer", tab_hovered)
		theme.set_stylebox("tab_disabled", "TabContainer", tab_unselected)
		theme.set_stylebox("tab_focus", "TabContainer", StyleBoxEmpty.new())
		theme.set_color("font_selected_color", "TabContainer", COLOR_TEXT)
		theme.set_color("font_unselected_color", "TabContainer", COLOR_MUTED)
		theme.set_color("font_hovered_color", "TabContainer", COLOR_TEXT)
		theme.set_color("font_disabled_color", "TabContainer", COLOR_MUTED)

		# --- CheckBox ---
		theme.set_color("font_color", "CheckBox", COLOR_TEXT)
		theme.set_color("font_hover_color", "CheckBox", COLOR_TEXT)

		# --- Скроллбары: тонкие, монохромные ---
		for scrollbar_type in ["VScrollBar", "HScrollBar"]:
				var track := StyleBoxFlat.new()
				track.bg_color = Color(1.0, 1.0, 1.0, 0.04)
				track.set_corner_radius_all(5)
				theme.set_stylebox("scroll", scrollbar_type, track)
				var grabber := StyleBoxFlat.new()
				grabber.bg_color = Color(1.0, 1.0, 1.0, 0.16)
				grabber.set_corner_radius_all(5)
				theme.set_stylebox("grabber", scrollbar_type, grabber)
				var grabber_highlight := grabber.duplicate() as StyleBoxFlat
				grabber_highlight.bg_color = Color(1.0, 1.0, 1.0, 0.28)
				theme.set_stylebox("grabber_highlight", scrollbar_type, grabber_highlight)
				var grabber_pressed := grabber.duplicate() as StyleBoxFlat
				grabber_pressed.bg_color = Color(1.0, 1.0, 1.0, 0.4)
				theme.set_stylebox("grabber_pressed", scrollbar_type, grabber_pressed)

		# --- PopupMenu (выпадающие списки) ---
		var popup_panel := panel_style(COLOR_PANEL_2, 8)
		popup_panel.content_margin_top = 6.0
		popup_panel.content_margin_bottom = 6.0
		theme.set_stylebox("panel", "PopupMenu", popup_panel)
		var popup_hover := StyleBoxFlat.new()
		popup_hover.bg_color = Color(1.0, 1.0, 1.0, 0.08)
		theme.set_stylebox("hover", "PopupMenu", popup_hover)
		theme.set_color("font_color", "PopupMenu", COLOR_TEXT)
		theme.set_color("font_hover_color", "PopupMenu", COLOR_TEXT)
		theme.set_color("font_disabled_color", "PopupMenu", COLOR_MUTED)

		# --- Подсказки (tooltip) ---
		theme.set_stylebox("panel", "TooltipPanel", panel_style(COLOR_PANEL_2, 6, COLOR_LINE_STRONG))
		theme.set_color("font_color", "TooltipLabel", COLOR_TEXT)

		# --- Разделители ---
		var separator := StyleBoxFlat.new()
		separator.bg_color = COLOR_LINE
		separator.content_margin_top = 7.0
		separator.content_margin_bottom = 7.0
		theme.set_stylebox("separator", "HSeparator", separator)
		theme.set_stylebox("separator", "VSeparator", separator)

		_theme = theme
		return theme

# --- Варианты дизайна карт ---------------------------------------------------
# Переосмысления классического оформления карты. Вариант меняет ТОЛЬКО
# оформление: подложку, рамку, радиусы, цвета значков атаки/защиты и
# подписей. Позиции всех элементов, размеры и кнопки карты остаются прежними.
# Ключи совпадают с ключами per-card visual_theme карты (CardData), поэтому
# индивидуальные настройки конкретной карты по-прежнему имеют приоритет.
# v37: добавлены режим «ПО ФОНУ КАРТ» (auto — схема подбирается по
# основному цвету фона обложки), ЧЁРНАЯ и БЕЛАЯ темы карт.
# v42: пять ЯРКИХ насыщенных тем (алый/апельсин/токсик/лазурь/магента)
# заменили прошлогодний неоновый набор. Металлический блик теперь
# НЕОТКЛЮЧАЕМ для всех схем (см. Global.make_metallic_stylebox).
const CARD_DESIGN_VARIANT_ORDER: Array[String] = ["classic", "black", "white", "onyx", "ivory", "gilt", "crimson", "emerald", "sapphire", "scarlet", "tangerine", "toxic", "azure", "magenta", "gold", "silver"]
const CARD_DESIGN_VARIANTS: Dictionary = {
		# v32: схема отличается от «классической» ТОЛЬКО ЦВЕТАМИ.
		# Формы, размеры и положение панелей, значков и текстов у всех
		# схем одинаковы (radius 10 / width 3 / badge 8, как в классике).
		"classic": {
				"name": "classic",
				# v44: стандартный фон карты — БЕЛЫЙ (был серый 0.94).
				"frame_fill": Color(0.985, 0.985, 0.985),
				"frame_border": Color(0.48, 0.49, 0.52),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.055, 0.060, 0.070),
				"attack_frame": Color(0.88, 0.72, 0.38),
				"attack_text": Color(1.0, 0.93, 0.76),
				"attack_text_outline": Color(0.025, 0.020, 0.014),
				"defense_background": Color(0.96, 0.95, 0.91),
				"defense_frame": Color(0.88, 0.72, 0.38),
				"defense_text": Color(0.88, 0.65, 0.22),
				"defense_text_outline": Color(0.025, 0.020, 0.014),
				"card_text": Color(1.0, 0.91, 0.66),
				"card_text_outline": Color(0.018, 0.016, 0.014),
		},
		"black": {
				# v38: ЧЁРНАЯ тема — строго ЧЁРНО-БЕЛЫЕ чистые серые, БЕЗ металла
				# (плоский стиль в Global.make_metallic_stylebox) и БЕЗ
				# полупрозрачности: все панели полностью непрозрачные.
				"name": "black",
				"frame_fill": Color(0.04, 0.04, 0.04, 1.0),
				"frame_border": Color(0.72, 0.72, 0.72),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.02, 0.02, 0.02, 1.0),
				"attack_frame": Color(0.80, 0.80, 0.80),
				"attack_text": Color(0.96, 0.96, 0.96),
				"attack_text_outline": Color(0.0, 0.0, 0.0, 0.9),
				"defense_background": Color(0.10, 0.10, 0.10, 1.0),
				"defense_frame": Color(0.68, 0.68, 0.68),
				"defense_text": Color(0.92, 0.92, 0.92),
				"defense_text_outline": Color(0.0, 0.0, 0.0, 0.9),
				"card_text": Color(0.94, 0.94, 0.94),
				"card_text_outline": Color(0.0, 0.0, 0.0, 0.9),
				"ability_frame": Color(0.68, 0.68, 0.68),
				"ability_background": Color(0.10, 0.10, 0.10, 1.0),
				"ability_text": Color(0.94, 0.94, 0.94),
				"defense_button_frame": Color(0.68, 0.68, 0.68),
				"defense_button_background": Color(0.10, 0.10, 0.10, 1.0),
				"defense_button_text": Color(0.92, 0.92, 0.92),
				"xp_track": Color(0.0, 0.0, 0.0, 0.55),
				"xp_fill": Color(0.80, 0.80, 0.80),
		},
		"white": {
				# v38: БЕЛАЯ тема — строго БЕЛО-ЧЁРНЫЕ чистые серые, БЕЗ металла
				# (плоский стиль в Global.make_metallic_stylebox) и БЕЗ
				# полупрозрачности: все панели полностью непрозрачные.
				"name": "white",
				"frame_fill": Color(0.98, 0.98, 0.98, 1.0),
				"frame_border": Color(0.55, 0.55, 0.55),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.90, 0.90, 0.90, 1.0),
				"attack_frame": Color(0.30, 0.30, 0.30),
				"attack_text": Color(0.10, 0.10, 0.10),
				"attack_text_outline": Color(0.98, 0.98, 0.98, 0.8),
				"defense_background": Color(0.80, 0.80, 0.80, 1.0),
				"defense_frame": Color(0.24, 0.24, 0.24),
				"defense_text": Color(0.08, 0.08, 0.08),
				"defense_text_outline": Color(0.98, 0.98, 0.98, 0.8),
				"card_text": Color(0.10, 0.10, 0.10),
				"card_text_outline": Color(0.98, 0.98, 0.98, 0.8),
				"ability_frame": Color(0.30, 0.30, 0.30),
				"ability_background": Color(0.90, 0.90, 0.90, 1.0),
				"ability_text": Color(0.10, 0.10, 0.10),
				"defense_button_frame": Color(0.24, 0.24, 0.24),
				"defense_button_background": Color(0.80, 0.80, 0.80, 1.0),
				"defense_button_text": Color(0.08, 0.08, 0.08),
				"xp_track": Color(0.30, 0.30, 0.30, 0.4),
				"xp_fill": Color(0.30, 0.30, 0.30),
		},
		"onyx": {
				# Чёрный оникс: графитовая подложка, тёплое серебро рамки.
				# АТАКА — тёплый графит с золотом; ЗАЩИТА — холодный графит
				# с серебром: разные, но сочетающиеся тона.
				# v31: схема меняет ТОЛЬКО цвета — формы значков задает настройка
				# «КРУГЛЫЕ ПАНЕЛИ», а не пресет.
				"name": "black_onyx",
				"frame_fill": Color(0.062, 0.064, 0.075, 0.90),
				"frame_border": Color(0.55, 0.56, 0.60),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.14, 0.115, 0.075, 0.88),
				"attack_frame": Color(0.85, 0.68, 0.32),
				"attack_text": Color(1.0, 0.93, 0.76),
				"attack_text_outline": Color(0.0, 0.0, 0.0, 0.9),
				"defense_background": Color(0.155, 0.175, 0.215, 0.88),
				"defense_frame": Color(0.78, 0.82, 0.90),
				"defense_text": Color(0.90, 0.93, 0.98),
				"defense_text_outline": Color(0.0, 0.0, 0.0, 0.9),
				"card_text": Color(0.96, 0.90, 0.72),
				"card_text_outline": Color(0.0, 0.0, 0.0, 0.9),
				"ability_frame": Color(0.85, 0.68, 0.32),
				"ability_background": Color(0.14, 0.115, 0.075, 0.88),
				"ability_text": Color(1.0, 0.93, 0.76),
				"defense_button_frame": Color(0.78, 0.82, 0.90),
				"defense_button_background": Color(0.155, 0.175, 0.215, 0.88),
				"defense_button_text": Color(0.90, 0.93, 0.98),
				"xp_track": Color(0.0, 0.0, 0.0, 0.55),
				"xp_fill": Color(0.85, 0.68, 0.32),
		},
		"ivory": {
				# Слоновая кость: тёплая светлая подложка, бронзовая рамка.
				# АТАКА — чернильно-коричневая панель; ЗАЩИТА — кремовый пергамент:
				# тёмное против светлого в одной гамме.
				"name": "ivory",
				"frame_fill": Color(0.93, 0.90, 0.82, 0.90),
				"frame_border": Color(0.42, 0.34, 0.22),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.22, 0.16, 0.09, 0.88),
				"attack_frame": Color(0.42, 0.34, 0.22),
				"attack_text": Color(0.98, 0.92, 0.74),
				"attack_text_outline": Color(0.0, 0.0, 0.0, 0.8),
				"defense_background": Color(0.90, 0.865, 0.78, 0.88),
				"defense_frame": Color(0.55, 0.44, 0.26),
				"defense_text": Color(0.30, 0.22, 0.10),
				"defense_text_outline": Color(0.98, 0.95, 0.85, 0.8),
				"card_text": Color(0.14, 0.11, 0.07),
				"card_text_outline": Color(0.95, 0.92, 0.84, 0.75),
				"ability_frame": Color(0.42, 0.34, 0.22),
				"ability_background": Color(0.22, 0.16, 0.09, 0.88),
				"ability_text": Color(0.98, 0.92, 0.74),
				"defense_button_frame": Color(0.55, 0.44, 0.26),
				"defense_button_background": Color(0.90, 0.865, 0.78, 0.88),
				"defense_button_text": Color(0.30, 0.22, 0.10),
				"xp_track": Color(0.30, 0.22, 0.10, 0.35),
				"xp_fill": Color(0.55, 0.40, 0.18),
		},
		"gilt": {
				# Золочёный: графитовая подложка с широкой золотой рамкой.
				# АТАКА — янтарно-золотая панель; ЗАЩИТА — сине-графитовая
				# с золотой каймой: холод-тепло на одной рамке.
				"name": "gilt",
				"frame_fill": Color(0.10, 0.098, 0.11, 0.90),
				"frame_border": Color(0.78, 0.63, 0.28),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.24, 0.18, 0.07, 0.88),
				"attack_frame": Color(0.90, 0.74, 0.32),
				"attack_text": Color(1.0, 0.95, 0.80),
				"attack_text_outline": Color(0.05, 0.04, 0.02),
				"defense_background": Color(0.115, 0.145, 0.20, 0.88),
				"defense_frame": Color(0.85, 0.70, 0.30),
				"defense_text": Color(0.96, 0.88, 0.62),
				"defense_text_outline": Color(0.05, 0.04, 0.02),
				"card_text": Color(0.98, 0.90, 0.60),
				"card_text_outline": Color(0.05, 0.04, 0.02),
				"ability_frame": Color(0.90, 0.74, 0.32),
				"ability_background": Color(0.24, 0.18, 0.07, 0.88),
				"ability_text": Color(1.0, 0.95, 0.80),
				"defense_button_frame": Color(0.85, 0.70, 0.30),
				"defense_button_background": Color(0.115, 0.145, 0.20, 0.88),
				"defense_button_text": Color(0.96, 0.88, 0.62),
				"xp_track": Color(0.0, 0.0, 0.0, 0.55),
				"xp_fill": Color(0.90, 0.74, 0.32),
		},
		"crimson": {
				# Багряный: тёмно-красное поле, бронзовая рамка.
				# АТАКА — рдяная тёмно-красная панель; ЗАЩИТА — светлый пергамент
				# с бронзовой каймой.
				"name": "crimson",
				"frame_fill": Color(0.11, 0.035, 0.045, 0.90),
				"frame_border": Color(0.62, 0.36, 0.22),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.30, 0.055, 0.075, 0.88),
				"attack_frame": Color(0.92, 0.46, 0.36),
				"attack_text": Color(1.0, 0.90, 0.82),
				"attack_text_outline": Color(0.06, 0.01, 0.02),
				"defense_background": Color(0.92, 0.86, 0.78, 0.88),
				"defense_frame": Color(0.62, 0.36, 0.22),
				"defense_text": Color(0.36, 0.16, 0.10),
				"defense_text_outline": Color(0.97, 0.92, 0.85, 0.8),
				"card_text": Color(1.0, 0.86, 0.76),
				"card_text_outline": Color(0.07, 0.015, 0.02),
				"ability_frame": Color(0.92, 0.46, 0.36),
				"ability_background": Color(0.30, 0.055, 0.075, 0.88),
				"ability_text": Color(1.0, 0.90, 0.82),
				"defense_button_frame": Color(0.62, 0.36, 0.22),
				"defense_button_background": Color(0.92, 0.86, 0.78, 0.88),
				"defense_button_text": Color(0.36, 0.16, 0.10),
				"xp_track": Color(0.07, 0.015, 0.02, 0.55),
				"xp_fill": Color(0.92, 0.46, 0.36),
		},
		"emerald": {
				# Изумруд: глубокая зелень, бронзовая рамка.
				# АТАКА — тёмная изумрудная панель; ЗАЩИТА — светлый фисташковый
				# пергамент с зелёной каймой: светлое против тёмного.
				"name": "emerald",
				"frame_fill": Color(0.045, 0.10, 0.07, 0.90),
				"frame_border": Color(0.36, 0.62, 0.44),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.05, 0.19, 0.12, 0.88),
				"attack_frame": Color(0.62, 0.86, 0.52),
				"attack_text": Color(0.92, 1.0, 0.86),
				"attack_text_outline": Color(0.01, 0.05, 0.03),
				"defense_background": Color(0.84, 0.90, 0.78, 0.88),
				"defense_frame": Color(0.24, 0.50, 0.30),
				"defense_text": Color(0.10, 0.30, 0.16),
				"defense_text_outline": Color(0.92, 0.97, 0.85, 0.8),
				"card_text": Color(0.86, 0.98, 0.80),
				"card_text_outline": Color(0.01, 0.05, 0.03),
				"ability_frame": Color(0.62, 0.86, 0.52),
				"ability_background": Color(0.05, 0.19, 0.12, 0.88),
				"ability_text": Color(0.92, 1.0, 0.86),
				"defense_button_frame": Color(0.24, 0.50, 0.30),
				"defense_button_background": Color(0.84, 0.90, 0.78, 0.88),
				"defense_button_text": Color(0.10, 0.30, 0.16),
				"xp_track": Color(0.01, 0.05, 0.03, 0.55),
				"xp_fill": Color(0.62, 0.86, 0.52),
		},
		"sapphire": {
				# Сапфир: синее поле, серебряная рамка.
				# АТАКА — глубокая тёмно-синяя панель; ЗАЩИТА — светлая ледяная
				# с синей каймой: ночь и лёд в одной гамме.
				"name": "sapphire",
				"frame_fill": Color(0.05, 0.075, 0.13, 0.90),
				"frame_border": Color(0.62, 0.70, 0.86),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.10, 0.16, 0.32, 0.88),
				"attack_frame": Color(0.70, 0.80, 0.98),
				"attack_text": Color(0.92, 0.95, 1.0),
				"attack_text_outline": Color(0.01, 0.02, 0.05),
				"defense_background": Color(0.85, 0.88, 0.95, 0.88),
				"defense_frame": Color(0.30, 0.44, 0.68),
				"defense_text": Color(0.10, 0.18, 0.36),
				"defense_text_outline": Color(0.95, 0.97, 1.0, 0.8),
				"card_text": Color(0.88, 0.92, 1.0),
				"card_text_outline": Color(0.01, 0.02, 0.05),
				"ability_frame": Color(0.70, 0.80, 0.98),
				"ability_background": Color(0.10, 0.16, 0.32, 0.88),
				"ability_text": Color(0.92, 0.95, 1.0),
				"defense_button_frame": Color(0.30, 0.44, 0.68),
				"defense_button_background": Color(0.85, 0.88, 0.95, 0.88),
				"defense_button_text": Color(0.10, 0.18, 0.36),
				"xp_track": Color(0.01, 0.02, 0.05, 0.55),
				"xp_fill": Color(0.70, 0.80, 0.98),
		},
		"scarlet": {
				# v42: ЯРКИЕ ТЕМЫ — «АЛЫЙ»: насыщенный красный на тёмной
				# винной подложке, защита — светлая розово-пергаментная.
				"name": "АЛЫЙ",
				"frame_fill": Color(0.30, 0.02, 0.05, 0.94),
				"frame_border": Color(1.0, 0.22, 0.28),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.55, 0.04, 0.10, 0.92),
				"attack_frame": Color(1.0, 0.42, 0.45),
				"attack_text": Color(1.0, 0.93, 0.92),
				"attack_text_outline": Color(0.12, 0.01, 0.02),
				"defense_background": Color(0.99, 0.87, 0.86, 0.90),
				"defense_frame": Color(0.78, 0.12, 0.16),
				"defense_text": Color(0.45, 0.05, 0.07),
				"defense_text_outline": Color(1.0, 0.93, 0.92, 0.8),
				"card_text": Color(1.0, 0.90, 0.88),
				"card_text_outline": Color(0.12, 0.01, 0.02),
				"ability_frame": Color(1.0, 0.42, 0.45),
				"ability_background": Color(0.55, 0.04, 0.10, 0.92),
				"ability_text": Color(1.0, 0.93, 0.92),
				"defense_button_frame": Color(0.78, 0.12, 0.16),
				"defense_button_background": Color(0.99, 0.87, 0.86, 0.90),
				"defense_button_text": Color(0.45, 0.05, 0.07),
				"xp_track": Color(0.12, 0.01, 0.02, 0.55),
				"xp_fill": Color(1.0, 0.42, 0.45),
		},
		"tangerine": {
				# v42: ЯРКИЕ ТЕМЫ — «АПЕЛЬСИН»: сочный оранжевый на тёмной
				# медовой подложке, защита — светлая кремово-медовая.
				"name": "АПЕЛЬСИН",
				"frame_fill": Color(0.32, 0.11, 0.01, 0.94),
				"frame_border": Color(1.0, 0.55, 0.10),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.60, 0.24, 0.02, 0.92),
				"attack_frame": Color(1.0, 0.66, 0.28),
				"attack_text": Color(1.0, 0.95, 0.86),
				"attack_text_outline": Color(0.14, 0.05, 0.01),
				"defense_background": Color(1.0, 0.91, 0.76, 0.90),
				"defense_frame": Color(0.82, 0.40, 0.04),
				"defense_text": Color(0.44, 0.18, 0.02),
				"defense_text_outline": Color(1.0, 0.96, 0.85, 0.8),
				"card_text": Color(1.0, 0.93, 0.76),
				"card_text_outline": Color(0.14, 0.05, 0.01),
				"ability_frame": Color(1.0, 0.66, 0.28),
				"ability_background": Color(0.60, 0.24, 0.02, 0.92),
				"ability_text": Color(1.0, 0.95, 0.86),
				"defense_button_frame": Color(0.82, 0.40, 0.04),
				"defense_button_background": Color(1.0, 0.91, 0.76, 0.90),
				"defense_button_text": Color(0.44, 0.18, 0.02),
				"xp_track": Color(0.14, 0.05, 0.01, 0.55),
				"xp_fill": Color(1.0, 0.66, 0.28),
		},
		"toxic": {
				# v42: ЯРКИЕ ТЕМЫ — «ТОКСИК»: кислотно-зелёный на тёмной
				# травяной подложке, защита — светлая лаймовая пергаментная.
				"name": "ТОКСИК",
				"frame_fill": Color(0.05, 0.22, 0.02, 0.94),
				"frame_border": Color(0.55, 1.0, 0.15),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.16, 0.45, 0.04, 0.92),
				"attack_frame": Color(0.72, 1.0, 0.35),
				"attack_text": Color(0.96, 1.0, 0.88),
				"attack_text_outline": Color(0.03, 0.10, 0.01),
				"defense_background": Color(0.90, 0.99, 0.80, 0.90),
				"defense_frame": Color(0.38, 0.72, 0.10),
				"defense_text": Color(0.14, 0.30, 0.04),
				"defense_text_outline": Color(0.95, 1.0, 0.88, 0.8),
				"card_text": Color(0.93, 1.0, 0.84),
				"card_text_outline": Color(0.03, 0.10, 0.01),
				"ability_frame": Color(0.72, 1.0, 0.35),
				"ability_background": Color(0.16, 0.45, 0.04, 0.92),
				"ability_text": Color(0.96, 1.0, 0.88),
				"defense_button_frame": Color(0.38, 0.72, 0.10),
				"defense_button_background": Color(0.90, 0.99, 0.80, 0.90),
				"defense_button_text": Color(0.14, 0.30, 0.04),
				"xp_track": Color(0.03, 0.10, 0.01, 0.55),
				"xp_fill": Color(0.72, 1.0, 0.35),
		},
		"azure": {
				# v42: ЯРКИЕ ТЕМЫ — «ЛАЗУРЬ»: насыщенный голубой на глубокой
				# сине-стальной подложке, защита — светлая ледяная пергаментная.
				"name": "ЛАЗУРЬ",
				"frame_fill": Color(0.02, 0.16, 0.34, 0.94),
				"frame_border": Color(0.25, 0.75, 1.0),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.04, 0.32, 0.62, 0.92),
				"attack_frame": Color(0.40, 0.82, 1.0),
				"attack_text": Color(0.94, 0.99, 1.0),
				"attack_text_outline": Color(0.01, 0.06, 0.14),
				"defense_background": Color(0.82, 0.94, 1.0, 0.90),
				"defense_frame": Color(0.06, 0.48, 0.80),
				"defense_text": Color(0.03, 0.22, 0.38),
				"defense_text_outline": Color(0.94, 0.99, 1.0, 0.8),
				"card_text": Color(0.85, 0.97, 1.0),
				"card_text_outline": Color(0.01, 0.06, 0.14),
				"ability_frame": Color(0.40, 0.82, 1.0),
				"ability_background": Color(0.04, 0.32, 0.62, 0.92),
				"ability_text": Color(0.94, 0.99, 1.0),
				"defense_button_frame": Color(0.06, 0.48, 0.80),
				"defense_button_background": Color(0.82, 0.94, 1.0, 0.90),
				"defense_button_text": Color(0.03, 0.22, 0.38),
				"xp_track": Color(0.01, 0.06, 0.14, 0.55),
				"xp_fill": Color(0.40, 0.82, 1.0),
		},
		"magenta": {
				# v42: ЯРКИЕ ТЕМЫ — «МАГЕНТА»: яркая пурпурно-розовая на тёмной
				# ежевичной подложке, защита — светлая розовая пергаментная.
				"name": "МАГЕНТА",
				"frame_fill": Color(0.26, 0.02, 0.26, 0.94),
				"frame_border": Color(1.0, 0.30, 0.90),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.52, 0.05, 0.48, 0.92),
				"attack_frame": Color(1.0, 0.50, 0.95),
				"attack_text": Color(1.0, 0.92, 0.99),
				"attack_text_outline": Color(0.12, 0.01, 0.10),
				"defense_background": Color(0.99, 0.84, 0.97, 0.90),
				"defense_frame": Color(0.76, 0.10, 0.66),
				"defense_text": Color(0.46, 0.04, 0.40),
				"defense_text_outline": Color(1.0, 0.92, 0.98, 0.8),
				"card_text": Color(1.0, 0.90, 0.98),
				"card_text_outline": Color(0.12, 0.01, 0.10),
				"ability_frame": Color(1.0, 0.50, 0.95),
				"ability_background": Color(0.52, 0.05, 0.48, 0.92),
				"ability_text": Color(1.0, 0.92, 0.99),
				"defense_button_frame": Color(0.76, 0.10, 0.66),
				"defense_button_background": Color(0.99, 0.84, 0.97, 0.90),
				"defense_button_text": Color(0.46, 0.04, 0.40),
				"xp_track": Color(0.12, 0.01, 0.10, 0.55),
				"xp_fill": Color(1.0, 0.50, 0.95),
		},
		"gold": {
				# v83: ЗОЛОТАЯ ТЕМА — более насыщенное «литое» золото: тёмная
				# бронзовая подложка, яркие золотые рамки и тёплый шампань-
				# золотой пергамент защиты. Цвета усилены под металлический
				# блик (см. Card.gd — анимированный gleam для gold/silver).
				"name": "ЗОЛОТОЙ",
				"frame_fill": Color(0.19, 0.115, 0.012, 0.97),
				"frame_border": Color(1.0, 0.78, 0.20),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.52, 0.33, 0.025, 0.96),
				"attack_frame": Color(1.0, 0.84, 0.28),
				"attack_text": Color(1.0, 0.98, 0.82),
				"attack_text_outline": Color(0.12, 0.065, 0.005),
				"defense_background": Color(1.0, 0.93, 0.70, 0.96),
				"defense_frame": Color(0.80, 0.55, 0.10),
				"defense_text": Color(0.34, 0.22, 0.02),
				"defense_text_outline": Color(1.0, 0.97, 0.78, 0.8),
				"card_text": Color(1.0, 0.94, 0.58),
				"card_text_outline": Color(0.12, 0.065, 0.005),
				"ability_frame": Color(1.0, 0.84, 0.28),
				"ability_background": Color(0.52, 0.33, 0.025, 0.96),
				"ability_text": Color(1.0, 0.98, 0.82),
				"defense_button_frame": Color(0.80, 0.55, 0.10),
				"defense_button_background": Color(1.0, 0.93, 0.70, 0.96),
				"defense_button_text": Color(0.34, 0.22, 0.02),
				"xp_track": Color(0.10, 0.06, 0.005, 0.55),
				"xp_fill": Color(1.0, 0.84, 0.28),
		},
		"silver": {
				# v83: СЕРЕБРЯНАЯ ТЕМА — холодное полированное серебро:
				# тёмный графит, яркая бело-голубая рамка и светлый
				# серебряный пергамент защиты; металл усилен бликом.
				"name": "СЕРЕБРЯНЫЙ",
				"frame_fill": Color(0.095, 0.105, 0.125, 0.97),
				"frame_border": Color(0.93, 0.96, 1.0),
				"frame_radius": 10,
				"frame_width": 3,
				"badge_radius": 8,
				"attack_background": Color(0.38, 0.42, 0.49, 0.96),
				"attack_frame": Color(0.95, 0.97, 1.0),
				"attack_text": Color(0.99, 1.0, 1.0),
				"attack_text_outline": Color(0.03, 0.035, 0.05),
				"defense_background": Color(0.94, 0.96, 0.99, 0.96),
				"defense_frame": Color(0.56, 0.60, 0.69),
				"defense_text": Color(0.12, 0.14, 0.18),
				"defense_text_outline": Color(0.98, 0.99, 1.0, 0.8),
				"card_text": Color(0.97, 0.98, 1.0),
				"card_text_outline": Color(0.03, 0.035, 0.05),
				"ability_frame": Color(0.95, 0.97, 1.0),
				"ability_background": Color(0.38, 0.42, 0.49, 0.96),
				"ability_text": Color(0.99, 1.0, 1.0),
				"defense_button_frame": Color(0.56, 0.60, 0.69),
				"defense_button_background": Color(0.94, 0.96, 0.99, 0.96),
				"defense_button_text": Color(0.12, 0.14, 0.18),
				"xp_track": Color(0.03, 0.035, 0.05, 0.55),
				"xp_fill": Color(0.95, 0.97, 1.0),
		},
}

# v37: режим «ПО ФОНУ КАРТ» (auto) — определяем ОСНОВНОЙ ЦВЕТ ФОНА обложки
# и подбираем цветовую схему, близкую к нему. Результат кэшируется.
static var _auto_variant_cache: Dictionary = {}

static func auto_variant_for_card(card_identity: String, art_path: String) -> String:
		var safe_identity := str(card_identity).strip_edges()
		if safe_identity.is_empty():
				return "classic"
		var cache_key := safe_identity + "|" + str(art_path)
		if _auto_variant_cache.has(cache_key):
				return str(_auto_variant_cache[cache_key])
		var variant := "classic"
		var path := str(art_path).strip_edges()
		if not path.is_empty() and ResourceLoader.exists(path):
				var texture := load(path) as Texture2D
				if texture != null:
						var image := texture.get_image()
						if image != null:
								if image.is_compressed():
										image.decompress()
								image.resize(24, 24, Image.INTERPOLATE_BILINEAR)
								var sum := Color(0.0, 0.0, 0.0)
								for sample_y in range(24):
										for sample_x in range(24):
												sum += image.get_pixel(sample_x, sample_y)
								var average := Color(sum.r / 576.0, sum.g / 576.0, sum.b / 576.0)
								variant = _variant_for_background_color(average)
		_auto_variant_cache[cache_key] = variant
		return variant

static func _variant_for_background_color(background: Color) -> String:
		var luminance := background.get_luminance()
		var max_c := maxf(background.r, maxf(background.g, background.b))
		var min_c := minf(background.r, minf(background.g, background.b))
		var saturation := 0.0 if max_c <= 0.0 else (max_c - min_c) / max_c
		if luminance > 0.72:
				return "white"
		if saturation < 0.14:
				return "black" if luminance < 0.35 else "ivory"
		var red_dominance := background.r - background.g
		var green_dominance := background.g - background.b
		var blue_dominance := background.b - background.r
		if red_dominance > 0.06 and red_dominance >= blue_dominance:
				return "crimson" if luminance < 0.5 else "ivory"
		if green_dominance > 0.04 and green_dominance >= blue_dominance and green_dominance >= red_dominance:
				return "emerald"
		if blue_dominance > 0.04 and blue_dominance > red_dominance:
				return "sapphire"
		return "gilt" if luminance < 0.5 else "ivory"

# v42: ПОЛЬЗОВАТЕЛЬСКИЕ СХЕМЫ. Global хранит сохранённые игроком схемы
# и передает их сюда (set_custom_schemes); идентификаторы начинаются с
# «custom_». Отдельный словарь _draft_scheme — живой предпросмотр редактора
# схем (идентификатор «__draft», в конфиг не сохраняется).
static var custom_schemes: Dictionary = {}
static var _draft_scheme: Dictionary = {}
# v147: КЭШ разрешённых вариантов дизайна (см. get_card_design_variant):
# ключ — идентификатор варианта, значение — готовый словарь. Только чтение.
static var _resolved_variant_cache: Dictionary = {}
# v52: правки СТАНДАРТНЫХ схем (id -> словарь цветов): накладываются поверх
# пресета при получении варианта. Устанавливаются из Global.
static var _builtin_scheme_overrides: Dictionary = {}

static func set_builtin_scheme_overrides(overrides: Dictionary) -> void:
		_builtin_scheme_overrides = overrides if overrides is Dictionary else {}
		# v147: правки стандартных схем изменились — кэш вариантов сбросить.
		_resolved_variant_cache.clear()

static func set_custom_schemes(schemes: Dictionary) -> void:
		custom_schemes = schemes if schemes is Dictionary else {}
		# v147: набор схем игрока изменился — кэш вариантов сбросить.
		_resolved_variant_cache.clear()

static func set_draft_scheme(colors: Dictionary) -> void:
		_draft_scheme = colors if colors is Dictionary else {}
		# v147: черновик схемы изменился — кэш вариантов сбросить.
		_resolved_variant_cache.clear()

static func card_design_variant_order() -> Array[String]:
		# Полный список: встроенные схемы + сохранённые игроком (в конце).
		var ids: Array[String] = []
		for built_in in CARD_DESIGN_VARIANT_ORDER:
				ids.append(str(built_in))
		for custom_id in custom_schemes.keys():
				var id := str(custom_id)
				if not ids.has(id):
						ids.append(id)
		return ids

# v42: старые идентификаторы неоновых тем v41 → новые яркие темы.
const _DEPRECATED_VARIANT_ALIASES: Dictionary = {
		"neon_fuchsia": "magenta",
		"neon_lime": "toxic",
		"electric": "azure",
		"solar": "tangerine",
		"violet_burst": "magenta",
}

static func get_card_design_variant(variant_id: String) -> Dictionary:
		# Возвращает описание варианта дизайна; неизвестный идентификатор
		# откатывается к классическому.
		# v147: КЭШ. Функция зовётся из get_visual_theme_color до ~20 раз на
		# КАЖДУЮ перерисовку статов каждой карты (update_stats, прогноз боя,
		# пересборка панелей) — каждый вызов делал duplicate(true) словаря схемы
		# и merge правок. Теперь вариант собирается ОДИН РАЗ на идентификатор;
		# кэш сбрасывают сеттеры схем. Вызывающие коды словарь ТОЛЬКО ЧИТАЮТ
		# (проверено по всем вызовам Card/CardEditor/PlayerRoom/SettingsMenu).
		var id := str(variant_id)
		if _resolved_variant_cache.has(id):
			return _resolved_variant_cache[id]
		var resolved_variant: Dictionary = {}
		if id == "auto":
				# v37: режим «ПО ФОНУ КАРТ» — до подбора по фону обложки
				# используется классическое оформление (формы одинаковы).
				var auto_variant: Dictionary = CARD_DESIGN_VARIANTS["classic"].duplicate(true)
				auto_variant["name"] = "by_card_art"
				resolved_variant = auto_variant
				_resolved_variant_cache[id] = resolved_variant
				return resolved_variant
		if id == "__draft":
				# v42: живой предпросмотр редактора схем.
				var draft: Dictionary = CARD_DESIGN_VARIANTS["classic"].duplicate(true)
				draft.merge(_draft_scheme, true)
				draft["name"] = "preview"
				resolved_variant = draft
				_resolved_variant_cache[id] = resolved_variant
				return resolved_variant
		if not CARD_DESIGN_VARIANTS.has(id):
				if _DEPRECATED_VARIANT_ALIASES.has(id):
						id = str(_DEPRECATED_VARIANT_ALIASES[id])
				elif custom_schemes.has(id):
						var custom: Dictionary = custom_schemes[id]
						if custom is Dictionary:
								var resolved: Dictionary = CARD_DESIGN_VARIANTS["classic"].duplicate(true)
								resolved.merge(custom, true)
								_resolved_variant_cache[id] = resolved
								return resolved
				id = "classic"
		# v57: ОБЯЗАТЕЛЬНО duplicate(true): CARD_DESIGN_VARIANTS — константа
		# только для чтения. merge() правки стандартных схем писал прямо
		# в константу: в редакторе сыпались ошибки «Dictionary is in
		# read-only state» (каждая карта при перерисовке), а схема игрока
		# не применялась вовсе.
		# v147: здесь resolved_variant ещё пуст (заполняется только ветками
		# выше) — собираем как раньше и кладём в кэш.
		if resolved_variant.is_empty():
			resolved_variant = CARD_DESIGN_VARIANTS[id].duplicate(true)
			# v52: правка стандартных схем — цвета игрока поверх пресета.
			if _builtin_scheme_overrides.has(id) and _builtin_scheme_overrides[id] is Dictionary:
				resolved_variant.merge(_builtin_scheme_overrides[id], true)
		if id != str(variant_id):
			# v147: неизвестный идентификатор (алиас/опечатка) — кэшируем и под
			# ним, чтобы каждый его вызов не пересобирал вариант заново.
			_resolved_variant_cache[str(variant_id)] = resolved_variant
		_resolved_variant_cache[id] = resolved_variant
		return resolved_variant

static func card_design_color(variant_id: String, key: String, fallback: Color) -> Color:
		var variant := get_card_design_variant(variant_id)
		if variant.has(key) and variant[key] is Color:
				return variant[key]
		return fallback
