# v146: (отзыв №2) выбор конкретного шрифта в списке «ШРИФТЫ КАРТЫ» СРАЗУ включает галочку «Свои шрифты» (раньше выбранный шрифт при снятой галочке не применялся — правка «не работала»); само применение пер-картовых шрифтов починено в Global.gd (работают и при выключенном глобальном «шрифте карт»).
# v89: ПЕРКИ ВСЕХ УРОВНЕЙ — В ОДНОЙ ВКЛАДКЕ: блоки «УРОВЕНЬ 2: ПЕРКИ» и «УРОВЕНЬ 3: ПЕРКИ» перенесены со вкладки «Уровни» на вкладку «Перки» — там же, где базовые перки; в одной вкладке параметров теперь задаются сразу перки всех уровней (без галочки уровень наследует перки предыдущего).
# v73: аудит — удалён мёртвый _append_new_card_to_catalog.
# v59: ключи локализации — ЛАТИНСКИЕ snake_case (названия элементов схем и весь текст редактора); v56: правка СТАНДАРТНЫХ цветовых схем теперь в РЕДАКТОРЕ КАРТ: выберите стандартную схему, отредактируйте цвета и нажмите «СОХРАНИТЬ КАК СХЕМУ» с пустым именем — схема сохранится автоматически («ОБНОВИТЬ СХЕМУ» тоже перезаписывает стандартную, «УДАЛИТЬ СХЕМУ» снимает правку); v52: перк HEAL_AS_FLANK.
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Control

var player_grid: GridContainer
var enemy_grid: GridContainer
var form_title: Label
var preview_tier_hosts: Array[Control] = []
var preview_tier_stats: Array[Label] = []
var preview_title: Label
var preview_stats: Label
var preview_desc: Label
var _preview_debounce: Timer
# v145: СВОИ ШРИФТЫ КАРТЫ (отзыв №11): секция редактора — шрифт/размер/жирность
# для названия, перков и даты; перекрывают общие настройки, пока включено.
var _fonts_enabled_check: CheckBox = null
var _font_rows: Dictionary = {}

# Поля формы
var inp_name: LineEdit
var inp_desc: TextEdit
var inp_short_desc: LineEdit
var inp_birthday: LineEdit
var rarity_option: OptionButton
var flag_picker: OptionButton
var effect_layout_spins: Dictionary = {}
var effect_layout_loading := false
var chk_identity_bottom: Button
var spin_traits_offset_x: SpinBox
var spin_traits_offset_y: SpinBox
var spin_identity_offset_x: SpinBox
var spin_identity_offset_y: SpinBox
var spin_birthday_offset_x: SpinBox
var spin_flag_offset_x: SpinBox
var spin_atk: SpinBox
var spin_hp: SpinBox
var spin_cost: SpinBox
var spin_price: SpinBox
var spin_def_top: SpinBox
var spin_def_front: SpinBox
var spin_def_back: SpinBox
var inp_image: LineEdit
var chk_enemy: CheckBox
var chk_team_special: CheckBox
var color_picker: ColorPickerButton
# v31: доступ к цветовым схемам карт (UiStyle.CARD_DESIGN_VARIANT_ORDER).
const UiStyleScript := preload("res://Scripts/UiStyle.gd")
# v31: выбор ЦВЕТОВОЙ СХЕМЫ конкретной карты (пусто — из настроек).
var _scheme_option: OptionButton
var visual_color_pickers: Dictionary = {}
# v40: включатель «КАСТОМНЫЕ ЦВЕТА» и селектор металлического блика.
# v42: вместо «КАСТОМНЫХ ЦВЕТОВ» — РЕДАКТОР ЦВЕТОВЫХ СХЕМ: пикеры задают
# живой предпросмотр (черновик), схемы сохраняются/обновляются/удаляются.
var _scheme_name_input: LineEdit = null
var _scheme_tools_status: Label = null
# v32: селектор «СКРЫТЫЙ ПАРАМЕТР» (MILF/TEEN/CURVY/PETITE — без эффектов).
# v33: скрытые параметры (MILF/TEEN/CURVY/PETITE) — НЕЗАВИСИМЫЕ галочки:
# включаются в любом сочетании, не взаимоисключающие.
var _hidden_param_checkboxes: Dictionary = {}

# v32: подписи и значения по умолчанию для редактора цветов оформления.
const VISUAL_THEME_LABELS: Dictionary = {
		"card_text": "card_text", "card_text_outline": "text_outline",
		"defense_frame": "defense_hp_border", "defense_background": "defense_hp_background",
		"defense_text": "defense_hp_text", "defense_text_outline": "defense_hp_outline",
		"connected_defense_frame": "link_border", "connected_defense_background": "link_background",
		"connected_defense_text": "link_text", "connected_defense_text_outline": "link_outline",
		"attack_frame": "attack_energy_border", "attack_background": "attack_energy_background",
		"attack_text": "attack_energy_text", "attack_text_outline": "attack_energy_outline",
		"defense_button_frame": "defense_buttons_border", "defense_button_background": "defense_buttons_background",
		"defense_button_text": "defense_buttons_text", "ability_frame": "abilities_border",
		"ability_background": "abilities_background", "ability_text": "abilities_text",
		"xp_track": "xp_track_background", "xp_fill": "xp_track_fill"
}
const DEFAULT_VISUAL_THEME_COLORS: Dictionary = {
		"card_text": Color(1.0, 0.91, 0.66), "card_text_outline": Color(0.018, 0.016, 0.014),
		"defense_background": Color(0.88, 0.72, 0.38), "defense_frame": Color(0.025, 0.025, 0.02),
		"defense_text": Color(0.96, 0.95, 0.91), "defense_text_outline": Color(0.025, 0.02, 0.014),
		"connected_defense_background": Color(0.30, 0.31, 0.33), "connected_defense_frame": Color(0.92, 0.93, 0.95),
		"connected_defense_text": Color(1.0, 0.93, 0.76), "connected_defense_text_outline": Color(0.025, 0.02, 0.014),
		"attack_background": Color(0.055, 0.06, 0.07), "attack_frame": Color(0.88, 0.72, 0.38),
		"attack_text": Color(1.0, 0.93, 0.76), "attack_text_outline": Color(0.025, 0.02, 0.014),
		"defense_button_background": Color(0.30, 0.31, 0.33), "defense_button_frame": Color(0.92, 0.93, 0.95),
		"defense_button_text": Color(0.96, 0.95, 0.91),
		"ability_background": Color(0.055, 0.06, 0.07, 0.98), "ability_frame": Color(0.88, 0.72, 0.38),
		"ability_text": Color(1.0, 0.91, 0.66),
		"xp_track": Color(0.08, 0.08, 0.08), "xp_fill": Color(0.88, 0.72, 0.38)
}
var trait_checks: Dictionary = {}

var editing_card: CardData = null
var editing_base_id: String = ""
var editing_custom_path: String = ""
var delete_button: Button
var delete_confirmation: ConfirmationDialog
var inp_death_image: LineEdit
var card_back_image_edit: LineEdit
var card_back_preview: TextureRect
var tier_fields: Dictionary = {}
var _grid_build_generation: int = 0
var _thumb_render_generation: int = 0
var _cards_grid_refresh_pending: bool = false
var _cards_grid_loading: bool = false
var card_search_input: LineEdit
var _card_search_query := ""
var _cached_player_cards: Array[CardData] = []
var _cached_enemy_cards: Array[CardData] = []
var _catalog_scroll: ScrollContainer
var _thumbnail_refresh_queued: bool = false
var _preview_show_combat_state: bool = true
var _preview_mouse_normal_override: bool = false

const CARD_THUMB := Vector2(140, 196)

func _ready() -> void:
		# v141: предпросмотр обновляется при смене ТИПОГРАФИКИ карт (настройки):
		# раньше изменения размеров шрифтов не были видны в редакторе карт (отзыв №11).
		Global.card_visual_styles_changed.connect(_do_update_preview)
		set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

		_preview_debounce = Timer.new()
		_preview_debounce.wait_time = 0.08
		_preview_debounce.one_shot = true
		_preview_debounce.timeout.connect(_do_update_preview)
		add_child(_preview_debounce)

		var bg = ColorRect.new()
		bg.color = Color(0.06, 0.07, 0.1)
		bg.z_index = -10
		bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(bg)

		var main_vb = VBoxContainer.new()
		main_vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		main_vb.offset_left = 8; main_vb.offset_top = 8
		main_vb.offset_right = -8; main_vb.offset_bottom = -8
		main_vb.add_theme_constant_override("separation", 6)
		# The card editor manages its own responsive layout. Prevent InterfaceEditor
		# from wrapping this VBox or its children in absolute-position slots.
		main_vb.set_meta("ui_editor_ignore", true)
		add_child(main_vb)

		# Header
		var top = HBoxContainer.new()
		main_vb.add_child(top)

		var title = Label.new()
		title.text = LocX.t("card_editor")
		title.add_theme_font_size_override("font_size", 28)
		title.add_theme_color_override("font_color", Color.WHITE)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		top.add_child(title)

		var save_btn := Button.new()
		save_btn.text = LocX.t("save_card")
		save_btn.custom_minimum_size = Vector2(165, 40)
		save_btn.add_theme_font_size_override("font_size", 16)
		save_btn.add_theme_color_override("font_color", Color.WHITE)
		save_btn.pressed.connect(_on_save)
		top.add_child(save_btn)

		var new_btn := Button.new()
		new_btn.text = LocX.t("new_card")
		new_btn.custom_minimum_size = Vector2(150, 40)
		new_btn.pressed.connect(_on_new_card)
		top.add_child(new_btn)

		var close_btn := Button.new()
		close_btn.text = LocX.t("close_esc_2")
		close_btn.custom_minimum_size = Vector2(150, 40)
		close_btn.pressed.connect(func(): queue_free())
		top.add_child(close_btn)

		# Three resizable work areas. The outer splitter separates the form from
		# the catalog/preview; the inner splitter lets the user resize catalog vs
		# preview directly by dragging their shared divider.
		var editor_row := HSplitContainer.new()
		editor_row.name = "CardEditorWorkArea"
		editor_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		editor_row.size_flags_vertical = Control.SIZE_EXPAND_FILL
		editor_row.custom_minimum_size = Vector2.ZERO
		editor_row.clip_contents = true
		editor_row.split_offset = -350
		editor_row.dragger_visibility = SplitContainer.DRAGGER_VISIBLE
		editor_row.add_theme_constant_override("separation", 12)
		var outer_grabber := StyleBoxFlat.new()
		outer_grabber.bg_color = Color(0.34, 0.39, 0.47, 0.95)
		outer_grabber.set_corner_radius_all(4)
		editor_row.add_theme_stylebox_override("grabber", outer_grabber)
		editor_row.add_theme_stylebox_override("grabber_highlight", StyleBoxFlat.new())
		editor_row.set_meta("ui_editor_ignore", true)
		main_vb.add_child(editor_row)

		_build_form(editor_row)
		var catalog_preview_split := HSplitContainer.new()
		catalog_preview_split.name = "CatalogPreviewSplitter"
		catalog_preview_split.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		catalog_preview_split.size_flags_vertical = Control.SIZE_EXPAND_FILL
		catalog_preview_split.size_flags_stretch_ratio = 1.65
		catalog_preview_split.custom_minimum_size = Vector2(410.0, 0.0)
		catalog_preview_split.split_offset = 100
		catalog_preview_split.dragger_visibility = SplitContainer.DRAGGER_VISIBLE
		catalog_preview_split.add_theme_constant_override("separation", 12)
		var inner_grabber := StyleBoxFlat.new()
		inner_grabber.bg_color = Color(0.42, 0.48, 0.58, 1.0)
		inner_grabber.set_corner_radius_all(4)
		catalog_preview_split.add_theme_stylebox_override("grabber", inner_grabber)
		catalog_preview_split.add_theme_stylebox_override("grabber_highlight", inner_grabber)
		catalog_preview_split.set_meta("ui_editor_ignore", true)
		editor_row.add_child(catalog_preview_split)
		_build_cards_panel(catalog_preview_split)
		_build_preview_panel(catalog_preview_split)

		bg.set_meta("ui_element_id", "card_editor.background")
		_reset_editor_column_layout()
		Global.register_ui_screen(self, "card_editor", bg)
		_on_new_card()
		_refresh_cards_grid()
		call_deferred("_update_catalog_grid_columns")


		ThemeManager.register_refresh(_refresh_screen_theme)
		ThemeManager.apply(self)

func _refresh_screen_theme() -> void:
		# v24: перекраска экрана при переключении светлой/тёмной темы.
		ThemeManager.apply(self)

func _reset_editor_column_layout() -> void:
		# These columns are controlled by HBoxContainer, not positioned manually.
		# Reset old saved geometry while preserving any visual customization settings.
		var column_ids: Array[String] = [
				"card_editor.background",
				"card_editor.content",
				"card_editor.form",
				"card_editor.cards",
				"card_editor.preview"
		]
		for element_id in column_ids:
				var element_config: Dictionary = {}
				if Global.interface_elements.has(element_id):
						element_config = Global.interface_elements[element_id].duplicate(true)
				for geometry_key in ["position", "size", "scale_x", "scale_y", "z_index"]:
						element_config.erase(geometry_key)
				Global.interface_elements[element_id] = element_config

# ---------- ЛЕВАЯ: ПАРАМЕТРЫ КАРТЫ ----------
# v83: вкладка редактора — отдельный ScrollContainer с VBox внутри.
func _make_editor_tab(tabs: TabContainer, title: String) -> VBoxContainer:
	var scroll := ScrollContainer.new()
	scroll.name = "EditorTabScroll"
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.custom_minimum_size = Vector2.ZERO
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	scroll.clip_contents = true
	scroll.set_meta("ui_editor_ignore", true)
	tabs.add_child(scroll)
	tabs.set_tab_title(tabs.get_tab_count() - 1, title)
	var page := VBoxContainer.new()
	page.name = "EditorTabPage"
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	page.custom_minimum_size = Vector2.ZERO
	page.add_theme_constant_override("separation", 6)
	page.set_meta("ui_editor_ignore", true)
	scroll.add_child(page)
	return page

