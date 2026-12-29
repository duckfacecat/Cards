# v148: МИПМАПЫ обложек анимации осколков (отзыв №3, паттерн v146): предзагрузка generates мипмапы В ФОНОВОМ ПОТОКЕ, куски-полосы получают фильтр TEXTURE_FILTER_LINEAR_WITH_MIPMAPS. # v79: круг осколков раздвинут (CIRCLE_RADIUS 170 -> 235).
# v73: аудит — удалены мёртвый _fade_shred_card и константа SPLIT_STAGGER.
# v71: фрагменты в анимациях разделения карты и сборки из фрагментов — визуально В 1.5 РАЗА БОЛЬШЕ;
# v70: предзагрузка обложек фрагментов ПОСЛЕДОВАТЕЛЬНАЯ (одна расшифровка за раз + не более одной текстуры за кадр) — убран «небольшой пролаг» при сборке фрагментов;
# v63: ОТСТУПЫ ПЕРЕВЕДЕНЫ НА ТАБУЛЯЦИЮ (ранговое отображение, структура парсера сохранена); v62: ВОССТАНОВЛЕН static start_cover_warmup(cards) — его вызывает ShredderRoom.gd перед анимацией разрезания; реализован на НОВОЙ потоковой механике (preload_shred_covers + poll_preloads), дубликаты отсекает кэш _preload_jobs.
# v61: ФОНОВАЯ ПРЕДЗАГРУЗКА ОБЛОЖЕК (поток + статический кэш, poll_preloads) — анимация разрезания/сборки начинается без паузы;
# v59: ключи локализации — ЛАТИНСКИЕ snake_case; v50: подпись карты на осколках при открытии пака локализуется через LocX.
# v45: затенение фрагментов обрезано по СКРУГЛЁННОЙ форме карты (маска clip_children).
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Control
## CardFragmentsFX — модальная полноэкранная анимация фрагментов карты.
## Три режима:
##   СБОРКА (play_assemble): 5 фрагментов-кусочков дрожат, стоя по кругу
##     вокруг точки сборки, затем летят на свои места в карте (каждый
##     кусочек — диагональная полоса обложки, как разметка фрагментов в
##     списках) и из них появляется целая карта — КРУПНЕЕ обычной карты.
##   ИЗМЕЛЬЧЕНИЕ (play_shred): карта ПЕРЕВОРАЧИВАЕТСЯ, затем ДРОЖИТ, после
##     чего мгновенно «заменяется» пятью кусочками и исчезает; куски
##     разлетаются по одному (показывая полосы рубашки) и каждый уже после
##     вылета поворачивается стороной своей картинки; фрагменты можно
##     собирать по клику или кнопкой «ЗАБРАТЬ ВСЕ».
##   (v24: режим РАСПЫЛЕНИЯ удалён — при продаже и распылении карта теперь
##     просто исчезает, полёт монеток делает лёгкий лаунчер в PlayerRoom.)
##
## КАРТИНКА ФРАГМЕНТОВ — главная гарантия этого файла:
##   СБОРКА — каждый кусочек показывает СВОЮ диагональную полосу обложки
##     собираемой карты (полоса N, как разметка фрагментов в списках).
##   ИЗМЕЛЬЧЕНИЕ — каждый кусочек показывает полосу ТОЙ КАРТЫ, ФРАГМЕНТОМ
##     которой он является (карта из результата крошки), а НЕ измельчённой
##     карты: разделили карту — каждый кусочек сразу показывает свою новую
##     карту, подпись под полосой — её название цветом редкости.
##   КАК ЭТО РИСУЕТСЯ (переработано заново, прежние способы больше не
##     используются): кусок — это TextureRect размером С ЦЕЛУЮ КАРТУ
##     (200x280). Растяжка STRETCH_SCALE даёт шейдеру предсказуемые UV по
##     всему узлу, а шейдер выполняет точную копию растяжки карты
##     (STRETCH_KEEP_ASPECT_COVERED, по центру) и отбрасывает (discard)
##     пиксели вне полосы N. Форма картинки ВСЕГДА совпадает с формой полосы
##     из разметки, а прозрачные места ничего не загораживают. Никаких
##     draw_polygon с ручными UV и никаких прямоугольных кусков.
##
## ПОРЯДОК ОТРИСОВКИ: корень оверлея имеет z_index 200 — звёзды уровня
## фоновых карт списков (z_index 30) больше не пробиваются сквозь окно
## анимации и не «висят на фоне» отдельно от своих карт.
##
## ПЛАВНОСТЬ: всё тяжёлое (загрузка обложек, создание узлов, вёрстка)
## выполняется ДО запуска анимации — сначала всё прогружается, потом карта
## начинает дрожать и делиться.
##
## Вызов: add_child(fx); fx.play_assemble(card_data) / fx.play_shred(card_data,
## fragments); сигнал finished — после закрытия оверлея.

signal finished

const ShadeGeometry := preload("res://Scripts/FragmentShadeOverlay.gd")
const UiStyle := preload("res://Scripts/UiStyle.gd")

# --- Затемнение неполученных карт в списках (v20) -------------------------------
# Общая для кабинета игрока и коллекции логика. Карта, которой нет:
#   - есть фрагменты — карта тёмная, но нижние полосы (сколько фрагментов —
#     столько полос) остаются светлыми (FragmentShadeOverlay);
#   - фрагментов нет — полностью тёмный силуэт.
# Полученная карта — целая и в полную яркость. Накладка помечается мета-тегом
# и убирается при повторном обновлении плитки.

static func apply_ownership_shading(card: Card, owned: int, fragments: int) -> void:
	if card == null or not is_instance_valid(card):
		return
	for child in card.get_children():
		if child != null and is_instance_valid(child) and child.has_meta("fragment_shade_overlay"):
			(child as Node).queue_free()
	if owned > 0:
		card.modulate = Color.WHITE
		return
	if fragments <= 0:
		# Тёмный силуэт: карта не получена и фрагментов нет.
		card.modulate = Color(0.30, 0.30, 0.34)
		return
	card.modulate = Color.WHITE
	var overlay: Control = ShadeGeometry.new()
	overlay.name = "FragmentShade"
	overlay.setup_shading(fragments)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# v45: затенение теперь ОБРЕЗАЕТСЯ ПО ФОРМЕ КАРТЫ. Раньше тёмные
	# полосы рисовались ПРЯМОУГОЛЬНИКОМ на всю карту и выступали за
	# скруглённые углы и рамку — «затенение не подходит под карту».
	# Теперь оно лежит внутри маски со СКРУГЛЁННЫМИ углами (radius 12,
	# как у маски обложки) и отступом 2px от краёв: тёмные полосы
	# совпадают с формой карты. Маска — clip_children (CLIP_CHILDREN_ONLY):
	# сама маска не отрисовывается, дети обрезаются по её форме.
	var mask := Panel.new()
	mask.name = "FragmentShade"
	mask.set_meta("fragment_shade_overlay", true)
	var mask_style := StyleBoxFlat.new()
	mask_style.bg_color = Color(1.0, 1.0, 1.0, 1.0)
	mask_style.set_corner_radius_all(12)
	mask.add_theme_stylebox_override("panel", mask_style)
	mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mask.offset_left = 2.0
	mask.offset_top = 2.0
	mask.offset_right = -2.0
	mask.offset_bottom = -2.0
	mask.clip_children = CanvasItem.CLIP_CHILDREN_ONLY
	mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mask.add_child(overlay)
	card.add_child(mask)

