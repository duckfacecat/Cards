# v180: ПРОИЗВОДИТЕЛЬНОСТЬ (аудит): 1) КЭШ STAT-ВЫЗОВОВ ПАПОК (TTL 3 с) — get_card_cover_directory и _list_cover_images на КАЖДЫЙ вызов заново спрашивали у диска «существует ли папка» и «её mtime» (DirAccess.open с v69 уже нет, но по 2 stat на вызов остались; поиск картинок атаки — до 30 обращений, 0,29 мс); 2) load_cover_texture — mtime файла через кэш v147 (минус 2 stat на каждый запрос текстуры); 3) ФОНОВЫЙ ПРОГРЕВ КАРТИНОК АТАК (prime_attack_images_warmup) — картинка атаки расшифровывалась синхронно НА ГЛАВНОМ ПОТОКЕ В МОМЕНТ УДАРА, теперь греется фоновым потоком с старта боя.
# v149: НОВЫЙ ХЕЛПЕР texture_with_mipmaps_always — МИПМАПЫ БЕЗ ПОРОГА 512/768 (отзыв №3: «для модификаторов тоже мипмапы нужны»): значки модификаторов ~256px показываются в 30-128px — порог v146 их пропускал, а уменьшение «звенело». Используется значками модификаторов (кабинет, магазин, награды боя). Логика — как у texture_with_mipmaps.
# v146: (отзыв №6) МИПМАПЫ для крупных обложек в ОБОИХ местах создания текстур (прямой кэш load_cover_texture и фоновый прогрев poll_collection_cover_warmup): шире 512 / выше 768 — плавное уменьшение до размера карты, текст на фоне не «слишком резкий».
# v83: СКРЫТИЕ КАРТИНОК КАРТ — статический флаг card_art_hidden (синхронизируется из Global): load_cover_texture возвращает SVG-заглушку вместо обложки (кроме рубашки карты, паков и картинок атак — им передан hide_allowed=false).
# v73: аудит — удалены 9 мёртвых функций (async API, base overrides, get_card_by_title).
# v72: в запасном рекурсивном поиске картинок атаки разрешены только папки текущего набора защит — обложка другой защиты больше не подставляется, карта не вращается и не переключает обложки.
# v71: папка horizontal картинок атак разделена на подпапки left/right — направление поворота: front → вправо, back → влево, прочие — по стороне атакующего; картинки берутся из подпапки фактического направления; картинки прямо в horizontal считаются поворотом вправо;
# v69: 1) кэш листингов папок обложек и кэш найденных папок карт (валидация по mtime папки) — тысячи открытий DirAccess на каждую синхронизацию кабинета убраны; 2) мост кэшей расшифровки: get_warmup_cover_texture/store_cover_texture_shared — фоновый прогрев v68 теперь реально используется плитками.
# v67: ПОЧЕМУ КАРТИНКИ АТАК/ОБЛОЖКИ «НЕ ПЕРЕКЛЮЧАЛИСЬ» — НАЙДЕНО И ИСПРАВЛЕНО: 1) кэш обложек не следил за mtime — картинка, заменённая под тем же именем, отдавалась СТАРАЯ до перезапуска; 2) у копий каталога (Card.setup дублирует данные) resource_path ПУСТ, а папки по названию без учёта регистра и без фолбэка id-без-префикса находились не всегда; 3) ПАПКИ КОМАНД assets/Pics/Cards/Teams/<Команда>/<Участник>/{1,2,3 + attacks/...} — создаются при запуске для всех команд (ничего не удаляется), арт участника команды имеет ПРИОРИТЕТ над папкой карты;
# v66: КАРТИНКИ ВИДНЫ И В ЭКСПОРТЕ: папки обложек/атак читаются И С ДИСКА рядом с exe, И из res:// (раньше в экспортированной сборке res:// лежал в PCK — тестовые картинки и замённые обложки НЕ ВИДНЕСЬ, переименование папок не работало); обложки/атаки расшифровываются ОДИН РАЗ и кэшируются (главная причина «зависаний» кабинета и перерисовок);
# v65: ПАПКИ АТАК ПО-АНГЛИЙСКИ: assets/Pics/Cards/<Карта>/attacks/<top|front|back|top+front|back+front|top+back|all>/<vertical|horizontal> + папки ДЕЙСТВИЙ raised_defense (поднятая защита), traps (ловушки), flank_heal (тыловое лечение); при первом запуске русские имена (атаки/верхняя/задняя/передняя/вертикальная...) и старые имена с подчёркиваниями (top_front/back_front/top_back) переименовываются автоматически (_rename_attack_folders_to_english), содержимое старой общей assets/Pics/Attacks/<Карта> ДОЛИВАЕТСЯ в новую папку по файлам (_migrate_legacy_card_attack_folder — merge вместо разового rename); картинка атаки ищется и в «нестандартных» местах: прямо в папке типа (считается вертикальной) и в любой её подпапке (рекурсивный поиск, папки «horizontal»/«горизонтальная» в пути — горизонтальная картинка); в папку атак каждой карты пишется README.txt со схемой;
# v64: ПАПКИ КАРТИНОК АТАК переехали в ПАПКИ ОБЛОЖЕК КАРТ — у каждой карты своя:
# assets/Pics/Cards/<Карта>/атаки/<тип защиты>/<вертикальная|горизонтальная> (раньше общая assets/Pics/Attacks/<Карта>); при первом запуске существующие старые папки карт переносятся автоматически (_migrate_legacy_card_attack_folder); переименование карты переносит обложки и атаки одной операцией;
# v63: ОТСТУПЫ ПЕРЕВЕДЕНЫ НА ТАБУЛЯЦИЮ (ранговое отображение, структура парсера сохранена); v61: ПАПКИ КАРТИНОК АТАК assets/Pics/Attacks/<Карта>/7 типов × «вертикальная»/«горизонтальная»; создаются при запуске для всех карт и при сохранении новой карты; случайный выбор картинки атаки (pick_card_attack_image);
# v57: обложка карты может запрашиваться для КОНКРЕТНОЙ КОПИИ (copy_uid) — сначала СВОЯ обложка копии, затем общая обложка карты, затем папки уровней.
class_name CardDatabase
extends RefCounted

static var _automatic_merge_attempted: bool = false
static var _automatic_merge_running: bool = false
# v83: глобальное скрытие картинок карт (см. Global.set_card_art_hidden).
static var card_art_hidden: bool = false
static var _card_art_placeholder_cache: Dictionary = {}

static func set_card_art_hidden(hidden_value: bool) -> void:
	card_art_hidden = hidden_value

# SVG-заглушка карты: божья коровка (игрок) / ромашка (противник).
static func get_card_placeholder_texture(is_enemy: bool = false) -> Texture2D:
	var cache_key := "enemy" if is_enemy else "player"
	if _card_art_placeholder_cache.has(cache_key):
		return _card_art_placeholder_cache[cache_key] as Texture2D
	var path := "res://assets/CardIcons/enemy_card_placeholder.svg" if is_enemy else "res://assets/CardIcons/player_card_placeholder.svg"
	var texture := load(path) as Texture2D
	if texture == null:
		push_warning("Не найдена SVG-заглушка карты: %s" % path)
	_card_art_placeholder_cache[cache_key] = texture
	return texture

# --- Согласование идентификаторов карт (v16) ---------------------------------
# Проблема: часть карт в GameData/Cards несла database_id ВСТРОЕННОЙ базовой
# карты (player_shield/player_bush_guard/enemy_ogre/enemy_hydra) или дублировал
# id другой карты. Из-за этого: (а) load_player_profile стирал владение такой
# картой при каждом запуске — карта «пропадала» (Brandi_Love с id
# player_bush_guard); (б) удаление/скрытие базовой карты фильтровало и её;
# (в) при дубликате id карта подменялась другой и исчезала из каталогов.
# Решение: каждой такой карте присваивается стандартный id «custom_ИмяФайла»,
# соответствующая встроенная базовая карта скрывается, ключи профиля и команд
# переносятся (Global.migrate_card_id_keys, TeamDatabase, Battle).
const LEGACY_CARD_ID_REMAP: Dictionary = {
	"player_shield": "custom_Lily_Rader",
	"player_bush_guard": "custom_Brandi_Love",
	"enemy_ogre": "custom_Jason_Brown",
	"enemy_hydra": "custom_Jason_Luv",
}

static func translate_legacy_card_id(card_id: String) -> String:
	# Старый (наследный) database_id -> стандартный. Для посторонних id
	# возвращает их без изменений. Используется при чтении команд и профиля.
	var id := card_id.strip_edges()
	if id.is_empty():
		return id
	if LEGACY_CARD_ID_REMAP.has(id):
		return str(LEGACY_CARD_ID_REMAP[id])
	return id

# v17: файлы-дубликаты, появившиеся при переименовании карты в редакторе
# (переименование создаёт новый файл, а старый остаётся с тем же database_id).
# Ключ — имя файла-дубликата (без .tres), значение — имя файла-оригинала.
# Карта из файла-дубликата скрывается из каталога; файл-оригинал сохраняет
# СВОЙ database_id (у пары Lyra_Law/Lyram_Law это custom_LyramLaw), поэтому
# владение, прогресс и команды продолжают работать без какой-либо миграции.
const DUPLICATE_CARD_FILE_HIDE: Dictionary = {
	"Lyram_Law": "Lyra_Law",
}

static func _normalized_id_key(value: String) -> String:
	# Сравнение имени файла и id без учёта регистра/подчёркиваний/пробелов.
	return value.strip_edges().to_lower().replace("_", "").replace(" ", "")

static func _resolve_unified_card_ids(loaded_cards: Array) -> Array:
	# loaded_cards: [{"card": CardData, "basename": String}]. Расставляет
	# уникальные стандартные database_id и возвращает тот же массив.
	var base_hidden_candidates: Dictionary = {}
	# v17: файлы-дубликаты (DUPLICATE_CARD_FILE_HIDE) скрываются, если их
	# файл-оригинал тоже загружен. Дубликат не участвует в разрешении id и
	# не попадает в каталог; оригинал сохраняет прежний database_id пары.
	var duplicate_hidden: Dictionary = {}
	for entry in loaded_cards:
		var duplicate_basename := str(entry["basename"])
		if not DUPLICATE_CARD_FILE_HIDE.has(duplicate_basename):
			continue
		var keeper_basename := str(DUPLICATE_CARD_FILE_HIDE[duplicate_basename])
		for other in loaded_cards:
			if str(other["basename"]) == keeper_basename:
				duplicate_hidden[duplicate_basename] = true
				break
	for entry in loaded_cards:
		var card: CardData = entry["card"]
		var basename := str(entry["basename"])
		if duplicate_hidden.has(basename):
			entry["hidden_duplicate"] = true
			continue
		var id := card.database_id.strip_edges()
		if LEGACY_CARD_ID_REMAP.has(id):
			base_hidden_candidates[id] = true
			id = str(LEGACY_CARD_ID_REMAP[id])
		if id.is_empty():
			# Пустой id — прежняя формула по названию (сохраняет ключи
			# прогресса карт, созданных до введения стандартных id).
			id = "card_" + _safe_card_filename(Loc.get_text(card.title)).to_lower()
		entry["final_id"] = id
	# Дубликаты id между файлами: id сохраняет файл, чьё имя совпадает с ним.
	var seen: Dictionary = {}
	for entry in loaded_cards:
		if entry.get("hidden_duplicate", false):
			continue
		var id := str(entry["final_id"])
		if not seen.has(id):
			seen[id] = entry
			continue
		var keeper: Dictionary = seen[id]
		var normalized_id := _normalized_id_key(id)
		var keeper_matches := _normalized_id_key("custom_" + str(keeper["basename"])) == normalized_id
		var current_matches := _normalized_id_key("custom_" + str(entry["basename"])) == normalized_id
		if current_matches and not keeper_matches:
			# Текущий файл становится владельцем id; прежний — id по имени файла.
			seen[id] = entry
			var keeper_replacement := "custom_" + str(keeper["basename"])
			keeper["final_id"] = keeper_replacement
		else:
			var replacement := "custom_" + str(entry["basename"])
			if replacement == id:
				replacement += "_2"
			entry["final_id"] = replacement
	for entry in loaded_cards:
		var card: CardData = entry["card"]
		if entry.get("hidden_duplicate", false):
			continue
		var final_id := str(entry["final_id"])
		if card.database_id != final_id:
			card.database_id = final_id
	if not duplicate_hidden.is_empty():
		# Скрытые дубликаты удаляются из загруженного списка — они не должны
		# попасть ни в один каталог (массив меняется на месте: вызовители
		# перебирают его напрямую).
		for index in range(loaded_cards.size() - 1, -1, -1):
			if loaded_cards[index].get("hidden_duplicate", false):
				loaded_cards.remove_at(index)
	if not base_hidden_candidates.is_empty():
		_ensure_base_ids_hidden(base_hidden_candidates.keys())
	return loaded_cards

static func _ensure_base_ids_hidden(ids: Array) -> void:
	# Встроенные базовые карты, чьи id заняли настоящие карты каталога,
	# скрываются (тот же механизм, что и удаление базовой карты в редакторе):
	# видимый состав каталога не меняется, конфликтов id больше нет.
	var hidden := _load_hidden_base_ids()
	var changed := false
	for raw_id in ids:
		var id := str(raw_id)
		if not hidden.has(id):
			hidden.append(id)
			changed = true
	if not changed:
		return
	Global.ensure_game_data_directory()
	var config := ConfigFile.new()
	config.set_value("cards", "hidden", hidden)
	config.save(_hidden_base_file())
	invalidate_card_catalogue_cache()

static func _base_override_directory() -> String:
	return Global.get_game_data_path("base_card_overrides") + "/"

static func _hidden_base_file() -> String:
	return Global.get_game_data_path("hidden_base_cards.cfg")

static func _custom_card_directory() -> String:
	return Global.get_game_data_path("custom_cards") + "/"

static func _unified_card_directory() -> String:
	return Global.get_game_data_path("Cards") + "/"

static func _unified_storage_config_path() -> String:
	return Global.get_game_data_path("cards_storage.cfg")

static func _deleted_cards_config_path() -> String:
	return _unified_card_directory() + "deleted_cards.cfg"

static func _load_deleted_card_ids() -> Array:
	var config := ConfigFile.new()
	if config.load(_deleted_cards_config_path()) == OK:
		var value: Variant = config.get_value("cards", "deleted_ids", [])
		if value is Array:
			return value
	return []

static func _filter_deleted_cards(source_cards: Array[CardData]) -> Array[CardData]:
	var result: Array[CardData] = []
	var deleted_ids := _load_deleted_card_ids()
	for card in source_cards:
		if card == null:
			continue
		if not card.database_id.is_empty() and deleted_ids.has(card.database_id):
			continue
		result.append(card)
	return result

static func _ensure_unified_catalogue_once() -> void:
	if _automatic_merge_attempted or _automatic_merge_running:
		return
	if is_unified_storage_enabled():
		_automatic_merge_attempted = true
		# Хранилище уже собрано: лишь дополняем недостающие папки обложек.
		_ensure_unified_card_cover_folders()
		# v61: и недостающие папки картинок атак.
		_ensure_unified_card_attack_folders()
		# v67: папки арта КОМАНД (Teams/<Команда>/<Участник>). Защита
		# _automatic_merge_attempted не даёт вложенному get_player_cards
		# повторить объединение — вызов безопасен.
		ensure_team_art_folders()
		return
	_automatic_merge_attempted = true
	_automatic_merge_running = true
	var result: Dictionary = merge_all_cards_into_unified_folder()
	_automatic_merge_running = false
	if int(result.get("error", FAILED)) != OK:
		push_warning("Не удалось автоматически объединить карты в GameData/Cards: %s" % error_string(int(result.get("error", FAILED))))
	_ensure_unified_card_cover_folders()
	_ensure_unified_card_attack_folders()
	# v67: папки арта КОМАНД — каталог к этому моменту уже объединён.
	ensure_team_art_folders()

static func _ensure_unified_card_cover_folders() -> void:
	# Для каждого файла карты в GameData/Cards существует папка обложек
	# assets/Pics/Cards/<имя карты> с подпапками 1/2/3.
	var directory_path := _unified_card_directory()
	var directory := DirAccess.open(directory_path)
	if directory == null:
		return
	for file_name in DirAccess.get_files_at(directory_path):
		if not str(file_name).ends_with(".tres"):
			continue
		ensure_card_cover_folders(str(file_name).get_basename())

static func is_unified_storage_enabled() -> bool:
	var config := ConfigFile.new()
	if config.load(_unified_storage_config_path()) != OK:
		return false
	return bool(config.get_value("storage", "unified_cards", false))

static func _normalize_card_resource_path(path: String) -> String:
	var normalized_path := path.strip_edges().replace("\\", "/")
	if normalized_path.is_empty():
		return ""
	if normalized_path.begins_with("res://") or normalized_path.begins_with("user://"):
		normalized_path = ProjectSettings.globalize_path(normalized_path)
	return normalized_path.simplify_path().replace("\\", "/")

static func is_unified_card_path(path: String) -> bool:
	var normalized_path := _normalize_card_resource_path(path)
	if normalized_path.is_empty():
		return false
	var normalized_directory := _normalize_card_resource_path(_unified_card_directory()).trim_suffix("/") + "/"
	return normalized_path.begins_with(normalized_directory)

static func is_legacy_custom_card_path(path: String) -> bool:
	var normalized_path := _normalize_card_resource_path(path)
	if normalized_path.is_empty():
		return false
	var game_custom_directory := _normalize_card_resource_path(_custom_card_directory()).trim_suffix("/") + "/"
	var old_user_directory := _normalize_card_resource_path("user://custom_cards/").trim_suffix("/") + "/"
	return normalized_path.begins_with(game_custom_directory) or normalized_path.begins_with(old_user_directory)

static func is_deletable_card_path(path: String) -> bool:
	return is_unified_card_path(path) or is_legacy_custom_card_path(path)