func _build_form(parent: Control) -> void:
		var form_panel := Panel.new()
		form_panel.name = LocX.t("card_form")
		form_panel.custom_minimum_size = Vector2(220.0, 0.0)
		form_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		form_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		form_panel.size_flags_stretch_ratio = 1.0
		form_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		form_panel.clip_contents = true
		var pstyle := StyleBoxFlat.new()
		pstyle.bg_color = Color(0.035, 0.035, 0.035)
		pstyle.set_corner_radius_all(0)
		pstyle.set_border_width_all(1)
		pstyle.border_color = Color(0.72, 0.72, 0.72)
		form_panel.add_theme_stylebox_override("panel", pstyle)
		parent.add_child(form_panel)
		form_panel.set_meta("ui_element_id", "card_editor.form")

		var margin := MarginContainer.new()
		margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 6)
		margin.add_theme_constant_override("margin_top", 6)
		margin.add_theme_constant_override("margin_right", 6)
		margin.add_theme_constant_override("margin_bottom", 6)
		form_panel.add_child(margin)

		var form_shell := VBoxContainer.new()
		form_shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		form_shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
		form_shell.add_theme_constant_override("separation", 4)
		margin.add_child(form_shell)

		form_title = Label.new()
		form_title.text = LocX.t("new_card_2")
		form_title.add_theme_font_size_override("font_size", 19)
		form_title.add_theme_color_override("font_color", Color.WHITE)
		form_shell.add_child(form_title)

		# v83: интерфейс редактора разделён на ВКЛАДКИ — «Карта», «Перки», «Вид»,
		# «Уровни» и «Эффекты». Каждая вкладка — отдельный ScrollContainer, поэтому
		# больше не нужно прокручивать одну бесконечную колонку параметров.
		# Контейнеры вкладок помечены ui_editor_ignore: InterfaceEditor не должен
		# заворачивать их в абсолютные слоты (макет редактора управляется сам).
		var editor_tabs := TabContainer.new()
		editor_tabs.name = "CardEditorTabs"
		editor_tabs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		editor_tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
		editor_tabs.custom_minimum_size = Vector2.ZERO
		editor_tabs.clip_contents = true
		editor_tabs.set_meta("ui_editor_ignore", true)
		form_shell.add_child(editor_tabs)
		var card_page := _make_editor_tab(editor_tabs, LocX.t("editor_tab_card"))
		var perks_page := _make_editor_tab(editor_tabs, LocX.t("editor_tab_perks"))
		var appearance_page := _make_editor_tab(editor_tabs, LocX.t("editor_tab_appearance"))
		var levels_page := _make_editor_tab(editor_tabs, LocX.t("editor_tab_levels"))
		var effects_page := _make_editor_tab(editor_tabs, LocX.t("editor_tab_effects"))

		inp_name = LineEdit.new()
		inp_name.placeholder_text = LocX.t("card_title")
		inp_name.custom_minimum_size = Vector2(0, 34)
		inp_name.text_changed.connect(func(_text: String): _update_preview())
		card_page.add_child(_field_row(LocX.t("title_2"), inp_name))

		inp_desc = TextEdit.new()
		inp_desc.custom_minimum_size = Vector2(0, 58)
		inp_desc.placeholder_text = LocX.t("full_description_collection_and_rmb_view")
		inp_desc.text_changed.connect(_update_preview)
		card_page.add_child(_field_row(LocX.t("full_description"), inp_desc))

		inp_short_desc = LineEdit.new()
		inp_short_desc.placeholder_text = LocX.t("short_caption_in_the_card_center")
		inp_short_desc.text_changed.connect(func(_text: String): _update_preview())
		card_page.add_child(_field_row(LocX.t("short"), inp_short_desc))

		inp_birthday = LineEdit.new()
		inp_birthday.placeholder_text = LocX.t("birthday_caption_on_the_right")
		inp_birthday.text_changed.connect(func(_text: String): _update_preview())
		card_page.add_child(_field_row(LocX.t("birthday"), inp_birthday))

		rarity_option = OptionButton.new()
		rarity_option.add_item(LocX.t("common_2"), 0)
		rarity_option.add_item(LocX.t("silver_2"), 1)
		rarity_option.add_item(LocX.t("gold_2"), 2)
		rarity_option.item_selected.connect(func(_index: int): _update_preview())
		card_page.add_child(_field_row(LocX.t("card_rarity"), rarity_option))


		flag_picker = OptionButton.new()
		flag_picker.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		flag_picker.add_item(LocX.t("no_flag"), 0)
		flag_picker.set_item_metadata(0, "")
		var flag_entries := [
				[LocX.t("usa"), "🇺🇸", "us"], [LocX.t("united_kingdom"), "🇬🇧", "uk"], [LocX.t("france"), "🇫🇷", "fr"],
				[LocX.t("germany"), "🇩🇪", "de"], [LocX.t("japan"), "🇯🇵", "jp"], [LocX.t("russia"), "🇷🇺", "ru"],
				[LocX.t("ukraine"), "🇺🇦", "ua"], [LocX.t("canada"), "🇨🇦", "ca"], [LocX.t("brazil"), "🇧🇷", "br"],
				[LocX.t("italy"), "🇮🇹", "it"], [LocX.t("spain"), "🇪🇸", "es"], [LocX.t("china"), "🇨🇳", "cn"],
				[LocX.t("south_korea"), "🇰🇷", "kr"], [LocX.t("australia"), "🇦🇺", "au"], [LocX.t("romania"), "🇷🇴", "ro"],
				[LocX.t("hungary"), "🇭🇺", "hu"],
				[LocX.t("white_flag"), "🏳️", "white"], [LocX.t("black_flag"), "🏴", "black"]
		]
		for flag_entry in flag_entries:
				var flag_code := str(flag_entry[2])
				var flag_svg_path := "res://assets/Flags/%s.svg" % flag_code
				var flag_icon: Texture2D = load(flag_svg_path) as Texture2D if ResourceLoader.exists(flag_svg_path) else null
				if not is_instance_valid(flag_icon):
						var flag_png_path := "res://assets/Flags/%s.png" % flag_code
						if ResourceLoader.exists(flag_png_path):
								flag_icon = load(flag_png_path) as Texture2D
				var item_index := flag_picker.item_count
				if is_instance_valid(flag_icon):
						flag_picker.add_icon_item(flag_icon, str(flag_entry[0]), item_index)
				else:
						flag_picker.add_item(str(flag_entry[0]), item_index)
				flag_picker.set_item_metadata(item_index, str(flag_entry[2]))
		flag_picker.item_selected.connect(func(_index: int): _update_preview())
		card_page.add_child(_field_row(LocX.t("flag"), flag_picker))

		var traits_header := Label.new()
		traits_header.text = LocX.t("player_card_perks")
		traits_header.add_theme_font_size_override("font_size", 14)
		traits_header.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
		var card_type_row := HBoxContainer.new()
		card_type_row.add_theme_constant_override("separation", 12)
		card_type_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chk_enemy = CheckBox.new()
		chk_enemy.text = LocX.t("enemy_card_with_hp")
		chk_enemy.add_theme_font_size_override("font_size", 12)
		chk_enemy.custom_minimum_size = Vector2(0.0, 26.0)
		chk_enemy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chk_enemy.toggled.connect(func(is_enemy: bool):
				if is_instance_valid(traits_header):
						traits_header.text = LocX.t("enemy_card_perks") if is_enemy else LocX.t("player_card_perks")
				if is_enemy and spin_hp.value <= 0:
						spin_hp.value = 1
				elif not is_enemy:
						spin_hp.value = 0
				_update_tier_editor_enabled()
				_update_preview()
		)
		card_type_row.add_child(chk_enemy)
		chk_team_special = CheckBox.new()
		chk_team_special.text = LocX.t("team_special_card")
		chk_team_special.tooltip_text = LocX.t("not_included_in_the_regular_deck_available_in_the_team_editor_s")
		chk_team_special.add_theme_font_size_override("font_size", 12)
		chk_team_special.custom_minimum_size = Vector2(0.0, 26.0)
		chk_team_special.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chk_team_special.toggled.connect(func(_enabled: bool):
				_update_preview()
		)
		card_type_row.add_child(chk_team_special)
		# v32: СКРЫТЫЙ ПАРАМЕТР карты — задаётся там же, где «Особая карта
		# команды»: это невидимая метка карты, не перк и не боевой эффект.
		# v33: СКРЫТЫЕ ПАРАМЕТРЫ — четыре НЕЗАВИСИМЫЕ галочки рядом с
		# «Особая карта команды». Любое сочетание, не взаимоисключающие;
		# хранятся в card_traits, на карте не отображаются и эффектов не дают.
		var hidden_params_box := HBoxContainer.new()
		hidden_params_box.add_theme_constant_override("separation", 10)
		for hidden_trait in CardData.HIDDEN_PARAM_TRAITS:
				var hidden_check := CheckBox.new()
				hidden_check.text = LocX.trait_short(int(hidden_trait))
				hidden_check.add_theme_font_size_override("font_size", 12)
				hidden_check.tooltip_text = LocX.t("hidden_card_parameter_not_a_perk_no_combat_effects_defined_where")
				hidden_check.custom_minimum_size = Vector2(0.0, 26.0)
				hidden_check.toggled.connect(func(_pressed: bool): _update_preview())
				hidden_params_box.add_child(hidden_check)
				_hidden_param_checkboxes[int(hidden_trait)] = hidden_check
		card_type_row.add_child(hidden_params_box)
		card_page.add_child(card_type_row)

		var placement_header := Label.new()
		placement_header.text = LocX.t("perks_and_name_position")
		placement_header.add_theme_font_size_override("font_size", 14)
		placement_header.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
		card_page.add_child(placement_header)

		var traits_offset_grid := GridContainer.new()
		traits_offset_grid.columns = 2
		traits_offset_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		traits_offset_grid.add_theme_constant_override("h_separation", 6)
		traits_offset_grid.add_theme_constant_override("v_separation", 3)
		card_page.add_child(traits_offset_grid)
		spin_traits_offset_x = _add_spin(traits_offset_grid, LocX.t("perks_x"), -100, 100)
		spin_traits_offset_y = _add_spin(traits_offset_grid, LocX.t("perks_y"), -100, 100)
		spin_traits_offset_x.allow_greater = true
		spin_traits_offset_x.allow_lesser = true
		spin_traits_offset_y.allow_greater = true
		spin_traits_offset_y.allow_lesser = true

		var identity_grid := GridContainer.new()
		identity_grid.columns = 2
		identity_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		identity_grid.add_theme_constant_override("h_separation", 6)
		identity_grid.add_theme_constant_override("v_separation", 3)
		card_page.add_child(identity_grid)
		spin_identity_offset_x = _add_spin(identity_grid, LocX.t("name_x"), -150, 150)
		spin_identity_offset_y = _add_spin(identity_grid, LocX.t("block_y"), -150, 150)
		spin_birthday_offset_x = _add_spin(identity_grid, LocX.t("date_x"), -150, 150)
		spin_flag_offset_x = _add_spin(identity_grid, LocX.t("flag_x"), -150, 150)
		for identity_spin in [spin_identity_offset_x, spin_identity_offset_y, spin_birthday_offset_x, spin_flag_offset_x]:
				identity_spin.allow_greater = true
				identity_spin.allow_lesser = true
				identity_spin.value_changed.connect(func(_value: float): _update_preview())

		chk_identity_bottom = Button.new()
		chk_identity_bottom.toggle_mode = true
		chk_identity_bottom.custom_minimum_size = Vector2(0.0, 30.0)
		chk_identity_bottom.add_theme_font_size_override("font_size", 12)
		_update_identity_order_button_text(chk_identity_bottom)
		chk_identity_bottom.toggled.connect(func(_pressed: bool):
				_update_identity_order_button_text(chk_identity_bottom)
				_update_preview()
		)
		card_page.add_child(chk_identity_bottom)

		var stats_grid := GridContainer.new()
		stats_grid.columns = 2
		stats_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		stats_grid.add_theme_constant_override("h_separation", 6)
		stats_grid.add_theme_constant_override("v_separation", 4)
		card_page.add_child(stats_grid)
		spin_atk = _add_spin(stats_grid, LocX.t("attack_2"), 0, 99)
		spin_hp = _add_spin(stats_grid, "HP:", 0, 999)
		spin_cost = _add_spin(stats_grid, LocX.t("cost"), 0, 20)
		spin_price = _add_spin(stats_grid, LocX.t("price"), 0, 999)
		spin_def_top = _add_spin(stats_grid, LocX.t("top_2"), 0, 999)
		spin_def_front = _add_spin(stats_grid, LocX.t("front_2"), 0, 999)
		spin_def_back = _add_spin(stats_grid, LocX.t("back_2"), 0, 999)

		var main_color_row := HBoxContainer.new()
		main_color_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		main_color_row.add_child(_field_label(LocX.t("main_color")))
		var main_color_swatch := ColorRect.new()
		main_color_swatch.custom_minimum_size = Vector2(22, 22)
		main_color_swatch.color = Color(0.5, 0.5, 0.6)
		main_color_swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		main_color_row.add_child(main_color_swatch)
		color_picker = ColorPickerButton.new()
		color_picker.custom_minimum_size = Vector2(42, 26)
		color_picker.size_flags_horizontal = Control.SIZE_SHRINK_END
		color_picker.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		color_picker.edit_alpha = false
		color_picker.color_changed.connect(func(new_color: Color):
				main_color_swatch.color = new_color
				_update_preview()
		)
		color_picker.set_meta("color_swatch", main_color_swatch)
		main_color_row.add_child(color_picker)
		card_page.add_child(main_color_row)

		# v31/v42: СВОЯ цветовая схема карты (пусто — как в настройках),
		# в списке также сохранённые игроком схемы.
		var scheme_row := HBoxContainer.new()
		scheme_row.add_theme_constant_override("separation", 6)
		var scheme_label := _field_label(LocX.t("tsvetovaya_shema_karty"))
		scheme_row.add_child(scheme_label)
		_scheme_option = OptionButton.new()
		_scheme_option.add_theme_font_size_override("font_size", 12)
		_scheme_option.item_selected.connect(func(_index: int):
				# v42: при смене схемы пикеры показывают её цвета и предпросмотр живо
				# перекрашивается под выбранную схему.
				_load_scheme_colors_into_pickers()
				_update_preview()
		)
		scheme_row.add_child(_scheme_option)
		appearance_page.add_child(scheme_row)
		_rebuild_scheme_options()
		# v52: СХЕМА УРОВНЯ (2/3) — задаётся в редакторе; карта уровня
		# оформляется ею (персональная схема кабинета имеет приоритет).
		_level_scheme_options = {}
		for level_scheme in [2, 3]:
				var level_scheme_row := HBoxContainer.new()
				level_scheme_row.add_theme_constant_override("separation", 6)
				level_scheme_row.add_child(_field_label(LocX.t("level_d_scheme") % level_scheme))
				var level_scheme_option := OptionButton.new()
				level_scheme_option.add_theme_font_size_override("font_size", 12)
				level_scheme_row.add_child(level_scheme_option)
				appearance_page.add_child(level_scheme_row)
				_level_scheme_options[level_scheme] = level_scheme_option

		var traits_group := VBoxContainer.new()
		traits_group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		traits_group.add_theme_constant_override("separation", 3)
		perks_page.add_child(HSeparator.new())
		perks_page.add_child(traits_group)
		traits_group.add_child(traits_header)
		# v52: тыловое лечение СНОВА ПЕРК — выбирается галочкой в списке.
		var heal_note := Label.new()
		heal_note.text = LocX.t("tylovoe_lechenie_heal_as_flank_perk_karta_lechit_peretaskivaniem")
		heal_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		heal_note.add_theme_font_size_override("font_size", 11)
		heal_note.add_theme_color_override("font_color", Color(0.62, 0.60, 0.56))
		traits_group.add_child(heal_note)
		# v163: подсказка о перке «Лечение всех защит» (галочка в списке).
		var heal_all_note := Label.new()
		heal_all_note.text = LocX.t("editor_heal_all_zones_note")
		heal_all_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		heal_all_note.add_theme_font_size_override("font_size", 11)
		heal_all_note.add_theme_color_override("font_color", Color(0.62, 0.60, 0.56))
		traits_group.add_child(heal_all_note)
		var traits_grid := GridContainer.new()
		traits_grid.columns = 2
		traits_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		traits_grid.add_theme_constant_override("h_separation", 6)
		traits_grid.add_theme_constant_override("v_separation", 4)
		traits_group.add_child(traits_grid)
		# v52: HEAL_AS_FLANK (тыловое лечение / фланговая атака) ВЕРНУТ в список.
		# v32: MILF/TEEN/CURVY/PETITE — НЕ перки. Они задаются селектором
		# «СКРЫТЫЙ ПАРАМЕТР» рядом с «Особая карта команды» и не дают эффектов.
		var trait_ids := [
				CardData.CardTrait.DOUBLE_ATTACK, CardData.CardTrait.TRIPLE_ATTACK,
				CardData.CardTrait.PENTA_ATTACK, CardData.CardTrait.AUTO_TARGET,
				CardData.CardTrait.RAMPING_DAMAGE, CardData.CardTrait.HAS_BACK_DEFENSE,
				CardData.CardTrait.HEAL_AS_FLANK,
				CardData.CardTrait.HEAL_ALL_ZONES,
				CardData.CardTrait.BUSHES,
				CardData.CardTrait.BLOCK_2, CardData.CardTrait.BLOCK_3,
				CardData.CardTrait.STAN_ALL, CardData.CardTrait.HARDCORE,
				CardData.CardTrait.TEAM_PLAYER, CardData.CardTrait.RAISED_DEFENSE,
				CardData.CardTrait.MONSTER, CardData.CardTrait.BOOBY_TRAPS,
				CardData.CardTrait.WET
		]
		for trait_id in trait_ids:
				var check := CheckBox.new()
				check.text = LocX.trait_short(trait_id)
				check.add_theme_font_size_override("font_size", 11)
				check.custom_minimum_size = Vector2(0.0, 21.0)
				check.tooltip_text = LocX.trait_info(trait_id)
				check.mouse_default_cursor_shape = Control.CURSOR_HELP
				check.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				check.toggled.connect(func(_pressed: bool): _update_preview())
				traits_grid.add_child(check)
				trait_checks[trait_id] = check


		var image_heading := Label.new()
		image_heading.text = LocX.t("level_1_images")
		image_heading.add_theme_font_size_override("font_size", 14)
		card_page.add_child(image_heading)

		var image_row := HBoxContainer.new()
		image_row.add_theme_constant_override("separation", 4)
		var image_label := _field_label(LocX.t("image"))
		image_row.add_child(image_label)
		var image_button := Button.new()
		image_button.text = "..."
		image_button.custom_minimum_size = Vector2(34, 32)
		image_button.pressed.connect(_on_image_pick)
		image_row.add_child(image_button)
		inp_image = LineEdit.new()
		inp_image.placeholder_text = LocX.t("res_put_kartinki_png")
		inp_image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		inp_image.custom_minimum_size = Vector2(0, 32)
		inp_image.text_changed.connect(func(_text: String): _update_preview())
		image_row.add_child(inp_image)
		card_page.add_child(image_row)

		var back_row := HBoxContainer.new()
		back_row.add_theme_constant_override("separation", 4)
		back_row.add_child(_field_label(LocX.t("card_back_2")) )
		card_back_image_edit = LineEdit.new()
		card_back_image_edit.placeholder_text = LocX.t("res_put_k_rubashke_png_obschaya_dlya_kolody")
		card_back_image_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_back_image_edit.text = Global.get_card_back_image_path()
		card_back_image_edit.text_changed.connect(func(_path: String): _update_preview())
		var back_pick := Button.new()
		back_pick.text = "..."
		back_pick.custom_minimum_size = Vector2(34, 32)
		back_pick.pressed.connect(func(): _open_image_dialog(card_back_image_edit))
		back_row.add_child(back_pick)
		back_row.add_child(card_back_image_edit)
		var back_clear := Button.new()
		back_clear.text = "×"
		back_clear.custom_minimum_size = Vector2(30, 32)
		back_clear.pressed.connect(func(): card_back_image_edit.text = "")
		back_row.add_child(back_clear)
		card_page.add_child(back_row)

		var death_row := HBoxContainer.new()
		death_row.add_theme_constant_override("separation", 4)
		death_row.add_child(_field_label(LocX.t("death_3")) )
		inp_death_image = LineEdit.new()
		inp_death_image.placeholder_text = LocX.t("res_put_death_png_neobyazatelno")
		inp_death_image.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var death_pick := Button.new()
		death_pick.text = "..."
		death_pick.custom_minimum_size = Vector2(34, 32)
		death_pick.pressed.connect(func(): _open_image_dialog(inp_death_image))
		death_row.add_child(death_pick)
		death_row.add_child(inp_death_image)
		card_page.add_child(death_row)

		delete_button = Button.new()
		delete_button.text = LocX.t("delete_selected_card")
		delete_button.custom_minimum_size.y = 40
		delete_button.add_theme_color_override("font_color", Color(0.75, 0.75, 0.75))
		delete_button.visible = false
		delete_button.pressed.connect(_confirm_delete)
		card_page.add_child(HSeparator.new())
		card_page.add_child(delete_button)

		# Все карты оформляются ЕДИНООБРАЗНО: индивидуальные цветовые темы и
		# цветовые схемы редактора удалены. Различия между картами — только
		# заданные данные: текст, цифры, перки, редкость и обложки.
		# v32: РЕДАКТОР ЦВЕТОВ ВОССТАНОВЛЕН — базовая палитра оформления карты.
		var colors_heading := Label.new()
		colors_heading.text = LocX.t("card_appearance_colors")
		colors_heading.add_theme_font_size_override("font_size", 16)
		colors_heading.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
		appearance_page.add_child(colors_heading)
		var colors_note := Label.new()
		colors_note.text = LocX.t("pikery_nizhe_zadayut_tsvetovuyu_shemu_oni_pokazyvayut_tsveta_vyb")
		colors_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		colors_note.add_theme_font_size_override("font_size", 12)
		appearance_page.add_child(colors_note)
		# v42: СОХРАНЕНИЕ/РЕДАКТИРОВАНИЕ СВОИХ СХЕМ вместо «КАСТОМНЫХ ЦВЕТОВ».
		var scheme_tools_row := HBoxContainer.new()
		scheme_tools_row.add_theme_constant_override("separation", 6)
		_scheme_name_input = LineEdit.new()
		_scheme_name_input.custom_minimum_size = Vector2(170, 30)
		_scheme_name_input.placeholder_text = LocX.t("nazvanie_shemy")
		_scheme_name_input.add_theme_font_size_override("font_size", 12)
		scheme_tools_row.add_child(_scheme_name_input)
		var scheme_save_button := Button.new()
		scheme_save_button.text = LocX.t("sohranit_kak_shemu")
		scheme_save_button.add_theme_font_size_override("font_size", 12)
		scheme_save_button.custom_minimum_size = Vector2(0, 30)
		scheme_save_button.pressed.connect(_save_scheme_as_custom)
		scheme_tools_row.add_child(scheme_save_button)
		var scheme_update_button := Button.new()
		scheme_update_button.text = LocX.t("obnovit_shemu")
		scheme_update_button.add_theme_font_size_override("font_size", 12)
		scheme_update_button.custom_minimum_size = Vector2(0, 30)
		scheme_update_button.pressed.connect(_update_selected_custom_scheme)
		scheme_tools_row.add_child(scheme_update_button)
		var scheme_delete_button := Button.new()
		scheme_delete_button.text = LocX.t("udalit_shemu")
		scheme_delete_button.add_theme_font_size_override("font_size", 12)
		scheme_delete_button.custom_minimum_size = Vector2(0, 30)
		scheme_delete_button.pressed.connect(_delete_selected_custom_scheme)
		scheme_tools_row.add_child(scheme_delete_button)
		appearance_page.add_child(scheme_tools_row)
		_scheme_tools_status = Label.new()
		_scheme_tools_status.add_theme_font_size_override("font_size", 11)
		_scheme_tools_status.add_theme_color_override("font_color", Color(0.78, 0.76, 0.70))
		appearance_page.add_child(_scheme_tools_status)
		var colors_grid := GridContainer.new()
		colors_grid.columns = 2
		colors_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		colors_grid.add_theme_constant_override("h_separation", 14)
		colors_grid.add_theme_constant_override("v_separation", 6)
		appearance_page.add_child(colors_grid)
		for theme_key in DEFAULT_VISUAL_THEME_COLORS.keys():
				var base_color: Color = DEFAULT_VISUAL_THEME_COLORS[theme_key]
				var base_row := HBoxContainer.new()
				base_row.custom_minimum_size = Vector2(0.0, 30.0)
				base_row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var base_label := Label.new()
				base_label.text = LocX.t(str(VISUAL_THEME_LABELS.get(str(theme_key), str(theme_key))))
				base_label.tooltip_text = base_label.text
				base_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				base_label.autowrap_mode = TextServer.AUTOWRAP_OFF
				base_label.clip_text = true
				base_label.add_theme_font_size_override("font_size", 11)
				base_row.add_child(base_label)
				var base_swatch := ColorRect.new()
				base_swatch.custom_minimum_size = Vector2(22, 22)
				base_swatch.color = base_color
				base_swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
				base_row.add_child(base_swatch)
				var base_picker := ColorPickerButton.new()
				base_picker.custom_minimum_size = Vector2(42, 24)
				base_picker.size_flags_horizontal = Control.SIZE_SHRINK_END
				base_picker.edit_alpha = true
				base_picker.color = base_color
				base_picker.color_changed.connect(func(new_color: Color):
						base_swatch.color = new_color
						# v42: пикер меняет ЖИВОЙ ПРЕДПРОСМОТР схемы.
						_update_scheme_draft()
						_update_preview()
				)
				base_picker.set_meta("color_swatch", base_swatch)
				base_picker.set_meta("default_color", base_color)
				base_row.add_child(base_picker)
				colors_grid.add_child(base_row)
				visual_color_pickers[str(theme_key)] = base_picker
		_update_scheme_draft()

		_build_tier_editor(levels_page, 2)
		_build_tier_editor(levels_page, 3)
		# v89: перки уровней 2/3 теперь на вкладке «Перки» (tier_fields уже созданы).
		_build_tier_perks_editor(perks_page, 2)
		_build_tier_perks_editor(perks_page, 3)

		# Rare per-card typography and shared liquid-effect dimensions stay at the bottom.
		_build_effect_layout_section(effects_page)
		# v145: секция СВОИХ шрифтов карты (отзыв №11).
		_build_card_fonts_section(effects_page)

		delete_confirmation = ConfirmationDialog.new()
		delete_confirmation.confirmed.connect(_delete_selected_card)
		add_child(delete_confirmation)

