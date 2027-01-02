# v190: ЯДРО ПРАВИЛ БОЯ. Единое описание правил урона / контратаки / лечения / фланга:
# реальный бой (Battle.gd) и прогноз (Battle.gd, _get_*_forecast) вызывают ОДНИ И ТЕ ЖЕ
# функции. Все функции static и чистые: работают только с обычными словарями и числами,
# НЕ обращаются к Card / Global / Battle. Снимок карты для правил (словарь с ключами
# attack/taken/hardcore/monster/...) строит Battle._rules_card_state(card).
# Правила-«шаги» возвращают {base, steps}: бой считает сумму ВМЕСТЕ с текстом формулы для
# журнала (calculate_damage), прогноз — только сумму (damage_amount) — арифметика одна.
# Случайные эффекты (крит, ловушки) принимают параметр deterministic: бой передаёт false
# (бросок кубика), прогноз — true (ожидаемое/детерминированное значение, генератор не
# используется). balance — раздел combat из GameData/game_balance.cfg.
extends RefCounted

# v191: те же значения, что константы Battle.gd (CASINO_HIGH_HP_THRESHOLD / CASINO_HEAL_ALL_ZONES_SCALE).
const HIGH_HP_THRESHOLD := 40
const HEAL_ALL_ZONES_SCALE := 0.75


# --- v190: чистые формулы -----------------------------------------------------------------

# v190: тело дословно из Battle._calculate_damage_breakdown (параметр назван base по наряду).
static func calculate_damage(base: float, steps: Array) -> Dictionary:
	var running_value := maxf(0.0, base)
	var formula_lines: Array[String] = [LocX.t("base_s") % _format_damage_value(running_value)]
	for step in steps:
		var previous_value := running_value
		var multiplier := float(step.get("multiplier", 1.0))
		var raw_value := previous_value * multiplier
		var round_after := bool(step.get("floor_after", true))
		running_value = float(floori(raw_value)) if round_after else raw_value
		var label := str(step.get("label", LocX.t("modifier")))
		var rounding_note := LocX.t("rounded_down") if round_after else ""
		formula_lines.append("%s: %s × %s = %s%s" % [label, _format_damage_value(previous_value), _format_damage_value(multiplier), _format_damage_value(running_value), rounding_note])
	var final_amount := maxi(0, floori(running_value))
	return {"amount": final_amount, "formula": "\n".join(formula_lines)}


# v190: тело из Battle._format_damage_value — нужно для дословного calculate_damage.
static func _format_damage_value(value: float) -> String:
	if is_equal_approx(value, float(roundi(value))):
		return str(roundi(value))
	return "%.2f" % value


# v191: только сумма шагов — та же арифметика, что в calculate_damage, без текста формулы
# (прогноз строит тысячи шагов за пересчёт, журнал ему не нужен).
static func damage_amount(base: float, steps: Array) -> int:
	var running_value := maxf(0.0, base)
	for step in steps:
		var previous_value := running_value
		var multiplier := float(step.get("multiplier", 1.0))
		var raw_value := previous_value * multiplier
		var round_after := bool(step.get("floor_after", true))
		running_value = float(floori(raw_value)) if round_after else raw_value
	return maxi(0, floori(running_value))


# v190: тело из Battle._get_defense_modifiers. connections — связи защиты карты (зона → индекс
# врага), balance — раздел combat. Вместо Card.connections — параметр, вместо _combat_value —
# balance.get. Возвращает {"atk": множитель атаки, "taken": множитель урона по зонам}.
static func defense_modifiers(connections: Dictionary, balance: Dictionary) -> Dictionary:
	var taken := {
		"front": float(balance.get("single_front_taken", 1.0)),
		"top": float(balance.get("single_top_taken", 0.75)),
		"back": float(balance.get("single_back_taken", 1.5))
	}
	var atk := 1.0
	var has_front: bool = connections.has("front")
	var has_top: bool = connections.has("top")
	var has_back: bool = connections.has("back")
	var count := int(has_front) + int(has_top) + int(has_back)
	if count == 0:
		return {"atk": atk, "taken": taken}
	if count == 1:
		if has_front: atk = float(balance.get("single_front_attack", 1.0))
		elif has_top: atk = float(balance.get("single_top_attack", 0.75))
		elif has_back: atk = float(balance.get("single_back_attack", 1.5))
	elif count == 2:
		if has_front and has_top:
			atk = float(balance.get("front_top_attack", 1.25))
			taken = {
				"front": float(balance.get("front_top_front_taken", 1.0)),
				"top": float(balance.get("front_top_top_taken", 1.0)),
				"back": float(balance.get("front_top_back_taken", 1.0))
			}
		elif has_top and has_back:
			atk = float(balance.get("top_back_attack", 1.75))
			taken = {
				"front": float(balance.get("top_back_front_taken", 1.0)),
				"top": float(balance.get("top_back_top_taken", 1.5)),
				"back": float(balance.get("top_back_back_taken", 1.5))
			}
		elif has_front and has_back:
			atk = float(balance.get("front_back_attack", 2.0))
			taken = {
				"front": float(balance.get("front_back_front_taken", 1.5)),
				"top": float(balance.get("front_back_top_taken", 0.75)),
				"back": float(balance.get("front_back_back_taken", 1.5))
			}
	else:
		atk = float(balance.get("front_top_back_attack", 3.0))
		taken = {
			"front": float(balance.get("triple_front_taken", 1.5)),
			"top": float(balance.get("triple_top_taken", 1.5)),
			"back": float(balance.get("triple_back_taken", 1.5))
		}
	return {"atk": atk, "taken": taken}


