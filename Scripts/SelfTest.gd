# v187: САМОПРОВЕРКА — инструмент разработчика. ИГРУ НЕ МЕНЯЕТ.
# • F8 в главном меню — тесты чистых формул боя: экземпляр скрипта Battle.gd БЕЗ
#   добавления в дерево, на нём вызываются _calculate_damage_breakdown и
#   _get_defense_modifiers на фиксированных входах; результат сверяется с
#   GameData/formula_baseline.json (первый запуск — записывает baseline), затем free().
# • F9 в бою (ход игрока, не _busy) — parity-тест «прогноз / факт»: для каждой своей
#   карты на столе снимается прогноз (_get_card_defense_forecast) и для врагов HP
#   (_get_enemy_hp_forecast), затем выполняется _do_end_turn() с ускорением анимаций,
#   бой ждёт конца фазы, и фактические current_top/front/back и current_defense
#   врагов сравниваются с прогнозом. Многовариантный прогноз («?») — SKIP, не FAIL.
# • Перед parity-прогоном ставится seed(12345); в отчёте — предупреждение, что карты
#   с BOOBY_TRAPS/критом дают недетерминизм (прогноз их не моделирует).
# • Отчёт — GameData/selftest_report.txt, человекочитаемый (PASS/FAIL/SKIP), секции
#   дописываются. Короткий тост в меню/бою: «SELFTEST: N PASS / M FAIL, см. файл».
extends RefCounted

const REPORT_FILE_NAME := "selftest_report.txt"
const BASELINE_FILE_NAME := "formula_baseline.json"
const BASELINE_VERSION := 1
const UiStyleScript := preload("res://Scripts/UiStyle.gd")
const PARITY_SEED: int = 12345
const PHASE_TIMEOUT_MSEC: int = 30000
const STATUS_PASS := "PASS"
const STATUS_FAIL := "FAIL"
const STATUS_SKIP := "SKIP"
const ZONE_NAMES: Array[String] = ["top", "front", "back"]
# Фиксированные входы для _calculate_damage_breakdown (база урона + шаги-множители).
const DAMAGE_CASES: Array = [
	{"base_damage": 10.0, "steps": []},
	{"base_damage": 10.0, "steps": [{"multiplier": 1.5, "label": "TEST_A"}]},
	{"base_damage": 7.0, "steps": [{"multiplier": 1.5, "label": "TEST_A"}]},
	{"base_damage": 10.0, "steps": [{"multiplier": 1.5, "label": "TEST_A", "floor_after": false}]},
	{"base_damage": 7.0, "steps": [{"multiplier": 1.5, "label": "TEST_A", "floor_after": false}, {"multiplier": 1.5, "label": "TEST_B"}]},
	{"base_damage": 10.0, "steps": [{"multiplier": 0.3, "label": "TEST_A"}, {"multiplier": 5.0, "label": "TEST_B"}]},
	{"base_damage": 10.0, "steps": [{"multiplier": 0.04, "label": "TEST_A"}]},
	{"base_damage": -5.0, "steps": [{"multiplier": 2.0, "label": "TEST_A"}]},
	{"base_damage": 10.0, "steps": [{"label": "TEST_A"}]},
	{"base_damage": 10.0, "steps": [{"multiplier": 1.0, "label": "TEST_A"}]}
]
# Фиксированные входы для _get_defense_modifiers: наборы связей защиты карты.
const DEFENSE_CASES: Array = [
	[], ["front"], ["top"], ["back"], ["front", "top"], ["top", "back"], ["front", "back"], ["front", "top", "back"]
]