static func is_editable_card_resource_path(path: String) -> bool:
	var normalized_path := _normalize_card_resource_path(path)
	if normalized_path.is_empty():
		return false
	var extension := normalized_path.get_extension().to_lower()
	if not ["tres", "res"].has(extension):
		return false
	return FileAccess.file_exists(path) or FileAccess.file_exists(normalized_path)

static func is_base_card_override_path(path: String, card_id: String = "") -> bool:
	var normalized_path := _normalize_card_resource_path(path)
	if normalized_path.is_empty():
		return false
	var normalized_directory := _normalize_card_resource_path(_base_override_directory()).trim_suffix("/") + "/"
	if not normalized_path.begins_with(normalized_directory):
		return false
	if card_id.strip_edges().is_empty():
		return normalized_path.get_base_dir() == normalized_directory.trim_suffix("/")
	return normalized_path.get_file() == card_id + ".tres" or normalized_path.get_file() == card_id + ".res"

static func _get_custom_card_directories() -> Array[String]:
	var directories: Array[String] = []
	var game_directory := _custom_card_directory()
	if not directories.has(game_directory):
		directories.append(game_directory)
	# Keep reading the pre-GameData location as a recovery source. It is not
	# deleted during saving or migration, so an old card cannot silently vanish.
	var old_user_directory := "user://custom_cards/"
	if not directories.has(old_user_directory):
		directories.append(old_user_directory)
	return directories

static func is_base_card_id(card_id: String) -> bool:
	if card_id.strip_edges().is_empty():
		return false
	# Derive the built-in IDs from the database itself instead of maintaining
	# a second, easily outdated hard-coded list in CardEditor.
	for base_card in get_base_player_cards():
		if base_card != null and base_card.database_id == card_id:
			return true
	for base_card in get_base_enemy_cards():
		if base_card != null and base_card.database_id == card_id:
			return true
	return false

static func _safe_card_filename(value: String) -> String:
	var result := value.strip_edges()
	for character in ["/", "\\", ":", "*", "?", "\"", "<", ">", "|"]:
		result = result.replace(character, "_")
	result = result.replace("\n", "_").replace("\r", "_").replace("\t", "_")
	while result.contains("  "):
		result = result.replace("  ", " ")
	result = result.replace(" ", "_").trim_prefix(".").trim_suffix(".")
	return result if not result.is_empty() else "Card"

static func get_base_player_cards() -> Array[CardData]:
	var cards: Array[CardData] = []
	var shield := CardData.new()
	shield.database_id = "player_shield"
	shield.title = "CARD_SHIELD_TITLE"
	shield.attack = 5
	shield.cost = 1
	shield.def_front = 40
	shield.def_top = 40
	shield.def_back = 10
	shield.price = 5
	shield.color = Color(0.3, 0.4, 0.7)
	shield.description = "CARD_SHIELD_DESC"
	shield.card_traits = [CardData.CardTrait.HAS_BACK_DEFENSE]
	cards.append(shield)

	var bush := CardData.new()
	bush.database_id = "player_bush_guard"
	bush.title = "CARD_BUSH_TITLE"
	bush.attack = 4
	bush.cost = 2
	bush.def_front = 30
	bush.def_top = 20
	bush.price = 8
	bush.color = Color(0.3, 0.6, 0.3)
	bush.description = "CARD_BUSH_DESC"
	bush.card_traits = [CardData.CardTrait.BUSHES]
	cards.append(bush)
	return _apply_base_overrides(cards)

static func get_base_enemy_cards() -> Array[CardData]:
	var cards: Array[CardData] = []
	var ogre := CardData.new()
	ogre.database_id = "enemy_ogre"
	ogre.title = "CARD_OGR_TITLE"
	ogre.attack = 7
	ogre.defense = 100
	ogre.cost = 1
	ogre.price = 10
	ogre.color = Color(0.6, 0.2, 0.2)
	ogre.description = "CARD_OGR_DESC"
	cards.append(ogre)

	var hydra := CardData.new()
	hydra.database_id = "enemy_hydra"
	hydra.title = "CARD_HYDRA_TITLE"
	hydra.attack = 5
	hydra.defense = 50
	hydra.cost = 2
	hydra.price = 15
	hydra.color = Color(0.4, 0.6, 0.2)
	hydra.description = "CARD_HYDRA_DESC"
	hydra.card_traits = [CardData.CardTrait.TRIPLE_ATTACK]
	cards.append(hydra)
	return _apply_base_overrides(cards)

static func _apply_base_overrides(base_cards: Array[CardData]) -> Array[CardData]:
	var result: Array[CardData] = []
	var hidden_ids := _load_hidden_base_ids()
	for base_card in base_cards:
		if hidden_ids.has(base_card.database_id):
			continue
		var override_path := _base_override_directory() + base_card.database_id + ".tres"
		if FileAccess.file_exists(override_path):
			var loaded: Resource = load(override_path)
			if loaded is CardData:
				var override_card := loaded as CardData
				override_card.database_id = base_card.database_id
				result.append(override_card)
				continue
		result.append(base_card)
	return result

static func _load_hidden_base_ids() -> Array:
	var config := ConfigFile.new()
	if config.load(_hidden_base_file()) == OK:
		return config.get_value("cards", "hidden", [])
	return []




static func _filter_team_special_cards(source_cards: Array[CardData], include_team_special: bool) -> Array[CardData]:
	var filtered: Array[CardData] = []
	for card in source_cards:
		if card == null:
			continue
		if card.is_team_special and not include_team_special:
			continue
		filtered.append(card)
	return filtered

static func _load_unified_cards(is_enemy: bool, include_team_special: bool = false) -> Array[CardData]:
	var cards: Array[CardData] = []
	var all_cards: Array[CardData] = []
	var directory_path := _unified_card_directory()
	var directory := DirAccess.open(directory_path)
	if directory == null:
		return cards
	var files: PackedStringArray = DirAccess.get_files_at(directory_path)
	files.sort()
	var loaded: Array = []
	for file_name in files:
		if not str(file_name).ends_with(".tres"):
			continue
		var resource: Resource = load(directory_path + str(file_name))
		if not (resource is CardData):
			continue
		loaded.append({"card": resource as CardData, "basename": str(file_name).get_basename()})
	_resolve_unified_card_ids(loaded)
	for entry in loaded:
		var card: CardData = entry["card"]
		var replaced := false
		for index in range(all_cards.size()):
			if all_cards[index].database_id == card.database_id:
				all_cards[index] = card
				replaced = true
				break
		if not replaced:
			all_cards.append(card)
	for card in all_cards:
		if card.is_team_special and not include_team_special:
			continue
		if is_enemy and card.defense > 0:
			cards.append(card)
		elif not is_enemy and card.defense == 0:
			cards.append(card)
	return cards


static func _merge_unified_cards(existing_cards: Array[CardData], is_enemy: bool, include_team_special: bool) -> Array[CardData]:
	var result: Array[CardData] = []
	for card in existing_cards:
		if card != null:
			result.append(card)
	var unified_cards: Array[CardData] = _load_unified_cards(false, true)
	for enemy_unified_card in _load_unified_cards(true, true):
		var already_added := false
		for known_card in unified_cards:
			if known_card.database_id == enemy_unified_card.database_id:
				already_added = true
				break
		if not already_added:
			unified_cards.append(enemy_unified_card)
	for unified_card in unified_cards:
		var replaced := false
		for index in range(result.size()):
			if result[index].database_id == unified_card.database_id:
				result[index] = unified_card
				replaced = true
				break
		if not replaced:
			result.append(unified_card)
	var filtered: Array[CardData] = []
	for card in result:
		if card.is_team_special and not include_team_special:
			continue
		if is_enemy and card.defense > 0:
			filtered.append(card)
		elif not is_enemy and card.defense == 0:
			filtered.append(card)
	return filtered

static func get_player_cards(include_team_special: bool = false) -> Array[CardData]:
	# Кэш каталога: чтение .tres и слияние каталогов — дорогая операция,
	# которая раньше повторялась при каждом входе в любой экран со списком
	# карт. Кэш сбрасывается при сохранении/удалении/восстановлении карт.
	# v20: кэш ВСЕГДА строится ПОЛНЫМ (включая командные карты), а параметр
	# include_team_special применяется только к ВОЗВРАТУ. Раньше первым
	# вызовом без командных карт (например, выбор колоды перед боем) кэш
	# заполнялся УЖЕ отфильтрованным списком, и все последующие запросы С
	# командными картами (редактор, коллекция, кабинет) получали список
	# БЕЗ них — особая карта команды «то появлялась, то исчезала».
	if _player_catalogue_ready:
		return _filter_team_special_cards(_player_catalogue_cache, include_team_special)
	_ensure_unified_catalogue_once()
	# Keep legacy folders as read-only recovery sources, but always merge their
	# contents into the single GameData/Cards catalogue on first access.
	var cards: Array[CardData] = _filter_team_special_cards(get_base_player_cards(), true)
	cards.append_array(load_custom_cards(false, true))
	cards = _merge_unified_cards(cards, false, true)
	cards = _filter_deleted_cards(cards)
	_sort_cards_alphabetically(cards)
	_store_catalogue_cache(false, true, cards)
	return _filter_team_special_cards(cards, include_team_special)

static func get_enemy_cards(include_team_special: bool = false) -> Array[CardData]:
	if _enemy_catalogue_ready:
		return _filter_team_special_cards(_enemy_catalogue_cache, include_team_special)
	_ensure_unified_catalogue_once()
	var cards: Array[CardData] = _filter_team_special_cards(get_base_enemy_cards(), true)
	cards.append_array(load_custom_cards(true, true))
	cards = _merge_unified_cards(cards, true, true)
	cards = _filter_deleted_cards(cards)
	_sort_cards_alphabetically(cards)
	_store_catalogue_cache(true, true, cards)
	return _filter_team_special_cards(cards, include_team_special)

# --- Кэш каталогов карт (сбрасывается при изменении состава каталога) --------
# Готовность — у КАЖДОГО каталога своя: раньше один общий флаг приводил к
# тому, что после первого запроса (например, карты игрока в редакторе)
# второй каталог (карты противника) навсегда возвращал пустой список —
# противники «пропадали» из боя, коллекции и редактора до перезапуска игры.
static var _player_catalogue_ready := false
static var _enemy_catalogue_ready := false
static var _player_catalogue_cache: Array[CardData] = []
static var _enemy_catalogue_cache: Array[CardData] = []
# v147: словарные индексы каталогов по database_id (см. _store_catalogue_cache
# и get_player_card_by_id/get_enemy_card_by_id).
static var _player_cards_by_id: Dictionary = {}
static var _enemy_cards_by_id: Dictionary = {}


static func _store_catalogue_cache(is_enemy: bool, _include_team_special: bool, cards: Array[CardData]) -> void:
	# В кэше всегда храним полный список (с командными), чтобы из него
	# можно было получать и вариант без командных карт. Флаг готовности
	# ставится каждому каталогу независимо.
	# v147: заодно строится СЛОВАРНЫЙ ИНДЕКС database_id -> CardData (первое
	# вхождение, как у линейного поиска): поиск карты по id больше не скан.
	var id_index: Dictionary = {}
	for card in cards:
		if card == null:
			continue
		var card_id := str(card.database_id)
		if not id_index.has(card_id):
			id_index[card_id] = card
	if is_enemy:
		_enemy_catalogue_cache = cards.duplicate()
		_enemy_catalogue_ready = true
		_enemy_cards_by_id = id_index
	else:
		_player_catalogue_cache = cards.duplicate()
		_player_catalogue_ready = true
		_player_cards_by_id = id_index

static func invalidate_card_catalogue_cache() -> void:
	# Вызывается после сохранения новой карты, удаления или восстановления —
	# следующий запрос перечитает каталог с диска.
	_player_catalogue_ready = false
	_enemy_catalogue_ready = false
	_player_catalogue_cache.clear()
	_enemy_catalogue_cache.clear()
	# v147: индексы id->CardData тоже устарели.
	_player_cards_by_id.clear()
	_enemy_cards_by_id.clear()
	# v69: листинги папок обложек тоже могли устареть (сохранение/удаление карт).
	invalidate_cover_listing_caches()

static func _sort_cards_alphabetically(cards: Array[CardData]) -> void:
	cards.sort_custom(func(a: CardData, b: CardData) -> bool:
		var title_a := Loc.get_text(a.title).to_lower().replace("ё", "е")
		var title_b := Loc.get_text(b.title).to_lower().replace("ё", "е")
		if title_a == title_b:
			return a.database_id.to_lower() < b.database_id.to_lower()
		return title_a < title_b
	)

# Async variants for UI catalogues. Legacy custom .tres files are loaded in
# small batches so opening Collection/Card Editor does not block the main thread.



static func get_card_id(card: CardData) -> String:
	if card == null:
		return ""
	return card.get_progress_key()


static func load_custom_cards(is_enemy: bool, include_team_special: bool = false) -> Array[CardData]:
	var custom_cards: Array[CardData] = []
	var seen_ids: Dictionary = {}
	for directory_path in _get_custom_card_directories():
		var directory := DirAccess.open(directory_path)
		if directory == null:
			continue
		var files: PackedStringArray = DirAccess.get_files_at(directory_path)
		files.sort()
		for file_name in files:
			if not str(file_name).ends_with(".tres"):
				continue
			var resource_path := directory_path.path_join(str(file_name))
			var resource: Resource = load(resource_path)
			if not (resource is CardData):
				continue
			var card := resource as CardData
			if card.database_id.strip_edges().is_empty():
				card.database_id = "custom_" + str(file_name).get_basename()
			if seen_ids.has(card.database_id):
				continue
			seen_ids[card.database_id] = true
			if card.is_team_special and not include_team_special:
				continue
			if is_enemy and card.defense > 0:
				custom_cards.append(card)
			elif not is_enemy and card.defense == 0:
				custom_cards.append(card)
	custom_cards.sort_custom(func(a: CardData, b: CardData) -> bool: return a.title < b.title)
	return custom_cards

static func _database_id_exists(database_id: String) -> bool:
	for card in get_player_cards(true) + get_enemy_cards(true):
		if card.database_id == database_id:
			return true
	return false

static func _get_unique_unified_path(card: CardData) -> String:
	var directory_path := _unified_card_directory()
	var directory_error := DirAccess.make_dir_recursive_absolute(directory_path)
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		return ""
	var display_name := Loc.get_text(card.title)
	var base_name := _safe_card_filename(display_name)
	if base_name == "Card" and not card.database_id.is_empty():
		base_name = _safe_card_filename(card.database_id)
	var candidate_path := directory_path + base_name + ".tres"
	var suffix := 2
	while FileAccess.file_exists(candidate_path):
		var existing_resource: Resource = load(candidate_path)
		if existing_resource is CardData:
			var existing_card := existing_resource as CardData
			if existing_card.database_id == card.database_id and not card.database_id.is_empty():
				return candidate_path
		candidate_path = directory_path + "%s_%d.tres" % [base_name, suffix]
		suffix += 1
	return candidate_path

static func save_card_to_unified_folder(card: CardData, previous_path: String = "") -> Dictionary:
	if card == null:
		return {"error": ERR_INVALID_PARAMETER, "path": ""}
	if card.database_id.strip_edges().is_empty():
		var id_base := "card_" + _safe_card_filename(Loc.get_text(card.title)).to_lower()
		var candidate_id := id_base
		var suffix := 2
		while _database_id_exists(candidate_id):
			candidate_id = "%s_%d" % [id_base, suffix]
			suffix += 1
		card.database_id = candidate_id
	_unhide_card_id(card.database_id)
	var save_path := _get_unique_unified_path(card)
	if save_path.is_empty():
		return {"error": ERR_CANT_CREATE, "path": ""}
	var save_copy := card.duplicate(true) as CardData
	save_copy.database_id = card.database_id
	var save_error := ResourceSaver.save(save_copy, save_path)
	if save_error != OK:
		return {"error": save_error, "path": ""}
	invalidate_card_catalogue_cache()
	if card.resource_path != save_path:
		card.take_over_path(save_path)
	# Смена имени карты не должна оставлять старую копию: удаляем прежний
	# файл этой же карты и переносим папку обложек на новое имя. Выполняется
	# до создания новой папки обложек, иначе цель переименования уже занята.
	_cleanup_previous_card_copy(previous_path, save_path, card.database_id)
	# Вместе с картой всегда существует папка обложек с подпапками 1/2/3;
	# имя папки совпадает с именем файла карты в GameData/Cards.
	ensure_card_cover_folders(_normalize_card_resource_path(save_path).get_file().get_basename())
	# v61: вместе с картой создаётся и папка картинок атак со всеми
	# подпапками (7 типов атаки × «вертикальная»/«горизонтальная»). Это
	# единственное место сохранения НОВОЙ карты — папки появляются сразу.
	ensure_card_attack_folders(_normalize_card_resource_path(save_path).get_file().get_basename())
	return {"error": OK, "path": save_path}

static func _cleanup_previous_card_copy(previous_path: String, save_path: String, card_id: String) -> void:
	# Чистим только копии из единой папки GameData/Cards. Наследие (custom_cards,
	# base_card_overrides) остаётся как восстановительный запас.
	if not is_unified_card_path(previous_path):
		return
	var normalized_previous := _normalize_card_resource_path(previous_path)
	var normalized_save := _normalize_card_resource_path(save_path)
	if normalized_previous.is_empty() or normalized_previous == normalized_save:
		return
	if FileAccess.file_exists(normalized_previous):
		var remove_allowed := true
		var previous_resource: Resource = load(normalized_previous)
		if previous_resource is CardData:
			var previous_card := previous_resource as CardData
			# Файл другой карты (с другим database_id) никогда не удаляется.
			if not previous_card.database_id.strip_edges().is_empty() and previous_card.database_id != card_id:
				remove_allowed = false
		if remove_allowed:
			DirAccess.remove_absolute(normalized_previous)
	# Папку обложек переносим на новое имя, чтобы обложки не потерялись.
	rename_card_cover_folder(normalized_previous.get_file().get_basename(), normalized_save.get_file().get_basename())
	# v61: папка картинок атак переезжает вместе с обложками.
	rename_card_attack_folder(normalized_previous.get_file().get_basename(), normalized_save.get_file().get_basename())