# --- v191: общие множители ---------------------------------------------------------------

# v20c: множитель урона по зоне (тело Battle._get_zone_taken_damage_multiplier): пока на
# передней/задней зоне стоит водяной щит, урон идёт по множителю ВЕРХНЕЙ защиты, умноженному
# на water_shield_damage_multiplier.
static func zone_taken_multiplier(zone: String, water_shield: bool, taken: Dictionary, balance: Dictionary) -> float:
	var zone_multiplier := float(taken.get(zone, 1.0))
	if (zone == "front" or zone == "back") and water_shield:
		var shield_multiplier := float(balance.get("water_shield_damage_multiplier", 1.0))
		var shield_result := float(taken.get("top", zone_multiplier)) * shield_multiplier
		return shield_result
	return zone_multiplier


# v109/v125: множитель МЕСТИ застанённого врага — в ход после стана (double); перк танка
# «мягкий стан» (soft_stun) смягчает до ×1.5. Вне хода мести — 1.0.
static func stun_revenge_multiplier(revenge_turn: int, turn: int, soft_stun: bool) -> float:
	if revenge_turn != turn:
		return 1.0
	if soft_stun:
		return 1.5
	return 2.0


# v94: ЩИТ ЗАБЕГА — карта с перком «щит» поглощает ЛЮБОЙ удар с уроном, раз за бой.
# shield_used — уже потрачен в этом бою.
static func shield_absorbs(defender: Dictionary) -> bool:
	return bool(defender.get("shield_perk", false)) and not bool(defender.get("shield_used", false))


# ЛОВУШКИ (BOOBY_TRAPS): одна попытка на всю мультиатаку врага (attempted), в стане карты
# ловушки не работают (v182). deterministic=true (прогноз) — кубик не бросается: срабатывание
# только при гарантированном шансе (≥100%), иначе удар без ловушки.
static func trap_roll(defender: Dictionary, zone_ok: bool, attempted: bool, balance: Dictionary, deterministic: bool) -> Dictionary:
	var has_traps := zone_ok and bool(defender.get("booby", false)) and int(defender.get("stun_turns", 0)) <= 0
	if not has_traps or attempted:
		return {"attempted": attempted, "hit": false, "avoids": false, "counter": false}
	var avoid_chance := float(balance.get("booby_traps_avoid_chance", 100.0))
	var counter_chance := float(balance.get("booby_traps_counter_chance", 100.0))
	var avoids := false
	var counter := false
	if deterministic:
		avoids = avoid_chance >= 100.0
		counter = counter_chance >= 100.0
	else:
		avoids = randf() * 100.0 < avoid_chance
		counter = randf() * 100.0 < counter_chance
	return {"attempted": true, "hit": avoids or counter, "avoids": avoids, "counter": counter}


