# v180: ПРОИЗВОДИТЕЛЬНОСТЬ: КЭШ ЗВУКОВ ПО ПУТИ (_load_sound_stream) — каждый play_sfx заново делал ResourceLoader.exists + load (≈0,25 мс) или читал .ogg с диска (файлы без импорта). Файл с диска, заменённый снаружи, подхватывается по mtime (кэш 3 с).
# v93: ЗВУКИ БЕЗ ИМПОРТА — файлы, положенные в res://assets/Sounds/sfx/<ключ>/
# при открытом редакторе/запущенной игре, читаются прямо с диска (ogg/mp3/wav):
# раньше они не проходили проверку ResourceLoader и «ничего не менялось».
# v88: has_sfx() — проверка наличия своего звука (папка/файл/резерв) для товаров забега.
# v73: аудит — удалён мёртвый stop_music().
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Node

## AudioManager (обновлён в v28).
## Каждое действие получает СВОЙ файл звука: раньше продажа, покупка,
## улучшение и окно победы играли ОДИН и тот же win/click-файл. Теперь у
## каждого действия выделенная копия (sell.ogg, buy.ogg, upgrade.ogg и т.д.),
## звучащая так же, как раньше, но заменяемая независимо.
## В редакторе Godot копии создаются АВТОМАТИЧЕСКИ при первом запуске игры
## (_ensure_editor_sound_copies), либо вручную скриптом tools/duplicate_sounds.gd.
## Если выделенного файла ещё нет — используется прежний общий файл из
## FALLBACK_SOUNDS, поэтому звук не пропадает ни при каких условиях.
## v28: ЗВУКИ В ПАПКАХ. Для любого ключа можно завести папку
## res://assets/Sounds/sfx/<ключ>/ (например, hit, trap, defense) и
## положить туда СКОЛЬКО УГОДНО файлов (.ogg/.wav/.mp3, имена любые).
## При каждом срабатывании играется СЛУЧАЙНЫЙ файл из папки — звук
## удара (и других действий) каждый раз немного разный. Если папки
## нет или она пуста — работает прежняя схема: файл <ключ>.ogg, его
## варианты <ключ>_1..9.ogg, затем FALLBACK_SOUNDS.

const SOUNDS = {
	"menu_music": "res://assets/Sounds/music/menu_theme.ogg",
	"battle_music": "res://assets/Sounds/music/battle_theme.ogg",
	"click": "res://assets/Sounds/sfx/click.ogg",
	"card_draw": "res://assets/Sounds/sfx/card_draw.ogg",
	"card_play": "res://assets/Sounds/sfx/card_play.ogg",
	"attack": "res://assets/Sounds/sfx/attack.ogg",
	"hit": "res://assets/Sounds/sfx/hit.ogg",
	"heal": "res://assets/Sounds/sfx/heal.ogg",
	"death_player": "res://assets/Sounds/sfx/death_player.ogg",
	"death_enemy": "res://assets/Sounds/sfx/death_enemy.ogg",
	"flank": "res://assets/Sounds/sfx/flank.ogg",
	"connection": "res://assets/Sounds/sfx/connection.ogg",
	"win": "res://assets/Sounds/sfx/win.ogg",
	"lose": "res://assets/Sounds/sfx/lose.ogg",
	# --- v24: отдельные файлы для отдельных действий (звучат как прежние) ---
	"sell": "res://assets/Sounds/sfx/sell.ogg",                # продажа карты (бывший click)
	"buy": "res://assets/Sounds/sfx/buy.ogg",                  # покупка в магазине (бывший win)
	"upgrade": "res://assets/Sounds/sfx/upgrade.ogg",          # повышение уровня карты (бывший win)
	"fragment": "res://assets/Sounds/sfx/fragment.ogg",        # распыление фрагмента (бывший hit)
	"dismantle": "res://assets/Sounds/sfx/dismantle.ogg",      # распыление карты (бывший death_player)
	"pack_hit": "res://assets/Sounds/sfx/pack_hit.ogg",        # разрыв пака (бывший hit)
	"pack_flip": "res://assets/Sounds/sfx/pack_flip.ogg",      # рассыпание карт пака (бывший flank)
	"pack_reveal": "res://assets/Sounds/sfx/pack_reveal.ogg",  # переворот карты из пака (бывший card_draw)
	"pack_prepare": "res://assets/Sounds/sfx/pack_prepare.ogg",  # v38: подготовка/начало вскрытия пака
	"pack_reward": "res://assets/Sounds/sfx/pack_reward.ogg",  # забирание карты из пака (бывший card_draw/win)
	"pack_done": "res://assets/Sounds/sfx/pack_done.ogg",      # пак открыт целиком (бывший win)
	"assemble": "res://assets/Sounds/sfx/assemble.ogg",        # начало сборки карты (бывший flank)
	"assemble_done": "res://assets/Sounds/sfx/assemble_done.ogg",  # карта собрана (бывший win)
	"shard_flip": "res://assets/Sounds/sfx/shard_flip.ogg",    # переворот в анимации фрагментов (бывший card_draw)
	"shard_pick": "res://assets/Sounds/sfx/shard_pick.ogg",    # подбор фрагмента (бывший card_draw)
	"collect": "res://assets/Sounds/sfx/collect.ogg",          # «забрать всё» (бывший click)
	"card_select": "res://assets/Sounds/sfx/card_select.ogg",  # выбор карты кликом (бывший click)
	# --- v28: собственные звуки ловушки и поднятой защиты ---
	"trap": "res://assets/Sounds/sfx/trap.ogg",                # сработала ловушка (бывший hit)
	"defense": "res://assets/Sounds/sfx/defense.ogg",          # поднятая защита / водяной щит (бывший flank)
	# --- v37: у щита и верхней защиты СВОИ звуковые файлы ---
	"shield": "res://assets/Sounds/sfx/shield.ogg",            # водяной щит (файл можно заменить)
	"top_defense": "res://assets/Sounds/sfx/top_defense.ogg",  # верхняя (поднятая) защита
}

