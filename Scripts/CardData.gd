# v73: аудит — удалены мёртвые is_hidden_param_trait и get_level_threshold.
# v52: своя цветовая схема для КАЖДОГО уровня карты (редактор) + вернулся перк HEAL_AS_FLANK в селекторы редактора.
class_name CardData
extends Resource

# All tier values are editable from CardEditor. A negative stat means "inherit
# the value from the previous tier" so old cards remain backward compatible.
enum CardTrait {
	DOUBLE_ATTACK, TRIPLE_ATTACK, PENTA_ATTACK, AUTO_TARGET, RAMPING_DAMAGE,
	HAS_BACK_DEFENSE, HEAL_AS_FLANK, BUSHES, BLOCK_2, BLOCK_3, STAN_ALL, HARDCORE, TEAM_PLAYER, RAISED_DEFENSE, MONSTER, BOOBY_TRAPS,
	# v29: WET — обычный перк «Мокрая» (авто-щит передней защиты каждый ход).
	# v32: MILF, TEEN, CURVY, PETITE — НЕ перки и НЕ дают боевых эффектов.
	# Это невидимые параметры карты: задаются в редакторе карт рядом с
	# чекбоксом «Особая карта команды» и используются там же, где
	# определяется особая карта команды или карта противника.
	WET, MILF, TEEN, CURVY, PETITE,
	# v163: «ЛЕЧЕНИЕ ВСЕХ ЗАЩИТ» — перк РЕДАКТОРА КАРТ: лечение карты
	# восстанавливает ВСЕ защиты союзника, каждая зона получает 75% от
	# обычного лечения одной защиты. Добавлен В КОНЦЕ enum: значения
	# трейтов хранятся в .tres как int, порядок старых не менялся.
	HEAL_ALL_ZONES
}

# v32: скрытые параметры карт (без боевых эффектов, не видны на карте).
const HIDDEN_PARAM_TRAITS: Array[int] = [
	int(CardTrait.MILF), int(CardTrait.TEEN), int(CardTrait.CURVY), int(CardTrait.PETITE),
]


@export_group("Card")
@export var database_id: String = ""
@export var title: String = "Название"
@export var description: String = "Описание" # Полное описание для коллекции и просмотра ПКМ
@export var short_description: String = "" # Краткая строка по центру карты
@export var birthday: String = "" # Дата рождения/дополнительная подпись справа
@export var flag: String = "" # ISO-код флага; старые значения-эмодзи тоже поддерживаются
# Legacy field kept so existing .tres card resources remain loadable.
# Perk placement is now controlled by a shared X/Y offset instead.
@export var traits_position_bottom: bool = false
@export var traits_offset_x: float = 0.0
@export var traits_offset_y: float = 0.0
@export var identity_position_bottom: bool = false # Legacy compatibility; true maps to reverse identity order.
@export var identity_reverse_order: bool = false # false: name-date-flag; true: flag-date-name.
@export var identity_offset_x: float = 0.0 # Горизонтальное смещение имени
@export var identity_offset_y: float = 0.0 # Вертикальное смещение блока имени, даты и флага
@export var birthday_offset_x: float = 0.0 # Отдельное горизонтальное смещение даты
@export var flag_offset_x: float = 0.0 # Отдельное горизонтальное смещение флага
@export var attack: int = 0
@export var defense: int = 0
@export var def_front: int = 0
@export var def_top: int = 0
@export var def_back: int = 0
@export var cost: int = 0
@export var price: int = 0
@export var color: Color = Color.WHITE
@export var image_path: String = ""
@export var death_image_path: String = ""
@export var card_traits: Array = []
@export var is_team_special: bool = false # Карта доступна только для призыва командами
@export_storage var hidden_tier: int = 0 # Устаревшее поле, сохранено только для совместимости со старыми .tres
@export_enum("Обычная", "Редкая", "Легендарная") var rarity: int = 0 # Редкость для экономики, паков и крафта
# Устаревшее поле: отдельная отметка «продается в магазине» больше не нужна —
# в магазине продаются все обычные (не командные, не вражеские) карты. Поле
# оставлено только для совместимости со старыми .tres файлами.
@export var shop_available: bool = false
@export_group("Typography Override")
@export var typography_override_enabled: bool = false
@export var typography_overrides: Dictionary = {}
@export_group("Visual Theme")
@export var visual_theme: Dictionary = {}
# v40: КАСТОМНЫЕ ЦВЕТА — включатель индивидуальной палитры оформления.
# Выключено — карта рисуется стандартными цветами или цветами своей схемы
# (visual_theme при этом игнорируется). По умолчанию ВКЛЮЧЕНО, чтобы карты,
# сохранённые прежними версиями редактора, не потеряли настроенные цвета;
# редактор карт сам выключает переключатель, когда сохранённая палитра
# совпадает со стандартной, и включает его у старых карт с изменёнными цветами.
@export var custom_colors_enabled: bool = true
# v40: металлический блик панелей карты (переключается в редакторе карт
# рядом с выбором цветов): 0 = АВТО (цветные схемы с металлом, строго
# ч/б темы — плоские), 1 = ВКЛЮЧЁН (металл всегда), 2 = ВЫКЛЮЧЕН (всегда плоско).
@export_enum("Auto", "On", "Off") var metallic_mode: int = 0

