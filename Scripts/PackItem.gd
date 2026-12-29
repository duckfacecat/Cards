# v71: паки ЕЩЁ КРУПЧЕ — x1.5 к размерам v70 (вкладка 129x180, перенос 150x201);
# v70: паки визуально крупнее — вкладка «ОТКРЫТЬ ПАКИ» (86x120 вместо 62x86) и превью при переносе (100x134 вместо 72x96);
# v63: ОТСТУПЫ ПЕРЕВЕДЕНЫ НА ТАБУЛЯЦИЮ (ранговое отображение, структура парсера сохранена); v61: перенос паков КАК У КАРТ — пак держится за точку захвата курсора и покачивается (DragVisual);
extends PanelContainer
## Элемент списка паков во вкладке «ОТКРЫТЬ ПАКИ» Комнаты игрока.
## Количество паков показывается стопкой картинок (как в магазине):
## 1..5 картинок по числу паков; если паков больше 5 — 5 картинок и
## подпись «× N» снизу. Открытие предлагается по ДВОЙНОМУ клику
## (с подтверждением «ДА»); перетаскивание левой кнопкой мыши —
## перенос пака в зону открытия.

signal open_requested(pack_rarity: int, from_global: Vector2)

const UiStyle := preload("res://Scripts/UiStyle.gd")

const PACK_NAMES: PackedStringArray = ["ОБЫЧНЫЙ ПАК", "СЕРЕБРЯНЫЙ ПАК", "ЗОЛОТОЙ ПАК"]
const PACK_DESCRIPTIONS: PackedStringArray = [
	"Преимущественно обычные карты",
	"Серебряные и золотые карты",
	"Только золотые карты",
]
const RARITY_COLORS: Array[Color] = [
	Color(0.62, 0.67, 0.75),
	Color(0.80, 0.84, 0.92),
	Color(0.95, 0.75, 0.28),
]
# Геометрия стопки картинок пака (веер, как в магазине).
# v70: паки ВИЗУАЛЬНО КРУПЧЕ (вкладка «ОТКРЫТЬ ПАКИ» и перенос).
# v71: паки ЕЩЁ КРУПЧЕ — x1.5 к размерам v70.
const FAN_IMAGE_SIZE := Vector2(129.0, 180.0)
const FAN_STEP_X := 13.0
const DRAG_IMAGE_SIZE := Vector2(150.0, 201.0)
const FAN_STEP_ANGLE := 3.5
const FAN_MAX_IMAGES := 5

var pack_rarity: int = 0
var _pack_texture: Texture2D = null
var _item_style: StyleBoxFlat = null
var _amount_spin: SpinBox = null

func setup(rarity: int, count: int) -> void:
	pack_rarity = clampi(rarity, 0, 2)
	_pack_texture = CardDatabase.load_card_pack_texture(pack_rarity)
	mouse_filter = Control.MOUSE_FILTER_STOP
	# v16: РАМКИ У ПАКОВ УБРАНЫ — элемент списка без подложки и границы;
	# при наведении остаётся только мягкая подсветка фона.
	_item_style = StyleBoxFlat.new()
	_item_style.bg_color = Color(1.0, 1.0, 1.0, 0.0)
	_item_style.set_border_width_all(0)
	_item_style.set_corner_radius_all(14)
	_item_style.content_margin_left = 12.0
	_item_style.content_margin_top = 10.0
	_item_style.content_margin_right = 12.0
	_item_style.content_margin_bottom = 10.0
	add_theme_stylebox_override("panel", _item_style)
	mouse_entered.connect(_set_hover_border.bind(true))
	mouse_exited.connect(_set_hover_border.bind(false))
	var content := HBoxContainer.new()
	content.add_theme_constant_override("separation", 12)
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(content)
	content.add_child(_make_pack_fan(count))
	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	info.add_theme_constant_override("separation", 4)
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(info)
	var name_label := Label.new()
	name_label.text = PACK_NAMES[pack_rarity]
	name_label.add_theme_font_size_override("font_size", 15)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(name_label)
	var description_label := Label.new()
	description_label.text = PACK_DESCRIPTIONS[pack_rarity]
	UiStyle.style_muted(description_label, 11)
	description_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(description_label)
	var hint_label := Label.new()
	hint_label.text = "Двойной клик или перетаскивание в зону —\nоткрыть выбранное количество паков"
	UiStyle.style_muted(hint_label, 10)
	hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	info.add_child(hint_label)
	# Сколько паков открыть за раз: выбор НЕ запускает открытие. Открытие
	# происходит так же, как у одного пака — двойным кликом или
	# перетаскиванием в зону.
	if count > 1:
		var amount_row := HBoxContainer.new()
		amount_row.add_theme_constant_override("separation", 8)
		amount_row.mouse_filter = Control.MOUSE_FILTER_STOP
		var amount_label := Label.new()
		amount_label.text = "Открыть за раз:"
		UiStyle.style_muted(amount_label, 11)
		amount_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		amount_row.add_child(amount_label)
		var amount_spin := SpinBox.new()
		amount_spin.min_value = 1
		amount_spin.max_value = mini(count, 5)
		amount_spin.value = 1
		amount_spin.step = 1
		amount_spin.custom_minimum_size = Vector2(84, 30)
		amount_spin.tooltip_text = "Сколько паков открыть одним двойным кликом"
		amount_row.add_child(amount_spin)
		_amount_spin = amount_spin
		info.add_child(amount_row)