# Если выделенный файл ещё не создан — звучит прежний общий файл.
const FALLBACK_SOUNDS = {
	"sell": "res://assets/Sounds/sfx/click.ogg",
	"buy": "res://assets/Sounds/sfx/win.ogg",
	"upgrade": "res://assets/Sounds/sfx/win.ogg",
	"fragment": "res://assets/Sounds/sfx/hit.ogg",
	"dismantle": "res://assets/Sounds/sfx/death_player.ogg",
	"pack_hit": "res://assets/Sounds/sfx/hit.ogg",
	"pack_flip": "res://assets/Sounds/sfx/flank.ogg",
	"pack_reveal": "res://assets/Sounds/sfx/card_draw.ogg",
	"pack_prepare": "res://assets/Sounds/sfx/pack_flip.ogg",
	"pack_reward": "res://assets/Sounds/sfx/card_draw.ogg",
	"pack_done": "res://assets/Sounds/sfx/win.ogg",
	"assemble": "res://assets/Sounds/sfx/flank.ogg",
	"assemble_done": "res://assets/Sounds/sfx/win.ogg",
	"shard_flip": "res://assets/Sounds/sfx/card_draw.ogg",
	"shard_pick": "res://assets/Sounds/sfx/card_draw.ogg",
	"collect": "res://assets/Sounds/sfx/click.ogg",
	"card_select": "res://assets/Sounds/sfx/click.ogg",
	# --- v28: резерв, пока отдельные файлы не созданы ---
	"trap": "res://assets/Sounds/sfx/hit.ogg",
	"defense": "res://assets/Sounds/sfx/flank.ogg",
	# --- v37: резерв для новых звуков (звучат как прежние, пока файлы
	# не заменены своими) ---
	"shield": "res://assets/Sounds/sfx/defense.ogg",
	"top_defense": "res://assets/Sounds/sfx/defense.ogg",
}