# v187: наблюдатель фазы боя. Проверка идёт из _process: этот момент кадра — ПОСЛЕ
# возобновлений по process_frame (фаза закрыта, «подметание» мёртвых карт сделано)
# и ДО шага тинов (ход врага ещё не начался) — единственная точка, где факт
# снимается без гонки. Живёт в корне дерева (не в сцене боя) и всегда завершается.
class ParityPhaseWatcher extends Node:
	signal phase_ended(reason: String)
	var battle: Control = null
	var deadline_msec: int = 0
	var _finished := false

	func _ready() -> void:
		process_mode = Node.PROCESS_MODE_ALWAYS

	func _process(_delta: float) -> void:
		if _finished:
			return
		if not is_instance_valid(battle):
			_finish("closed")
			return
		if not bool(battle.get("_combat_phase_active")):
			_finish("ok")
			return
		# v187: ускорение анимаций — тот же пропуск, что по клику/пробелу в бою.
		battle.call("_skip_animations")
		if Time.get_ticks_msec() >= deadline_msec:
			_finish("timeout")

	func _finish(reason_value: String) -> void:
		if _finished:
			return
		_finished = true
		phase_ended.emit(reason_value)


# --- F8: тесты чистых формул (главное меню) --------------------------------------
# Возвращает {"pass", "fail", "skip", "summary"} — summary для тоста.
static func run_formula_tests() -> Dictionary:
	var lines: Array[String] = []
	var pass_count := 0
	var fail_count := 0
	var skip_count := 0
	# Экземпляр Battle.gd БЕЗ добавления в дерево — только чистые функции.
	var battle: Control = load("res://Scripts/Battle.gd").new() as Control
	if battle == null:
		lines.append("[%s] не удалось создать экземпляр res://Scripts/Battle.gd" % STATUS_FAIL)
		fail_count = 1
		var failed_counts := _result(pass_count, fail_count, skip_count)
		_append_report("F8 · ТЕСТЫ ЧИСТЫХ ФОРМУЛ (главное меню)", lines, failed_counts)
		return failed_counts
	var probe_card := Card.new()
	var baseline: Dictionary = _load_baseline()
	var first_run: bool = baseline.is_empty()
	var language_same: bool = (not first_run) and str(baseline.get("language", "")) == LocX.current_lang()
	var damage_actual: Array = []
	var defense_actual: Array = []
	for case_index in range(DAMAGE_CASES.size()):
		var damage_case: Dictionary = DAMAGE_CASES[case_index]
		var base_damage := float(damage_case.get("base_damage", 0.0))
		var steps: Array = damage_case.get("steps", [])
		var actual: Dictionary = battle.call("_calculate_damage_breakdown", base_damage, steps)
		var actual_entry := {"amount": int(actual.get("amount", -1)), "formula": str(actual.get("formula", ""))}
		damage_actual.append(actual_entry)
		var verdict := _verdict_damage(baseline, case_index, actual_entry, language_same, first_run)
		var status: String = verdict["status"]
		if status == STATUS_PASS:
			pass_count += 1
		elif status == STATUS_FAIL:
			fail_count += 1
		else:
			skip_count += 1
		lines.append("[%s] расчёт урона №%d (база %s, шагов %d): %s" % [status, case_index + 1, _format_damage_value(base_damage), steps.size(), verdict["note"]])
		if str(verdict.get("expected_formula", "")) != str(verdict.get("actual_formula", "")):
			lines.append("      ожидание: %s" % _one_line(str(verdict.get("expected_formula", ""))))
			lines.append("      факт:     %s" % _one_line(str(verdict.get("actual_formula", ""))))
	for case_index in range(DEFENSE_CASES.size()):
		var zones: Array = DEFENSE_CASES[case_index]
		probe_card.connections = {}
		for zone_value in zones:
			probe_card.connections[str(zone_value)] = 0
		var actual: Dictionary = battle.call("_get_defense_modifiers", probe_card)
		var actual_taken: Dictionary = actual.get("taken", {})
		var actual_entry := {"atk": float(actual.get("atk", 0.0)), "taken": actual_taken.duplicate(true)}
		defense_actual.append(actual_entry)
		var verdict := _verdict_defense(baseline, case_index, actual_entry, first_run)
		var status: String = verdict["status"]
		if status == STATUS_PASS:
			pass_count += 1
		elif status == STATUS_FAIL:
			fail_count += 1
		else:
			skip_count += 1
		lines.append("[%s] модификаторы защиты №%d (связи: %s): %s" % [status, case_index + 1, _zones_text(zones), verdict["note"]])
	probe_card.free()
	battle.free()
	if first_run:
		var new_baseline := {"version": BASELINE_VERSION, "language": LocX.current_lang(), "damage": damage_actual, "defense": defense_actual}
		var saved := _save_baseline(new_baseline)
		lines.append("BASELINE: GameData/formula_baseline.json записан заново (%s). Повторный F8 сравнит результаты с ним." % ("успешно" if saved else "НЕ ЗАПИСАЛСЯ — проверьте папку GameData"))
	lines.append("Язык интерфейса: %s · baseline: %s · баланс: GameData/game_balance.cfg" % [LocX.current_lang(), "записан в этом запуске" if first_run else "сверка с файлом"])
	lines.append("ИТОГ: PASS %d · FAIL %d · SKIP %d" % [pass_count, fail_count, skip_count])
	var counts := _result(pass_count, fail_count, skip_count)
	_append_report("F8 · ТЕСТЫ ЧИСТЫХ ФОРМУЛ (главное меню)", lines, counts)
	return counts


