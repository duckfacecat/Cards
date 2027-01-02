# v148: load_texture генерирует МИПМАПЫ для крупных фонов/фото миссий (отзыв №3, паттерн обложек v146: шире 512 / выше 768) — фото и фоны диалогов/миссий не «рябят» при уменьшении.
# v74: МУЛЬТИКАМПАНИИ — campaign_id/campaign_title/order/skippable/locks_menu_actions в миссиях + sorted_chain (цепочка кампании для чита ownb и «ПРОДОЛЖИТЬ»).
# v59: ключи локализации — ЛАТИНСКИЕ snake_case; v52: у реплик диалога ПОЯВИЛОСЬ ИЗОБРАЖЕНИЕ (поле image) — картинки в обучении меню.
# v49: НАГРАДЫ МИССИИ — СПИСОК (любые, не взаимоисключающие) + фрагменты конкретных карт.
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
class_name MissionData
extends RefCounted
## v41: ДАННЫЕ МИССИИ РЕЖИМА «КАМПАНИЯ».
##
## Миссия — карточка задания с ФИКСИРОВАННЫМИ наградами, списком врагов
## и собственным фоном боя. Хранится в GameData/missions.json (читается и
## правится редактором миссий из главного меню). Диалоги — необязательная
## часть миссии: текстовое окно + фото говорящего; показываются перед
## началом боя, если у миссии включено «использовать диалоги».
##
## Поля image-путей принимают «res://», «gamedata://», абсолютные пути и
## относительные (относительно res://) — загрузка через load_texture().

const MISSIONS_FILE := "missions.json"
# v187: ВСТРОЕННАЯ КАМПАНИЯ ОБУЧЕНИЯ «Испытание сестринства» (Scripts/TutorialMissions.gd):
# попадает в missions.json один раз за профиль — см. load_all и флаг-файл ниже.
const TUTORIAL_SCRIPT := preload("res://Scripts/TutorialMissions.gd")
const BUILTINS_FLAG_FILE := "missions_builtins_v187.flag"

var id: String = ""
var title: String = ""
var description: String = ""
# Фон боя миссии (путь к картинке; пусто — стандартный фон боя).
var background_path: String = ""
# v45: ФОН ДИАЛОГОВ миссии (до боя и боевых): путь к картинке; пусто —
# используется фон боя (как было в v44).
var dialogue_background_path: String = ""
# Список врагов миссии — database_id карт врагов (повторы = несколько копий).
var enemy_ids: Array[String] = []
# ФИКСИРОВАННЫЕ награды за ПОБЕДУ в миссии.
var reward_bbucks: int = 0
var reward_silver: int = 0
var reward_gold: int = 0
var reward_material: int = 0
# v47: ПРЕДМЕТНЫЕ награды миссии (пустой вид/счётчик 0 — награды нет).
var reward_modifier_kind: String = ""
var reward_modifier_count: int = 0
# Пак: 0 обычный, 1 серебряный, 2 золотой; -1 — пак не задан.
var reward_pack_rarity: int = -1
var reward_pack_count: int = 0
# Универсальный фрагмент: frag_common / frag_silver / frag_gold.
var reward_fragment_kind: String = ""
var reward_fragment_count: int = 0
# Карта игрока по database_id (копии 1-го уровня).
var reward_card_id: String = ""
var reward_card_count: int = 0
# v49: КАНОНИЧЕСКИЙ СПИСОК НАГРАД — любые и НЕ ВЗАИМОИСКЛЮЧАЮЩИЕ. Каждый
# элемент — словарь:
#   {"type": "bbucks"|"silver"|"gold"|"material", "count": N}
#   {"type": "modifier",  "kind": "defense_back"|"defense_front"|"attack"|"xp", "count": N}
#   {"type": "pack",      "rarity": 0|1|2, "count": N}
#   {"type": "fragment",  "kind": "frag_common"|"frag_silver"|"frag_gold", "count": N}
#   {"type": "card_fragment", "card_id": database_id, "count": N}
#   {"type": "card",          "card_id": database_id, "count": N}
# Поля reward_* выше — СОВМЕСТИМОСТЬ со старыми миссиями: при загрузке, если
# списка нет, они превращаются в список.
var rewards: Array[Dictionary] = []
# v41: диалоги миссии и их НАЛИЧИЕ (переключатель в редакторе миссий).
var use_dialogues: bool = false
var dialogues: Array[Dictionary] = [] # {"name", "photo", "text", "where": String}
# v50: «where» реплики диалога ДО боя: "" — показать перед боем (как всегда),
# "menu" — в главном меню, "shop" — в магазине, "collection" — в коллекции,
# "room" — в комнате игрока, "deck" — на экране выбора колоды. Реплики с
# непустым «where» кампания отдаёт экранам меню (обучение игрока).
# v44: диалоги ПО ХОДУ БОЯ — после каждого хода (after_turn = номер
# хода, после которого показывается диалог): {"after_turn": int,
# "name": String, "photo": String, "text": String}.
var battle_dialogues: Array[Dictionary] = []
# v42: ТРЕБОВАНИЯ К КОЛОДЕ: "", "milf", "teen", "single" (одна карта игрока).
var requirement: String = ""
# v42: СВОЯ музыка миссии (путь к .ogg/.mp3/.wav; пусто — стандартная боевая).
var music_path: String = ""
# v42: карты игрока в миссии (database_id; пусто — колода собирается из коллекции).
var player_card_ids: Array[String] = []
# v42: параметры атакующих карт миссии: database_id -> {attack, defense,
		# def_top, def_front, def_back} (нет ключа или значение < 0 — как в карте).