# Копируются в редакторе при первом запуске: новое имя -> исходный файл.
const COPIES_TO_MAKE = {
	"res://assets/Sounds/sfx/sell.ogg": "res://assets/Sounds/sfx/click.ogg",
	"res://assets/Sounds/sfx/buy.ogg": "res://assets/Sounds/sfx/win.ogg",
	"res://assets/Sounds/sfx/upgrade.ogg": "res://assets/Sounds/sfx/win.ogg",
	"res://assets/Sounds/sfx/fragment.ogg": "res://assets/Sounds/sfx/hit.ogg",
	"res://assets/Sounds/sfx/dismantle.ogg": "res://assets/Sounds/sfx/death_player.ogg",
	"res://assets/Sounds/sfx/pack_hit.ogg": "res://assets/Sounds/sfx/hit.ogg",
	"res://assets/Sounds/sfx/pack_flip.ogg": "res://assets/Sounds/sfx/flank.ogg",
	"res://assets/Sounds/sfx/pack_reveal.ogg": "res://assets/Sounds/sfx/card_draw.ogg",
	"res://assets/Sounds/sfx/pack_prepare.ogg": "res://assets/Sounds/sfx/pack_flip.ogg",
	"res://assets/Sounds/sfx/pack_reward.ogg": "res://assets/Sounds/sfx/card_draw.ogg",
	"res://assets/Sounds/sfx/pack_done.ogg": "res://assets/Sounds/sfx/win.ogg",
	"res://assets/Sounds/sfx/assemble.ogg": "res://assets/Sounds/sfx/flank.ogg",
	"res://assets/Sounds/sfx/assemble_done.ogg": "res://assets/Sounds/sfx/win.ogg",
	"res://assets/Sounds/sfx/shard_flip.ogg": "res://assets/Sounds/sfx/card_draw.ogg",
	"res://assets/Sounds/sfx/shard_pick.ogg": "res://assets/Sounds/sfx/card_draw.ogg",
	"res://assets/Sounds/sfx/collect.ogg": "res://assets/Sounds/sfx/click.ogg",
	"res://assets/Sounds/sfx/card_select.ogg": "res://assets/Sounds/sfx/click.ogg",
	"res://assets/Sounds/sfx/trap.ogg": "res://assets/Sounds/sfx/hit.ogg",
	"res://assets/Sounds/sfx/defense.ogg": "res://assets/Sounds/sfx/flank.ogg",
	"res://assets/Sounds/sfx/shield.ogg": "res://assets/Sounds/sfx/defense.ogg",
	"res://assets/Sounds/sfx/top_defense.ogg": "res://assets/Sounds/sfx/defense.ogg",
}

const MUSIC_HEADROOM := 0.35
# ИСПРАВЛЕНО: увеличено в 2 раза (было 9.5, +6дБ = x2 громче)
const SFX_BOOST_DB := 15.5

var music_player: AudioStreamPlayer
var sfx_players: Array[AudioStreamPlayer] = []
var sfx_2d_players: Array[AudioStreamPlayer2D] = []
var listener_2d: AudioListener2D

var current_music: String = ""
var music_volume: float = 0.2
var sfx_volume: float = 1.0
var is_muted: bool = false

const SFX_POOL_SIZE := 10
const SFX_2D_POOL_SIZE := 10

func _get_config_path() -> String:
	return Global.get_game_data_path("settings.cfg")

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	music_player = AudioStreamPlayer.new()
	music_player.bus = "Master"
	add_child(music_player)

	for i in SFX_POOL_SIZE:
		var p = AudioStreamPlayer.new()
		p.bus = "Master"
		add_child(p)
		sfx_players.append(p)

	for i in SFX_2D_POOL_SIZE:
		var p2d = AudioStreamPlayer2D.new()
		p2d.bus = "Master"
		p2d.max_distance = 10000
		p2d.attenuation = 0.01
		add_child(p2d)
		sfx_2d_players.append(p2d)

	listener_2d = AudioListener2D.new()
	add_child(listener_2d)
	listener_2d.make_current()
	call_deferred("_update_listener")
	get_viewport().size_changed.connect(_update_listener)

	_ensure_editor_sound_copies()
	_load_settings()
	_apply_music_volume()

func _ensure_editor_sound_copies() -> void:
	# В редакторе res:// записываем: создаём выделенные файлы звуков,
	# если их ещё нет. В экспортированной сборке res:// только для чтения —
	# тогда включается резерв из FALLBACK_SOUNDS (тот же звук по-прежнему).
	if not OS.has_feature("editor"):
		return
	for target_path in COPIES_TO_MAKE.keys():
		if ResourceLoader.exists(target_path):
			continue
		var source_path: String = COPIES_TO_MAKE[target_path]
		if not ResourceLoader.exists(source_path):
			continue
		var dir := DirAccess.open("res://")
		if dir == null:
			continue
		dir.copy(source_path.replace("res://", ""), target_path.replace("res://", ""))

