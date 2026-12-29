extends Button

func _get_drag_data(_at_position: Vector2) -> Variant:
	var source_card = get_meta("source") as Card
	var source_zone := str(get_meta("source_zone", "top"))
	if not is_instance_valid(source_card):
		return null

	var badge: Label = null
	match source_zone:
		"top": badge = source_card.def_top_lbl
		"front": badge = source_card.def_front_lbl
		"back": badge = source_card.def_back_lbl

	var preview := Panel.new()
	var preview_size := Vector2(34.0, 34.0)
	if is_instance_valid(badge):
		preview_size = badge.size
	preview.custom_minimum_size = preview_size
	preview.size = preview_size
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE

	if is_instance_valid(badge):
		var badge_style := badge.get_theme_stylebox("normal")
		if badge_style != null:
			preview.add_theme_stylebox_override("panel", badge_style.duplicate(true))
	else:
		var fallback_style := StyleBoxFlat.new()
		fallback_style.bg_color = Color(0.88, 0.72, 0.38)
		fallback_style.border_color = Color(0.88, 0.72, 0.38)
		fallback_style.set_border_width_all(2)
		fallback_style.set_corner_radius_all(8)
		preview.add_theme_stylebox_override("panel", fallback_style)

	var preview_label := Label.new()
	preview_label.text = "Л" if source_zone == "top" else "В"
	preview_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	preview_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	preview_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	preview_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if is_instance_valid(badge):
		var badge_font := badge.get_theme_font("font")
		if badge_font != null:
			preview_label.add_theme_font_override("font", badge_font)
		var badge_font_size := badge.get_theme_font_size("font_size")
		if badge_font_size > 0:
			preview_label.add_theme_font_size_override("font_size", badge_font_size)
		preview_label.add_theme_color_override("font_color", badge.get_theme_color("font_color"))
		preview_label.add_theme_color_override("font_outline_color", badge.get_theme_color("font_outline_color"))
		var outline_size := badge.get_theme_constant("outline_size")
		if outline_size > 0:
			preview_label.add_theme_constant_override("outline_size", outline_size)
	preview.add_child(preview_label)
	set_drag_preview(preview)

	return {"card": source_card, "is_heal": true, "source_zone": source_zone}
