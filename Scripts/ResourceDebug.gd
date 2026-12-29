extends Control

signal closed

var amount_input: SpinBox
var current_label: Label

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var bg := ColorRect.new()
	bg.color = Color(0.025, 0.025, 0.03)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg.z_index = -5
	add_child(bg)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(440, 250)
	center.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	panel.add_child(content)
	var title := Label.new()
	title.text = "ТЕСТОВОЕ УПРАВЛЕНИЕ МАТЕРИЕЙ"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 20)
	content.add_child(title)
	current_label = Label.new()
	current_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(current_label)
	amount_input = SpinBox.new()
	amount_input.min_value = 0
	amount_input.max_value = 999999999
	amount_input.step = 1
	amount_input.value = Global.player_material
	content.add_child(amount_input)
	var set_button := Button.new()
	set_button.text = "УСТАНОВИТЬ КОЛИЧЕСТВО"
	set_button.pressed.connect(_set_amount)
	content.add_child(set_button)
	var close := Button.new()
	close.text = "ЗАКРЫТЬ"
	close.pressed.connect(_close)
	content.add_child(close)
	_refresh()

func _set_amount() -> void:
	Global.set_player_material(int(amount_input.value))
	_refresh()

func _refresh() -> void:
	if is_instance_valid(current_label):
		current_label.text = "Сейчас у игрока: %d материи" % Global.player_material

func _close() -> void:
	closed.emit()
	queue_free()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		_close()
		get_viewport().set_input_as_handled()