func _update_listener() -> void:
	if is_instance_valid(listener_2d):
		listener_2d.global_position = get_viewport().get_visible_rect().size / 2.0

func _load_settings() -> void:
	var config = ConfigFile.new()
	if config.load(_get_config_path()) == OK:
		music_volume = config.get_value("audio", "music_volume", 0.2)
		sfx_volume = config.get_value("audio", "sfx_volume", 1.0)
		is_muted = config.get_value("audio", "is_muted", false)

func _save_settings() -> void:
	Global.ensure_game_data_directory()
	var config = ConfigFile.new()
	config.set_value("audio", "music_volume", music_volume)
	config.set_value("audio", "sfx_volume", sfx_volume)
	config.set_value("audio", "is_muted", is_muted)
	config.save(_get_config_path())

func set_music_volume(val: float) -> void:
	music_volume = clampf(val, 0.0, 1.0)
	_save_settings()
	_apply_music_volume()

func set_sfx_volume(val: float) -> void:
	sfx_volume = clampf(val, 0.0, 1.0)
	_save_settings()

func set_mute(val: bool) -> void:
	is_muted = val
	_save_settings()
	_apply_music_volume()

func _apply_music_volume() -> void:
	if is_muted or music_volume <= 0.001:
		music_player.volume_db = -80.0
		return
	var effective = clampf(music_volume * MUSIC_HEADROOM, 0.0001, 1.0)
	music_player.volume_db = linear_to_db(effective)

func play_music(sound_key: String, loop: bool = true) -> void:
	if not SOUNDS.has(sound_key): return
	var path = SOUNDS[sound_key]
	if not ResourceLoader.exists(path): return
	if current_music == path:
		_apply_music_volume()
		return
	current_music = path

	var stream = load(path)
	if stream:
		music_player.stream = stream
		if stream is AudioStreamOggVorbis:
			stream.loop = loop
		elif stream is AudioStreamMP3:
			stream.loop = loop
		_apply_music_volume()
		music_player.play()

func play_music_path(music_path: String, loop: bool = true) -> bool:
	# v42: музыка по ПРЯМОМУ ПУТИ (своё аудио миссии кампании). Путь может быть
	# res://, gamedata:// или абсолютным. Возвращает true, если музыка ЗАПУЩЕНА;
	# false — вызывающий код оставит стандартную музыку.
	var path := str(music_path).strip_edges()
	if path.is_empty():
		return false
	if path.begins_with("gamedata://"):
		path = Global.get_game_data_path(path.trim_prefix("gamedata://"))
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path) as AudioStream
	if stream == null and FileAccess.file_exists(path):
		# Файл без импорта в редакторе (например, GameData) — загрузка в рантайме.
		match path.get_extension().to_lower():
			"ogg":
				stream = AudioStreamOggVorbis.load_from_file(path)
			"mp3":
				stream = AudioStreamMP3.load_from_file(path)
			"wav":
				stream = AudioStreamWAV.load_from_file(path)
	if stream == null:
		return false
	if current_music == path and music_player.playing:
		_apply_music_volume()
		return true
	current_music = path
	music_player.stream = stream
	if stream is AudioStreamOggVorbis:
		stream.loop = loop
	elif stream is AudioStreamMP3:
		stream.loop = loop
	_apply_music_volume()
	music_player.play()
	return true

func stop_all_sfx() -> void:
	for p in sfx_players:
		p.stop()
	for p in sfx_2d_players:
		p.stop()

func _get_random_sfx_path(key: String) -> String:
	# v28: сначала пробуем ПАПКУ со случайными вариантами звука
	# (res://assets/Sounds/sfx/<ключ>/), потом одиночные файлы.
	# v37: случайный выбор БЕЗ ПОВТОРА — подряд дважды один и тот же
	# файл одного ключа не играет.
	var folder_variants := _collect_folder_variants_cached(key)   # v188: кэш листинга
	if not folder_variants.is_empty():
		return _pick_non_repeating(key, folder_variants)
	var base_path := ""
	if SOUNDS.has(key):
		base_path = SOUNDS[key]
	if base_path == "" or not ResourceLoader.exists(base_path):
		# v24: выделенный файл ещё не создан — прежний общий файл.
		if FALLBACK_SOUNDS.has(key) and ResourceLoader.exists(FALLBACK_SOUNDS[key]):
			base_path = FALLBACK_SOUNDS[key]
	if base_path == "" or not ResourceLoader.exists(base_path):
		return ""

	var variants: Array = [base_path]
	var base = base_path.get_basename()
	var ext = base_path.get_extension()
	for i in range(1, 10):
		var v = base + "_" + str(i) + "." + ext
		if ResourceLoader.exists(v):
			variants.append(v)
	return _pick_non_repeating(key, variants)