@export_group("Progression")
@export_range(0, 100000, 1) var xp_to_level_2: int = 0 # 0 = общая настройка игры
@export_range(0, 200000, 1) var xp_to_level_3: int = 0 # 0 = общая настройка игры

@export_group("Level 2")
@export var level_2_image_path: String = ""
@export var level_2_death_image_path: String = ""
@export var level_2_attack: int = -1
@export var level_2_defense: int = -1
@export var level_2_def_front: int = -1
@export var level_2_def_top: int = -1
@export var level_2_def_back: int = -1
@export var level_2_card_traits: Array = []
@export var level_2_traits_override: bool = false
@export var level_2_identity_layout_override: bool = false
@export var level_2_identity_position_bottom: bool = false # Legacy compatibility.
@export var level_2_identity_reverse_order: bool = false
@export var level_2_identity_offset_x: float = 0.0
@export var level_2_identity_offset_y: float = 0.0
@export var level_2_birthday_offset_x: float = 0.0
@export var level_2_flag_offset_x: float = 0.0
@export var level_2_visual_theme_override: bool = false
@export var level_2_visual_theme: Dictionary = {}
@export var level_2_color_override: bool = false
@export var level_2_color: Color = Color.WHITE

@export_group("Level 3")
@export var level_3_image_path: String = ""
@export var level_3_death_image_path: String = ""
@export var level_3_attack: int = -1
@export var level_3_defense: int = -1
@export var level_3_def_front: int = -1
@export var level_3_def_top: int = -1
@export var level_3_def_back: int = -1

# v31: СВОЯ цветовая схема карты (идентификатор из
# UiStyle.CARD_DESIGN_VARIANT_ORDER). Пусто — схема берётся из настроек.
@export var design_variant: String = ""
# v52: схема ДЛЯ УРОВНЯ карты (2/3): если задана, карта этого уровня
# оформляется ею (персональная схема кабинета имеет приоритет).
@export var level_2_design_variant: String = ""
@export var level_3_design_variant: String = ""
@export var level_3_card_traits: Array = []
@export var level_3_traits_override: bool = false
@export var level_3_identity_layout_override: bool = false
@export var level_3_identity_position_bottom: bool = false # Legacy compatibility.
@export var level_3_identity_reverse_order: bool = false
@export var level_3_identity_offset_x: float = 0.0
@export var level_3_identity_offset_y: float = 0.0
@export var level_3_birthday_offset_x: float = 0.0
@export var level_3_flag_offset_x: float = 0.0
@export var level_3_visual_theme_override: bool = false
@export var level_3_visual_theme: Dictionary = {}
@export var level_3_color_override: bool = false
@export var level_3_color: Color = Color.WHITE