func _set_hover_border(hovered: bool) -> void:
	# v16: рамок нет — при наведении лишь слегка подсвечивается фон.
	if _item_style == null:
		return
	_item_style.bg_color = Color(1.0, 1.0, 1.0, 0.045) if hovered else Color(1.0, 1.0, 1.0, 0.0)

func _make_pack_fan(count: int) -> Control:
	# Стопка картинок пака: верхняя лежит ровно, каждая следующая под ней
	# чуть сильнее наклонена вправо и выступает правее. Если паков больше
	# пяти — показываются 5 картинок и подпись «× N» снизу.
	var visible_count := clampi(count, 1, FAN_MAX_IMAGES)
	var fan_height := FAN_IMAGE_SIZE.y + 8.0 + (16.0 if count > FAN_MAX_IMAGES else 0.0)
	var fan := Control.new()
	fan.custom_minimum_size = Vector2(FAN_IMAGE_SIZE.x + FAN_STEP_X * float(visible_count - 1) + 4.0, fan_height)
	fan.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for layer in range(visible_count):
		var depth := float(visible_count - 1 - layer) # 0 у самой верхней картинки
		if _pack_texture != null:
			var pack_image := TextureRect.new()
			pack_image.texture = _pack_texture
			pack_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			pack_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			pack_image.size = FAN_IMAGE_SIZE
			pack_image.position = Vector2(depth * FAN_STEP_X, 4.0)
			pack_image.pivot_offset = FAN_IMAGE_SIZE * 0.5
			pack_image.rotation_degrees = depth * FAN_STEP_ANGLE
			pack_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
			fan.add_child(pack_image)
		else:
			var placeholder := _make_pack_placeholder(FAN_IMAGE_SIZE)
			placeholder.position = Vector2(depth * FAN_STEP_X, 4.0)
			fan.add_child(placeholder)
	if count > FAN_MAX_IMAGES:
		var count_label := Label.new()
		count_label.text = "× %d" % count
		count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		count_label.add_theme_font_size_override("font_size", 11)
		count_label.add_theme_color_override("font_color", UiStyle.COLOR_MUTED)
		count_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		count_label.offset_top = -16.0
		count_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		fan.add_child(count_label)
	return fan

func _make_pack_preview(preview_size: Vector2) -> Control:
	if _pack_texture != null:
		var preview_rect := TextureRect.new()
		preview_rect.texture = _pack_texture
		preview_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		preview_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		preview_rect.custom_minimum_size = preview_size
		preview_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		return preview_rect
	return _make_pack_placeholder(preview_size)

func _make_pack_placeholder(minimum_size: Vector2) -> Control:
	var placeholder := Panel.new()
	var placeholder_style := StyleBoxFlat.new()
	placeholder_style.bg_color = RARITY_COLORS[pack_rarity].darkened(0.62)
	# v16: без рамки — чистая заливка с закруглениями.
	placeholder_style.set_border_width_all(0)
	placeholder_style.set_corner_radius_all(10)
	placeholder.add_theme_stylebox_override("panel", placeholder_style)
	placeholder.custom_minimum_size = minimum_size
	placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var name_label := Label.new()
	name_label.text = PACK_NAMES[pack_rarity]
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 12)
	name_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	placeholder.add_child(name_label)
	return placeholder

