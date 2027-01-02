# v193: СЕТКА КАРТ С ЛЕНИВОЙ СБОРКОЙ — общий модуль каталогов и пикеров
# (DeckBuilder._populate_available_cards, Shop._populate, Campaign._populate_card_picker,
# Casino._populate_run_picker, CardLibrary._refresh_grid_for_tab).
# Проблема: плитка Card строит глубокое дерево контролов (Card.setup); сборка всего списка
# в одном кадре (v68) стоила десятков миллисекунд при открытии экрана, а порционная сборка
# с надписью «Загрузка карт...» внутри сетки заставляла раскладку прыгать и первый ряд
# мерцать. Теперь populate() работает так:
#  1) за ОДИН кадр — дешёвые заглушки ФИНАЛЬНОГО размера (панель + имя, make_stub): раскладка
#     сетки сразу встаёт на места и больше не меняется;
#  2) затем заглушки заменяются настоящими плитками по бюджету кадра BUDGET_USEC (12 мс):
#     бюджет исчерпан — await до следующего кадра;
#  3) токен поколения (мета сетки META_GENERATION): новый populate() отменяет предыдущую
#     сборку; после КАЖДОГО await проверяются поколение и is_inside_tree();
#  4) сигнатура контента плитки (signature_builder, по образцу _tile_content_signature в
#     PlayerRoom): настоящая плитка с той же сигнатурой ОСТАЁТСЯ в сетке — без free() и
#     пересборки дерева; перестраиваются только изменившиеся и новые позиции.
# Тон выбранной/невыбранной плитки задаётся СРАЗУ — и заглушке, и настоящей плитке —
# билдерами вызывающей стороны (при замене заглушки ничего не мигает).
extends RefCounted

# Бюджет кадра на сборку настоящих плиток, мкс.
const BUDGET_USEC := 12000
# Меты сетки/плиток: поколение, сигнатура контента, признак настоящей плитки, индекс элемента.
const META_GENERATION := "ccg_generation"
const META_SIGNATURE := "ccg_signature"
const META_REAL := "ccg_real"
const META_INDEX := "ccg_index"


# grid — контейнер-сетка (GridContainer / HFlowContainer); items — элементы списка (CardData);
# stub_builder(item) -> Control — заглушка финального размера;
# tile_builder(item) -> Control — настоящая плитка;
# signature_builder(item) -> String — подпись контента плитки;
# on_real(item, tile) — необязательный вызов, когда настоящая плитка встала на место
# (и для повторно использованной, и для только что собранной).
static func populate(grid: Container, items: Array, stub_builder: Callable, tile_builder: Callable, signature_builder: Callable, on_real: Callable = Callable()) -> void:
	var generation: int = int(grid.get_meta(META_GENERATION, 0)) + 1
	grid.set_meta(META_GENERATION, generation)
	var signatures: Array[String] = []
	for item in items:
		signatures.append(str(signature_builder.call(item)))
	# Настоящие плитки предыдущей сборки — кандидаты на повторное использование.
	var reusable: Array[Control] = []
	for child in grid.get_children():
		var tile := child as Control
		if tile != null and tile.has_meta(META_SIGNATURE) and bool(tile.get_meta(META_REAL, false)):
			reusable.append(tile)
	# Заглушки и посторонние узлы (надпись «Загрузка карт...», «ничего не найдено») уходят.
	for child in grid.get_children():
		if reusable.has(child):
			continue
		grid.remove_child(child)
		child.queue_free()
	for index in range(items.size()):
		var signature: String = signatures[index]
		var tile: Control = null
		for candidate in reusable:
			if str(candidate.get_meta(META_SIGNATURE)) == signature:
				tile = candidate
				reusable.erase(candidate)
				break
		if tile == null:
			var built: Variant = stub_builder.call(items[index])
			tile = built as Control
			if tile == null:
				continue
			tile.set_meta(META_SIGNATURE, signature)
			tile.set_meta(META_REAL, false)
			grid.add_child(tile)
		elif on_real.is_valid():
			on_real.call(items[index], tile)
		tile.set_meta(META_INDEX, index)
		grid.move_child(tile, index)
	# Не подошедшие ни одной позиции настоящие плитки освобождаются.
	for leftover in reusable:
		grid.remove_child(leftover)
		leftover.queue_free()
	_materialize(grid, items, signatures, tile_builder, on_real, generation)


# Дозагрузка: заглушки -> настоящие плитки в пределах бюджета кадра.
static func _materialize(grid: Container, items: Array, signatures: Array[String], tile_builder: Callable, on_real: Callable, generation: int) -> void:
	var frame_started_usec := Time.get_ticks_usec()
	for index in range(items.size()):
		if not _is_current(grid, generation):
			return
		var stub := _stub_at(grid, index)
		if stub == null:
			continue
		var built: Variant = tile_builder.call(items[index])
		var tile := built as Control
		if tile == null:
			continue
		tile.set_meta(META_SIGNATURE, signatures[index])
		tile.set_meta(META_REAL, true)
		tile.set_meta(META_INDEX, index)
		# Видимость заглушки переносится на плитку (поиск/фильтр могли её скрыть).
		tile.visible = stub.visible
		var stub_index := stub.get_index()
		grid.remove_child(stub)
		stub.queue_free()
		grid.add_child(tile)
		grid.move_child(tile, stub_index)
		if on_real.is_valid():
			on_real.call(items[index], tile)
		if Time.get_ticks_usec() - frame_started_usec >= BUDGET_USEC:
			await grid.get_tree().process_frame
			# v193: после КАЖДОГО await — поколение и нахождение сетки в дереве.
			if not _is_current(grid, generation):
				return
			frame_started_usec = Time.get_ticks_usec()


static func _is_current(grid, generation: int) -> bool:
	return is_instance_valid(grid) and grid.is_inside_tree() and int(grid.get_meta(META_GENERATION, -1)) == generation


static func _stub_at(grid: Container, index: int) -> Control:
	for child in grid.get_children():
		var tile := child as Control
		if tile != null and tile.has_meta(META_INDEX) and int(tile.get_meta(META_INDEX, -1)) == index and not bool(tile.get_meta(META_REAL, true)):
			return tile
	return null


# Панель размером с карту (палитра текущей темы) — основа заглушки.
static func make_card_panel(card_size: Vector2) -> Panel:
	var panel := Panel.new()
	panel.custom_minimum_size = card_size
	panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", ThemeManager.panel_style(10))
	return panel


# Заглушка ФИНАЛЬНОГО размера: панель + имя карты, без Card.
# name_inside = false — имя ПОД панелью (плитка «карта + подпись»: DeckBuilder);
# name_inside = true — имя НА панели (плитка = одна карта: пикеры Campaign / Casino).
static func make_stub(card_size: Vector2, title: String, font_size: int = 13, name_inside: bool = false) -> Control:
	var panel := make_card_panel(card_size)
	var name_label := Label.new()
	name_label.text = title
	name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	name_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	name_label.add_theme_font_size_override("font_size", font_size)
	name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if name_inside:
		name_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		name_label.offset_left = 6.0
		name_label.offset_right = -6.0
		panel.add_child(name_label)
		return panel
	var stub := VBoxContainer.new()
	stub.add_theme_constant_override("separation", 4)
	stub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stub.add_child(panel)
	stub.add_child(name_label)
	return stub