enum Mode { ASSEMBLE, SHRED }
enum Phase { IN, SHAKE, MOVE, REVEAL, HOVER, TREMBLE, FLIP_DOWN, SPLIT, COLLECT, OUT }

const CARD_SIZE := Vector2(200.0, 280.0)
const BAND_COUNT := 5
const BAND_SLOPE := 26.0 # Как в FragmentShadeOverlay.BAND_SLOPE.
const SHAKE_DURATION := 1.05
const HOVER_DURATION := 0.65
const TREMBLE_DURATION := 0.75
const MOVE_DURATION := 0.5
const MOVE_STAGGER := 0.06
const SPLIT_DURATION := 0.55
const SPLIT_ONE_STAGGER := 0.18 # v16: куски вылетают ПО ОДНОМУ.
const REVEAL_HOLD := 1.15
const REVEAL_DURATION := 0.4
# v79: круг раздвинут (было 170): полосы 200x56 при масштабе 1.275
# накладывались друг на друга — соседние куски теперь не перекрываются.
const CIRCLE_RADIUS := 235.0 # Круг фрагментов — осколки не соприкасаются.
# v71: фрагменты в анимациях разделения и сборки — визуально В 1.5 РАЗА БОЛЬШЕ
# (стартовый масштаб не тронут — кусок обязан совпасть с полосой карты).
const SHRED_SHARD_SCALE := 1.275 # Фрагменты измельчителя крупнее (x1.5 к прежнему 0.85).
const ASSEMBLE_SHARD_SCALE := 1.08 # Фрагменты сборки крупнее (x1.5 к прежнему 0.72).
const SHRED_CARD_SCALE := 1.22 # Карта в измельчителе показывается крупнее.
const ASSEMBLED_CARD_SCALE := 1.8 # Собранная карта — ещё крупнее и ближе.
const FALLBACK_COLOR := Color(0.16, 0.17, 0.21)
const SHARD_SHADER_CODE := """
shader_type canvas_item;
uniform vec2 card_size = vec2(200.0, 280.0);
uniform vec2 texture_size = vec2(200.0, 280.0);
uniform float band_slope = 26.0;
uniform float boundary_low_y = 280.0;
uniform float boundary_high_y = 0.0;
uniform int band_index = 0;
uniform bool use_texture = true;
uniform vec4 fallback_color : source_color = vec4(0.16, 0.17, 0.21, 1.0);

void fragment() {
                                vec2 point_px = UV * card_size;
                                float t = point_px.x / max(card_size.x, 1.0);
                                float y_low = boundary_low_y - band_slope * t;
                                float y_high = boundary_high_y - band_slope * t;
                                bool inside = true;
                                if (band_index > 0) {
                                                                inside = inside && (point_px.y <= y_low + 0.5);
                                }
                                if (band_index < 4) {
                                                                inside = inside && (point_px.y >= y_high - 0.5);
                                }
                                if (!inside) {
                                                                discard;
                                }
                                if (use_texture) {
                                                                // Точная копия STRETCH_KEEP_ASPECT_COVERED: изображение укрывает
                                                                // прямоугольник карты и центрируется, лишнее срезается.
                                                                float covered_scale = max(card_size.x / max(texture_size.x, 1.0), card_size.y / max(texture_size.y, 1.0));
                                                                vec2 covered_px = texture_size * covered_scale;
                                                                vec2 crop_offset = (card_size - covered_px) * 0.5;
                                                                vec2 image_uv = (point_px - crop_offset) / covered_px;
                                                                COLOR = texture(TEXTURE, image_uv) * COLOR;
                                } else {
                                                                COLOR = fallback_color * COLOR;
                                }
}
"""

class ShardOutline extends Control:
	# Контур диагональной полосы (только линии, без заливки).
	var outline_points: PackedVector2Array = PackedVector2Array()
	var outline_color := Color(1.0, 1.0, 1.0, 0.32)

	func _draw() -> void:
		if outline_points.size() < 3:
			return
		var closed := outline_points.duplicate()
		closed.append(outline_points[0])
		draw_polyline(closed, outline_color, 1.4, true)

class ShardArt extends TextureRect:
	## Обложка ВСЕЙ карты (растяжка STRETCH_SCALE: UV покрывает весь узел);
	## шейдер сам выполняет отображение KEEP_ASPECT_COVERED и отбрасывает
	## пиксели вне диагональной полосы, поэтому видна ровно полоса N — как
	## разметка фрагментов в списках.
	## ВАЖНО: шейдер — static-переменная ЭТОГО внутреннего класса.
	## GDScript не видит из внутреннего класса внешние static-переменные
	## скрипта (константы видит), из-за этого раньше был parse error
	## «Identifier "_band_shader" not declared in the current scope».
	static var _band_shader: Shader = null
	var piece_material: ShaderMaterial = null

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		stretch_mode = TextureRect.STRETCH_SCALE
		# v148: мипмапы крупной обложки осколка (полоса показывается в ~40 px).
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		size = CARD_SIZE
		if _band_shader == null:
			_band_shader = Shader.new()
			_band_shader.code = SHARD_SHADER_CODE
		piece_material = ShaderMaterial.new()
		piece_material.shader = _band_shader
		material = piece_material

	func set_band(band_index: int, card_size: Vector2, slope: float, fallback: Color) -> void:
		var low_line := ShadeGeometry.band_boundary_line(card_size, band_index, slope)
		var high_line := ShadeGeometry.band_boundary_line(card_size, band_index + 1, slope)
		piece_material.set_shader_parameter("card_size", card_size)
		piece_material.set_shader_parameter("band_slope", slope)
		piece_material.set_shader_parameter("boundary_low_y", low_line[0].y)
		piece_material.set_shader_parameter("boundary_high_y", high_line[0].y)
		piece_material.set_shader_parameter("band_index", clampi(band_index, 0, 4))
		piece_material.set_shader_parameter("fallback_color", fallback)

	func set_cover(cover_texture: Texture2D) -> void:
		texture = cover_texture
		piece_material.set_shader_parameter("use_texture", cover_texture != null)
		if cover_texture != null:
			piece_material.set_shader_parameter("texture_size", cover_texture.get_size())

