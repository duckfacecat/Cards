# v187: ВСТРОЕННАЯ КАМПАНИЯ ОБУЧЕНИЯ «ИСПЫТАНИЕ СЕСТРИНСТВА».
# Ведущая — Вивьен, опытная и слегка надменная, но дружелюбная старшая сестра
# сестринства «Ночного плюща»; она проводит для новичка испытание на вступление,
# и это испытание — обучение. Пять миссий: экскурсия по дому (без врагов, с
# репликами в пунктах меню), карты и связи, зоны/грязь/лечение, способности и
# энергия, экзамен. Управление и правила объясняются репликами ДО боя, репликами
# ПО ХОДУ боя (after_turn 0 = сразу при входе в бой) и репликами в меню (where).
#
# Все тексты — КЛЮЧИ локализации (ru/en/ar/es/zh в LocX.gd и Translations/*.json,
# ключи pledge_*). Миссии попадают в GameData/missions.json один раз
# (MissionData.load_all, флаг-файл missions_builtins_v187.flag) и дальше правятся
# в РЕДАКТОРЕ МИССИЙ как обычные: формы показывают переводы, изменённый текст
# сохраняется в GameData/Translations/<язык>.json.
#
# Враги — обычные карты врагов, ослабленные БОНУСАМИ mission.enemy_stats (+N/-N
# к атаке и здоровью карты): custom_Damion_Dayski 14/40, custom_Jax_Slayher 18/70,
# custom_Rob_Piper 14/90, custom_Isiah_Maxwell 8/80 (тройной удар),
# custom_Jason_Luv 5/18 (тройной удар + ярость). Карты игрока — карты без перков
# (attack 14–18, зоны ~50): всё предсказуемо для обучения. Любое поле можно
# поменять в редакторе миссий (включая врагов, карты и награды).
const HOST := "pledge_host_name"
const CAMPAIGN := "sorority_pledge"
const CAMPAIGN_TITLE := "pledge_campaign_title"


static func _line(text_key: String, where: String = "") -> Dictionary:
	return {"name": HOST, "photo": "", "text": text_key, "where": where, "image": ""}


static func _battle_line(after_turn: int, text_key: String) -> Dictionary:
	return {"after_turn": after_turn, "name": HOST, "photo": "", "text": text_key, "image": ""}


# --- 1. ПРИЁМ В ДОМ — экскурсия по меню, бой без врагов --------------------
static func _mission_1() -> Dictionary:
	var id := "mission_pledge_1"
	return {
		"id": id,
		"title": "pledge_1_title",
		"description": "pledge_1_description",
		"background": "",
		"dialogue_background": "",
		# Врагов нет: бой заканчивается первым же завершённым ходом.
		"enemies": [],
		"enemy_stats": {},
		"player_cards": ["card_addison_belgium", "card_chloe_amour"],
		"rewards": [{"type": "bbucks", "count": 10}],
		"reward_bbucks": 10,
		"use_dialogues": true,
		"dialogues": [
			_line("pledge_1_dialog_1_text"),
			_line("pledge_1_dialog_2_text"),
			_line("pledge_1_dialog_3_text"),
			# Реплики ЭКСКУРСИИ показывают пункты меню (по порядку очереди).
			_line("pledge_1_menu_1_text", "menu"),
			_line("pledge_1_menu_2_text", "deck"),
			_line("pledge_1_menu_3_text", "shop"),
			_line("pledge_1_menu_4_text", "collection"),
			_line("pledge_1_menu_5_text", "room"),
		],
		"battle_dialogues": [
			_battle_line(0, "pledge_1_battle_1_text"),
		],
		"requirement": "",
		"music": "",
		"campaign": CAMPAIGN,
		"campaign_title": CAMPAIGN_TITLE,
		"order": 1,
		"skippable": true,
		"locks_menu": [],
	}


# --- 2. КАРТЫ НА СТОЛ — разыграть карту, связать с врагом, контратака --------
static func _mission_2() -> Dictionary:
	return {
		"id": "mission_pledge_2",
		"title": "pledge_2_title",
		"description": "pledge_2_description",
		"background": "",
		"dialogue_background": "",
		"enemies": ["custom_Damion_Dayski"],
		"enemy_stats": {"custom_Damion_Dayski": {"attack": -10, "defense": -28}},
		"player_cards": ["card_addison_belgium", "card_gabbie_carter"],
		"rewards": [{"type": "bbucks", "count": 20}],
		"reward_bbucks": 20,
		"use_dialogues": true,
		"dialogues": [
			_line("pledge_2_dialog_1_text"),
			_line("pledge_2_dialog_2_text"),
			_line("pledge_2_dialog_3_text"),
			_line("pledge_2_dialog_4_text"),
		],
		"battle_dialogues": [
			_battle_line(0, "pledge_2_battle_1_text"),
			_battle_line(1, "pledge_2_battle_2_text"),
			_battle_line(2, "pledge_2_battle_3_text"),
			_battle_line(3, "pledge_2_battle_4_text"),
		],
		"requirement": "",
		"music": "",
		"campaign": CAMPAIGN,
		"campaign_title": CAMPAIGN_TITLE,
		"order": 2,
		"skippable": true,
		"locks_menu": [],
	}