var enemy_stats: Dictionary = {}

# v74: МУЛЬТИКАМПАНИИ. Миссии с одинаковым campaign_id образуют ОДНУ
# кампанию; связи (линии и очерёдность) действуют ТОЛЬКО внутри кампании.
var campaign_id: String = ""
# v74: название кампании (берётся у первой миссии кампании — заголовок
# группы на экране кампании).
var campaign_title: String = ""
# v74: ПОРЯДОК в кампании. 0 — порядок НЕ задан: миссия ни с чем не
# связана и доступна сразу. Миссии с ОДНИМ номером открываются
# ОДНОВРЕМЕННО (нелинейные ветки: основная + бонусная). Миссия с
# номером N открывается, когда ВСЕ миссии этой кампании с номерами
# 1..N-1 пройдены.
var order: int = 0
# v74: «СКИП» — миссию можно пропустить кнопкой на экране кампании
# (старые игроки не проходят обучение заново).
var skippable: bool = false
# v74: кнопки ГЛАВНОГО МЕНЮ, запертые до выполнения миссии (action-имена
# через запятую в редакторе: start, shop, collection, player_room,
# campaign, teams, editor, mission_editor, settings, exit). Миссия без
# врагов (обучение репликами) снимает замок, когда все её реплики для
# экранов показаны; миссия с боем — после победы.
var locks_menu_actions: Array[String] = []

# v49: привести запись награды к каноническому виду (тип + свои поля).
func _normalize_reward(entry: Dictionary) -> Dictionary:
				var kind := str(entry.get("type", "")).strip_edges()
				var count := maxi(0, int(entry.get("count", 0)))
				var out := {"type": kind, "count": count}
				match kind:
								"modifier", "fragment":
												out["kind"] = str(entry.get("kind", "")).strip_edges()
								"pack":
												out["rarity"] = clampi(int(entry.get("rarity", 0)), 0, 2)
								"card_fragment", "card":
												var card_value := str(entry.get("card_id", entry.get("kind", "")))
												out["card_id"] = str(card_value).strip_edges()
				return out

static func make_id() -> String:
				# Стабильный id миссии: время создания + случайный хвост.
				return "mission_%d_%04d" % [Time.get_unix_time_from_system(), randi() % 10000]

