# v73: аудит — удалён мёртвый is_busy.
# v71: у ОБЫЧНЫХ карт при открытии паков нет сияния вообще — ни аура, ни свечение рубашки/обложки;
# v59: ключи локализации — ЛАТИНСКИЕ snake_case; v52: карты в паках — ВСЕГДА 1 УРОВЕНЬ без опыта (и картинка 1 уровня) при вскрытии.
extends Control
## Зона открытия паков в Комнате игрока.
## Анимация открытия (v16): ПАК(И) летят в зону -> выстраиваются В ЛИНИЮ
## по поверхности зоны (при открытии нескольких паков каждый пак виден
## отдельно) -> дрожат -> разделяются на две половины -> внутри паков лежат
## карты рубашками вверх -> карты разлетаются по своим местам СПИСКОМ
## (рядами, пропорции карт не искажаются, все карты помещаются на экран и
## НЕ НАЕЗЖАЮТ на кнопку «ЗАБРАТЬ КАРТЫ») -> игрок кликает по картам и
## переворачивает их (при наведении карта плавно увеличивается) ->
## ПОВТОРНЫЙ КЛИК ПО ОТКРЫТОЙ КАРТЕ ЗАБИРАЕТ ЕЁ (v16) — или кнопка
## «ЗАБРАТЬ КАРТЫ» переворачивает оставшиеся и забирает всё разом; клик
## или Пробел во время переворота пропускает анимацию.
## Рамки у паков убраны (v16): пак — просто картинка.
## Рубашка карты — файл «card back» из папки обложек (assets/Pics/Cards).
## После переворота у карты проявляется аура по редкости, исходящая ИЗ
## КРАЁВ карты: обычная — скромная светлая, редкая — серебристая,
## легендарная — золотая.

signal open_requested(pack_rarity: int, pack_amount: int, from_global: Vector2)
signal opening_finished(pack_rarity: int)

const UiStyle := preload("res://Scripts/UiStyle.gd")

# Имя пака переводится в момент использования (зависит от выбранного
# языка), поэтому это функция, а не константа: вызов LocX.t() в const
# невозможен (константа обязана быть константным выражением).
func _pack_name(rarity: int) -> String:
	match rarity:
		1:
			return LocX.t("silver_pack")
		2:
			return LocX.t("gold_pack")
	return LocX.t("common_pack")
const RARITY_COLORS: Array[Color] = [
	Color(0.62, 0.67, 0.75),
	Color(0.80, 0.84, 0.92),
	Color(0.95, 0.75, 0.28),
]
# Аура перевёрнутой карты: свечение исходит ИЗ КРАЁВ карты — тонкая цветная
# окантовка вокруг границ и мягкое свечение, расходящееся наружу.
# Цвет и сила по редкости (0 — обычная, 1 — редкая, 2 — легендарная).
const AURA_OUTSET := 5.0
const AURA_COLORS: Array[Color] = [
	Color(0.84, 0.85, 0.9),
	Color(0.87, 0.9, 0.99),
	Color(1.0, 0.84, 0.36),
]
const AURA_STRENGTH: Array[float] = [0.45, 0.6, 0.7]
const AURA_GLOW_SIZES: Array[float] = [9.0, 15.0, 21.0]
const CARD_SLOT_SIZE := Vector2(200.0, 280.0)
const PACK_SIZE := Vector2(230.0, 320.0) # v36: ещё +5% (230×320) — карты визуально помещаются в пак
const FLY_DURATION := 0.7
const PACK_FLY_STAGGER := 0.08 # Задержка вылета каждого следующего пака.
const TREMBLE_DURATION := 0.6
const SPLIT_DURATION := 0.5
const SCATTER_DURATION := 0.55
const SCATTER_STAGGER := 0.08
const FLIP_STAGGER := 0.09
const GRID_GAP := 14.0
const TAKE_DELAY := 0.45
# v16: снизу резервируется место под кнопку «ЗАБРАТЬ КАРТЫ» и подсказку —
# карты списка не наезжают на них.
const BOTTOM_RESERVE := 116.0

enum Phase { IDLE, FLY, TREMBLE, SPLIT, SCATTER, FLIP, DONE }

var phase: int = Phase.IDLE
var pack_rarity: int = 0
# v36: режим ПОЛНОЭКРАННОГО ОВЕРЛЕЯ. Зона открытия паков объединена с панелью
# действий кабинета: пак кладётся на панель, а сама анимация открытия
# разыгрывается ПОВЕРХ ВСЕГО ЭКРАНА, по центру (пак летит к центру экрана и
# там начинает свою анимацию). В этом режиме у зоны нет фона-панели, списка
# «положите пак» и своего экрана ожидания.
var overlay_mode := false