static func _verdict_damage(baseline: Dictionary, case_index: int, actual: Dictionary, language_same: bool, first_run: bool) -> Dictionary:
	if first_run:
		return {"status": STATUS_SKIP, "note": "первый запуск — результат записан в baseline"}
	var expected_list: Array = baseline.get("damage", [])
	if case_index >= expected_list.size():
		return {"status": STATUS_FAIL, "note": "нет записи №%d в baseline" % (case_index + 1)}
	var expected: Dictionary = expected_list[case_index]
	var status := STATUS_PASS
	var notes: Array[String] = []
	var expected_amount := int(expected.get("amount", -1))
	var actual_amount := int(actual.get("amount", -1))
	if expected_amount != actual_amount:
		status = STATUS_FAIL
		notes.append("сумма: ожидание %d, факт %d" % [expected_amount, actual_amount])
	else:
		notes.append("сумма %d" % actual_amount)
	if not language_same:
		notes.append("текст формулы: SKIP (язык интерфейса отличается от baseline)")
		if status != STATUS_FAIL:
			status = STATUS_SKIP
	elif str(expected.get("formula", "")) != str(actual.get("formula", "")):
		status = STATUS_FAIL
		notes.append("текст формулы расходится (строки — под этой)")
	else:
		notes.append("текст формулы совпал")
	return {"status": status, "note": "; ".join(notes), "expected_formula": str(expected.get("formula", "")), "actual_formula": str(actual.get("formula", ""))}


static func _verdict_defense(baseline: Dictionary, case_index: int, actual: Dictionary, first_run: bool) -> Dictionary:
	if first_run:
		return {"status": STATUS_SKIP, "note": "первый запуск — результат записан в baseline"}
	var expected_list: Array = baseline.get("defense", [])
	if case_index >= expected_list.size():
		return {"status": STATUS_FAIL, "note": "нет записи №%d в baseline" % (case_index + 1)}
	var expected: Dictionary = expected_list[case_index]
	var status := STATUS_PASS
	var notes: Array[String] = []
	var expected_attack := float(expected.get("atk", 0.0))
	var actual_attack := float(actual.get("atk", 0.0))
	if not is_equal_approx(expected_attack, actual_attack):
		status = STATUS_FAIL
		notes.append("атака: ожидание %s, факт %s" % [_format_damage_value(expected_attack), _format_damage_value(actual_attack)])
	else:
		notes.append("атака %s" % _format_damage_value(actual_attack))
	var expected_taken: Dictionary = expected.get("taken", {})
	var actual_taken: Dictionary = actual.get("taken", {})
	for zone in ZONE_NAMES:
		var expected_zone := float(expected_taken.get(zone, -1.0))
		var actual_zone := float(actual_taken.get(zone, -1.0))
		if not is_equal_approx(expected_zone, actual_zone):
			status = STATUS_FAIL
			notes.append("принимает (%s): ожидание %s, факт %s" % [zone, _format_damage_value(expected_zone), _format_damage_value(actual_zone)])
	if status == STATUS_PASS:
		notes.append("принимаемые зоны совпали")
	return {"status": status, "note": "; ".join(notes)}