func to_dict() -> Dictionary:
				var dialogue_list: Array = []
				for entry in dialogues:
								var speaker := str(entry.get("name", ""))
								var photo := str(entry.get("photo", ""))
								var text := str(entry.get("text", ""))
								# v50: где показывать реплику («» — до боя; menu/shop/collection/room/deck).
								var where := str(entry.get("where", "")).strip_edges()
								# v52: картинка реплики (обучение в меню).
								var dialogue_image := str(entry.get("image", ""))
								dialogue_list.append({"name": speaker, "photo": photo, "text": text, "where": where, "image": dialogue_image})
				var battle_dialogue_list: Array = []
				for battle_entry in battle_dialogues:
						battle_dialogue_list.append({
								# v47: after_turn может быть 0 — реплика показывается СРАЗУ при входе в бой.
								"after_turn": maxi(0, int(battle_entry.get("after_turn", 1))),
								"name": str(battle_entry.get("name", "")),
								"photo": str(battle_entry.get("photo", "")),
								"text": str(battle_entry.get("text", "")),
								# v47: отдельная КАРТИНКА реплики (показывается во время диалога).
								"image": str(battle_entry.get("image", "")),
						})
				# v49: канонический список наград.
				var rewards_list: Array = []
				for reward_entry in rewards:
								rewards_list.append(reward_entry.duplicate(true))
				return {
								"id": id,
								"title": title,
								"description": description,
								"background": background_path,
								"dialogue_background": dialogue_background_path,
								"enemies": enemy_ids.duplicate(),
								"reward_bbucks": reward_bbucks,
								"reward_silver": reward_silver,
								"reward_gold": reward_gold,
								"reward_material": reward_material,
								# v47: предметные награды.
								"reward_modifier_kind": reward_modifier_kind,
								"reward_modifier_count": reward_modifier_count,
								"reward_pack_rarity": reward_pack_rarity,
								"reward_pack_count": reward_pack_count,
								"reward_fragment_kind": reward_fragment_kind,
								"reward_fragment_count": reward_fragment_count,
								"reward_card_id": reward_card_id,
								"reward_card_count": reward_card_count,
								# v49: список наград (главный источник).
								"rewards": rewards_list,
								"use_dialogues": use_dialogues,
								"dialogues": dialogue_list,
								"battle_dialogues": battle_dialogue_list,
								"requirement": requirement,
								"music": music_path,
								"player_cards": player_card_ids.duplicate(),
							"enemy_stats": enemy_stats.duplicate(true),
							# v74: мультикампании (порядок, скип, замки меню).
							"campaign": campaign_id,
							"campaign_title": campaign_title,
							"order": order,
							"skippable": skippable,
							"locks_menu": locks_menu_actions.duplicate(),
				}