var _anim_layer: Control
var _idle_box: Control
var _idle_hint: Label
var _flip_hint: Label
var _done_label: Label
var _collect_button: Button
var _pack_texture: Texture2D = null
# v16: несколько паков открываются ОДНОВРЕМЕННО — каждый со своим визуалом,
# выстроенным в линию по поверхности зоны.
var _pack_visuals: Array[Control] = []
var _pack_homes: Array[Vector2] = []
var _pack_fly_origins: Array[Vector2] = []
var _pack_centers: Array[Vector2] = []
var _pack_amount := 1
var _phase_time := 0.0
var _reward_cards: Array[CardData] = []
var _card_slots: Array[Control] = []
var _flipped_count := 0
var _collect_requested := false
# Список (сетка рядов) для открытия сразу нескольких паков.
var _grid_columns := 1
var _grid_scale := 1.0
# v29: половины паков при горизонтальном разрыве.
var _split_halves: Array[Control] = []
# v29: прокрутка списка открытых карт (несколько паков).
var _scroll_view: Control
# v32: пак, «положенный» в зону, ждёт нажатия кнопки «ОТКРЫТЬ».
var _pending_rarity := -1
var _pending_amount := 1
var _pending_box: VBoxContainer = null
var _pending_pack_holder: CenterContainer = null
var _open_button: Button = null
var _scroll_content: Control
var _scroll_bar: VScrollBar
var _scroll_value := 0.0
var _scroll_max := 0.0

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	if overlay_mode:
		# v36: в режиме оверлея вместо фона-панели — мягкое затемнение
		# всего экрана (анимация идёт по центру экрана).
		var dimmer := ColorRect.new()
		dimmer.color = Color(0.0, 0.0, 0.0, 0.55)
		dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(dimmer)
	else:
		var background := Panel.new()
		background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		background.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var background_style := StyleBoxFlat.new()
		background_style.bg_color = UiStyle.COLOR_PANEL
		background_style.set_border_width_all(1)
		background_style.border_color = UiStyle.COLOR_LINE
		background_style.set_corner_radius_all(16)
		background.add_theme_stylebox_override("panel", background_style)
		add_child(background)
	var idle_box := VBoxContainer.new()
	idle_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	idle_box.alignment = BoxContainer.ALIGNMENT_CENTER
	idle_box.add_theme_constant_override("separation", 8)
	idle_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var idle_title := Label.new()
	idle_title.text = LocX.t("pack_opening_zone")
	idle_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_heading(idle_title, 24)
	idle_box.add_child(idle_title)
	_idle_hint = Label.new()
	# v32: пак ложится в зону и ждёт кнопку «ОТКРЫТЬ».
	_idle_hint.text = LocX.t("drag_a_pack_into_the_zone_it_will_stay_there_and_an_open_button")
	_idle_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_idle_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	UiStyle.style_muted(_idle_hint, 13)
	_idle_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	idle_box.add_child(_idle_hint)
	_idle_box = idle_box
	add_child(idle_box)
	if overlay_mode:
		# v36: в оверлее свой экран ожидания не нужен — надпись панели
		# действий рисует сама панель кабинета.
		idle_box.visible = false
	_done_label = Label.new()
	_done_label.text = LocX.t("pack_opened_nall_cards_have_been_added_to_the_collection")
	_done_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_heading(_done_label, 24)
	_done_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_done_label.offset_left = -400.0
	_done_label.offset_right = 400.0
	_done_label.offset_top = 18.0
	_done_label.offset_bottom = 120.0
	_done_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_done_label.visible = false
	add_child(_done_label)
	_collect_button = Button.new()
	# ЕДИНАЯ кнопка «переворот + забрать»: первый клик переворачивает все
	# оставшиеся карты, после переворота карты забираются автоматически.
	_collect_button.text = LocX.t("take_the_cards")
	_collect_button.add_theme_font_size_override("font_size", 18)
	_collect_button.custom_minimum_size = Vector2(240, 46)
	_collect_button.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_collect_button.offset_left = -120.0
	_collect_button.offset_right = 120.0
	_collect_button.offset_top = -64.0
	_collect_button.offset_bottom = -18.0
	_collect_button.visible = false
	_collect_button.pressed.connect(_collect_pressed)
	add_child(_collect_button)
	_flip_hint = Label.new()
	# v16: подсказка описывает сбор карты кликом.
	_flip_hint.text = LocX.t("click_a_card_to_flip_it_click_again_to_take_it")
	_flip_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_muted(_flip_hint, 12)
	_flip_hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_flip_hint.offset_left = -320.0
	_flip_hint.offset_right = 320.0
	_flip_hint.offset_top = -104.0
	_flip_hint.offset_bottom = -80.0
	_flip_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flip_hint.visible = false
	add_child(_flip_hint)
	# v29: ПРОКРУЧИВАЕМЫЙ список открытых карт — вью на всю зону над
	# кнопкой «ЗАБРАТЬ КАРТЫ», контент может быть выше вью, листается
	# колесом мыши и полосой справа.
	_scroll_view = Control.new()
	_scroll_view.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_scroll_view.offset_bottom = -BOTTOM_RESERVE
	_scroll_view.clip_contents = true
	_scroll_view.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_scroll_view)
	_scroll_content = Control.new()
	_scroll_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scroll_view.add_child(_scroll_content)
	_scroll_bar = VScrollBar.new()
	_scroll_bar.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
	_scroll_bar.offset_left = -22.0
	_scroll_bar.offset_right = -6.0
	_scroll_bar.offset_top = 8.0
	_scroll_bar.offset_bottom = -8.0
	_scroll_bar.visible = false
	_scroll_bar.value_changed.connect(func(value: float) -> void:
		if phase == Phase.FLIP:
			_set_scroll(value)
	)
	_scroll_view.add_child(_scroll_bar)
	_anim_layer = Control.new()
	_anim_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_anim_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_anim_layer)

	# v32: панель «пак лежит на зоне» — визуал пака и кнопка ОТКРЫТЬ.
	# v36: в режиме оверлея staging не строится — пак кладут на панель
	# действий кабинета, а не в зону.
	if not overlay_mode:
		_build_pending_ui()

	if not overlay_mode:
		ThemeManager.register_refresh(_refresh_screen_theme)
	ThemeManager.apply(self)

func _refresh_screen_theme() -> void:
	# v24: перекраска экрана при переключении светлой/тёмной темы.
	ThemeManager.apply(self)

# --- v29: прокрутка списка открытых карт ------------------------------------
func _set_scroll(value: float) -> void:
	_scroll_value = clampf(value, 0.0, _scroll_max)
	if is_instance_valid(_scroll_content):
		_scroll_content.position = Vector2(0.0, -_scroll_value)
	if is_instance_valid(_scroll_bar):
		_scroll_bar.set_value_no_signal(_scroll_value)

func _update_scroll_bounds(content_height: float) -> void:
	var view_height := 0.0
	if is_instance_valid(_scroll_view):
		view_height = _scroll_view.size.y
	_scroll_max = maxf(0.0, content_height - view_height)
	_scroll_value = clampf(_scroll_value, 0.0, _scroll_max)
	if is_instance_valid(_scroll_content):
		_scroll_content.position = Vector2(0.0, -_scroll_value)
	if is_instance_valid(_scroll_bar):
		_scroll_bar.min_value = 0.0
		_scroll_bar.max_value = _scroll_max
		_scroll_bar.page = maxf(1.0, view_height)
		_scroll_bar.set_value_no_signal(_scroll_value)

func _gui_input(event: InputEvent) -> void:
	# v29: клик по пустому месту пропускает переворот; колесо мыши листает список открытых карт.
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if phase == Phase.FLIP and _collect_requested:
			_skip_flip_animation()
		return
	if phase != Phase.FLIP or _scroll_max <= 0.0:
		return
	if event is InputEventMouseButton and event.pressed and (event.button_index == MOUSE_BUTTON_WHEEL_UP or event.button_index == MOUSE_BUTTON_WHEEL_DOWN):
		var wheel_step := -64.0 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 64.0
		_set_scroll(_scroll_value + wheel_step)
		accept_event()


