# v189: МОДУЛЬ ОТЛОЖЕННОГО СОХРАНЕНИЯ — запись на диск уходит из горячего пути.
# Частые изменения (опыт копий: Global.add_copy_xp / _distribute_card_xp_evenly —
# вызовы из боя и кабинета) больше не пишут файлы сразу: request_save_profile() /
# request_save_progress() только ставят флаг «грязный» и заводят ЛЕНИВЫЙ таймер
# (Timer 1.5 с, one_shot — узел создаётся при первом запросе). Запись выполняет
# flush_pending_saves(): по таймеру, при закрытии окна (NOTIFICATION_WM_CLOSE_REQUEST)
# или принудительно — из экранов через прокси Global.flush_pending_saves()
# (итог боя, результат казино, главное меню, выход из игры). Сами функции записи
# не изменились: Global.save_player_profile() / Global.save_card_progress() (фасад);
# редкие операции (покупка/продажа/разбор/апгрейд/сброс) продолжают писать сразу.
# Перед каждой записью предыдущий файл копируется рядом в <имя>.bak.
extends Node

const FLUSH_DELAY := 1.5
const PROFILE_FILE := "player_profile.cfg"
const PROGRESS_FILE := "card_progress.cfg"
const BACKUP_SUFFIX := ".bak"

# Флаги «профиль грязный» / «прогресс грязный»: что именно записать при сбросе.
var _profile_dirty := false
var _progress_dirty := false
# Ленивый таймер: узел Timer создаётся при первом запросе, а не при старте.
var _flush_timer: Timer = null


func request_save_profile() -> void:
	_profile_dirty = true
	_arm_flush_timer()


func request_save_progress() -> void:
	_progress_dirty = true
	_arm_flush_timer()


func flush_pending_saves() -> void:
	# Таймер останавливаем ДО записей: запрос, пришедший во время записи, заведёт его заново.
	if _flush_timer != null and is_instance_valid(_flush_timer):
		_flush_timer.stop()
	if _profile_dirty:
		_profile_dirty = false
		_backup_previous_file(PROFILE_FILE)
		Global.save_player_profile()
	if _progress_dirty:
		_progress_dirty = false
		_backup_previous_file(PROGRESS_FILE)
		Global.save_card_progress()


func _arm_flush_timer() -> void:
	if not is_inside_tree():
		# Вне дерева таймер не тикает — пишем сразу, чтобы ничего не потерять.
		flush_pending_saves()
		return
	if _flush_timer == null or not is_instance_valid(_flush_timer):
		_flush_timer = Timer.new()
		_flush_timer.name = "SaveFlushTimer"
		_flush_timer.one_shot = true
		_flush_timer.wait_time = FLUSH_DELAY
		_flush_timer.timeout.connect(_on_flush_timer_timeout)
		add_child(_flush_timer)
	# Уже тикающий таймер НЕ перезапускается: запись происходит не позднее 1.5 с после
	# ПЕРВОГО неписанного изменения (при непрерывном потоке запросов перезапуск откладывал
	# бы запись бесконечно).
	if _flush_timer.is_stopped():
		_flush_timer.start()


func _on_flush_timer_timeout() -> void:
	flush_pending_saves()


func _notification(what: int) -> void:
	# v189: закрытие окна ОС — отложенные записи сбрасываются до выхода из игры.
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		flush_pending_saves()


func _backup_previous_file(file_name: String) -> void:
	# Бэкап предыдущего файла: копия <имя>.bak рядом, обновляется при каждой записи.
	var path := Global.get_game_data_path(file_name)
	if not FileAccess.file_exists(path):
		return
	var copy_error := DirAccess.copy_absolute(path, path + BACKUP_SUFFIX)
	if copy_error != OK:
		push_warning("Не удалось обновить резервную копию %s: %s" % [path, error_string(copy_error)])