static func from_dict(entry: Dictionary) -> MissionData:
				var mission := MissionData.new()
				mission.id = str(entry.get("id", "")).strip_edges()
				if mission.id.is_empty():
								mission.id = MissionData.make_id()
				mission.title = str(entry.get("title", ""))
				mission.description = str(entry.get("description", ""))
				mission.background_path = str(entry.get("background", ""))
				# v45: отдельный фон диалогов (старые миссии — пусто, берётся фон боя).
				mission.dialogue_background_path = str(entry.get("dialogue_background", ""))
				var enemy_list: Variant = entry.get("enemies", [])
				if enemy_list is Array:
								for enemy_value in enemy_list:
												var enemy_id := str(enemy_value).strip_edges()
												if not enemy_id.is_empty():
																mission.enemy_ids.append(enemy_id)
				mission.reward_bbucks = maxi(0, int(entry.get("reward_bbucks", 0)))
				mission.reward_silver = maxi(0, int(entry.get("reward_silver", 0)))
				mission.reward_gold = maxi(0, int(entry.get("reward_gold", 0)))
				mission.reward_material = maxi(0, int(entry.get("reward_material", 0)))
				# v47: предметные награды (старые миссии — пусто/ноль).
				mission.reward_modifier_kind = str(entry.get("reward_modifier_kind", "")).strip_edges()
				mission.reward_modifier_count = maxi(0, int(entry.get("reward_modifier_count", 0)))
				mission.reward_pack_rarity = int(entry.get("reward_pack_rarity", -1))
				mission.reward_pack_count = maxi(0, int(entry.get("reward_pack_count", 0)))
				mission.reward_fragment_kind = str(entry.get("reward_fragment_kind", "")).strip_edges()
				mission.reward_fragment_count = maxi(0, int(entry.get("reward_fragment_count", 0)))
				mission.reward_card_id = str(entry.get("reward_card_id", "")).strip_edges()
				mission.reward_card_count = maxi(0, int(entry.get("reward_card_count", 0)))
				# v49: канонический СПИСОК наград (если сохранён).
				var saved_rewards: Variant = entry.get("rewards", [])
				if saved_rewards is Array:
								for reward_value in (saved_rewards as Array):
												if reward_value is Dictionary:
																mission.rewards.append(mission._normalize_reward(reward_value as Dictionary))
				# МИГРАЦИЯ v41–v47: фиксированные поля → список, если список пуст.
				if mission.rewards.is_empty():
								if mission.reward_bbucks > 0:
												mission.rewards.append({"type": "bbucks", "count": mission.reward_bbucks})
								if mission.reward_silver > 0:
												mission.rewards.append({"type": "silver", "count": mission.reward_silver})
								if mission.reward_gold > 0:
												mission.rewards.append({"type": "gold", "count": mission.reward_gold})
								if mission.reward_material > 0:
												mission.rewards.append({"type": "material", "count": mission.reward_material})
								if mission.reward_modifier_kind != "" and mission.reward_modifier_count > 0:
												mission.rewards.append({"type": "modifier", "kind": mission.reward_modifier_kind, "count": mission.reward_modifier_count})
								if mission.reward_pack_rarity >= 0 and mission.reward_pack_count > 0:
												mission.rewards.append({"type": "pack", "rarity": mission.reward_pack_rarity, "count": mission.reward_pack_count})
								if mission.reward_fragment_kind != "" and mission.reward_fragment_count > 0:
												mission.rewards.append({"type": "fragment", "kind": mission.reward_fragment_kind, "count": mission.reward_fragment_count})
								if mission.reward_card_id != "" and mission.reward_card_count > 0:
												mission.rewards.append({"type": "card", "card_id": mission.reward_card_id, "count": mission.reward_card_count})
				mission.use_dialogues = bool(entry.get("use_dialogues", false))
				mission.requirement = str(entry.get("requirement", "")).strip_edges()
				mission.music_path = str(entry.get("music", "")).strip_edges()
				# v78: поля кампании ЧИТАЮТСЯ из missions.json обратно. Раньше to_dict()
				# их писал, а from_dict() молча терял — кампания, порядок, скип и замки
				# меню не жили после перезапуска игры (правки «не сохраняются»).
				mission.campaign_id = str(entry.get("campaign", "")).strip_edges()
				mission.campaign_title = str(entry.get("campaign_title", ""))
				mission.order = maxi(0, int(entry.get("order", 0)))
				mission.skippable = bool(entry.get("skippable", false))
				var saved_locks: Variant = entry.get("locks_menu", [])
				if saved_locks is Array:
					for lock_value in (saved_locks as Array):
						var lock_action := str(lock_value).strip_edges()
						if not lock_action.is_empty():
							mission.locks_menu_actions.append(lock_action)
				var specified_cards: Variant = entry.get("player_cards", [])
				if specified_cards is Array:
								for card_id_value in specified_cards:
												var wanted_id := str(card_id_value).strip_edges()
												if not wanted_id.is_empty():
																mission.player_card_ids.append(wanted_id)
				var saved_enemy_stats: Variant = entry.get("enemy_stats", {})
				if saved_enemy_stats is Dictionary:
								for stat_id in (saved_enemy_stats as Dictionary).keys():
												var stat_dict: Variant = (saved_enemy_stats as Dictionary)[stat_id]
												if stat_dict is Dictionary:
																mission.enemy_stats[str(stat_id)] = stat_dict
				var dialogue_list: Variant = entry.get("dialogues", [])
				if dialogue_list is Array:
								for dialogue_value in dialogue_list:
												if dialogue_value is Dictionary:
																mission.dialogues.append({
																				"name": str(dialogue_value.get("name", "")),
																				"photo": str(dialogue_value.get("photo", "")),
																						"text": str(dialogue_value.get("text", "")),
																# v50: где показывать реплику (пусто — до боя).
																"where": str(dialogue_value.get("where", "")).strip_edges(),
																# v52: картинка реплики (обучение в меню).
																"image": str(dialogue_value.get("image", "")),
																})
				var battle_dialogue_list: Variant = entry.get("battle_dialogues", [])
				if battle_dialogue_list is Array:
						for battle_dialogue_value in battle_dialogue_list:
								if battle_dialogue_value is Dictionary:
										mission.battle_dialogues.append({
												# v47: 0 = сразу при входе на экран боя.
												"after_turn": maxi(0, int(battle_dialogue_value.get("after_turn", 1))),
												"name": str(battle_dialogue_value.get("name", "")),
												"photo": str(battle_dialogue_value.get("photo", "")),
												"text": str(battle_dialogue_value.get("text", "")),
												"image": str(battle_dialogue_value.get("image", "")),
										})
				return mission

