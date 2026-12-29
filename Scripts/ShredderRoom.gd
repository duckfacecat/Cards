# v78: экран следует светлой/тёмной теме.
# v73: аудит — неиспользуемый параметр переименован в _card_data.
# v67: результат разрезания берётся из ОЧЕРЕДИ ПРЕДЗАГОТОВЛЕННЫХ результатов (Global.take_shred_result — по одному готовому на редкость: обычная/серебряная/золотая; потраченный результат пополняется СРАЗУ, обложки фрагментов расшифрованы заранее) — анимация стартует без расшифровок; при открытии измельчителя очередь тоже пополняется;
# v66: измельчение без «зависания»: прогревается и обложка ИСТОЧНИКА, перед сборкой FX-сцены два кадра на реальный рендер и расшифровку в фоновых потоках; флаг _fx_running снимается только по окончании анимации;
# v61: прогрев обложек фрагментов запускается ДО анимации (декод по одной за кадр — паузы перед разрезанием больше нет).
extends Control
## ИЗМЕЛЬЧИТЕЛЬ КАРТ — отдельное окно (вызывается из кабинета игрока).
## Слева — колонка с вашими целыми картами, справа — зона разделения
## с выбранной картой и кнопкой «ПОКРОШИТЬ».
## Крошка сопровождается анимацией CardFragmentsFX: карта висит над
## поверхностью разделения, дрожит и распадается на 5 фрагментов — каждый
## кусочек показывает обложку ТОЙ карты, фрагментом которой он является,
## с подписью её названия.
## В этом окне звёзды уровня на картах не показываются: в измельчителе они
## ни к чему. Список карт обновляется по-разностному (сигнал
## card_inventory_changed меняет только затронутую плитку).
## Вызов: add_child(ShredderRoomScript.new()); сигнал closed — после закрытия.

signal closed

const UiStyle := preload("res://Scripts/UiStyle.gd")
const FragmentsFXScript := preload("res://Scripts/CardFragmentsFX.gd")