class ShardPiece extends Control:
	## Кусок карты: полоса обложки (форма = диагональная полоса), контур
	## полосы и (в измельчителе) подпись, чей это фрагмент. Кусок всегда
	## размером с целую карту и стоит ровно на её месте.
	var art: ShardArt
	var outline: ShardOutline
	var name_label: Label
	var band_polygon: PackedVector2Array = PackedVector2Array()
	var band_centroid := Vector2.ZERO

	func _init() -> void:
		mouse_filter = Control.MOUSE_FILTER_STOP
		size = CARD_SIZE

	func setup_band(band_index: int, cover_texture: Texture2D, fallback: Color) -> void:
		band_polygon = ShadeGeometry.band_polygon_points(CARD_SIZE, band_index, BAND_SLOPE)
		band_centroid = ShadeGeometry.polygon_centroid(band_polygon)
		pivot_offset = band_centroid
		if art != null:
			art.queue_free()
		art = ShardArt.new()
		art.name = "Art"
		art.position = Vector2.ZERO
		art.set_band(band_index, CARD_SIZE, BAND_SLOPE, fallback)
		art.set_cover(cover_texture)
		add_child(art)
		if outline != null:
			outline.queue_free()
		outline = ShardOutline.new()
		outline.name = "Outline"
		outline.mouse_filter = Control.MOUSE_FILTER_IGNORE
		outline.size = CARD_SIZE
		outline.outline_points = band_polygon
		add_child(outline)

	func add_name_label(text: String, color: Color) -> void:
		if name_label != null:
			name_label.queue_free()
		var bounds := ShadeGeometry.polygon_bounds(band_polygon)
		name_label = Label.new()
		name_label.text = text
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		name_label.add_theme_font_size_override("font_size", 19)
		name_label.add_theme_color_override("font_color", color)
		name_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
		name_label.add_theme_constant_override("outline_size", 5)
		name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Подпись сразу ПОД полосой этого куска: на прозрачной для куска
		# области она ничего не перекрывает.
		name_label.offset_left = band_centroid.x - 110.0
		name_label.offset_right = band_centroid.x + 110.0
		name_label.offset_top = bounds.end.y + 10.0
		name_label.offset_bottom = bounds.end.y + 84.0
		add_child(name_label)

var _mode: int = Mode.ASSEMBLE
var _phase: int = Phase.IN
var _card_data: CardData
var _cover_texture: Texture2D = null
var _shards: Array[ShardPiece] = []
var _shard_pivot: Array[Vector2] = [] # центроид полосы внутри карты
var _shard_circle: Array[Vector2] = [] # позиции центроидов по кругу
var _shard_collected: Array[bool] = []
var _shard_tilt: Array[float] = []
var _card_center := Vector2.ZERO
var _card_origin := Vector2.ZERO
var _phase_time := 0.0
var _pending_fragments: Array[CardData] = []
var _collected_count := 0
var _auto_collected_on_exit := false
var _finished_emitted := false
var _layout_ready := false
# v67: СКИП анимации (клик мимо кусков / ПРОБЕЛ) и трекинг твинов кусков,
# чтобы при пропуске остановить полёты корректно.
var _skip_requested := false
var _shard_tweens: Array[Tween] = []
# v20c: полёт монеток награды — вид ресурса, цель, сумма и колбэк тика.
# Карта появляется из фрагментов (режим сборки). Создаётся ЗАРАНЕЕ, чтобы
# не тормозить анимацию.
var _assembled_card: Card = null

var _title_label: Label
var _status_label: Label
var _hint_label: Label
var _collect_all_button: Button
var _ghost_panel: Panel
var _card_visual: Card = null
# v16: держатель карты (лицо + рубашка) для переворота рубашкой вверх.
var _card_holder: Control = null
var _card_back_rect: Control = null
var _fragment_covers: Array[Texture2D] = [] # полоса картинки каждого куска
var _cover_cache: Dictionary = {} # progress_key -> Texture2D

func _ready() -> void:
	# Оверлей рисуется ПОВЕРХ всего экрана: звёзды уровня фоновых карт
	# (z_index 30) и прочие приподнятые элементы больше не пробиваются
	# сквозь затемнение и не выглядят «звездами на фоне».
	z_index = 200
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var dimmer := ColorRect.new()
	dimmer.name = "Dimmer"
	dimmer.color = Color(UiStyle.COLOR_BG.r, UiStyle.COLOR_BG.g, UiStyle.COLOR_BG.b, 0.88)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(dimmer)
	_title_label = Label.new()
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_heading(_title_label, 30)
	_title_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_title_label.offset_left = -420.0
	_title_label.offset_right = 420.0
	_title_label.offset_top = 24.0
	_title_label.offset_bottom = 74.0
	_title_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_title_label)
	_status_label = Label.new()
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_label.add_theme_font_size_override("font_size", 15)
	_status_label.add_theme_color_override("font_color", UiStyle.COLOR_MUTED)
	_status_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_status_label.offset_left = -420.0
	_status_label.offset_right = 420.0
	_status_label.offset_top = 78.0
	_status_label.offset_bottom = 104.0
	_status_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_status_label)
	_collect_all_button = Button.new()
	_collect_all_button.text = LocX.t("take_all")
	_collect_all_button.add_theme_font_size_override("font_size", 16)
	_collect_all_button.custom_minimum_size = Vector2(240, 46)
	_collect_all_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_collect_all_button.offset_left = -120.0
	_collect_all_button.offset_right = 120.0
	_collect_all_button.offset_top = -64.0
	_collect_all_button.offset_bottom = -18.0
	_collect_all_button.visible = false
	_collect_all_button.pressed.connect(_collect_all_pressed)
	add_child(_collect_all_button)
	_hint_label = Label.new()
	_hint_label.text = LocX.t("esc_close")
	_hint_label.add_theme_font_size_override("font_size", 12)
	_hint_label.add_theme_color_override("font_color", UiStyle.COLOR_MUTED)
	_hint_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	_hint_label.offset_left = 16.0
	_hint_label.offset_right = 216.0
	_hint_label.offset_top = -34.0
	_hint_label.offset_bottom = -12.0
	_hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hint_label)
	modulate.a = 0.0
	var fade_in := create_tween()
	fade_in.tween_property(self, "modulate:a", 1.0, 0.16)

# --- Общая подготовка (вся тяжёлая работа выполняется ДО анимации) ------------

# --- v61: ФОНОВАЯ ПРЕДЗАГРУЗКА ОБЛОЖЕК (убирает паузу при разрезании/сборке) ---
# Раньше в момент запуска анимации шесть картинок читались и расшифровывались
# СИНХРОННО на главном потоке — экран замирал. Теперь PlayerRoom запускает
# предзагрузку ЗАРАНЕЕ (в момент старта полёта карты к центру экрана): пути
# определяются на главном потоке, а чтение файлов и расшифровка PNG/JPG/WebP
# идут В ФОНОВОМ ПОТОКЕ. Готовые Image превращаются в текстуры на главном
# потоке (poll_preloads — вызывается из _process комнаты и самой анимации).
static var _preload_cache: Dictionary = {}          # cache_key -> Texture2D (или null — «пусто»)
static var _preload_jobs: Dictionary = {}           # cache_key -> Thread
static var _preload_pending: Array = []             # v70: очередь ПОСЛЕДОВАТЕЛЬНОЙ загрузки ({paths, cache_key})
static var _preload_results: Dictionary = {}        # cache_key -> Image (или null)
static var _preload_mutex := Mutex.new()