static func _unhide_card_id(card_id: String) -> void:
	if card_id.strip_edges().is_empty():
		return
	var ids := _load_deleted_card_ids()
	if not ids.has(card_id):
		return
	ids.erase(card_id)
	Global.ensure_game_data_directory("Cards")
	var config := ConfigFile.new()
	config.set_value("cards", "deleted_ids", ids)
	config.save(_deleted_cards_config_path())

static func delete_card_by_id(card_id: String, source_path: String = "") -> Error:
	if card_id.strip_edges().is_empty():
		return ERR_INVALID_PARAMETER
	Global.ensure_game_data_directory("Cards")
	var ids := _load_deleted_card_ids()
	if not ids.has(card_id):
		ids.append(card_id)
	var config := ConfigFile.new()
	config.set_value("cards", "deleted_ids", ids)
	var save_error := config.save(_deleted_cards_config_path())
	if save_error != OK:
		return save_error
	# Remove only the active unified copy. Legacy/source copies stay untouched
	# as recoverable backups; the deletion marker prevents them from reappearing.
	var normalized_source := _normalize_card_resource_path(source_path)
	if is_unified_card_path(source_path) and FileAccess.file_exists(normalized_source):
		var remove_error := DirAccess.remove_absolute(normalized_source)
		if remove_error != OK:
			return remove_error
	else:
		# If the editor points to an older source path, locate and remove the
		# corresponding unified copy by stable database_id instead.
		var directory := DirAccess.open(_unified_card_directory())
		if directory != null:
			for file_name in DirAccess.get_files_at(_unified_card_directory()):
				if not str(file_name).ends_with(".tres"):
					continue
				var candidate_path := _unified_card_directory().path_join(str(file_name))
				var candidate_resource: Resource = load(candidate_path)
				if candidate_resource is CardData:
					var candidate_card := candidate_resource as CardData
					if candidate_card.database_id == card_id:
						DirAccess.remove_absolute(_normalize_card_resource_path(candidate_path))
	invalidate_card_catalogue_cache()
	return OK

static func merge_all_cards_into_unified_folder() -> Dictionary:
	var cards_to_save: Array[CardData] = get_player_cards(true)
	cards_to_save.append_array(get_enemy_cards(true))
	var unique_cards: Array[CardData] = []
	var seen_ids: Dictionary = {}
	for card in cards_to_save:
		if card == null:
			continue
		var card_id := card.database_id
		if card_id.is_empty():
			card_id = "card_" + _safe_card_filename(Loc.get_text(card.title)).to_lower()
		if seen_ids.has(card_id):
			continue
		seen_ids[card_id] = true
		var card_copy := card.duplicate(true) as CardData
		card_copy.database_id = card_id
		var save_path := _get_unique_unified_path(card_copy)
		if save_path.is_empty():
			return {"error": ERR_CANT_CREATE, "count": unique_cards.size()}
		var save_error := ResourceSaver.save(card_copy, save_path)
		if save_error != OK:
			return {"error": save_error, "count": unique_cards.size()}
		# Миграция создаёт папки обложек и для уже существующих карт.
		ensure_card_cover_folders(_normalize_card_resource_path(save_path).get_file().get_basename())
		# v61: и папки картинок атак.
		ensure_card_attack_folders(_normalize_card_resource_path(save_path).get_file().get_basename())
		unique_cards.append(card_copy)

	var storage_config := ConfigFile.new()
	storage_config.set_value("storage", "unified_cards", true)
	var config_error := storage_config.save(_unified_storage_config_path())
	if config_error != OK:
		return {"error": config_error, "count": unique_cards.size()}
	return {"error": OK, "count": unique_cards.size(), "directory": _unified_card_directory()}

# -----------------------------------------------------------------------------
# Система обложек карт.
# Для каждой карты в assets/Pics/Cards лежит папка с тем же именем, что и файл
# карты в GameData/Cards. Внутри неё подпапки 1/2/3 с обложками соответствующего
# уровня; обложка смерти лежит прямо в папке карты рядом с подпапками уровней.
# Карта сама берёт обложкой первую по алфавиту картинку из папки своего уровня;
# в комнате игрока можно выбрать любую обложку своего уровня или ниже.
# -----------------------------------------------------------------------------
const CARD_COVERS_DIRECTORY := "res://assets/Pics/Cards"
const COVER_IMAGE_EXTENSIONS: PackedStringArray = ["png", "jpg", "jpeg", "webp"]

# -----------------------------------------------------------------------------
# v66: ГИБКИЙ ФАЙЛОВЫЙ СЛОЙ. В ЭКСПОРТЕ res:// читается из упакованного PCK:
# файлы, добавленные или заменённые ПОСЛЕ экспорта (тестовые картинки атак,
# новые обложки), оттуда НЕ видны, а DirAccess не может переименовывать
# папки внутри PCK. Карты при этом читаются из GameData РЯДОМ С EXE — теперь
# и картинки работают по ТОМУ ЖЕ правилу: сначала ДИСК рядом с exe (свежие
# файлы), затем res:// (упакованное при экспорте). В редакторе оба пути
# совпадают, поведение не меняется.
# -----------------------------------------------------------------------------
static var _cover_texture_cache: Dictionary = {}

static func _os_path_for(resource_path: String) -> String:
	# res://... -> реальный путь на диске (редактор — папка проекта;
	# экспорт — рядом с exe). Не-res пути возвращаются как есть.
	var path := str(resource_path).strip_edges()
	if not path.begins_with("res://"):
		return path
	var globalized := ProjectSettings.globalize_path(path)
	if not globalized.strip_edges().is_empty():
		return globalized
	return path.trim_prefix("res://")

static func _dir_exists_flexible(directory_path: String) -> bool:
	if DirAccess.dir_exists_absolute(directory_path):
		return true
	var os_path := _os_path_for(directory_path)
	return os_path != directory_path and DirAccess.dir_exists_absolute(os_path)

static func _open_directory_flexible(directory_path: String) -> DirAccess:
	var directory := DirAccess.open(directory_path)
	if directory != null:
		return directory
	var os_path := _os_path_for(directory_path)
	if os_path != directory_path:
		return DirAccess.open(os_path)
	return null

static func _file_exists_flexible(file_path: String) -> bool:
	# Сначала СВЕЖИЙ файл рядом с exe, затем res:// (PCK экспорта).
	var os_path := _os_path_for(file_path)
	if os_path != file_path and FileAccess.file_exists(os_path):
		return true
	return FileAccess.file_exists(file_path)

static func _copy_file_portable(source_path: String, target_path: String) -> void:
	# v66: копия файла из ЛЮБОГО места (res:// редактора или PCK экспорта,
	# либо диск) в ПАПКУ РЯДОМ С EXE. Файл на диске после копии удаляется
	# (перенос); из PCK удалить нельзя — и не нужно.
	var source_file := FileAccess.open(source_path, FileAccess.READ)
	if source_file == null:
		return
	var bytes := source_file.get_buffer(source_file.get_length())
	source_file.close()
	if bytes.is_empty():
		return
	var os_target := _os_path_for(target_path)
	var target_file := FileAccess.open(os_target, FileAccess.WRITE)
	if target_file == null:
		return
	target_file.store_buffer(bytes)
	target_file.close()
	var os_source := _os_path_for(source_path)
	if FileAccess.file_exists(os_source):
		DirAccess.remove_absolute(os_source)

static func get_card_cover_folder_names(card: CardData) -> Array[String]:
	# Папка обложек называется как карта в GameData/Cards. На практике это
	# безопасное имя из заголовка; дополнительно проверяем имя файла ресурса
	# и исходный заголовок, чтобы найти папки, созданные вручную.
	var names: Array[String] = []
	if card == null:
		return names
	var resource_path := str(card.resource_path).strip_edges()
	if not resource_path.is_empty():
		var resource_stem := resource_path.get_file().get_basename()
		if not resource_stem.is_empty() and not names.has(resource_stem):
			names.append(resource_stem)
	var display_name := Loc.get_text(card.title) if is_instance_valid(Loc) else card.title
	var safe_display_name := _safe_card_filename(display_name)
	if not names.has(safe_display_name):
		names.append(safe_display_name)
	var safe_title := _safe_card_filename(card.title)
	if not names.has(safe_title):
		names.append(safe_title)
	var raw_title := card.title.strip_edges()
	if not raw_title.is_empty() and not names.has(raw_title):
		names.append(raw_title)
	# v37: идентификатор базы проверяется ВСЕГДА (а не только для названия
	# «Card») — папка обложек называется по имени файла ресурса, и поиск
	# по id находит её и для временных копий карт (предпросмотр редактора).
	if not card.database_id.strip_edges().is_empty():
		var id_name := _safe_card_filename(card.database_id)
		if not names.has(id_name):
			names.append(id_name)
		# v67: id БЕЗ служебного префикса («custom_Mia_Malkova» → «Mia_Malkova»).
		# У копий каталога (Card.setup дублирует данные) resource_path пуст, и
		# папка, названная по файлу карты, находилась только если название
		# совпадало с папкой дословно — картинки атак у таких карт не находились.
		var clean_id := card.database_id.strip_edges()
		for id_prefix in ["custom_", "card_"]:
			if clean_id.begins_with(id_prefix) and clean_id.length() > id_prefix.length():
				clean_id = clean_id.trim_prefix(id_prefix)
				break
		if not clean_id.is_empty():
			var stem_name := _safe_card_filename(clean_id)
			if not names.has(stem_name):
				names.append(stem_name)
	return names

# v69: КЭШ НАЙДЕННОЙ ПАПКИ ОБЛОЖЕК КАРТЫ. Поиск перебирал кандидатов
	# (dir_exists на каждый) плюс проход по корню без учёта регистра — на каждую
	# пересборку плитки. Ключ — варианты имени папки, валидация — mtime КОРНЕВОЙ
	# папки обложек: добавление/удаление/переименование папки карты меняет mtime
	# корня, кэш честно пересматривается. Если mtime корня узнать нельзя — кэш
	# не используется (поведение как раньше).
static var _cover_directory_cache: Dictionary = {}

# v180: КЭШ STAT-ВЫЗОВОВ ПАПОК (TTL 3 с) — для кэша найденной папки обложек
# (get_card_cover_directory) и кэша листингов (_list_cover_images). Сами кэши
# v69 работают, но КАЖДЫЙ вызов заново спрашивал у файловой системы «существует
# ли папка» и «её mtime» — 2 stat на вызов и ещё 2 на каждый листинг. При
# синхронизации кабинета и на каждый удар (get_card_attack_image_paths — до 30
# листингов) это сотни обращений к диску за кадр; на HDD и с антивирусом — пики.
# Теперь папка опрашивается не чаще раза в DIR_STAT_TTL_MSEC (как mtime файлов
# в v147). Собственные записи игры (сохранение, переименование, перенос обложек)
# сбрасывают кэш через invalidate_cover_listing_caches — видны сразу; файлы,
# добавленные снаружи (проводник), — в течение 3 секунд.
static var _dir_stat_cache: Dictionary = {}
const DIR_STAT_TTL_MSEC: int = 3000

static func _cached_dir_stat(os_path: String) -> Array:
	# Запись кэша [mtime: int, exists: bool, probed_at: int] — ТОЛЬКО для чтения.
	# mtime = 0, если папки нет или время узнать нельзя (как без кэша).
	var now := Time.get_ticks_msec()
	var cached: Variant = _dir_stat_cache.get(os_path, null)
	if cached is Array:
		var age := now - int(cached[2])
		if age >= 0 and age < DIR_STAT_TTL_MSEC:
			return cached
	var exists := DirAccess.dir_exists_absolute(os_path)
	var mtime := 0
	if exists:
		var raw_mtime := FileAccess.get_modified_time(os_path)
		mtime = raw_mtime if raw_mtime > 0 else 0
	var record := [mtime, exists, now]
	_dir_stat_cache[os_path] = record
	return record

static func get_card_cover_directory(card: CardData) -> String:
	if card == null:
		return ""
	var folder_names := get_card_cover_folder_names(card)
	var cache_key := "|".join(PackedStringArray(folder_names))
	var root_mtime := 0
	if not cache_key.is_empty():
		var root_os_path := _os_path_for(CARD_COVERS_DIRECTORY)
		# v180: существование и mtime корня — через кэш stat-вызовов папок.
		var root_stat := _cached_dir_stat(root_os_path)
		root_mtime = int(root_stat[0]) if bool(root_stat[1]) else 0
	if root_mtime > 0:
		var cached_entry: Variant = _cover_directory_cache.get(cache_key)
		if cached_entry is Dictionary:
			var cached_record: Dictionary = cached_entry
			if int(cached_record.get("root_mtime", -1)) == root_mtime:
				return str(cached_record.get("directory", ""))
	var directory_path := get_card_cover_directory_uncached(card)
	if root_mtime > 0:
		_cover_directory_cache[cache_key] = {"root_mtime": root_mtime, "directory": directory_path}
	return directory_path

static func get_card_cover_directory_uncached(card: CardData) -> String:
	var folder_names := get_card_cover_folder_names(card)
	for folder_name in folder_names:
		var directory_path := CARD_COVERS_DIRECTORY.path_join(folder_name)
		if _dir_exists_flexible(directory_path):
			return directory_path
	# v67: папка могла быть создана В ДРУГОМ РЕГИСТРЕ («mia_malkova» вместо
	# «Mia_Malkova») — один проход по корню папок обложек без учёта регистра.
	var lowered_names: Dictionary = {}
	for folder_name in folder_names:
		lowered_names[folder_name.strip_edges().to_lower()] = true
	var root_directory := _open_directory_flexible(CARD_COVERS_DIRECTORY)
	if root_directory != null:
		root_directory.list_dir_begin()
		var root_entry := root_directory.get_next()
		while not root_entry.is_empty():
			if root_directory.current_is_dir() and lowered_names.has(root_entry.strip_edges().to_lower()):
				root_directory.list_dir_end()
				return CARD_COVERS_DIRECTORY.path_join(root_entry)
			root_entry = root_directory.get_next()
		root_directory.list_dir_end()
	return ""

static func ensure_card_cover_folders(folder_name: String) -> String:
	# Создаёт папку карты с подпапками 1/2/3 (используется при сохранении карты).
	var clean_name := folder_name.strip_edges()
	if clean_name.is_empty():
		return ""
	var root_error := DirAccess.make_dir_recursive_absolute(_os_path_for(CARD_COVERS_DIRECTORY))
	if root_error != OK and root_error != ERR_ALREADY_EXISTS:
		return ""
	var card_directory := CARD_COVERS_DIRECTORY.path_join(clean_name)
	var card_error := DirAccess.make_dir_recursive_absolute(_os_path_for(card_directory))
	if card_error != OK and card_error != ERR_ALREADY_EXISTS:
		return ""
	for level_name in ["1", "2", "3"]:
		var level_error := DirAccess.make_dir_recursive_absolute(_os_path_for(card_directory.path_join(level_name)))
		if level_error != OK and level_error != ERR_ALREADY_EXISTS:
			return ""
	return card_directory

# v69: КЭШ ЛИСТИНГОВ ПАПОК (обложки/атаки). get_card_auto_cover_path и
	# pick_card_attack_image вызываются на КАЖДУЮ сборку/обновление плитки и на
	# каждый Card.setup: раньше каждый вызов открывал DirAccess ДВАЖДЫ (диск
	# рядом с exe + res://) и сортировал список заново — тысячи обращений к диску
	# на одну синхронизацию кабинета. Список ИМЁН файлов меняется только при
	# добавлении/удалении/переименовании — это ловится по mtime самой папки.
	# Файл, заменённый ПОД ТЕМ ЖЕ ИМЕНЕМ, список не меняет (новая картинка
	# подхватывается через mtime ФАЙЛА в ключе кэша расшифровки), а добавленный
	# снаружи файл меняет mtime папки — листинг перечитывается сразу. Если mtime
	# папки узнать нельзя (0 при существующей папке) — кэш не используется.
static var _cover_listing_cache: Dictionary = {}

static func _list_cover_images(directory_path: String) -> Array[String]:
	var key := str(directory_path)
	var os_path := _os_path_for(directory_path)
	# v180: существование и mtime папки — через кэш stat-вызовов (TTL 3 с).
	var os_exists := false
	var os_mtime := 0
	if os_path != directory_path:
		var os_stat := _cached_dir_stat(os_path)
		os_exists = bool(os_stat[1])
		os_mtime = int(os_stat[0]) if os_exists else 0
	var cacheable := os_mtime > 0 or not os_exists
	var cached_entry: Variant = _cover_listing_cache.get(key)
	if cacheable and cached_entry is Dictionary:
		var cached_record: Dictionary = cached_entry
		if int(cached_record.get("os_mtime", -1)) == os_mtime:
			var cached_paths: Array = cached_record.get("paths", [])
			var cached_result: Array[String] = []
			for cached_path in cached_paths:
				cached_result.append(str(cached_path))
			return cached_result
	var fresh_paths := _list_cover_images_uncached(directory_path)
	if cacheable:
		_cover_listing_cache[key] = {"os_mtime": os_mtime, "paths": fresh_paths}
	return fresh_paths

static func invalidate_cover_listing_caches() -> void:
	# v69: полный сброс кэшей листингов и найденных папок обложек — вызывается
	# при сохранении/переименовании/удалении файлов обложек (страховка на случай
	# одинакового mtime в пределах одной секунды).
	_cover_listing_cache.clear()
	_cover_directory_cache.clear()
	# v147: кэш mtime обложек тоже устарел (файлы менялись).
	_cover_mtime_cache.clear()
	# v180: существование и mtime папок тоже пересмотреть заново.
	_dir_stat_cache.clear()