func _selected_amount() -> int:
	# Выбранное количество паков для открытия (1..5).
	if _amount_spin != null and is_instance_valid(_amount_spin):
		return clampi(int(_amount_spin.value), 1, 5)
	return 1

func _make_drag_preview(amount: int) -> Control:
	# Превью у курсора при перетаскивании: нужное количество паков
	# (если выбрано больше пяти — показываются пять картинок).
	var visible_count := clampi(amount, 1, 5)
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for layer in range(visible_count):
		var depth := float(visible_count - 1 - layer) # 0 у самой верхней картинки
		var pack_image := _make_pack_preview(DRAG_IMAGE_SIZE)
		pack_image.size = DRAG_IMAGE_SIZE
		pack_image.position = Vector2(depth * 12.0, depth * 8.0)
		pack_image.pivot_offset = DRAG_IMAGE_SIZE * 0.5
		pack_image.rotation_degrees = depth * 2.5
		pack_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(pack_image)
	return holder

func _make_drag_preview_holder(amount: int) -> Control:
	# v61: контейнер превью фиксированного размера (веер из картинок пака).
	# Верхняя картинка всегда лежит в позиции (0, 0) и имеет размер 72x96 —
	# за неё пак «держится» курсором (см. _get_drag_data).
	var visible_count := clampi(amount, 1, 5)
	var holder := _make_drag_preview(visible_count)
	var preview_size := Vector2(DRAG_IMAGE_SIZE.x + 12.0 * float(visible_count - 1), DRAG_IMAGE_SIZE.y + 8.0 * float(visible_count - 1))
	holder.custom_minimum_size = preview_size
	holder.size = preview_size
	holder.clip_contents = false
	return holder

func _get_drag_data(at_position: Vector2) -> Variant:
	# Перетаскивание паков левой кнопкой мыши в зону открытия: переносит
	# ВЫБРАННОЕ КОЛИЧЕСТВО паков, превью показывает нужное число картинок.
	# v61: анимация переноса СДЕЛАНА ТАКОЙ ЖЕ, как у перетаскивания КАРТ
	# (Card._get_drag_data):
	#   1) пак держится ЗА ТО МЕСТО, где курсор его схватил (не за центр);
	#   2) при движении пак ПОКАЧИВАЕТСЯ (DragVisual.gd — наклон и лёгкое
	#      растяжение от скорости курсора).
	var amount := _selected_amount()
	var wrapper := Control.new()
	wrapper.set_script(load("res://Scripts/DragVisual.gd"))
	wrapper.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wrapper.clip_contents = false
	# v64: z_index 4096 — пак при переносе рисуется ПОВЕРХ плиток
	# коллекции (у наведённой/выделенной плитки z_index=3).
	wrapper.z_index = 4096
	var holder := _make_drag_preview_holder(amount)
	# Точка захвата: позиция курсора внутри элемента списка, спроецированная
	# на верхнюю картинку пака веера. Картинка веера занимает (12, 10) —
	# (12 + 62, 10 + 86) в координатах элемента (поля стиля 12/10); превью
	# чуть крупнее (72x96), поэтому точка масштабируется.
	var fan_origin := Vector2(12.0, 10.0)
	var fan_size := FAN_IMAGE_SIZE
	var grabbed_in_fan := (at_position - fan_origin).clamp(Vector2.ZERO, fan_size)
	var preview_image_size := DRAG_IMAGE_SIZE
	var grab_point := Vector2(
		grabbed_in_fan.x / fan_size.x * preview_image_size.x,
		grabbed_in_fan.y / fan_size.y * preview_image_size.y
	).clamp(Vector2.ZERO, preview_image_size)
	# Тот же приём, что у карт: контейнер превью смещается на минус точку
	# захвата, а точка захвата становится опорой покачивания — пак висит
	# «за схваченное место» и качается вокруг него.
	holder.position = -grab_point
	holder.pivot_offset = grab_point
	wrapper.visual_node = holder
	wrapper.add_child(holder)
	set_drag_preview(wrapper)
	return {"pack_rarity": pack_rarity, "pack_amount": amount}

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed and event.double_click:
		# Двойной клик открывает ВЫБРАННОЕ КОЛИЧЕСТВО паков сразу — так же,
		# как открытие одного пака. Одиночный клик ничего не открывает.
		open_requested.emit(pack_rarity, _selected_amount(), get_global_rect().get_center())