static func preload_shred_covers(card_data: CardData, fragment_cards: Array) -> void:
	# v70: ПОСЛЕДОВАТЕЛЬНАЯ предзагрузка. Раньше каждая обложка запускала
	# СВОЙ поток: расшифровки шли параллельно, и в один кадр приходило
	# несколько готовых Image — создание нескольких GPU-текстур за раз
	# давало «небольшой пролаг, когда фрагменты собираются». Теперь
	# расшифровка идёт ПО ОДНОЙ: первая обложка (карта-источник) стартует
	# сразу, остальные ждут в очереди и стартуют по мере завершения
	# предыдущих (poll_preloads запускает следующую).
	var requested: Array = []
	requested.append(card_data)
	for fragment_card in fragment_cards:
		requested.append(fragment_card)
	for card_variant in requested:
		var card: CardData = card_variant as CardData
		if card == null:
			continue
		var cache_key := str(card.get_progress_key())
		_preload_mutex.lock()
		var already := _preload_cache.has(cache_key) or _preload_jobs.has(cache_key)
		if not already:
			for pending_entry_variant in _preload_pending:
				if (pending_entry_variant as Dictionary).get("cache_key", "") == cache_key:
					already = true
					break
		_preload_mutex.unlock()
		if already:
			continue
		# Пути определяются на ГЛАВНОМ потоке (каталоги/настройки) — в поток
		# уходят только пути: там идёт чистое чтение файла и расшифровка.
		var paths := _preload_paths_for(card)
		_preload_mutex.lock()
		var decode_busy := not _preload_jobs.is_empty()
		if decode_busy:
			_preload_pending.append({"paths": paths, "cache_key": cache_key})
		_preload_mutex.unlock()
		if decode_busy:
			continue
		var thread := Thread.new()
		_preload_mutex.lock()
		_preload_jobs[cache_key] = thread
		_preload_mutex.unlock()
		thread.start(_preload_worker.bind(paths, cache_key))

static func start_cover_warmup(cards: Array) -> void:
	# v62: прогрев обложек ПЕРЕД анимацией разрезания (вызов из
	# ShredderRoom.gd). Реализация на потоковой механике v61:
	# для каждой карты запускается preload_shred_covers (фоновой
	# Thread расшифровывает обложку), повторные вызовы отсекаются
	# кэшем _preload_jobs/_preload_cache; результаты забирает
	# poll_preloads() в _process.
	if cards == null or cards.is_empty():
			return
	for card_variant in cards:
			var card := card_variant as CardData
			if card == null:
					continue
			preload_shred_covers(card, [])

static func _preload_paths_for(card: CardData) -> Array:
	# Тот же порядок выбора обложки, что у _load_cover_direct: выбранная
	# обложка уровня -> первая из папки уровня -> image_path -> рубашка.
	var paths := []
	if card == null:
		return paths
	var progress: Dictionary = Global.get_card_progress(card)
	var level := clampi(int(progress.get("level", 1)), 1, 3)
	var cover_path := CardDatabase.get_card_auto_cover_path(card, level)
	if not cover_path.is_empty():
		paths.append(cover_path)
	if not card.image_path.strip_edges().is_empty():
		paths.append(card.image_path)
	var back_path := CardDatabase.get_card_back_image_path()
	if not back_path.is_empty():
		paths.append(back_path)
	return paths

static func _preload_worker(paths: Array, cache_key: String) -> void:
	# ФОНОВЫЙ поток: только FileAccess и расшифровка Image — без сцены.
	var decoded: Image = null
	for path_variant in paths:
		var path := str(path_variant)
		if path.is_empty() or not FileAccess.file_exists(path):
			continue
		var file := FileAccess.open(path, FileAccess.READ)
		if file == null:
			continue
		var bytes := file.get_buffer(file.get_length())
		file.close()
		if bytes.is_empty():
			continue
		var image := Image.new()
		var image_error := ERR_UNAVAILABLE
		match path.get_extension().to_lower():
			"png":
				image_error = image.load_png_from_buffer(bytes)
			"jpg", "jpeg":
				image_error = image.load_jpg_from_buffer(bytes)
			"webp":
				image_error = image.load_webp_from_buffer(bytes)
			_:
				continue
		if image_error != OK or image.is_empty():
			continue
		# v148: МИПМАПЫ крупных обложек — В ФОНОВОМ ПОТОКЕ (как в CardDatabase):
		# полоса-осколок показывает крошечный кусок обложки — без мипмапов
		# уменьшение «звенит» (отзыв №3, паттерн v146).
		if image.get_width() > 512 or image.get_height() > 768:
			if not image.has_mipmaps():
				image.generate_mipmaps()
		decoded = image
		break
	_preload_mutex.lock()
	_preload_results[cache_key] = decoded
	_preload_mutex.unlock()

static func poll_preloads() -> void:
	# Главный поток: забираем готовые Image и создаём из них текстуры
	# (GPU-ресурсы создаются только на главном потоке).
	# v70: НЕ БОЛЕЕ ОДНОЙ текстуры за кадр — GPU-загрузка больше не
	# складывается в один фрейм; сразу после неё стартует СЛЕДУЮЩАЯ
	# расшифровка из очереди (последовательная цепочка).
	var ready_keys: Array[String] = []
	_preload_mutex.lock()
	for job_key in _preload_jobs.keys():
		var thread: Thread = _preload_jobs[job_key]
		if thread != null and thread.is_alive():
			continue
		ready_keys.append(str(job_key))
	_preload_mutex.unlock()
	var consumed := 0
	for finished_key in ready_keys:
		if consumed >= 1:
			break
		_preload_mutex.lock()
		var thread: Thread = _preload_jobs.get(finished_key)
		_preload_jobs.erase(finished_key)
		var image: Image = _preload_results.get(finished_key)
		_preload_results.erase(finished_key)
		var next_pending: Variant = _preload_pending.pop_front() if not _preload_pending.is_empty() else null
		_preload_mutex.unlock()
		if thread != null:
			thread.wait_to_finish()
		if image != null and not image.is_empty():
			_preload_cache[finished_key] = ImageTexture.create_from_image(image)
		else:
			# Пустой результат тоже кэшируется: повторные загрузки не ищут зря.
			_preload_cache[finished_key] = null
		consumed += 1
		if next_pending is Dictionary:
			var next_entry: Dictionary = next_pending
			var next_thread := Thread.new()
			var next_key := str(next_entry.get("cache_key", ""))
			_preload_mutex.lock()
			_preload_jobs[next_key] = next_thread
			_preload_mutex.unlock()
			next_thread.start(_preload_worker.bind(next_entry.get("paths", []), next_key))

static func _cached_preloaded_cover(cache_key: String) -> Texture2D:
	_preload_mutex.lock()
	var has := _preload_cache.has(cache_key)
	var texture: Texture2D = _preload_cache.get(cache_key) if has else null
	_preload_mutex.unlock()
	return texture

func _load_cover_direct(card: CardData) -> Texture2D:
	# Прямая синхронная загрузка обложки ПО ТЕМ ЖЕ правилам, что и у карты
	# в кабинете игрока: выбранная обложка уровня -> первая по алфавиту из
	# папки уровня -> image_path -> рубашка. Никаких временных Card не
	# создаётся — это быстрее и надёжнее.
	if card == null:
		return null
	var cache_key := str(card.get_progress_key())
	if _cover_cache.has(cache_key):
		return _cover_cache[cache_key] as Texture2D
	# v61: если обложка была предзагружена фоновым потоком — она уже
	# готова в статическом кэше, никакой синхронной расшифровки нет
	# (именно это убирает паузу при разрезании/сборке карты).
	var preloaded := _cached_preloaded_cover(cache_key)
	if preloaded != null:
		_cover_cache[cache_key] = preloaded
		return preloaded
	var texture: Texture2D = null
	var progress: Dictionary = Global.get_card_progress(card)
	var level := clampi(int(progress.get("level", 1)), 1, 3)
	var cover_path := CardDatabase.get_card_auto_cover_path(card, level)
	if not cover_path.is_empty():
		texture = CardDatabase.load_cover_texture(cover_path)
	if texture == null and not card.image_path.strip_edges().is_empty():
		texture = CardDatabase.load_cover_texture(card.image_path)
	if texture == null:
		texture = CardDatabase.get_card_back_texture()
	_cover_cache[cache_key] = texture
	return texture