@export_group("Custom Sounds")
@export var custom_attack_sound: String = ""
@export var custom_hit_sound: String = ""
@export var custom_death_sound: String = ""
@export var custom_play_sound: String = ""
@export var custom_select_sound: String = ""

func get_progress_key() -> String:
	if not database_id.strip_edges().is_empty():
		return "base:" + database_id
	if not resource_path.is_empty():
		return "resource:" + resource_path
	return "title:" + title.strip_edges().to_lower()


func get_level_data(level: int) -> Dictionary:
	var result: Dictionary = {
		"attack": attack,
		"defense": defense,
		"def_front": def_front,
		"def_top": def_top,
		"def_back": def_back,
		"card_traits": card_traits.duplicate(true),
		"image_path": image_path,
		"death_image_path": death_image_path,
		"identity_reverse_order": identity_reverse_order or identity_position_bottom,
		"identity_offset_x": identity_offset_x,
		"identity_offset_y": identity_offset_y,
		"birthday_offset_x": birthday_offset_x,
		"flag_offset_x": flag_offset_x,
		"visual_theme": visual_theme.duplicate(true),
		"color": color
	}
	if level >= 2:
		_apply_tier_to_result(result, "level_2_")
	if level >= 3:
		_apply_tier_to_result(result, "level_3_")
	return result

func _apply_tier_to_result(result: Dictionary, prefix: String) -> void:
	for stat_name in ["attack", "defense", "def_front", "def_top", "def_back"]:
		# Player cards use directional defenses, not enemy HP. Prevent a tier
		# edit from changing a player unit into an enemy-class card at runtime.
		if stat_name == "defense" and defense <= 0:
			continue
		var tier_value: int = int(get(prefix + stat_name))
		if tier_value >= 0:
			result[stat_name] = tier_value

	var tier_image: String = str(get(prefix + "image_path"))
	if not tier_image.is_empty():
		result["image_path"] = tier_image
	var tier_death_image: String = str(get(prefix + "death_image_path"))
	if not tier_death_image.is_empty():
		result["death_image_path"] = tier_death_image

	if bool(get(prefix + "traits_override")):
		var tier_traits: Array = get(prefix + "card_traits")
		result["card_traits"] = tier_traits.duplicate(true)

	if bool(get(prefix + "identity_layout_override")):
		result["identity_reverse_order"] = bool(get(prefix + "identity_reverse_order")) or bool(get(prefix + "identity_position_bottom"))
		result["identity_offset_x"] = float(get(prefix + "identity_offset_x"))
		result["identity_offset_y"] = float(get(prefix + "identity_offset_y"))
		result["birthday_offset_x"] = float(get(prefix + "birthday_offset_x"))
		result["flag_offset_x"] = float(get(prefix + "flag_offset_x"))

	if bool(get(prefix + "visual_theme_override")):
		var tier_theme: Dictionary = get(prefix + "visual_theme")
		var merged_theme: Dictionary = result.get("visual_theme", {}).duplicate(true)
		merged_theme.merge(tier_theme, true)
		result["visual_theme"] = merged_theme
	if bool(get(prefix + "color_override")):
		result["color"] = get(prefix + "color")