# --- F9: parity-тест «прогноз / факт» (бой) --------------------------------------
# Асинхронная: ждёт конца фазы боя, пишет отчёт и показывает тост (если бой жив).
static func run_parity_test(battle: Control) -> void:
	seed(PARITY_SEED)
	var rows := _capture_forecasts(battle)
	var started_msec := Time.get_ticks_msec()
	battle.call("_do_end_turn")
	var lines: Array[String] = []
	var pass_count := 0
	var fail_count := 0
	var skip_count := 0
	lines.append("ВНИМАНИЕ: перед parity-прогоном установлен seed(%d). Карты с перком ЛОВУШКИ (BOOBY_TRAPS) и карты с критом в реальном бое бросают кубик — прогноз их НЕ моделирует, расхождение по таким картам даёт недетерминизм." % PARITY_SEED)
	if not bool(battle.get("_combat_phase_active")):
		lines.append("[%s] фаза боя не запустилась (_busy=%s, _battle_over=%s) — ход не выполнен, прогноз не сверен" % [STATUS_FAIL, str(battle.get("_busy")), str(battle.get("_battle_over"))])
		fail_count += 1
		var not_started := _result(pass_count, fail_count, skip_count)
		_append_report("F9 · PARITY-ПРОГНОЗ «прогноз / факт» (бой)", lines, not_started)
		show_toast(battle, not_started["summary"])
		return
	var tree := battle.get_tree()
	var watcher := ParityPhaseWatcher.new()
	watcher.battle = battle
	watcher.deadline_msec = started_msec + PHASE_TIMEOUT_MSEC
	tree.root.add_child(watcher)
	var reason: String = await watcher.phase_ended
	var elapsed := Time.get_ticks_msec() - started_msec
	watcher.queue_free()
	if reason == "ok":
		lines.append("Фаза боя завершена за %d мс (анимации ускорены). Таблица: карта | зона | прогноз | факт | итог" % elapsed)
	elif reason == "timeout":
		lines.append("[%s] фаза боя не завершилась за %d мс — факт не сверен (боевые диалоги в этот момент не должны быть открыты)" % [STATUS_SKIP, PHASE_TIMEOUT_MSEC])
		skip_count += 1
	else:
		lines.append("[%s] бой закрыт до конца фазы — факт не сверен" % STATUS_SKIP)
		skip_count += 1
	for row_value in rows:
		var row: Dictionary = row_value
		var verdict: Dictionary = _parity_verdict(row)
		var status: String = verdict["status"]
		if status == STATUS_PASS:
			pass_count += 1
		elif status == STATUS_FAIL:
			fail_count += 1
		else:
			skip_count += 1
		lines.append("[%s] %s | %s | прогноз: %s | факт: %s%s" % [status, row["title"], row["zone_text"], row["forecast_text"], verdict["fact_text"], verdict["note"]])
	lines.append("ИТОГ: PASS %d · FAIL %d · SKIP %d" % [pass_count, fail_count, skip_count])
	var counts := _result(pass_count, fail_count, skip_count)
	_append_report("F9 · PARITY-ПРОГНОЗ «прогноз / факт» (бой)", lines, counts)
	show_toast(battle, counts["summary"])