func _field_label(value: String) -> Label:
		var label := Label.new()
		label.text = value
		label.custom_minimum_size.x = 92
		label.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		label.autowrap_mode = TextServer.AUTOWRAP_OFF
		label.clip_text = true
		label.tooltip_text = value
		label.clip_text = true
		label.add_theme_font_size_override("font_size", 12)
		return label

func _update_identity_order_button_text(button: Button) -> void:
		if not is_instance_valid(button):
				return
		button.text = LocX.t("order_flag_date_name") if button.button_pressed else LocX.t("order_name_date_flag")

func _build_tier_editor(parent: Control, level: int) -> void:
		var section := VBoxContainer.new()
		section.add_theme_constant_override("separation", 6)
		parent.add_child(HSeparator.new())
		var heading := Label.new()
		heading.text = LocX.t("level_d_stats_and_perks") % level
		heading.add_theme_font_size_override("font_size", 18)
		heading.add_theme_color_override("font_color", Color.WHITE)
		section.add_child(heading)
		var inherit_note := Label.new()
		inherit_note.text = LocX.t("for_stats_1_inherit_from_the_previous_level")
		inherit_note.add_theme_font_size_override("font_size", 13)
		inherit_note.add_theme_color_override("font_color", Color(0.7, 0.7, 0.75))
		section.add_child(inherit_note)
		parent.add_child(section)

		var fields: Dictionary = {}
		var xp_row := HBoxContainer.new()
		xp_row.add_child(_field_label(LocX.t("total_xp_for_the_level")))
		var xp_spin := SpinBox.new()
		xp_spin.min_value = 0
		xp_spin.max_value = 200000
		xp_spin.value = 0
		xp_spin.suffix = LocX.t("n_0_shared_settings")
		xp_spin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		xp_spin.value_changed.connect(func(_value: float): _update_preview())
		xp_row.add_child(xp_spin)
		section.add_child(xp_row)
		fields["xp"] = xp_spin

		var image_row := HBoxContainer.new()
		image_row.add_child(_field_label(LocX.t("level_image")))
		var image_edit := LineEdit.new()
		image_edit.placeholder_text = "res://..."
		image_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var image_pick := Button.new()
		image_pick.text = "..."
		image_pick.custom_minimum_size = Vector2(34, 32)
		image_pick.pressed.connect(func(): _open_image_dialog(image_edit))
		image_row.add_child(image_pick)
		image_row.add_child(image_edit)
		section.add_child(image_row)
		fields["image"] = image_edit

		var death_row := HBoxContainer.new()
		death_row.add_child(_field_label(LocX.t("death_image")))
		var death_edit := LineEdit.new()
		death_edit.placeholder_text = LocX.t("res_neobyazatelno")
		death_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var death_pick := Button.new()
		death_pick.text = "..."
		death_pick.custom_minimum_size = Vector2(34, 32)
		death_pick.pressed.connect(func(): _open_image_dialog(death_edit))
		death_row.add_child(death_pick)
		death_row.add_child(death_edit)
		section.add_child(death_row)
		fields["death_image"] = death_edit

		var stats_grid := GridContainer.new()
		stats_grid.columns = 2
		stats_grid.add_theme_constant_override("h_separation", 8)
		stats_grid.add_theme_constant_override("v_separation", 5)
		section.add_child(stats_grid)
		for stat in ["attack", "defense", "def_top", "def_front", "def_back"]:
				var label_text := LocX.t("attack") if stat == "attack" else ("HP" if stat == "defense" else (LocX.t("top") if stat == "def_top" else (LocX.t("front") if stat == "def_front" else LocX.t("back"))))
				fields[stat] = _add_spin(stats_grid, label_text + ":", -1, 999)
				(fields[stat] as SpinBox).value = -1

		# Per-tier card identity layout.
		section.add_child(HSeparator.new())
		var identity_override := CheckBox.new()
		identity_override.text = LocX.t("separate_name_date_and_flag_position_for_level_d") % level
		identity_override.toggled.connect(func(_enabled: bool):
				_update_tier_editor_enabled()
				_update_preview()
		)
		section.add_child(identity_override)
		fields["identity_layout_override"] = identity_override
		var identity_grid := GridContainer.new()
		identity_grid.columns = 2
		identity_grid.add_theme_constant_override("h_separation", 8)
		identity_grid.add_theme_constant_override("v_separation", 3)
		section.add_child(identity_grid)
		var identity_bottom := Button.new()
		identity_bottom.toggle_mode = true
		identity_bottom.custom_minimum_size = Vector2(0.0, 28.0)
		identity_bottom.add_theme_font_size_override("font_size", 11)
		_update_identity_order_button_text(identity_bottom)
		identity_bottom.toggled.connect(func(_pressed: bool):
				_update_identity_order_button_text(identity_bottom)
				_update_preview()
		)
		identity_grid.add_child(identity_bottom)
		fields["identity_bottom"] = identity_bottom
		for item in [["identity_x", LocX.t("name_x")], ["identity_y", LocX.t("name_block_y")], ["birthday_x", LocX.t("date_x")], ["flag_x", LocX.t("flag_x")]]:
				var identity_spin := _add_spin(identity_grid, str(item[1]), -150, 150)
				identity_spin.allow_greater = true
				identity_spin.allow_lesser = true
				identity_spin.value_changed.connect(func(_value: float): _update_preview())
				identity_spin.editable = false
				identity_spin.modulate.a = 0.55
				fields[str(item[0])] = identity_spin

		# Per-tier accent color, in addition to the detailed palette below.
		section.add_child(HSeparator.new())
		var tier_color_override := CheckBox.new()
		tier_color_override.text = LocX.t("separate_main_card_color_for_level_d") % level
		section.add_child(tier_color_override)
		fields["color_override"] = tier_color_override
		var tier_color_row := HBoxContainer.new()
		tier_color_row.custom_minimum_size = Vector2(0.0, 32.0)
		tier_color_row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		tier_color_row.add_child(_field_label(LocX.t("main_color")))
		var tier_color_swatch := ColorRect.new()
		tier_color_swatch.custom_minimum_size = Vector2(22, 22)
		tier_color_swatch.color = Color.WHITE
		tier_color_swatch.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tier_color_row.add_child(tier_color_swatch)
		var tier_color_picker := ColorPickerButton.new()
		tier_color_picker.custom_minimum_size = Vector2(42, 24)
		tier_color_picker.size_flags_horizontal = Control.SIZE_SHRINK_END
		tier_color_picker.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		tier_color_picker.edit_alpha = false
		tier_color_picker.color = Color.WHITE
		tier_color_picker.disabled = true
		tier_color_picker.modulate.a = 0.55
		tier_color_picker.color_changed.connect(func(new_color: Color):
				tier_color_swatch.color = new_color
				_update_preview()
		)
		tier_color_picker.set_meta("color_swatch", tier_color_swatch)
		tier_color_row.add_child(tier_color_picker)
		section.add_child(tier_color_row)
		fields["card_color"] = tier_color_picker
		tier_color_override.toggled.connect(func(enabled: bool):
				tier_color_picker.disabled = not enabled
				tier_color_picker.modulate.a = 1.0 if enabled else 0.55
				_update_preview()
		)

		tier_fields[level] = fields