# --- 3. ТРИ ЗОНЫ, ГРЯЗЬ И ЛЕЧЕНИЕ ---------------------------------------------
static func _mission_3() -> Dictionary:
	return {
		"id": "mission_pledge_3",
		"title": "pledge_3_title",
		"description": "pledge_3_description",
		"background": "",
		"dialogue_background": "",
		"enemies": ["custom_Damion_Dayski", "custom_Jax_Slayher"],
		"enemy_stats": {
			"custom_Damion_Dayski": {"attack": -10, "defense": -24},
			"custom_Jax_Slayher": {"attack": -14, "defense": -50},
		},
		"player_cards": ["card_addison_belgium", "card_gabbie_carter", "card_chloe_amour"],
		"rewards": [{"type": "bbucks", "count": 30}],
		"reward_bbucks": 30,
		"use_dialogues": true,
		"dialogues": [
			_line("pledge_3_dialog_1_text"),
			_line("pledge_3_dialog_2_text"),
			_line("pledge_3_dialog_3_text"),
			_line("pledge_3_dialog_4_text"),
		],
		"battle_dialogues": [
			_battle_line(0, "pledge_3_battle_1_text"),
			_battle_line(1, "pledge_3_battle_2_text"),
			_battle_line(3, "pledge_3_battle_3_text"),
		],
		"requirement": "",
		"music": "",
		"campaign": CAMPAIGN,
		"campaign_title": CAMPAIGN_TITLE,
		"order": 3,
		"skippable": true,
		"locks_menu": [],
	}


# --- 4. СПОСОБНОСТИ И ЭНЕРГИЯ -------------------------------------------------
static func _mission_4() -> Dictionary:
	return {
		"id": "mission_pledge_4",
		"title": "pledge_4_title",
		"description": "pledge_4_description",
		"background": "",
		"dialogue_background": "",
		"enemies": ["custom_Jason_Luv", "custom_Damion_Dayski"],
		"enemy_stats": {
			"custom_Jason_Luv": {"attack": -3, "defense": -8},
			"custom_Damion_Dayski": {"attack": -10, "defense": -20},
		},
		"player_cards": ["card_addison_belgium", "card_gabbie_carter", "card_chloe_amour", "card_karla_kush"],
		"rewards": [{"type": "bbucks", "count": 40}],
		"reward_bbucks": 40,
		"use_dialogues": true,
		"dialogues": [
			_line("pledge_4_dialog_1_text"),
			_line("pledge_4_dialog_2_text"),
			_line("pledge_4_dialog_3_text"),
		],
		"battle_dialogues": [
			_battle_line(0, "pledge_4_battle_1_text"),
			_battle_line(1, "pledge_4_battle_2_text"),
			_battle_line(2, "pledge_4_battle_3_text"),
		],
		"requirement": "",
		"music": "",
		"campaign": CAMPAIGN,
		"campaign_title": CAMPAIGN_TITLE,
		"order": 4,
		"skippable": true,
		"locks_menu": [],
	}


# --- 5. ЭКЗАМЕН — три врага, всё сразу ----------------------------------------
static func _mission_5() -> Dictionary:
	return {
		"id": "mission_pledge_5",
		"title": "pledge_5_title",
		"description": "pledge_5_description",
		"background": "",
		"dialogue_background": "",
		"enemies": ["custom_Damion_Dayski", "custom_Rob_Piper", "custom_Isiah_Maxwell"],
		"enemy_stats": {
			"custom_Damion_Dayski": {"attack": -6, "defense": -16},
			"custom_Rob_Piper": {"attack": -10, "defense": -70},
			"custom_Isiah_Maxwell": {"attack": -6, "defense": -60},
		},
		"player_cards": ["card_addison_belgium", "card_gabbie_carter", "card_chloe_amour", "card_karla_kush", "card_keira_nicole"],
		"rewards": [{"type": "bbucks", "count": 60}, {"type": "pack", "rarity": 0, "count": 1}],
		"reward_bbucks": 60,
		"use_dialogues": true,
		"dialogues": [
			_line("pledge_5_dialog_1_text"),
			_line("pledge_5_dialog_2_text"),
			_line("pledge_5_dialog_3_text"),
		],
		"battle_dialogues": [
			_battle_line(0, "pledge_5_battle_1_text"),
			_battle_line(1, "pledge_5_battle_2_text"),
			_battle_line(3, "pledge_5_battle_3_text"),
			_battle_line(5, "pledge_5_battle_4_text"),
		],
		"requirement": "",
		"music": "",
		"campaign": CAMPAIGN,
		"campaign_title": CAMPAIGN_TITLE,
		"order": 5,
		"skippable": true,
		"locks_menu": [],
	}


# Список встроенных миссий в порядке прохождения (формат missions.json).
static func definitions() -> Array:
	return [
		_mission_1(),
		_mission_2(),
		_mission_3(),
		_mission_4(),
		_mission_5(),
	]