static func _list_cover_images_uncached(directory_path: String) -> Array[String]:
	# v66: папка читается ИЗ ДВУХ МЕСТ — диск рядом с exe (свежие файлы,
	# видны в ЭКСПОРТЕ) и res:// (упаковано при экспорте). Дубли имён
	# отсекаются; файл на диске имеет приоритет — он свежее. В редакторе
	# оба пути совпадают.
	var image_paths: Array[String] = []
	var seen_names: Dictionary = {}
	var os_path := _os_path_for(directory_path)
	if os_path != directory_path:
		var os_directory := DirAccess.open(os_path)
		if os_directory != null:
			os_directory.list_dir_begin()
			var os_file := os_directory.get_next()
			while not os_file.is_empty():
				if not os_directory.current_is_dir() and not os_file.begins_with("."):
					if COVER_IMAGE_EXTENSIONS.has(os_file.get_extension().to_lower()):
						seen_names[os_file] = true
						image_paths.append(os_path.path_join(os_file))
				os_file = os_directory.get_next()
			os_directory.list_dir_end()
	var directory := DirAccess.open(directory_path)
	if directory != null:
		directory.list_dir_begin()
		var file_name := directory.get_next()
		while not file_name.is_empty():
			if not directory.current_is_dir() and not file_name.begins_with("."):
				if COVER_IMAGE_EXTENSIONS.has(file_name.get_extension().to_lower()) and not seen_names.has(file_name):
					image_paths.append(directory_path.path_join(file_name))
			file_name = directory.get_next()
		directory.list_dir_end()
	# Естественная сортировка без учёта регистра: "по алфавиту" для человека.
	image_paths.sort_custom(func(a: String, b: String) -> bool:
		var comparison := a.get_file().naturalnocasecmp_to(b.get_file())
		return comparison < 0 or (comparison == 0 and a < b)
	)
	return image_paths

static func get_card_level_cover_paths(card: CardData, level: int) -> Array[String]:
	var cover_directory := get_card_cover_directory(card)
	if cover_directory.is_empty():
		return []
	return _list_cover_images(cover_directory.path_join(str(clampi(level, 1, 3))))

static func get_card_death_cover_path(card: CardData) -> String:
	# Обложка смерти лежит прямо в папке карты; берём первую по алфавиту.
	var cover_directory := get_card_cover_directory(card)
	if cover_directory.is_empty():
		return ""
	var death_paths := _list_cover_images(cover_directory)
	return death_paths[0] if not death_paths.is_empty() else ""

static func get_card_auto_cover_path(card: CardData, level: int, use_selected_cover: bool = true, copy_uid: int = 0) -> String:
	# Обложка карты: выбор игрока из комнаты (свой уровень или ниже), иначе
	# первая по алфавиту картинка из папки уровня; пустые папки уровней
	# поднимают поиск к более низким уровням.
	# v31: use_selected_cover = false — предпросмотр редактора показывает
	# папочные обложки уровней, а не выбранную игроком.
	# v57: copy_uid > 0 — сначала СВОЯ обложка копии (кабинет, ПКМ по копии);
	# нет своей — общая обложка карты, затем папочные уровни.
	if card == null:
		return ""
	var cover_directory := get_card_cover_directory(card)
	if cover_directory.is_empty():
		return ""
	var clamped_level := clampi(level, 1, 3)
	var selected_relative := ""
	if use_selected_cover and is_instance_valid(Global):
		if int(copy_uid) > 0:
			selected_relative = Global.get_card_copy_cover(card, int(copy_uid))
		if selected_relative.is_empty():
			selected_relative = Global.get_selected_card_cover(card)
	if not selected_relative.is_empty():
		var selected_level := selected_relative.get_slice("/", 0).to_int()
		var selected_path := cover_directory.path_join(selected_relative)
		if selected_level >= 1 and selected_level <= clamped_level and _file_exists_flexible(selected_path):
			return selected_path
	for folder_level in range(clamped_level, 0, -1):
		var level_paths := _list_cover_images(cover_directory.path_join(str(folder_level)))
		if not level_paths.is_empty():
			return level_paths[0]
	return ""

static func rename_card_cover_folder(old_folder_name: String, new_folder_name: String) -> bool:
	var old_name := old_folder_name.strip_edges()
	var new_name := new_folder_name.strip_edges()
	if old_name.is_empty() or new_name.is_empty() or old_name == new_name:
		return false
	var old_directory := CARD_COVERS_DIRECTORY.path_join(old_name)
	var new_directory := CARD_COVERS_DIRECTORY.path_join(new_name)
	if not _dir_exists_flexible(old_directory):
		return false
	if _dir_exists_flexible(new_directory):
		# Папка с новым именем уже существует — не затираем чужие файлы.
		return false
	var root_error := DirAccess.make_dir_recursive_absolute(_os_path_for(CARD_COVERS_DIRECTORY))
	if root_error != OK and root_error != ERR_ALREADY_EXISTS:
		return false
	# v66: переименование идёт НА ДИСКЕ (в экспорте res:// внутри PCK
	# переименовать нельзя).
	var rename_result := DirAccess.rename_absolute(_os_path_for(old_directory), _os_path_for(new_directory)) == OK
	# v69: mtime папки мог не успеть обновиться (разрешение времени — 1 секунда).
	invalidate_cover_listing_caches()
	return rename_result

static func load_cover_texture(image_path: String, hide_allowed: bool = true) -> Texture2D:
	# Загружает картинку обложки напрямую из файла, без импорта ресурсов.
	# v83: при включённом скрытии картинок карт возвращаем SVG-заглушку (кроме
	# рубашки карты, паков и картинок атак — для них hide_allowed=false).
	if image_path.strip_edges().is_empty():
		return null
	if hide_allowed and card_art_hidden:
		return get_card_placeholder_texture(false)
	# v66: сначала СВЕЖИЙ файл на диске рядом с exe, затем res:// (в экспорте
	# там остаётся упакованная СТАРАЯ версия картинки — из-за этого замённые
	# обложки и тестовые атаки «не менялись» в сборке). Результат КЭШИРУЕТСЯ
	# по пути: пересборка коллекции кабинета больше не расшифровывает одни и
	# те же PNG/JPG заново — это была главная причина «зависаний».
	if image_path.strip_edges().is_empty():
		return null
	var load_path := image_path
	if not FileAccess.file_exists(load_path):
		var os_path := _os_path_for(load_path)
		if FileAccess.file_exists(os_path):
			load_path = os_path
	if not FileAccess.file_exists(load_path):
		return null
	# v67: в ключе кэша — mtime файла. Раньше кэш был «по пути»: картинка,
	# заменённая под ТЕМ ЖЕ именем, отдавалась СТАРАЯ до перезапуска игры
	# (одно из «почему обложки не переключаются»). mtime в ключе — свежая
	# картинка подхватывается сразу, а уже расшифрованные не читаются заново.
	# v180: mtime файла — через кэш на 3 с (cached_cover_mtime, v147): запрос
	# текстуры делали сотни раз за синхронизацию кабинета, каждый — 2 stat.
	var cache_key := image_path + "|" + str(cached_cover_mtime(load_path))
	if _cover_texture_cache.has(cache_key):
		return _cover_texture_cache[cache_key] as Texture2D
	var file := FileAccess.open(load_path, FileAccess.READ)
	if file == null:
		return null
	var bytes := file.get_buffer(file.get_length())
	file.close()
	if bytes.is_empty():
		return null
	var image := Image.new()
	var image_error := ERR_UNAVAILABLE
	match image_path.get_extension().to_lower():
		"png":
			image_error = image.load_png_from_buffer(bytes)
		"jpg", "jpeg":
			image_error = image.load_jpg_from_buffer(bytes)
		"webp":
			image_error = image.load_webp_from_buffer(bytes)
		_:
			return null
	if image_error != OK:
		return null
	# v146: МИПМАПЫ для КРУПНЫХ обложек (отзыв №6 «текст на картинках слишком
	# резкий»): обложка показывается МЕНЬШЕ исходного разрешения — без мипмапов
	# уменьшение «звенит». Мипмапы дают плавную выборку уровня под размер.
	if image.get_width() > 512 or image.get_height() > 768:
		image.generate_mipmaps()
	var texture := ImageTexture.create_from_image(image)
	_cover_texture_cache[cache_key] = texture
	return texture

# v69: МОСТ КЭШЕЙ РАСШИФРОВКИ. Фоновый прогрев обложек (v68) складывает
	# текстуры в _cover_texture_cache, но Card._load_texture_from_path расшифровывал
	# ЗАНОВО в свой отдельный кэш Card._texture_path_cache — предзагрузка для плиток
	# кабинета была бесполезна, первый вход всё равно расшифровывал PNG/JPG на
	# главном потоке. Теперь Card проверяет этот кэш (get_warmup_cover_texture) и
	# складывает сюда свои расшифровки (store_cover_texture_shared): один общий
	# кэш на всю игру, каждая картинка расшифровывается РОВНО ОДИН раз за сессию.
static func get_warmup_cover_texture(raw_path: String, resolved_path: String, mtime_value: int) -> Texture2D:
	if mtime_value <= 0:
		return null
	var resolved_key := resolved_path + "|" + str(mtime_value)
	if _cover_texture_cache.has(resolved_key):
		return _cover_texture_cache[resolved_key] as Texture2D
	if not raw_path.is_empty() and raw_path != resolved_path:
		var raw_key := raw_path + "|" + str(mtime_value)
		if _cover_texture_cache.has(raw_key):
			return _cover_texture_cache[raw_key] as Texture2D
	return null

static func store_cover_texture_shared(raw_path: String, resolved_path: String, mtime_value: int, texture: Texture2D) -> void:
	if texture == null or mtime_value <= 0:
		return
	_cover_texture_cache[resolved_path + "|" + str(mtime_value)] = texture
	if not raw_path.is_empty() and raw_path != resolved_path:
		_cover_texture_cache[raw_path + "|" + str(mtime_value)] = texture

# v147: СЛОВАРНЫЙ ПОИСК КАРТЫ ПО database_id — вместо линейного скана всего
	# каталога (его делали Battle._casino_card_data_by_id на каждого участника
	# команды и Casino._owned_card_by_id на каждую плитку колоды забега).
	# Индекс строится вместе с кэшем каталога и сбрасывается вместе с ним.
static func get_player_card_by_id(card_id: String) -> CardData:
	if not _player_catalogue_ready:
		get_player_cards(true)
	return _player_cards_by_id.get(card_id, null) as CardData

static func get_enemy_card_by_id(card_id: String) -> CardData:
	if not _enemy_catalogue_ready:
		get_enemy_cards(true)
	return _enemy_cards_by_id.get(card_id, null) as CardData

# v147: КЭШ mtime ФАЙЛОВ ОБЛОЖЕК (TTL 3 сек). Сигнатуры плиток кабинета
	# (PlayerRoom._tile_cover_sig_for) опрашивали файловую систему для КАЖДОЙ
	# плитки при КАЖДОЙ синхронизации коллекции (до 5 обращений на плитку с
	# торцами) — на HDD/антивирусе это пики по диску. Кэш держит mtime
	# 3 секунды: внешне заменённая картинка подхватывается при следующем
	# синке, а батарея stat-вызовов в одном кадре исчезает. Полный сброс —
	# вместе с кэшами листингов (сохранение/переименование/удаление обложек).
static var _cover_mtime_cache: Dictionary = {}

static func cached_cover_mtime(path: String) -> int:
	if path.is_empty():
		return 0
	var now := Time.get_ticks_msec()
	var cached: Variant = _cover_mtime_cache.get(path, null)
	if cached is Array and now - int(cached[1]) < 3000:
		return int(cached[0])
	var mtime := 0
	if FileAccess.file_exists(path):
		var raw_mtime := FileAccess.get_modified_time(path)
		mtime = int(raw_mtime) if raw_mtime > 0 else 0
	_cover_mtime_cache[path] = [mtime, now]
	return mtime

# v148: МИПМАПЫ для ЛЮБЫХ крупных картинок проекта — не только обложек карт
# (отзыв №3: «сделай то же самое для остальных изображений»). Порог и механика —
# как у обложек из v146: картинка показывается МЕНЬШЕ исходного разрешения,
# без мипмапов уменьшение «звенит». Пара к хелперу — фильтр
# TEXTURE_FILTER_LINEAR_WITH_MIPMAPS на показывающем узле (места вызова).
static func apply_mipmaps_if_large(image: Image) -> void:
	if image == null or image.is_empty():
		return
	if image.get_width() > 512 or image.get_height() > 768:
		if not image.has_mipmaps():
			image.generate_mipmaps()

# v148: то же для УЖЕ ЗАГРУЖЕННЫХ текстур (в т.ч. импортированных ResourceLoader
# без мипмапов): крупная картинка без мипмапов пересобирается с ними; мелкая и
# уже готовая возвращается как есть. Наличие мипмапов проверяется по Image
# (флаг ImageTexture.has_mipmaps() в 4.7 не отражает данные текстуры).
static func texture_with_mipmaps(texture: Texture2D) -> Texture2D:
	if texture == null:
		return null
	if texture.get_width() <= 512 and texture.get_height() <= 768:
		return texture
	var image := texture.get_image()
	if image == null or image.is_empty():
		return texture
	if image.has_mipmaps():
		# мипмапы уже есть (например, импорт с мипмапами) — не пересобираем
		return texture
	image.generate_mipmaps()
	if not image.has_mipmaps():
		return texture
	var rebuilt := ImageTexture.create_from_image(image)
	return rebuilt if rebuilt != null else texture

# v149: МИПМАПЫ БЕЗ ПОРОГА 512/768 — парный хелпер для картинок, которые
# ВСЕГДА показываются сильно мельче исходника, но сами МЕНЬШЕ порога v146
# (значки модификаторов: исходник ~256px, показ 30-128px в кабинете/магазине/
# наградах боя). Порог из texture_with_mipmaps такие картинки пропускал —
# а уменьшение в 2-8 раз без мипмапов «звенит» так же, как у обложек из v146.
# Вызывающие места: PlayerRoom._load_modifier_icon (значок и призрак),
# Shop._load_modifier_icon (товары), Battle._make_battle_item_reward_row.
static func texture_with_mipmaps_always(texture: Texture2D) -> Texture2D:
	if texture == null:
		return null
	var image := texture.get_image()
	if image == null or image.is_empty():
		return texture
	if image.has_mipmaps():
		# мипмапы уже есть (например, импорт с мипмапами) — не пересобираем
		return texture
	image.generate_mipmaps()
	if not image.has_mipmaps():
		return texture
	var rebuilt := ImageTexture.create_from_image(image)
	return rebuilt if rebuilt != null else texture

static func _file_mtime_safe(path: String) -> int:
	# v67: mtime файла без ошибок в лог (0 — если время узнать нельзя).
	if not FileAccess.file_exists(path):
		return 0
	var modified_time := FileAccess.get_modified_time(path)
	return modified_time if modified_time > 0 else 0

# --- v68: ФОНОВАЯ РАСШИФРОВКА ОБЛОЖЕК КОЛЛЕКЦИИ (потоки) ------------------------
# Первый вход в кабинет / магазин / выбор колоды расшифровывал ВСЕ обложки
# синхронно на главном потоке — экран «замирал» кадрами (каждая расшифровка
# PNG/JPG — десятки миллисекунд, плиток много). Теперь обложки расшифровываются
# В ФОНОВОМ ПОТОКЕ сразу после запуска игры: к открытию кабинета они уже в
# кэше _cover_texture_cache, и плитки строятся мгновенно. Потоки только читают
# файлы и расшифровывают Image; текстуры (GPU) создаёт ГЛАВНЫЙ поток —
# Global._process -> poll_collection_cover_warmup().
static var _cover_warmup_queue: Array = []            # [{key, path, ext}]
static var _cover_warmup_results: Dictionary = {}     # key -> Image
static var _cover_warmup_thread: Thread = null
static var _cover_warmup_mutex := Mutex.new()

# v145: прогрев обложки КОНКРЕТНОГО уровня карты: в кабинете, когда пара копий
# стоит на синих квадратах, обложка СЛЕДУЮЩЕГО уровня греется фоновым потоком
# заранее — «УЛУЧШИТЬ» больше не ждёт расшифровку на главном потоке (это и был
# «лаг» при прокачке, отзыв №2). Механика — как у prime_collection_cover_warmup,
# только для одной карты и одного уровня.
static func prime_card_level_cover_warmup(card: CardData, level: int) -> void:
	if card == null:
		return
	var wanted: Dictionary = {}
	var lvl := clampi(int(level), 1, 3)
	var cover_path := get_card_auto_cover_path(card, lvl)
	if not cover_path.strip_edges().is_empty():
		wanted[cover_path] = true
	var death_path := get_card_death_cover_path(card)
	if not death_path.strip_edges().is_empty():
		wanted[death_path] = true
	if not str(card.image_path).strip_edges().is_empty():
		wanted[str(card.image_path)] = true
	_cover_warmup_mutex.lock()
	for raw_path in wanted.keys():
		var image_path := str(raw_path)
		if image_path.strip_edges().is_empty():
			continue
		var load_path := image_path
		if not FileAccess.file_exists(load_path):
			var os_path := _os_path_for(load_path)
			if FileAccess.file_exists(os_path):
				load_path = os_path
		if not FileAccess.file_exists(load_path):
			continue
		var cache_key := image_path + "|" + str(_file_mtime_safe(load_path))
		if _cover_texture_cache.has(cache_key):
			continue
		var already := false
		for job_variant in _cover_warmup_queue:
			if str((job_variant as Dictionary).get("key", "")) == cache_key:
				already = true
				break
		if already or _cover_warmup_results.has(cache_key):
			continue
		_cover_warmup_queue.append({"key": cache_key, "path": load_path, "ext": image_path.get_extension().to_lower()})
	var thread_alive := _cover_warmup_thread != null and _cover_warmup_thread.is_alive()
	if not thread_alive and _cover_warmup_thread != null:
		_cover_warmup_thread.wait_to_finish()
		_cover_warmup_thread = null
	var jobs_snapshot: Array = []
	if _cover_warmup_thread == null and not _cover_warmup_queue.is_empty():
		jobs_snapshot = _cover_warmup_queue.duplicate()
		_cover_warmup_queue.clear()
	_cover_warmup_mutex.unlock()
	if not jobs_snapshot.is_empty():
		_cover_warmup_thread = Thread.new()
		_cover_warmup_thread.start(_cover_warmup_worker.bind(jobs_snapshot))