func _build_tier_perks_editor(parent: Control, level: int) -> void:
		if not tier_fields.has(level):
				return
		var fields: Dictionary = tier_fields[level]
		parent.add_child(HSeparator.new())
		var heading := Label.new()
		heading.text = LocX.t("level_d_perks") % level
		heading.add_theme_font_size_override("font_size", 16)
		heading.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
		parent.add_child(heading)
		var note := Label.new()
		note.text = LocX.t("editor_tier_perks_note")
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.add_theme_font_size_override("font_size", 11)
		note.add_theme_color_override("font_color", Color(0.62, 0.60, 0.56))
		parent.add_child(note)
		var traits_override := CheckBox.new()
		traits_override.text = LocX.t("set_a_separate_perk_set_for_this_level")
		traits_override.add_theme_font_size_override("font_size", 13)
		parent.add_child(traits_override)
		fields["traits_override"] = traits_override
		var traits_grid := GridContainer.new()
		traits_grid.columns = 2
		traits_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		traits_grid.add_theme_constant_override("h_separation", 8)
		traits_grid.add_theme_constant_override("v_separation", 4)
		parent.add_child(traits_grid)
		var traits: Dictionary = {}
		var trait_ids := [CardData.CardTrait.DOUBLE_ATTACK, CardData.CardTrait.TRIPLE_ATTACK, CardData.CardTrait.PENTA_ATTACK, CardData.CardTrait.AUTO_TARGET, CardData.CardTrait.RAMPING_DAMAGE, CardData.CardTrait.HAS_BACK_DEFENSE, CardData.CardTrait.HEAL_AS_FLANK, CardData.CardTrait.HEAL_ALL_ZONES, CardData.CardTrait.BUSHES, CardData.CardTrait.BLOCK_2, CardData.CardTrait.BLOCK_3, CardData.CardTrait.STAN_ALL, CardData.CardTrait.HARDCORE, CardData.CardTrait.TEAM_PLAYER, CardData.CardTrait.RAISED_DEFENSE, CardData.CardTrait.MONSTER, CardData.CardTrait.BOOBY_TRAPS, CardData.CardTrait.WET]
		for trait_id in trait_ids:
				var check := CheckBox.new()
				check.text = LocX.trait_short(trait_id)
				check.tooltip_text = LocX.trait_info(trait_id)
				check.add_theme_font_size_override("font_size", 11)
				check.custom_minimum_size = Vector2(0.0, 21.0)
				check.disabled = true
				check.toggled.connect(func(_pressed: bool): _update_preview())
				traits_grid.add_child(check)
				traits[trait_id] = check
		fields["traits"] = traits
		traits_override.toggled.connect(func(enabled: bool):
				for trait_check in traits.values():
						(trait_check as CheckBox).disabled = not enabled
				_update_preview()
		)

func _fill_tier_fields(level: int, card: CardData) -> void:
		if not tier_fields.has(level):
				return
		var fields: Dictionary = tier_fields[level]
		var tier_prefix := "level_%d_" % level
		var level_data: Dictionary = card.get_level_data(level) if card != null else {}
		for stat_name in ["attack", "defense", "def_top", "def_front", "def_back"]:
				var raw_value: int = -1 if card == null else int(card.get(tier_prefix + stat_name))
				(fields[stat_name] as SpinBox).value = raw_value
		(fields["xp"] as SpinBox).value = (card.xp_to_level_2 if level == 2 else card.xp_to_level_3) if card != null else 0
		(fields["image"] as LineEdit).text = str(card.get(tier_prefix + "image_path")) if card != null else ""
		(fields["death_image"] as LineEdit).text = str(card.get(tier_prefix + "death_image_path")) if card != null else ""
		var trait_checks_for_level: Dictionary = fields["traits"]
		for trait_id in trait_checks_for_level:
				(trait_checks_for_level[trait_id] as CheckBox).button_pressed = card != null and Array(level_data.get("card_traits", [])).has(trait_id)
		var has_override := card != null and bool(card.get(tier_prefix + "traits_override"))
		(fields["traits_override"] as CheckBox).button_pressed = has_override
		for trait_check in trait_checks_for_level.values():
				(trait_check as CheckBox).disabled = not has_override

		var identity_override := card != null and bool(card.get(tier_prefix + "identity_layout_override"))
		(fields["identity_layout_override"] as CheckBox).button_pressed = identity_override
		# Display the effective inherited values when no local override is enabled.
		# That way, enabling level 3 starts from level 2's layout instead of zeros.
		(fields["identity_bottom"] as Button).button_pressed = bool(level_data.get("identity_reverse_order", false))
		_update_identity_order_button_text(fields["identity_bottom"] as Button)
		for value_key in ["identity_x", "identity_y", "birthday_x", "flag_x"]:
				var property_key := "identity_offset_x" if value_key == "identity_x" else ("identity_offset_y" if value_key == "identity_y" else ("birthday_offset_x" if value_key == "birthday_x" else "flag_offset_x"))
				var spin := fields[value_key] as SpinBox
				spin.value = float(level_data.get(property_key, 0.0))
				spin.editable = identity_override
				spin.modulate.a = 1.0 if identity_override else 0.55
		(fields["identity_bottom"] as Button).disabled = not identity_override
		(fields["identity_bottom"] as Button).modulate.a = 1.0 if identity_override else 0.55

		var card_color_override := card != null and bool(card.get(tier_prefix + "color_override"))
		(fields["color_override"] as CheckBox).button_pressed = card_color_override
		var tier_color_picker := fields["card_color"] as ColorPickerButton
		tier_color_picker.color = card.get(tier_prefix + "color") if card_color_override else (level_data.get("color", card.color) if card != null else color_picker.color)
		var tier_color_swatch := tier_color_picker.get_meta("color_swatch") as ColorRect
		if is_instance_valid(tier_color_swatch):
				tier_color_swatch.color = tier_color_picker.color
		tier_color_picker.disabled = not card_color_override
		tier_color_picker.modulate.a = 1.0 if card_color_override else 0.55

		_update_tier_editor_enabled()

func _update_tier_editor_enabled() -> void:
		# Только карты игрока получают опыт и переходят между уровнями.
		var progression_enabled := not chk_enemy.button_pressed
		for level in tier_fields:
				var fields: Dictionary = tier_fields[level]
				for field_key in ["xp", "image", "death_image", "attack", "defense", "def_top", "def_front", "def_back"]:
						var control: Control = fields[field_key] as Control
						control.modulate.a = 1.0 if progression_enabled else 0.45
						if control is SpinBox:
								(control as SpinBox).editable = progression_enabled
						elif control is LineEdit:
								(control as LineEdit).editable = progression_enabled
				var traits_override := fields["traits_override"] as CheckBox
				traits_override.disabled = not progression_enabled
				traits_override.modulate.a = 1.0 if progression_enabled else 0.45
				for trait_check in (fields["traits"] as Dictionary).values():
						var check := trait_check as CheckBox
						check.disabled = not progression_enabled or not traits_override.button_pressed
						check.modulate.a = 1.0 if progression_enabled else 0.45
				var identity_override := fields["identity_layout_override"] as CheckBox
				identity_override.disabled = not progression_enabled
				identity_override.modulate.a = 1.0 if progression_enabled else 0.45
				for identity_key in ["identity_bottom", "identity_x", "identity_y", "birthday_x", "flag_x"]:
						var identity_control := fields[identity_key] as Control
						var identity_enabled := progression_enabled and identity_override.button_pressed
						identity_control.modulate.a = 1.0 if identity_enabled else 0.45
						if identity_control is SpinBox:
								(identity_control as SpinBox).editable = identity_enabled
						elif identity_control is BaseButton:
								(identity_control as BaseButton).disabled = not identity_enabled
				var color_override := fields["color_override"] as CheckBox
				color_override.disabled = not progression_enabled
				color_override.modulate.a = 1.0 if progression_enabled else 0.45
				var tier_color_picker := fields["card_color"] as ColorPickerButton
				var tier_color_enabled := progression_enabled and color_override.button_pressed
				tier_color_picker.disabled = not tier_color_enabled
				tier_color_picker.modulate.a = 1.0 if tier_color_enabled else 0.45

func _write_tier_fields(level: int, card: CardData) -> void:
		var fields: Dictionary = tier_fields[level]
		var tier_prefix := "level_%d_" % level
		card.set("xp_to_level_%d" % level, int((fields["xp"] as SpinBox).value))
		card.set(tier_prefix + "image_path", (fields["image"] as LineEdit).text.strip_edges())
		card.set(tier_prefix + "death_image_path", (fields["death_image"] as LineEdit).text.strip_edges())
		for stat_name in ["attack", "defense", "def_top", "def_front", "def_back"]:
				var stat_value := int((fields[stat_name] as SpinBox).value)
				if stat_name == "defense" and card.defense <= 0:
						stat_value = -1
				card.set(tier_prefix + stat_name, stat_value)
		var use_separate_traits := (fields["traits_override"] as CheckBox).button_pressed
		card.set(tier_prefix + "traits_override", use_separate_traits)
		var selected_traits: Array = []
		if use_separate_traits:
				var checks: Dictionary = fields["traits"]
				for trait_id in checks:
						if (checks[trait_id] as CheckBox).button_pressed:
								selected_traits.append(trait_id)
		card.set(tier_prefix + "card_traits", selected_traits)
		var use_identity_override := (fields["identity_layout_override"] as CheckBox).button_pressed
		card.set(tier_prefix + "identity_layout_override", use_identity_override)
		card.set(tier_prefix + "identity_reverse_order", (fields["identity_bottom"] as Button).button_pressed)
		card.set(tier_prefix + "identity_position_bottom", false)
		card.set(tier_prefix + "identity_offset_x", float((fields["identity_x"] as SpinBox).value))
		card.set(tier_prefix + "identity_offset_y", float((fields["identity_y"] as SpinBox).value))
		card.set(tier_prefix + "birthday_offset_x", float((fields["birthday_x"] as SpinBox).value))
		card.set(tier_prefix + "flag_offset_x", float((fields["flag_x"] as SpinBox).value))
		var use_color_override := (fields["color_override"] as CheckBox).button_pressed
		card.set(tier_prefix + "color_override", use_color_override)
		card.set(tier_prefix + "color", (fields["card_color"] as ColorPickerButton).color)
		# v42: уровневые палитры удалены — карта рисуется выбранной схемой;
		# старые сохранённые перекрытия очищаются при сохранении.
		card.set(tier_prefix + "visual_theme_override", false)
		card.set(tier_prefix + "visual_theme", {})

# ---------- ЦЕНТР: КОЛЛЕКЦИЯ КАРТ ----------
func _build_cards_panel(parent: Control) -> void:
		var panel := PanelContainer.new()
		panel.name = LocX.t("card_catalog")
		panel.custom_minimum_size = Vector2(190.0, 0.0)
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.size_flags_stretch_ratio = 2.2
		panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		panel.clip_contents = true
		parent.add_child(panel)
		panel.set_meta("ui_element_id", "card_editor.cards")

		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 3)
		margin.add_theme_constant_override("margin_top", 7)
		margin.add_theme_constant_override("margin_right", 3)
		margin.add_theme_constant_override("margin_bottom", 7)
		panel.add_child(margin)

		var content := VBoxContainer.new()
		content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		content.size_flags_vertical = Control.SIZE_EXPAND_FILL
		content.add_theme_constant_override("separation", 8)
		margin.add_child(content)

		card_search_input = LineEdit.new()
		card_search_input.name = "CardCatalogSearch"
		card_search_input.placeholder_text = LocX.t("search_by_title_description_or_perk")
		card_search_input.custom_minimum_size = Vector2(0.0, 36.0)
		card_search_input.clear_button_enabled = true
		card_search_input.text_changed.connect(_on_card_search_changed)
		content.add_child(card_search_input)

		var scroll := ScrollContainer.new()
		_catalog_scroll = scroll
		scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		content.add_child(scroll)
		_catalog_scroll.resized.connect(_update_catalog_grid_columns)
		_catalog_scroll.resized.connect(_queue_visible_thumbnail_refresh)
		_catalog_scroll.get_v_scroll_bar().value_changed.connect(func(_value: float): _queue_visible_thumbnail_refresh())

		var vb := VBoxContainer.new()
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 18)
		scroll.add_child(vb)

		var pl := Label.new()
		pl.text = LocX.t("player_cards")
		pl.add_theme_font_size_override("font_size", 19)
		pl.add_theme_color_override("font_color", Color.WHITE)
		vb.add_child(pl)

		player_grid = GridContainer.new()
		player_grid.columns = 3
		player_grid.set_meta("ui_editor_ignore", true)
		player_grid.add_theme_constant_override("h_separation", 8)
		player_grid.add_theme_constant_override("v_separation", 10)
		player_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_child(player_grid)

		vb.add_child(HSeparator.new())
		var el := Label.new()
		el.text = LocX.t("enemy_cards")
		el.add_theme_font_size_override("font_size", 19)
		el.add_theme_color_override("font_color", Color(0.78, 0.78, 0.78))
		vb.add_child(el)

		enemy_grid = GridContainer.new()
		enemy_grid.columns = 3
		enemy_grid.set_meta("ui_editor_ignore", true)
		enemy_grid.add_theme_constant_override("h_separation", 8)
		enemy_grid.add_theme_constant_override("v_separation", 10)
		enemy_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_child(enemy_grid)