var _last_sfx_paths: Dictionary = {}

func _pick_non_repeating(key: String, variants: Array) -> String:
	# v37: выбор случайного варианта, не совпадающего с предыдущим
	# для этого же ключа (звуки ударов не повторяются даже внутри
	# одной атаки).
	if variants.is_empty():
		return ""
	var chosen: String = variants.pick_random()
	if variants.size() > 1 and str(_last_sfx_paths.get(key, "")) == chosen:
		var alternatives: Array = variants.duplicate()
		alternatives.erase(chosen)
		chosen = alternatives.pick_random()
	_last_sfx_paths[key] = chosen
	return chosen

func _collect_folder_variants(key: String) -> Array:
	# v28: список звуковых файлов в папке ключа. В редакторе имена
	# файлов обычные; в экспортированной сборке к ним добавляются
	# суффиксы .import/.remap/.uid — они срезаются, расширение проверяется.
	var folder_path := "res://assets/Sounds/sfx/%s" % str(key)
	if not DirAccess.dir_exists_absolute(folder_path):
		return []
	var dir := DirAccess.open(folder_path)
	if dir == null:
		return []
	var found: Array = []
	for file_name in dir.get_files():
		var clean := str(file_name)
		while clean.ends_with(".import") or clean.ends_with(".remap") or clean.ends_with(".uid"):
			clean = clean.get_basename()
		var ext := clean.get_extension().to_lower()
		if ext != "ogg" and ext != "wav" and ext != "mp3":
			continue
		var full_path := folder_path + "/" + clean
		# v93: файл годен и БЕЗ импорта — загрузчик ниже читает его с диска.
		if ResourceLoader.exists(full_path) or FileAccess.file_exists(ProjectSettings.globalize_path(full_path)):
			found.append(full_path)
	return found

# v188: ЛИСТИНГ ПАПКИ ВАРИАНТОВ — КЭШ НА 3000 МС. _collect_folder_variants (DirAccess.open
# + перечень файлов) вызывался на КАЖДЫЙ play_sfx/has_sfx. Обёртка с TTL; исходная функция
# не менялась. Новый файл звука в папке подхватится в течение 3 секунд.
const FOLDER_VARIANTS_CACHE_TTL_MSEC := 3000
var _folder_variants_cache: Dictionary = {}   # ключ -> {"variants": Array, "ticks": int}

func _collect_folder_variants_cached(key: String) -> Array:
	var now := Time.get_ticks_msec()
	if _folder_variants_cache.has(key):
		var entry: Dictionary = _folder_variants_cache[key]
		if now - int(entry.get("ticks", 0)) < FOLDER_VARIANTS_CACHE_TTL_MSEC:
			var cached_variants: Array = entry.get("variants", [])
			return cached_variants
	var variants: Array = _collect_folder_variants(key)
	_folder_variants_cache[key] = {"variants": variants, "ticks": now}
	return variants

func play_sfx(sound_key: String, volume_db: float = 0.0) -> void:
	var path = _get_random_sfx_path(sound_key)
	if path != "":
		_play_stream(path, volume_db)

func has_sfx(sound_key: String) -> bool:
	# v88: есть ли свой звук для ключа (папка variants, файл или резерв).
	if not _collect_folder_variants_cached(sound_key).is_empty():   # v188: кэш листинга
		return true
	if SOUNDS.has(sound_key) and ResourceLoader.exists(SOUNDS[sound_key]):
		return true
	if FALLBACK_SOUNDS.has(sound_key) and ResourceLoader.exists(FALLBACK_SOUNDS[sound_key]):
		return true
	return false