func _process(delta: float) -> void:
	if phase == Phase.FLY:
		_phase_time += delta
		var all_done := true
		for pack_index in range(_pack_visuals.size()):
			var visual := _pack_visuals[pack_index]
			if not is_instance_valid(visual):
				continue
			var delay := float(pack_index) * PACK_FLY_STAGGER
			var fly_t := clampf((_phase_time - delay) / FLY_DURATION, 0.0, 1.0)
			if fly_t < 1.0:
				all_done = false
			var eased := 1.0 - pow(1.0 - fly_t, 3.0)
			visual.position = _pack_fly_origins[pack_index].lerp(_pack_homes[pack_index], eased)
		if all_done:
			phase = Phase.TREMBLE
			_phase_time = 0.0
	elif phase == Phase.TREMBLE:
		_phase_time += delta
		var tremble_t := clampf(_phase_time / TREMBLE_DURATION, 0.0, 1.0)
		var amplitude := 2.0 + 4.5 * tremble_t
		for pack_index in range(_pack_visuals.size()):
			var visual := _pack_visuals[pack_index]
			if not is_instance_valid(visual):
				continue
			visual.position = _pack_homes[pack_index] + Vector2(sin(_phase_time * 55.0 + float(pack_index)) * amplitude, cos(_phase_time * 46.0 + float(pack_index)) * amplitude * 0.55)
			visual.rotation = sin(_phase_time * 38.0 + float(pack_index)) * 0.025 * (0.4 + tremble_t)
		if tremble_t >= 1.0:
			for visual in _pack_visuals:
				if is_instance_valid(visual):
					visual.rotation = 0.0
			_start_split()

# --- Запуск анимации -------------------------------------------------------

func begin_opening(rarity: int, reward_cards: Array[CardData], from_global: Vector2, pack_amount: int = 0) -> void:
	if phase != Phase.IDLE or reward_cards.is_empty():
		return
	# v38: в момент начала анимации вскрытия пака звучит pack_prepare.
	AudioManager.play_sfx("pack_prepare")
	# v32: кнопка «ОТКРЫТЬ» и лежащий пак больше не нужны — открытие началось.
	_clear_pending_pack()
	pack_rarity = clampi(rarity, 0, 2)
	_reward_cards = reward_cards
	_collect_requested = false
	_pack_texture = CardDatabase.load_card_pack_texture(pack_rarity)
	# v16: количество паков передаётся из кабинета; без него считаем
	# по 5 карт на пак (каждый пак выдаёт ровно 5 карт).
	_pack_amount = clampi(pack_amount if pack_amount > 0 else int(ceil(float(reward_cards.size()) / 5.0)), 1, maxi(1, reward_cards.size()))
	if is_instance_valid(_idle_box):
		_idle_box.visible = false
	if is_instance_valid(_done_label):
		_done_label.visible = false
	if is_instance_valid(_collect_button):
		_collect_button.visible = false
		_collect_button.disabled = false
	if is_instance_valid(_flip_hint):
		_flip_hint.visible = false
	# Все карты (их может быть 5·N при открытии нескольких паков) создаются
	# ЗАРАНЕЕ, пока паки летят и дрожат, — разделение начинается без задержки.
	_prepare_grid(_reward_cards.size())
	# v29: прокрутка списка всегда начинается с начала.
	_scroll_value = 0.0
	_scroll_max = 0.0
	if is_instance_valid(_scroll_content):
		_scroll_content.position = Vector2.ZERO
	if is_instance_valid(_scroll_bar):
		_scroll_bar.visible = false
	_create_pack_visuals(from_global)
	_create_card_slots()
	for slot in _card_slots:
		slot.visible = false
	_phase_time = 0.0
	phase = Phase.FLY

# --- Визуалы паков: линия по поверхности зоны -------------------------------

func _create_pack_visuals(from_global: Vector2) -> void:
	_pack_visuals.clear()
	_pack_homes.clear()
	_pack_fly_origins.clear()
	_pack_centers.clear()
	var center := size * 0.5
	# Паки выстраиваются В ЛИНИЮ по горизонтали зоны; если паков много,
	# их масштаб чуть уменьшается, чтобы вся линия поместилась.
	var usable_x := maxf(size.x - 48.0, PACK_SIZE.x)
	var min_gap := 20.0
	var needed := float(_pack_amount) * PACK_SIZE.x + float(_pack_amount - 1) * min_gap
	var pack_scale := minf(1.0, usable_x / needed) if needed > 0.0 else 1.0
	pack_scale = maxf(pack_scale, 0.35)
	var gap := min_gap
	if _pack_amount > 1:
		var spare := usable_x - float(_pack_amount) * PACK_SIZE.x * pack_scale
		gap = maxf(min_gap, spare / float(_pack_amount - 1))
	var pack_scaled := PACK_SIZE * pack_scale
	var line_width := float(_pack_amount) * pack_scaled.x + float(_pack_amount - 1) * gap
	var line_left := center.x - line_width * 0.5
	var line_y := center.y - pack_scaled.y * 0.5
	var start := Vector2(24.0, center.y - PACK_SIZE.y * 0.5)
	if from_global != Vector2.ZERO:
		var local_start := from_global - global_position
		start = local_start - PACK_SIZE * 0.5
		start.x = clampf(start.x, -PACK_SIZE.x * 0.35, maxf(start.x, size.x - PACK_SIZE.x * 0.65))
		start.y = clampf(start.y, -PACK_SIZE.y * 0.35, maxf(start.y, size.y - PACK_SIZE.y * 0.65))
	for pack_index in range(_pack_amount):
		var visual := _make_pack_visual()
		visual.size = PACK_SIZE
		visual.pivot_offset = PACK_SIZE * 0.5
		visual.scale = Vector2.ONE * pack_scale
		visual.z_index = 30 # Пак рисуется поверх карт.
		var home := Vector2(line_left + float(pack_index) * (pack_scaled.x + gap), line_y)
		visual.position = start
		_anim_layer.add_child(visual)
		_pack_visuals.append(visual)
		_pack_homes.append(home)
		_pack_centers.append(home + pack_scaled * 0.5)
		_pack_fly_origins.append(start + Vector2(float(pack_index) * 16.0, float(pack_index) * 10.0))

func _start_split() -> void:
	phase = Phase.SPLIT
	AudioManager.play_sfx("pack_hit")
	var half_size := PACK_SIZE if _pack_texture != null else Vector2(PACK_SIZE.x * 0.5, PACK_SIZE.y)
	for pack_index in range(_pack_visuals.size()):
		var pack_home := _pack_homes[pack_index]
		# Половины пака.
		var left_half := _make_pack_half(true)
		var right_half := _make_pack_half(false)
		left_half.size = half_size
		right_half.size = half_size
		left_half.position = pack_home
		var right_home := pack_home if _pack_texture != null else pack_home + Vector2(PACK_SIZE.x * 0.5, 0.0)
		right_half.position = right_home
		left_half.pivot_offset = half_size * 0.5
		right_half.pivot_offset = half_size * 0.5
		# Половины пака рисуются ПОВЕРХ стопки карт: карты выглядят будто
		# вынутыми из пака, а не лежащими поверх него.
		left_half.z_index = 30
		right_half.z_index = 30
		_anim_layer.add_child(left_half)
		_anim_layer.add_child(right_half)
		# v29: половины запоминаются — гаснут при разлёте карт, а не сразу.
		_split_halves.append(left_half)
		_split_halves.append(right_half)
		var visual := _pack_visuals[pack_index]
		if is_instance_valid(visual):
			visual.visible = false
		# v29: половинки РАЗЪЕЗЖАЮТСЯ ГОРИЗОНТАЛЬНО в стороны — без полёта
		# вверх, без поворота и без растворения. Гаснут позже, когда карты
		# начинают разлетаться по списку (см. _start_scatter).
		var split_slide := half_size.x + 36.0
		var split_tween := create_tween().set_parallel(true)
		split_tween.tween_property(left_half, "position:x", pack_home.x - split_slide, SPLIT_DURATION).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		split_tween.tween_property(right_half, "position:x", right_home.x + split_slide, SPLIT_DURATION).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	# Внутри паков — карты рубашками вверх, одна над другой (созданы
	# заранее в begin_opening; здесь только показываем их).
	for slot in _card_slots:
		slot.visible = true
	get_tree().create_timer(SPLIT_DURATION + 0.12).timeout.connect(_on_split_finished)