var cards_grid: HFlowContainer
var cards_scroll: ScrollContainer
var _cards: Array[CardData] = []
var _loading_generation: int = 0
var _tiles: Dictionary = {} # progress key -> PanelContainer
var _selected_key := ""
var _selected_card: CardData = null
var _preview_box: VBoxContainer
var _info_label: Label
var _shred_button: Button
var _fx_running := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	theme = UiStyle.make_theme()
	# v78: экран следует светлой/тёмной теме.
	ThemeManager.register_refresh(_refresh_screen_theme)
	ThemeManager.apply(self)
	if not Global.card_inventory_changed.is_connected(_on_inventory_changed):
		Global.card_inventory_changed.connect(_on_inventory_changed)
	var bg := ColorRect.new()
	bg.color = UiStyle.COLOR_BG
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.z_index = -10
	UiStyle.add_standard_background(bg)
	add_child(bg)
	var margins := MarginContainer.new()
	margins.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "top", "right", "bottom"]:
		margins.add_theme_constant_override("margin_" + side, 20)
	add_child(margins)
	var layout := VBoxContainer.new()
	layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	layout.add_theme_constant_override("separation", 12)
	margins.add_child(layout)
	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 16)
	layout.add_child(header)
	var title := Label.new()
	title.text = "ИЗМЕЛЬЧИТЕЛЬ КАРТ"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UiStyle.style_heading(title, 26)
	header.add_child(title)
	var close := Button.new()
	close.text = "ЗАКРЫТЬ"
	close.custom_minimum_size = Vector2(120, 40)
	close.pressed.connect(_close)
	header.add_child(close)
	var hint := Label.new()
	hint.text = "Выберите целую карту слева — она крошится на 5 фрагментов случайных карт. Шансы редкости — как при открытии паков той же редкости."
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiStyle.style_muted(hint, 12)
	layout.add_child(hint)
	var split := HSplitContainer.new()
	split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	split.size_flags_vertical = Control.SIZE_EXPAND_FILL
	split.split_offset = 120
	layout.add_child(split)
	# Левая колонка — КАРТЫ (шире: карт больше, чем паков).
	var cards_panel := PanelContainer.new()
	cards_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_panel.custom_minimum_size.x = 560.0
	split.add_child(cards_panel)
	var cards_layout := VBoxContainer.new()
	cards_layout.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_layout.add_theme_constant_override("separation", 8)
	cards_panel.add_child(cards_layout)
	var cards_heading := Label.new()
	cards_heading.text = "ВАШИ ЦЕЛЫЕ КАРТЫ"
	UiStyle.style_heading(cards_heading, 18)
	cards_layout.add_child(cards_heading)
	cards_scroll = ScrollContainer.new()
	cards_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cards_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	cards_layout.add_child(cards_scroll)
	cards_grid = HFlowContainer.new()
	cards_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cards_grid.add_theme_constant_override("h_separation", 12)
	cards_grid.add_theme_constant_override("v_separation", 12)
	cards_scroll.add_child(cards_grid)
	# Правая колонка — зона разделения.
	var zone_panel := PanelContainer.new()
	zone_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	zone_panel.custom_minimum_size.x = 330.0
	split.add_child(zone_panel)
	var zone_layout := VBoxContainer.new()
	zone_layout.size_flags_vertical = Control.SIZE_EXPAND_FILL
	zone_layout.add_theme_constant_override("separation", 10)
	zone_panel.add_child(zone_layout)
	var zone_heading := Label.new()
	zone_heading.text = "ПОВЕРХНОСТЬ РАЗДЕЛЕНИЯ"
	zone_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	UiStyle.style_heading(zone_heading, 18)
	zone_layout.add_child(zone_heading)
	_preview_box = VBoxContainer.new()
	_preview_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_preview_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_preview_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_preview_box.add_theme_constant_override("separation", 10)
	zone_layout.add_child(_preview_box)
	_refresh_preview()
	_info_label = Label.new()
	_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	UiStyle.style_muted(_info_label, 12)
	zone_layout.add_child(_info_label)
	_shred_button = Button.new()
	_shred_button.text = "ПОКРОШИТЬ КАРТУ"
	_shred_button.custom_minimum_size = Vector2(230, 46)
	_shred_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_shred_button.pressed.connect(_shred_selected)
	zone_layout.add_child(_shred_button)
	_refresh_info()
	Global.register_ui_screen(self, "shredder_room", bg)
	call_deferred("_load_cards")
	# v67: очередь предзаготовленных результатов разделения — на случай, если
	# кабинет её ещё не успел заполнить; обложки заготовленных фрагментов
	# расшифровываются в ФОНОВЫХ потоках.
	Global.prime_shred_result_queue()
	var queued_fragments: Array = Global.get_shred_queue_fragments()
	if not queued_fragments.is_empty():
		FragmentsFXScript.start_cover_warmup(queued_fragments)

func _load_cards() -> void:
	# Каталог читается из кэша CardDatabase (сбрасывается только при
	# сохранении/удалении карт), поэтому окно открывается мгновенно.
	_loading_generation += 1
	var generation := _loading_generation
	var catalog: Array[CardData] = CardDatabase.get_player_cards(true)
	if not is_inside_tree() or generation != _loading_generation:
		return
	_cards.clear()
	for card_data in catalog:
		if card_data == null or card_data.is_team_special or card_data.defense > 0:
			continue
		if Global.get_owned_card_count(card_data) <= 0:
			continue
		_cards.append(card_data)
	for child in cards_grid.get_children():
		child.queue_free()
	_tiles.clear()
	if _cards.is_empty():
		var empty_label := Label.new()
		empty_label.text = "У вас нет целых карт. Купите карту или пак в магазине — и крошите их здесь."
		empty_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		empty_label.custom_minimum_size = Vector2(420, 80)
		cards_grid.add_child(empty_label)
		_refresh_info()
		return
	for index in range(_cards.size()):
		var card_data := _cards[index]
		cards_grid.add_child(_make_card_tile(card_data))
		if (index + 1) % 4 == 0:
			await get_tree().process_frame
			if not is_inside_tree() or generation != _loading_generation:
				return
	_refresh_info()