# v114/v116: КРИТ КАРТЫ + усиление контратаки (тело Battle._casino_crit_multiplier):
# крит (crit_bonus → ×max(1.5, crit_mult)), counter_mult, «ЗАРЯД» (+50% за ход без атак,
# до ×2.5), «ВЕРЗИЛА» (+vs_high_hp по врагу с HP ≥ HIGH_HP_THRESHOLD).
# deterministic=true (прогноз): вместо броска — ОЖИДАЕМЫЙ множитель крита 1 + p×(m−1).
# Возвращает {"multiplier": float, "crit": bool} (crit — был ли крит для надписи в бою).
static func crit_multiplier(card: Dictionary, target_defense: int, deterministic: bool) -> Dictionary:
	var result := 1.0
	var crit := false
	if bool(card.get("crit_active", false)):
		var crit_bonus := float(card.get("crit_bonus", 0.0))
		if crit_bonus > 0.0:
			var crit_mult := maxf(1.5, float(card.get("crit_mult", 0.0)))
			if deterministic:
				result *= 1.0 + crit_bonus * (crit_mult - 1.0)
			elif randf() < crit_bonus:
				crit = true
				result *= crit_mult
		var counter_mult := float(card.get("counter_mult", 0.0))
		if counter_mult > 0.0:
			result *= counter_mult
		var charge_stacks := int(card.get("charge_turns", 0))
		if charge_stacks > 0:
			result *= 1.0 + 0.5 * float(charge_stacks)
		var vs_high_hp := float(card.get("vs_high_hp", 0.0))
		if vs_high_hp > 0.0 and target_defense >= HIGH_HP_THRESHOLD:
			result *= 1.0 + vs_high_hp
	return {"multiplier": result, "crit": crit}


# v141: перки дамагера «ФОКУС» (все контратаки раунда по ОДНОЙ цели) / «ВЕЕР» (по ДВУМ И
# БОЛЕЕ разным целям). target_count — сколько разных врагов карта била контратакой в раунде
# (считая текущего). Бонус прибавляется к урону контратаки.
static func counter_target_bonus(same_bonus: int, diff_bonus: int, target_count: int) -> int:
	if same_bonus <= 0 and diff_bonus <= 0:
		return 0
	if target_count == 1 and same_bonus > 0:
		return same_bonus
	if target_count >= 2 and diff_bonus > 0:
		return diff_bonus
	return 0


# --- v191: шаги правил (боец и прогноз) ---------------------------------------------------

# УДАР ВРАГА ПО ЗАЩИТЕ ИГРОКА — шаги формулы (одно описание для обычной атаки, группы
# мультизащиты и прогноза): множитель мультиудара (карта без HARDCORE) → «каменная кожа»
# (dmg_cut) → передняя: КУСТЫ ×bushes_front_damage_multiplier, «МОНСТР» ×1.5 (без щита),
# множитель зоны; верхняя: множитель зоны; задняя: «МОНСТР» ×2 (без щита) ЛИБО, для группы
# мультизащиты (back_always_double), всегда ×2, множитель зоны. База = атака врага × месть
# за стан (attacker.stun_revenge). water_shield — на зоне удара стоит водяной щит.
# Возвращает {"base": float, "steps": Array}.
static func enemy_hit_steps(attacker: Dictionary, defender: Dictionary, zone: String, water_shield: bool, hit_multiplier: int, back_always_double: bool, balance: Dictionary) -> Dictionary:
	var steps: Array[Dictionary] = []
	if not bool(defender.get("hardcore", false)):
		steps.append({"label": LocX.t("re_hit_multiplier_d") % hit_multiplier, "multiplier": float(hit_multiplier), "floor_after": false})
	var dmg_cut := float(defender.get("dmg_cut", 0.0))
	if dmg_cut > 0.0:
		steps.append({"label": LocX.t("casino_dmg_cut_label_d") % int(round(dmg_cut * 100.0)), "multiplier": 1.0 - dmg_cut, "floor_after": true})
	var taken: Dictionary = defender.get("taken", {})
	var monster := bool(attacker.get("monster", false))
	match zone:
		"front":
			if bool(defender.get("bushes", false)):
				steps.append({"label": LocX.t("bushes_damage_modifier"), "multiplier": float(balance.get("bushes_front_damage_multiplier", 0.5)), "floor_after": true})
			var front_multiplier: float = zone_taken_multiplier("front", water_shield, taken, balance)
			if monster and not water_shield:
				steps.append({"label": LocX.t("monster_damage_to_front_defense_1_5"), "multiplier": 1.5, "floor_after": true})
			var front_label: String = LocX.t("front_defense_modifier")
			if water_shield:
				front_label = LocX.t("water_shield_front_2f_replaced_by_top_2f") % [float(taken["front"]), front_multiplier]
			steps.append({"label": front_label, "multiplier": front_multiplier, "floor_after": true})
		"top":
			steps.append({"label": LocX.t("top_defense_modifier"), "multiplier": float(taken["top"]), "floor_after": true})
		"back":
			var back_multiplier: float = zone_taken_multiplier("back", water_shield, taken, balance)
			if not water_shield:
				if back_always_double:
					steps.append({"label": LocX.t("back_defense_damage_2"), "multiplier": 2.0, "floor_after": true})
				elif monster:
					steps.append({"label": LocX.t("monster_damage_to_back_defense_2"), "multiplier": 2.0, "floor_after": true})
			var back_label: String = LocX.t("back_defense_modifier")
			if water_shield:
				back_label = LocX.t("water_shield_back_2f_replaced_by_top_2f") % [float(taken["back"]), back_multiplier]
			steps.append({"label": back_label, "multiplier": back_multiplier, "floor_after": true})
		_:
			return {"base": 0.0, "steps": []}
	return {"base": float(attacker.get("attack", 0)) * float(attacker.get("stun_revenge", 1.0)), "steps": steps}