func _covers_for_shards(single_texture: Texture2D) -> Array[Texture2D]:
	# Одна обложка на все пять кусков (режим сборки).
	var covers: Array[Texture2D] = []
	for _band in range(BAND_COUNT):
		covers.append(single_texture)
	return covers

func _hide_level_stars(card: Card) -> void:
	# Страховка: в окнах измельчителя и сборки звёзды уровня не видны никогда,
	# даже если порядок внутренних обновлений карты изменится.
	if card == null:
		return
	for star in card.level_star_icons:
		if is_instance_valid(star):
			star.visible = false

func _prepare_shards(covers: Array[Texture2D]) -> void:
	for shard in _shards:
		if is_instance_valid(shard):
			shard.queue_free()
	_shards.clear()
	_shard_pivot.clear()
	_shard_circle.clear()
	_shard_collected.clear()
	_shard_tilt.clear()
	for band in range(BAND_COUNT):
		var cover: Texture2D = covers[band] if band < covers.size() else null
		var shard := ShardPiece.new()
		shard.name = "Fragment%d" % (band + 1)
		shard.visible = false
		shard.setup_band(band, cover, FALLBACK_COLOR)
		add_child(shard)
		_shards.append(shard)
		_shard_pivot.append(shard.band_centroid)
		_shard_tilt.append(0.28 * (1.0 if band % 2 == 0 else -1.0))
		_shard_collected.append(false)

func _compute_layout() -> void:
	var safe_size := size
	if safe_size.x < 40.0 or safe_size.y < 40.0:
		safe_size = Vector2(1280.0, 720.0)
	_card_center = safe_size * 0.5
	_card_origin = _card_center - CARD_SIZE * 0.5
	var radius := minf(CIRCLE_RADIUS, minf(safe_size.x, safe_size.y) * 0.45) # v79: потолок поднят под новый круг.
	for band in range(BAND_COUNT):
		var angle := -PI * 0.5 + TAU * float(band) / float(BAND_COUNT)
		_shard_circle.append(_card_center + Vector2.from_angle(angle) * radius)
	_layout_ready = true

# --- Режим СБОРКА ------------------------------------------------------------

func play_assemble(card_data: CardData) -> void:
	_mode = Mode.ASSEMBLE
	_card_data = card_data
	# v67: подсказка скипа (клик/пробел).
	_set_skip_hint()
	if _card_data == null:
		_close()
		return
	# 1) Тяжёлая подготовка: обложка, куски, собранная карта.
	_cover_texture = _load_cover_direct(_card_data)
	_prepare_shards(_covers_for_shards(_cover_texture))
	_title_label.text = LocX.t("card_assembly_2")
	_status_label.text = LocX.t("fragments_converge_to_the_assembly_point")
	_collect_all_button.visible = false
	_ghost_panel = Panel.new()
	var ghost_style := StyleBoxFlat.new()
	ghost_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	ghost_style.set_border_width_all(1)
	ghost_style.border_color = UiStyle.COLOR_LINE_STRONG
	ghost_style.set_corner_radius_all(10)
	_ghost_panel.add_theme_stylebox_override("panel", ghost_style)
	_ghost_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_ghost_panel)
	_assembled_card = Card.new()
	_assembled_card.level_stars_enabled = false
	_assembled_card.hide_price_and_energy = true
	_assembled_card.setup(_card_data, false, false)
	_hide_level_stars(_assembled_card)
	_assembled_card.set_process(false)
	_assembled_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ensure_assembled_card_art()
	_assembled_card.pivot_offset = CARD_SIZE * 0.5
	_assembled_card.position = _card_origin
	_assembled_card.modulate.a = 0.0
	_assembled_card.visible = false
	add_child(_assembled_card)
	# 2) Даём движку кадр-два на вёрстку и загрузку текстур в видеопамять,
	#    чтобы анимация стартовала без подтормаживаний.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_compute_layout()
	if is_instance_valid(_ghost_panel):
		_ghost_panel.position = _card_origin
		_ghost_panel.size = CARD_SIZE
		_ghost_panel.pivot_offset = CARD_SIZE * 0.5
		_ghost_panel.scale = Vector2.ONE * ASSEMBLED_CARD_SCALE
	if is_instance_valid(_assembled_card):
		_assembled_card.position = _card_origin
	# 3) Только теперь начинается анимация.
	_phase = Phase.SHAKE
	_phase_time = 0.0
	AudioManager.play_sfx("assemble")
	get_tree().create_timer(SHAKE_DURATION).timeout.connect(_on_assemble_shake_done)

# v41/v42: ПОДСТАВЛЯЕМАЯ ОБЛОЖКА ДЛЯ СОБРАННОЙ КАРТЫ. Если у только что
# собранной карты не загрузилась обложка (карта появилась в каталоге
# секунду назад и её путь ещё не в кэшах), при появлении на мгновение
# видна серая маска-заглушка вместо обложки. Подставляем ТУ ЖЕ обложку,
# из которой сделаны куски. Маску НЕ делаем прозрачной (v42): она режет
# картинку по своему альфа-каналу — прозрачная маска полностью прячет
# изображение; вместо этого красим её в цвет фона карты.
func _ensure_assembled_card_art() -> void:
	if not is_instance_valid(_assembled_card):
		return
	# v42: маску картинки НЕЛЬЗЯ делать прозрачной. Маска режет artwork по
	# СВОЕМУ альфа-каналу (CardArtworkMask.clip_children = CLIP_CHILDREN_
	# AND_DRAW): прозрачный стиль давал маску alpha=0 — картинка полностью
	# исчезала и оставался только серый фон карты. Красим маску в цвет
	# фона собранной карты: если текстура не успела загрузиться, вместо
	# серой заглушки виден аккуратный фон карты, а поверх — подставленная
	# обложка (ниже).
	var mask := _assembled_card.get_node_or_null("CardArtworkMask") as Panel
	if mask != null:
		var mask_style := StyleBoxFlat.new()
		mask_style.set_corner_radius_all(12)
		var fill_color := Color(0.07, 0.07, 0.10)
		var background_panel := _assembled_card.get_node_or_null("CardBackground") as Panel
		if background_panel != null:
			var background_style := background_panel.get_theme_stylebox("panel")
			if background_style is StyleBoxFlat:
				fill_color = (background_style as StyleBoxFlat).bg_color
		mask_style.bg_color = fill_color
		mask.add_theme_stylebox_override("panel", mask_style)
	var art_rect: TextureRect = _assembled_card.art_texture_rect
	if not is_instance_valid(art_rect):
		return
	if art_rect.texture == null:
		var cover: Texture2D = _cover_texture
		if cover == null:
			cover = CardDatabase.get_card_back_texture()
		if cover != null:
			art_rect.texture = cover