static func prime_collection_cover_warmup() -> void:
	# Собирает пути обложек, которых ещё НЕТ в кэше, и ставит их в очередь
	# фоновой расшифровки. Повторные вызовы безопасны: уже поставленное в
	# очередь не дублируется, готовое в кэше пропускается. ПУТИ резолвятся на
	# главном потоке (каталоги/настройки) — в поток уходит чистое чтение файла.
	var wanted: Dictionary = {}
	for card in get_player_cards(true):
		if card == null:
			continue
		var level := 1
		if is_instance_valid(Global):
			level = clampi(int(Global.get_card_progress(card).get("level", 1)), 1, 3)
		var cover_path := get_card_auto_cover_path(card, level)
		if not cover_path.strip_edges().is_empty():
			wanted[cover_path] = true
		var death_path := get_card_death_cover_path(card)
		if not death_path.strip_edges().is_empty():
			wanted[death_path] = true
	var back_path := get_card_back_image_path()
	if not back_path.strip_edges().is_empty():
		wanted[back_path] = true
	_cover_warmup_mutex.lock()
	for raw_path in wanted.keys():
		var image_path := str(raw_path)
		if image_path.strip_edges().is_empty():
			continue
		var load_path := image_path
		if not FileAccess.file_exists(load_path):
			var os_path := _os_path_for(load_path)
			if FileAccess.file_exists(os_path):
				load_path = os_path
		if not FileAccess.file_exists(load_path):
			continue
		var cache_key := image_path + "|" + str(_file_mtime_safe(load_path))
		if _cover_texture_cache.has(cache_key):
			continue
		var already := false
		for job_variant in _cover_warmup_queue:
			if str((job_variant as Dictionary).get("key", "")) == cache_key:
				already = true
				break
		if already or _cover_warmup_results.has(cache_key):
			continue
		_cover_warmup_queue.append({"key": cache_key, "path": load_path, "ext": image_path.get_extension().to_lower()})
	# Поток запускается, если предыдущий уже завершён (и корректно закрыт).
	var jobs_snapshot: Array = []
	var thread_alive := _cover_warmup_thread != null and _cover_warmup_thread.is_alive()
	if not thread_alive and _cover_warmup_thread != null:
		_cover_warmup_thread.wait_to_finish()
		_cover_warmup_thread = null
	if _cover_warmup_thread == null and not _cover_warmup_queue.is_empty():
		jobs_snapshot = _cover_warmup_queue.duplicate()
		_cover_warmup_queue.clear()
	_cover_warmup_mutex.unlock()
	if not jobs_snapshot.is_empty():
		_cover_warmup_thread = Thread.new()
		_cover_warmup_thread.start(_cover_warmup_worker.bind(jobs_snapshot))

# v180: ФОНОВЫЙ ПРОГРЕВ КАРТИНОК АТАК — тот же поток, что и прогрев обложек (v68).
# Картинка атаки расшифровывалась СИНХРОННО на главном потоке В МОМЕНТ УДАРА
# (Battle._apply_attack_photo → load_attack_texture): первая атака каждой
# картинкой — десятки миллисекунд декода PNG посреди анимации (подёргивание
# боя). Теперь на старте боя (Battle._prime_attack_images_for_decks) картинки
# из папок атак карт колоды ставятся в очередь фонового потока; текстуры
# создаёт главный поток (poll_collection_cover_warmup: ≤6 за кадр, 4 мс).
# Ключ совпадает с ключом load_cover_texture (путь + mtime), поэтому к моменту
# удара текстура уже в кэше; не успела — как раньше, синхронно (дубль не создаётся).
# Потолки памяти: не больше ATTACK_WARMUP_MAX_PER_CARD картинок на карту
# (команда + своя папка) и ATTACK_WARMUP_MAX_TOTAL заданий за вызов.
const ATTACK_WARMUP_MAX_PER_CARD: int = 10
const ATTACK_WARMUP_MAX_TOTAL: int = 60
static var _attack_warmup_enqueued: Dictionary = {}

static func prime_attack_images_warmup(card: CardData, team_id: String = "", team_title: String = "") -> void:
	# Собирает картинки атаки карты (папка арта команды — если карта в команде — и
	# её собственная папка attacks) и ставит в очередь фоновой расшифровки.
	# Повторные вызовы безопасны: уже поставленное не дублируется.
	if card == null:
		return
	var roots: Array[String] = []
	var team_root := str(get_team_member_art_directory(card, team_id, team_title)).strip_edges()
	if not team_root.is_empty():
		var team_attacks := team_root.path_join(CARD_ATTACKS_SUBFOLDER)
		if _dir_exists_flexible(team_attacks):
			roots.append(team_attacks)
	for folder_name in get_card_cover_folder_names(card):
		var candidate_directory := get_card_attack_directory(folder_name)
		if not candidate_directory.is_empty() and _dir_exists_flexible(candidate_directory):
			roots.append(candidate_directory)
			break
	var image_paths: Array[String] = []
	for root in roots:
		_collect_attack_warmup_images(root, image_paths, ATTACK_WARMUP_MAX_PER_CARD)
	var jobs: Array = []
	for image_path in image_paths:
		if jobs.size() >= ATTACK_WARMUP_MAX_TOTAL:
			break
		var job := _cover_warmup_job_for(image_path)
		if job.is_empty():
			continue
		var job_key := str(job.get("key", ""))
		if _attack_warmup_enqueued.has(job_key):
			continue
		_attack_warmup_enqueued[job_key] = true
		jobs.append(job)
	if jobs.is_empty():
		return
	# Как в prime_collection_cover_warmup: очередь под мьютексом; поток
	# запускается, только если предыдущий уже завершён (и корректно закрыт),
	# иначе задания дождутся его конца в poll_collection_cover_warmup.
	_cover_warmup_mutex.lock()
	for job in jobs:
		_cover_warmup_queue.append(job)
	var jobs_snapshot: Array = []
	var thread_alive := _cover_warmup_thread != null and _cover_warmup_thread.is_alive()
	if not thread_alive and _cover_warmup_thread != null:
		_cover_warmup_thread.wait_to_finish()
		_cover_warmup_thread = null
	if _cover_warmup_thread == null and not _cover_warmup_queue.is_empty():
		jobs_snapshot = _cover_warmup_queue.duplicate()
		_cover_warmup_queue.clear()
	_cover_warmup_mutex.unlock()
	if not jobs_snapshot.is_empty():
		_cover_warmup_thread = Thread.new()
		_cover_warmup_thread.start(_cover_warmup_worker.bind(jobs_snapshot))

static func _cover_warmup_job_for(image_path: String) -> Dictionary:
	# Задание прогрева для одного файла. Ключ — как в load_cover_texture (путь +
	# mtime), чтобы готовая текстура легла именно в ту запись кэша, которую
	# найдёт load_attack_texture. Уже в кэше / уже в очереди — пустой словарь.
	if image_path.strip_edges().is_empty():
		return {}
	var load_path := image_path
	if not FileAccess.file_exists(load_path):
		var os_path := _os_path_for(load_path)
		if FileAccess.file_exists(os_path):
			load_path = os_path
	if not FileAccess.file_exists(load_path):
		return {}
	var cache_key := image_path + "|" + str(cached_cover_mtime(load_path))
	if _cover_texture_cache.has(cache_key):
		return {}
	var already := false
	_cover_warmup_mutex.lock()
	for queued_job in _cover_warmup_queue:
		if str((queued_job as Dictionary).get("key", "")) == cache_key:
			already = true
			break
	if not already and _cover_warmup_results.has(cache_key):
		already = true
	_cover_warmup_mutex.unlock()
	if already:
		return {}
	return {"key": cache_key, "path": load_path, "ext": image_path.get_extension().to_lower()}

static func _collect_attack_warmup_images(attack_root: String, out_paths: Array[String], limit: int) -> void:
	# Картинки из папки атак карты: подпапки типов (top/front/back/…, raised_defense,
	# traps, flank_heal) — прямо в подпапке (вертикальные, v103), в left/right (v71)
	# и в старых vertical/horizontal (запасное чтение — как в
	# get_card_attack_image_paths). Листинги — только через кэш v69, без записи на диск.
	var entries := _list_directory_entries(attack_root)
	entries.sort()
	for entry in entries:
		if out_paths.size() >= limit:
			return
		var entry_path := attack_root.path_join(entry)
		if not _dir_exists_flexible(entry_path):
			continue
		var candidates: Array[String] = [entry_path]
		for subfolder in [ATTACK_FOLDER_VERTICAL, ATTACK_FOLDER_HORIZONTAL_LEFT, ATTACK_FOLDER_HORIZONTAL_RIGHT, ATTACK_FOLDER_HORIZONTAL]:
			candidates.append(entry_path.path_join(subfolder))
		for candidate in candidates:
			if out_paths.size() >= limit:
				return
			for image_path in _list_cover_images(candidate):
				if out_paths.size() >= limit:
					return
				if not out_paths.has(image_path):
					out_paths.append(image_path)

static func _cover_warmup_worker(jobs: Array) -> void:
	# ФОНОВЫЙ ПОТОК: чтение файла + расшифровка Image (без GPU и дерева сцены).
	for job_variant in jobs:
		var job := job_variant as Dictionary
		var load_path := str(job.get("path", ""))
		var cache_key := str(job.get("key", ""))
		if load_path.is_empty() or cache_key.is_empty():
			continue
		var file := FileAccess.open(load_path, FileAccess.READ)
		if file == null:
			continue
		var bytes := file.get_buffer(file.get_length())
		file.close()
		if bytes.is_empty():
			continue
		var image := Image.new()
		var image_error := ERR_UNAVAILABLE
		match str(job.get("ext", "")):
			"png":
				image_error = image.load_png_from_buffer(bytes)
			"jpg", "jpeg":
				image_error = image.load_jpg_from_buffer(bytes)
			"webp":
				image_error = image.load_webp_from_buffer(bytes)
			_:
				continue
		if image_error != OK:
			continue
		# v148: МИПМАПЫ для крупных обложек генерируются ЗДЕСЬ — В ФОНОВОМ ПОТОКЕ
		# (Image — чистый CPU-объект, дереву сцены не принадлежит). Раньше это
		# делал poll_collection_cover_warmup на ГЛАВНОМ потоке — до 6 вызовов
		# generate_mipmaps за кадр заметно удлиняли загрузку кабинета после v146
		# (отзыв №2). Порог и поведение — как в v146, без изменений.
		if image.get_width() > 512 or image.get_height() > 768:
			image.generate_mipmaps()
		_cover_warmup_mutex.lock()
		_cover_warmup_results[cache_key] = image
		_cover_warmup_mutex.unlock()

static func poll_collection_cover_warmup() -> void:
	# ГЛАВНЫЙ ПОТОК: готовые Image превращаются в текстуры (до 6 за кадр) и
	# попадают в общий кэш обложек. Завершившийся поток сменяется следующим,
	# если в очереди остались пути.
	var created := 0
	# v148: БЮДЖЕТ КАДРА 4 мс (плюс прежний потолок 6 текстур): создание
	# текстур прогрева больше не съедает кадры сборки кабинета.
	var poll_started_msec := float(Time.get_ticks_msec())
	_cover_warmup_mutex.lock()
	var result_keys: Array = _cover_warmup_results.keys()
	_cover_warmup_mutex.unlock()
	for cache_key in result_keys:
		if created >= 6 or float(Time.get_ticks_msec()) - poll_started_msec >= 4.0:
			break
		# v148: обложка УЖЕ в кэше (её успел синхронно расшифровать главный
		# поток — например, плитка кабинета) — текстуру-дубль не создаём.
		if _cover_texture_cache.has(str(cache_key)):
			_cover_warmup_mutex.lock()
			_cover_warmup_results.erase(cache_key)
			_cover_warmup_mutex.unlock()
			continue
		_cover_warmup_mutex.lock()
		var image: Image = _cover_warmup_results.get(cache_key)
		_cover_warmup_results.erase(cache_key)
		_cover_warmup_mutex.unlock()
		if image == null:
			continue
		# v146/v148: мипмапы крупных обложек теперь генерирует ФОНОВЫЙ поток
		# (_cover_warmup_worker) — здесь только создание текстуры; мипмапы уже
		# внутри Image, create_from_image сохраняет их.
		var texture := ImageTexture.create_from_image(image)
		if texture != null:
			_cover_texture_cache[str(cache_key)] = texture
		created += 1
	if _cover_warmup_thread != null and not _cover_warmup_thread.is_alive():
		_cover_warmup_thread.wait_to_finish()
		_cover_warmup_thread = null
		var pending: Array = []
		_cover_warmup_mutex.lock()
		if not _cover_warmup_queue.is_empty():
			pending = _cover_warmup_queue.duplicate()
			_cover_warmup_queue.clear()
		_cover_warmup_mutex.unlock()
		if not pending.is_empty():
			_cover_warmup_thread = Thread.new()
			_cover_warmup_thread.start(_cover_warmup_worker.bind(pending))

# -----------------------------------------------------------------------------
# v61: СИСТЕМА КАРТИНОК АТАК. v65: ВСЕ ИМЕНА ПАПОК — АНГЛИЙСКИЕ.
# Папка картинок атаки КОНКРЕТНОЙ карты лежит ВНУТРИ её папки обложек:
# assets/Pics/Cards/<Карта>/attacks (раньше — общая assets/Pics/Attacks/<Карта>,
# ещё раньше — «атаки» с русскими подпапками; и то и другое переезжает
# автоматически при первом запуске). Внутри — подпапки по ТИПУ атаки.
# v103: подпапки «vertical» и «horizontal» УБРАНЫ, схема папки типа:
#
#   assets/Pics/Cards/<Карта>/attacks/
#       top/*.png          — ВЕРТИКАЛЬНЫЕ картинки (прямо в папке типа)
#       top/left/*.png     — горизонтальные, поворот ВЛЕВО (−90°)
#       top/right/*.png    — горизонтальные, поворот ВПРАВО (+90°)
#       back/…  front/…  top+front/…  back+front/…  top+back/…  all/… — так же
#       raised_defense/   — картинки ПОДНЯТОЙ ЗАЩИТЫ
#       traps/            — картинки ЛОВУШЕК
#       flank_heal/       — картинки ТЫЛОВОГО ЛЕЧЕНИЯ (фланговая атака)
#
# Во время анимации картинка выбирается СЛУЧАЙНО из существующих картинок
# подходящей папки: для действий — из СВОЕЙ папки; если она пуста — по одной
# зоне из набора; если и там пусто — рекурсивный поиск по всей папке attacks
# (картинку, положенную в любое место, игра найдёт); совсем пусто —
# остаётся стандартная обложка карты. Горизонтальная картинка означает, что
# карта ПОВОРАЧИВАЕТСЯ на 90° на время анимации (Battle.gd): left — против
# часовой (−90°), right — по часовой (+90°).
# ФАЙЛЫ СО СТАРОЙ СХЕМЫ ПЕРЕНОСЯТСЯ АВТОМАТИЧЕСКИ (не удаляются):
# вертикальные из «vertical» поднимаются в папку типа, картинки
# «horizontal/left» переезжают в «left», «horizontal/right» — в «right»,
# картинки прямо в «horizontal» — в «right» (прежнее правило поворота);
# опустевшие папки vertical/horizontal убираются. См.
# _flatten_attack_orientation_folders; создание папок —
# _ensure_unified_card_attack_folders / ensure_card_attack_folders.
# -----------------------------------------------------------------------------
const CARD_ATTACKS_SUBFOLDER := "attacks"
# v64: старое место папок атак (общая папка); используется только для
# переноса содержимого в папки обложек.
const LEGACY_CARD_ATTACKS_DIRECTORY := "res://assets/Pics/Attacks"
const ATTACK_FOLDER_TOP := "top"
const ATTACK_FOLDER_BACK := "back"
const ATTACK_FOLDER_FRONT := "front"
const ATTACK_FOLDER_TOP_FRONT := "top+front"
const ATTACK_FOLDER_BACK_FRONT := "back+front"
const ATTACK_FOLDER_TOP_BACK := "top+back"
const ATTACK_FOLDER_ALL := "all"
# v103: СТАРЫЕ подпапки vertical/horizontal БОЛЬШЕ НЕ СОЗДАЮТСЯ и не
# используются в новой схеме — имена остались для ЧТЕНИЯ старого расклада
# (пока перенос не завершён) и для самого переноса файлов.
const ATTACK_FOLDER_VERTICAL := "vertical"
const ATTACK_FOLDER_HORIZONTAL := "horizontal"
# v71: подпапки НАПРАВЛЕНИЯ горизонтального поворота: карта может ложиться
# на бок ВПРАВО (+90°, «right») или ВЛЕВО (−90°, «left»). Картинки берутся
# из подпапки, соответствующей фактическому направлению поворота.
const ATTACK_FOLDER_HORIZONTAL_LEFT := "left"
const ATTACK_FOLDER_HORIZONTAL_RIGHT := "right"
# v65: папки картинок ДЕЙСТВИЙ (не привязаны к зонам атаки): поднятая
# защита, ловушки, тыловое лечение (фланговая атака перка HEAL_AS_FLANK).
const ATTACK_FOLDER_RAISED_DEFENSE := "raised_defense"
const ATTACK_FOLDER_TRAPS := "traps"
const ATTACK_FOLDER_FLANK_HEAL := "flank_heal"
const ATTACK_ACTION_FOLDERS: Array[String] = [
	ATTACK_FOLDER_RAISED_DEFENSE, ATTACK_FOLDER_TRAPS, ATTACK_FOLDER_FLANK_HEAL
]
# v65: старые имена папок атак → новые английские. Русские имена v61–v64
# и имена с подчёркиванием из общей папки assets/Pics/Attacks (до v61)
# переименовываются при первом запуске (_rename_attack_folders_to_english),
# при конфликте имён содержимое папок сливается — картинки не теряются.
const ATTACK_FOLDER_RENAME_MAP := {
	"атаки": "attacks",
	"верхняя": "top",
	"задняя": "back",
	"передняя": "front",
	"верхняя+передняя": "top+front",
	"задняя+передняя": "back+front",
	"верхняя+задняя": "top+back",
	"все защиты": "all",
	"вертикальная": "vertical",
	"горизонтальная": "horizontal",
	"top_front": "top+front",
	"back_front": "back+front",
	"top_back": "top+back",
}
const ATTACK_COMBO_FOLDERS: Array[String] = [
	ATTACK_FOLDER_TOP, ATTACK_FOLDER_BACK, ATTACK_FOLDER_FRONT,
	ATTACK_FOLDER_TOP_FRONT, ATTACK_FOLDER_BACK_FRONT, ATTACK_FOLDER_TOP_BACK,
	ATTACK_FOLDER_ALL
]