# КОНТРАТАКА карты игрока по врагу (обычная атака, группа мультизащиты и прогноз): атака ×
# крит/усиление контратаки (crit_multiplier) → общий множитель контратаки → множитель связи
# защиты (atk_mod) → множитель стана карты (kill_factor, метки убийства v181).
# attacker_defense — ТЕКУЩЕЕ HP врага (для «ВЕРЗИЛЫ»). Возвращает {"base", "steps", "crit"}.
static func counter_steps(defender: Dictionary, attack: int, attacker_defense: int, balance: Dictionary, deterministic: bool) -> Dictionary:
	var crit: Dictionary = crit_multiplier(defender, attacker_defense, deterministic)
	var steps: Array[Dictionary] = [
		{"label": LocX.t("total_counterattack_multiplier"), "multiplier": float(balance.get("counter_attack_multiplier", 1.0)), "floor_after": false},
		{"label": LocX.t("link_attack_modifier"), "multiplier": float(defender.get("atk_mod", 1.0)), "floor_after": true},
		{"label": LocX.t("kill_mark_stun_step"), "multiplier": float(defender.get("kill_factor", 1.0)), "floor_after": true}
	]
	return {"base": float(attack) * float(crit["multiplier"]), "steps": steps, "crit": bool(crit["crit"])}


# ПОДНЯТАЯ ЗАЩИТА: дополнительный урон контратаки — (raised_defense_multiplier − 1) от урона
# контратаки (floor). Бой показывает его отдельной цифрой, прогноз прибавляет к контратаке.
static func raised_counter_steps(counter: int, balance: Dictionary) -> Dictionary:
	var extra_multiplier := maxf(0.0, float(balance.get("raised_defense_multiplier", 2.0)) - 1.0)
	return {"base": float(counter), "steps": [{"label": LocX.t("counterattack_extra_damage_2"), "multiplier": extra_multiplier, "floor_after": true}]}


# РАЗЪЯРЁННАЯ атака (враг бьёт свою оглушительницу): множитель ярости (enraged_damage_multiplier,
# по умолчанию 1.0 — шаг есть только при ≠1) → «каменная кожа» → множитель зоны (без «Монстра»,
# кустов и мести). База = атака врага. Возвращает {"base", "steps"}.
static func enraged_hit_steps(attacker: Dictionary, defender: Dictionary, zone: String, water_shield: bool, balance: Dictionary) -> Dictionary:
	var rage_multiplier := float(balance.get("enraged_damage_multiplier", 1.0))
	var steps: Array[Dictionary] = []
	if rage_multiplier != 1.0:
		steps.append({"label": LocX.t("rage_damage_multiplier"), "multiplier": rage_multiplier, "floor_after": false})
	var dmg_cut := float(defender.get("dmg_cut", 0.0))
	if dmg_cut > 0.0:
		steps.append({"label": LocX.t("casino_dmg_cut_label_d") % int(round(dmg_cut * 100.0)), "multiplier": 1.0 - dmg_cut, "floor_after": true})
	var taken: Dictionary = defender.get("taken", {})
	match zone:
		"top":
			steps.append({"label": LocX.t("top_defense_modifier"), "multiplier": float(taken["top"]), "floor_after": true})
		"front":
			var front_multiplier: float = zone_taken_multiplier("front", water_shield, taken, balance)
			var front_label := LocX.t("front_defense_modifier")
			if water_shield:
				front_label = LocX.t("water_shield_front_2f_replaced_by_top_2f") % [float(taken["front"]), front_multiplier]
			steps.append({"label": front_label, "multiplier": front_multiplier, "floor_after": true})
		"back":
			var back_multiplier: float = zone_taken_multiplier("back", water_shield, taken, balance)
			var back_label := LocX.t("back_defense_modifier")
			if water_shield:
				back_label = LocX.t("water_shield_back_2f_replaced_by_top_2f") % [float(taken["back"]), back_multiplier]
			steps.append({"label": back_label, "multiplier": back_multiplier, "floor_after": true})
		_:
			return {"base": 0.0, "steps": []}
	return {"base": float(attacker.get("attack", 0)), "steps": steps}