func _on_assemble_shake_done() -> void:
	if _phase != Phase.SHAKE or not is_inside_tree():
		return
	_phase = Phase.MOVE
	for index in range(_shards.size()):
		var shard := _shards[index]
		shard.visible = true
		shard.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shard.position = _shard_circle[index] - _shard_pivot[index]
		shard.scale = Vector2.ONE * ASSEMBLE_SHARD_SCALE
		shard.rotation = _shard_tilt[index]
		# Куски летят на места полос УВЕЛИЧЕННОЙ карты (ASSEMBLED_CARD_SCALE):
		# собираются прямо в крупную карту — без скачка масштаба на финале.
		var land_position: Vector2 = _card_origin + CARD_SIZE * 0.5 + (_shard_pivot[index] - CARD_SIZE * 0.5) * ASSEMBLED_CARD_SCALE - _shard_pivot[index]
		var tween := shard.create_tween().set_parallel(true)
		tween.tween_property(shard, "position", land_position, MOVE_DURATION).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(float(index) * MOVE_STAGGER)
		tween.tween_property(shard, "scale", Vector2.ONE * ASSEMBLED_CARD_SCALE, MOVE_DURATION).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT).set_delay(float(index) * MOVE_STAGGER)
		tween.tween_property(shard, "rotation", 0.0, MOVE_DURATION).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT).set_delay(float(index) * MOVE_STAGGER)
	var total := MOVE_DURATION + float(_shards.size()) * MOVE_STAGGER + 0.08
	get_tree().create_timer(total).timeout.connect(_on_assemble_move_done)

func _on_assemble_move_done() -> void:
	if _phase != Phase.MOVE or not is_inside_tree():
		return
	_phase = Phase.REVEAL
	AudioManager.play_sfx("assemble_done")
	if is_instance_valid(_ghost_panel):
		_ghost_panel.visible = false
	if is_instance_valid(_assembled_card):
		_assembled_card.visible = true
	var reveal := create_tween().set_parallel(true)
	reveal.tween_property(_assembled_card, "modulate:a", 1.0, REVEAL_DURATION)
	# Карта появляется КРУПНЕЕ: плавный рост масштаба вокруг центра карты.
	reveal.tween_property(_assembled_card, "scale", Vector2.ONE * ASSEMBLED_CARD_SCALE, REVEAL_DURATION).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	for shard in _shards:
		if is_instance_valid(shard):
			reveal.tween_property(shard, "modulate:a", 0.0, REVEAL_DURATION)
	_status_label.text = LocX.t("card_assembled")
	get_tree().create_timer(REVEAL_HOLD).timeout.connect(_close)

# --- Режим ИЗМЕЛЬЧЕНИЕ -------------------------------------------------------

func play_shred(card_data: CardData, fragments: Array[CardData]) -> void:
	_mode = Mode.SHRED
	_card_data = card_data
	# v67: подсказка скипа (клик/пробел).
	_set_skip_hint()
	_pending_fragments = fragments.duplicate()
	if _card_data == null:
		_close()
		return
	# Тяжёлая подготовка ДО анимации: обложки ПОЛУЧЕННЫХ фрагментов (каждый
	# кусок заранее знает свою новую карту).
	var covers: Array[Texture2D] = []
	for fragment_card in _pending_fragments:
		if fragment_card != null:
			covers.append(_load_cover_direct(fragment_card))
		else:
			covers.append(null)
	while covers.size() < BAND_COUNT:
		covers.append(null)
	_begin_shred_sequence(covers, LocX.t("card_shredder"), LocX.t("the_card_is_flipping"))

func _begin_shred_sequence(covers: Array[Texture2D], title_text: String, status_text: String) -> void:
	# Общая подготовка измельчения/распыления (v20): куски, визуал карты,
	# пара кадров на вёрстку — и запуск анимации с переворота.
	_prepare_shards(covers)
	# Куски ВЫЛЕТАЮТ С РУБАШКИ — пока кусок летит, он показывает полосу
	# рубашки карты, и только после вылета переворачивается стороной картинки.
	_fragment_covers = covers.duplicate()
	var back_texture := CardDatabase.get_card_back_texture()
	for shard_index in range(_shards.size()):
		_shards[shard_index].art.set_cover(back_texture)
	_title_label.text = title_text
	_status_label.text = status_text
	_collect_all_button.visible = false
	# Держатель карты: лицевая сторона + рубашка. Переворот меняет видимость
	# сторон внутри держателя, крупный масштаб живёт на самом держателе.
	_card_holder = Control.new()
	_card_holder.size = CARD_SIZE
	_card_holder.pivot_offset = CARD_SIZE * 0.5
	# Карта показывается КРУПНЕЕ (приближение).
	_card_holder.scale = Vector2.ONE * SHRED_CARD_SCALE
	_card_holder.position = _card_origin
	add_child(_card_holder)
	_card_visual = Card.new()
	_card_visual.level_stars_enabled = false
	_card_visual.hide_price_and_energy = true
	_card_visual.setup(_card_data, false, false)
	_hide_level_stars(_card_visual)
	_card_visual.set_process(false)
	_card_visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_visual.position = Vector2.ZERO
	_card_holder.add_child(_card_visual)
	_card_back_rect = _make_card_back_control(back_texture)
	_card_back_rect.visible = false
	_card_holder.add_child(_card_back_rect)
	# Пара кадров на вёрстку и выгрузку текстур в видеопамять.
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_compute_layout()
	if is_instance_valid(_card_holder):
		_card_holder.position = _card_origin
	# Всё прогружено — запускаем анимацию разделения.
	_phase = Phase.HOVER
	_phase_time = 0.0
	get_tree().create_timer(HOVER_DURATION).timeout.connect(_on_shred_hover_done)

func _on_shred_hover_done() -> void:
	if _phase != Phase.HOVER or not is_inside_tree():
		return
	# v20: порядок фаз по запросу — СНАЧАЛА переворот, ПОТОМ дрожь.
	_begin_flip_down()

func _begin_flip_down() -> void:
	# Карта переворачивается рубашкой вверх — смена картинки «спрятана» под
	# переворотом и не бросается в глаза.
	_phase = Phase.FLIP_DOWN
	AudioManager.play_sfx("shard_flip")
	if is_instance_valid(_status_label):
		_status_label.text = LocX.t("the_card_is_flipping")
	var flip_tween := create_tween()
	flip_tween.tween_property(_card_holder, "scale:x", 0.02, 0.17).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	flip_tween.tween_callback(func() -> void:
		if is_instance_valid(_card_visual):
			_card_visual.visible = false
		if is_instance_valid(_card_back_rect):
			_card_back_rect.visible = true
	)
	flip_tween.tween_property(_card_holder, "scale:x", SHRED_CARD_SCALE, 0.19).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	flip_tween.finished.connect(func() -> void:
		if is_inside_tree() and _phase == Phase.FLIP_DOWN:
			_begin_tremble()
	)

func _begin_tremble() -> void:
	if _phase != Phase.FLIP_DOWN or not is_inside_tree():
		return
	_phase = Phase.TREMBLE
	_phase_time = 0.0
	if is_instance_valid(_status_label):
		_status_label.text = LocX.t("the_card_starts_falling_apart")
	get_tree().create_timer(TREMBLE_DURATION).timeout.connect(_start_split)