# v74: ЦЕПОЧКА КАМПАНИИ — миссии в порядке экрана: внутри кампании по
# «порядку» (0 — в конец), миссии без кампании — в самом конце. По этому
# же порядку чит «ownb» пропускает миссии, а «ПРОДОЛЖИТЬ» после победы
# берёт следующую миссию.
static func sorted_chain(missions: Array) -> Array:
	var chain: Array = []
	for mission_value in missions:
		if mission_value is MissionData:
			chain.append(mission_value)
	chain.sort_custom(func(a: MissionData, b: MissionData) -> bool:
		var a_free: bool = a.campaign_id.strip_edges().is_empty() or a.order <= 0
		var b_free: bool = b.campaign_id.strip_edges().is_empty() or b.order <= 0
		var a_order := 999999 if a_free else a.order
		var b_order := 999999 if b_free else b.order
		if a_order != b_order:
			return a_order < b_order
		var a_campaign := a.campaign_id.strip_edges()
		var b_campaign := b.campaign_id.strip_edges()
		if a_campaign != b_campaign:
			if a_campaign.is_empty():
				return false
			if b_campaign.is_empty():
				return true
			return a_campaign < b_campaign
		return a.id < b.id
	)
	return chain

static func _missions_file_path() -> String:
				return Global.get_game_data_path(MISSIONS_FILE)

static func load_all() -> Array[MissionData]:
				var missions: Array[MissionData] = _load_from_file()
				# v187: ВСТРОЕННАЯ КАМПАНИЯ ОБУЧЕНИЯ «Испытание сестринства» (Scripts/
				# TutorialMissions.gd). Встроенные миссии добавляются к missions.json ОДИН раз
				# за профиль (флаг-файл в GameData), после чего файл остаётся единственным
				# источником: их можно править, переставлять и удалять в редакторе миссий,
				# как любые другие. Если файл недоступен для записи — миссии добавляются в
				# память, а запись и флаг повторятся при следующем запуске.
				var flag_path := Global.get_game_data_path(BUILTINS_FLAG_FILE)
				if FileAccess.file_exists(flag_path):
					return missions
				var existing_ids: Dictionary = {}
				for mission in missions:
					if mission != null:
						existing_ids[mission.id] = true
				var appended := false
				for definition_variant in TUTORIAL_SCRIPT.definitions():
					var definition: Dictionary = definition_variant
					var definition_id := str(definition.get("id", "")).strip_edges()
					if definition_id.is_empty() or existing_ids.has(definition_id):
						continue
					var built_in := MissionData.from_dict(definition)
					if built_in != null:
						missions.append(built_in)
						existing_ids[definition_id] = true
						appended = true
				if appended and save_all(missions) == OK:
					var flag := FileAccess.open(flag_path, FileAccess.WRITE)
					if flag != null:
						flag.store_string("v187: built-in tutorial campaign added to missions.json")
						flag.close()
				return missions

static func _load_from_file() -> Array[MissionData]:
				var missions: Array[MissionData] = []
				var path := _missions_file_path()
				if not FileAccess.file_exists(path):
								return missions
				var file := FileAccess.open(path, FileAccess.READ)
				if file == null:
								return missions
				var parsed: Variant = JSON.parse_string(file.get_as_text())
				file.close()
				if parsed is Array:
								for entry in parsed:
												if entry is Dictionary:
																var mission := MissionData.from_dict(entry as Dictionary)
																if mission != null:
																				missions.append(mission)
				return missions

static func save_all(missions: Array[MissionData]) -> Error:
				var list: Array = []
				for mission in missions:
								if mission != null:
												list.append(mission.to_dict())
				var file := FileAccess.open(_missions_file_path(), FileAccess.WRITE)
				if file == null:
								return FileAccess.get_open_error()
				file.store_string(JSON.stringify(list, "\t"))
				file.close()
				return OK