# КОНТРАТАКА оглушительницы по разъярённому врагу: атака × множитель контратаки ярости →
# множитель связи → множитель стана карты. Без крита и бонусов целей.
static func enraged_counter_steps(defender: Dictionary, balance: Dictionary) -> Dictionary:
	var steps: Array[Dictionary] = [
		{"label": LocX.t("counterattack_coefficient"), "multiplier": float(balance.get("enraged_counter_attack_multiplier", 0.5)), "floor_after": false},
		{"label": LocX.t("link_attack_modifier"), "multiplier": float(defender.get("atk_mod", 1.0)), "floor_after": true},
		{"label": LocX.t("kill_mark_stun_step"), "multiplier": float(defender.get("kill_factor", 1.0)), "floor_after": true}
	]
	return {"base": float(defender.get("attack", 0)), "steps": steps}


# ФЛАНГ (тыловое лечение): атака источника × коэффициент фланга → ×2 при перке «Двойной фланг»
# (flank_power) → множитель связи источника. attack передаётся отдельно: в прогнозе атака
# источника может быть уже изменена «вдохновлением» от лечения.
static func flank_steps(attack: int, source: Dictionary, balance: Dictionary) -> Dictionary:
	var steps: Array[Dictionary] = [
		{"label": LocX.t("flank_attack_coefficient"), "multiplier": float(balance.get("flank_attack_multiplier", 0.5)), "floor_after": false}
	]
	if bool(source.get("flank_power", false)):
		steps.append({"label": LocX.t("casino_flank_power_label"), "multiplier": 2.0, "floor_after": true})
	steps.append({"label": LocX.t("source_link_attack_modifier"), "multiplier": float(source.get("atk_mod", 1.0)), "floor_after": true})
	return {"base": float(attack), "steps": steps}


# --- v191: лечение -------------------------------------------------------------------------

# v114/v141: сила лечения = (атака хилера + heal_bonus) × max(1, heal_mult).
static func heal_amount(source: Dictionary) -> int:
	var heal_mult := maxf(1.0, float(source.get("heal_mult", 0.0)))
	return maxi(0, roundi(float(int(source.get("attack", 0)) + int(source.get("heal_bonus", 0))) * heal_mult))


# heal_gift — дополнительная защита леченой зоне.
static func heal_gift(source: Dictionary) -> int:
	return int(source.get("heal_gift", 0))


# heal_inspire — прибавка атаки ЦЕЛИ лечения (не врагу и не самому себе).
static func heal_inspire(source: Dictionary, target: Dictionary) -> int:
	if int(source.get("id", 0)) == int(target.get("id", 0)) or bool(target.get("enemy", false)):
		return 0
	return int(source.get("heal_inspire", 0))


# v162: «ХИЛ ВСЕХ ЗАЩИТ» — каждая зона цели получает 75% лечения одной зоны.
static func heal_all_zone_amount(amount: int, gift: int) -> int:
	return maxi(0, roundi((float(amount) + float(gift)) * HEAL_ALL_ZONES_SCALE))


# ЛЕЧЕНИЕ ОДНОЙ ЗОНЫ — что меняется у цели и источника (одно описание для боя и прогноза):
# цель получает amount + gift (при all_zones — 75% суммы без подарка), верхняя защита
# хилера «отдаётся» при лечении верхней (если у обеих карт она есть), передняя/задняя зона
# цели после лечения получает водяной щит (water_shield). Возвращает {"amount", "gift",
# "target_delta", "source_top_delta", "water_shield"}.
static func heal_effect(source: Dictionary, target: Dictionary, zone: String, all_zones: bool) -> Dictionary:
	var amount := heal_amount(source)
	var gift := heal_gift(source)
	if all_zones:
		amount = heal_all_zone_amount(amount, gift)
		gift = 0
	var source_top_delta := 0
	if zone == "top" and int(source.get("def_top", 0)) > 0 and int(target.get("def_top", 0)) > 0:
		source_top_delta = amount
	return {
		"amount": amount,
		"gift": gift,
		"target_delta": amount + gift,
		"source_top_delta": source_top_delta,
		"water_shield": zone == "front" or zone == "back"
	}