func _make_card_back_control(back_texture: Texture2D) -> Control:
	# Рубашка карты для переворота: картинка «card back», при её отсутствии —
	# тёмная заглушка с тонкой рамкой.
	if back_texture != null:
		var back_rect := TextureRect.new()
		back_rect.texture = back_texture
		back_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		back_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		back_rect.size = CARD_SIZE
		back_rect.position = Vector2.ZERO
		back_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return back_rect
	var fallback_back := Panel.new()
	var fallback_style := StyleBoxFlat.new()
	fallback_style.bg_color = Color(0.075, 0.078, 0.105)
	fallback_style.set_corner_radius_all(12)
	fallback_style.set_border_width_all(1)
	fallback_style.border_color = UiStyle.COLOR_LINE_STRONG
	fallback_back.add_theme_stylebox_override("panel", fallback_style)
	fallback_back.size = CARD_SIZE
	fallback_back.position = Vector2.ZERO
	fallback_back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return fallback_back

func _start_split() -> void:
	# Вызывается после дрожи (Phase.TREMBLE): v20 — карта мгновенно
	# «заменяется» пятью кусочками на её полосах и исчезает; звук смерти
	# карты звучит ОДИН раз в момент начала разлёта; на каждый кусок
	# отдельного звука НЕТ.
	if _phase != Phase.TREMBLE or not is_inside_tree():
		return
	_phase = Phase.SPLIT
	for index in range(_shards.size()):
		var shard := _shards[index]
		shard.visible = true
		shard.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# Кусок стартует ровно на УВЕЛИЧЕННОЙ карте (SHRED_CARD_SCALE):
		# полоса куска совпадает с полосой карты — замена не видна.
		shard.position = _card_origin + CARD_SIZE * 0.5 + (_shard_pivot[index] - CARD_SIZE * 0.5) * SHRED_CARD_SCALE - _shard_pivot[index]
		shard.scale = Vector2.ONE * SHRED_CARD_SCALE
		shard.rotation = 0.0
	if is_instance_valid(_card_holder):
		_card_holder.visible = false
	_play_card_death_sfx()
	# v20: куски вылетают ПО ОДНОМУ, но уже БЕЗ собственного звука —
	# смерть карты прозвучала один раз выше.
	for index in range(_shards.size()):
		get_tree().create_timer(float(index) * SPLIT_ONE_STAGGER).timeout.connect(_launch_shard.bind(index))
	# Измельчение: после разлёта куски собираются кликами/кнопкой.
	var total := SPLIT_DURATION + float(_shards.size()) * SPLIT_ONE_STAGGER + 0.75
	get_tree().create_timer(total).timeout.connect(_enter_collect_phase)

func _play_card_death_sfx() -> void:
	# Звук смерти карты: кастомный из данных карты (если задан) или общий
	# death_player. Играется один раз за всю анимацию.
	if _card_data != null and not str(_card_data.custom_death_sound).strip_edges().is_empty():
		AudioManager.play_sfx_path(str(_card_data.custom_death_sound).strip_edges())
	else:
		AudioManager.play_sfx("death_player")

func _launch_shard(index: int) -> void:
	# v67: после скипа отложенные запуски кусков не выполняются.
	if _skip_requested:
		return
	if (_phase != Phase.SPLIT and _phase != Phase.COLLECT) or not is_inside_tree():
		return
	if index < 0 or index >= _shards.size():
		return
	var shard := _shards[index]
	if not is_instance_valid(shard):
		return
	if not shard.visible:
		# Кусок ещё не был показан на карте (пропущенный шаг) — показываем.
		shard.visible = true
		shard.position = _card_origin + CARD_SIZE * 0.5 + (_shard_pivot[index] - CARD_SIZE * 0.5) * SHRED_CARD_SCALE - _shard_pivot[index]
		shard.scale = Vector2.ONE * SHRED_CARD_SCALE
		shard.rotation = 0.0
	# v20: отдельного звука на вылет куска больше нет — смерть карты
	# уже прозвучала один раз в _start_split.
	var tween := shard.create_tween().set_parallel(true)
	# v67: твины кусков трекаются — скип останавливает их явно.
	_shard_tweens.append(tween)
	tween.tween_property(shard, "position", _shard_circle[index] - _shard_pivot[index], SPLIT_DURATION).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(shard, "scale", Vector2.ONE * SHRED_SHARD_SCALE, SPLIT_DURATION).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(shard, "rotation", _shard_tilt[index], SPLIT_DURATION).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# Кусок ДОЛЕТЕЛ — переворачивается стороной картинки.
	get_tree().create_timer(SPLIT_DURATION).timeout.connect(_flip_shard_to_image.bind(index))

func _flip_shard_to_image(index: int) -> void:
	# v67: после скипа отложенные перевороты кусков не выполняются.
	if _skip_requested:
		return
	if (_phase != Phase.SPLIT and _phase != Phase.COLLECT) or not is_inside_tree():
		return
	if index < 0 or index >= _shards.size():
		return
	var shard := _shards[index]
	if not is_instance_valid(shard):
		return
	var flip_tween := shard.create_tween()
	# v67: переворот куска тоже трекается для скипа.
	_shard_tweens.append(flip_tween)
	flip_tween.tween_property(shard, "scale:x", 0.02, 0.13).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	flip_tween.tween_callback(func() -> void:
		# Подмена полосы рубашки на полосу картинки — в самый тонкий момент
		# переворота, поэтому замена картинки не видна.
		var cover: Texture2D = _fragment_covers[index] if index < _fragment_covers.size() else null
		shard.art.set_cover(cover)
	)
	flip_tween.tween_property(shard, "scale:x", SHRED_SHARD_SCALE, 0.15).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	flip_tween.finished.connect(func() -> void:
		if index < _pending_fragments.size() and _pending_fragments[index] != null and is_instance_valid(shard):
			var fragment_card: CardData = _pending_fragments[index]
			shard.add_name_label(LocX.t(fragment_card.title), UiStyle.rarity_color(fragment_card.rarity))
	)


func _enter_collect_phase() -> void:
	if _phase != Phase.SPLIT or not is_inside_tree():
		return
	if _pending_fragments.is_empty():
		# Каталог пуст — фрагменты не выпали, просто закрываем оверлей.
		_close()
		return
	_phase = Phase.COLLECT
	_collect_all_button.visible = true
	_update_status()
	for index in range(_shards.size()):
		var shard := _shards[index]
		shard.mouse_filter = Control.MOUSE_FILTER_STOP
		shard.gui_input.connect(_on_shard_input.bind(index))
		# v16: подпись фрагмента добавляется сразу после переворота куска
		# стороной картинки (см. _flip_shard_to_image).

func _update_status() -> void:
	if _status_label == null:
		return
	_status_label.text = LocX.t("click_the_fragments_to_collect_them_collected_d_d") % [_collected_count, _pending_fragments.size()]