func _fit_thumbnail_card(wrapper: Control) -> void:
		if not is_instance_valid(wrapper):
				return
		var card := wrapper.get_node_or_null("ThumbnailCard") as Card
		var target_width: float = maxf(1.0, wrapper.size.x)
		var target_height: float = target_width * CARD_THUMB.y / CARD_THUMB.x
		if not is_equal_approx(wrapper.custom_minimum_size.y, target_height):
				wrapper.custom_minimum_size.y = target_height
		if is_instance_valid(card):
				card.set_display_size(Vector2(target_width, target_height))
				card.position = Vector2.ZERO

func _update_catalog_grid_columns() -> void:
		# Three columns stay fixed, while each thumbnail cell scales to its allocated
		# width. Zero horizontal minimums let the catalog splitter move freely.
		if is_instance_valid(player_grid):
				player_grid.columns = 3
		if is_instance_valid(enemy_grid):
				enemy_grid.columns = 3
		for grid in [player_grid, enemy_grid]:
				if not is_instance_valid(grid):
						continue
				for child in grid.get_children():
						if child is Control and child.has_meta("thumbnail_data"):
								_fit_thumbnail_card(child as Control)
		_queue_visible_thumbnail_refresh()

# ---------- ПРАВАЯ: ПРЕДПРОСМОТР ----------

func _center_preview_card(host: Control) -> void:
		if not is_instance_valid(host):
				return
		var level := int(host.get_meta("preview_level", 1))
		var preview_card := host.get_node_or_null("Level%dPreviewCard" % level) as Card
		if not is_instance_valid(preview_card):
				return
		var available_width: float = maxf(1.0, host.size.x - 4.0)
		var preview_width: float = minf(available_width, Card.CARD_SIZE.x * 2.2)
		var preview_scale: float = preview_width / Card.CARD_SIZE.x
		preview_card.set_display_size(Vector2(Card.CARD_SIZE.x * preview_scale, Card.CARD_SIZE.y * preview_scale))
		var scaled_width: float = Card.CARD_SIZE.x * preview_scale
		preview_card.position = Vector2(maxf(0.0, (host.size.x - scaled_width) * 0.5), 0.0)
		var required_height: float = Card.CARD_SIZE.y * preview_scale
		if not is_equal_approx(host.custom_minimum_size.y, required_height):
				host.custom_minimum_size = Vector2(0.0, required_height)

func _build_preview_panel(parent: Control) -> void:
		var panel := PanelContainer.new()
		panel.name = LocX.t("preview")
		panel.custom_minimum_size = Vector2(220.0, 0.0)
		panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		panel.size_flags_stretch_ratio = 1.0
		panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
		panel.clip_contents = true
		parent.add_child(panel)
		panel.set_meta("ui_element_id", "card_editor.preview")

		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 7)
		margin.add_theme_constant_override("margin_top", 7)
		margin.add_theme_constant_override("margin_right", 7)
		margin.add_theme_constant_override("margin_bottom", 7)
		panel.add_child(margin)

		var scroll := ScrollContainer.new()
		scroll.custom_minimum_size = Vector2.ZERO
		scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
		margin.add_child(scroll)

		var vb := VBoxContainer.new()
		vb.custom_minimum_size = Vector2.ZERO
		vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		vb.add_theme_constant_override("separation", 4)
		scroll.add_child(vb)

		var hdr := Label.new()
		hdr.custom_minimum_size = Vector2.ZERO
		hdr.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hdr.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hdr.text = LocX.t("preview_of_all_levels")
		hdr.add_theme_font_size_override("font_size", 16)
		hdr.add_theme_color_override("font_color", Color.WHITE)
		hdr.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		vb.add_child(hdr)
		vb.add_child(HSeparator.new())

		var hold_hint := Label.new()
		hold_hint.custom_minimum_size = Vector2.ZERO
		hold_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hold_hint.text = LocX.t("hold_rmb_on_a_card_sample_of_combat_effects")
		hold_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hold_hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		hold_hint.add_theme_font_size_override("font_size", 10)
		hold_hint.add_theme_color_override("font_color", Color(0.72, 0.75, 0.80))
		vb.add_child(hold_hint)
		var tier_stack := VBoxContainer.new()
		tier_stack.custom_minimum_size = Vector2.ZERO
		tier_stack.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		tier_stack.add_theme_constant_override("separation", 5)
		vb.add_child(tier_stack)
		preview_tier_hosts.clear()
		preview_tier_stats.clear()
		for level in range(1, 4):
				var tier_column := VBoxContainer.new()
				tier_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				tier_column.add_theme_constant_override("separation", 1)
				tier_stack.add_child(tier_column)
				var level_label := Label.new()
				level_label.text = LocX.t("level_d") % level
				level_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				level_label.add_theme_font_size_override("font_size", 11)
				level_label.add_theme_color_override("font_color", Color(0.92, 0.82, 0.58))
				tier_column.add_child(level_label)
				var card_host := Control.new()
				card_host.name = "PreviewLevel%d" % level
				card_host.custom_minimum_size = Vector2(0, Card.CARD_SIZE.y * 0.55)
				card_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				card_host.clip_contents = true
				card_host.mouse_filter = Control.MOUSE_FILTER_STOP
				card_host.tooltip_text = LocX.t("combat_states_are_shown_by_default_rmb_normal_look_alt_switch_mo")
				card_host.set_meta("preview_level", level)
				card_host.resized.connect(_center_preview_card.bind(card_host))
				tier_column.add_child(card_host)
				preview_tier_hosts.append(card_host)
				var tier_stats := Label.new()
				tier_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				tier_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				tier_stats.add_theme_font_size_override("font_size", 10)
				tier_stats.add_theme_color_override("font_color", Color.WHITE)
				tier_column.add_child(tier_stats)
				preview_tier_stats.append(tier_stats)

		preview_title = Label.new()
		preview_title.custom_minimum_size = Vector2.ZERO
		preview_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		preview_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		preview_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		preview_title.add_theme_font_size_override("font_size", 16)
		vb.add_child(preview_title)

		preview_stats = Label.new()
		preview_stats.custom_minimum_size = Vector2.ZERO
		preview_stats.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		preview_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		preview_stats.add_theme_font_size_override("font_size", 13)
		preview_stats.add_theme_color_override("font_color", Color.WHITE)
		preview_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		vb.add_child(preview_stats)

		var back_row := HBoxContainer.new()
		back_row.alignment = BoxContainer.ALIGNMENT_CENTER
		back_row.add_theme_constant_override("separation", 5)
		vb.add_child(back_row)
		var back_preview_title := Label.new()
		back_preview_title.text = LocX.t("card_back")
		back_preview_title.add_theme_font_size_override("font_size", 12)
		back_row.add_child(back_preview_title)
		card_back_preview = TextureRect.new()
		card_back_preview.custom_minimum_size = Vector2(42, 59)
		card_back_preview.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		card_back_preview.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		card_back_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
		back_row.add_child(card_back_preview)

		preview_desc = Label.new()
		preview_desc.custom_minimum_size = Vector2.ZERO
		preview_desc.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		preview_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		preview_desc.add_theme_font_size_override("font_size", 12)
		preview_desc.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		preview_desc.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		vb.add_child(preview_desc)

# ---------- ХЕЛПЕРЫ ----------
func _field_row(label_text: String, input: Control) -> HBoxContainer:
		var hb = HBoxContainer.new()
		hb.add_theme_constant_override("separation", 4)
		var lb = Label.new()
		lb.text = label_text
		lb.add_theme_font_size_override("font_size", 12)
		lb.custom_minimum_size = Vector2(88, 0)
		lb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		lb.autowrap_mode = TextServer.AUTOWRAP_OFF
		lb.clip_text = true
		lb.tooltip_text = label_text
		hb.add_child(lb)
		input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_child(input)
		return hb

func _add_spin(parent: Control, label_text: String, min_v: int, max_v: int) -> SpinBox:
		var hb = HBoxContainer.new()
		hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hb.add_theme_constant_override("separation", 4)
		var lb = Label.new()
		lb.text = label_text
		lb.add_theme_font_size_override("font_size", 12)
		lb.custom_minimum_size = Vector2(58, 0)
		lb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		lb.autowrap_mode = TextServer.AUTOWRAP_OFF
		lb.clip_text = true
		lb.tooltip_text = label_text
		hb.add_child(lb)
		var sb = SpinBox.new()
		sb.min_value = min_v
		sb.max_value = max_v
		sb.step = 1
		sb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		sb.custom_minimum_size = Vector2(88, 28)
		sb.value_changed.connect(func(_v): _update_preview())
		hb.add_child(sb)
		parent.add_child(hb)
		return sb

# ---------- СЕТКА КАРТ ----------
func _refresh_cards_grid() -> void:
		if not is_instance_valid(player_grid) or not is_instance_valid(enemy_grid):
				return
		if _cards_grid_loading:
				_cards_grid_refresh_pending = true
				return
		_cards_grid_loading = true
		_grid_build_generation += 1
		var generation := _grid_build_generation
		for ch in player_grid.get_children():
				player_grid.remove_child(ch)
				ch.queue_free()
		for ch in enemy_grid.get_children():
				enemy_grid.remove_child(ch)
				ch.queue_free()
		var player_loading := Label.new()
		player_loading.text = LocX.t("loading_cards")
		player_grid.add_child(player_loading)
		var enemy_loading := Label.new()
		enemy_loading.text = LocX.t("loading_cards")
		enemy_grid.add_child(enemy_loading)

		var p_cards: Array[CardData] = CardDatabase.get_player_cards(true)
		if not is_inside_tree() or generation != _grid_build_generation:
				_cards_grid_loading = false
				return
		var e_cards: Array[CardData] = CardDatabase.get_enemy_cards(true)
		if not is_inside_tree() or generation != _grid_build_generation:
				_cards_grid_loading = false
				return
		_cached_player_cards = p_cards
		_cached_enemy_cards = e_cards
		_cards_grid_loading = false
		_render_cards_grid_from_cache()
		if _cards_grid_refresh_pending:
				_cards_grid_refresh_pending = false
				call_deferred("_refresh_cards_grid")

func _on_card_search_changed(value: String) -> void:
		_card_search_query = value.strip_edges().to_lower()
		if not _cards_grid_loading:
				_render_cards_grid_from_cache()

func _card_matches_search(data: CardData) -> bool:
		if _card_search_query.is_empty():
				return true
		var searchable_parts: Array[String] = [
				str(data.title), LocX.t(data.title), str(data.database_id),
				str(data.description), LocX.t(data.description),
				str(data.short_description), LocX.t(data.short_description),
				str(data.birthday), LocX.t(data.birthday)
		]
		for trait_id in data.card_traits:
				searchable_parts.append(LocX.trait_short(int(trait_id)))
				searchable_parts.append(LocX.trait_info(int(trait_id)))
		return " ".join(searchable_parts).to_lower().contains(_card_search_query)

func _render_cards_grid_from_cache() -> void:
		if not is_instance_valid(player_grid) or not is_instance_valid(enemy_grid):
				return
		_thumb_render_generation += 1
		var render_generation := _thumb_render_generation
		for child in player_grid.get_children():
				player_grid.remove_child(child)
				child.queue_free()
		for child in enemy_grid.get_children():
				enemy_grid.remove_child(child)
				child.queue_free()

		var player_count := 0
		for data in _cached_player_cards:
				if not _card_matches_search(data):
						continue
				_add_thumb(player_grid, data, false)
				player_count += 1
				if player_count % 3 == 0:
						await get_tree().process_frame
						if not is_inside_tree() or render_generation != _thumb_render_generation:
								return
		if player_count == 0:
				var empty_player := Label.new()
				empty_player.text = LocX.t("no_matches") if not _card_search_query.is_empty() else LocX.t("empty")
				empty_player.add_theme_font_size_override("font_size", 15)
				player_grid.add_child(empty_player)

		var enemy_count := 0
		for data in _cached_enemy_cards:
				if not _card_matches_search(data):
						continue
				_add_thumb(enemy_grid, data, true)
				enemy_count += 1
				if enemy_count % 3 == 0:
						await get_tree().process_frame
						if not is_inside_tree() or render_generation != _thumb_render_generation:
								return
		if enemy_count == 0:
				var empty_enemy := Label.new()
				empty_enemy.text = LocX.t("no_matches") if not _card_search_query.is_empty() else LocX.t("empty")
				empty_enemy.add_theme_font_size_override("font_size", 15)
				enemy_grid.add_child(empty_enemy)
		_queue_visible_thumbnail_refresh()

func _add_thumb(grid: GridContainer, data: CardData, is_enemy: bool) -> void:
		var wrapper := Control.new()
		wrapper.custom_minimum_size = Vector2(0.0, 1.0)
		wrapper.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wrapper.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		wrapper.resized.connect(_fit_thumbnail_card.bind(wrapper))
		wrapper.mouse_filter = Control.MOUSE_FILTER_STOP
		wrapper.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		wrapper.set_meta("thumbnail_data", data)
		wrapper.set_meta("thumbnail_enemy", is_enemy)
		wrapper.gui_input.connect(func(event: InputEvent):
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
						_on_card_selected(data)
		)
		grid.add_child(wrapper)

func _queue_visible_thumbnail_refresh() -> void:
		if _thumbnail_refresh_queued:
				return
		_thumbnail_refresh_queued = true
		call_deferred("_load_visible_card_thumbnails")

func _load_visible_card_thumbnails() -> void:
		if not is_inside_tree():
				_thumbnail_refresh_queued = false
				return
		await get_tree().process_frame
		_thumbnail_refresh_queued = false
		if not is_instance_valid(_catalog_scroll) or not is_instance_valid(player_grid) or not is_instance_valid(enemy_grid):
				return
		var created_this_frame: int = 0
		for grid in [player_grid, enemy_grid]:
				for wrapper_variant in grid.get_children():
						var wrapper := wrapper_variant as Control
						if not is_instance_valid(wrapper):
								continue
						var visible_rect := _catalog_scroll.get_global_rect().grow(CARD_THUMB.y * 0.6)
						var card := wrapper.get_node_or_null("ThumbnailCard") as Card
						var is_visible_in_catalog := wrapper.get_global_rect().intersects(visible_rect)
						if is_visible_in_catalog and not is_instance_valid(card):
								# Loading/empty-state labels share the grids but are not thumbnails.
								if not wrapper.has_meta("thumbnail_data") or not wrapper.has_meta("thumbnail_enemy"):
										continue
								var thumbnail_value: Variant = wrapper.get_meta("thumbnail_data")
								var data := thumbnail_value as CardData
								if data == null:
										continue
								card = Card.new()
								card.name = "ThumbnailCard"
								card.hide_price_and_energy = true
								card.setup(data, false, false, bool(wrapper.get_meta("thumbnail_enemy")))
								card.set_process(false)
								card.set_physics_process(false)
								card.is_on_board = true
								card.pivot_offset = Vector2.ZERO
								card.mouse_filter = Control.MOUSE_FILTER_IGNORE
								wrapper.add_child(card)
								_fit_thumbnail_card(wrapper)
								created_this_frame += 1
								if created_this_frame >= 2:
										created_this_frame = 0
										await get_tree().process_frame
										if not is_inside_tree() or not is_instance_valid(_catalog_scroll):
												return
						elif not is_visible_in_catalog and is_instance_valid(card):
								wrapper.remove_child(card)
								card.queue_free()