static func _attack_zones_priority(zone: String) -> int:
	# Порядок зон при сборке имени комбинированной папки: верхняя, передняя, задняя.
	match zone:
		"top":
			return 0
		"front":
			return 1
		"back":
			return 2
	return 3

static func get_attack_folder_name_for_zones(zones: Array) -> String:
	# zones — список зон атаки ("top"/"front"/"back"): одна зона даёт простую
	# папку, две — комбинированную, все три — «все защиты».
	var unique_zones: Array[String] = []
	for zone_variant in zones:
		var zone := str(zone_variant)
		if not unique_zones.has(zone):
			unique_zones.append(zone)
	if unique_zones.is_empty() or unique_zones.size() >= 3:
		return ATTACK_FOLDER_ALL
	unique_zones.sort_custom(func(a: String, b: String) -> bool:
		return _attack_zones_priority(a) < _attack_zones_priority(b))
	if unique_zones.size() == 1:
		match unique_zones[0]:
			"top":
				return ATTACK_FOLDER_TOP
			"back":
				return ATTACK_FOLDER_BACK
			"front":
				return ATTACK_FOLDER_FRONT
		return ATTACK_FOLDER_ALL
	var names: Array[String] = []
	for zone in unique_zones:
		match zone:
			"top":
				names.append(ATTACK_FOLDER_TOP)
			"back":
				names.append(ATTACK_FOLDER_BACK)
			"front":
				names.append(ATTACK_FOLDER_FRONT)
	return "+".join(names)

static func get_card_attack_directory(folder_name: String) -> String:
	# v64: папка картинок атаки КОНКРЕТНОЙ карты — ВНУТРИ её папки обложек:
	# assets/Pics/Cards/<Карта>/атаки. Пустая строка — имя карты пустое.
	var clean_name := folder_name.strip_edges()
	if clean_name.is_empty():
		return ""
	return CARD_COVERS_DIRECTORY.path_join(clean_name).path_join(CARD_ATTACKS_SUBFOLDER)

static func ensure_card_attack_folders(folder_name: String) -> String:
	# Создаёт папку атак карты (ВНУТРИ папки обложек) со всеми 7 типами
	# атаки × 2 ориентации. Используется при запуске (для всех карт) и при
	# сохранении карты.
	var clean_name := folder_name.strip_edges()
	if clean_name.is_empty():
		return ""
	# v64: папка атак живёт внутри папки обложек карты — обложки и картинки
	# атаки одной карты стоят рядом, переименование карты переносит всё сразу.
	ensure_card_cover_folders(clean_name)
	var card_directory := get_card_attack_directory(clean_name)
	if card_directory.is_empty():
		return ""
	var card_error := DirAccess.make_dir_recursive_absolute(_os_path_for(card_directory))
	if card_error != OK and card_error != ERR_ALREADY_EXISTS:
		return ""
	# v103: перенос картинок со СТАРОЙ схемы (vertical/horizontal) на новую
	# (файлы только переезжают, ничего не удаляется; опустевшие папки убираются).
	_flatten_attack_orientation_folders(card_directory)
	for combo_name in ATTACK_COMBO_FOLDERS:
		# v103: в папке типа создаются только подпапки НАПРАВЛЕНИЯ поворота
		# left/right; папок vertical/horizontal больше нет.
		for direction_name in [ATTACK_FOLDER_HORIZONTAL_LEFT, ATTACK_FOLDER_HORIZONTAL_RIGHT]:
			var direction_error := DirAccess.make_dir_recursive_absolute(_os_path_for(card_directory.path_join(combo_name).path_join(direction_name)))
			if direction_error != OK and direction_error != ERR_ALREADY_EXISTS:
				return ""
	# v65: папки картинок действий (поднятая защита/ловушки/тыловое лечение).
	for action_name in ATTACK_ACTION_FOLDERS:
		var action_error := DirAccess.make_dir_recursive_absolute(_os_path_for(card_directory.path_join(action_name)))
		if action_error != OK and action_error != ERR_ALREADY_EXISTS:
			return ""
	# v65: README со схемой папки — кладётся один раз (скан картинок его игнорирует).
	_write_attack_folder_readme(card_directory)
	return card_directory

static func _ensure_unified_card_attack_folders() -> void:
	# Для каждого файла карты в GameData/Cards существует папка картинок
	# атак assets/Pics/Cards/<имя карты>/атаки — создаём недостающие.
	var directory_path := _unified_card_directory()
	var directory := DirAccess.open(directory_path)
	if directory == null:
		return
	for file_name in DirAccess.get_files_at(directory_path):
		if not str(file_name).ends_with(".tres"):
			continue
		var base_name := str(file_name).get_basename()
		_migrate_legacy_card_attack_folder(base_name)
		# v65: русские имена папок (атаки/верхняя/вертикальная...) → английские.
		_rename_attack_folders_to_english(base_name)
		ensure_card_attack_folders(base_name)

static func _migrate_legacy_card_attack_folder(folder_name: String) -> void:
	# v64/v65: перенос содержимого СТАРОЙ папки атак assets/Pics/Attacks/<Карта>
	# в папку обложек (assets/Pics/Cards/<Карта>/attacks). v65: перенос
	# ПОФАЙЛОВЫЙ (merge) вместо разового rename всей папки — раньше картинки,
	# положенные в старую папку ПОСЛЕ первого запуска (когда новая уже
	# существовала), не находились: игра читала только новую. Имена подпапок
	# переводятся по ATTACK_FOLDER_RENAME_MAP (русские и до-v61 с
	# подчёркиваниями). Пустые папки в assets/Pics/Attacks подчищаются; саму
	# общую папку после запуска можно удалить вручную.
	var legacy_directory := LEGACY_CARD_ATTACKS_DIRECTORY.path_join(folder_name)
	if not _dir_exists_flexible(legacy_directory):
		return
	var target_directory := get_card_attack_directory(folder_name)
	if target_directory.is_empty():
		return
	ensure_card_cover_folders(folder_name)
	DirAccess.make_dir_recursive_absolute(_os_path_for(target_directory))
	_merge_attack_directory_contents(legacy_directory, target_directory)
	_remove_empty_directory(legacy_directory)

static func _merge_attack_directory_contents(source_directory: String, target_directory: String) -> void:
	# v65: рекурсивно переносит содержимое source в target (папки сливаются,
	# файлы не перезаписываются: остаётся НОВЫЙ файл). Имена папок переводятся
	# по ATTACK_FOLDER_RENAME_MAP; README и служебные файлы не переносятся.
	# v66: открытие и через res://, и на диске (в экспорте — диск рядом с exe).
	var directory := _open_directory_flexible(source_directory)
	if directory == null:
		return
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if not entry.begins_with("."):
			var entry_name := entry
			if ATTACK_FOLDER_RENAME_MAP.has(entry):
				entry_name = str(ATTACK_FOLDER_RENAME_MAP[entry])
			var source_path := source_directory.path_join(entry)
			var target_path := target_directory.path_join(entry_name)
			if directory.current_is_dir():
				DirAccess.make_dir_recursive_absolute(_os_path_for(target_path))
				_merge_attack_directory_contents(source_path, target_path)
			else:
				var lowered := entry_name.to_lower()
				var is_service_file := lowered == "readme.txt" or lowered.ends_with(".import")
				if not is_service_file and not _file_exists_flexible(target_path):
					# v66: перенос КОПИРОВАНИЕМ (не rename): работает и ИЗ PCK
					# экспорта, откуда переименование невозможно.
					_copy_file_portable(source_path, target_path)
		entry = directory.get_next()
	directory.list_dir_end()

static func _remove_empty_directory(directory_path: String) -> void:
	# v65: удаляет папку, если она (и все её подпапки) пуста.
	var directory := _open_directory_flexible(directory_path)
	if directory == null:
		return
	var has_content := false
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		var entry_path := directory_path.path_join(entry)
		if directory.current_is_dir():
			_remove_empty_directory(entry_path)
		if _dir_exists_flexible(entry_path) or _file_exists_flexible(entry_path):
			has_content = true
		entry = directory.get_next()
	directory.list_dir_end()
	if not has_content:
		# v66: удаляем только НА ДИСКЕ (PCK экспорта не изменяется).
		DirAccess.remove_absolute(_os_path_for(directory_path))

static func _rename_attack_folders_to_english(folder_name: String) -> void:
	# v65: русские имена папок атак (атаки/верхняя/задняя/передняя/
	# вертикальная/горизонтальная/все защиты...) и старые имена с
	# подчёркиваниями (top_front/back_front/top_back) переименовываются в
	# английские по всему дереву папки карты (атаки → attacks, типы зон,
	# ориентации). Картинки не теряются: при конфликте имён содержимое
	# сливается. Уже английские имена не трогаются.
	var card_directory := CARD_COVERS_DIRECTORY.path_join(folder_name)
	if not _dir_exists_flexible(card_directory):
		return
	_rename_attack_child_folders(card_directory)

static func _rename_attack_child_folders(directory_path: String) -> void:
	# v65: один проход рекурсивного переименования детей по
	# ATTACK_FOLDER_RENAME_MAP (сначала углубление — пути детей считаются
	# от текущих имён, потом переименование самих детей).
	var directory := DirAccess.open(directory_path)
	if directory == null:
		return
	var child_directories: Array[String] = []
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if directory.current_is_dir() and not entry.begins_with("."):
			child_directories.append(entry)
		entry = directory.get_next()
	directory.list_dir_end()
	for child_name in child_directories:
		_rename_attack_child_folders(directory_path.path_join(child_name))
	for child_name in child_directories:
		if not ATTACK_FOLDER_RENAME_MAP.has(child_name):
			continue
		var source_path := directory_path.path_join(child_name)
		var target_path := directory_path.path_join(str(ATTACK_FOLDER_RENAME_MAP[child_name]))
		if _dir_exists_flexible(target_path):
			_merge_attack_directory_contents(source_path, target_path)
			_remove_empty_directory(source_path)
		else:
			# v66: переименование НА ДИСКЕ (в экспорте res:// в PCK).
			DirAccess.rename_absolute(_os_path_for(source_path), _os_path_for(target_path))

# -----------------------------------------------------------------------------
# v103: ПЕРЕНОС ФАЙЛОВ НА НОВУЮ СХЕМУ (без vertical/horizontal). Выполняется
# при запуске для папок атак всех карт и участников команд, а также при
# сохранении карты в редакторе. ФАЙЛЫ НЕ УДАЛЯЮТСЯ — ТОЛЬКО ПЕРЕНОСЯТСЯ:
#   <тип>/vertical/*         → <тип>/*          (вертикальные картинки)
#   <тип>/horizontal/left/*  → <тип>/left/*     (поворот ВЛЕВО, −90°)
#   <тип>/horizontal/right/* → <тип>/right/*    (поворот ВПРАВО, +90°)
#   <тип>/horizontal/*       → <тип>/right/*    (картинка прямо в horizontal
#                                               считалась поворотом ВПРАВО)
# Служебные файлы (.import, README.txt) не переносятся; осиротевшие .import
# (картинка уже уехала) убираются, опустевшие папки vertical/horizontal
# удаляются. При конфликте имён файл не затирается: добавляется «_1», «_2»…
# -----------------------------------------------------------------------------
static func _flatten_attack_orientation_folders(attacks_directory: String) -> void:
	var moved_any := false
	for combo_name in ATTACK_COMBO_FOLDERS:
		var combo_directory := attacks_directory.path_join(combo_name)
		if not _dir_exists_flexible(combo_directory):
			continue
		# Записи папки типа собираются ДО переносов (см. _list_directory_entries).
		for entry_name in _list_directory_entries(combo_directory):
			var entry_path := combo_directory.path_join(entry_name)
			if not _dir_exists_flexible(entry_path):
				continue
			# vertical/* (и старое русское имя) — вертикальные картинки:
			# поднимаются в папку типа.
			if _is_vertical_folder_name(entry_name):
				moved_any = _move_directory_files_flat(entry_path, combo_directory) or moved_any
				_remove_orphan_import_files(entry_path)
				_remove_empty_directory(entry_path)
			# horizontal/* (и старое русское имя): left|right|прочее → left/right.
			elif _is_horizontal_attack_folder(entry_name):
				moved_any = _move_horizontal_folder_flat(entry_path, combo_directory) or moved_any
				_remove_orphan_import_files(entry_path)
				_remove_empty_directory(entry_path)
	if moved_any:
		# кэши листингов папок сбрасываются — новые места видны сразу.
		invalidate_cover_listing_caches()

static func _is_vertical_folder_name(folder_name: String) -> bool:
	# v103: имя папки означает ВЕРТИКАЛЬНУЮ ориентацию (новое и старое
	# русское написание) — её картинки поднимаются в папку типа.
	var lowered := folder_name.strip_edges().to_lower()
	return lowered == ATTACK_FOLDER_VERTICAL or lowered == "вертикальная"

static func _move_horizontal_folder_flat(horizontal_directory: String, combo_directory: String) -> bool:
	var moved_any := false
	var entries := _list_directory_entries(horizontal_directory)
	if entries.is_empty():
		return false
	for entry_name in entries:
		var entry_path := horizontal_directory.path_join(entry_name)
		if _dir_exists_flexible(entry_path):
			var direction := ""
			if _is_horizontal_left_folder(entry_name):
				direction = ATTACK_FOLDER_HORIZONTAL_LEFT
			elif _is_horizontal_right_folder(entry_name):
				direction = ATTACK_FOLDER_HORIZONTAL_RIGHT
			if direction.is_empty():
				# Неизвестная подпапка внутри horizontal — её картинки тоже
				# горизонтальные: поворот ВПРАВО (прежнее правило для картинок
				# прямо в horizontal).
				direction = ATTACK_FOLDER_HORIZONTAL_RIGHT
			var target_directory := combo_directory.path_join(direction)
			moved_any = _move_directory_files_flat(entry_path, target_directory) or moved_any
			_remove_orphan_import_files(entry_path)
			_remove_empty_directory(entry_path)
		elif _is_image_service_file(entry_name) or not COVER_IMAGE_EXTENSIONS.has(entry_name.get_extension().to_lower()):
			# Служебные файлы и посторонние файлы не трогаются.
			pass
		else:
			# Картинка ПРЯМО в horizontal — поворот ВПРАВО (правило v71).
			var right_directory := combo_directory.path_join(ATTACK_FOLDER_HORIZONTAL_RIGHT)
			DirAccess.make_dir_recursive_absolute(_os_path_for(right_directory))
			moved_any = _move_file_flat(entry_path, right_directory) or moved_any
	return moved_any

static func _list_directory_entries(directory_path: String) -> Array[String]:
	# v103: список записей папки собирается ЦЕЛИКОМ ДО любых изменений —
	# перенос файлов во время чтения папки может пропустить записи.
	var entries: Array[String] = []
	var directory := _open_directory_flexible(directory_path)
	if directory == null:
		return entries
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if not entry.begins_with("."):
			entries.append(entry)
		entry = directory.get_next()
	directory.list_dir_end()
	return entries

static func _move_directory_files_flat(source_directory: String, target_directory: String) -> bool:
	# Все картинки из source (включая лежащие в её подпапках) переезжают
	# ПРЯМО в target; имена конфликтов не затираются («_1», «_2»…).
	var moved_any := false
	var entries := _list_directory_entries(source_directory)
	if entries.is_empty():
		return false
	DirAccess.make_dir_recursive_absolute(_os_path_for(target_directory))
	for entry_name in entries:
		var entry_path := source_directory.path_join(entry_name)
		if _dir_exists_flexible(entry_path):
			moved_any = _move_directory_files_flat(entry_path, target_directory) or moved_any
			_remove_orphan_import_files(entry_path)
			_remove_empty_directory(entry_path)
		elif _is_image_service_file(entry_name):
			pass
		elif COVER_IMAGE_EXTENSIONS.has(entry_name.get_extension().to_lower()):
			moved_any = _move_file_flat(entry_path, target_directory) or moved_any
	return moved_any

