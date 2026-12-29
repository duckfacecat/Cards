# v148: МИПМАПЫ крупных изображений (отзыв №3, паттерн v146): фото говорящих и картинки реплик получают фильтр TEXTURE_FILTER_LINEAR_WITH_MIPMAPS. # v79: оверлей реплик в меню помечен tm_dialog_root.
# v61: окно реплик — диалоговая тема и палитра диалогов (инверсия поддерживается);
# v60: латинский ключ unknown_speaker вместо «???»; # v52: БЕЗ кнопки «ДАЛЕЕ» — реплика листается кликом по окну/затемнению или ПРОБЕЛОМ/ENTER; у реплики может быть КАРТИНКА (image).
# и пунктов меню (магазин, коллекция, комната игрока, выбор колоды).
class_name MenuDialogueOverlay
extends CanvasLayer

## Показывает очередь реплик миссии поверх экрана меню (обучение: «выйди в
## меню», «открой магазин» и так далее). Реплики задаются словарями вида
## {"name": String, "photo": String, "text": String, "where": String} — как в
## MissionData. Текст и имя локализуются через LocX (Translations/*.json).
## Листание (v52): клик по окну диалога или по затемнению, ПРОБЕЛ или ENTER.

signal finished

const UiStyle := preload("res://Scripts/UiStyle.gd")
const MissionScript := preload("res://Scripts/MissionData.gd")

var _lines: Array[Dictionary] = []
var _index: int = 0
var _root: Control = null

static func show_over(parent: Node, entries: Array, on_finished: Callable = Callable()) -> MenuDialogueOverlay:
	var overlay := MenuDialogueOverlay.new()
	overlay.layer = 200
	for entry in entries:
		if entry is Dictionary:
			overlay._lines.append((entry as Dictionary).duplicate(true))
	if overlay._lines.is_empty():
		overlay.queue_free()
		if on_finished.is_valid():
			on_finished.call()
		return null
	parent.add_child(overlay)
	if on_finished.is_valid():
		overlay.finished.connect(on_finished)
	return overlay

func _ready() -> void:
	_root = Control.new()
	_root.name = "MenuDialogueOverlayRoot"
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# v79: окно реплик на ДИАЛОГОВОЙ палитре — экранная тема не перекрашивает
	# его при переключении инверсии диалогов.
	_root.set_meta("tm_dialog_root", true)
	add_child(_root)
	var dimmer := ColorRect.new()
	dimmer.color = Color(0.0, 0.0, 0.0, 0.6)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Клик по затемнению — следующая реплика.
	dimmer.gui_input.connect(_on_overlay_input)
	_root.add_child(dimmer)
	# v52: КАРТИНКА РЕПЛИКИ (image) — крупно по центру над окном диалога.
	var line_image := TextureRect.new()
	line_image.name = "LineImage"
	line_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	line_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	line_image.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	line_image.anchor_left = 0.5
	line_image.anchor_right = 0.5
	line_image.anchor_top = 0.0
	line_image.anchor_bottom = 0.0
	line_image.offset_left = -330.0
	line_image.offset_right = 330.0
	line_image.offset_top = 24.0
	line_image.offset_bottom = 484.0
	line_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line_image.visible = false
	_root.add_child(line_image)
	var window := PanelContainer.new()
	# v61: окно диалога — ДИАЛОГОВОЕ: палитра диалогов (при включённой
	# инверсии — противоположная теме экрана) + диалоговая тема для текста.
	window.theme = ThemeManager.make_dialog_theme()
	var window_style := ThemeManager.dialog_panel_style(18, "line_strong", "panel")
	window_style.content_margin_left = 22.0
	window_style.content_margin_top = 18.0
	window_style.content_margin_right = 22.0
	window_style.content_margin_bottom = 18.0
	window.add_theme_stylebox_override("panel", window_style)
	window.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	window.offset_left = 120.0
	window.offset_right = -120.0
	window.offset_top = -260.0
	window.offset_bottom = -36.0
	window.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# v52: клик по любому месту окна листает реплику (кнопки «ДАЛЕЕ» нет).
	window.gui_input.connect(_on_overlay_input)
	_root.add_child(window)
	var window_row := HBoxContainer.new()
	window_row.add_theme_constant_override("separation", 18)
	window.add_child(window_row)
	var text_column := VBoxContainer.new()
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_column.add_theme_constant_override("separation", 8)
	window_row.add_child(text_column)
	var speaker_label := Label.new()
	speaker_label.name = "SpeakerName"
	UiStyle.style_heading(speaker_label, 20)
	text_column.add_child(speaker_label)
	var text_label := Label.new()
	text_label.name = "SpeakerText"
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	text_label.add_theme_font_size_override("font_size", 19)
	text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_column.add_child(text_label)
	# v52: кнопка «ДАЛЕЕ» УБРАНА по заданию — только клики и клавиатура.
	# Фото говорящего — НАД окном (как в диалоге до боя).
	var photo := TextureRect.new()
	photo.name = "SpeakerPhoto"
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	photo.custom_minimum_size = Vector2(165, 220)
	photo.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	photo.offset_left = 122.0
	photo.offset_right = 122.0 + 165.0
	photo.offset_bottom = -260.0
	photo.offset_top = -260.0 - 220.0
	photo.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_root.add_child(photo)
	_apply_current_line()

func _on_overlay_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_advance()

func _apply_current_line() -> void:
	if not is_instance_valid(_root) or _index < 0 or _index >= _lines.size():
		return
	var entry := _lines[_index]
	var speaker_name := LocX.t(str(entry.get("name", "")).strip_edges())
	var speaker_label := _root.find_child("SpeakerName", true, false) as Label
	if speaker_label != null:
		speaker_label.text = speaker_name if not speaker_name.is_empty() else LocX.t("unknown_speaker")
	var text_label := _root.find_child("SpeakerText", true, false) as Label
	if text_label != null:
		text_label.text = LocX.t(str(entry.get("text", "")))
	var photo := _root.find_child("SpeakerPhoto", true, false) as TextureRect
	if photo != null:
		photo.texture = MissionScript.load_texture(str(entry.get("photo", "")))
		# v148: мипмапы крупных фото/картинок реплик (отзыв №3).
		photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		photo.modulate = Color(0.5, 0.5, 0.55) if photo.texture == null else Color.WHITE
	# v52: картинка реплики показывается, если задана.
	var line_image := _root.find_child("LineImage", true, false) as TextureRect
	if line_image != null:
		line_image.texture = MissionScript.load_texture(str(entry.get("image", "")))
		line_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		line_image.visible = line_image.texture != null
	AudioManager.play_sfx("click")

func _advance() -> void:
	_index += 1
	if _index >= _lines.size():
		finished.emit()
		queue_free()
	else:
		_apply_current_line()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			_advance()
			get_viewport().set_input_as_handled()