# Снимает прогнозы ДО конца хода: свои карты × 3 зоны защиты, враги × HP.
static func _capture_forecasts(battle: Control) -> Array:
	var rows: Array = []
	var player_slots: Array = battle.get("player_slots")
	for slot_value in player_slots:
		var player_slot: Slot = slot_value as Slot
		if not is_instance_valid(player_slot) or not is_instance_valid(player_slot.current_card):
			continue
		var player_card: Card = player_slot.current_card
		if not player_card.is_on_board:
			continue
		var forecast: Dictionary = battle.call("_get_card_defense_forecast", player_card)
		var values: Dictionary = forecast.get("values", {})
		var death_probability := float(forecast.get("death_probability", 0.0))
		var forecast_dead := bool(forecast.get("dead", false))
		for zone in ZONE_NAMES:
			var forecast_value: Variant = values.get(zone, null)
			rows.append({
				"card": player_card,
				"title": "«%s»" % _card_title(player_card),
				"zone": zone,
				"zone_text": LocX.zone_name(zone),
				"forecast_text": _forecast_text(forecast_value, int(player_card.get("current_" + zone))),
				"forecast": forecast_value,
				"before": int(player_card.get("current_" + zone)),
				"dead": forecast_dead,
				"death_probability": death_probability,
				"enemy": false
			})
	var enemy_slots: Array = battle.get("enemy_slots")
	for enemy_idx in range(enemy_slots.size()):
		var enemy_slot: Slot = enemy_slots[enemy_idx] as Slot
		if not is_instance_valid(enemy_slot) or not is_instance_valid(enemy_slot.current_card):
			continue
		var enemy_card: Card = enemy_slot.current_card
		var participant: Card = battle.call("_get_enemy_hp_forecast_participant", enemy_idx, enemy_card) as Card
		var forecast_value: Variant = null
		var death_probability := 0.0
		if is_instance_valid(participant):
			var hp_forecast: Dictionary = battle.call("_get_enemy_hp_forecast", participant, enemy_idx)
			var hp_values: Dictionary = hp_forecast.get("values", {})
			forecast_value = battle.call("_get_single_or_random_forecast_value", hp_values)
			death_probability = float(hp_forecast.get("death", 0.0))
		rows.append({
			"card": enemy_card,
			"title": "враг «%s»" % _card_title(enemy_card),
			"zone_text": "HP",
			"forecast_text": _forecast_text(forecast_value, int(enemy_card.current_defense)),
			"forecast": forecast_value,
			"before": int(enemy_card.current_defense),
			"dead": death_probability >= 0.999,
			"death_probability": death_probability,
			"enemy": true
		})
	return rows


# Сравнение одной строки: прогноз (снят до хода) против факта (после фазы).
static func _parity_verdict(row: Dictionary) -> Dictionary:
	var card_alive := false
	var alive_card: Card = null
	var card_value: Variant = row.get("card", null)
	if is_instance_valid(card_value):
		alive_card = card_value as Card
		card_alive = alive_card.is_on_board
	var forecast: Variant = row.get("forecast", null)
	var forecast_dead := bool(row.get("dead", false))
	var death_probability := float(row.get("death_probability", 0.0))
	if not card_alive:
		if forecast_dead:
			return {"status": STATUS_PASS, "fact_text": "погибла", "note": ""}
		if death_probability > 0.001:
			return {"status": STATUS_SKIP, "fact_text": "погибла", "note": " (гибель по прогнозу вероятностная)"}
		return {"status": STATUS_FAIL, "fact_text": "погибла", "note": " (прогноз не предсказывал гибель)"}
	var fact_value := 0
	if bool(row.get("enemy", false)):
		fact_value = int(alive_card.current_defense)
	else:
		fact_value = int(alive_card.get("current_" + str(row.get("zone", ""))))
	if forecast_dead:
		return {"status": STATUS_FAIL, "fact_text": str(fact_value), "note": " (прогноз — гибель, карта жива)"}
	if forecast is String:
		return {"status": STATUS_SKIP, "fact_text": str(fact_value), "note": " (прогноз многовариантный «?»)"}
	var expected_value := int(row.get("before", 0))
	if forecast != null:
		expected_value = int(forecast)
	var status := STATUS_PASS
	var note := ""
	if expected_value != fact_value:
		status = STATUS_FAIL
		note = " (ожидалось %d)" % expected_value
	return {"status": status, "fact_text": str(fact_value), "note": note}