static func _move_file_flat(source_path: String, target_directory: String) -> bool:
	# Перенос ОДНОГО файла (копия + удаление исходника на диске, как у
	# v66-миграций; из PCK экспорта исходник удалить нельзя — там остаётся).
	var file_name := str(source_path).get_file()
	if file_name.is_empty():
		return false
	var target_path := target_directory.path_join(file_name)
	if _file_exists_flexible(target_path):
		# Файл с таким именем уже есть — НЕ затираем: суффикс «_1», «_2»…
		var base_name := file_name.get_basename()
		var extension := file_name.get_extension()
		var suffix := 1
		while suffix < 100000 and _file_exists_flexible(target_path):
			var candidate_name := base_name + "_" + str(suffix)
			if not extension.is_empty():
				candidate_name = candidate_name + "." + extension
			var candidate_path := target_directory.path_join(candidate_name)
			if not _file_exists_flexible(candidate_path):
				target_path = candidate_path
			suffix += 1
		if _file_exists_flexible(target_path):
			# Практически недостижимо (100000 имён занято) — страховка от
			# затирания: суффикс из случайного числа.
			target_path = target_directory.path_join(base_name + "_" + str(randi() % 1000000) + ("." + extension if not extension.is_empty() else ""))
	_copy_file_portable(source_path, target_path)
	return _file_exists_flexible(target_path)

static func _is_image_service_file(file_name: String) -> bool:
	# Служебные файлы папок картинок: README и метаданные импорта Godot.
	var lowered := str(file_name).to_lower()
	return lowered == "readme.txt" or lowered.ends_with(".import")

static func _remove_orphan_import_files(directory_path: String) -> void:
	# .import-файл без своей картинки (картинка уже переехала) удаляется —
	# иначе папка не считается пустой и не убирается. Картинки не трогаются.
	for import_name in _list_directory_entries(directory_path):
		if not str(import_name).to_lower().ends_with(".import"):
			continue
		# v103: ".import" — 7 символов в конце имени.
		var image_name := str(import_name).substr(0, str(import_name).length() - 7)
		if not _file_exists_flexible(directory_path.path_join(image_name)):
			DirAccess.remove_absolute(_os_path_for(directory_path.path_join(import_name)))

static func _write_attack_folder_readme(card_directory: String) -> void:
	# v65: README.txt со схемой папки атак. v103: схема БЕЗ vertical/horizontal;
	# старый README перезаписывается новым текстом (маркер «СХЕМА ПАПКИ v103»).
	var readme_path := card_directory.path_join("README.txt")
	if FileAccess.file_exists(readme_path):
		var existing := FileAccess.open(_os_path_for(readme_path), FileAccess.READ)
		if existing != null:
			var existing_text := existing.get_as_text()
			existing.close()
			if existing_text.contains("СХЕМА ПАПКИ v103"):
				return
	var lines: Array[String] = [
		"ПАПКА КАРТИНОК АТАК И ДЕЙСТВИЙ ЭТОЙ КАРТЫ (assets/Pics/Cards/<Карта>/attacks)",
		"СХЕМА ПАПКИ v103",
		"",
		"АТАКИ ПО ЗОНАМ ЗАЩИТЫ (папки типов атаки):",
		"  top         — атака в ВЕРХНЮЮ защиту",
		"  front       — атака в ПЕРЕДНЮЮ защиту",
		"  back        — атака в ЗАДНЮЮ защиту",
		"  top+front   — верхняя+передняя",
		"  back+front  — задняя+передняя",
		"  top+back    — верхняя+задняя",
		"  all         — все защиты сразу",
		"",
		"ВНУТРИ ПАПКИ ТИПА (пример для top; в остальных так же):",
		"  top/*.png        — ВЕРТИКАЛЬНЫЕ картинки (прямо в папке типа);",
		"  top/left/*.png   — ГОРИЗОНТАЛЬНЫЕ, поворот ВЛЕВО (−90°);",
		"  top/right/*.png  — ГОРИЗОНТАЛЬНЫЕ, поворот ВПРАВО (+90°).",
		"",
		"Папок vertical и horizontal больше НЕТ: то, что лежало в vertical,",
		"теперь лежит ПРЯМО в папке типа, а left/right поднялись из horizontal.",
		"Игра перенесла файлы сама при запуске — ничего не удалено.",
		"",
		"ДЕЙСТВИЯ (свои папки, зоны не важны):",
		"  raised_defense — ПОДНЯТАЯ ЗАЩИТА (контратака верхней защиты)",
		"  traps          — ЛОВУШКИ",
		"  flank_heal     — ТЫЛОВОЕ ЛЕЧЕНИЕ (фланговая атака)",
		"",
		"Подходят png/jpg/jpeg/webp. Во время анимации показывается одна",
		"случайная картинка из подходящей папки. Новые картинки подхватываются",
		"сразу — перезапуск не нужен (но добавлять их надо в РЕДАКТОРЕ: в",
		"экспортированной сборке новые файлы не видны).",
	]
	var file := FileAccess.open(_os_path_for(readme_path), FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(lines) + "\n")

static func get_card_attack_image_paths(card: CardData, zones: Array, preferred_folder: String = "", team_art_root: String = "") -> Dictionary:
	# Возвращает {"vertical": [...], "horizontal": [...]} — списки путей к
	# картинкам атаки для набора зон. Папка выбирается точным набором зон;
	# если точная папка пуста, картинки ищутся по ОДНОЙ зоне из набора
	# (первая непустая). v65: preferred_folder — папка ДЕЙСТВИЯ
	# («raised_defense»/«traps»/«flank_heal»): проверяется ПЕРВОЙ, зоны —
	# только запасные варианты. v65: картинка, положенная прямо в папку типа
	# (мимо vertical/horizontal), тоже играется — считается вертикальной;
	# если пусто ВЕЗДЕ — рекурсивный поиск по всей папке attacks.
	# Отсутствие картинок — пустой словарь: бой оставит стандартную обложку.
	# v71: horizontal_left / horizontal_right — пулы картинок НАПРАВЛЕНИЯ
	# поворота (подпапки horizontal/left и horizontal/right). Ключ "horizontal"
	# оставлен как объединение (совместимость с предыдущими версиями).
	var result := {"vertical": [], "horizontal": [], "horizontal_left": [], "horizontal_right": []}
	if card == null:
		return result
	var folder_names := get_card_cover_folder_names(card)
	var attack_combos: Array[String] = []
	var clean_preferred := preferred_folder.strip_edges()
	if not clean_preferred.is_empty():
		attack_combos.append(clean_preferred)
	var exact_combo := get_attack_folder_name_for_zones(zones)
	if not exact_combo.is_empty():
		attack_combos.append(exact_combo)
	# Запасные папки по отдельным зонам из набора.
	for zone_variant in zones:
		var zone_folder := get_attack_folder_name_for_zones([zone_variant])
		if not attack_combos.has(zone_folder):
			attack_combos.append(zone_folder)
	# v64: папка атак ЭТОЙ карты — assets/Pics/Cards/<Карта>/attacks (внутри
	# папки обложек; перебор имён оставлен для предпросмотра редактора,
	# где папка карты может называться по id).
	# v67: корни поиска — по ПРИОРИТЕТУ: сначала папка арта КОМАНДЫ
	# (Teams/<Команда>/<Участник>/attacks — «приоритет обложек команды»),
	# затем обычная папка attacks самой карты.
	var attack_roots: Array[String] = []
	var clean_team_root := str(team_art_root).strip_edges()
	if not clean_team_root.is_empty():
		var team_attacks_directory := clean_team_root.path_join(CARD_ATTACKS_SUBFOLDER)
		if _dir_exists_flexible(team_attacks_directory):
			attack_roots.append(team_attacks_directory)
	for folder_name in folder_names:
		var candidate_directory := get_card_attack_directory(folder_name)
		if not candidate_directory.is_empty() and _dir_exists_flexible(candidate_directory):
			attack_roots.append(candidate_directory)
			break
	if attack_roots.is_empty():
		return result
	for attack_root in attack_roots:
		for combo_name in attack_combos:
			var combo_directory := attack_root.path_join(combo_name)
			if not _dir_exists_flexible(combo_directory):
				continue
			# v103: картинки ПРЯМО в папке типа — ВЕРТИКАЛЬНЫЕ (плюс запасное
			# чтение старой подпапки vertical, если перенос ещё не дошёл до неё).
			var vertical := _list_cover_images(combo_directory)
			for legacy_path in _list_cover_images(combo_directory.path_join(ATTACK_FOLDER_VERTICAL)):
				if not vertical.has(legacy_path):
					vertical.append(legacy_path)
			# v103: направления горизонтального поворота — подпапки left/right
			# ПРЯМО в папке типа; старое место (horizontal/left, horizontal/right)
			# читается как запасное, пока файлы не перенесены.
			var horizontal_directory := combo_directory.path_join(ATTACK_FOLDER_HORIZONTAL)
			var horizontal_left := _list_cover_images(combo_directory.path_join(ATTACK_FOLDER_HORIZONTAL_LEFT))
			var horizontal_right := _list_cover_images(combo_directory.path_join(ATTACK_FOLDER_HORIZONTAL_RIGHT))
			for legacy_path in _list_cover_images(horizontal_directory.path_join(ATTACK_FOLDER_HORIZONTAL_LEFT)):
				if not horizontal_left.has(legacy_path):
					horizontal_left.append(legacy_path)
			for legacy_path in _list_cover_images(horizontal_directory.path_join(ATTACK_FOLDER_HORIZONTAL_RIGHT)):
				if not horizontal_right.has(legacy_path):
					horizontal_right.append(legacy_path)
			# Картинки ПРЯМО в horizontal (старый расклад до v71) — считаем ПРАВЫМ
			# поворотом (+90°, прежнее поведение), только если right пуст.
			var horizontal_loose := _list_cover_images(horizontal_directory)
			if horizontal_right.is_empty():
				horizontal_right = horizontal_loose
			var horizontal_all: Array = []
			horizontal_all.append_array(horizontal_left)
			horizontal_all.append_array(horizontal_right)
			if not vertical.is_empty() or not horizontal_all.is_empty():
				result["vertical"] = vertical
				result["horizontal"] = horizontal_all
				result["horizontal_left"] = horizontal_left
				result["horizontal_right"] = horizontal_right
				return result
	# v65: последний шанс — рекурсивный сбор по ВСЕЙ папке attacks (кроме
	# папок действий на верхнем уровне: их картинки играют только в своих
	# анимациях). Горизонтальной считается картинка, у которой в пути есть
	# папка «horizontal»/«горизонтальная». v67: рекурсия по КАЖДОМУ корню —
	# сначала по папке команды, затем по папке карты.
	# v72: в запасном рекурсивном поиске разрешены только папки защит
	# ТЕКУЩЕГО набора (и универсальная «all»): картинка другой защиты
	# больше не подставляется, карта не вращается и не переключает обложки.
	var allowed_zone_folders := {}
	for combo_name in attack_combos:
		allowed_zone_folders[combo_name.strip_edges().to_lower()] = true
	for attack_root in attack_roots:
		var recursive_result := _collect_attack_images_recursive(attack_root, false, true, false, false, allowed_zone_folders)
		var recursive_vertical: Array = recursive_result.get("vertical", [])
		var recursive_horizontal: Array = recursive_result.get("horizontal", [])
		if not recursive_vertical.is_empty() or not recursive_horizontal.is_empty():
			if not recursive_result.has("horizontal_left"):
				recursive_result["horizontal_left"] = []
			if not recursive_result.has("horizontal_right"):
				recursive_result["horizontal_right"] = []
			return recursive_result
	return result

static func _collect_attack_images_recursive(directory_path: String, horizontal: bool, top_level: bool, horizontal_left: bool = false, horizontal_right: bool = false, allowed_zones: Dictionary = {}) -> Dictionary:
	# v65: рекурсивный сбор картинок по всей папке атак. horizontal — в пути
	# уже встретилась папка горизонтальной ориентации; top_level — текущая
	# папка является корнем attacks (там пропускаются папки действий).
	# v71: horizontal_left / horizontal_right — в пути уже встретилась
	# подпапка НАПРАВЛЕНИЯ поворота (horizontal/left или horizontal/right).
	var vertical: Array[String] = []
	var horizontal_list: Array[String] = []
	var horizontal_left_list: Array[String] = []
	var horizontal_right_list: Array[String] = []
	var directory := _open_directory_flexible(directory_path)
	if directory == null:
		return {"vertical": vertical, "horizontal": horizontal_list, "horizontal_left": horizontal_left_list, "horizontal_right": horizontal_right_list}
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		if not entry.begins_with("."):
			var entry_path := directory_path.path_join(entry)
			if directory.current_is_dir():
				# Папки действий на ВЕРХНЕМ уровне пропускаются — их картинки
				# не должны вылетать в ОБЫЧНЫЕ атаки.
				# v72: папка ЧУЖОЙ защиты пропускается — иначе при отсутствии
				# своей обложки игра брала обложку другой защиты и вращала карту.
				var zone_folder := _is_attack_zone_folder_name(entry)
				if not (top_level and ATTACK_ACTION_FOLDERS.has(entry)) and (not zone_folder or _zone_folder_allowed(entry, allowed_zones)):
					# v103: left/right теперь стоят ПРЯМО в папке типа (без родительской
					# horizontal) — они всё равно обозначают направление поворота.
					var child_is_left := horizontal_left or _is_horizontal_left_folder(entry)
					var child_is_right := horizontal_right or _is_horizontal_right_folder(entry)
					var child_horizontal := horizontal or _is_horizontal_attack_folder(entry) or child_is_left or child_is_right
					var child_result := _collect_attack_images_recursive(entry_path, child_horizontal, false, child_is_left, child_is_right, allowed_zones)
					vertical.append_array(child_result["vertical"])
					horizontal_list.append_array(child_result["horizontal"])
					horizontal_left_list.append_array(child_result["horizontal_left"])
					horizontal_right_list.append_array(child_result["horizontal_right"])
			elif COVER_IMAGE_EXTENSIONS.has(entry.get_extension().to_lower()):
				if horizontal or _is_horizontal_attack_folder(entry):
					# v71: направление — по пройденной подпапке left/right. Картинка
					# прямо в horizontal (без подпапки направления) — ПРАВЫЙ поворот.
					horizontal_list.append(entry_path)
					if horizontal_left:
						horizontal_left_list.append(entry_path)
					else:
						horizontal_right_list.append(entry_path)
				else:
					vertical.append(entry_path)
		entry = directory.get_next()
	directory.list_dir_end()
	return {"vertical": vertical, "horizontal": horizontal_list, "horizontal_left": horizontal_left_list, "horizontal_right": horizontal_right_list}

static func _is_attack_zone_folder_name(folder_name: String) -> bool:
	# v72: имя папки зоны атаки (включая старые русские имена до миграции).
	var lowered := folder_name.strip_edges().to_lower()
	for zone_name in ATTACK_COMBO_FOLDERS:
		if lowered == str(zone_name).strip_edges().to_lower():
			return true
	return lowered in ["верхняя", "задняя", "передняя", "верхняя+передняя", "задняя+передняя", "верхняя+задняя", "все защиты"]

static func _zone_folder_allowed(folder_name: String, allowed_zones: Dictionary) -> bool:
	# v72: «all» — универсальная обложка всех защит, годится для любой атаки;
	# прочие папки — только если они входят в текущий набор зон.
	var lowered := folder_name.strip_edges().to_lower()
	if lowered == "all" or lowered == "все защиты":
		return true
	return allowed_zones.has(lowered)

static func _is_horizontal_attack_folder(folder_name: String) -> bool:
	# v65: имя папки означает ГОРИЗОНТАЛЬНУЮ ориентацию (новое или старое
	# русское написание).
	var lowered := folder_name.strip_edges().to_lower()
	return lowered == ATTACK_FOLDER_HORIZONTAL or lowered == "горизонтальная"

static func _is_horizontal_left_folder(folder_name: String) -> bool:
	# v71: имя подпапки направления — ЛЕВЫЙ поворот (−90°, против часовой).
	var lowered := folder_name.strip_edges().to_lower()
	return lowered == ATTACK_FOLDER_HORIZONTAL_LEFT or lowered == "лево" or lowered == "левый" or lowered == "левая" or lowered == "влево"

static func _is_horizontal_right_folder(folder_name: String) -> bool:
	# v71: имя подпапки направления — ПРАВЫЙ поворот (+90°, по часовой).
	var lowered := folder_name.strip_edges().to_lower()
	return lowered == ATTACK_FOLDER_HORIZONTAL_RIGHT or lowered == "право" or lowered == "правый" or lowered == "правая" or lowered == "вправо"

static func pick_card_attack_image(card: CardData, zones: Array, preferred_folder: String = "", team_art_root: String = "", rotation_dir: String = "") -> Dictionary:
	# Случайная картинка атаки: {"path": String, "horizontal": bool, "dir": String}.
	# Пустой path — картинок нет, остаётся стандартная обложка.
	# v65: preferred_folder — папка действия, проверяется первой (см.
	# get_card_attack_image_paths). v67: team_art_root — папка арта КОМАНДЫ
	# (Teams/<Команда>/<Участник>): её картинки проверяются ПЕРВЫМИ.
	# v71: rotation_dir — желаемое НАПРАВЛЕНИЕ горизонтального поворота
	# («left»/«right», пусто — «right», как раньше). Картинка берётся из
	# подпапки соответствующего направления; если в выбранном направлении
	# картинок нет, а в другом есть — берётся другое направление, и ОНО же
	# возвращается в "dir" (бок поворота подстраивается под наличие арта).
	var empty := {"path": "", "horizontal": false, "dir": "right"}
	var paths := get_card_attack_image_paths(card, zones, preferred_folder, team_art_root)
	var vertical: Array = paths.get("vertical", [])
	var horizontal_left: Array = paths.get("horizontal_left", [])
	var horizontal_right: Array = paths.get("horizontal_right", [])
	if horizontal_left.is_empty() and horizontal_right.is_empty():
		# Запасной вариант: старый ключ "horizontal" без направления.
		horizontal_right = paths.get("horizontal", [])
	var horizontal_available := not (horizontal_left.is_empty() and horizontal_right.is_empty())
	var use_horizontal := false
	if horizontal_available and not vertical.is_empty():
		# Есть обе ориентации — выбираем случайно.
		use_horizontal = randi() % 2 == 0
	elif horizontal_available:
		use_horizontal = true
	if not use_horizontal:
		if vertical.is_empty():
			return empty
		return {"path": vertical[randi() % vertical.size()], "horizontal": false, "dir": "right"}
	var desired := str(rotation_dir).strip_edges().to_lower()
	if desired != "left" and desired != "right":
		desired = "right"
	if (horizontal_left if desired == "left" else horizontal_right).is_empty():
		desired = "left" if desired == "right" else "right"
	var chosen: Array = horizontal_left if desired == "left" else horizontal_right
	if chosen.is_empty():
		return empty
	return {"path": chosen[randi() % chosen.size()], "horizontal": true, "dir": desired}