# Загрузка картинки (фон миссии, фото говорящего) по «терпимым» путям:
# res://, gamedata://, user://, абсолютный путь, относительный путь.
static func load_texture(image_path: String) -> Texture2D:
				var normalized := str(image_path).strip_edges()
				if normalized.is_empty():
								return null
				var resolved := normalized
				if normalized.begins_with("gamedata://"):
								resolved = Global.get_game_data_path(normalized.trim_prefix("gamedata://"))
				elif normalized.begins_with("user://"):
								var relative := normalized.trim_prefix("user://")
								var migrated := Global.get_game_data_path(relative)
								resolved = migrated if FileAccess.file_exists(migrated) else ProjectSettings.globalize_path(normalized)
				elif normalized.begins_with("res://"):
								if FileAccess.file_exists(normalized):
												resolved = normalized
								else:
												resolved = Global.get_game_data_path(normalized.trim_prefix("res://"))
				elif not normalized.is_absolute_path():
								var relative_res := "res://" + normalized.trim_prefix("/")
								resolved = relative_res if FileAccess.file_exists(relative_res) else Global.get_game_data_path(normalized.trim_prefix("/"))
				if not FileAccess.file_exists(resolved):
								return null
				var file := FileAccess.open(resolved, FileAccess.READ)
				if file == null:
								return null
				var bytes := file.get_buffer(file.get_length())
				file.close()
				if bytes.is_empty():
								return null
				var image := Image.new()
				var error: Error = ERR_UNAVAILABLE
				match resolved.get_extension().to_lower():
								"png":
												error = image.load_png_from_buffer(bytes)
								"jpg", "jpeg":
												error = image.load_jpg_from_buffer(bytes)
								"webp":
												error = image.load_webp_from_buffer(bytes)
				if error != OK:
								return null
				# v148: мипмапы крупных фонов/фото миссий — до создания текстуры
				# (паттерн обложек карт v146, отзыв №3).
				CardDatabase.apply_mipmaps_if_large(image)
				return ImageTexture.create_from_image(image)

# Компактное описание наград миссии (для карточки в кампании).
func rewards_summary() -> String:
				# v49: сначала канонический список.
				if not rewards.is_empty():
								var listed: Array[String] = []
								for reward_entry in rewards:
												var kind := str(reward_entry.get("type", ""))
												var count := maxi(0, int(reward_entry.get("count", 0)))
												if count <= 0:
																continue
												match kind:
																"bbucks":
																				listed.append("%d Б$" % count)
																"silver":
																				listed.append("%d Ag" % count)
																"gold":
																				listed.append("%d Au" % count)
																"material":
																				listed.append("%d М" % count)
																"modifier":
																				listed.append(LocX.t("modifikator_d") % count)
																"pack":
																				listed.append(LocX.t("pak_d") % count)
																"fragment":
																				listed.append(LocX.t("un_fragment_d") % count)
																"card_fragment":
																				listed.append(LocX.t("fragment_karty_d") % count)
																"card":
																				listed.append(LocX.t("karta_d") % count)
								return ", ".join(listed) if not listed.is_empty() else "—"
				var parts: Array[String] = []
				if reward_bbucks > 0:
								parts.append("%d Б$" % reward_bbucks)
				if reward_silver > 0:
								parts.append("%d Ag" % reward_silver)
				if reward_gold > 0:
								parts.append("%d Au" % reward_gold)
				if reward_material > 0:
								parts.append("%d М" % reward_material)
				# v47: предметные награды в компактном описании.
				if reward_modifier_count > 0 and not reward_modifier_kind.is_empty():
								parts.append(LocX.t("modifikator_d") % reward_modifier_count)
				if reward_pack_count > 0 and reward_pack_rarity >= 0:
								parts.append(LocX.t("pak_d") % reward_pack_count)
				if reward_fragment_count > 0 and not reward_fragment_kind.is_empty():
								parts.append(LocX.t("un_fragment_d") % reward_fragment_count)
				if reward_card_count > 0 and not reward_card_id.is_empty():
								parts.append(LocX.t("karta_d") % reward_card_count)
				return ", ".join(parts) if not parts.is_empty() else "—"