func _on_inventory_changed(card_id: String) -> void:
	# Точечное обновление: после крошки меняется только плитка этой карты.
	if not is_inside_tree():
		return
	for card_data in _cards:
		if card_data != null and card_data.get_progress_key() == card_id:
			_refresh_card_tile(card_data)
			return
	# Карты нет в локальном списке — значит, она и не показана; нечего делать.

func _make_card_tile(card_data: CardData) -> PanelContainer:
	var owned := Global.get_owned_card_count(card_data)
	var tile := PanelContainer.new()
	tile.custom_minimum_size = Vector2(150, 240)
	tile.mouse_filter = Control.MOUSE_FILTER_STOP
	tile.set_meta("progress_key", card_data.get_progress_key())
	var tile_style := UiStyle.panel_style(UiStyle.COLOR_PANEL_2, 10)
	tile.add_theme_stylebox_override("panel", tile_style)
	tile.set_meta("tile_style", tile_style)
	var content := VBoxContainer.new()
	content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_theme_constant_override("separation", 4)
	tile.add_child(content)
	var visual := Card.new()
	visual.hide_price_and_energy = true
	# В измельчителе звёзды уровня не показываются.
	visual.level_stars_enabled = false
	visual.setup(card_data, false)
	_hide_level_stars(visual)
	visual.set_process(false)
	visual.price_panel_background_enabled = false
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	visual.set_display_size(Vector2(118.0, 165.0))
	visual.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	content.add_child(visual)
	# Имя карты под картой.
	var name_label := Label.new()
	name_label.text = Loc.get_text(card_data.title)
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", 13)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(name_label)
	var info := Label.new()
	info.text = "Копий: %d" % owned
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content.add_child(info)
	var rarity_label := Label.new()
	rarity_label.text = Global.get_rarity_name(card_data.rarity)
	rarity_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rarity_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UiStyle.style_rarity_label(rarity_label, card_data.rarity, 12)
	content.add_child(rarity_label)
	tile.set_meta("copies_label", info)
	_tiles[card_data.get_progress_key()] = tile
	tile.gui_input.connect(_on_tile_input.bind(card_data))
	return tile

func _hide_level_stars(card: Card) -> void:
	# Страховка: звёзды уровня в измельчителе не видны никогда.
	if card == null:
		return
	for star in card.level_star_icons:
		if is_instance_valid(star):
			star.visible = false

func _on_tile_input(event: InputEvent, card_data: CardData) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		AudioManager.play_sfx("click")
		_selected_card = card_data
		_selected_key = card_data.get_progress_key()
		_apply_tile_highlight()
		_refresh_preview()
		_refresh_info()

func _refresh_card_tile(card_data: CardData) -> void:
	# По-разностное обновление: список карт не пересобирается с нуля.
	# Если копий не осталось — плитка убирается, иначе обновляется подпись.
	var key := card_data.get_progress_key()
	var owned := Global.get_owned_card_count(card_data)
	var tile: Variant = _tiles.get(key)
	if owned <= 0:
		if tile is Control and is_instance_valid(tile):
			_tiles.erase(key)
			_cards.erase(card_data)
			(tile as Control).queue_free()
		if _selected_key == key:
			_selected_key = ""
			_selected_card = null
			_apply_tile_highlight()
			_refresh_preview()
	else:
		if tile is Control and is_instance_valid(tile):
			var copies_label: Label = tile.get_meta("copies_label")
			if is_instance_valid(copies_label):
				copies_label.text = "Копий: %d" % owned
	_refresh_info()

func _apply_tile_highlight() -> void:
	for key in _tiles.keys():
		var tile: Variant = _tiles[key]
		if not (tile is Control and is_instance_valid(tile)):
			continue
		var style: Variant = tile.get_meta("tile_style")
		if style is StyleBoxFlat:
			var selected := str(key) == _selected_key
			(style as StyleBoxFlat).border_color = UiStyle.COLOR_TEXT if selected else UiStyle.COLOR_LINE
			(style as StyleBoxFlat).set_border_width_all(2 if selected else 1)