func _on_shard_input(event: InputEvent, index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_collect_shard(index)

func _collect_shard(index: int) -> void:
	if index < 0 or index >= _shards.size() or _shard_collected[index]:
		return
	if _phase != Phase.COLLECT:
		return
	_shard_collected[index] = true
	AudioManager.play_sfx("shard_pick")
	var shard := _shards[index]
	var target := Vector2(size.x * 0.5, size.y - 84.0) + Vector2(randf_range(-60.0, 60.0), randf_range(-14.0, 14.0))
	var tween := shard.create_tween().set_parallel(true)
	tween.tween_property(shard, "position", target - _shard_pivot[index], 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tween.tween_property(shard, "scale", Vector2.ONE * 0.2, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_property(shard, "modulate:a", 0.0, 0.42).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.finished.connect(func() -> void:
		if is_instance_valid(shard):
			shard.visible = false
	)
	var fragment_card: CardData = _pending_fragments[index] if index < _pending_fragments.size() else null
	if fragment_card != null:
		Global.add_card_fragments(fragment_card, 1)
	_collected_count += 1
	_update_status()
	if _collected_count >= _pending_fragments.size():
		get_tree().create_timer(0.55).timeout.connect(_close)

func _collect_all_pressed() -> void:
	if _phase != Phase.COLLECT:
		return
	AudioManager.play_sfx("collect")
	var delay := 0.0
	for index in range(_shards.size()):
		if _shard_collected[index]:
			continue
		delay += 0.09
		get_tree().create_timer(delay).timeout.connect(_collect_shard.bind(index))

# --- Служебное ---------------------------------------------------------------

func _process(delta: float) -> void:
	# v61: добираем результаты фоновой предзагрузки, если они пришли
	# во время анимации (текстуры создаются только на главном потоке).
	poll_preloads()
	if _phase == Phase.SHAKE:
		_phase_time += delta
		for index in range(_shards.size()):
			var shard := _shards[index]
			var jitter := Vector2(sin(_phase_time * 21.0 + float(index) * 2.4) * 5.0, cos(_phase_time * 17.0 + float(index) * 3.1) * 4.0)
			shard.visible = true
			shard.position = _shard_circle[index] + jitter - _shard_pivot[index]
			shard.scale = Vector2.ONE * ASSEMBLE_SHARD_SCALE
			shard.rotation = sin(_phase_time * 26.0 + float(index) * 1.7) * 0.14
	elif _phase == Phase.HOVER and is_instance_valid(_card_holder):
		_phase_time += delta
		_card_holder.position = _card_origin + Vector2(0.0, sin(_phase_time * 4.2) * 7.0)
		_card_holder.rotation = sin(_phase_time * 2.6) * 0.012
	elif _phase == Phase.TREMBLE and is_instance_valid(_card_holder):
		_phase_time += delta
		var progress := clampf(_phase_time / TREMBLE_DURATION, 0.0, 1.0)
		var amplitude := 2.0 + 5.5 * progress
		_card_holder.position = _card_origin + Vector2(sin(_phase_time * 52.0) * amplitude, cos(_phase_time * 43.0) * amplitude * 0.55)
		_card_holder.rotation = sin(_phase_time * 37.0) * 0.028 * (0.4 + progress)

func _gui_input(event: InputEvent) -> void:
	# v67: СКИП анимации — клик мимо кусков в ЛЮБОЙ фазе: сборка сразу
	# показывает собранную карту, разделение сразу распадает её на куски.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if _mode == Mode.ASSEMBLE and (_phase == Phase.SHAKE or _phase == Phase.MOVE or _phase == Phase.REVEAL):
			_skip_assemble()
		elif _mode == Mode.SHRED and (_phase == Phase.HOVER or _phase == Phase.FLIP_DOWN or _phase == Phase.TREMBLE or _phase == Phase.SPLIT):
			_skip_shred_to_collect()

func _unhandled_input(event: InputEvent) -> void:
	# v67: ПРОБЕЛ — скип анимации (как клик мимо кусков).
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_SPACE:
		if _mode == Mode.ASSEMBLE and (_phase == Phase.SHAKE or _phase == Phase.MOVE or _phase == Phase.REVEAL):
			_skip_assemble()
		elif _mode == Mode.SHRED and (_phase == Phase.HOVER or _phase == Phase.FLIP_DOWN or _phase == Phase.TREMBLE or _phase == Phase.SPLIT):
			_skip_shred_to_collect()
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		var viewport := get_viewport()
		_close()
		if viewport != null:
			viewport.set_input_as_handled()

# --- v67: СКИП АНИМАЦИЙ (клик мимо кусков / ПРОБЕЛ) ----------------------------

func _set_skip_hint() -> void:
	if is_instance_valid(_hint_label):
		_hint_label.text = LocX.t("click_or_space_to_skip")

func _skip_assemble() -> void:
	# Сборка: куски и призрак убираются, собранная карта показывается СРАЗУ,
	# оверлей закрывается через мгновение (повторный клик закрывает сразу).
	if _mode != Mode.ASSEMBLE or not is_inside_tree():
		return
	if _phase == Phase.REVEAL:
		_close()
		return
	if _phase != Phase.SHAKE and _phase != Phase.MOVE:
		return
	_phase = Phase.REVEAL
	for shard in _shards:
		if is_instance_valid(shard):
			shard.visible = false
	if is_instance_valid(_ghost_panel):
		_ghost_panel.visible = false
	if is_instance_valid(_assembled_card):
		_assembled_card.visible = true
		_assembled_card.modulate.a = 1.0
		_assembled_card.scale = Vector2.ONE * ASSEMBLED_CARD_SCALE
	if is_instance_valid(_status_label):
		_status_label.text = LocX.t("card_assembled")
	AudioManager.play_sfx("assemble_done")
	get_tree().create_timer(0.35).timeout.connect(_close)

func _skip_shred_to_collect() -> void:
	# Разделение: карта СРАЗУ распадается на куски в позициях сбора — можно
	# собирать фрагменты. Отложенные запуски/перевороты и твины отменяются.
	if _mode != Mode.SHRED or not is_inside_tree():
		return
	if _phase != Phase.HOVER and _phase != Phase.FLIP_DOWN and _phase != Phase.TREMBLE and _phase != Phase.SPLIT:
		return
	_skip_requested = true
	for pending_tween in _shard_tweens:
		if pending_tween != null and pending_tween.is_valid():
			pending_tween.kill()
	_shard_tweens.clear()
	_phase = Phase.SPLIT
	for index in range(_shards.size()):
		var shard := _shards[index]
		if not is_instance_valid(shard):
			continue
		shard.visible = true
		shard.position = _shard_circle[index] - _shard_pivot[index]
		shard.scale = Vector2.ONE * SHRED_SHARD_SCALE
		shard.rotation = _shard_tilt[index]
		var cover: Texture2D = _fragment_covers[index] if index < _fragment_covers.size() else null
		shard.art.set_cover(cover)
		if index < _pending_fragments.size() and _pending_fragments[index] != null:
			var fragment_card: CardData = _pending_fragments[index]
			shard.add_name_label(LocX.t(fragment_card.title), UiStyle.rarity_color(fragment_card.rarity))
	if is_instance_valid(_card_holder):
		_card_holder.visible = false
	_enter_collect_phase()

func _close() -> void:
	if _finished_emitted or not is_inside_tree():
		return
	_finished_emitted = true
	_phase = Phase.OUT
	var fade_out := create_tween()
	fade_out.tween_property(self, "modulate:a", 0.0, 0.16)
	fade_out.finished.connect(queue_free)
	finished.emit()

func _exit_tree() -> void:
	# Если оверлей закрыли, не собрав все фрагменты измельчителя, —
	# фрагменты не пропадают: добавляем их в инвентарь автоматически.
	if _mode == Mode.SHRED and not _auto_collected_on_exit:
		_auto_collected_on_exit = true
		for index in range(_pending_fragments.size()):
			var already_collected := index < _shard_collected.size() and _shard_collected[index]
			if not already_collected and _pending_fragments[index] != null:
				Global.add_card_fragments(_pending_fragments[index], 1)