static func get_trait_info(t_id: int) -> String:
	var key := ""
	match t_id:
		CardTrait.DOUBLE_ATTACK: key = "TRAIT_DOUBLE_ATTACK"
		CardTrait.TRIPLE_ATTACK: key = "TRAIT_TRIPLE_ATTACK"
		CardTrait.PENTA_ATTACK: key = "TRAIT_PENTA_ATTACK"
		CardTrait.AUTO_TARGET: key = "TRAIT_AUTO_TARGET"
		CardTrait.RAMPING_DAMAGE: key = "TRAIT_RAMPING_DAMAGE"
		CardTrait.HAS_BACK_DEFENSE: key = "TRAIT_HAS_BACK_DEFENSE"
		CardTrait.HEAL_AS_FLANK: key = "TRAIT_HEAL_AS_FLANK"
		CardTrait.BUSHES: key = "TRAIT_BUSHES"
		CardTrait.BLOCK_2: key = "TRAIT_BLOCK_2"
		CardTrait.BLOCK_3: key = "TRAIT_BLOCK_3"
		CardTrait.STAN_ALL: key = "TRAIT_STAN_ALL"
		CardTrait.HARDCORE: key = "TRAIT_HARDCORE"
		CardTrait.TEAM_PLAYER: key = "TRAIT_TEAM_PLAYER"
		CardTrait.RAISED_DEFENSE: key = "TRAIT_RAISED_DEFENSE"
		CardTrait.MONSTER: key = "TRAIT_MONSTER"
		CardTrait.BOOBY_TRAPS: key = "TRAIT_BOOBY_TRAPS"
		CardTrait.WET: key = "TRAIT_WET"
		CardTrait.MILF: key = "TRAIT_MILF"
		CardTrait.TEEN: key = "TRAIT_TEEN"
		CardTrait.CURVY: key = "TRAIT_CURVY"
		CardTrait.PETITE: key = "TRAIT_PETITE"
		CardTrait.HEAL_ALL_ZONES: key = "TRAIT_HEAL_ALL_ZONES"
	return Loc.get_text(key)

static func get_trait_short(t_id: int) -> String:
	var key := ""
	match t_id:
		CardTrait.DOUBLE_ATTACK: key = "TRAIT_SHORT_DOUBLE_ATTACK"
		CardTrait.TRIPLE_ATTACK: key = "TRAIT_SHORT_TRIPLE_ATTACK"
		CardTrait.PENTA_ATTACK: key = "TRAIT_SHORT_PENTA_ATTACK"
		CardTrait.AUTO_TARGET: key = "TRAIT_SHORT_AUTO_TARGET"
		CardTrait.RAMPING_DAMAGE: key = "TRAIT_SHORT_RAMPING_DAMAGE"
		CardTrait.HAS_BACK_DEFENSE: key = "TRAIT_SHORT_HAS_BACK_DEFENSE"
		CardTrait.HEAL_AS_FLANK: key = "TRAIT_SHORT_HEAL_AS_FLANK"
		CardTrait.BUSHES: key = "TRAIT_SHORT_BUSHES"
		CardTrait.BLOCK_2: key = "TRAIT_SHORT_BLOCK_2"
		CardTrait.BLOCK_3: key = "TRAIT_SHORT_BLOCK_3"
		CardTrait.STAN_ALL: key = "TRAIT_SHORT_STAN_ALL"
		CardTrait.HARDCORE: key = "TRAIT_SHORT_HARDCORE"
		CardTrait.TEAM_PLAYER: key = "TRAIT_SHORT_TEAM_PLAYER"
		CardTrait.RAISED_DEFENSE: key = "TRAIT_SHORT_RAISED_DEFENSE"
		CardTrait.MONSTER: key = "TRAIT_SHORT_MONSTER"
		CardTrait.BOOBY_TRAPS: key = "TRAIT_SHORT_BOOBY_TRAPS"
		CardTrait.WET: key = "TRAIT_SHORT_WET"
		CardTrait.MILF: key = "TRAIT_SHORT_MILF"
		CardTrait.TEEN: key = "TRAIT_SHORT_TEEN"
		CardTrait.CURVY: key = "TRAIT_SHORT_CURVY"
		CardTrait.PETITE: key = "TRAIT_SHORT_PETITE"
		CardTrait.HEAL_ALL_ZONES: key = "TRAIT_SHORT_HEAL_ALL_ZONES"
	return Loc.get_text(key)