func _selected_flag_value() -> String:
		if not is_instance_valid(flag_picker) or flag_picker.selected < 0:
				return ""
		return str(flag_picker.get_item_metadata(flag_picker.selected))

func _set_flag_picker(flag_value: String) -> void:
		if not is_instance_valid(flag_picker):
				return
		var legacy_emoji_to_code := {
				"🇺🇸": "us", "🇬🇧": "uk", "🇫🇷": "fr", "🇩🇪": "de",
				"🇯🇵": "jp", "🇷🇺": "ru", "🇺🇦": "ua", "🇨🇦": "ca",
				"🇧🇷": "br", "🇮🇹": "it", "🇪🇸": "es", "🇨🇳": "cn",
				"🇰🇷": "kr", "🇦🇺": "au", "🇷🇴": "ro", "🏳️": "white", "🏴": "black",
				LocX.t("ssha"): "us", "usa": "us", LocX.t("velikobritaniya"): "uk", LocX.t("rossiya"): "ru",
				LocX.t("ukraina"): "ua", LocX.t("kanada"): "ca", LocX.t("braziliya"): "br", LocX.t("italiya"): "it",
				LocX.t("ispaniya"): "es", LocX.t("kitay"): "cn", LocX.t("yuzhnaya_koreya"): "kr",
				LocX.t("avstraliya"): "au", "australia": "au", LocX.t("rumyniya"): "ro", "romania": "ro"
		}
		var raw_flag_value := flag_value.strip_edges()
		var normalized_value := str(legacy_emoji_to_code.get(raw_flag_value, legacy_emoji_to_code.get(raw_flag_value.to_lower(), raw_flag_value.to_lower())))
		for i in range(flag_picker.item_count):
				var stored_value := str(flag_picker.get_item_metadata(i))
				if stored_value == normalized_value:
						flag_picker.select(i)
						return
		flag_picker.select(0)

func _build_effect_layout_section(parent: VBoxContainer) -> void:
		# Compact shared controls. Numeric inputs keep their natural width instead
		# of stretching across the entire parameter column.
		var section := VBoxContainer.new()
		section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		section.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		section.custom_minimum_size = Vector2.ZERO
		section.add_theme_constant_override("separation", 0)
		parent.add_child(section)
		section.add_child(HSeparator.new())
		var heading := Label.new()
		heading.text = LocX.t("global_liquid_effect_settings")
		heading.add_theme_font_size_override("font_size", 14)
		heading.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
		section.add_child(heading)
		var note := Label.new()
		note.text = LocX.t("width_height_x_y_pixels_settings_are_shared_by_all_cards")
		note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		note.add_theme_font_size_override("font_size", 10)
		note.add_theme_color_override("font_color", Color(0.72, 0.75, 0.80))
		section.add_child(note)

		effect_layout_loading = true
		var groups := VBoxContainer.new()
		groups.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		groups.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		groups.custom_minimum_size = Vector2.ZERO
		groups.add_theme_constant_override("separation", 3)
		section.add_child(groups)
		_build_effect_layout_group(groups, LocX.t("dirt"), "dirty", Color(0.88, 0.88, 0.88))
		_build_effect_layout_group(groups, LocX.t("water_shield"), "water", Color(0.62, 0.86, 0.96))
		effect_layout_loading = false
# v145: СЕКЦИЯ «ШРИФТЫ КАРТЫ» — свои шрифт/размер/жирность для элементов карты.
# Шрифт выбирается из встроенных шрифтов проекта; «Из настроек» — брать общий
# шрифт карт. Пока галочка снята, карта использует ОБЩИЕ настройки карт.
func _build_card_fonts_section(parent: VBoxContainer) -> void:
	var section := VBoxContainer.new()
	section.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	section.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	section.add_theme_constant_override("separation", 4)
	parent.add_child(section)
	section.add_child(HSeparator.new())
	var heading := Label.new()
	heading.text = LocX.t("editor_card_fonts")
	heading.add_theme_font_size_override("font_size", 14)
	heading.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
	section.add_child(heading)
	var own_check := CheckBox.new()
	own_check.text = LocX.t("editor_card_fonts_own")
	own_check.tooltip_text = LocX.t("shared_card_fonts_s_card_look_refreshes_when_screens_are_rebuilt") % ""
	own_check.add_theme_font_size_override("font_size", 12)
	own_check.toggled.connect(func(_pressed: bool) -> void: _update_preview())
	section.add_child(own_check)
	_fonts_enabled_check = own_check
	for element_pair in [["title", "editor_fonts_title"], ["traits", "editor_fonts_traits"], ["date", "editor_fonts_date"]]:
		var element := str(element_pair[0])
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 6)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var lbl := Label.new()
		lbl.text = LocX.t(str(element_pair[1]))
		lbl.custom_minimum_size.x = 110
		lbl.add_theme_font_size_override("font_size", 12)
		row.add_child(lbl)
		var font_option := OptionButton.new()
		font_option.add_theme_font_size_override("font_size", 12)
		font_option.custom_minimum_size = Vector2(230, 26)
		font_option.add_item(LocX.t("editor_font_like_settings"))
		font_option.set_item_metadata(0, "")
		for font_path_value in _builtin_card_font_paths():
			var font_path := str(font_path_value)
			font_option.add_item(font_path.get_file())
			font_option.set_item_metadata(font_option.item_count - 1, font_path)
		font_option.item_selected.connect(func(_index: int) -> void:
			# v146: выбор конкретного шрифта СРАЗУ включает «Свои шрифты» (отзыв №2:
			# раньше шрифт можно было выбрать при снятой галочке — и правка
			# «не работала»; «Из настроек» галочку не трогает).
			if is_instance_valid(_fonts_enabled_check) and not _fonts_enabled_check.button_pressed and not str(font_option.get_selected_metadata()).strip_edges().is_empty():
				_fonts_enabled_check.set_pressed_no_signal(true)
			_update_preview()
		)
		row.add_child(font_option)
		var size_spin := SpinBox.new()
		size_spin.min_value = 6
		size_spin.max_value = 48
		size_spin.value = 15
		size_spin.suffix = " " + LocX.t("editor_font_size")
		size_spin.custom_minimum_size = Vector2(110, 24)
		size_spin.value_changed.connect(func(_value: float) -> void: _update_preview())
		row.add_child(size_spin)
		var bold_check := CheckBox.new()
		bold_check.text = LocX.t("editor_font_bold")
		bold_check.add_theme_font_size_override("font_size", 12)
		bold_check.toggled.connect(func(_pressed: bool) -> void: _update_preview())
		row.add_child(bold_check)
		section.add_child(row)
		_font_rows[element] = {"font_option": font_option, "size_spin": size_spin, "bold_check": bold_check}

# v145: встроенные шрифты проекта для списка выбора (кастомные шрифты общих
# настроек выбираются там же, как раньше).
func _builtin_card_font_paths() -> Array:
	return [
		"res://assets/Gotham-Medium.ttf",
		"res://assets/Gotham-Medium1.ttf",
		"res://assets/Arial-Black.ttf",
		"res://assets/Collegiate.ttf",
		"res://assets/CollegiateBlackFLF.ttf",
		"res://assets/CollegiateBorderFLF.ttf",
		"res://assets/CollegiateInsideFLF.ttf",
		"res://assets/CollegiateOutlineFLF.ttf",
		"res://assets/ITC-Eras.otf",
		"res://assets/gotham-rounded-light-opentype-2_ufonts.com.otf",
		"res://assets/Fonts/Inter-Regular.ttf",
		"res://assets/Fonts/Inter-Medium.ttf",
		"res://assets/Fonts/Inter-Light.ttf",
		"res://assets/Fonts/CormorantGaramond-Medium.ttf",
		"res://assets/Fonts/CormorantGaramond-SemiBold.ttf",
	]

# v145: заполнение секции значениями карты (пустые поля — из общих настроек).
func _load_card_fonts_into_form(data: CardData) -> void:
	if _fonts_enabled_check == null:
		return
	var enabled := data != null and bool(data.typography_override_enabled)
	_fonts_enabled_check.set_pressed_no_signal(enabled)
	for element_value in ["title", "traits", "date"]:
		var element := str(element_value)
		var row_value: Variant = _font_rows.get(element, null)
		if not (row_value is Dictionary):
			continue
		var row: Dictionary = row_value
		var font_option: OptionButton = row.get("font_option")
		var size_spin: SpinBox = row.get("size_spin")
		var bold_check: CheckBox = row.get("bold_check")
		if font_option == null or size_spin == null or bold_check == null:
			continue
		var overrides: Dictionary = data.typography_overrides if data != null else {}
		var entry_value: Variant = overrides.get(element, {}) if overrides is Dictionary else {}
		var entry: Dictionary = entry_value if entry_value is Dictionary else {}
		var global_entry: Dictionary = Global.get_card_typography(element, null)
		var font_path := str(entry.get("font_path", global_entry.get("font_path", "")))
		var font_size := int(entry.get("font_size", global_entry.get("font_size", 15)))
		var bold := bool(entry.get("bold", global_entry.get("bold", false)))
		_select_font_option_by_path(font_option, font_path)
		size_spin.value = clampi(font_size, 6, 48)
		bold_check.set_pressed_no_signal(bold)

# v145: выбор пункта шрифта по пути (нет пути — «Из настроек»).
func _select_font_option_by_path(font_option: OptionButton, font_path: String) -> void:
	var wanted := font_path.strip_edges()
	for item_index in range(font_option.item_count):
		if str(font_option.get_item_metadata(item_index)) == wanted:
			font_option.select(item_index)
			return
	font_option.select(0)

# v145: значения контролов -> словарь переопределений карты.
func _card_fonts_from_controls() -> Dictionary:
	var overrides: Dictionary = {}
	for element_value in ["title", "traits", "date"]:
		var element := str(element_value)
		var row_value: Variant = _font_rows.get(element, null)
		if not (row_value is Dictionary):
			continue
		var row: Dictionary = row_value
		var font_option: OptionButton = row.get("font_option")
		var size_spin: SpinBox = row.get("size_spin")
		var bold_check: CheckBox = row.get("bold_check")
		if font_option == null or size_spin == null or bold_check == null:
			continue
		var font_path := str(font_option.get_selected_metadata())
		overrides[element] = {"font_path": font_path, "font_size": int(size_spin.value), "bold": bold_check.button_pressed}
	return overrides



func _build_effect_layout_group(parent: VBoxContainer, heading_text: String, effect_key: String, heading_color: Color) -> void:
		var group := VBoxContainer.new()
		group.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		group.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		group.custom_minimum_size = Vector2.ZERO
		group.add_theme_constant_override("separation", 0)
		parent.add_child(group)
		var heading := Label.new()
		heading.text = heading_text
		heading.add_theme_font_size_override("font_size", 12)
		heading.add_theme_color_override("font_color", heading_color)
		group.add_child(heading)
		var grid := GridContainer.new()
		# Keep each numeric control compact; the row itself may fill the form width.
		grid.columns = 1
		grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		grid.add_theme_constant_override("h_separation", 0)
		grid.add_theme_constant_override("v_separation", 1)
		group.add_child(grid)
		_add_effect_layout_spin(grid, LocX.t("width"), effect_key, "width", 25, 300)
		_add_effect_layout_spin(grid, LocX.t("height"), effect_key, "height", 25, 300)
		_add_effect_layout_spin(grid, "X:", effect_key, "offset_x", -150, 150)
		_add_effect_layout_spin(grid, "Y:", effect_key, "offset_y", -150, 150)

func _add_effect_layout_spin(parent: GridContainer, label_text: String, effect_key: String, value_key: String, minimum: float, maximum: float) -> void:
		var row := HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_theme_constant_override("separation", 3)
		var label := Label.new()
		label.text = label_text
		label.custom_minimum_size.x = 34
		label.add_theme_font_size_override("font_size", 11)
		row.add_child(label)
		var spin := SpinBox.new()
		spin.min_value = minimum
		spin.max_value = maximum
		spin.step = 1
		spin.allow_greater = true
		spin.allow_lesser = value_key in ["offset_x", "offset_y"]
		spin.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
		spin.custom_minimum_size = Vector2(78.0, 24.0)
		var effect_values := Global.get_card_effect_layout(effect_key)
		spin.value = float(effect_values.get(value_key, 0.0))
		spin.value_changed.connect(func(value: float):
				if effect_layout_loading:
						return
				var updated := Global.get_card_effect_layout(effect_key)
				updated[value_key] = value
				Global.card_effect_layout[effect_key] = updated
				Global.save_card_effect_layout()
		)
		row.add_child(spin)
		parent.add_child(row)
		effect_layout_spins[effect_key + "::" + value_key] = spin

# ---------- ПРЕДПРОСМОТР ----------
func _update_preview() -> void:
		if _preview_debounce == null: return
		_preview_debounce.start()