func play_sfx_path(path: String, volume_db: float = 0.0) -> void:
	if path != "" and ResourceLoader.exists(path):
		_play_stream(path, volume_db)

# v93: загрузка звука по ЛЮБОМУ пути: встроенный ресурс (импорт Godot)
# ИЛИ файл прямо с диска (положили .ogg/.mp3/.wav в папку без импорта).
var _sound_stream_cache: Dictionary = {}

func _load_sound_stream(path: String) -> AudioStream:
	# v180: кэш по пути. Встроенный ресурс (res://) — по пути (ResourceLoader и так
	# держит его в памяти, но exists + load стоили ≈0,25 мс на каждый звук); файл
	# без импорта — путь + mtime (CardDatabase.cached_cover_mtime, кэш 3 с), поэтому
	# заменённый снаружи звук подхватывается. Отсутствующий файл тоже кэшируется
	# (на 3 с) — поиск не повторяется на каждом ударе.
	var cache_key := str(path)
	if not ResourceLoader.exists(cache_key):
		var disk_mtime_path := cache_key if FileAccess.file_exists(cache_key) else ProjectSettings.globalize_path(cache_key)
		cache_key = cache_key + "|" + str(CardDatabase.cached_cover_mtime(disk_mtime_path))
	if _sound_stream_cache.has(cache_key):
		return _sound_stream_cache[cache_key] as AudioStream
	var loaded_stream := _load_sound_stream_uncached(path)
	_sound_stream_cache[cache_key] = loaded_stream
	return loaded_stream

func _load_sound_stream_uncached(path: String) -> AudioStream:
	var stream: AudioStream = null
	if ResourceLoader.exists(path):
		stream = load(path) as AudioStream
	if stream != null:
		return stream
	var disk_path := str(path)
	if not FileAccess.file_exists(disk_path):
		disk_path = ProjectSettings.globalize_path(str(path))
	if not FileAccess.file_exists(disk_path):
		return null
	match disk_path.get_extension().to_lower():
		"ogg":
			stream = AudioStreamOggVorbis.load_from_file(disk_path)
		"mp3":
			stream = AudioStreamMP3.load_from_file(disk_path)
		"wav":
			stream = AudioStreamWAV.load_from_file(disk_path)
	return stream

func _play_stream(path: String, extra_volume_db: float = 0.0) -> void:
	if is_muted: return
	var stream = _load_sound_stream(path)
	if not stream: return
	var final_db = -80.0
	if sfx_volume > 0.001:
		final_db = linear_to_db(sfx_volume) + extra_volume_db + SFX_BOOST_DB
		final_db = clampf(final_db, -80.0, 24.0)
	for p in sfx_players:
		if not p.playing:
			p.stream = stream
			p.volume_db = final_db
			p.play()
			return
	sfx_players[0].stream = stream
	sfx_players[0].volume_db = final_db
	sfx_players[0].play()

func play_sfx_at(sound_key: String, pos: Vector2, volume_db: float = 0.0) -> void:
	var path = _get_random_sfx_path(sound_key)
	if path != "":
		_play_stream_2d(path, pos, volume_db)

func play_sfx_path_at(path: String, pos: Vector2, volume_db: float = 0.0) -> void:
	if path != "" and ResourceLoader.exists(path):
		_play_stream_2d(path, pos, volume_db)

func _play_stream_2d(path: String, pos: Vector2, extra_volume_db: float = 0.0) -> void:
	if is_muted: return
	var stream = _load_sound_stream(path)
	if not stream: return
	var final_db = -80.0
	if sfx_volume > 0.001:
		final_db = linear_to_db(sfx_volume) + extra_volume_db + SFX_BOOST_DB
		final_db = clampf(final_db, -80.0, 24.0)
	for p in sfx_2d_players:
		if not p.playing:
			p.global_position = pos
			p.stream = stream
			p.volume_db = final_db
			p.play()
			return
	sfx_2d_players[0].global_position = pos
	sfx_2d_players[0].stream = stream
	sfx_2d_players[0].volume_db = final_db
	sfx_2d_players[0].play()

func get_sfx_length(sound_key: String) -> float:
	var path = _get_random_sfx_path(sound_key)
	if path != "":
		var stream = _load_sound_stream(path)
		if stream: return stream.get_length()
	return 0.2