static func rename_card_attack_folder(_old_folder_name: String, _new_folder_name: String) -> bool:
	# v64: папка атак теперь лежит ВНУТРИ папки обложек карты и переезжает
	# вместе с ней (rename_card_cover_folder) — отдельный перенос не нужен.
	return true

static func load_attack_texture(image_path: String) -> Texture2D:
	# Загружает картинку атаки напрямую из файла (как обложки — без импорта).
	return load_cover_texture(image_path, false)


# -----------------------------------------------------------------------------
# v67: ПАПКИ АРТА КОМАНД — как у ОТДЕЛЬНЫХ КАРТ, но для участников команд.
#
#   assets/Pics/Cards/Teams/<Команда>/<Участник>/
#       1/ 2/ 3/                  — обложки уровней участника (в команде)
#       death-обложка — любая картинка прямо в папке участника
#       attacks/top|front|back|top+front|back+front|top+back|all/vertical|horizontal
#       attacks/raised_defense/  attacks/traps/  attacks/flank_heal/
#
# <Команда> — папка по team_id команды (как файл GameData/teams/<team_id>.tres);
# папка, созданная вручную по НАЗВАНИЮ команды, тоже признаётся. <Участник> —
# папка, названная как папка обложек этой карты (файл .tres). Папки создаются
# при запуске для ВСЕХ команд (включая особые карты) — существующие файлы и
# папки НЕ трогаются, ничего не удаляется. ПРИОРИТЕТ: у карты с активной
# командой арта ищется СНАЧАЛА в папке команды, затем в обычной папке карты
# (обложки — Card._update_card_art, картинки атак/действий — Battle.gd).
# -----------------------------------------------------------------------------
const TEAM_ART_DIRECTORY := "res://assets/Pics/Cards/Teams"
# Старое место папок команд, если игрок завёл его сам — читается вторым.
const TEAM_ART_LEGACY_DIRECTORY := "res://assets/Pics/Teams"
const TEAM_ART_MEMBER_LEVEL_FOLDERS: Array[String] = ["1", "2", "3"]

static var _team_art_folders_ensured := false

static func get_team_art_roots() -> Array[String]:
	var roots: Array[String] = [TEAM_ART_DIRECTORY]
	if _dir_exists_flexible(TEAM_ART_LEGACY_DIRECTORY):
		roots.append(TEAM_ART_LEGACY_DIRECTORY)
	return roots

static func resolve_team_art_directory(team_id: String, team_title: String = "") -> String:
	# Папка команды: по team_id; папка, названная по НАЗВАНИЮ команды, тоже
	# признаётся (регистр не важен).
	var candidates: Array[String] = []
	for raw_value in [team_id, team_title]:
		var safe_name := _safe_card_filename(str(raw_value))
		if not safe_name.is_empty() and not candidates.has(safe_name):
			candidates.append(safe_name)
	if candidates.is_empty():
		return ""
	var lowered: Dictionary = {}
	for candidate in candidates:
		lowered[candidate.to_lower()] = true
	for root_path in get_team_art_roots():
		for candidate in candidates:
			var directory_path := root_path.path_join(candidate)
			if _dir_exists_flexible(directory_path):
				return directory_path
	for root_path in get_team_art_roots():
		var root_directory := _open_directory_flexible(root_path)
		if root_directory == null:
			continue
		root_directory.list_dir_begin()
		var root_entry := root_directory.get_next()
		while not root_entry.is_empty():
			if root_directory.current_is_dir() and lowered.has(root_entry.strip_edges().to_lower()):
				root_directory.list_dir_end()
				return root_path.path_join(root_entry)
			root_entry = root_directory.get_next()
		root_directory.list_dir_end()
	return ""

static func get_team_member_art_directory(card: CardData, team_id: String, team_title: String = "") -> String:
	# assets/Pics/Cards/Teams/<Команда>/<Участник> — папка арта участника.
	if card == null:
		return ""
	var team_directory := resolve_team_art_directory(team_id, team_title)
	if team_directory.is_empty():
		return ""
	var member_names := get_card_cover_folder_names(card)
	for member_name in member_names:
		var member_directory := team_directory.path_join(member_name)
		if _dir_exists_flexible(member_directory):
			return member_directory
	var lowered: Dictionary = {}
	for member_name in member_names:
		lowered[member_name.strip_edges().to_lower()] = true
	var team_root_directory := _open_directory_flexible(team_directory)
	if team_root_directory == null:
		return ""
	team_root_directory.list_dir_begin()
	var team_entry := team_root_directory.get_next()
	while not team_entry.is_empty():
		if team_root_directory.current_is_dir() and lowered.has(team_entry.strip_edges().to_lower()):
			team_root_directory.list_dir_end()
			return team_directory.path_join(team_entry)
		team_entry = team_root_directory.get_next()
	team_root_directory.list_dir_end()
	return ""

static func get_team_member_cover_path(card: CardData, variant: String, team_id: String, team_title: String = "") -> String:
	# Обложка участника команды из ЕГО папки: level_1/2/3 — первая по алфавиту
	# картинка из подпапки 1/2/3; death — первая картинка прямо в папке
	# участника. Пусто — картинок нет, вызывающий идёт дальше по цепочке.
	if card == null:
		return ""
	var member_directory := get_team_member_art_directory(card, team_id, team_title)
	if member_directory.is_empty():
		return ""
	var clean_variant := str(variant).strip_edges()
	if clean_variant == "death":
		var root_images := _list_cover_images(member_directory)
		return root_images[0] if not root_images.is_empty() else ""
	# v67: принимаются оба написания — «level_2» (как в Card._update_card_art)
	# и просто «2» (имя подпапки).
	if clean_variant.begins_with("level_"):
		clean_variant = clean_variant.trim_prefix("level_")
	if not TEAM_ART_MEMBER_LEVEL_FOLDERS.has(clean_variant):
		return ""
	# v68: пустая папка уровня участника опускает поиск к более НИЗКИМ уровням
	# (3 → 2 → 1) — так же ищутся обложки в обычной папке карты. Раньше папка
	# команды с картинкой только уровня 2 ИГНОРИРОВАЛАСЬ для карты уровня 3
	# («обложка команды не переключается»).
	var requested_level := clampi(clean_variant.to_int(), 1, 3)
	for level_folder in range(requested_level, 0, -1):
		var level_images := _list_cover_images(member_directory.path_join(str(level_folder)))
		if not level_images.is_empty():
			return level_images[0]
	return ""

static func ensure_team_art_folders() -> void:
	# Для КАЖДОЙ команды создаётся папка арта с подпапками участников
	# (включая особые карты). Вызывается при запуске (после загрузки каталога).
	if _team_art_folders_ensured:
		return
	_team_art_folders_ensured = true
	var teams_directory: String = Global.get_game_data_path("teams")
	var directory := DirAccess.open(teams_directory)
	if directory == null:
		return
	for file_name in DirAccess.get_files_at(teams_directory):
		if not str(file_name).ends_with(".tres"):
			continue
		var team := ResourceLoader.load(teams_directory.path_join(str(file_name)))
		if team == null or team.get("team_id") == null:
			continue
		var team_id := str(team.get("team_id")).strip_edges()
		if team_id.is_empty():
			continue
		var team_directory := ensure_team_art_root_folder(team_id, str(team.get("title")))
		if team_directory.is_empty():
			continue
		var member_ids: Array[String] = []
		var members_value: Variant = team.get("member_card_ids")
		if members_value is PackedStringArray or members_value is Array:
			for member_variant in members_value:
				var member_id := translate_legacy_card_id(str(member_variant)).strip_edges()
				if not member_id.is_empty() and not member_ids.has(member_id):
					member_ids.append(member_id)
		for deploy_property in ["player_deploy_card_id", "enemy_deploy_card_id"]:
			var deploy_value: Variant = team.get(deploy_property)
			if deploy_value != null and not str(deploy_value).strip_edges().is_empty():
				var deploy_id := translate_legacy_card_id(str(deploy_value)).strip_edges()
				if not deploy_id.is_empty() and not member_ids.has(deploy_id):
					member_ids.append(deploy_id)
		for member_id in member_ids:
			ensure_team_member_art_folders(team_directory, member_id)

static func ensure_team_art_root_folder(team_id: String, team_title: String = "") -> String:
	var existing_directory := resolve_team_art_directory(team_id, team_title)
	if not existing_directory.is_empty():
		return existing_directory
	var safe_id := _safe_card_filename(team_id)
	if safe_id.is_empty():
		return ""
	var root_error := DirAccess.make_dir_recursive_absolute(_os_path_for(TEAM_ART_DIRECTORY))
	if root_error != OK and root_error != ERR_ALREADY_EXISTS:
		return ""
	var team_directory := TEAM_ART_DIRECTORY.path_join(safe_id)
	var team_error := DirAccess.make_dir_recursive_absolute(_os_path_for(team_directory))
	if team_error != OK and team_error != ERR_ALREADY_EXISTS:
		return ""
	return team_directory

static func _team_member_folder_name(member_id: String) -> String:
	# Подпапка участника называется как папка обложек этой карты (файл .tres).
	var member_card := _find_catalogue_card_by_id(member_id)
	if member_card != null:
		var member_names := get_card_cover_folder_names(member_card)
		for member_name in member_names:
			if _dir_exists_flexible(CARD_COVERS_DIRECTORY.path_join(member_name)):
				return member_name
		if not member_names.is_empty():
			return member_names[0]
	# Каталог не нашёл карту — имя по id без служебного префикса.
	var clean_id := member_id.strip_edges()
	for id_prefix in ["custom_", "card_"]:
		if clean_id.begins_with(id_prefix) and clean_id.length() > id_prefix.length():
			clean_id = clean_id.trim_prefix(id_prefix)
			break
	return _safe_card_filename(clean_id)

static func _find_catalogue_card_by_id(card_id: String) -> CardData:
	var wanted_id := translate_legacy_card_id(card_id).strip_edges()
	if wanted_id.is_empty():
		return null
	for card in get_player_cards(true):
		if card != null and card.database_id.strip_edges() == wanted_id:
			return card
	for card in get_enemy_cards(true):
		if card != null and card.database_id.strip_edges() == wanted_id:
			return card
	return null

static func ensure_team_member_art_folders(team_directory: String, member_id: String) -> void:
	if team_directory.is_empty() or member_id.strip_edges().is_empty():
		return
	var member_directory := team_directory.path_join(_team_member_folder_name(member_id))
	var member_error := DirAccess.make_dir_recursive_absolute(_os_path_for(member_directory))
	if member_error != OK and member_error != ERR_ALREADY_EXISTS:
		return
	for level_name in TEAM_ART_MEMBER_LEVEL_FOLDERS:
		var level_error := DirAccess.make_dir_recursive_absolute(_os_path_for(member_directory.path_join(level_name)))
		if level_error != OK and level_error != ERR_ALREADY_EXISTS:
			return
	_ensure_team_member_attack_tree(member_directory)
	_write_team_member_readme(member_directory)

static func _ensure_team_member_attack_tree(member_directory: String) -> void:
	# Тот же набор папок атак, что у обычной карты, но ВНУТРИ папки участника.
	if member_directory.is_empty():
		return
	var attacks_directory := member_directory.path_join(CARD_ATTACKS_SUBFOLDER)
	var attacks_error := DirAccess.make_dir_recursive_absolute(_os_path_for(attacks_directory))
	if attacks_error != OK and attacks_error != ERR_ALREADY_EXISTS:
		return
	# v103: перенос картинок со старой схемы (vertical/horizontal) на новую;
	# файлы только переезжают, ничего не удаляется.
	_flatten_attack_orientation_folders(attacks_directory)
	for combo_name in ATTACK_COMBO_FOLDERS:
		# v103: только left/right ПРЯМО в папке типа (vertical/horizontal больше нет).
		for direction_name in [ATTACK_FOLDER_HORIZONTAL_LEFT, ATTACK_FOLDER_HORIZONTAL_RIGHT]:
			var direction_error := DirAccess.make_dir_recursive_absolute(_os_path_for(attacks_directory.path_join(combo_name).path_join(direction_name)))
			if direction_error != OK and direction_error != ERR_ALREADY_EXISTS:
				return
	for action_name in ATTACK_ACTION_FOLDERS:
		var action_error := DirAccess.make_dir_recursive_absolute(_os_path_for(attacks_directory.path_join(action_name)))
		if action_error != OK and action_error != ERR_ALREADY_EXISTS:
			return

static func _write_team_member_readme(member_directory: String) -> void:
	# v103: README участника переписывается под новую схему
	# (маркер «СХЕМА ПАПКИ v103»; старый текст обновляется при запуске).
	var readme_path := member_directory.path_join("README.txt")
	if FileAccess.file_exists(readme_path):
		var existing := FileAccess.open(_os_path_for(readme_path), FileAccess.READ)
		if existing != null:
			var existing_text := existing.get_as_text()
			existing.close()
			if existing_text.contains("СХЕМА ПАПКИ v103"):
				return
	var lines: Array[String] = [
		"ПАПКА АРТА УЧАСТНИКА КОМАНДЫ (assets/Pics/Cards/Teams/<Команда>/<Участник>)",
		"СХЕМА ПАПКИ v103",
		"",
		"ОБЛОЖКИ УРОВНЕЙ (карта в бою С АКТИВНОЙ КОМАНДОЙ):",
		"  1 / 2 / 3 — обложки уровней участника ИМЕННО В ЭТОЙ КОМАНДЕ.",
		"  Приоритет: папка команды → обычная папка карты (assets/Pics/Cards/<Карта>).",
		"  Обложка смерти: любая картинка прямо в этой папке (не в подпапке).",
		"",
		"КАРТИНКИ АТАК И ДЕЙСТВИЙ — как у обычной карты, внутри attacks/:",
		"  <тип>/*.png — ВЕРТИКАЛЬНЫЕ картинки (прямо в папке типа top/front/back/…);",
		"  <тип>/left/*.png — ГОРИЗОНТАЛЬНЫЕ, поворот ВЛЕВО (−90°);",
		"  <тип>/right/*.png — ГОРИЗОНТАЛЬНЫЕ, поворот ВПРАВО (+90°);",
		"  папок vertical и horizontal больше НЕТ — файлы перенесены игрой;",
		"  raised_defense — поднятая защита; traps — ловушки; flank_heal — тыловое лечение.",
		"",
		"Папки создаются игрой автоматически при запуске; существующие файлы",
		"не удаляются и не перезаписываются. Подходят png/jpg/jpeg/webp.",
	]
	var file := FileAccess.open(_os_path_for(readme_path), FileAccess.WRITE)
	if file != null:
		file.store_string("\n".join(lines) + "\n")

# -----------------------------------------------------------------------------
# Паки карт: картинки лежат в assets/Pics/Cardpacks.
# Для обычного пака — картинка с именем "1" (например 1.png) либо первая по
# алфавиту картинка из подпапки "1"; для редкого — "2"; для легендарного — "3".
# -----------------------------------------------------------------------------
const CARD_PACKS_DIRECTORY := "res://assets/Pics/Cardpacks"

static func get_card_pack_image_path(pack_rarity: int) -> String:
	var rarity_file := str(clampi(pack_rarity, 0, 2) + 1)
	for extension in COVER_IMAGE_EXTENSIONS:
		var direct_path := CARD_PACKS_DIRECTORY.path_join("%s.%s" % [rarity_file, extension])
		if _file_exists_flexible(direct_path):
			return direct_path
	var rarity_directory := CARD_PACKS_DIRECTORY.path_join(rarity_file)
	if _dir_exists_flexible(rarity_directory):
		var folder_images := _list_cover_images(rarity_directory)
		if not folder_images.is_empty():
			return folder_images[0]
	return ""

static func load_card_pack_texture(pack_rarity: int) -> Texture2D:
	return load_cover_texture(get_card_pack_image_path(pack_rarity), false)

# -----------------------------------------------------------------------------
# Рубашка карт: файл или подпапка "card back" в папке обложек карт
# (assets/Pics/Cards). Имя сравнивается без учёта регистра, подчёркивания
# считаются пробелом — подходят "card back.png", "Card_Back.jpg" и т.п.
# -----------------------------------------------------------------------------
static func get_card_back_image_path() -> String:
	var directory := _open_directory_flexible(CARD_COVERS_DIRECTORY)
	if directory == null:
		return ""
	var folder_path := ""
	directory.list_dir_begin()
	var entry := directory.get_next()
	while not entry.is_empty():
		var normalized := entry.get_basename().to_lower().replace("_", " ").strip_edges()
		if directory.current_is_dir():
			if normalized == "card back":
				folder_path = CARD_COVERS_DIRECTORY.path_join(entry)
		elif normalized == "card back" and COVER_IMAGE_EXTENSIONS.has(entry.get_extension().to_lower()):
			directory.list_dir_end()
			return CARD_COVERS_DIRECTORY.path_join(entry)
		entry = directory.get_next()
	directory.list_dir_end()
	if not folder_path.is_empty():
		var folder_images := _list_cover_images(folder_path)
		if not folder_images.is_empty():
			return folder_images[0]
	return ""

static func get_card_back_texture() -> Texture2D:
	return load_cover_texture(get_card_back_image_path(), false)