func _do_update_preview() -> void:
		# Debounce control changes so three tier previews are rebuilt once per edit.
		if is_instance_valid(_preview_debounce):
				_preview_debounce.stop()
		if preview_tier_hosts.size() != 3 or not is_instance_valid(preview_title):
				return

		var cd := CardData.new()
		# v37/v38: у предпросмотра та же «личность», что у редактируемой карты:
		# папка обложек ищется по id, поэтому обложки РАЗНЫХ УРОВНЕЙ видны на
		# превью. ВАЖНО: resource_path НЕ назначается — Godot считает это
		# «циклическим включением ресурса» (два ресурса на один путь).
		if not editing_base_id.is_empty():
				cd.database_id = editing_base_id
		elif editing_card != null and not editing_card.database_id.is_empty():
				cd.database_id = editing_card.database_id
		cd.title = inp_name.text.strip_edges()
		if cd.title.is_empty():
				cd.title = LocX.t("new_card_3")
		cd.description = inp_desc.text.strip_edges()
		cd.short_description = inp_short_desc.text.strip_edges()
		cd.birthday = inp_birthday.text.strip_edges()
		cd.flag = _selected_flag_value()
		cd.rarity = rarity_option.selected if is_instance_valid(rarity_option) else 0
		cd.traits_offset_x = spin_traits_offset_x.value if is_instance_valid(spin_traits_offset_x) else 0.0
		cd.traits_offset_y = spin_traits_offset_y.value if is_instance_valid(spin_traits_offset_y) else 0.0
		cd.identity_reverse_order = is_instance_valid(chk_identity_bottom) and chk_identity_bottom.button_pressed
		cd.identity_position_bottom = false
		cd.identity_offset_x = spin_identity_offset_x.value if is_instance_valid(spin_identity_offset_x) else 0.0
		cd.identity_offset_y = spin_identity_offset_y.value if is_instance_valid(spin_identity_offset_y) else 0.0
		cd.birthday_offset_x = spin_birthday_offset_x.value if is_instance_valid(spin_birthday_offset_x) else 0.0
		cd.flag_offset_x = spin_flag_offset_x.value if is_instance_valid(spin_flag_offset_x) else 0.0
		cd.attack = int(spin_atk.value)
		cd.defense = int(spin_hp.value)
		cd.cost = int(spin_cost.value)
		cd.price = int(spin_price.value)
		cd.def_top = int(spin_def_top.value)
		cd.def_front = int(spin_def_front.value)
		cd.def_back = int(spin_def_back.value)
		cd.color = color_picker.color
		# v42: предпросмотр показывает ЖИВОЙ ЧЕРНОВИК схемы из пикеров;
		# металл всегда включён; персональные цвета карты не применяются.
		cd.custom_colors_enabled = false
		cd.visual_theme = {}
		cd.metallic_mode = 1
		# v145: свои шрифты карты видны и в предпросмотре (Global.get_card_typography с card_data).
		cd.typography_override_enabled = is_instance_valid(_fonts_enabled_check) and _fonts_enabled_check.button_pressed
		cd.typography_overrides = _card_fonts_from_controls()
		# v42: предпросмотр всегда рисуется черновиком схемы из пикеров.
		cd.design_variant = "__draft"
		cd.image_path = inp_image.text.strip_edges()
		cd.death_image_path = inp_death_image.text.strip_edges() if is_instance_valid(inp_death_image) else ""
		for trait_id in trait_checks:
				if trait_checks[trait_id].button_pressed:
						cd.card_traits.append(trait_id)
		# v33: скрытые параметры — НЕЗАВИСИМЫЕ: каждая галочка добавляет/убирает
		# свой признак, сочетания любые.
		for hidden_trait in CardData.HIDDEN_PARAM_TRAITS:
				var hidden_check: Variant = _hidden_param_checkboxes.get(int(hidden_trait))
				var wanted: bool = is_instance_valid(hidden_check) and (hidden_check as CheckBox).button_pressed
				if wanted and not cd.card_traits.has(int(hidden_trait)):
						cd.card_traits.append(int(hidden_trait))
				elif not wanted and cd.card_traits.has(int(hidden_trait)):
						cd.card_traits.erase(int(hidden_trait))

		# Copy the current tier-editor settings into the preview resource so each
		# preview uses the exact per-level image, stats, perks and colors being edited.
		_write_tier_fields(2, cd)
		_write_tier_fields(3, cd)
		_save_identity_layout_to_card(cd)

		for level_index in range(3):
				var level: int = level_index + 1
				var host: Control = preview_tier_hosts[level_index]
				for child in host.get_children():
						host.remove_child(child)
						child.free()

				var is_combat_sample := _preview_show_combat_state and not _preview_mouse_normal_override
				var tier_preview_data := cd.duplicate(true) as CardData
				if is_combat_sample:
						# Preview-only state: the underlying CardData is never modified/saved.
						tier_preview_data.defense = 0
						tier_preview_data.def_top = 10
						tier_preview_data.def_front = 10
						tier_preview_data.def_back = 10
						for tier_level in [2, 3]:
								tier_preview_data.set("level_%d_defense" % tier_level, -1)
								for stat_name in ["def_top", "def_front", "def_back"]:
										tier_preview_data.set("level_%d_%s" % [tier_level, stat_name], 10)
				var preview_is_enemy := tier_preview_data.defense > 0 and not is_combat_sample
				var tier_card := Card.new()
				tier_card.name = "Level%dPreviewCard" % level
				tier_card.hide_price_and_energy = true
				# v31: предпросмотр уровня показывает ПАПОЧНУЮ обложку этого уровня,
				# а не выбранную игроком обложку (уровень 1 на всех превью).
				tier_card.ignore_selected_cover = true
				tier_card.design_variant_override = cd.design_variant
				tier_card.setup(tier_preview_data, false, false, preview_is_enemy, level)
				tier_card.set_process(false)
				tier_card.set_physics_process(false)
				tier_card.pivot_offset = Vector2.ZERO
				tier_card.scale = Vector2.ONE
				tier_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
				host.add_child(tier_card)
				_center_preview_card(host)
				call_deferred("_center_preview_card", host)
				if is_combat_sample:
						tier_card.is_dirty_top = true
						tier_card.is_water_shield_front = true
						tier_card.connections["back"] = true
						tier_card.update_stats()
						if is_instance_valid(tier_card.atk_label):
								tier_card.atk_label.hide()

				var level_data: Dictionary = tier_preview_data.get_level_data(level)
				var tier_stats_text := LocX.t("atk") if is_combat_sample else LocX.t("atk_d") % int(level_data.get("attack", tier_preview_data.attack))
				if int(level_data.get("defense", tier_preview_data.defense)) > 0:
						tier_stats_text += " · HP %d" % int(level_data.get("defense", tier_preview_data.defense))
				else:
						tier_stats_text += LocX.t("d_d_d_d") % [
								int(level_data.get("def_top", tier_preview_data.def_top)),
								int(level_data.get("def_front", tier_preview_data.def_front)),
								int(level_data.get("def_back", tier_preview_data.def_back))
						]
				if is_combat_sample:
						tier_stats_text += LocX.t("top_dirt_front_shield_back_link")
				preview_tier_stats[level_index].text = tier_stats_text

		if is_instance_valid(card_back_preview):
				var back_path := card_back_image_edit.text.strip_edges() if is_instance_valid(card_back_image_edit) else ""
				card_back_preview.texture = (load(back_path) as Texture2D) if not back_path.is_empty() and ResourceLoader.exists(back_path) else null

		preview_title.text = LocX.t(cd.title)
		preview_title.add_theme_color_override("font_color", cd.color.lightened(0.3))

		if cd.defense > 0:
				preview_stats.text = "⚔️ %d  |  ❤️ %d  |  💰 %dG" % [cd.attack, cd.defense, cd.price]
		elif cd.def_front > 0 or cd.def_top > 0 or cd.def_back > 0:
				preview_stats.text = "⚔️ %d  |  🛡️ %d/%d/%d  |  💰 %dG" % [cd.attack, cd.def_top, cd.def_front, cd.def_back, cd.price]
		else:
				preview_stats.text = "⚔️ %d  |  💰 %dG" % [cd.attack, cd.price]

		var traits_text := ""
		if not cd.card_traits.is_empty():
				traits_text = "\n"
				for trait_id in cd.card_traits:
						traits_text += "• " + LocX.trait_short(int(trait_id)) + "\n"
		preview_desc.text = LocX.t(cd.short_description) + ("\n" + LocX.t(cd.birthday) if not cd.birthday.is_empty() else "") + "\n\n" + LocX.t(cd.description) + traits_text

# ---------- ДЕЙСТВИЯ ----------
func _on_card_selected(data: CardData) -> void:
		_preview_show_combat_state = true
		_preview_mouse_normal_override = false
		editing_card = data
		var source_path := str(data.resource_path).strip_edges()
		var source_is_unified := CardDatabase.is_unified_card_path(source_path)
		var source_is_base_override := CardDatabase.is_base_card_override_path(source_path, data.database_id)
		# Built-in cards are generated in memory (empty resource_path) or loaded
		# from their dedicated base-override file. A real card resource must never
		# be misclassified as a built-in merely because its ID happens to match.
		var is_builtin_source := source_path.is_empty() or source_is_base_override
		editing_base_id = data.database_id if CardDatabase.is_base_card_id(data.database_id) and is_builtin_source and not source_is_unified else ""
		editing_custom_path = ""
		if not editing_base_id.is_empty():
				editing_custom_path = source_path if source_is_base_override else ""
		elif CardDatabase.is_deletable_card_path(source_path):
				editing_custom_path = source_path
		elif CardDatabase.is_editable_card_resource_path(source_path):
				# Keep any other resource-backed card editable without treating it as
				# disposable or as one of the built-in cards.
				editing_custom_path = source_path
		if editing_custom_path.is_empty() and data.database_id.begins_with("custom_"):
				var custom_card_prefix := Global.get_game_data_path("custom_cards") + "/"
				var guessed_path := custom_card_prefix + data.database_id.trim_prefix("custom_") + ".tres"
				if FileAccess.file_exists(guessed_path):
						editing_custom_path = guessed_path
		delete_button.visible = not editing_base_id.is_empty() or CardDatabase.is_deletable_card_path(editing_custom_path)
		form_title.text = LocX.t("card_editing")
		form_title.add_theme_color_override("font_color", Color.WHITE)

		inp_name.text = data.title
		inp_desc.text = data.description
		inp_short_desc.text = data.short_description
		inp_birthday.text = data.birthday
		rarity_option.select(clampi(data.rarity, 0, 2))
		_set_flag_picker(data.flag)
		spin_traits_offset_x.value = data.traits_offset_x
		spin_traits_offset_y.value = data.traits_offset_y
		spin_identity_offset_x.value = data.identity_offset_x
		spin_identity_offset_y.value = data.identity_offset_y
		spin_birthday_offset_x.value = data.birthday_offset_x
		spin_flag_offset_x.value = data.flag_offset_x
		chk_identity_bottom.button_pressed = data.identity_reverse_order or data.identity_position_bottom
		_update_identity_order_button_text(chk_identity_bottom)
		spin_atk.value = data.attack
		spin_hp.value = data.defense
		spin_cost.value = data.cost
		spin_price.value = data.price
		spin_def_top.value = data.def_top
		spin_def_front.value = data.def_front
		spin_def_back.value = data.def_back
		color_picker.color = data.color
		var main_color_swatch := color_picker.get_meta("color_swatch") as ColorRect
		if is_instance_valid(main_color_swatch):
				main_color_swatch.color = color_picker.color
		# v42: пикеры показывают цвета ВЫБРАННОЙ СХЕМЫ (схема карты или
		# схема из настроек) — не стандартные.
		_rebuild_scheme_options()
		_select_scheme_option(str(data.design_variant))
		_load_scheme_colors_into_pickers()
		# v52: схемы уровней 2/3.
		_rebuild_level_scheme_options()
		_select_level_scheme(2, str(data.level_2_design_variant))
		_select_level_scheme(3, str(data.level_3_design_variant))
		inp_image.text = data.image_path
		inp_death_image.text = data.death_image_path
		_fill_tier_fields(2, data)
		_fill_tier_fields(3, data)
		# v145: свои шрифты карты — в форму редактора (отзыв №11).
		_load_card_fonts_into_form(data)
		chk_enemy.button_pressed = data.defense > 0
		chk_team_special.button_pressed = data.is_team_special
		_update_tier_editor_enabled()

		for t_id in trait_checks:
				trait_checks[t_id].button_pressed = data.card_traits.has(t_id)
		# v33: восстановление НЕЗАВИСИМЫХ скрытых параметров карты.
		for hidden_trait in CardData.HIDDEN_PARAM_TRAITS:
				var loaded_check: Variant = _hidden_param_checkboxes.get(int(hidden_trait))
				if is_instance_valid(loaded_check):
						(loaded_check as CheckBox).button_pressed = data.card_traits.has(int(hidden_trait))

		_do_update_preview()

func _on_new_card() -> void:
		_preview_show_combat_state = true
		_preview_mouse_normal_override = false
		editing_card = null
		editing_base_id = ""
		editing_custom_path = ""
		delete_button.visible = false
		form_title.text = LocX.t("new_card_2")
		form_title.add_theme_color_override("font_color", Color.WHITE)

		inp_name.text = ""
		inp_desc.text = ""
		inp_short_desc.text = ""
		inp_birthday.text = ""
		rarity_option.select(0)
		_set_flag_picker("")
		spin_traits_offset_x.value = 0.0
		spin_traits_offset_y.value = 0.0
		spin_identity_offset_x.value = 0.0
		spin_identity_offset_y.value = 0.0
		spin_birthday_offset_x.value = 0.0
		spin_flag_offset_x.value = 0.0
		chk_identity_bottom.button_pressed = false
		_update_identity_order_button_text(chk_identity_bottom)
		spin_atk.value = 0
		spin_hp.value = 0
		spin_cost.value = 1
		spin_price.value = 5
		spin_def_top.value = 0
		spin_def_front.value = 0
		spin_def_back.value = 0
		color_picker.color = Color(0.5, 0.5, 0.6)
		var main_color_swatch := color_picker.get_meta("color_swatch") as ColorRect
		if is_instance_valid(main_color_swatch):
				main_color_swatch.color = color_picker.color
		_rebuild_scheme_options()
		_select_scheme_option("")
		# v42: даже у новой карты пикеры стартуют от ТЕКУЩЕЙ СХЕМЫ (не от
		# стандартных цветов) — цвета схемы сразу можно отредактировать
		# и сохранить как свою.
		_load_scheme_colors_into_pickers()
		inp_image.text = ""
		inp_death_image.text = ""
		_fill_tier_fields(2, null)
		_fill_tier_fields(3, null)
		chk_enemy.button_pressed = false
		chk_team_special.button_pressed = false
		_update_tier_editor_enabled()

		for t_id in trait_checks:
				trait_checks[t_id].button_pressed = false
		# v33: сброс независимых скрытых параметров и цветов оформления.
		for hidden_trait in CardData.HIDDEN_PARAM_TRAITS:
				var reset_check: Variant = _hidden_param_checkboxes.get(int(hidden_trait))
				if is_instance_valid(reset_check):
						(reset_check as CheckBox).button_pressed = false
		# v145: новая карта — секция шрифтов из общих настроек (отзыв №11).
		_load_card_fonts_into_form(null)
		_do_update_preview()

func _gather_visual_theme_colors() -> Dictionary:
		# v32: собранные цвета редактора оформления — в card.visual_theme.
		var theme_colors: Dictionary = {}
		for theme_key in visual_color_pickers.keys():
				var picker := visual_color_pickers[theme_key] as ColorPickerButton
				if is_instance_valid(picker):
						theme_colors[str(theme_key)] = picker.color
		return theme_colors

func _rebuild_scheme_options() -> void:
		# v42: пересобрать список схем: встроенные + сохранённые игроком.
		if not is_instance_valid(_scheme_option):
				return
		_scheme_option.clear()
		_scheme_option.add_item(LocX.t("kak_v_nastroykah"), 0)
		_scheme_option.set_item_metadata(0, "")
		for variant_id in UiStyleScript.card_design_variant_order():
				var variant: Dictionary = UiStyleScript.get_card_design_variant(variant_id)
				_scheme_option.add_item(LocX.t(str(variant.get("name", variant_id))), int(_scheme_option.item_count))
				_scheme_option.set_item_metadata(_scheme_option.item_count - 1, str(variant_id))

func _load_scheme_colors_into_pickers() -> void:
		# v42: пикеры показывают цвета ВЫБРАННОЙ схемы (схемы карты или
		# схемы из настроек), а НЕ стандартные: «если выбрана цветовая схема
		# и при захождении в редактор цвета — остаются цвета, которые есть
		# на данный момент, для редактирования, а не скидываются до стандартных».
		var effective_id := _selected_scheme_id()
		if effective_id.is_empty():
				effective_id = Global.get_card_design_variant()
		var variant: Dictionary = UiStyleScript.get_card_design_variant(effective_id)
		for theme_key in visual_color_pickers.keys():
				var picker := visual_color_pickers[theme_key] as ColorPickerButton
				if not is_instance_valid(picker):
						continue
				var loaded_value: Variant = variant.get(str(theme_key))
				var loaded_color: Color = loaded_value if loaded_value is Color else (picker.get_meta("default_color", Color.WHITE) as Color)
				picker.color = loaded_color
				var loaded_swatch := picker.get_meta("color_swatch") as ColorRect
				if is_instance_valid(loaded_swatch):
						loaded_swatch.color = loaded_color
		_update_scheme_draft()

func _update_scheme_draft() -> void:
		# v42: пикеры = живой черновик схемы (идентификатор «__draft» в UiStyle).
		UiStyleScript.set_draft_scheme(_gather_visual_theme_colors())