# --- отчёт, baseline, тост, вспомогательные -------------------------------------
static func _result(pass_count: int, fail_count: int, skip_count: int) -> Dictionary:
	return {"pass": pass_count, "fail": fail_count, "skip": skip_count, "summary": "SELFTEST: %d PASS / %d FAIL, см. файл" % [pass_count, fail_count]}


static func _card_title(card: Card) -> String:
	if card.data == null:
		return "?"
	return LocX.t(card.data.title)


static func _forecast_text(forecast_value: Variant, before_value: int) -> String:
	if forecast_value == null:
		return "без изменений (%d)" % before_value
	return str(forecast_value)


static func _zones_text(zones: Array) -> String:
	if zones.is_empty():
		return "нет"
	return ", ".join(PackedStringArray(zones))


static func _format_damage_value(value: float) -> String:
	if is_equal_approx(value, float(roundi(value))):
		return str(roundi(value))
	return "%.2f" % value


static func _load_baseline() -> Dictionary:
	var path := Global.get_game_data_path(BASELINE_FILE_NAME)
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Dictionary:
		var baseline: Dictionary = parsed
		return baseline
	return {}


static func _save_baseline(baseline: Dictionary) -> bool:
	var path := Global.get_game_data_path(BASELINE_FILE_NAME)
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("SELFTEST: не удалось записать %s" % path)
		return false
	file.store_string(JSON.stringify(baseline, "  ", true))
	file.close()
	return true


# Дописывает секцию в GameData/selftest_report.txt (создаёт файл при первом запуске).
static func _append_report(title: String, lines: Array[String], counts: Dictionary) -> bool:
	var path := Global.get_game_data_path(REPORT_FILE_NAME)
	var file: FileAccess = null
	var had_content := false
	if FileAccess.file_exists(path):
		file = FileAccess.open(path, FileAccess.READ_WRITE)
		if file != null:
			had_content = file.get_length() > 0
			file.seek_end()
	else:
		file = FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		push_warning("SELFTEST: не удалось открыть %s" % path)
		return false
	var header := "=== САМОПРОВЕРКА · %s · %s ===" % [Time.get_datetime_string_from_system(), title]
	file.store_string(("\n" if had_content else "") + header + "\n" + "\n".join(lines) + "\n")
	file.close()
	return true


static func _one_line(text_value: String) -> String:
	return text_value.replace("\n", " / ")


# Короткое сообщение поверх боя (слой 100 — выше карт боя, ниже меню паузы).
static func show_toast(host: Control, text_value: String) -> void:
	if not is_instance_valid(host) or not host.is_inside_tree():
		return
	var tree := host.get_tree()
	var layer := CanvasLayer.new()
	layer.layer = 100
	host.add_child(layer)
	var toast := PanelContainer.new()
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel_bg := ThemeManager.c("panel")
	panel_bg.a = 0.96
	toast.add_theme_stylebox_override("panel", Global.make_metallic_stylebox(panel_bg, ThemeManager.c("accent"), 2, 10, 10))
	var label := Label.new()
	label.text = text_value
	UiStyleScript.style_heading(label, 18)
	label.add_theme_color_override("font_color", ThemeManager.c("accent"))
	toast.add_child(label)
	layer.add_child(toast)
	await tree.process_frame
	if not is_instance_valid(toast) or not is_instance_valid(host):
		return
	toast.position = Vector2((host.size.x - toast.size.x) * 0.5, 90.0)
	var toast_tween := host.create_tween()
	toast_tween.tween_interval(5.0)
	toast_tween.tween_property(toast, "modulate:a", 0.0, 0.8)
	toast_tween.tween_callback(layer.queue_free)