func _refresh_preview() -> void:
	if not is_instance_valid(_preview_box):
		return
	for child in _preview_box.get_children():
		child.queue_free()
	if _selected_card == null:
		var placeholder := Label.new()
		placeholder.text = "Выберите карту\nиз списка слева"
		placeholder.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		placeholder.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		UiStyle.style_muted(placeholder, 14)
		_preview_box.add_child(placeholder)
		return
	var visual := Card.new()
	visual.hide_price_and_energy = true
	# В измельчителе звёзды уровня не показываются.
	visual.level_stars_enabled = false
	visual.setup(_selected_card, false)
	_hide_level_stars(visual)
	visual.set_process(false)
	visual.price_panel_background_enabled = false
	visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
	visual.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	visual.set_display_size(Vector2(160.0, 224.0))
	_preview_box.add_child(visual)

func _refresh_info() -> void:
	if not is_instance_valid(_info_label) or not is_instance_valid(_shred_button):
		return
	if _selected_card == null:
		_info_label.text = "Крошится ОДНА копия выбранной карты."
		_shred_button.disabled = true
		return
	var owned := Global.get_owned_card_count(_selected_card)
	_info_label.text = "%s · Копий: %d\nФрагменты выпадают случайно — шансы как у паков той же редкости." % [Global.get_rarity_name(_selected_card.rarity), owned]
	_shred_button.disabled = owned <= 0 or _fx_running

func _shred_selected() -> void:
	# Крошит ОДНУ копию выбранной карты и показывает анимацию разделения.
	if _fx_running or _selected_card == null:
		return
	if Global.get_owned_card_count(_selected_card) <= 0:
		return
	var card_data := _selected_card
	if not Global.remove_card_copy(card_data):
		return
	_fx_running = true
	AudioManager.play_sfx("hit")
	# v67: ГОТОВЫЙ результат из очереди (по редкости карты): фрагменты и их
	# обложки подготовлены заранее, пока игрок сидел в кабинете. Потраченный
	# результат пополняется СРАЗУ (следующая редкость ждёт следующего раза).
	var fragments: Array[CardData] = Global.take_shred_result(card_data)
	# v66: прогрев обложек — и ИСТОЧНИКА тоже: крупный визуал карты в
	# анимации раньше читал свою обложку синхронно и давал паузу.
	var warmup_cards: Array = [card_data]
	for fragment_card in fragments:
		warmup_cards.append(fragment_card)
	FragmentsFXScript.start_cover_warmup(warmup_cards)
	if not is_inside_tree():
		return
	# v66: два кадра ДО запуска анимации — фоновые потоки прогрева успевают
	# расшифровать обложки, а плитки списка перерисовываются БЕЗ заморозки
	# (раньше сборка FX-сцены шла в том же кадре, что и удаление карты).
	await get_tree().process_frame
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	_selected_card = null
	_selected_key = ""
	_apply_tile_highlight()
	_refresh_preview()
	# Список не пересобирается с нуля: обновляется только крошеная карта
	# (сигнал card_inventory_changed уже убрал/обновил её плитку).
	_refresh_card_tile(card_data)
	var fx: FragmentsFXScript = FragmentsFXScript.new()
	add_child(fx)
	fx.finished.connect(_on_shred_fx_finished.bind(card_data))
	fx.play_shred(card_data, fragments)

func _on_shred_fx_finished(_card_data: CardData) -> void:
	# v66: флаг «анимация идёт» снимается ТОЛЬКО по её окончании (раньше
	# _fx_running сбрасывался сразу после запуска — кнопка оживала, пока
	# анимация ещё играла, и второй щелчок запускал второе окно поверх).
	_fx_running = false
	_refresh_info()

func _close() -> void:
	if Global.card_inventory_changed.is_connected(_on_inventory_changed):
		Global.card_inventory_changed.disconnect(_on_inventory_changed)
	closed.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		# Вьюпорт сохраняем ДО queue_free, чтобы не обращаться к null.
		var viewport := get_viewport()
		_close()
		if viewport != null:
			viewport.set_input_as_handled()

func _refresh_screen_theme() -> void:
	# v78: перекраска экрана при переключении светлой/тёмной темы.
	ThemeManager.apply(self)