func _save_scheme_as_custom() -> void:
		# v42: сохранить пикеры как НОВУЮ схему (имя из поля, пусто — «МОЯ СХЕМА»).
		# v56: выбрана СТАНДАРТНАЯ схема и имя ПУСТОЕ — «СОХРАНИТЬ» перезаписывает
		# саму эту схему (автосохранение правки, без ввода имени). Выбрана своя
		# схема — обновляется она. Имя задано — создаётся новая схема.
		var scheme_name := _scheme_name_input.text.strip_edges() if is_instance_valid(_scheme_name_input) else ""
		var selected := _selected_scheme_id()
		if scheme_name.is_empty() and not selected.is_empty() and not selected.begins_with("custom_"):
				Global.set_builtin_scheme_override(selected, _gather_visual_theme_colors())
				_select_scheme_option(selected)
				if is_instance_valid(_scheme_tools_status):
						_scheme_tools_status.text = LocX.t("standartnaya_shema_obnovlena_s") % str(UiStyleScript.get_card_design_variant(selected).get("name", selected))
				AudioManager.play_sfx("upgrade")
				_do_update_preview()
				return
		if scheme_name.is_empty() and selected.begins_with("custom_"):
				var custom_name := str(UiStyleScript.get_card_design_variant(selected).get("name", ""))
				Global.save_custom_card_scheme(selected, custom_name, _gather_visual_theme_colors())
				_rebuild_scheme_options()
				_select_scheme_option(selected)
				if is_instance_valid(_scheme_tools_status):
						_scheme_tools_status.text = LocX.t("shema_obnovlena_s") % custom_name
				AudioManager.play_sfx("upgrade")
				_do_update_preview()
				return
		if scheme_name.is_empty():
				scheme_name = LocX.t("moya_shema")
		var saved_id := Global.save_custom_card_scheme("", scheme_name, _gather_visual_theme_colors())
		_rebuild_scheme_options()
		_select_scheme_option(saved_id)
		if is_instance_valid(_scheme_tools_status):
				_scheme_tools_status.text = LocX.t("shema_sohranena_s") % str(UiStyleScript.get_card_design_variant(saved_id).get("name", saved_id))
		AudioManager.play_sfx("upgrade")
		_do_update_preview()

func _update_selected_custom_scheme() -> void:
		# v42: перезаписать ВЫБРАННУЮ СВОЮ схему цветами пикеров.
		# v56: «ОБНОВИТЬ СХЕМУ» работает и для СТАНДАРТНЫХ схем — перезаписывает
		# их правку (builtin override, переживает перезапуск).
		var selected := _selected_scheme_id()
		if selected.is_empty():
				if is_instance_valid(_scheme_tools_status):
						_scheme_tools_status.text = LocX.t("vyberite_shemu_v_spiske_vyshe")
				return
		if selected.begins_with("custom_"):
				var scheme_name := str(UiStyleScript.get_card_design_variant(selected).get("name", ""))
				Global.save_custom_card_scheme(selected, scheme_name, _gather_visual_theme_colors())
				if is_instance_valid(_scheme_tools_status):
						_scheme_tools_status.text = LocX.t("shema_obnovlena")
		else:
				Global.set_builtin_scheme_override(selected, _gather_visual_theme_colors())
				if is_instance_valid(_scheme_tools_status):
						_scheme_tools_status.text = LocX.t("standartnaya_shema_obnovlena_s") % str(UiStyleScript.get_card_design_variant(selected).get("name", selected))
		_rebuild_scheme_options()
		_select_scheme_option(selected)
		AudioManager.play_sfx("upgrade")
		_do_update_preview()

func _delete_selected_custom_scheme() -> void:
		# v42: удалить ВЫБРАННУЮ СВОЮ схему. v56: для СТАНДАРТНОЙ схемы кнопка
		# «УДАЛИТЬ СХЕМУ» снимает её правку — возвращаются заводские цвета.
		var selected := _selected_scheme_id()
		if selected.is_empty():
				if is_instance_valid(_scheme_tools_status):
						_scheme_tools_status.text = LocX.t("vyberite_shemu_v_spiske_vyshe")
				return
		if selected.begins_with("custom_"):
				Global.delete_custom_card_scheme(selected)
				_rebuild_scheme_options()
				_select_scheme_option("")
				_load_scheme_colors_into_pickers()
				if is_instance_valid(_scheme_tools_status):
						_scheme_tools_status.text = LocX.t("shema_udalena")
		else:
				Global.clear_builtin_scheme_override(selected)
				_load_scheme_colors_into_pickers()
				if is_instance_valid(_scheme_tools_status):
						_scheme_tools_status.text = LocX.t("pravka_standartnoy_shemy_sbroshena")
		_do_update_preview()


func _selected_scheme_id() -> String:
		# v31: идентификатор выбранной у карты цветовой схемы ("" — из настроек).
		if not is_instance_valid(_scheme_option):
				return ""
		return str(_scheme_option.get_selected_metadata())

func _select_scheme_option(variant_id: String) -> void:
		if not is_instance_valid(_scheme_option):
				return
		var wanted := str(variant_id).strip_edges()
		for item_index in range(_scheme_option.item_count):
				if str(_scheme_option.get_item_metadata(item_index)) == wanted:
						_scheme_option.select(item_index)
						return
		_scheme_option.select(0)

func _save_identity_layout_to_card(card: CardData) -> void:
		if card == null:
				return
		card.identity_reverse_order = is_instance_valid(chk_identity_bottom) and chk_identity_bottom.button_pressed
		card.identity_position_bottom = false
		card.identity_offset_x = float(spin_identity_offset_x.value) if is_instance_valid(spin_identity_offset_x) else 0.0
		card.identity_offset_y = float(spin_identity_offset_y.value) if is_instance_valid(spin_identity_offset_y) else 0.0
		card.birthday_offset_x = float(spin_birthday_offset_x.value) if is_instance_valid(spin_birthday_offset_x) else 0.0
		card.flag_offset_x = float(spin_flag_offset_x.value) if is_instance_valid(spin_flag_offset_x) else 0.0

func _on_save() -> void:
		var card: CardData = editing_card if editing_card != null else CardData.new()
		card.title = inp_name.text.strip_edges()
		if card.title.is_empty():
				_show_toast(LocX.t("enter_the_card_title"), Color(0.75, 0.75, 0.75))
				return

		card.description = inp_desc.text.strip_edges()
		card.short_description = inp_short_desc.text.strip_edges()
		card.birthday = inp_birthday.text.strip_edges()
		card.flag = _selected_flag_value()
		card.rarity = rarity_option.selected if is_instance_valid(rarity_option) else 0
		# v145: СВОИ ШРИФТЫ КАРТЫ (отзыв №11): шрифт/размер/жирность для названия,
		# перков и даты — сохраняются в карту и перекрывают общие настройки,
		# пока включена галочка «Свои шрифты» (см. _build_card_fonts_section).
		card.typography_override_enabled = is_instance_valid(_fonts_enabled_check) and _fonts_enabled_check.button_pressed
		card.typography_overrides = _card_fonts_from_controls()
		card.traits_offset_x = spin_traits_offset_x.value
		card.traits_offset_y = spin_traits_offset_y.value
		card.traits_position_bottom = false
		_save_identity_layout_to_card(card)
		card.attack = int(spin_atk.value)
		card.defense = int(spin_hp.value)
		card.is_team_special = is_instance_valid(chk_team_special) and chk_team_special.button_pressed
		card.cost = int(spin_cost.value)
		card.price = int(spin_price.value)
		card.def_top = int(spin_def_top.value)
		card.def_front = int(spin_def_front.value)
		card.def_back = int(spin_def_back.value)
		card.color = color_picker.color
		# v42: карта рисуется ВЫБРАННОЙ СХЕМОЙ; персональные цвета редактора
		# больше не сохраняются и не перекрывают оформление карт.
		card.custom_colors_enabled = false
		card.visual_theme = {}
		card.metallic_mode = 1
		# v31: своя цветовая схема карты.
		card.design_variant = _selected_scheme_id()
		# v52: схемы уровней 2/3 сохраняются в карту.
		card.level_2_design_variant = _level_scheme_id(2)
		card.level_3_design_variant = _level_scheme_id(3)
		card.image_path = inp_image.text.strip_edges()
		card.death_image_path = inp_death_image.text.strip_edges()
		var level_2_xp := int((tier_fields[2]["xp"] as SpinBox).value)
		var level_3_xp := int((tier_fields[3]["xp"] as SpinBox).value)
		if level_3_xp <= level_2_xp:
				level_3_xp = level_2_xp + 1
				(tier_fields[3]["xp"] as SpinBox).value = level_3_xp
		_write_tier_fields(2, card)
		_write_tier_fields(3, card)
		_save_identity_layout_to_card(card)
		if is_instance_valid(card_back_image_edit):
				Global.card_visual_styles["card_back_image"] = card_back_image_edit.text.strip_edges()
				Global.save_card_visual_styles()
		card.card_traits.clear()
		for trait_id in trait_checks:
				if trait_checks[trait_id].button_pressed:
						card.card_traits.append(trait_id)
		# v33: скрытые параметры — НЕЗАВИСИМЫЕ галочки (любые сочетания).
		for hidden_trait in CardData.HIDDEN_PARAM_TRAITS:
				var save_check: Variant = _hidden_param_checkboxes.get(int(hidden_trait))
				var wanted_write: bool = is_instance_valid(save_check) and (save_check as CheckBox).button_pressed
				if wanted_write and not card.card_traits.has(int(hidden_trait)):
						card.card_traits.append(int(hidden_trait))
				elif not wanted_write and card.card_traits.has(int(hidden_trait)):
						card.card_traits.erase(int(hidden_trait))

		# All cards, including those that originally shipped with the game, are
		# saved through the same GameData/Cards path. Their stable database_id is
		# retained, so decks, teams and progression continue to refer to the card.
		if not editing_base_id.is_empty():
				card.database_id = editing_base_id
		var previous_path := editing_custom_path
		var save_result: Dictionary = CardDatabase.save_card_to_unified_folder(card, previous_path)
		var save_error := int(save_result.get("error", FAILED))
		var save_path := str(save_result.get("path", ""))
		if save_error == OK:
				editing_card = card
				editing_custom_path = save_path
				editing_base_id = ""
				delete_button.visible = true
				# Rebuild both catalogues from the common storage to avoid stale or
				# duplicated thumbnails after changing a built-in card's source.
				call_deferred("_refresh_cards_grid")
				_show_toast(LocX.t("card_saved") + card.title, Color.WHITE)
		else:
				_show_toast(LocX.t("save_error") + error_string(save_error), Color(0.75, 0.75, 0.75))

		# New cards are appended at the end in the current editor session.
		# The next editor opening loads and alphabetically sorts the catalogue.


func _confirm_delete() -> void:
		if editing_card == null or editing_card.database_id.strip_edges().is_empty():
				return
		delete_confirmation.dialog_text = LocX.t("delete_the_selected_card_this_cannot_be_undone_from_the_editor")
		delete_confirmation.popup_centered()

func _delete_selected_card() -> void:
		if editing_card == null:
				return
		var remove_error := CardDatabase.delete_card_by_id(editing_card.database_id, editing_custom_path)
		if remove_error != OK:
				_show_toast(LocX.t("delete_error") + error_string(remove_error), Color(0.75, 0.75, 0.75))
				return

		_refresh_cards_grid()
		_on_new_card()
		_show_toast(LocX.t("card_deleted"), Color.WHITE)

func _on_image_pick() -> void:
		_open_image_dialog(inp_image)

func _open_image_dialog(target: LineEdit) -> void:
		var dialog := FileDialog.new()
		dialog.file_mode = FileDialog.FILE_MODE_OPEN_FILE
		dialog.access = FileDialog.ACCESS_RESOURCES
		dialog.add_filter("*.png, *.jpg, *.jpeg, *.webp", LocX.t("images"))
		dialog.size = Vector2i(700, 500)
		dialog.file_selected.connect(func(path: String):
				target.text = path
				_update_preview()
				dialog.queue_free()
		)
		dialog.canceled.connect(func(): dialog.queue_free())
		add_child(dialog)
		dialog.popup_centered()

func _show_toast(text: String, color: Color) -> void:
		var lbl = Label.new()
		lbl.text = text
		lbl.add_theme_font_size_override("font_size", 17)
		lbl.add_theme_color_override("font_color", color)
		lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		lbl.add_theme_constant_override("outline_size", 3)
		lbl.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
		lbl.offset_left = -200; lbl.offset_right = 200
		lbl.offset_top = -90; lbl.offset_bottom = -60
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		add_child(lbl)
		var tw = create_tween()
		tw.tween_interval(1.5)
		tw.tween_property(lbl, "modulate:a", 0.0, 0.5)
		tw.finished.connect(func(): lbl.queue_free())

# Совместимость с вызовом из CardLibrary
func setup_for_edit(data: CardData) -> void:
		_on_card_selected(data)


func _input(event: InputEvent) -> void:
		if not (event is InputEventMouseButton):
				return
		var mouse_event := event as InputEventMouseButton
		if mouse_event.button_index != MOUSE_BUTTON_RIGHT:
				return
		if mouse_event.pressed:
				var mouse_position := get_global_mouse_position()
				var over_preview := false
				for host in preview_tier_hosts:
						if is_instance_valid(host) and host.get_global_rect().has_point(mouse_position):
								over_preview = true
								break
				if not over_preview:
						return
				_preview_mouse_normal_override = true
		else:
				if not _preview_mouse_normal_override:
						return
				_preview_mouse_normal_override = false
		_do_update_preview()
		get_viewport().set_input_as_handled()


func _unhandled_key_input(event: InputEvent) -> void:
		if not (event is InputEventKey):
				return
		var key_event := event as InputEventKey
		if not key_event.pressed or key_event.echo:
				return
		if key_event.keycode == KEY_ESCAPE:
				queue_free()
		elif key_event.keycode == KEY_ALT:
				_preview_show_combat_state = not _preview_show_combat_state
				_preview_mouse_normal_override = false
				_do_update_preview()
# --- v52: СХЕМЫ УРОВНЕЙ КАРТЫ (2/3) --------------------------------------------

var _level_scheme_options: Dictionary = {}

func _rebuild_level_scheme_options() -> void:
		# Пересобрать списки схем уровней (встроенные + сохранённые игроком).
		for level_value in _level_scheme_options.keys():
				var option: OptionButton = _level_scheme_options[level_value]
				if not is_instance_valid(option):
								continue
				option.clear()
				option.add_item(LocX.t("same_as_base_scheme"), 0)
				option.set_item_metadata(0, "")
				for variant_id in UiStyleScript.card_design_variant_order():
								var variant: Dictionary = UiStyleScript.get_card_design_variant(variant_id)
								option.add_item(LocX.t(str(variant.get("name", variant_id))), int(option.item_count))
								option.set_item_metadata(int(option.item_count) - 1, str(variant_id))

func _select_level_scheme(level: int, variant_id: String) -> void:
		if not _level_scheme_options.has(level):
				return
		var option: OptionButton = _level_scheme_options[level]
		if not is_instance_valid(option):
				return
		var wanted := str(variant_id).strip_edges()
		for item_index in option.item_count:
				if str(option.get_item_metadata(item_index)) == wanted:
								option.select(item_index)
								return
		option.select(0)

func _level_scheme_id(level: int) -> String:
		# Идентификатор схемы уровня ("" — как у базовой схемы карты).
		if not _level_scheme_options.has(level):
				return ""
		var option: OptionButton = _level_scheme_options[level]
		if not is_instance_valid(option) or option.selected <= 0:
				return ""
		return str(option.get_item_metadata(option.selected))