func _on_split_finished() -> void:
	if is_inside_tree() and phase == Phase.SPLIT:
		_start_scatter()

func _start_scatter() -> void:
	phase = Phase.SCATTER
	AudioManager.play_sfx("pack_flip")
	# Центр списка сдвинут ВВЕРХ: снизу оставлено место под кнопку.
	var center := Vector2(size.x * 0.5, (size.y - BOTTOM_RESERVE) * 0.5)
	var total := _card_slots.size()
	for index in total:
		var slot: Control = _card_slots[index]
		var target := _slot_target(index, total, center)
		var scatter_tween := slot.create_tween()
		scatter_tween.tween_property(slot, "position", target, SCATTER_DURATION).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(index * SCATTER_STAGGER)
	# v29: после раскладки списка — границы прокрутки по высоте контента.
	if total > 5:
		var rows_used := int(ceil(float(total) / float(_grid_columns)))
		var content_height := float(rows_used) * CARD_SLOT_SIZE.y + float(rows_used - 1) * GRID_GAP + 40.0
		_update_scroll_bounds(content_height)
	# v29: половины паков плавно ГАСНУТ, когда карты разлетаются.
	for half in _split_halves:
		if is_instance_valid(half):
			var fade_tween := half.create_tween()
			fade_tween.tween_property(half, "modulate:a", 0.0, 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			fade_tween.finished.connect(func() -> void:
				if is_instance_valid(half):
					half.queue_free()
			)
	_split_halves.clear()
	get_tree().create_timer(SCATTER_DURATION + total * SCATTER_STAGGER + 0.05).timeout.connect(_on_scatter_finished)

# --- Раскладка карт ---------------------------------------------------------
# До 5 карт (один пак) — прежний ровный круг. При открытии сразу нескольких
# паков карты выстраиваются СПИСКОМ (рядами слева направо, сверху вниз):
# все карты ОДНОГО размера, пропорции карт не искажаются, а общий масштаб
# подбирается так, чтобы список занял максимум места зоны НАД КНОПКОЙ.

func _prepare_grid(total: int) -> void:
	_grid_columns = maxi(1, total)
	_grid_scale = 1.0
	if total <= 5:
		return
	# v29: карты списка больше НЕ СЖИМАЮТСЯ, чтобы уместиться на экране.
	# Колонок берём столько, сколько влезает по ширине в масштабе 1:1
	# (максимум 5), остальные ряды ПРОКРУЧИВАЮТСЯ.
	var avail_x := maxf(size.x - 64.0, CARD_SLOT_SIZE.x)
	var fit_columns := int((avail_x + GRID_GAP) / (CARD_SLOT_SIZE.x + GRID_GAP))
	_grid_columns = clampi(fit_columns, 1, 5)

func _slot_target(index: int, total: int, center: Vector2) -> Vector2:
	if total <= 5:
		var avail_x := maxf((size.x - CARD_SLOT_SIZE.x) * 0.5 - 14.0, 60.0)
		var avail_y := maxf((size.y - BOTTOM_RESERVE - CARD_SLOT_SIZE.y) * 0.5 - 14.0, 60.0)
		var radius := minf(size.x, size.y - BOTTOM_RESERVE) * 0.34
		radius = minf(radius, avail_x)
		radius = minf(radius, avail_y)
		radius = maxf(radius, 60.0)
		var base_angle := -PI * 0.5 + TAU * float(index) / float(total)
		return center + Vector2.from_angle(base_angle) * radius - CARD_SLOT_SIZE * 0.5
	# Список (v29): ряды в КООРДИНАТАХ КОНТЕНТА прокрутки. По ширине
	# центрируем во вью; по высоте центрируем, пока список влезает,
	# иначе кладём от верха с полем 20px и листаем колесом/полосой.
	var columns := _grid_columns
	var row := int(floor(float(index) / float(columns)))
	var column := index % columns
	var rows_used := int(ceil(float(total) / float(columns)))
	var grid_width := float(columns) * CARD_SLOT_SIZE.x + float(columns - 1) * GRID_GAP
	var grid_height := float(rows_used) * CARD_SLOT_SIZE.y + float(rows_used - 1) * GRID_GAP
	var view_width := size.x
	var view_height := maxf(size.y - BOTTOM_RESERVE, CARD_SLOT_SIZE.y)
	if is_instance_valid(_scroll_view) and _scroll_view.size.x > 1.0:
		view_width = _scroll_view.size.x
		view_height = _scroll_view.size.y
	var center_x := view_width * 0.5
	var center_y := maxf(view_height * 0.5, grid_height * 0.5 + 20.0)
	var x := center_x - grid_width * 0.5 + CARD_SLOT_SIZE.x * 0.5 + float(column) * (CARD_SLOT_SIZE.x + GRID_GAP)
	var y := center_y - grid_height * 0.5 + CARD_SLOT_SIZE.y * 0.5 + float(row) * (CARD_SLOT_SIZE.y + GRID_GAP)
	# Неполный последний ряд центрируется, чтобы список выглядел ровно.
	var in_last_row := total - (rows_used - 1) * columns
	if row == rows_used - 1 and in_last_row < columns:
		x += float(columns - in_last_row) * (CARD_SLOT_SIZE.x + GRID_GAP) * 0.5
	return Vector2(x, y) - CARD_SLOT_SIZE * 0.5

func _on_scatter_finished() -> void:
	if is_inside_tree() and phase == Phase.SCATTER:
		_start_flip()

func _start_flip() -> void:
	if _card_slots.is_empty():
		_reset_to_idle()
		return
	phase = Phase.FLIP
	if is_instance_valid(_collect_button):
		_collect_button.visible = true
		_collect_button.disabled = false
	if is_instance_valid(_flip_hint):
		_flip_hint.visible = true
	for slot in _card_slots:
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		slot.gui_input.connect(_on_slot_gui_input.bind(slot))
		slot.mouse_entered.connect(_on_slot_mouse_entered.bind(slot))
		slot.mouse_exited.connect(_on_slot_mouse_exited.bind(slot))
	# v29: полоса прокрутки появляется, если список выше вью.
	if is_instance_valid(_scroll_bar):
		_scroll_bar.visible = _scroll_max > 1.0

# --- Карты: рубашка, лицо, переворот ---------------------------------------

func _create_card_slots() -> void:
	_card_slots.clear()
	_flipped_count = 0
	for index in _reward_cards.size():
		var slot := Control.new()
		slot.size = CARD_SLOT_SIZE
		slot.pivot_offset = CARD_SLOT_SIZE * 0.5
		slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
		# v16: карты стартуют ИЗ СВОИХ ПАКОВ — карта i лежит в паке i.
		var pack_index := 0
		if _reward_cards.size() == _pack_amount * 5:
			pack_index = int(float(index) / 5.0)
		else:
			pack_index = index % _pack_amount
		var pack_center := size * 0.5
		if pack_index < _pack_centers.size():
			pack_center = _pack_centers[pack_index]
		slot.position = pack_center - CARD_SLOT_SIZE * 0.5
		# v41: рубашка получает РАМКУ РЕДКОСТИ этой карты.
		var back := _make_card_back(_reward_cards[index].rarity)
		back.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		slot.add_child(back)
		var aura := _make_card_aura(_reward_cards[index].rarity)
		aura.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		aura.offset_left = -AURA_OUTSET
		aura.offset_top = -AURA_OUTSET
		aura.offset_right = AURA_OUTSET
		aura.offset_bottom = AURA_OUTSET
		aura.visible = false
		slot.add_child(aura)
		var front := _make_card_front(_reward_cards[index])
		front.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		front.visible = false
		slot.add_child(front)
		slot.set_meta("back", back)
		slot.set_meta("aura", aura)
		slot.set_meta("front", front)
		slot.set_meta("flipped", false)
		slot.set_meta("flipping", false)
		slot.set_meta("taken", false)
		# Все карты списка одного размера, пропорции сохранены.
		slot.scale = Vector2.ONE * _grid_scale
		slot.set_meta("base_scale", _grid_scale)
		_scroll_content.add_child(slot)
		_card_slots.append(slot)

func _make_card_back(card_rarity: int = 0) -> Control:
	# v41: рубашка карты в открытии пака несёт РАМКУ ЦВЕТА РЕДКОСТИ карты
	# (обычная — спокойная светлая, серебряная — серебро, золотая — золото)
	# и мягкое свечение той же редкости.
	var clamped_rarity := clampi(int(card_rarity), 0, 2)
	var rarity_tint: Color = UiStyle.rarity_color(clamped_rarity)
	var back := Panel.new()
	var back_style := StyleBoxFlat.new()
	back_style.bg_color = Color(0.055, 0.058, 0.075)
	back_style.border_color = rarity_tint
	back_style.set_border_width_all(2 if clamped_rarity > 0 else 1)
	back_style.set_corner_radius_all(12)
	# v71: у ОБЫЧНЫХ карт свечения на рубашке нет вообще.
	if clamped_rarity == 0:
		back_style.shadow_color = Color(rarity_tint.r, rarity_tint.g, rarity_tint.b, 0.0)
		back_style.shadow_size = 0
	else:
		back_style.shadow_color = Color(rarity_tint.r, rarity_tint.g, rarity_tint.b, 0.30 + 0.15 * float(clamped_rarity))
		back_style.shadow_size = 6 + 4 * clamped_rarity
	back.add_theme_stylebox_override("panel", back_style)
	# Рубашка карты — файл «card back» из папки обложек (assets/Pics/Cards);
	# если файла нет — резервная рубашка-заглушка ниже.
	var back_texture := CardDatabase.get_card_back_texture()
	if back_texture != null:
		var back_rect := TextureRect.new()
		back_rect.texture = back_texture
		back_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		back_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		back_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		back_rect.offset_left = 6.0
		back_rect.offset_top = 6.0
		back_rect.offset_right = -6.0
		back_rect.offset_bottom = -6.0
		back_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back.add_child(back_rect)
		back.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return back
	var gradient := Gradient.new()
	gradient.colors = PackedColorArray([Color(0.13, 0.14, 0.23), Color(0.04, 0.045, 0.08)])
	var gradient_texture := GradientTexture2D.new()
	gradient_texture.gradient = gradient
	gradient_texture.fill_from = Vector2(0.0, 0.0)
	gradient_texture.fill_to = Vector2(0.0, 1.0)
	var gradient_rect := TextureRect.new()
	gradient_rect.texture = gradient_texture
	gradient_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	gradient_rect.stretch_mode = TextureRect.STRETCH_SCALE
	gradient_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gradient_rect.offset_left = 7.0
	gradient_rect.offset_top = 7.0
	gradient_rect.offset_right = -7.0
	gradient_rect.offset_bottom = -7.0
	gradient_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_child(gradient_rect)
	var star_resource: Texture2D = load("res://assets/CardIcons/star.png")
	if star_resource != null:
		var star := TextureRect.new()
		star.texture = star_resource
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		star.modulate = Color(0.92, 0.78, 0.38)
		star.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
		star.offset_left = -30.0
		star.offset_right = 30.0
		star.offset_top = -30.0
		star.offset_bottom = 30.0
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back.add_child(star)
	var back_label := Label.new()
	back_label.text = "CARDS"
	back_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	back_label.add_theme_font_size_override("font_size", 13)
	back_label.add_theme_color_override("font_color", Color(0.82, 0.7, 0.4))
	back_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	back_label.offset_top = -30.0
	back_label.offset_bottom = -10.0
	back_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	back.add_child(back_label)
	back.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return back

func _make_card_aura(card_rarity: int) -> Control:
	# v41: аура стала ТРЁХСЛОЙНОЙ и «живой» (пульсирует):
	#   1) внешний мягкий ореол — большое пульсирующее свечение цвета редкости;
	#   2) среднее кольцо — цветная окантовка с лёгким свечением;
	#   3) внутренний яркий ободок прямо по краю карты.
	# (обычная — скромная светлая, серебряная — серебристая, золотая — золотая).
	var clamped_rarity := clampi(card_rarity, 0, 2)
	# v71: у ОБЫЧНЫХ карт сияния НЕТ ВООБЩЕ (и на обложке тоже) — пустая аура.
	if clamped_rarity == 0:
		return PackAura.new()
	var aura_color: Color = AURA_COLORS[clamped_rarity]
	var strength: float = AURA_STRENGTH[clamped_rarity]
	var glow_base: float = AURA_GLOW_SIZES[clamped_rarity]
	var container := PackAura.new()
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Слой 1 — внешний пульсирующий ореол.
	var glow_panel := Panel.new()
	var glow_style := StyleBoxFlat.new()
	glow_style.bg_color = Color(aura_color.r, aura_color.g, aura_color.b, 0.0)
	glow_style.set_border_width_all(0)
	glow_style.set_corner_radius_all(16)
	glow_style.shadow_color = Color(aura_color.r, aura_color.g, aura_color.b, strength * 0.72)
	glow_style.shadow_size = int(glow_base)
	glow_panel.add_theme_stylebox_override("panel", glow_style)
	glow_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glow_panel.offset_left = -AURA_OUTSET * 2.0
	glow_panel.offset_top = -AURA_OUTSET * 2.0
	glow_panel.offset_right = AURA_OUTSET * 2.0
	glow_panel.offset_bottom = AURA_OUTSET * 2.0
	glow_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(glow_panel)
	# Слой 2 — среднее кольцо.
	var ring_panel := Panel.new()
	var ring_style := StyleBoxFlat.new()
	ring_style.bg_color = Color(aura_color.r, aura_color.g, aura_color.b, 0.0)
	ring_style.set_border_width_all(2)
	ring_style.border_color = Color(aura_color.r, aura_color.g, aura_color.b, strength)
	ring_style.set_corner_radius_all(12)
	ring_style.shadow_color = Color(aura_color.r, aura_color.g, aura_color.b, strength * 0.45)
	ring_style.shadow_size = maxi(3, int(glow_base * 0.4))
	ring_panel.add_theme_stylebox_override("panel", ring_style)
	ring_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ring_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(ring_panel)
	# Слой 3 — яркий ободок по краю карты.
	var rim_panel := Panel.new()
	var rim_style := StyleBoxFlat.new()
	rim_style.bg_color = Color(aura_color.r, aura_color.g, aura_color.b, 0.0)
	rim_style.set_border_width_all(1)
	rim_style.border_color = Color(minf(1.0, aura_color.r + 0.18), minf(1.0, aura_color.g + 0.18), minf(1.0, aura_color.b + 0.18), minf(1.0, strength + 0.2))
	rim_style.set_corner_radius_all(10)
	rim_panel.add_theme_stylebox_override("panel", rim_style)
	rim_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	rim_panel.offset_left = 2.0
	rim_panel.offset_top = 2.0
	rim_panel.offset_right = -2.0
	rim_panel.offset_bottom = -2.0
	rim_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	container.add_child(rim_panel)
	container.setup_aura(glow_panel, glow_style, glow_base, glow_base * 0.45)
	return container

# v41: живая аура открытия пака — пульсация свечения без внешних твинов.
class PackAura extends Control:
	var pulse_time := 0.0
	var glow_panel: Panel = null
	var glow_style: StyleBoxFlat = null
	var glow_base := 12.0
	var glow_amp := 5.0

	func setup_aura(panel: Panel, style: StyleBoxFlat, base_size: float, amp: float) -> void:
		glow_panel = panel
		glow_style = style
		glow_base = base_size
		glow_amp = amp

	func _process(delta: float) -> void:
		pulse_time += delta
		var wave := 0.5 + 0.5 * sin(pulse_time * 2.6)
		# Пульсирует только ВНУТРЕННЕЕ свечение: modulate контейнера остаётся
		# под управлением анимации переворота карты.
		if is_instance_valid(glow_panel):
			glow_panel.modulate.a = 0.72 + 0.28 * wave
		if glow_style != null and is_instance_valid(glow_panel):
			glow_style.shadow_size = int(glow_base + glow_amp * wave)
			glow_panel.queue_redraw()

func _make_card_front(card_data: CardData) -> Control:
	var card := Card.new()
	card.level_stars_enabled = false
	card.hide_price_and_energy = true
	# v52: из пака карта выходит 1 УРОВНЯ без опыта — превью тоже
	# показывает картинку первого уровня (preview_level = 1).
	card.setup(card_data, true, true, false, 1)
	card.set_process(false)
	card.price_panel_background_enabled = false
	card.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return card

func _on_slot_gui_input(event: InputEvent, slot: Control) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if bool(slot.get_meta("taken", false)):
			return
		if bool(slot.get_meta("flipped", false)) or bool(slot.get_meta("flipping", false)):
			# v16: ОТКРЫТАЯ КАРТА ЗАБИРАЕТСЯ КЛИКОМ — кнопку «забрать всё»
			# нажимать не обязательно.
			_take_single_card(slot)
		elif phase == Phase.FLIP:
			_flip_slot(slot)

func _on_slot_mouse_entered(slot: Control) -> void:
	if phase != Phase.FLIP or bool(slot.get_meta("flipped", false)) or bool(slot.get_meta("flipping", false)) or bool(slot.get_meta("taken", false)):
		return
	_kill_hover_tween(slot)
	var base_scale := float(slot.get_meta("base_scale", 1.0))
	var hover_tween := slot.create_tween()
	hover_tween.tween_property(slot, "scale", Vector2.ONE * base_scale * 1.09, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	slot.set_meta("hover_tween", hover_tween)

func _kill_hover_tween(slot: Control) -> void:
	# Мета "hover_tween" может отсутствовать (карту ещё не наводили мышью —
	# например, при «Перевернуть все»), поэтому сначала проверяем has_meta:
	# get_meta с отсутствующим ключом пишет ошибку в консоль.
	if not slot.has_meta("hover_tween"):
		return
	var hover_tween: Variant = slot.get_meta("hover_tween")
	if hover_tween is Tween and is_instance_valid(hover_tween):
		(hover_tween as Tween).kill()
	slot.remove_meta("hover_tween")

func _on_slot_mouse_exited(slot: Control) -> void:
	if bool(slot.get_meta("flipping", false)) or bool(slot.get_meta("taken", false)):
		return
	_kill_hover_tween(slot)
	if not bool(slot.get_meta("flipped", false)):
		var base_scale := float(slot.get_meta("base_scale", 1.0))
		var restore_tween := slot.create_tween()
		restore_tween.tween_property(slot, "scale", Vector2.ONE * base_scale, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

# --- Кнопка «ЗАБРАТЬ КАРТЫ»: переворот + забирание -------------------------

func _collect_pressed() -> void:
	# Единая кнопка: первый клик переворачивает все оставшиеся карты
	# (с небольшими задержками между картами); когда перевёрнуты все,
	# карты забираются автоматически. Повторный клик по кнопке, клик по
	# пустому месту зоны или Пробел пропускают анимацию переворота.
	if phase == Phase.DONE:
		AudioManager.play_sfx("click")
		_take_cards()
		return
	if phase != Phase.FLIP:
		return
	AudioManager.play_sfx("click")
	if not _collect_requested:
		_collect_requested = true
		_flip_all_remaining()
	else:
		_skip_flip_animation()

func _flip_all_remaining() -> void:
	var delay := 0.0
	for slot in _card_slots:
		if not is_instance_valid(slot):
			continue
		if bool(slot.get_meta("flipped", false)) or bool(slot.get_meta("flipping", false)) or bool(slot.get_meta("taken", false)):
			continue
		delay += FLIP_STAGGER
		get_tree().create_timer(delay).timeout.connect(_flip_slot.bind(slot))

func _skip_flip_animation() -> void:
	# Мгновенно доводит все карты до перевёрнутого состояния и забирает их.
	for slot in _card_slots:
		if not is_instance_valid(slot) or bool(slot.get_meta("flipped", false)) or bool(slot.get_meta("taken", false)):
			continue
		_kill_hover_tween(slot)
		# v20: мета "flip_tween" есть только у карт, которые УЖЕ начали
		# переворачиваться. get_meta по отсутствующему ключу пишет ошибку в
		# консоль даже с default-значением — поэтому сначала has_meta.
		if slot.has_meta("flip_tween"):
			var flip_tween: Variant = slot.get_meta("flip_tween")
			if flip_tween is Tween and is_instance_valid(flip_tween):
				(flip_tween as Tween).kill()
			slot.remove_meta("flip_tween")
		var back: Control = slot.get_meta("back")
		var front: Control = slot.get_meta("front")
		var aura: Control = slot.get_meta("aura")
		slot.scale = Vector2.ONE * float(slot.get_meta("base_scale", 1.0))
		if is_instance_valid(back):
			back.visible = false
		if is_instance_valid(front):
			front.visible = true
		if is_instance_valid(aura):
			aura.visible = true
			aura.modulate.a = 1.0
		slot.set_meta("flipping", false)
		slot.set_meta("flipped", true)
		_flipped_count += 1
	if phase == Phase.FLIP:
		_take_cards()

func _flip_slot(slot) -> void:
	# v20: параметр БЕЗ типа. Слот привязывается к timeout таймера; если к
	# моменту срабатывания слот освободился (выход с экрана во время
	# анимации), передача freed-объекта в типизированный Control падала
	# «Cannot convert argument 1 from Object to Object» прямо в сигнале.
	# Без типа конвертация не выполняется, а проверка ниже отсеивает мусор.
	if phase != Phase.FLIP or not is_instance_valid(slot):
		return
	if bool(slot.get_meta("flipped", false)) or bool(slot.get_meta("flipping", false)) or bool(slot.get_meta("taken", false)):
		return
	slot.set_meta("flipping", true)
	_kill_hover_tween(slot)
	var base_scale := float(slot.get_meta("base_scale", 1.0))
	slot.scale = Vector2.ONE * base_scale
	AudioManager.play_sfx("pack_reveal")
	var back: Control = slot.get_meta("back")
	var front: Control = slot.get_meta("front")
	var aura: Control = slot.get_meta("aura")
	# Явный тип Tween: slot в _flip_slot намеренно без типа (Variant из
	# callback'а таймера), поэтому «:=» не может вывести тип и парсер падает
	# с «Cannot infer the type of "flip_tween"».
	var flip_tween: Tween = slot.create_tween()
	slot.set_meta("flip_tween", flip_tween)
	flip_tween.tween_property(slot, "scale:x", 0.02, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	flip_tween.tween_callback(func() -> void:
		back.visible = false
		front.visible = true
		# Аура по редкости плавно проявляется вместе с картой.
		if is_instance_valid(aura):
			aura.visible = true
			aura.modulate.a = 0.0
			var aura_tween := aura.create_tween()
			aura_tween.tween_property(aura, "modulate:a", 1.0, 0.3)
	)
	# v16: возврат НЕ к 1.0, а к базовому масштабу списка — раньше при
	# открытии нескольких паков карта после переворота «расплющивалась»
	# (scale.x = 1 при scale.y = base_scale) и наезжала на соседей.
	flip_tween.tween_property(slot, "scale:x", base_scale, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	flip_tween.finished.connect(func() -> void:
		slot.set_meta("flipping", false)
		slot.set_meta("flipped", true)
		_flipped_count += 1
		_on_flip_progress()
	)

func _on_flip_progress() -> void:
	# Все карты перевёрнуты: если забирание уже запрошено кнопкой —
	# забираем сами, иначе ждём кликов по картам или нажатия кнопки.
	if phase != Phase.FLIP or _flipped_count < _card_slots.size():
		return
	if _collect_requested:
		get_tree().create_timer(TAKE_DELAY).timeout.connect(_take_cards)
	else:
		_finish_opening()

func _finish_opening() -> void:
	phase = Phase.DONE
	AudioManager.play_sfx("pack_done")
	if is_instance_valid(_done_label):
		_done_label.visible = true
	if is_instance_valid(_flip_hint):
		_flip_hint.visible = false
	if is_instance_valid(_collect_button):
		_collect_button.visible = true
		_collect_button.disabled = false

# --- Сбор одной карты кликом (v16) ------------------------------------------

func _take_single_card(slot: Control) -> void:
	# Открытая карта улетает вниз и считается собранной. Сами копии уже
	# добавлены в коллекцию при вскрытии паков — анимация только визуальная.
	if phase != Phase.FLIP and phase != Phase.DONE:
		return
	if not is_instance_valid(slot) or bool(slot.get_meta("taken", false)):
		return
	slot.set_meta("taken", true)
	slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_kill_hover_tween(slot)
	AudioManager.play_sfx("pack_reward")
	var base_scale := float(slot.get_meta("base_scale", 1.0))
	var target := Vector2(size.x * 0.5 + randf_range(-80.0, 80.0), size.y + CARD_SLOT_SIZE.y * base_scale * 0.6)
	var take_tween := slot.create_tween().set_parallel(true)
	take_tween.tween_property(slot, "position", target - CARD_SLOT_SIZE * 0.5, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	take_tween.tween_property(slot, "modulate:a", 0.0, 0.4).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	take_tween.finished.connect(func() -> void:
		if is_instance_valid(slot):
			slot.visible = false
	)
	if _all_slots_taken():
		# Все карты собраны кликами — завершаем открытие сами.
		get_tree().create_timer(0.45).timeout.connect(_take_cards)

func _all_slots_taken() -> bool:
	for slot in _card_slots:
		if is_instance_valid(slot) and not bool(slot.get_meta("taken", false)):
			return false
	return true

func _take_cards() -> void:
	if phase != Phase.FLIP and phase != Phase.DONE:
		return
	var opened_rarity := pack_rarity
	_reset_to_idle()
	opening_finished.emit(opened_rarity)

# --- Пропуск анимации: Пробел ------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_SPACE:
		if phase == Phase.FLIP and _collect_requested:
			_skip_flip_animation()
			var viewport := get_viewport()
			if viewport != null:
				viewport.set_input_as_handled()

func _reset_to_idle() -> void:
	phase = Phase.IDLE
	_collect_requested = false
	for slot in _card_slots:
		if is_instance_valid(slot):
			slot.queue_free()
	_card_slots.clear()
	for visual in _pack_visuals:
		if is_instance_valid(visual):
			visual.queue_free()
	_pack_visuals.clear()
	_pack_homes.clear()
	_pack_fly_origins.clear()
	_pack_centers.clear()
	if is_instance_valid(_anim_layer):
		for child in _anim_layer.get_children():
			child.queue_free()
	_flipped_count = 0
	# v29: сброс прокрутки списка и половин паков.
	_split_halves.clear()
	_scroll_value = 0.0
	_scroll_max = 0.0
	if is_instance_valid(_scroll_content):
		_scroll_content.position = Vector2.ZERO
	if is_instance_valid(_scroll_bar):
		_scroll_bar.visible = false
	if is_instance_valid(_done_label):
		_done_label.visible = false
	if is_instance_valid(_collect_button):
		_collect_button.visible = false
		_collect_button.disabled = false
	if is_instance_valid(_flip_hint):
		_flip_hint.visible = false
	if is_instance_valid(_idle_box):
		# v36: в режиме оверлея экран ожидания не показывается никогда.
		_idle_box.visible = not overlay_mode
	# v32: убрать пак с зоны и кнопку «ОТКРЫТЬ».
	_clear_pending_pack()

# --- v32: пак на зоне и кнопка «ОТКРЫТЬ» ------------------------------------

func _build_pending_ui() -> void:
	_pending_box = VBoxContainer.new()
	_pending_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_pending_box.add_theme_constant_override("separation", 12)
	_pending_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pending_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_pending_box.offset_left = -150.0
	_pending_box.offset_right = 150.0
	_pending_box.offset_top = -170.0
	_pending_box.offset_bottom = 120.0
	_pending_box.visible = false
	add_child(_pending_box)
	_pending_pack_holder = CenterContainer.new()
	_pending_pack_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pending_box.add_child(_pending_pack_holder)
	_refresh_pending_pack_visual()
	_open_button = Button.new()
	_open_button.text = LocX.t("open")
	_open_button.add_theme_font_size_override("font_size", 20)
	_open_button.custom_minimum_size = Vector2(280, 54)
	_open_button.focus_mode = Control.FOCUS_NONE
	_open_button.pressed.connect(_on_open_button_pressed)
	_pending_box.add_child(_open_button)
	_pending_box.set_meta("open_button", _open_button)

func _stage_pending_pack(rarity: int, amount: int) -> void:
	# Пак ложится в зону: показываем визуал пака и кнопку «ОТКРЫТЬ».
	_pending_rarity = clampi(rarity, 0, 2)
	_pending_amount = maxi(1, amount)
	_refresh_pending_pack_visual()
	# v35: пак лежит на зоне — надпись «ЗОНА ОТКРЫТИЯ ПАКОВ» скрыта.
	if is_instance_valid(_idle_box):
		_idle_box.visible = false
	if is_instance_valid(_pending_box):
		_pending_box.visible = true
		if _pending_amount > 1:
			_open_button.text = LocX.t("open_d") % _pending_amount
		else:
			_open_button.text = LocX.t("open")
		_pending_box.move_to_front()

func _refresh_pending_pack_visual() -> void:
	if not is_instance_valid(_pending_pack_holder):
		return
	for child in _pending_pack_holder.get_children():
		child.queue_free()
	_pack_texture = CardDatabase.load_card_pack_texture(maxi(_pending_rarity, 0))
	var staged_pack := _make_pack_visual()
	# v36: пак на панели действий тоже подрос (пропорция от 230×320).
	staged_pack.custom_minimum_size = Vector2(145.0, 202.0)
	staged_pack.size = Vector2(145.0, 202.0)
	_pending_pack_holder.add_child(staged_pack)

func _clear_pending_pack() -> void:
	_pending_rarity = -1
	_pending_amount = 1
	if is_instance_valid(_pending_box):
		_pending_box.visible = false
	# v35: зона снова пуста — надпись возвращается.
	if is_instance_valid(_idle_box):
		_idle_box.visible = true

func _on_open_button_pressed() -> void:
	if _pending_rarity < 0:
		return
	var rarity := _pending_rarity
	var amount := _pending_amount
	var from_global := get_global_mouse_position()
	if is_instance_valid(_pending_box):
		from_global = _pending_box.global_position + _pending_box.size * 0.5
	_clear_pending_pack()
	open_requested.emit(rarity, amount, from_global)

# --- Визуал пака ------------------------------------------------------------

func _make_pack_visual() -> Control:
	if _pack_texture != null:
		var pack_rect := TextureRect.new()
		pack_rect.texture = _pack_texture
		pack_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pack_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pack_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return pack_rect
	return _make_pack_placeholder(PACK_SIZE)

func _make_pack_half(is_left: bool) -> Control:
	if _pack_texture != null:
		var atlas := AtlasTexture.new()
		atlas.atlas = _pack_texture
		var half_width := _pack_texture.get_width() * 0.5
		var region := Rect2(0.0 if is_left else half_width, 0.0, half_width, _pack_texture.get_height())
		atlas.region = region
		var half_rect := TextureRect.new()
		half_rect.texture = atlas
		half_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		half_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		half_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return half_rect
	var half := _make_pack_placeholder(PACK_SIZE * 0.5)
	return half

func _make_pack_placeholder(minimum_size: Vector2) -> Control:
	var placeholder := Panel.new()
	var placeholder_style := StyleBoxFlat.new()
	placeholder_style.bg_color = RARITY_COLORS[pack_rarity].darkened(0.62)
	# v16: рамка убрана — чистая заливка с закруглениями.
	placeholder_style.set_border_width_all(0)
	placeholder_style.set_corner_radius_all(14)
	placeholder.add_theme_stylebox_override("panel", placeholder_style)
	var name_label := Label.new()
	name_label.text = _pack_name(pack_rarity)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 18)
	name_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placeholder.add_child(name_label)
	placeholder.custom_minimum_size = minimum_size
	placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return placeholder

# --- Перетаскивание паков в зону --------------------------------------------
# Перетаскивание открывает ВЫБРАННОЕ КОЛИЧЕСТВО паков: в данных переноса
# передаётся pack_amount, а превью у курсора показывает нужное число паков
# (не больше пяти картинок).

func _can_drop_data(_position: Vector2, data: Variant) -> bool:
	return phase == Phase.IDLE and data is Dictionary and data.has("pack_rarity")

func _drop_data(_position: Vector2, data: Variant) -> void:
	if data is Dictionary and data.has("pack_rarity"):
		# v32: пак НЕ открывается сам — ложится в зону и ждёт кнопку «ОТКРЫТЬ».
		_stage_pending_pack(int(data["pack_rarity"]), maxi(1, int(data.get("pack_amount", 1))))
