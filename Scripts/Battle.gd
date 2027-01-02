# v180: ПРОИЗВОДИТЕЛЬНОСТЬ (аудит): 1) КАРТИНКИ АТАК ГРЕЮТСЯ В ФОНЕ с старта боя (_prime_attack_images_for_decks → CardDatabase.prime_attack_images_warmup): раньше первая атака каждой картинкой расшифровывала PNG на главном потоке посреди анимации; 2) фон боя без импорта (gamedata://) — через кэш обложек: раньше КАЖДЫЙ старт боя заново читал и расшифровывал фон. _process(): проверено замером — проверка наведения (≤12 прямоугольников) стоит 0,0003 мс за кадр и выполняется только в режиме выбора цели; изменений не потребовалось.
# v179: ОБЫЧНЫЙ БОЙ КОРОЧЕ (колода 10, рука 6, у врага 6 карт: Global.STANDARD_BATTLE)
# + РЕЖИМ «ВЫЖИВАНИЕ» (Global.battle_mode = "survival"): одна бесконечная
# битва — противник выкладывает по 1 карте за ход, каждые N ходов — новая
# ФАЗА (баннер «ФАЗА 2») и +1 карта за ход; колода врага бесконечна (силы
# врагов растут с фазой), колода игрока конечна; проигрыш = нет своих карт;
# награда — по числу прожитых ходов и достигнутой фазе (B$, материя, пак).
# v171: КРАДЕНЫЕ ФИШКИ — В ОТЛОЖЕННЫЙ СЧЁТ: во время активного забега
# заработанные фишки (кражи steal_per_hit) копятся в ОТЛОЖЕННОМ счёте
# прогрессии (Global.casino_progression_pending): уровни трека растут
# только ПОСЛЕ завершения забега (маршрут — Global.gd v171).
# v168: СТАН — БЕЗ ЛИМИТА применений: оглушать можно СКОЛЬКО УГОДНО врагов
# за бой (каждое применение — 2 ЭНЕРГИИ, баланс «stun_energy_cost»), но
# цель — только НЕСВЯЗАННЫЙ противник (без связей с картами игрока).
# Смысл: несвязанный враг с атакой устраивает «ПРОРЫВ» — мгновенное
# поражение, даже если враги СЛАБЫЕ; когда противника больше, чем ваших
# карт, стан на «лишних» врагов НЕ даёт проиграть «автоматом». Кнопка
# тускнеет только при нехватке энергии; клик по связанному врагу не
# тратит энергию — выбор цели продолжается.
# v167: ОЧИСТКА — БЕЗ ЛИМИТА применений, цена 2 ЭНЕРГИИ (как щит: сколько
# угодно раз, пока хватает энергии; раньше — один раз за бой). Кнопка
# тускнеет только при нехватке энергии, подсказка показывает цену.
# _check_win: СНАЧАЛА проверяется СТОРОНА ИГРОКА — нет своих карт (колода,
# стол и рука пусты) = ПОРАЖЕНИЕ, даже если враги погибли одновременно с
# последней картой (раньше «взаимное истребление» засчитывалось победой —
# игрок переходил на следующий этап забега БЕЗ КАРТ). Враги забега носят
# РЕДКОСТЬ по силе (ключ «rarity» в enemy_stats): золотой = сильный,
# серебряный = средний, обычный = слабый — рамка видна на карте в бою.
# v166: ОЧИСТКА — новая кнопка-способность в доке (как СТАН): снимает
# ЗАГРЯЗНЕНИЕ с одной зоны защиты (верх/перед/зад) кликом по значку зоны,
# работает во ВСЕХ боях (забег, обычный бой, кампания), одно применение за
# бой; значок — v169: капля с пеной (cleanse_ability.png) с голубым кольцом.
# Z-ПОРЯДОК АНИМАЦИЙ АТАКИ: атакующие И атакуемые карты — ПОВЕРХ всех
# остальных: ярость поднимает оглушительницу (z 190), мультизащита —
# защитницу на всю группу (z 150), её активный выпад — z 300 (выше
# подставленных врагов 210+), фланговый удар поднимает атакованного врага.
# v165: ПРОГРЕССИЯ ЗАБЕГА — краденые фишки (перки steal_per_hit) двигают и
# прогрессию забега (Global.add_casino_progression_chips, БЕЗ записи сейва в
# бою): профиль сохраняет обработка результата боя в Casino.gd. Чит ownb в
# бою по-прежнему пропускает раунд победой; в меню «ПРОГРЕССИИ» ownb теперь
# поднимает уровень прогрессии (см. Casino.gd v165).
# v158: НОВЫЕ МЕХАНИКИ ПЕРКОВ v158: «РАСПРЕДЕЛЕНИЕ» (танк) — множитель мультиатаки копится ПО ЗОНЕ: удар в ДРУГУЮ защиту той же карты НЕ усиливается (защиты разные, хоть и на одной карте); «ДВОЙНОЙ ФЛАНГ» (дамагер) — урон фланга по ХП врага ×2 (+ контратака ×2 через counter_mult); «ПЕРЕУБИЙСТВО» (ульта дамагера) — ХП врага 0 и ниже: враг ОБЕЗДВИЖЕН (не атакует), без лечения гибнет в начале следующего хода (вылеченный — снова в бою). Механики v153-157 НЕ тронуты.
# v152: скрытые параметры (MILF/TEEN/CURVY/PETITE) НЕ показываются в списке перков окна предпросмотра карты (правый клик): о скрытом перке игра не сообщает. Было: v149: МИПМАПЫ иконок МОДИФИКАТОРОВ в наградах боя: texture_with_mipmaps -> texture_with_mipmaps_always из CardDatabase

# v146: (отзыв №4) ИЗНОС ПЕРЕЖИВШИХ КАРТ СЧИТАЕТСЯ ОТ БАЗЫ БЕЗ КОМАНДНОГО БОНУСА (текущая защита сохраняется и переходит в следующий раунд, срезается только сверх максимума без бонуса) — «карта с 0 защиты в следующем раунде» исчезает; (отзыв №3) РАМКА КНОПКИ СТАНА рисуется в шейдере клипа иконки (кольцо той же SDF-фигуры — совпадает с иконкой при любом размере, панель 64x64 удалена); (отзыв №5) параметр hidden переименован в hidden_set — убрано предупреждение SHADOWED_VARIABLE_BASE_CLASS (Battle.gd:584).
# v138: Parse Error исправлен — дубль _unhandled_input объединён с v49-обработчиком (диалог ПРОБЕЛ/ENTER + клик мимо окна мышь2); окно мышь2 показывает ТЕКУЩИЕ статы карты (как на столе): бафы/износ/бонусы класса и команды.
# v127: ПЕРК КОМАНДЫ назначается В РЕДАКТОРЕ КОМАНД (TeamData.member_perks — у каждой команды свой набор перков для карт-участников: щит/мультиблок/2×леч/провокация) и выдаётся при активации команды в ЛЮБОМ бою (не только в забеге), обеим сторонам; автоматическая выдача по классу из v126 убрана; МАГАЗИН ЗАБЕГА (Casino.gd): ~2/3 новых товаров витрины — карты для боя или улучшения карт, лишь ~1/3 — мета-бонусы. # v126: ФИКС ПАРСИНГА (3 места «тело блока на уровне заголовка»: for призыва 5385 — ошибка, которую вы видели; и первые операторы тел _get_multi_defense_stage_position/_horizontal_badge_world_center — Godot показал бы их СРАЗУ ПОСЛЕ правки 5385); ПЕРК КОМАНДЫ ПЕРЕДЕЛАН по отзыву: «СЛАЖЕННОСТЬ» (х1.25) УБРАНА — при активации команды каждой карте-участнику выдаётся ОБЫЧНЫЙ перк, которого у неё НЕ БЫЛО без команды (танку «мультиблок», саппорту «мультилечение», дамагеру «щит», вору «провокация» — первый не имеющийся; один раз за забег, в card_buffs до конца забега, работает сразу в текущем бою, всплывает «ПЕРК КОМАНДЫ: …»); Casino.gd: _make_perk_tree_node — class_key → _class_key (UNUSED_PARAMETER).
# v125: СТАН х2 после стана (способность игрока — базовая в забеге); ярость от КАРТЫ-стана — без двойного урона (бьёт оглушительницу обычным); дрожь/полёты БОЛЬШЕ не смещают карту (дрожь — локальная position, фото возвращается ДО обратного полёта фланга/ловушки, центры значков — через get_global_transform); ПРИЗЫВ ПО РАСПИСАНИЮ (КД 2; действует — отряд вдвое слабее; подпись «ПРИЗЫВ: N» на карте призывателя); «СЛАЖЕННОСТЬ» — перк активированной команды (контратака/фланг ×1.25); REDUNDANT_AWAIT убран (4 места); чипы стат-прибавок убраны из бафов. # v124: ОБЪЕДИНЕНИЕ ВЕТОК v122+v123. Из v122: ГОРИЗОНТАЛЬНАЯ ЗАЩИТА — атакующие встают рядом с защитами повёрнутой карты (вправо: верхняя — справа, передняя/задняя — слева; влево — наоборот), каждый на своей горизонтальной линии напротив своей защиты, одновременные не перекрываются (сдвиг по X наружу). Из v123: плавающий текст статуса (_spawn_status_text, «ПРИЗЫВ!» над призывателем) и точка удара/выпада по АКТУАЛЬНОЙ (повёрнутой) позиции значка защиты. # v121: ИСПРАВЛЕНА ОШИБКА ПАРСИНГА Battle.gd (строка 10697: EASE_OUT без префикса Tween. — в Godot 4 константы плавности живут на классе Tween; правильная запись Tween.EASE_OUT). Остальной код v120 без изменений.
# ВЕРТИКАЛЬНЫМИ — пользователь поворачивает файлы сам): карта не ложится на бок,
# «экран», кроссфейд, контр-поворот значков и подпапки left/right не нужны.
# АВТОПРИЗЫВ ПРИЗЫВАТЕЛЯ ПЕРЕРАБОТАН: срабатывает в КОНЦЕ хода, в котором
# призыватель НЕ ДЕЙСТВОВАЛ (лечение/фланг — «действие»); пока призыв готов,
# на свободных слотах полупрозрачные «ОЖИДАНИЯ ПРИЗЫВА»; СИЛА ПРИЗВАННЫХ —
# ОТ СТАТОВ ПРИЗЫВАТЕЛЯ (×0.6); приоритет призыва — члены СВОЕЙ команды
# (с прокачкой «КОМАНДА» — и другие команды).
# v118: картинка атаки ЖИВЁТ ДО КОНЦА АТАКИ (серия ударов по одной карте не пере-подменяет обложку и не перекладывает карту заново); многократная контратака поднятой защиты ТОЖЕ показывает картинку; кровь — под картами рукиКИ + ГАРАНТИРОВАННЫЙ ВОЗВРАТ ЗАЩИТНИКА
# v116: НОВЫЕ ПЕРКИ: ЗАРЯД/ВЕРЗИЛА/СПЛЭШ (дамагер, ряд 5), ослабленные призывы
# и КОМАНДЫ (призыватель; МОКРАЯ танка — в Casino.gd). ПЕРКИ КЛАССОВ ЧИТАЮТСЯ ПЕР-КАРТОЧНО (card_buffs): крит (crit_bonus/crit_mult),
# контратака (counter_mult), «каменная кожа» (dmg_cut) на 3 путях урона, мультиблок,
# «выживание» (survive_zero), двойная атака (запекается в CardData), сила/дары лечения
# (heal_bonus/heal_gift/heal_inspire), воровство фишек за удар (критограбитель),
# ПРИЗЫВ случайных карт класса «призыватель» (count/level/life/uses) и способность
# с НЕСКОЛЬКИМИ использованиями за бой (uses). Продолжение v113 (см. Casino.gd).
# v113: рамки/ауры классов на картах в бою (casino_card_classes) — продолжают работать.
# v100: РАЗДЕЛЕНИЕ РЕЖИМОВ — битва забега работает только в забеге и казино (миссии с ключом casino_modifiers); обычный бой и кампания стартуют с чистым состоянием
# v99: ОТСТУПЫ — ТАБУЛЯЦИЯ (сняты предупреждения редактора Godot)
# v98: АНТИЛАГ — раздача карт размазана по кадрам и значки статусов пересобираются только при изменении (лаг при взятии карты снят); ИЗНОС забега: урон зон выживших карт пишется в результат и ВЫЧИТАЕТСЯ из защит при следующем раунде; UNUSED_PARAMETER zone → _zone в _casino_shield_absorb; белая текстура фишки заменяется запасным рисунком. 
# v93: ИСПРАВЛЕНИЕ ЗАГРУЗКИ — _grant_battle_rewards: вставка v92 имела отступ 2 таба поверх тела функции с отступом 4 («Expected statement, found Indent», строка 10117). Вся функция приведена к единому отступу (тело 1 таб); логика v92 (нет обычных наград в бою забега) сохранена полностью.
# v92: ЗАБЕГ БЕЗ ОБЫЧНЫХ НАГРАД — _grant_battle_rewards сразу возвращает
# пустую награду, пока идёт бой забега (Global.casino_battle_active):
# валюта за карты, пак за победу и фрагмент за поражение не начисляются.
# Опыт карт не тронут (начисляется в бою, как раньше).
# v91: ИСПРАВЛЕНИЕ ЗАГРУЗКИ — zone_stat/bruise_stat получили явный тип
# String: «:=» не выводит тип из «"def_" + zone_key» (zone_key — Variant
# при обходе нетипированного массива), Battle.gd падал на строках
# 3622/3633. Логика зональных бафов и ушибов не менялась.
# v90: КАЗИНО В БОЮ УДАЛЕНО — кнопка ставки, окно валюты/суммы, ставка ×2 и
# разыгрыш ставок в окне результата убраны: казино снова ОТДЕЛЬНЫЙ режим
# (забег в главном меню), в обычном бою ставок нет. Заодно убран источник
# предупреждения UNREACHABLE_CODE (Battle.gd _open_battle_casino_window).
# v85: КАЗИНО ЗАБЕГ — АКТИВИРУЕМАЯ СПОСОБНОСТЬ (кнопка у щита: подкрепление/кувалда/двойник, раз за бой), пер-карточные эффекты (мутация/жертва), одноразовые бафы (допинг/шулер/ярость/бастион), призывы не качают опыт и не считаются погибшими.
# v84: 1) КАЗИНО — режим ставки (случайные враги+модификаторы, ставка ×2) и режим забега (колода забега через Global.battle_player_deck_override, бафы карт, энергия/рука/прогноз из casino_modifiers, результат в Global.casino_last_result, кнопка возврата в казино); 2) анимация атак — смещение атакующих по Y только при перекрытии.
# v82: БОНУСЫ КОМАНДЫ — ручной редактор отменён: при активации команды каждая её карта автоматически получает +20 к тем параметрам, которые у неё ЕСТЬ (атака; передняя, верхняя и задняя защита с учётом HAS_BACK_DEFENSE; очки жизни у карт противника); НОВОЕ — скрытые параметры команды (TeamData.hidden_perks): при активации команды они заменяют собственные скрытые параметры карты (MILF/TEEN/CURVY/PETITE), пусто — карта сохраняет свои (_team_auto_bonuses, _apply_team_hidden_perks).
# v81: панель энергии в бою прижата К ПРАВОМУ КРАЮ экрана — отступ от края равен отступу панели МЕНЮ/КЛАДБИЩЕ слева (16px); прежняя привязка к центру и сдвиг v67 убраны (они мешали сместить панель влево);
# v80: порядок на столе возвращён КАК БЫЛ (сканы [4,3,5,2,6,1,7,0,8]: особая карта команды, карта из руки, раскладка врага); при активации команды карты из веера возвращаются на ТЕ ЖЕ слоты, что занимали, но слева направо в порядке команды (member_card_ids, копии вместе) — набор занятых слотов не меняется, стоящие на своих местах карты не двигаются; после перестановки пересчитываются линии и ауры.
# v79: пункт «ПРОПУСТИТЬ ОБУЧЕНИЕ» в меню паузы боя миссии (Battle.skip_current_campaign_tutorial: вся кампания отмечается пройденной, награды всех пропущенных миссий выдаются тем же кодом, что и за победу); расстановка на столе СЛЕВА НАПРАВО — особая карта команды, карты из руки и карты врага больше не вставают от центра (скан [4,3,5,2,6,1,7,0,8] -> [0..8], анимация активации не тронута).
# v74: «ПРОДОЛЖИТЬ» после победы берёт следующую миссию по ЦЕПОЧКЕ кампании (порядок из редактора), а не по порядку строк missions.json.
# v73: аудит — удалены 16 мёртвых функций и неиспользуемая константа; предзагрузка Shield.svg/FragmentShadeOverlay/MissionData.
# v72: «ПРОДОЛЖИТЬ» после победы в миссии запускает СЛЕДУЮЩУЮ миссию цепочки; локальная pending_card переименована (SHADOWED_VARIABLE устранён).
# v71: ГОРИЗОНТАЛЬНЫЙ ПОВОРОТ ЗАЩИТЫ — папка horizontal разделена на подпапки left/right (влево −90° / вправо +90°); новая хореография: враг подлетает в точку НАПРОТИВ атакуемой защиты ПОВЁРНУТОЙ карты (правила мультизащиты, с учётом актуального положения защит), защитник поворачивается синхронно по времени, обложка меняется кроссфейдом в горизонтальном положении и обратно в вертикальном (погибшая не меняет); прлаг в начале перетаскивания карты в бою устранён (тяжёлая работа убрана из первого кадра);
# v70: 1) арта команды (обложки/смерть/фото атак) — ТОЛЬКО у активированной команды; 2) кровь не перекрывает меню/щит/журнал/окно параметров/энергию (панели подняты выше z крови); 3) миссия: победа — кнопка «ПРОДОЛЖИТЬ» (в кампанию), поражение — «ИГРАТЬ СНОВА» перезапускает бой миссии; 4) линии связей «догоняют» карты во время анимаций — больше не исчезают;
# v67: 1) фото атаки ищется по ИСХОДНЫМ данным карты (source_data, а не дубликату data) и СНАЧАЛА в папке КОМАНДЫ Teams/<Команда>/<Участник>/attacks — приоритет арта команды; 2) особая карта команды получает РЕАЛЬНЫЙ team_id (её арт тоже берётся из папки команды); 3) панель энергии сдвинута ВЛЕВО ровно на расстояние МЕНЮ от края экрана; 4) ЭФФЕКТ КРОВИ на погибших картах ИГРОКА (assets/Pics/Cards/Blood.png поверх карты и интерфейса, пропорции по ширине; вкл/выкл в настройках);
# v66: фото атаки ставится через push_temporary_art/pop_temporary_art — подмена держится при ЛЮБОЙ перерисовке карты (раньше обновление вида могло стереть фото в первый же кадр анимации);
# v65: картинки ДЕЙСТВИЙ из СВОИХ папок карты: поднятая защита — «raised_defense», ловушки — «traps», тыловое лечение (фланговая атака) — «flank_heal»; пустая папка — прежний выбор по зонам, совсем пусто — обложка; у фланговой атаки ТЕПЕРЬ ЕСТЬ картинка анимации (и горизонтальный поворот); папки атак по-английски: top/front/back/top+front/back+front/top+back/all × vertical/horizontal;
# v63: ОТСТУПЫ ПЕРЕВЕДЕНЫ НА ТАБУЛЯЦИЮ (ранговое отображение, структура парсера сохранена); v61: КАРТИНКИ АТАК — случайная картинка из папки карты по типу атаки, горизонтальная картинка кладёт карту на бок; атака сначала СТАНОВИТСЯ РЯДОМ с защитой, потом влетает атакой в защиту (обычная атака и мультизащита); картинки в ловушках, поднятой защите и тыловой атаке;
# v60: латинские ключи символьных строк — unknown_speaker («???») и x_amount_d («×%d»); # v59: ключи локализации — ЛАТИНСКИЕ snake_case (весь боевой текст); v57: копия, выбранная в пикере миссии ПО UID (список копий), разыгрывается, погибает и получает опыт ИМЕННО ТА (meta battle_copy_uid); v56: копия, выбранная в пикере миссии («ЗАМЕНИТЬ КОПИЕЙ»), разыгрывается и погибает СВОИМ уровнем; v54: боевой диалог скипается любой кнопкой мыши; v52: короткая строка информации о бое сверху.
# v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
extends Control

# v73: ПРЕДЗАГРУЗКА повторно используемых ресурсов (раньше load() звался
# на каждом перетаскивании/результате/диалоге).
const SHIELD_ICON: Texture2D = preload("res://assets/CardIcons/Shield.svg")
const FRAGMENT_SHADE_SCRIPT: Script = preload("res://Scripts/FragmentShadeOverlay.gd")
const MISSION_DATA_SCRIPT := preload("res://Scripts/MissionData.gd")

const STANDARD_CONNECTION_COLOR := Color(0.72, 0.65, 0.50, 0.96)
const HEAL_CONNECTION_COLOR := Color(0.76, 0.86, 0.84, 0.96)
const FLANK_CONNECTION_COLOR := Color(0.82, 0.53, 0.32, 0.96)
const STUN_CONNECTION_COLOR := Color(0.62, 0.56, 0.78, 0.96)
const TEAM_DATABASE_SCRIPT = preload("res://Scripts/TeamDatabase.gd")
# Единый визуальный стиль интерфейса (UiStyle): кнопки, шрифты и фоны
# всех экранов, включая битву. Панель энергии — исключение: она рисуется
# по собственному конфигу Global.energy_bar_config и не изменяется.
const UiStyle = preload("res://Scripts/UiStyle.gd")

class TongueEffectIcon extends TextureRect:
				static var _icon_cache: Texture2D = null   # v188: иконка грузится ОДИН раз за запуск (load был в _ready каждого значка)
				func _ready() -> void:
						name = "BattleTongueEffect"
						if _icon_cache == null:
							_icon_cache = load("res://assets/CardIcons/tongue_effect.png") as Texture2D
						texture = _icon_cache
						expand_mode = TextureRect.EXPAND_IGNORE_SIZE
						stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
						custom_minimum_size = Vector2(16.0, 16.0)
						size = Vector2(16.0, 16.0)
						mouse_filter = Control.MOUSE_FILTER_IGNORE


class RunChipGlyph extends Control:
	func _init(size_value := 24.0) -> void:
		custom_minimum_size = Vector2(size_value, size_value)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		# v148: мипмапы крупной картинки фишки (показывается в ~24 px).
		texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS

	func _draw() -> void:
		var texture: Texture2D = Global.load_shop_picture("res://assets/Pics/Shop/interface/chips")
		var area := get_size()
		if texture != null and not Global.shop_picture_blank(texture) and area.x > 1.0 and area.y > 1.0:
			var side: float = minf(area.x, area.y)
			draw_texture_rect(texture, Rect2(Vector2((area.x - side) * 0.5, (area.y - side) * 0.5), Vector2(side, side)), false)
			return
		var c := Vector2(area.x * 0.5, area.y * 0.5)
		var r := minf(area.x, area.y) * 0.5
		if r <= 1.0:
			return
		draw_circle(c, r, Color(0.13, 0.12, 0.11))
		draw_arc(c, r * 0.82, 0.0, TAU, 40, Color(0.67, 0.48, 0.0), maxf(1.0, r * 0.14), true)
		draw_circle(c, r * 0.55, Color(0.89, 0.88, 0.85))


# v187: СПОСОБНОСТИ ПЕРЕНОСОМ. Кнопка-«переносилка» (как щит с v29) теперь ОБЩАЯ
# для щита, СТАНА, ОЧИСТКИ и ШЛЕПКА: класс хранит тип переноса (drop type), картинку
# «призрака» у курсора и метод боя, которым спрашивает, можно ли применять сейчас.
# Клик по кнопке по-прежнему включает режим выбора цели; перенос — сразу на карту.
class WaterShieldAbilityButton extends Button:
				var battle_controller: Node = null
				var drag_was_started := false
				# v29: «призрак» щита при переносе — живёт в отдельном CanvasLayer
				# с большим номером слоя, поэтому ВСЕГДА рисуется ПОВЕРХ карт боя.
				var _drag_layer: CanvasLayer = null
				var _drag_ghost: Control = null
				# v187: тип переноса («water_shield» / «stun» / «cleanse» / «slap»), картинка
				# «призрака» и метод боя, разрешающий перенос (не хватает энергии — не тащится).
				var drag_type: String = "water_shield"
				var ghost_texture: Texture2D = null
				var can_use_method: String = "_can_use_water_shield"

				func _get_drag_data(_at_position: Vector2) -> Variant:
						if not is_instance_valid(battle_controller) or not battle_controller.has_method(can_use_method):
								return null
						if not bool(battle_controller.call(can_use_method)):
								return null
						drag_was_started = true
						_drag_layer = CanvasLayer.new()
						_drag_layer.layer = 500
						var ghost_root := Control.new()
						ghost_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
						ghost_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
						_drag_layer.add_child(ghost_root)
						_drag_ghost = Control.new()
						_drag_ghost.size = Vector2(84.0, 84.0)
						_drag_ghost.pivot_offset = Vector2(42.0, 42.0)
						_drag_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
						# v32: тащим ТОЛЬКО картинку щита — без круглой подложки.
						var ghost_icon := TextureRect.new()
						ghost_icon.texture = ghost_texture if ghost_texture != null else SHIELD_ICON
						ghost_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
						ghost_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
						ghost_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
						ghost_icon.modulate = Color(1.0, 1.0, 1.0, 0.95)
						ghost_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
						_drag_ghost.add_child(ghost_icon)
						ghost_root.add_child(_drag_ghost)
						add_child(_drag_layer)
						return {"type": drag_type}

				func _process(_delta: float) -> void:
						# v29: «призрак» следует за курсором, пока щит переносится.
						if drag_was_started and is_instance_valid(_drag_ghost):
								_drag_ghost.global_position = get_global_mouse_position() - _drag_ghost.size * 0.5

				func _notification(what: int) -> void:
						if what == NOTIFICATION_DRAG_END:
								drag_was_started = false
								if is_instance_valid(_drag_layer):
										_drag_layer.queue_free()
								_drag_layer = null
								_drag_ghost = null

var player_deck: Array[CardData] = []
var enemy_deck: Array[CardData] = []
var enemy_hand: Array[CardData] = [] 
var player_energy := 10 
var turn := 0
var _busy := false
var _combat_phase_active := false
var _battle_over := false
var _result_screen_opened := false
# v70: копия словаря миссии на момент боя — по ней кнопки результата
# понимают, что это была миссия; повтор поражённой миссии восстанавливает
# Global.campaign_mission перед перезапуском сцены.
var _mission_battle_snapshot: Dictionary = {}
var _result_transition_started := false
# v20: звук поражения должен звучать ТОЛЬКО ОДИН раз за бой (раньше он
# играл и на прорыве базы, и ещё раз в окне результата).
var _lose_sfx_played := false
# v20: награды за бой (см. _show_end_game_ui): умершие и выжившие карты.
var _dead_player_card_datas: Array[CardData] = []
# v98: защита от повторного входа раздачи (раздача размазана по кадрам).
var _draw_in_progress := false
var _active_tweens: Array[Tween] = []
var _current_tween: Tween = null

var hand: Hand
var enemy_hand_box: HBoxContainer
# v29: счётчик оставшихся карт противника (рука + колода).
var _enemy_cards_left_label: Label = null
# v188: рубашка руки врага (кэш на бой) и ПУЛ панелей руки — см. _update_enemy_hand_ui.
var _enemy_card_back_path: String = ""
var _enemy_card_back_texture: Texture2D = null
var _enemy_hand_panel_pool: Array[Panel] = []
# v179: ВЫЖИВАНИЕ — состояние бесконечной битвы (см. шапку файла).
var _survival_active := false
var _survival_phase := 1              # текущая фаза (1 = по 1 карте за ход)
var _survival_enemy_turns := 0        # ходов противника сыграно
var _survival_enemy_pool: Array[CardData] = []   # все обычные карты врага (бесконечная колода)
var _survival_turns_survived := 0     # ходов игрока начато (= «прожито»)
# v29: ключи карт, которым в ЭТОМ бою уже применены одноразовые модификаторы.
var _used_modifier_keys: Array[String] = []
# v44: ДИАЛОГИ ПО ХОДУ БОЯ (кампания): номер хода и показанные реплики.
signal battle_dialogue_closed
var _battle_dialogue_root: Control = null
# v45: очередь реплик боевого диалога + окно строится один раз.
# v49: реплики листаются ИНДЕКСОМ; окно живёт на CanvasLayer и НЕ
# пересоздаётся при каждом показе.
var _battle_dialogue_layer: CanvasLayer = null
var _battle_dialogue_lines: Array[Dictionary] = []
var _battle_dialogue_index: int = 0
# v47: окно диалога ОТКРЫТО — ожидание продолжения хода идёт поллингом.
var _battle_dialogue_active := false
var _turn_count: int = 0
var _shown_battle_dialogue_turns: Array[int] = []
var player_board: HBoxContainer
var enemy_board: HBoxContainer
var energy_labels: Array[Label] = []
var energy_bar_panel: Panel
# v28: постоянная кнопка водяного щита в панели команд слева внизу —
# ЕДИНСТВЕННАЯ точка вызова щита (клик) и перетаскивания на защиту.
var panel_shield_button: WaterShieldAbilityButton = null
var _water_shield_targeting := false
# v85: КАЗИНО ЗАБЕГ — активируемая способность (кнопка рядом со щитом),
# её состояние и список призванных на один ход карт.
var panel_casino_button: Button = null
var _casino_ability: Dictionary = {}
var _casino_ability_used := false
# v88: ФЛИРТ/ТАЛИСМАН — одноразовые бонусы забега, хранят «уже сработало».
var _casino_flirt_used := false
var _casino_talisman_used := false
# v94: ЩИТ ЗАБЕГА — карты, уже погасившие щитом удар в ЭТОМ бою
# (раз за бой; бои забега обновляют словарь заново).
var _casino_shield_used := {}
var _casino_summons: Array[Card] = []
# v133: КЛАССОВЫЙ авто-призыв (кнопки НЕ имеет) — отдельным словарём от
# способности-КНОПКИ («ЗОВ» купленных команд): Casino.gd передаёт его
# модификатором casino_class_summon.
var _casino_class_summon: Dictionary = {}
# v133: позиции «ожиданий призыва» в РУКЕ — откуда анимируется призыв.
var _summon_from_hand_pos: Dictionary = {}
# v153: МОЩНОСТЬ КОПИЙ ПРИЗЫВА — гибрид «карта × призыватель»: статы копии
# берутся от ЛУЧШЕГО из двух (призываемой карты и самого призывателя) и
# умножаются на коэффициент поведения призывателя в ход призыва:
#   ×0.75 — призыватель БЕЗДЕЙСТВОВАЛ («хилый призыватель мощных карт» —
#           почти полная сила призываемой карты);
#   ×0.5  — призыватель ДЕЙСТВОВАЛ в ход призыва (бил/лечил/фланг) —
#           «активная боевая карта» платит половиной мощи призыва;
#   ×0.5  — стартовый призыв при выкладывании (слабая «проба» класса,
#           усиливается прокачкой: уровень копий и жизнь — от перков).
const CASINO_SUMMON_POWER_IDLE := 0.75
const CASINO_SUMMON_POWER_ACTED := 0.5
const CASINO_SUMMON_POWER_FIRST := 0.5
# v154: множитель ПЕРВОГО призыва (при выкладывании карты) — доля от
# полной (бездействующей) мощи призывателя выбранного архетипа.
const CASINO_SUMMON_FIRST_SCALE := 0.6
# v162: «ХИЛ ВСЕХ ЗАЩИТ» — лечение КАЖДОЙ зоны = 75% от лечения ОДНОЙ зоны
# (отзыв: полный хил всех трёх зон был втрое сильнее обычного лечения
# одной зоны; теперь каждая зона получает 75%, суммарно 2.25×).
const CASINO_HEAL_ALL_ZONES_SCALE := 0.75
const BattleRulesScript := preload("res://Scripts/BattleRules.gd")   # v190: ядро правил боя — бой и прогноз зовут одни функции
# v90: КАЗИНО В БОЮ УДАЛЕНО — ставки больше нет в обычном бою: казино
# (забег) снова ОТДЕЛЬНЫЙ режим главного меню. Тестовый чит ownb остался.
var _ownb_buffer := ""
# v90: параметры затяжных эффектов врагов в забеге (ушибы зон, стук).
const CASINO_BRUISE_DEFENSE := 2
const CASINO_BRUISE_ATTACK := 4
# v94: СТЕКЛЯННАЯ ПУШКА — атака карты с бонусом «glass500».
const CASINO_GLASS_ATTACK := 500
const CASINO_BRUISE_MAX := 4
const CASINO_STIFF_MAX := 3
# v116: «ВЕРЗИЛА» (дамагер): +урон по врагам с ХП не меньше этой величины.
const CASINO_HIGH_HP_THRESHOLD := 40
var turn_lbl: Label
var log_lbl: Label
var battle_journal_button: Button = null
var battle_journal_panel: Panel = null
# v20c: RichTextLabel вместо TextEdit — записи журнала раскрашиваются
# по типу события (наши атаки, урон по нам, раунды, обычные записи).
var battle_journal_text: RichTextLabel = null
var _battle_journal_entries: Array[String] = []
var end_turn_btn: Button
var _forecasted_cards: Array[Card] = []
var _alt_forecast_active := false
var _interaction_forecast_key := ""
var menu_btn: Button
var player_slots: Array[Slot] = []
var enemy_slots: Array[Slot] = []
var player_discard: Control
var enemy_discard: Control
var dead_card_layer: Control
var _team_definitions: Array[Resource] = []
# Team activation is sticky for the current battle: once a side activates a
# team, its artwork and bonuses never revert when members later leave the board.
var _activated_team_sides: Dictionary = {}
var _team_deployed_sides: Dictionary = {}
# v127: перки команд, выданные в ЭТОМ бою из редактора команд
# (TeamData.member_perks): database_id карты → {ключ перка: true}.
# Действуют до конца боя; в забеге перк дублируется в card_buffs забега.
var _team_member_perk_cards: Dictionary = {}
var _team_activation_animation_tween: Tween = null
var _team_activation_skip_button: Button = null
var _team_activation_glow: Panel = null
var _team_activation_dimmer: ColorRect = null
var _team_activation_banner: Control = null
var _team_activation_banner_label: Label = null
var _team_activation_states: Array[Dictionary] = []
var _team_activation_animation_running := false
var _team_activation_last_title := "" # v20: имя последней активированной команды
# Defenders in this list must finish the complete multi-defense attack queue before death is resolved.
var _deferred_multi_defense_death_cards: Array[Card] = []

var popup_layer: CanvasLayer
var preview_layer: CanvasLayer
var preview_bg: Panel
# v137: карта, чьё окно информации открыто (закрытие повторным кликом).
var _preview_open_card: Card = null
var preview_card: Card
var preview_info: RichTextLabel
var preview_info_scroll: ScrollContainer
var preview_title: Label

var selection_layer: CanvasLayer
var defense_menu: Control = null
var click_catcher: Control = null

var pending_card: Card = null
var pending_enemy_slot: Slot = null
var pending_old_slot: Slot = null
var pending_is_from_hand: bool = false
var lines: Array[Line2D] = []
var heal_lines: Array[Line2D] = []
var _line_pool: Array[Line2D] = []
var _visual_refresh_queued := false
# v70: ДОТЯЖКА ЛИНИЙ СВЯЗЕЙ. Линии рисуются по позициям карт в момент
# пересборки; если карта ещё летит в слот (твин 0.3 с), линия получала
# промежуточные точки и «пропадала». Теперь после пересборки позиции
# сравниваются: пока хоть одна связанная карта двигается — пересборка
# повторяется (ограничено 240 кадрами на всплеск).
var _last_line_positions: Dictionary = {}
var _line_settle_rounds := 0
# v110: в ПРОШЛОМ кадре карты двигались (антилаг переноски).
var _visual_moving_last := false

var selected_card: Card = null
var ability_menu: Control = null
var pending_multi_def_card: Card = null 
var pending_multi_def_target: Card = null
var pending_multi_def_zone: String = ""

var heal_connections: Array[Dictionary] = []
# Фланговые атаки — отдельный тип связи, не участвуют в нейтрализации атак.
var flank_connections: Array[Dictionary] = []
var heal_source_card: Card = null 
var heal_target_card: Card = null
var active_defense_zone: String = ""

var pause_menu: CanvasLayer = null
var confirm_menu: CanvasLayer = null

# ========== ХЕЛПЕРЫ ==========

func _anim_tween() -> Tween:

				var t = create_tween()
				_active_tweens.append(t)
				_current_tween = t
				var cleanup = func():
						if _active_tweens.has(t): _active_tweens.erase(t)
						if _current_tween == t: _current_tween = null
				t.finished.connect(cleanup)
				return t
# v137: тон карты после анимаций/драга: призыв — 0.85, «ожидание» — 0.3,
# обычная карта — непрозрачная (прозрачность призыва больше не теряется).
func _restore_card_tint(card: Card) -> void:
	if not is_instance_valid(card):
		return
	card.modulate = Color(1.0, 1.0, 1.0, card._summon_tint_alpha())


func _refresh_teams_on_table() -> void:
				var player_cards_on_board: Array[Card] = []
				var enemy_cards_on_board: Array[Card] = []
				for slot in player_slots:
						if is_instance_valid(slot) and is_instance_valid(slot.current_card):
							player_cards_on_board.append(slot.current_card)
				for slot in enemy_slots:
						if is_instance_valid(slot) and is_instance_valid(slot.current_card):
							enemy_cards_on_board.append(slot.current_card)

				var cards_to_animate: Array[Card] = []
				var assigned_cards: Array[Card] = []
				var animated_team_title := "" # v20: имя команды для баннера анимации
				for team in _team_definitions:
						if not is_instance_valid(team):
							continue
						var team_id := str(team.get("team_id"))
						if team_id.is_empty():
							continue
						var member_ids: Array[String] = []
						var member_value: Variant = team.get("member_card_ids")
						if member_value is PackedStringArray or member_value is Array:
							for member_id in member_value:
								# v16: старые database_id (например player_bush_guard у Brandi_Love)
								# переводятся на стандартные перед сопоставлением с картами.
								member_ids.append(CardDatabase.translate_legacy_card_id(str(member_id)))
						if member_ids.size() < 2:
							continue
						var configured_required := int(team.get("minimum_members"))
						var required_members := member_ids.size() if configured_required <= 0 else mini(member_ids.size(), maxi(2, configured_required))
						# v82: ручные бонусы команды отменены — каждая карта автоматически получает
						# +20 к тем параметрам, которые у неё есть (см. _team_auto_bonuses),
						# поэтому team.get("bonuses") больше не читается.
						var covers_value: Variant = team.get("alternate_covers")
						var covers: Dictionary = covers_value if covers_value is Dictionary else {}

						for side_info in [
							{"id": "player", "cards": player_cards_on_board},
							{"id": "enemy", "cards": enemy_cards_on_board}
						]:
							var side_cards: Array = side_info["cards"]
							var present_members: Array[Card] = []
							var present_member_ids: Dictionary = {}
							for card in side_cards:
								if not is_instance_valid(card) or card.data == null:
									continue
								if member_ids.has(card.data.database_id):
									present_members.append(card)
									present_member_ids[card.data.database_id] = true
									# v70: обложки/фото команды применяются ТОЛЬКО при активации команды
									# (set_team_effect ставит active_team_id). Раньше meta member_team_id
									# включала арта команды сразу при выставлении — «картинка команды
									# просвечивает, хотя команда не активирована».
							# v20: ПОРЯДОК КАРТ НА СТОЛЕ ЗАДАЁТСЯ В РЕДАКТОРЕ КОМАНД — карты в веере
							# активации раскладываются слева направо в том порядке, в котором
							# участники записаны в команду (member_card_ids).
							# v68: порядок СТРОГО по редактору. Копии одной и той же
							# карты-участника встают ВМЕСТЕ на её позиции (раньше
							# вторая копия уезжала в КОНЕЦ веера — «порядок выставления
							# не такой, как указано в редакторе команд»).
							var ordered_present: Array[Card] = []
							var used_for_order: Dictionary = {}
							for member_id in member_ids:
								for card in present_members:
									if used_for_order.has(card) or not is_instance_valid(card) or card.data == null:
										continue
									if card.data.database_id == str(member_id):
										ordered_present.append(card)
										used_for_order[card] = true
							for card in present_members:
								if not used_for_order.has(card):
									ordered_present.append(card)
							var side_id := str(side_info["id"])
							var activation_key := team_id + "::" + side_id
							var was_activated := bool(_activated_team_sides.get(activation_key, false))
							if present_member_ids.size() >= required_members and not was_activated:
								_activated_team_sides[activation_key] = true
								if not bool(_team_deployed_sides.get(activation_key, false)):
									_team_deployed_sides[activation_key] = true
									var deploy_property := "player_deploy_card_id" if side_id == "player" else "enemy_deploy_card_id"
									var deploy_card_id := str(team.get(deploy_property))
									if not deploy_card_id.is_empty():
										var special_summon_expire := -1
										# v135: команда активирована ПРИЗВАННЫМИ копиями — особая карта
										# считается ПРИЗВАННОЙ и уйдёт вместе с призывом.
										for present_value in present_members:
											var present_card: Card = present_value
											if present_card.has_meta("casino_summon"):
												special_summon_expire = maxi(special_summon_expire, int(present_card.get_meta("casino_summon_expire", -1)))
										call_deferred("_deploy_team_special_card", side_id, deploy_card_id, special_summon_expire)
							if not bool(_activated_team_sides.get(activation_key, false)):
								continue

							# Activation stays permanent for this side. Members played later still
							# receive the team's bonuses and tier-specific artwork.
							for card in ordered_present:
								if assigned_cards.has(card):
									continue
								if card.active_team_id != team_id:
									var card_covers: Variant = covers.get(card.data.database_id, {})
									# v67: название команды запоминается на карте — по нему находится
									# папка арта команды (Teams/<Команда>/<Участник>).
									card.set_meta("active_team_title", str(team.get("title")))
									# v82: автобонусы команды — +20 к имеющимся параметрам карты
									# (ручные бонусы из редактора команд отменены).
									card.set_team_effect(team_id, _team_auto_bonuses(card), card_covers, false)
									# v82: скрытые параметры команды заменяют собственные скрытые
									# параметры карты (MILF/TEEN/CURVY/PETITE), пока команда активна.
									_apply_team_hidden_perks(card, team)
									# v129: ПЕРКИ ПРИ УЧАСТИИ В КОМАНДЕ — набор перков, назначенный этой
									# карте В РЕДАКТОРЕ КОМАНД (TeamData.member_perks): выдаётся при
									# активации команды в любом бою, обеим сторонам, см.
									# _apply_team_member_perks.
									_apply_team_member_perks(card, team)
									cards_to_animate.append(card)
									# v20: имя команды для баннера анимации активации.
									animated_team_title = str(team.get("title"))
								assigned_cards.append(card)

				# Do not clear team effects from cards that leave the field. The team has
				# already been activated and remains part of those cards for the rest of battle.
				if not cards_to_animate.is_empty():
						# v20: в баннере анимации показывается имя активированной команды.
						_play_team_activation_animation(cards_to_animate, animated_team_title)

# v82: АВТОБОНУСЫ КОМАНДЫ (+20). Редактор бонусов команды удалён: каждая карта
# команды автоматически получает +20 к ТЕМ параметрам, которые У НЕЕ ЕСТЬ:
# атака > 0 — +20 к атаке; у карт игрока передняя/верхняя защита > 0 — +20,
# задняя защита — +20, когда она есть (значение > 0 или перк HAS_BACK_DEFENSE);
# у карт противника очки > 0 — +20 к очкам. set_team_effect дополнительно
# страхует: бонус всё равно не попадёт на параметр, которого у карты нет.
func _team_auto_bonuses(card: Card) -> Dictionary:
				var values: Dictionary = {"attack": 0, "defense": 0, "def_front": 0, "def_top": 0, "def_back": 0}
				if card == null or not is_instance_valid(card) or card.data == null:
								return values
				# v129: автобонус команды уменьшен под НОВУЮ базу статов (средняя атака
				# карты ~15, зоны ~55): атака +6, защиты/очки +10 — команда по-прежнему
				# ощутима, но не удваивает статы карты.
				var bonus_attack_value := 6
				var bonus_value := 10
				if int(card.data.attack) > 0:
								values["attack"] = bonus_attack_value
				if card.is_enemy_card:
								if int(card.data.defense) > 0:
												values["defense"] = bonus_value
				else:
								# v137: зона «существует», если она есть в данных карты (износ мог
								# обнулить текущее значение) — бонус команде начисляется и поверх
								# изношенной зоны, а не обнуляется.
								if int(card.data.def_front) > 0 or (card.source_data != null and int(card.source_data.def_front) > 0):
									values["def_front"] = bonus_value
								if int(card.data.def_top) > 0 or (card.source_data != null and int(card.source_data.def_top) > 0):
									values["def_top"] = bonus_value
								if int(card.data.def_back) > 0 or (card.source_data != null and int(card.source_data.def_back) > 0) or card.data.card_traits.has(CardData.CardTrait.HAS_BACK_DEFENSE):
									values["def_back"] = bonus_value
				return values


# v82: СКРЫТЫЕ ПАРАМЕТРЫ КОМАНДЫ. Если для карты задан список скрытых
# параметров (TeamData.hidden_perks), при активации команды он ЗАМЕНЯЕТ
# собственные скрытые параметры карты (MILF/TEEN/CURVY/PETITE); если для
# карты ничего не задано — карта сохраняет свои. data карты — КОПИЯ CardData
# (Card.setup дублирует ресурс), поэтому правка card_traits безопасна.
func _apply_team_hidden_perks(card: Card, team: Resource) -> void:
				if card == null or not is_instance_valid(card) or card.data == null:
								return
				# v83: галочка «применять скрытые параметры» снята — команда не меняет
				# скрытые параметры карт (заданные наборы игнорируются целиком).
				var use_value: Variant = team.get("use_hidden_perks") if team != null and is_instance_valid(team) else null
				if use_value != null and not bool(use_value):
						return
				var own_hidden: Array[int] = []
				var override_hidden: Array[int] = []
				var hidden_value: Variant = team.get("hidden_perks") if team != null and is_instance_valid(team) else null
				if hidden_value is Dictionary:
								var perk_list: Variant = (hidden_value as Dictionary).get(str(card.data.database_id), null)
								if perk_list is PackedInt32Array or perk_list is Array:
												for perk_value in perk_list:
																var perk_id := int(perk_value)
																if CardData.HIDDEN_PARAM_TRAITS.has(perk_id) and not override_hidden.has(perk_id):
																				override_hidden.append(perk_id)
				if override_hidden.is_empty() and card.source_data != null and card.source_data.card_traits is Array:
								for trait_value in card.source_data.card_traits:
												var trait_id := int(trait_value)
												if CardData.HIDDEN_PARAM_TRAITS.has(trait_id) and not own_hidden.has(trait_id):
																own_hidden.append(trait_id)
				# v145: команда БОЛЬШЕ НЕ ПЕРЕЗАПИСЫВАЕТ СТАТЫ КАРТЫ (отзыв №9): раньше ниже
				# безусловно перезапускался ребаланс «из сырья» (apply_card_balance) — при активации
				# команды статы затирались СТАНДАРТНЫМИ по формуле (вместе с флэтами забега и только
				# что выданным командным бонусом +6/+10). Теперь: набор скрытых параметров НЕ
				# изменился — статы не трогаются ВОВСЕ; изменился — применяется ТОЛЬКО множитель
				# сторон (±17%), дельта переносится и на текущие статы (износ/бафы не теряются).
				var final_hidden: Array[int] = override_hidden if not override_hidden.is_empty() else own_hidden
				if _same_hidden_set(final_hidden, own_hidden):
					return
				var traits: Array = []
				for trait_value in card.data.card_traits:
					if not CardData.HIDDEN_PARAM_TRAITS.has(int(trait_value)):
						traits.append(trait_value)
				for perk_id in final_hidden:
					if not traits.has(perk_id):
						traits.append(perk_id)
				card.data.card_traits = traits
				var old_atk_side := _hidden_trait_side(own_hidden, true)
				var old_def_side := _hidden_trait_side(own_hidden, false)
				if old_atk_side and old_def_side:
					old_def_side = false
				var new_atk_side := _hidden_trait_side(final_hidden, true)
				var new_def_side := _hidden_trait_side(final_hidden, false)
				if new_atk_side and new_def_side:
					new_def_side = false
				var old_atk_mult: float = 1.17 if old_atk_side else (0.83 if old_def_side else 1.0)
				var new_atk_mult: float = 1.17 if new_atk_side else (0.83 if new_def_side else 1.0)
				var old_def_mult: float = 0.83 if old_atk_side else (1.17 if old_def_side else 1.0)
				var new_def_mult: float = 0.83 if new_atk_side else (1.17 if new_def_side else 1.0)
				var stat_before: Dictionary = {
					"attack": card.data.attack, "defense": card.data.defense,
					"def_front": card.data.def_front, "def_top": card.data.def_top, "def_back": card.data.def_back}
				if old_atk_mult != new_atk_mult and int(card.data.attack) > 0:
					card.data.attack = maxi(1, roundi(float(card.data.attack) * new_atk_mult / maxf(0.1, old_atk_mult)))
				if old_def_mult != new_def_mult:
					for zone_key in ["def_front", "def_top", "def_back"]:
						if int(card.data.get(zone_key)) > 0:
							card.data.set(zone_key, maxi(1, roundi(float(int(card.data.get(zone_key))) * new_def_mult / maxf(0.1, old_def_mult))))
				card.current_attack = maxi(0, card.current_attack + card.data.attack - int(stat_before["attack"]))
				card.current_defense = maxi(0, card.current_defense + card.data.defense - int(stat_before["defense"]))
				card.current_front = maxi(0, card.current_front + card.data.def_front - int(stat_before["def_front"]))
				card.current_top = maxi(0, card.current_top + card.data.def_top - int(stat_before["def_top"]))
				card.current_back = maxi(0, card.current_back + card.data.def_back - int(stat_before["def_back"]))
				card.update_stats()



# v145: сравнение наборов скрытых параметров и «сторона» набора (для команды, отзыв №9).
func _same_hidden_set(a: Array[int], b: Array[int]) -> bool:
	if a.size() != b.size():
		return false
	for value in a:
		if not b.has(value):
			return false
	return true

func _hidden_trait_side(hidden_set: Array[int], attack_side: bool) -> bool:
	for trait_id in hidden_set:
		if trait_id == int(CardData.CardTrait.TEEN) or trait_id == int(CardData.CardTrait.PETITE):
			if attack_side:
				return true
		elif trait_id == int(CardData.CardTrait.CURVY) or trait_id == int(CardData.CardTrait.MILF):
			if not attack_side:
				return true
	return false


# v129: ПЕРКИ ПРИ УЧАСТИИ В КОМАНДЕ (TeamData.member_perks из РЕДАКТОРА КОМАНД):
# для каждой карты-участника — бонусы игры (щит/мультиблок/2×леч/провок,
# все выбранные) + набор обычных перков (уровни атаки/блока и простые),
# ЗАМЕНЯЮЩИЙ собственные перки карты, пока команда активна. Работает для
# ОБЕИХ сторон и в ЛЮБОМ бою; в бою забега бонусы живут и в card_buffs
# до конца забега. См. _apply_team_member_perks / _grant_team_buff_perk.
# Ключи валидных перков-бонусов команды:
const TEAM_EDITOR_PERK_KEYS: Array[String] = ["shield", "multiblock", "multiheal", "provocation"]

func _team_extra_perk_title(perk_key: String) -> String:
	match perk_key:
		"multiblock":
			return LocX.t("casino_badge_multiblock")
		"multiheal":
			return LocX.t("casino_badge_multiheal")
		"provocation":
			return LocX.t("casino_badge_provocation")
	return LocX.t("casino_badge_shield")

# v127: выдать карте-участнику активированной команды перк, назначенный ей
# В РЕДАКТОРЕ КОМАНД (TeamData.member_perks). Вызов — из
# _refresh_teams_on_table при первой активации команды для стороны; для
# врагов тоже: команды редактора общие. Повторная выдача безвредна —
# ключи перков логические, повтор включает тот же перк.
func _apply_team_member_perks(card: Card, team: Resource) -> void:
	# v129: ПЕРКИ ПРИ УЧАСТИИ В КОМАНДЕ (редактор команд, TeamData.member_perks:
	# card_id → {"buffs": {ключ: true}, "traits": [перки]}) — как со скрытыми
	# параметрами, только с ОБЫЧНЫМИ перками. 1) Все выбранные БОНУСЫ игры
	# (щит/мультиблок/2×леч/провок) выдаются карте (как в v127, но ВСЕ сразу,
	# а не один из списка). 2) Если задан набор обычных перков, он ЗАМЕНЯЕТ
	# собственные перки карты (уровни атаки 2×/3×/5× и блока 2/3 + простые
	# перки), пока команда активна; скрытые параметры (MILF/TEEN/CURVY/PETITE)
	# не трогаются — ими управляет отдельная настройка скрытых параметров.
	if not is_instance_valid(card) or card.data == null or not is_instance_valid(team):
		return
	if card.has_meta("casino_summon"):
		return
	var team_perks_value: Variant = team.get("member_perks")
	if not (team_perks_value is Dictionary):
		return
	var card_key := str(card.data.database_id)
	if card_key.is_empty():
		return
	var entry_value: Variant = (team_perks_value as Dictionary).get(card_key, {})
	if not (entry_value is Dictionary):
		return
	var perk_entry: Dictionary = entry_value
	# v133: галочка «ПЕРКИ КОМАНДЫ» (TeamEditor) — по умолчанию ВКЛЮЧЕНА:
	# записи без ключа (старые сохранения v129/v130 и новые ряды) применяются
	# сразу; явное ВЫКЛЮЧЕНИЕ — карта играет только своими перками.
	var entry_has_content := false
	var content_buffs: Variant = perk_entry.get("buffs", {})
	if content_buffs is Dictionary and not (content_buffs as Dictionary).is_empty():
		entry_has_content = true
	var content_traits: Variant = perk_entry.get("traits", [])
	if content_traits is Array and not (content_traits as Array).is_empty():
		entry_has_content = true
	if not bool(perk_entry.get("enabled", entry_has_content)):
		return
	# 1) бонусы игры — все выбранные.
	var buffs_value: Variant = perk_entry.get("buffs", {})
	if buffs_value is Dictionary:
		for perk_key_value in (buffs_value as Dictionary).keys():
			var perk_key := str(perk_key_value)
			if TEAM_EDITOR_PERK_KEYS.has(perk_key) and bool((buffs_value as Dictionary).get(perk_key, false)):
				_grant_team_buff_perk(card, card_key, perk_key)
	# 2) обычные перки — замена собственных на время активной команды.
	var traits_value: Variant = perk_entry.get("traits", [])
	if traits_value is Array and not (traits_value as Array).is_empty():
		# v131: командные перки ДОПОЛНЯЮТ собственные (не заменяют): итог =
		# собственные + обычные перки из редактора (без дублей).
		var traits: Array = []
		for own_trait_value in card.data.card_traits:
			if not traits.has(int(own_trait_value)):
				traits.append(int(own_trait_value))
		for trait_value in (traits_value as Array):
			var trait_id := int(trait_value)
			if not CardData.HIDDEN_PARAM_TRAITS.has(trait_id) and not traits.has(trait_id):
				traits.append(trait_id)
		# v133: уровни атаки/блока НЕ суммируются — остаётся СТАРШИЙ (свой или командный).
		var best_attack_level := -1
		var best_block_level := -1
		for level_trait_value in traits:
			var level_trait := int(level_trait_value)
			if level_trait == int(CardData.CardTrait.DOUBLE_ATTACK):
				best_attack_level = maxi(best_attack_level, 0)
			elif level_trait == int(CardData.CardTrait.TRIPLE_ATTACK):
				best_attack_level = maxi(best_attack_level, 1)
			elif level_trait == int(CardData.CardTrait.PENTA_ATTACK):
				best_attack_level = maxi(best_attack_level, 2)
			elif level_trait == int(CardData.CardTrait.BLOCK_2):
				best_block_level = maxi(best_block_level, 0)
			elif level_trait == int(CardData.CardTrait.BLOCK_3):
				best_block_level = maxi(best_block_level, 1)
		if best_attack_level >= 0:
			var attack_level_traits := [int(CardData.CardTrait.DOUBLE_ATTACK), int(CardData.CardTrait.TRIPLE_ATTACK), int(CardData.CardTrait.PENTA_ATTACK)]
			traits = traits.filter(func(trait_filter_value): return not attack_level_traits.has(int(trait_filter_value)))
			traits.append(attack_level_traits[best_attack_level])
		if best_block_level >= 0:
			var block_level_traits := [int(CardData.CardTrait.BLOCK_2), int(CardData.CardTrait.BLOCK_3)]
			traits = traits.filter(func(trait_filter_value): return not block_level_traits.has(int(trait_filter_value)))
			traits.append(block_level_traits[best_block_level])
		card.data.card_traits = traits
		if is_instance_valid(card):
			card._rebuild_trait_labels()
			card.update_stats()

func _grant_team_buff_perk(card: Card, card_key: String, perk_key: String) -> void:
	# v127 → v129: тело выдачи одного ПЕРКА-БОНУСА команды; вызывается для
	# КАЖДОГО выбранного бонуса из _apply_team_member_perks.
	if not is_instance_valid(card) or card.data == null or perk_key.is_empty():
		return
	if not TEAM_EDITOR_PERK_KEYS.has(perk_key):
		return
	# Виден ли перк уже в модификаторах боя (забег скопировал card_buffs).
	var perk_already_visible := _casino_card_perk(card, perk_key)
	# Боевой словарь команды: перк действует в ЭТОМ бою сразу.
	var card_perks_raw: Variant = _team_member_perk_cards.get(card_key, {})
	var card_perks: Dictionary = card_perks_raw if card_perks_raw is Dictionary else {}
	card_perks[perk_key] = true
	_team_member_perk_cards[card_key] = card_perks
	# Забег казино: перк команды живёт и в card_buffs забега — до конца забега.
	if Global.casino_battle_active and str(Global.casino_battle_meta.get("kind", "")) == "run":
		var run := Global.casino_run
		if not run.is_empty():
			var buffs_raw: Variant = run.get("card_buffs", {})
			var run_buffs: Dictionary = buffs_raw if buffs_raw is Dictionary else {}
			var entry_raw: Variant = run_buffs.get(card_key, {})
			var entry: Dictionary = entry_raw if entry_raw is Dictionary else {}
			if not bool(entry.get(perk_key, false)):
				entry[perk_key] = true
				run_buffs[card_key] = entry
				run["card_buffs"] = run_buffs
	_refresh_card_status_chips(card)
	if not perk_already_visible:
		_spawn_status_text(_card_stat_center(card, "attack"), LocX.t("casino_team_perk_granted") % _team_extra_perk_title(perk_key), Color(0.62, 0.95, 0.62))

func _get_team_special_card_ids(side_id: String) -> Dictionary:
				var property_name := "enemy_deploy_card_id" if side_id == "enemy" else "player_deploy_card_id"
				var special_ids: Dictionary = {}
				for team in _team_definitions:
						if not is_instance_valid(team):
							continue
						var special_id := str(team.get(property_name))
						if not special_id.is_empty():
							special_ids[special_id] = true
				return special_ids

func _find_team_deploy_card(card_id: String, is_enemy: bool) -> CardData:
				var card_pool: Array[CardData] = CardDatabase.get_enemy_cards(true) if is_enemy else CardDatabase.get_player_cards(true)
				for card_data in card_pool:
						if card_data != null and card_data.database_id == card_id:
							return card_data
				return null

# --- v84: КАЗИНО — модификаторы боя ставки/забега ------------------------------
# Модификаторы передаются в mission dict (ключ casino_modifiers) и читаются
# боем при старте: энергия, размер руки, запрет прогноза и бафы карт игрока.
func _casino_modifiers() -> Dictionary:
				if Global.campaign_mission is Dictionary:
						var mission_modifiers: Variant = (Global.campaign_mission as Dictionary).get("casino_modifiers", {})
						if mission_modifiers is Dictionary:
								return mission_modifiers
				return {}

func _casino_int_modifier(key: String) -> int:
				return maxi(0, int(_casino_modifiers().get(key, 0)))

func _casino_flag(key: String) -> bool:
				return bool(_casino_modifiers().get(key, false))

# v94: есть ли у карты БОНУС ЗАБЕГА (провокация/щит/мультилечение/стеклянная
# пушка/оборонный строй). Бонусы лежат в card_buffs модификаторов забега
# (ставит Casino.gd v94 перетаскиванием предмета на карту).
func _casino_card_perk(card: Card, perk_key: String) -> bool:
	if not is_instance_valid(card) or card.data == null:
		return false
	# v127: перк команды из редактора команд (боевой словарь активации).
	var team_perk_entry: Variant = _team_member_perk_cards.get(str(card.data.database_id), {})
	if team_perk_entry is Dictionary and bool((team_perk_entry as Dictionary).get(perk_key, false)):
		return true
	var raw_buffs: Variant = _casino_modifiers().get("card_buffs", {})
	if not (raw_buffs is Dictionary):
		return false
	var raw_entry: Variant = (raw_buffs as Dictionary).get(str(card.data.database_id), {})
	if not (raw_entry is Dictionary):
		return false
	return bool((raw_entry as Dictionary).get(perk_key, false))

# v163: «ХИЛ ВСЕХ ЗАЩИТ» теперь и ПЕРК РЕДАКТОРА КАРТ (отзыв: «перк
# лечения, который выбирается в редакторе карт, а не в забеге»):
# галочка «Лечение всех защит» (CardData.CardTrait.HEAL_ALL_ZONES)
# работает как перк забега heal_zones_all — лечение карты
# восстанавливает ВСЕ зоны союзника (каждая зона — 75%).
func _healer_heals_all_zones(card: Card) -> bool:
	if not is_instance_valid(card) or card.data == null:
		return false
	if card.data.card_traits.has(CardData.CardTrait.HEAL_ALL_ZONES):
		return true
	return _casino_card_perk(card, "heal_zones_all")

# v95: СПИСКИ БАФОВ/ДЕБАФОВ карты забега — для значков на карте и окна по
# правому клику. Источники: card_buffs (дельты и бонусы-предметы),
# card_temp_buffs (лёд/покраска), card_conditions (ушибы/стук),
# card_defense_tax (жертва) и потраченный щит. Возвращает [бафы, дебафы].
# v125: ТЕКСТ обратного отсчёта призыва для подписи на карте призывателя.
# v125/v135: ЗНАЧОК КД ПРИЗЫВА на карте призывателя — только ЦИФРА (ходов до
# призыва), крупнее, ЦВЕТОМ ТЕМЫ ПРИЗЫВАТЕЛЯ, в КРУЖКЕ из цветов панели
# атаки (вдвое меньше) СЛЕВА от панели атаки, выравнивание по верхней точке
# (см. Card.gd set_summon_countdown_digits). Готовность/слабость значком
# не показываются: призыв срабатывает в конце того же хода.
func _summoner_countdown_digit(card: Card) -> String:
	if not is_instance_valid(card) or card.is_enemy_card or card.data == null:
		return ""
	if _casino_class_summon.is_empty() or not card.has_meta("casino_summon_charges"):
		return ""
	var summoner_class := _casino_card_class_info(card)
	if str(summoner_class[0]) != "summoner" or int(card.get_meta("casino_summon_charges", 0)) <= 0:
		return ""
	var summon_next := int(card.get_meta("casino_summon_next_turn", turn))
	if turn < summon_next:
		return str(maxi(1, summon_next - turn))
	return ""

# v153: ЦИФРА ОСТАВШИХСЯ ХОДОВ на ПРИЗВАННОЙ карте — тот же кружок, что и у
# призывателя (КД призыва), но смысл другой: сколько ходов призыву ОСТАЛОСЬ
# ЖИТЬ на поле. «1» — на следующем ходу карты уже не будет (уходит в начале
# хода игрока, см. _expire_casino_summons). Бессрочные призывы (клон, expire<0)
# кружок не показывают.
func _summon_life_countdown_digit(card: Card) -> String:
	if not is_instance_valid(card) or not card.has_meta("casino_summon"):
		return ""
	if not card.has_meta("casino_summon_expire"):
		return ""
	var expire := int(card.get_meta("casino_summon_expire", -1))
	if expire < 0:
		return ""
	var remain_turns := expire - turn
	if remain_turns > 0:
		return str(remain_turns)
	return ""

func _casino_status_lists(card: Card) -> Array:
	var buffs: Array[String] = []
	var debuffs: Array[String] = []
	if not is_instance_valid(card) or card.data == null:
		return [buffs, debuffs]
	# v181: «+N» к атаке от метки убийства виден на карте в ЛЮБОМ бою.
	var kill_attack_text := _kill_bonus_attack_text(card)
	# v187: «+N к защитам» от шлепка — значок баффа (вне забега; см. _slap_defense_text).
	var slap_defense_text := _slap_defense_text(card)
	if not Global.casino_battle_active:
		if not kill_attack_text.is_empty():
			buffs.append(kill_attack_text)
		if not slap_defense_text.is_empty():
			buffs.append(slap_defense_text)
		return [buffs, debuffs]
	var modifiers: Dictionary = _casino_modifiers()
	var source_data: CardData = card.source_data if card.source_data != null else card.data
	var card_key := str(source_data.database_id) if source_data != null else str(card.data.database_id)
	var per_entry: Dictionary = {}
	var raw_buffs: Variant = modifiers.get("card_buffs", {})
	if raw_buffs is Dictionary:
		var raw_entry: Variant = (raw_buffs as Dictionary).get(card_key, {})
		if raw_entry is Dictionary:
			per_entry = raw_entry
	# v127: перк команды из редактора команд — значок на карте в этом бою.
	var team_perk_entry_raw: Variant = _team_member_perk_cards.get(card_key, {})
	if team_perk_entry_raw is Dictionary:
		for team_perk_flag in (team_perk_entry_raw as Dictionary).keys():
			if bool((team_perk_entry_raw as Dictionary).get(team_perk_flag, false)) and not per_entry.has(str(team_perk_flag)):
				per_entry[str(team_perk_flag)] = true
	var temp_entry: Dictionary = {}
	var raw_temp: Variant = modifiers.get("card_temp_buffs", {})
	if raw_temp is Dictionary:
		var raw_temp_entry: Variant = (raw_temp as Dictionary).get(card_key, {})
		if raw_temp_entry is Dictionary:
			temp_entry = raw_temp_entry
	var cond_entry: Dictionary = {}
	var raw_conditions: Variant = modifiers.get("card_conditions", {})
	if raw_conditions is Dictionary:
		var raw_cond_entry: Variant = (raw_conditions as Dictionary).get(card_key, {})
		if raw_cond_entry is Dictionary:
			cond_entry = raw_cond_entry
	var tax := 0
	var raw_taxes: Variant = modifiers.get("card_defense_tax", {})
	if raw_taxes is Dictionary:
		tax = maxi(0, int((raw_taxes as Dictionary).get(card_key, 0)))
	# v125: постоянные прибавки к атаке/защитам (перков класса, роста и
	# предметов) БОЛЬШЕ НЕ показываются как баф (отзыв: «+5 защиты не должно
	# быть в списке бафов») — статы и так видны цифрами на карте.
	for zone_key in ["front", "top", "back"]:
		var zone_short: String = LocX.t("casino_cond_" + zone_key + "_short")
		var ice_bonus := int(temp_entry.get(zone_key, 0))
		if ice_bonus > 0:
			buffs.append(LocX.t("casino_status_ice_zone_d") % [zone_short, ice_bonus])
		var bruise_level := int(cond_entry.get(zone_key, 0))
		if bruise_level > 0:
			debuffs.append(LocX.t("casino_status_bruise_zone_d") % [zone_short, bruise_level])
	var stiff_level := int(cond_entry.get("atk", 0))
	if stiff_level > 0:
		debuffs.append(LocX.t("casino_status_stiff_d") % stiff_level)
	if tax > 0:
		debuffs.append(LocX.t("casino_status_tax_d") % tax)
	if bool(per_entry.get("provocation", false)):
		buffs.append(LocX.t("casino_badge_provocation"))
	if bool(per_entry.get("multiheal", false)):
		buffs.append(LocX.t("casino_badge_multiheal"))
	if bool(per_entry.get("glass500", false)):
		buffs.append(LocX.t("casino_badge_glass500"))
	if bool(per_entry.get("defensive", false)):
		buffs.append(LocX.t("casino_badge_defensive"))
	# v108: ПЕРКИ ПРОТИВНИКА В ЗАБЕГЕ — значки на картах врага (Casino.gd
	# выдаёт врагам забега щит/ярость/бастион через card_buffs по id карты).
	if bool(per_entry.get("rage", false)):
		buffs.append(LocX.t("casino_badge_rage"))
	if bool(per_entry.get("bastion", false)):
		buffs.append(LocX.t("casino_badge_bastion"))
	if bool(per_entry.get("shield", false)):
		buffs.append(LocX.t("casino_status_shield_used") if _casino_shield_used.has(card) else LocX.t("casino_badge_shield"))
	# v114: значки перков классов на карте в бою (окно статуса).
	if bool(per_entry.get("multiblock", false)):
		buffs.append(LocX.t("casino_badge_multiblock"))
	if bool(per_entry.get("survive_zero", false)):
		buffs.append(LocX.t("casino_badge_survive_zero"))
	if bool(per_entry.get("double_attack", false)):
		buffs.append(LocX.t("casino_badge_double_attack"))
	if float(per_entry.get("crit_bonus", 0.0)) > 0.0:
		buffs.append(LocX.t("casino_badge_crit_bonus_d") % int(round(float(per_entry.get("crit_bonus", 0.0)) * 100.0)))
	if float(per_entry.get("dmg_cut", 0.0)) > 0.0:
		buffs.append(LocX.t("casino_badge_dmg_cut_d") % int(round(float(per_entry.get("dmg_cut", 0.0)) * 100.0)))
	if int(per_entry.get("heal_bonus", 0)) != 0:
		buffs.append(LocX.t("casino_badge_heal_bonus_d") % int(per_entry.get("heal_bonus", 0)))
	# v162: ПЕРКИ ЛЕЧЕНИЯ ХИЛЕРА — значки на карте (отзыв: «перк лечение не
	# отображается на карте»): «хил всех зон 75%», «усиленный хил», «дар», «вдохновение».
	# v163: значок «ВСЕ ЗАЩИТЫ 75%» — и для перка РЕДАКТОРА карт «Лечение
	# всех защит» (CardTrait.HEAL_ALL_ZONES), не только для перка забега.
	if bool(per_entry.get("heal_zones_all", false)) or (card.data != null and card.data.card_traits.has(CardData.CardTrait.HEAL_ALL_ZONES)):
		buffs.append(LocX.t("casino_badge_heal_zones_all_d") % int(round(CASINO_HEAL_ALL_ZONES_SCALE * 100.0)))
	if float(per_entry.get("heal_mult", 0.0)) > 1.0:
		buffs.append(LocX.t("casino_badge_heal_mult_d") % int(round(float(per_entry.get("heal_mult", 0.0)))))
	if int(per_entry.get("heal_gift", 0)) > 0:
		buffs.append(LocX.t("casino_badge_heal_gift_d") % int(per_entry.get("heal_gift", 0)))
	if int(per_entry.get("heal_inspire", 0)) > 0:
		buffs.append(LocX.t("casino_badge_heal_inspire_d") % int(per_entry.get("heal_inspire", 0)))
	# v109: ВРЕМЕННАЯ карта забега — значок на карте в бою (отзыв).
	var temp_card_ids: Variant = modifiers.get("casino_temp_card_ids", [])
	if temp_card_ids is Array and (temp_card_ids as Array).has(card_key):
		buffs.append(LocX.t("casino_temp_badge"))
	# v110: РОСТ КАРТ С ХОДАМИ — баф «РОСТ +N» в краткой информации.
	var grown_times := int(card.get_meta("casino_turn_growth", 0))
	if grown_times > 0:
		buffs.append(LocX.t("casino_growth_badge") + " +%d" % grown_times)
	# v116: «ЗАРЯД» дамагера — копится за ходы без атак, тратится при ударе.
	if _casino_card_perk(card, "charge_strike"):
		var charge_stacks := maxi(0, int(card.get_meta("casino_charge_turns", 0)))
		if charge_stacks > 0:
			buffs.append(LocX.t("casino_charge_badge_d") % charge_stacks)

	# v116: ОСЛАБЛЕННЫЙ ПРИЗЫВ — копия карты-оригинала ×0.6.
	if card.has_meta("casino_summon_weak"):
		debuffs.append(LocX.t("casino_summon_weak_badge"))
	# v181: «+N» к атаке от метки убийства — значок в списке бафов.
	if not kill_attack_text.is_empty():
		buffs.append(kill_attack_text)
	return [buffs, debuffs]

# v95: передать списки бафов/дебафов на карточку (значки на карте).
func _refresh_card_status_chips(card: Card) -> void:
	if not is_instance_valid(card):
		return
	var lists := _casino_status_lists(card)
	card.set_battle_statuses(lists[0], lists[1])
	# v125: ПОДПИСЬ ПРИЗЫВА на карте призывателя («через сколько призыв»,
	# «готов», «слабый») — всегда видимой строкой у верхнего края карты.
	# v153: на ПРИЗВАННОЙ карте кружок показывает ОСТАВШИЕСЯ ХОДЫ на поле
	# («1» — следующим ходом карты не станет); призыватель и призыв
	# друг друга не исключают: призванные копии класса не имеют.
	if card.has_meta("casino_summon"):
		card.set_summon_countdown_digits(_summon_life_countdown_digit(card))
	else:
		card.set_summon_countdown_digits(_summoner_countdown_digit(card))
	# v109: ВРЕМЕННЫЕ карты — оранжевая лента прямо на карточке в бою.
	card.set_temp_run_card(_casino_is_temp_card(card))
	# v113: РАМКА/АУРА КЛАССА ЗАБЕГА — прямо на карточке в бою.
	var class_info := _casino_card_class_info(card)
	# v154: ПРИЗВАННЫЕ копии (призыватель/ЗОВ) подсвечены ЦВЕТОМ КЛАССА
	# ПРИЗЫВАТЕЛЯ (фиолетовая рамка/аура) — сразу видно, ЧЬИ это призывы;
	# собственной рамки класса у призванной копии НЕТ.
	if card.has_meta("casino_summon"):
		card.set_class_visual("summoner", 1)
	else:
		card.set_class_visual(str(class_info[0]), int(class_info[1]))
	# v133: ЩИТ ЗАБЕГА — синяя рамка-эмблема, пока щит не потрачен.
	card.set_shield_ready_visual(_casino_card_perk(card, "shield") and not _casino_shield_used.has(card))

# v95: обновить значки у ВСЕХ карт на столе.
func _refresh_all_card_status_chips() -> void:
	for slot_list in [player_slots, enemy_slots]:
		for slot in slot_list:
			if not is_instance_valid(slot) or not is_instance_valid(slot.current_card):
				continue
			_refresh_card_status_chips(slot.current_card)
	# v153: ПРИЗЫВЫ В РУКЕ — обновить кружок оставшихся ходов (обычные карты
	# руки бейджей боя не получают; у призывов цифра должна «тикать» и в руке:
	# «1» — следующим ходом призыва уже не будет).
	if is_instance_valid(hand):
		for hand_value in hand.cards:
			if hand_value is Card and hand_value.has_meta("casino_summon"):
				hand_value.set_summon_countdown_digits(_summon_life_countdown_digit(hand_value))

# v95: сумма фишек, начисляемых Casino.gd за ПОБЕДУ этого раунда
# (единая формула: Global.CASINO_ROUND_CHIP_BASE + за раунд + дивиденды).
func _casino_result_chips_earned() -> int:
	var round_index := maxi(1, int(Global.casino_battle_meta.get("round", 1)))
	var dividends := 0
	if not Global.casino_run.is_empty():
		dividends = int(Global.casino_run.get("dividends", 0))
	return Global.CASINO_ROUND_CHIP_BASE + Global.CASINO_ROUND_CHIP_PER_ROUND * round_index + Global.CASINO_DIVIDEND_CHIPS * dividends

# v95: строка награды забега — ФИШКИ (вместо пака обычной битвы).
func _make_run_chips_reward_row(is_win: bool) -> Control:
	var amount := _casino_result_chips_earned()
	return _make_battle_currency_row(RunChipGlyph.new(float(UiStyle.CURRENCY_ICON_SIZE_SMALL)), LocX.t("casino_battle_chips_d") % amount, is_win)

# v94: сколько активных связей лечения у карты-источника.
func _casino_source_heal_count(card: Card) -> int:
	var heal_count := 0
	for conn in heal_connections:
		if conn.get("source", null) == card:
			heal_count += 1
	return heal_count

# v94: ЩИТ ЗАБЕГА — раз за бой карта полностью поглощает ЛЮБОЙ урон.
# Вызывается в точках нанесения урона ДО списания защиты; возвращает true,
# если удар поглощён (урон обнуляется).
# v98: параметр zone переименован в _zone — он здесь не используется,
# предупреждение UNUSED_PARAMETER (Battle.gd:632 из отзыва) снято.
func _casino_shield_absorb(defender: Card, _zone: String) -> bool:
	if not is_instance_valid(defender):
		return false
	# v191: условие щита (перк + ещё не потрачен) — единое правило BattleRules.shield_absorbs;
	# прогноз считает его без побочных эффектов, бой здесь выполняет их (статус, журнал, звук).
	if not BattleRulesScript.shield_absorbs(_rules_card_state(defender)):
		return false
	_casino_shield_used[defender] = true
	defender.set_status(LocX.t("casino_shield_blocked"), Color(0.55, 0.8, 1.0))
	log_lbl.text = LocX.t("casino_shield_log")
	AudioManager.play_sfx("shield")
	_refresh_card_status_chips(defender)
	return true

func _casino_player_stat_bonuses() -> Dictionary:
				var modifiers := _casino_modifiers()
				# v85: «Ярость»/«Бастион» — одноразовые общие бафы казино на один бой.
				var attack_bonus := maxi(0, int(modifiers.get("player_attack_bonus", 0))) + maxi(0, int(modifiers.get("rage_attack", 0)))
				var defense_bonus := maxi(0, int(modifiers.get("player_defense_bonus", 0))) + maxi(0, int(modifiers.get("wall_defense", 0)))
				return {
						"attack": attack_bonus,
						"defense": defense_bonus
				}

func _casino_forecast_default() -> bool:
				return bool(Global.forecast_enabled_by_default) and not _casino_flag("no_forecast")

func _connect_team_spawned_card(card: Card) -> void:
				card.set_meta("battle_rmb_click_mode", true)   # v137: мышь2 — клик-переключение
				card.preview_show.connect(_show_preview)
				card.preview_hide.connect(_hide_preview)
				card.pressed.connect(_on_card_single_click)
				card.double_clicked.connect(_on_card_double_click)
				card.drag_started.connect(_on_card_drag_started)
				card.drag_ended.connect(_on_card_drag_ended)
				card.heal_dropped_on_me.connect(_on_heal_dropped)

# v33: ОСОБАЯ КАРТА КОМАНДЫ — УРОВЕНЬ И ОБЛОЖКИ.
# Уровень особой карты = СРЕДНИЙ уровень карт команды на столе этой стороны;
# при «половинном» среднем (например, 1.5) берётся МЕНЬШЕЕ значение.
func _compute_team_special_level(member_ids: Array[String], side_id: String) -> int:
				var slots: Array = player_slots if side_id == "player" else enemy_slots
				var level_sum := 0
				var member_count := 0
				for slot in slots:
						if not is_instance_valid(slot) or not is_instance_valid(slot.current_card):
							continue
						var card: Card = slot.current_card
						if card.data == null:
							continue
						if member_ids.has(str(card.data.database_id)):
							level_sum += clampi(int(card.progress_level), 1, 3)
							member_count += 1
				if member_count <= 0:
						return 1
				# floor(среднего): при равных долях берём меньший уровень.
				# v37: деление через float — предупреждение INTEGER_DIVISION убрано.
				return clampi(floori(float(level_sum) / float(member_count)), 1, 3)

func _find_team_by_deploy_card(card_id: String) -> Resource:
				for team in _team_definitions:
						if not is_instance_valid(team):
							continue
						if str(team.get("player_deploy_card_id")) == card_id or str(team.get("enemy_deploy_card_id")) == card_id:
							return team
				return null

func _deploy_team_special_card(side_id: String, card_id: String, summon_expire_turn: int = -1) -> void:
				var is_enemy := side_id == "enemy"
				var card_data: CardData = _find_team_deploy_card(card_id, is_enemy)
				if card_data == null:
						push_warning("Не найдена особая карта команды: %s" % card_id)
						return
				var team := _find_team_by_deploy_card(card_id)

				# v33: уровень особой карты — средний уровень карт команды (меньшее
				# значение при половинном среднем). Обложка команды сначала показывается
				# ПЕРВОГО уровня, затем — обложки уровня особой карты.
				var member_ids: Array[String] = []
				if team != null:
						var member_value: Variant = team.get("member_card_ids")
						if member_value is PackedStringArray or member_value is Array:
							for member_id in member_value:
								member_ids.append(CardDatabase.translate_legacy_card_id(str(member_id)))
				var special_level := _compute_team_special_level(member_ids, side_id)

				var created_card := Card.new()
				created_card.setup(card_data, false, false, is_enemy, special_level)
				created_card.can_drag = true
				_connect_team_spawned_card(created_card)
				# v135: особая карта ПРИЗВАННОЙ команды — сама ПРИЗВАННАЯ: полупрозрачная,
				# живёт до конца призыва и ИСЧЕЗАЕТ вместе с ним.
				if summon_expire_turn >= 0:
					created_card.set_meta("casino_summon", true)
					created_card.set_meta("casino_summon_expire", summon_expire_turn)
					created_card.modulate = Color(1.0, 1.0, 1.0, 0.85)
					_casino_summons.append(created_card)

				# v33: обложки команды теперь применяются и к ОСОБОЙ карте — по её
				# database_id в alternate_covers команды. Сначала показывается обложка
				# первого уровня, после анимации активации — обложки нужного уровня.
				var team_covers: Dictionary = {}
				if team != null:
						var covers_value: Variant = team.get("alternate_covers")
						if covers_value is Dictionary:
							team_covers = covers_value
				var card_covers: Dictionary = {}
				var raw_covers: Variant = team_covers.get(card_id, {})
				if raw_covers is Dictionary:
						card_covers = raw_covers
				var level_1_cover := str(card_covers.get("level_1", "")).strip_edges()
				# v67: особой карте команды сразу присваивается РЕАЛЬНЫЙ team_id и
				# название команды: её обложки и картинки действий тоже берутся из
				# папки КОМАНДЫ (Teams/<Команда>/<Особая карта>). Бонусы не трогаются:
				# set_team_effect с пустым словарём бонусов не меняет характеристики.
				var deploy_team_id := str(team.get("team_id")) if team != null else ""
				if team != null:
						created_card.set_meta("active_team_title", str(team.get("title")))
				if not level_1_cover.is_empty():
						# Только обложка уровня 1, без бонусов команды (set_team_effect
						# с пустым словарём бонусов не меняет характеристики).
						created_card.set_team_effect(deploy_team_id, {}, {"level_1": level_1_cover}, true)
						var cover_timer := get_tree().create_timer(1.4)
						cover_timer.timeout.connect(func() -> void:
							if not is_instance_valid(created_card) or not is_instance_valid(created_card.data):
								return
							# Переключение на обложку СООТВЕТСТВУЮЩЕГО уровня
							# (level_2/level_3 с откатом к более низкому уровню —
							# это делает _update_card_art).
							created_card.set_team_effect(deploy_team_id, {}, card_covers, true)
						)

				if is_enemy:
						var enemy_slot: Slot = null
						for slot_index in [4, 3, 5, 2, 6, 1, 7, 0, 8]:
							if slot_index < enemy_slots.size() and is_instance_valid(enemy_slots[slot_index]) and enemy_slots[slot_index].current_card == null:
								enemy_slot = enemy_slots[slot_index]
								break
						if enemy_slot == null:
							enemy_hand.append(card_data)
							_update_enemy_hand_ui()
							log_lbl.text = LocX.t("the_team_placed_the_enemy_special_card_into_the_enemy_hand") + LocX.t(card_data.title)
							created_card.free()
							return
						created_card.set_board_mode()
						created_card.mouse_filter = Control.MOUSE_FILTER_PASS
						enemy_slot.add_child(created_card)
						created_card.position = Vector2.ZERO
						created_card.scale = Vector2.ONE
						enemy_slot.current_card = created_card
						created_card.played_turn = turn
						created_card.play_card_sfx("play", "card_play")
						log_lbl.text = LocX.t("the_team_placed_the_enemy_special_card") + LocX.t(card_data.title)
				else:
						var player_slot: Slot = null
						for slot_index in [4, 3, 5, 2, 6, 1, 7, 0, 8]:
							if slot_index < player_slots.size() and is_instance_valid(player_slots[slot_index]) and player_slots[slot_index].current_card == null:
								player_slot = player_slots[slot_index]
								break
						if player_slot == null:
							created_card.is_enemy_card = false
							created_card.can_drag = true
							hand.add_card(created_card)
							log_lbl.text = LocX.t("the_team_sent_the_special_card_to_hand") + LocX.t(card_data.title)
							return
						created_card.top_level = false
						created_card.set_board_mode()
						created_card.is_on_board = true
						created_card.can_drag = true
						player_slot.add_child(created_card)
						created_card.position = Vector2.ZERO
						created_card.scale = Vector2.ONE
						player_slot.current_card = created_card
						created_card.played_turn = turn
						_on_card_placed(created_card, player_slot)
						_include_team_deployed_card_in_animation(created_card)
						return

				_refresh_teams_on_table()
				_update_lines_and_auras()
				_include_team_deployed_card_in_animation(created_card)

func _include_team_deployed_card_in_animation(deployed_card: Card) -> void:
				if not is_instance_valid(deployed_card) or not deployed_card.is_inside_tree():
						return

				# If the member cards have already started their team animation, replay the
				# same group with the summoned card included instead of animating it alone.
				var cards_to_animate: Array[Card] = []
				if _team_activation_animation_running:
						for state in _team_activation_states:
							var animated_card := state.get("card") as Card
							if is_instance_valid(animated_card) and not cards_to_animate.has(animated_card):
								cards_to_animate.append(animated_card)
				if not cards_to_animate.has(deployed_card):
						# v20c: особая карта встаёт в веере ПО СВОЕМУ ПОРЯДКОВОМУ НОМЕРУ,
						# сохранённому в редакторе команды (deploy_order_index). Номер «после
						# последнего» или отсутствует — карта добавляется в конец, как раньше.
						var deploy_order := _get_team_deploy_order_index(deployed_card)
						if deploy_order >= 0 and not cards_to_animate.is_empty():
							# Номер «после последнего» тоже разрешён — карта добавляется в конец.
							var deploy_insert_at := clampi(deploy_order, 0, cards_to_animate.size())
							if deploy_insert_at >= cards_to_animate.size():
								cards_to_animate.append(deployed_card)
							else:
								cards_to_animate.insert(deploy_insert_at, deployed_card)
						else:
							cards_to_animate.append(deployed_card)

				_play_team_activation_animation(cards_to_animate, _team_activation_last_title)

func _get_team_deploy_order_index(deployed_card: Card) -> int:
				# v20c: порядковый номер особой карты команды (0 — самая первая,
				# N — после последней; отсутствие/некорректное значение = в конце).
				if not is_instance_valid(deployed_card) or deployed_card.data == null:
						return -1
				var card_id := str(deployed_card.data.database_id)
				for team in _team_definitions:
						if not is_instance_valid(team):
							continue
						if str(team.get("player_deploy_card_id")) == card_id or str(team.get("enemy_deploy_card_id")) == card_id:
							# v23: у Resource.get() только один аргумент — значение по
							# умолчанию подставляем вручную (null = свойства нет).
							var order_value: Variant = team.get("deploy_order_index")
							return int(order_value) if order_value != null else -1
				return -1

func _play_team_activation_animation(cards: Array[Card], team_title: String = "") -> void:
				if cards.is_empty():
						return
				if _team_activation_animation_running:
						_finish_team_activation_animation()
				_team_activation_states.clear()
				# v80: карты команды из веера возвращаются на ТЕ ЖЕ слоты, которые
				# занимали, но СЛЕВА НАПРАВО В ПОРЯДКЕ КОМАНДЫ (порядок списка cards
				# = порядок member_card_ids из редактора, копии вместе). Набор занятых
				# слотов не меняется: слоты не сдвигаются и не пересортировываются,
				# карта, уже стоящая на своём слоте, остаётся на месте (двигаются
				# только карты, нарушающие порядок команды).
				var slot_assignment: Dictionary = {}
				var rearrange_groups: Array = []
				var rearrange_index: Dictionary = {}
				for card in cards:
						if not is_instance_valid(card) or not (card.get_parent() is Slot):
							continue
						var group_key := str(card.active_team_id) + ("::enemy" if card.is_enemy_card else "::player")
						if not rearrange_index.has(group_key):
							rearrange_index[group_key] = rearrange_groups.size()
							rearrange_groups.append({"is_enemy": card.is_enemy_card, "cards": [card]})
						else:
							var group_cards: Array = rearrange_groups[rearrange_index[group_key]]["cards"]
							group_cards.append(card)
				for group_value in rearrange_groups:
						var group_info: Dictionary = group_value
						var group_card_list: Array = group_info["cards"]
						if group_card_list.size() < 2:
							continue
						var side_slots: Array = enemy_slots if bool(group_info["is_enemy"]) else player_slots
						var sorted_slots: Array = []
						for group_card in group_card_list:
							sorted_slots.append((group_card as Card).get_parent())
						sorted_slots.sort_custom(func(a: Slot, b: Slot) -> bool:
								return side_slots.find(a) < side_slots.find(b)
						)
						for member_index in range(group_card_list.size()):
							var member_card := group_card_list[member_index] as Card
							var member_slot := sorted_slots[member_index] as Slot
							if member_card.get_parent() != member_slot:
								slot_assignment[member_card] = member_slot
				for card in cards:
						if not is_instance_valid(card) or not card.is_inside_tree():
							continue
						# Team activation must begin only once the card has settled into its real
						# board slot. A hand-click placement can otherwise still be tweening here.
						if card.get_parent() is Slot:
							var card_slot := card.get_parent() as Slot
							if card_slot.current_card == card:
								card.top_level = false
								card.position = Vector2.ZERO
						_team_activation_states.append({
							"card": card,
							"global_position": card.global_position,
							"center_position": Vector2.ZERO,
							"center_rotation": card.rotation,
							"scale": card.scale,
							"rotation": card.rotation,
							"pivot_offset": card.pivot_offset,
							"z_index": card.z_index,
							"z_as_relative": card.z_as_relative,
							"modulate": card.modulate,
							"assigned_slot": slot_assignment.get(card, null),
						})
				if _team_activation_states.is_empty():
						return

				_team_activation_animation_running = true
				# v20: помним имя команды — при довыборе особой карты баннер не теряет его.
				if not team_title.strip_edges().is_empty():
						_team_activation_last_title = team_title
				var viewport_center := get_global_rect().get_center()

				# --- Кнопка «Пропустить» ---------------------------------------------
				_team_activation_skip_button = Button.new()
				_team_activation_skip_button.name = "SkipTeamActivationAnimation"
				_team_activation_skip_button.text = LocX.t("skip")
				_team_activation_skip_button.custom_minimum_size = Vector2(136, 38)
				_team_activation_skip_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
				_team_activation_skip_button.offset_left = -154.0
				_team_activation_skip_button.offset_top = 18.0
				_team_activation_skip_button.offset_right = -18.0
				_team_activation_skip_button.offset_bottom = 56.0
				# v70: кнопка «Пропустить» — над затемнением и баннером активации.
				_team_activation_skip_button.z_index = 3300
				_apply_metallic_button_style(_team_activation_skip_button)
				_team_activation_skip_button.pressed.connect(_finish_team_activation_animation)
				add_child(_team_activation_skip_button)

				# --- ЗАТЕМНЕНИЕ СЦЕНЫ И БАННЕР КОМАНДЫ (v20) --------------------------
				_team_activation_dimmer = ColorRect.new()
				_team_activation_dimmer.name = "TeamActivationDimmer"
				_team_activation_dimmer.color = Color(0.02, 0.01, 0.05, 1.0)
				_team_activation_dimmer.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_team_activation_dimmer.z_as_relative = false
				# v70: затемнение активации команды выше панели команд (панель приглушается,
				# как и раньше — панели теперь на z 3000).
				_team_activation_dimmer.z_index = 3100
				_team_activation_dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				_team_activation_dimmer.modulate.a = 0.0
				add_child(_team_activation_dimmer)

				_team_activation_banner = Control.new()
				_team_activation_banner.name = "TeamActivationBanner"
				_team_activation_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_team_activation_banner.z_as_relative = false
				_team_activation_banner.z_index = 3200
				_team_activation_banner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				_team_activation_banner.pivot_offset = get_viewport_rect().size * 0.5
				_team_activation_banner.modulate.a = 0.0
				add_child(_team_activation_banner)
				var banner_box := VBoxContainer.new()
				banner_box.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
				banner_box.grow_horizontal = Control.GROW_DIRECTION_BOTH
				banner_box.grow_vertical = Control.GROW_DIRECTION_BOTH
				banner_box.add_theme_constant_override("separation", 6)
				banner_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
				# Баннер висит ВЫШЕ центра — над веером карт.
				banner_box.offset_top -= 190.0
				banner_box.offset_bottom -= 190.0
				_team_activation_banner.add_child(banner_box)
				var banner_caption := Label.new()
				banner_caption.text = LocX.t("team_activated")
				banner_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				banner_caption.add_theme_font_size_override("font_size", 22)
				banner_caption.add_theme_color_override("font_color", Color(0.88, 0.72, 0.38))
				banner_box.add_child(banner_caption)
				_team_activation_banner_label = Label.new()
				_team_activation_banner_label.text = _team_activation_last_title
				_team_activation_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				_team_activation_banner_label.add_theme_font_size_override("font_size", 34)
				_team_activation_banner_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.8))
				_team_activation_banner_label.add_theme_color_override("font_outline_color", Color(0.25, 0.16, 0.02, 0.9))
				_team_activation_banner_label.add_theme_constant_override("outline_size", 6)
				banner_box.add_child(_team_activation_banner_label)

				# --- Кольцо света под картами ------------------------------------------
				_team_activation_glow = Panel.new()
				_team_activation_glow.name = "TeamActivationGlow"
				_team_activation_glow.size = Vector2(116.0, 116.0)
				_team_activation_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_team_activation_glow.z_as_relative = false
				_team_activation_glow.z_index = 790
				var glow_style := StyleBoxFlat.new()
				glow_style.bg_color = Color(1.0, 0.82, 0.48, 0.12)
				glow_style.border_color = Color(1.0, 0.91, 0.70, 0.92)
				glow_style.set_border_width_all(3)
				glow_style.set_corner_radius_all(58)
				glow_style.shadow_color = Color(1.0, 0.76, 0.34, 0.28)
				glow_style.shadow_size = 18
				_team_activation_glow.add_theme_stylebox_override("panel", glow_style)
				add_child(_team_activation_glow)
				_team_activation_glow.position = (get_global_transform().affine_inverse() * viewport_center) - _team_activation_glow.size * 0.5
				_team_activation_glow.pivot_offset = _team_activation_glow.size * 0.5
				_team_activation_glow.scale = Vector2(0.5, 0.5)
				_team_activation_glow.modulate.a = 0.0

				for state in _team_activation_states:
						var animated_card: Card = state["card"]
						animated_card.pivot_offset = animated_card.size * 0.5
						animated_card.z_as_relative = false
						animated_card.z_index = 800
						# Keep cards fully opaque for the entire transformation. Restore the exact
						# original modulation after the animation is finished or skipped.
						var original_modulate: Color = state["modulate"]
						animated_card.modulate = Color(original_modulate.r, original_modulate.g, original_modulate.b, 1.0)

				# Порядок карт слева направо в веере — по порядку анимации (v20): состояния
				# уже сложены вызовителем в нужном порядке (порядок из редактора команд).

				# === ФАЗА A: затемнение, баннер и кольцо света появляются =====================
				_team_activation_animation_tween = create_tween()
				_team_activation_animation_tween.set_parallel(true)
				_team_activation_animation_tween.tween_property(_team_activation_dimmer, "modulate:a", 0.42, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				_team_activation_animation_tween.tween_property(_team_activation_banner, "modulate:a", 1.0, 0.26)
				_team_activation_animation_tween.tween_property(_team_activation_banner, "scale", Vector2.ONE, 0.34).from(Vector2(1.8, 1.8)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				_team_activation_animation_tween.tween_property(_team_activation_glow, "modulate:a", 1.0, 0.32)
				_team_activation_animation_tween.tween_property(_team_activation_glow, "scale", Vector2.ONE, 0.36).from(Vector2(0.5, 0.5)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

				# === ФАЗА B: карты ПОДНИМАЮТСЯ ВОЛНОЙ (лёгкий каскад) =========================
				_team_activation_animation_tween.chain().set_parallel(true)
				AudioManager.play_sfx("flank")
				for index in range(_team_activation_states.size()):
						var state: Dictionary = _team_activation_states[index]
						var animated_card: Card = state["card"]
						if not is_instance_valid(animated_card):
							continue
						var rise_delay := float(index) * 0.07
						_team_activation_animation_tween.tween_property(animated_card, "global_position", state["global_position"] + Vector2(0.0, -40.0), 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(rise_delay)
						_team_activation_animation_tween.tween_property(animated_card, "scale", state["scale"] * 1.12, 0.42).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_delay(rise_delay)

				# === ФАЗА C: карты съезжаются В ВЕЕР ПО ЦЕНТРУ (каскадом) =====================
				_team_activation_animation_tween.chain().set_parallel(true)
				var state_count := _team_activation_states.size()
				var first_card: Card = _team_activation_states[0]["card"]
				var card_width := first_card.size.x if is_instance_valid(first_card) else 200.0
				var max_group_width := get_viewport_rect().size.x * 0.82
				var spacing := card_width * 0.86
				if state_count > 1:
						spacing = minf(spacing, maxf(72.0, (max_group_width - card_width * 0.82) / float(state_count - 1)))
				var center_index := float(state_count - 1) * 0.5
				for index in range(state_count):
						var state: Dictionary = _team_activation_states[index]
						var animated_card: Card = state["card"]
						if not is_instance_valid(animated_card):
							continue
						var horizontal_offset := (float(index) - center_index) * spacing
						var vertical_offset := 6.0 if index % 2 == 1 else -6.0
						var target_position := viewport_center + Vector2(horizontal_offset, vertical_offset - 8.0) - animated_card.size * 0.5
						var fan_angle := deg_to_rad(clampf((float(index) - center_index) * 1.25, -4.0, 4.0))
						state["center_position"] = target_position
						state["center_rotation"] = float(state["rotation"]) + fan_angle
						var gather_delay := float(index) * 0.06
						_team_activation_animation_tween.tween_property(animated_card, "global_position", target_position, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(gather_delay)
						_team_activation_animation_tween.tween_property(animated_card, "scale", state["scale"] * 0.84, 0.55).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(gather_delay)
						_team_activation_animation_tween.tween_property(animated_card, "rotation", state["center_rotation"], 0.55).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(gather_delay)
				_team_activation_animation_tween.tween_property(_team_activation_glow, "scale", Vector2(1.14, 1.14), 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

				# === ФАЗА D: ЗАРЯД — короткая дрожь перед переворотом ========================
				for shake_step in range(2):
						_team_activation_animation_tween.chain().set_parallel(true)
						var shake_direction := 1.0 if shake_step % 2 == 0 else -1.0
						var shake_amount := 2.4 + float(shake_step) * 1.4
						for card_index in range(_team_activation_states.size()):
							var state: Dictionary = _team_activation_states[card_index]
							var animated_card: Card = state["card"]
							if not is_instance_valid(animated_card):
								continue
							var shake_origin: Vector2 = state["center_position"]
							var shake_rotation := float(state["center_rotation"])
							var shake_offset := Vector2(shake_direction * shake_amount, shake_direction * 1.1)
							_team_activation_animation_tween.tween_property(animated_card, "global_position", shake_origin + shake_offset, 0.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
							_team_activation_animation_tween.tween_property(animated_card, "rotation", shake_rotation + deg_to_rad(shake_direction * 1.2), 0.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
						_team_activation_animation_tween.chain().set_parallel(true)
						for state in _team_activation_states:
							var animated_card: Card = state["card"]
							if not is_instance_valid(animated_card):
								continue
							_team_activation_animation_tween.tween_property(animated_card, "global_position", state["center_position"], 0.055).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
							_team_activation_animation_tween.tween_property(animated_card, "rotation", state["center_rotation"], 0.055).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

				# === ФАЗА E: ПЕРЕВОРОТ АРТА + ВСПЫШКА =========================================
				_team_activation_animation_tween.chain().set_parallel(true)
				AudioManager.play_sfx("connection")
				for state in _team_activation_states:
						var animated_card: Card = state["card"]
						if not is_instance_valid(animated_card):
							continue
						var center_scale: Vector2 = state["scale"] * 0.84
						_team_activation_animation_tween.tween_property(animated_card, "scale:x", center_scale.x * 0.035, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
						_team_activation_animation_tween.tween_property(animated_card, "modulate", Color(1.0, 0.97, 0.86, 1.0), 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				_team_activation_animation_tween.chain().tween_callback(_show_team_activation_art)
				_team_activation_animation_tween.chain().set_parallel(true)
				for state in _team_activation_states:
						var animated_card: Card = state["card"]
						if not is_instance_valid(animated_card):
							continue
						var original_scale: Vector2 = state["scale"]
						var original_modulate: Color = state["modulate"]
						_team_activation_animation_tween.tween_property(animated_card, "scale:x", original_scale.x * 0.84, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
						_team_activation_animation_tween.tween_property(animated_card, "modulate", Color(original_modulate.r, original_modulate.g, original_modulate.b, 1.0), 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				# Вспышка: кольцо резко разгорается и тает.
				_team_activation_animation_tween.tween_property(_team_activation_glow, "scale", Vector2(1.55, 1.55), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				_team_activation_animation_tween.chain().tween_property(_team_activation_glow, "modulate:a", 0.15, 0.4)

				# === ФАЗА F: карты ВОЗВРАЩАЮТСЯ НА СЛОТЫ (каскадом), оформление уходит ========
				_team_activation_animation_tween.chain().set_parallel(true)
				for index in range(state_count):
						var state: Dictionary = _team_activation_states[index]
						var animated_card: Card = state["card"]
						if not is_instance_valid(animated_card):
							continue
						var return_delay := float(index) * 0.05
						# v80: карта летит назад на СВОЙ слот по порядку команды (слева
						# направо), а не на позицию, где стояла до веера.
						var return_target: Vector2 = state["global_position"]
						var return_slot: Slot = state.get("assigned_slot")
						if return_slot != null and is_instance_valid(return_slot):
							return_target = return_slot.global_position
						_team_activation_animation_tween.tween_property(animated_card, "global_position", return_target, 0.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(return_delay)
						_team_activation_animation_tween.tween_property(animated_card, "scale", state["scale"], 0.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT).set_delay(return_delay)
						_team_activation_animation_tween.tween_property(animated_card, "rotation", state["rotation"], 0.52).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT).set_delay(return_delay)
				_team_activation_animation_tween.tween_property(_team_activation_dimmer, "modulate:a", 0.0, 0.42)
				_team_activation_animation_tween.tween_property(_team_activation_banner, "modulate:a", 0.0, 0.4)
				_team_activation_animation_tween.tween_property(_team_activation_glow, "modulate:a", 0.0, 0.36)
				_team_activation_animation_tween.chain().tween_callback(_complete_team_activation_animation)

func _show_team_activation_art() -> void:
				for state in _team_activation_states:
						var animated_card: Card = state["card"]
						if is_instance_valid(animated_card):
							animated_card._update_card_art()

func _complete_team_activation_animation() -> void:
				_restore_team_activation_cards()
				_team_activation_animation_running = false
				_team_activation_animation_tween = null
				if is_instance_valid(_team_activation_skip_button):
						_team_activation_skip_button.queue_free()
				_team_activation_skip_button = null
				if is_instance_valid(_team_activation_glow):
						_team_activation_glow.queue_free()
				_team_activation_glow = null
				if is_instance_valid(_team_activation_dimmer):
						_team_activation_dimmer.queue_free()
				_team_activation_dimmer = null
				if is_instance_valid(_team_activation_banner):
						_team_activation_banner.queue_free()
				_team_activation_banner = null
				_team_activation_banner_label = null
				_team_activation_states.clear()

func _finish_team_activation_animation() -> void:
				if not _team_activation_animation_running:
						return
				if is_instance_valid(_team_activation_animation_tween):
						_team_activation_animation_tween.kill()
				_restore_team_activation_cards()
				_team_activation_animation_running = false
				_team_activation_animation_tween = null
				if is_instance_valid(_team_activation_skip_button):
						_team_activation_skip_button.queue_free()
				_team_activation_skip_button = null
				if is_instance_valid(_team_activation_glow):
						_team_activation_glow.queue_free()
				_team_activation_glow = null
				if is_instance_valid(_team_activation_dimmer):
						_team_activation_dimmer.queue_free()
				_team_activation_dimmer = null
				if is_instance_valid(_team_activation_banner):
						_team_activation_banner.queue_free()
				_team_activation_banner = null
				_team_activation_banner_label = null
				_team_activation_states.clear()

func _restore_team_activation_cards() -> void:
				var moved_any := false
				for state in _team_activation_states:
						var animated_card: Card = state.get("card") as Card
						if not is_instance_valid(animated_card):
							continue
						# v80: если карта переставляется по порядку команды — переносим её
						# в назначенный слот; иначе возвращаем на прежнюю позицию.
						var restore_slot: Slot = state.get("assigned_slot")
						if restore_slot != null and is_instance_valid(restore_slot) and animated_card.get_parent() != restore_slot:
							var old_slot := animated_card.get_parent() as Slot
							if old_slot != null and old_slot.current_card == animated_card:
								old_slot.current_card = null
							var previous_parent := animated_card.get_parent()
							if previous_parent != null:
								previous_parent.remove_child(animated_card)
							restore_slot.add_child(animated_card)
							restore_slot.current_card = animated_card
							moved_any = true
						else:
							animated_card.global_position = state["global_position"]
						animated_card.scale = state["scale"]
						animated_card.rotation = state["rotation"]
						animated_card.pivot_offset = state["pivot_offset"]
						animated_card.z_index = state["z_index"]
						animated_card.z_as_relative = state["z_as_relative"]
						animated_card.modulate = state["modulate"]
						# The true board-card position is the slot origin. Never leave a card
						# top-level after the animation has ended.
						if animated_card.get_parent() is Slot:
							var parent_slot := animated_card.get_parent() as Slot
							if parent_slot.current_card == animated_card:
								animated_card.top_level = false
								animated_card.position = Vector2.ZERO
						animated_card._update_card_art()
				# v80: карты могли сменить слоты — пересчитать линии и ауры.
				if moved_any:
						_update_lines_and_auras()

func _wait(seconds: float) -> void:
				var t = _anim_tween()
				t.tween_interval(seconds)
				await t.finished

func _show_run_round_banner(round_index: int) -> void:
				# v107: РАУНД ЗАБЕГА — крупная надпись с номером раунда в начале
				# КАЖДОГО боя забега (отзыв: «в начале каждого раунда забега
				# показывать текст с номером раунда»). Плавно проявляется, висит
				# пару секунд и гаснет; клики на бой не влияют.
				var layer := CanvasLayer.new()
				layer.layer = 950
				layer.name = "RunRoundBannerLayer"
				add_child(layer)
				var label := Label.new()
				label.text = LocX.t("casino_round_banner_d") % round_index
				# v137: БОСС-РАУНД (перед раундом с сейфом) — отдельная надпись.
				if bool(Global.casino_battle_meta.get("boss", false)):
					label.text += "  ·  " + LocX.t("casino_boss_round_banner")
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				label.add_theme_font_size_override("font_size", 72)
				label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.5))
				label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.06, 0.92))
				label.add_theme_constant_override("outline_size", 12)
				label.modulate.a = 0.0
				layer.add_child(label)
								# v110: ТИП БИТВЫ перед боем больше НЕ показывается (отзыв «перед
				# битвой не нужно писать, что это за битва»): состав врагов игрок
				# видит прямо на столе в начале боя.

				var tween := create_tween()
				tween.tween_property(label, "modulate:a", 1.0, 0.35)
				tween.tween_interval(1.5)
				tween.tween_property(label, "modulate:a", 0.0, 0.7)
				tween.tween_callback(layer.queue_free)

func _skip_animations() -> void:
				# v107: конец боя НЕ скипается: раньше ЛЮБОЙ клик (или Space/Enter)
				# во время анимации победы останавливал звук «win» и ускорял твены
				# ×1000 — анимация мгновенно исчезала («в забеге иногда нет
				# анимации победы»). _battle_over ставится ДО анимации победы,
				# поэтому эта проверка её защищает; в обычном бою всё как раньше.
				if _battle_over: return
				if not _busy: return
				AudioManager.stop_all_sfx()
				if is_instance_valid(_current_tween):
						_current_tween.set_speed_scale(1000.0)

func _process(_delta: float) -> void:
				_kill_mark_link_hint_tick()   # v182: гаснет и в занятом бою
				if _busy or _battle_over:
						return
				if is_instance_valid(pending_card) and is_instance_valid(pending_enemy_slot) and is_instance_valid(pending_enemy_slot.current_card):
						var pending_zone := pending_card._get_def_zone_at(pending_card.get_local_mouse_position(), false)
						var pending_zone_available := false
						match pending_zone:
							"top":
								pending_zone_available = pending_card.current_top > 0 and not pending_card.is_dirty_top and not pending_card.connections.has("top") and pending_card.stun_turns <= 0
							"front":
								pending_zone_available = pending_card.current_front > 0 and not pending_card.is_dirty_front and not pending_card.connections.has("front") and pending_card.stun_turns <= 0
							"back":
								pending_zone_available = pending_card.current_back > 0 and not pending_card.is_dirty_back and not pending_card.connections.has("back") and pending_card.stun_turns <= 0
						if pending_zone_available:
							var pending_action := "block"
							if pending_zone == "top" and pending_card.data.card_traits.has(CardData.CardTrait.HEAL_AS_FLANK) and pending_enemy_slot.current_card._is_global_mouse_over_enemy_hp():
								pending_action = "flank"
							var pending_drag_visual: Card = pending_card._active_drag_preview if is_instance_valid(pending_card._active_drag_preview) else null
							preview_interaction_forecast(pending_card, pending_enemy_slot.current_card, pending_zone, pending_action, pending_drag_visual)
						elif _interaction_forecast_key != "":
							_clear_interaction_forecast()
							_refresh_combat_forecast()
						return
				if is_instance_valid(pending_multi_def_card) and pending_multi_def_zone in ["top", "front", "back"]:
						var multi_mouse_pos := get_global_mouse_position()
						var multi_hovered: Card = null
						for slot in enemy_slots:
							if is_instance_valid(slot) and is_instance_valid(slot.current_card) and slot.current_card.get_global_rect().has_point(multi_mouse_pos):
								multi_hovered = slot.current_card
								break
						if is_instance_valid(multi_hovered):
							preview_interaction_forecast(pending_multi_def_card, multi_hovered, pending_multi_def_zone, "block")
						elif _interaction_forecast_key != "":
							_clear_interaction_forecast()
							_refresh_combat_forecast()
						return
				if not is_instance_valid(heal_source_card) or active_defense_zone == "":
						return
				var mouse_pos := get_global_mouse_position()
				var hovered: Card = null
				# v147: ДВА цикла вместо player_slots + enemy_slots — конкатенация
				# аллоцировала новый массив КАЖДЫЙ КАДР режима выбора цели.
				for slot_list in [player_slots, enemy_slots]:
						for slot in slot_list:
							if not is_instance_valid(slot) or not is_instance_valid(slot.current_card):
								continue
							var candidate: Card = slot.current_card
							if candidate.get_global_rect().has_point(mouse_pos):
								hovered = candidate
								break
							if is_instance_valid(hovered):
								break
				if not is_instance_valid(hovered) or hovered == heal_source_card:
						if _interaction_forecast_key != "":
							_clear_interaction_forecast()
							_refresh_combat_forecast()
						return

				var zone := active_defense_zone
				var action_type := ""
				if hovered.is_enemy_card:
						if zone == "top" and heal_source_card.is_dirty_top and heal_source_card.connections.is_empty():
							var can_top_vamp := hovered.current_attack > 0 and hovered.current_top > 0 and not hovered.is_dirty_top and not hovered.connections.has("top") and not hovered.is_healing_top_locked and not hovered.is_zone_being_healed("top") and heal_source_card._zone_can_be_healed("top") and not _has_active_flank(heal_source_card)
							if can_top_vamp:
								action_type = "top_vamp"
						elif zone == "top" and (hovered._is_global_mouse_over_flank_anchor() or hovered._is_global_mouse_over_enemy_hp()) and heal_source_card.data.card_traits.has(CardData.CardTrait.HEAL_AS_FLANK):
							var can_flank := heal_source_card.current_top > 0 and not heal_source_card.is_dirty_top and not heal_source_card.is_healing_top_locked and hovered.current_defense > 0 and not _has_active_flank(heal_source_card)
							if can_flank:
								action_type = "flank"
						else:
							action_type = "block"
				else:
						if zone == "top" and heal_source_card.is_dirty_top and heal_source_card.connections.is_empty():
							# Mutual top vampirism: the dirty source is restored together with
							# the ally, provided the ally has a clean, free upper defense.
							var can_mutual_top_vamp := hovered.current_attack > 0 and hovered.current_top > 0 and not hovered.is_dirty_top and not hovered.connections.has("top") and not hovered.is_healing_top_locked and not hovered.is_zone_being_healed("top") and hovered._zone_can_be_healed("top") and heal_source_card._zone_can_be_healed("top") and not _has_active_flank(heal_source_card)
							if can_mutual_top_vamp:
								action_type = "top_vamp"
						elif _interaction_forecast_key != "":
							_clear_interaction_forecast()
							_refresh_combat_forecast()
							return
						elif zone == "top":
							zone = hovered._get_def_zone_at(hovered.get_local_mouse_position(), false)
							var team_player := heal_source_card.data.card_traits.has(CardData.CardTrait.TEAM_PLAYER)
							var source_top_free := heal_source_card.current_top > 0 and not heal_source_card.is_dirty_top and not heal_source_card.connections.has("top") and not heal_source_card.is_healing_top_locked
							var source_can_heal := heal_source_card.current_attack > 0 and (heal_source_card.connections.is_empty() or team_player) and (not team_player or source_top_free) and not _has_active_heal(heal_source_card) and not _has_active_flank(heal_source_card)
							if source_can_heal and zone != "" and hovered._zone_can_be_healed(zone, team_player):
								action_type = "heal"
						elif zone in ["front", "back"]:
							action_type = "reverse_heal"
				if action_type != "":
						preview_interaction_forecast(heal_source_card, hovered, zone, action_type)
				elif _interaction_forecast_key != "":
						_clear_interaction_forecast()
						_refresh_combat_forecast()

func _input(event: InputEvent) -> void:
				# v28: вызов водяного щита по удержанию ПКМ УДАЛЁН. Щит теперь
				# работает по обычному клику: кнопка «ЩИТ» на панели боя запускает
				# режим выбора (клик по ней ещё раз — отмена), значок можно
				# перетащить прямо на защиту карты. Кнопка не исчезает после
				# использования — она постоянная и всегда включена.
				if _team_activation_animation_running:
						if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
							_finish_team_activation_animation()
							get_viewport().set_input_as_handled()
							return
						if event is InputEventKey and event.pressed and not event.echo:
							var animation_key := event as InputEventKey
							if animation_key.keycode in [KEY_SPACE, KEY_ESCAPE]:
								_finish_team_activation_animation()
								get_viewport().set_input_as_handled()
								return
				if event is InputEventKey:
						var key_event := event as InputEventKey
						if key_event.keycode == KEY_ALT or key_event.physical_keycode == KEY_ALT:
							if not key_event.echo and _alt_forecast_active != key_event.pressed:
								_alt_forecast_active = key_event.pressed
								_refresh_combat_forecast()
							get_viewport().set_input_as_handled()
							return
				if _busy and event is InputEventMouseButton and event.pressed:
						# v54: ГЛАВНАЯ ПРИЧИНА «диалог в бою не скипается мышью»:
						# _input() выполняется ДО обработки GUI, а на время
						# завершения хода (включая показ диалога) _busy = true —
						# этот обработчик проглатывал КАЖДЫЙ клик, и до окна
						# диалога (CanvasLayer 400) клик не доходил ВООБЩЕ.
						# Пока диалог активен — клик не глотаем: окно диалога
						# само листает реплику (gui_input на CanvasLayer 400).
						if _battle_dialogue_active:
							return
						_skip_animations()
						get_viewport().set_input_as_handled()

func _combat_value(key: String, fallback: float = 1.0) -> float:
				return Global.get_combat_balance(key, fallback) if is_instance_valid(Global) else fallback

const COMBAT_ANIMATION_SPEED_FACTOR: float = 0.78

func _scaled_attack_animation_time(duration: float, minimum: float = 0.015) -> float:
				return maxf(duration * COMBAT_ANIMATION_SPEED_FACTOR, minimum)

func _trait_max_attacks(cd: CardData) -> int:
				if cd.card_traits.has(CardData.CardTrait.PENTA_ATTACK): return maxi(1, roundi(_combat_value("penta_attack_hits", 5.0)))
				if cd.card_traits.has(CardData.CardTrait.TRIPLE_ATTACK): return maxi(1, roundi(_combat_value("triple_attack_hits", 3.0)))
				if cd.card_traits.has(CardData.CardTrait.DOUBLE_ATTACK): return maxi(1, roundi(_combat_value("double_attack_hits", 2.0)))
				return 1

func _has_raised_defense_connection(player_card: Card, enemy_idx: int) -> bool:
				if not is_instance_valid(player_card) or player_card.data == null:
						return false
				if not player_card.data.card_traits.has(CardData.CardTrait.RAISED_DEFENSE):
						return false
				if player_card.connections.size() != 1 or not player_card.connections.has("front"):
						return false
				if int(player_card.connections.get("front", -1)) != enemy_idx:
						return false
				var blockers := _get_blockers_for(enemy_idx)
				return blockers.size() == 1 and blockers[0] == player_card

func _get_blockers_for(e_idx: int) -> Array[Card]:
				var result: Array[Card] = []
				for p_slot in player_slots:
						var p: Card = p_slot.current_card
						if p == null: continue
						if p.stun_turns > 0: continue   # v196: застаненная карта игрока не нейтрализует врага (связи сняты станом)
						for zone_variant in p.connections.keys():
							if int(p.connections[zone_variant]) != e_idx:
								continue
							# An exhausted defense no longer blocks its assigned attacker. A
							# multi-defense card can still block through its other live zones.
							# v147: прямой доступ к полям вместо str() + p.get("current_"+zone):
							# это самый вызываемый хелпер боя (линии/ауры каждый кадр переноса,
							# проверки стана, прогнозы) — динамический get по собранной строке
							# медленнее прямого чтения в несколько раз.
							var current_zone_value := 0
							if zone_variant == "top":
								current_zone_value = p.current_top
							elif zone_variant == "front":
								current_zone_value = p.current_front
							elif zone_variant == "back":
								current_zone_value = p.current_back
							else:
								current_zone_value = int(p.get("current_" + str(zone_variant)))
							if current_zone_value > 0:
								result.append(p)
								break
				return result

func _bounded_cluster_center(preferred_idx: int, count: int, slot_count: int) -> int:
				if slot_count <= 0:
						return 0
				if count <= 1:
						return clampi(preferred_idx, 0, slot_count - 1)
				var left_span := floori(float(count - 1) / 2.0)
				var right_span := count - 1 - left_span
				var min_center := left_span
				var max_center := maxi(min_center, slot_count - 1 - right_span)
				return clampi(preferred_idx, min_center, max_center)

func _preferred_cluster_indices(center_idx: int, count: int) -> Array[int]:
				var result: Array[int] = []
				if count <= 0:
						return result
				center_idx = clampi(center_idx, 0, 8)
				var best_start := 0
				var best_score := 999999
				var best_center_priority := 999999
				for start_idx in range(0, 10 - count):
						if center_idx < start_idx or center_idx >= start_idx + count:
							continue
						var score := 0
						for slot_idx in range(start_idx, start_idx + count):
							score += absi(slot_idx - center_idx)
						var center_priority := absi(start_idx - center_idx)
						if score < best_score or (score == best_score and center_priority < best_center_priority):
							best_score = score
							best_center_priority = center_priority
							best_start = start_idx
				var remaining: Array[int] = []
				for slot_idx in range(best_start, best_start + count):
						if slot_idx != center_idx:
							remaining.append(slot_idx)
				remaining.sort_custom(func(a: int, b: int) -> bool:
						if absi(a - center_idx) == absi(b - center_idx):
							return a < b
						return absi(a - center_idx) < absi(b - center_idx)
				)
				result.append(center_idx)
				result.append_array(remaining)
				return result

func _rearrange_player_cards(ordered_cards: Array[Card], desired_indices: Array[int]) -> void:
				var was_busy := _busy
				if not was_busy:
						_busy = true
				var all_cards: Array[Card] = []
				var old_indices: Dictionary = {}
				for i in range(player_slots.size()):
						var existing: Card = player_slots[i].current_card
						if existing != null and not all_cards.has(existing):
							all_cards.append(existing)
							old_indices[existing] = i
				for card in ordered_cards:
						if is_instance_valid(card) and not all_cards.has(card):
							all_cards.append(card)
							old_indices[card] = -1
				if all_cards.is_empty():
						if not was_busy:
							_busy = false
						return

				var destinations: Dictionary = {}
				var used_slots: Dictionary = {}
				for i in range(mini(ordered_cards.size(), desired_indices.size())):
						var card: Card = ordered_cards[i]
						var destination := clampi(desired_indices[i], 0, 8)
						if is_instance_valid(card) and not used_slots.has(destination):
							destinations[card] = destination
							used_slots[destination] = true
				for card in all_cards:
						if destinations.has(card):
							continue
						var old_idx := int(old_indices.get(card, -1))
						if old_idx >= 0 and not used_slots.has(old_idx):
							destinations[card] = old_idx
							used_slots[old_idx] = true
				for card in all_cards:
						if destinations.has(card):
							continue
						var old_idx := int(old_indices.get(card, 4))
						var best_idx := -1
						var best_distance := 999999
						for candidate in range(9):
							if used_slots.has(candidate):
								continue
							var distance := absi(candidate - maxi(0, old_idx))
							if distance < best_distance:
								best_distance = distance
								best_idx = candidate
						if best_idx >= 0:
							destinations[card] = best_idx
							used_slots[best_idx] = true

				var start_positions: Dictionary = {}
				for card in all_cards:
						start_positions[card] = card.global_position
				for slot in player_slots:
						slot.current_card = null
				for card in all_cards:
						if card.get_parent() != self:
							if card.get_parent() is Slot and (card.get_parent() as Slot).current_card == card:
								(card.get_parent() as Slot).current_card = null
							if card.get_parent():
								card.get_parent().remove_child(card)
							add_child(card)
						card.top_level = false
						card.z_as_relative = false
						card.z_index = 1000
						card.global_position = start_positions[card]
						card.visible = true
						_restore_card_tint(card)

				if not destinations.is_empty():   # v137: пустой твин давал ошибку Tween no Tweeners
					var tween := _anim_tween()
					tween.set_parallel(true)
					for card in all_cards:
							if destinations.has(card):
								var destination_slot: Slot = player_slots[int(destinations[card])]
								tween.tween_property(card, "global_position", destination_slot.global_position, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
					await tween.finished
				for card in all_cards:
						if not destinations.has(card):
							continue
						var target_slot: Slot = player_slots[int(destinations[card])]
						if card.get_parent():
							card.get_parent().remove_child(card)
						target_slot.add_child(card)
						target_slot.current_card = card
						card.top_level = false
						card.z_as_relative = true
						card.z_index = 0
						card.position = Vector2.ZERO
						card.scale = Vector2.ONE
						card.rotation = 0.0
						card.is_dragging = false
						card.is_on_board = true
						_restore_card_tint(card)
						card.mouse_filter = Control.MOUSE_FILTER_STOP
						card.set_board_mode()
				if not was_busy:
						_busy = false

func _cluster_player_defenders_for_enemy(target_idx: int, newest_card: Card, allow_enemy_center_move: bool = true) -> void:
				var was_busy := _busy
				if not was_busy:
						_busy = true
				var blockers := _get_blockers_for(target_idx)
				# The card being connected may still be temporarily parented to Battle,
				# not to a player slot. Include it now so the whole group is laid out once.
				if is_instance_valid(newest_card) and newest_card.connections.values().has(target_idx) and not blockers.has(newest_card):
						blockers.append(newest_card)
				if blockers.is_empty():
						if not was_busy:
							_busy = false
						return

				# Remember a multi-defense card already anchored under this enemy. If the
				# enemy has to shift toward the middle to make room for more defenders, this
				# card must follow the enemy and remain the center of the player group.
				var anchored_multi_defender: Card = null
				for card in blockers:
						var card_slot := card.get_parent() as Slot
						if card.connections.size() > 1 and card_slot != null and player_slots.find(card_slot) == target_idx:
							anchored_multi_defender = card
							break

				# If a multi-attacker's defenders would spill past the edge of the row,
				# move the enemy first so it can stay above the center of their group.
				if allow_enemy_center_move and blockers.size() > 1:
						var bounded_center := _bounded_cluster_center(target_idx, blockers.size(), enemy_slots.size())
						if bounded_center != target_idx:
							var enemy_to_move: Card = enemy_slots[target_idx].current_card
							if enemy_to_move != null:
								await _rearrange_enemy_cards([enemy_to_move], [bounded_center], [newest_card], {}, true)
								target_idx = bounded_center
								blockers = _get_blockers_for(target_idx)
								if is_instance_valid(newest_card) and newest_card.connections.values().has(target_idx) and not blockers.has(newest_card):
									blockers.append(newest_card)

				if blockers.is_empty():
						if not was_busy:
							_busy = false
						return
				if blockers.size() == 1:
						var only_blocker: Card = blockers[0]
						var only_slot := only_blocker.get_parent() as Slot
						if only_slot == null or player_slots.find(only_slot) != target_idx:
							await _rearrange_player_cards([only_blocker], [target_idx])
						if not was_busy:
							_busy = false
						return

				var priority_card: Card = anchored_multi_defender if blockers.has(anchored_multi_defender) else null
				# A multi-defense card is the anchor below the center of its enemy cluster.
				# Preserve it there even when another defender is already occupying the slot
				# while this card is temporarily lifted for a new connection.
				if priority_card == null:
						# A defender linked to several enemies is the central player anchor for
						# its multi-defense group, even if it needs to be moved to this column.
						for card in blockers:
							if card.connections.size() <= 1:
								continue
							if priority_card == null or card.connections.size() > priority_card.connections.size() or (card.connections.size() == priority_card.connections.size() and card.get_instance_id() < priority_card.get_instance_id()):
								priority_card = card
				if priority_card == null and is_instance_valid(newest_card) and blockers.has(newest_card) and newest_card.connections.size() > 1:
						priority_card = newest_card
				if priority_card == null:
						for card in blockers:
							var slot := card.get_parent() as Slot
							if slot != null and player_slots.find(slot) == target_idx:
								priority_card = card
								break
				if priority_card == null and blockers.has(newest_card):
						priority_card = newest_card
				if priority_card == null:
						priority_card = blockers[0]

				var ordered: Array[Card] = [priority_card]
				var others: Array[Card] = []
				for card in blockers:
						if card != priority_card:
							others.append(card)
				others.sort_custom(func(a: Card, b: Card) -> bool:
						var sa := a.get_parent() as Slot
						var sb := b.get_parent() as Slot
						var ia := player_slots.find(sa) if sa else 99
						var ib := player_slots.find(sb) if sb else 99
						if absi(ia - target_idx) == absi(ib - target_idx):
							return a.get_instance_id() < b.get_instance_id()
						return absi(ia - target_idx) < absi(ib - target_idx)
				)
				ordered.append_array(others)
				var indices := _preferred_cluster_indices(target_idx, ordered.size())
				await _rearrange_player_cards(ordered, indices)
				if not was_busy:
						_busy = false

# v114: МУЛЬТИБЛОК — карта с перком танка держит ДВЕ связи защиты (как BLOCK_2).
func _is_multi_def_card(card: Card) -> bool:
				return is_instance_valid(card) and card.data != null and (card.data.card_traits.has(CardData.CardTrait.BLOCK_2) or card.data.card_traits.has(CardData.CardTrait.BLOCK_3) or _casino_card_perk(card, "multiblock"))

func _is_multi_def_active_for_target(card: Card, target_idx: int) -> bool:
				if not _is_multi_def_card(card) or card.connections.size() < 2:
						return false
				for existing_target in card.connections.values():
						if int(existing_target) != target_idx:
							return false
				return true

# v94: strict=true — «есть ХОТЬ одна связь» (для запрета фланга и отмен);
# по умолчанию — «связей уже предельное количество»: карта с МУЛЬТИЛЕЧЕНИЕМ
# лечит ДВАЖДЫ за ход (две активные связи лечения).
func _has_active_heal(card: Card, strict: bool = false) -> bool:
				var heal_count := 0
				for conn in heal_connections:
						if conn["source"] == card: heal_count += 1
				if heal_count == 0: return false
				if strict: return true
				# v141: МУЛЬТИЛЕЧЕНИЕ — СЧЁТ источников (магазин+перк): связей лечения 1+N.
				var multiheal_extra := _casino_multiheal_count(card)
				if multiheal_extra > 0:
					return heal_count >= 1 + multiheal_extra
				return true

# A pair of cards may heal each other when the first heal targets a side
# defense. The reciprocal heal may target front/back, but never the top zone.
func _has_reciprocal_non_top_heal(source: Card, target: Card) -> bool:
				if not is_instance_valid(source) or not is_instance_valid(target):
						return false
				for connection in heal_connections:
						if connection.get("is_reverse", false):
							continue
						if connection.get("source") == target and connection.get("target") == source and str(connection.get("type", "")) in ["front", "back"]:
							return true
				return false

func _reset_overheal_for_new_round() -> void:
				# v141: новый раунд — история целей контратак сбрасывается (перки «ФОКУС»/«ВЕЕР»).
				_counter_targets_round.clear()
				for slot in player_slots + enemy_slots:
						if not is_instance_valid(slot) or not is_instance_valid(slot.current_card):
							continue
						var card: Card = slot.current_card
						var changed := card.is_overhealed
						card.is_overhealed = false
						if card.data != null:
							var capped_top := mini(card.current_top, maxi(0, card.data.def_top))
							var capped_front := mini(card.current_front, maxi(0, card.data.def_front))
							var capped_back := mini(card.current_back, maxi(0, card.data.def_back))
							changed = changed or capped_top != card.current_top or capped_front != card.current_front or capped_back != card.current_back
							card.current_top = capped_top
							card.current_front = capped_front
							card.current_back = capped_back
						if changed:
							card.update_stats()

func _has_active_flank(card: Card) -> bool:
				for connection in flank_connections:
						if connection.get("source") == card:
							return true
				return false

func _cancel_heals_for_source(card: Card) -> void:
				for i in range(heal_connections.size() - 1, -1, -1):
						var c = heal_connections[i]
						var should_cancel = false
						if c.get("is_reverse", false):
							if c["target"] == card: should_cancel = true
						else:
							if c["source"] == card: should_cancel = true
						if should_cancel:
							var src = c["source"]
							var tgt = c["target"]
							heal_connections.remove_at(i)
							if is_instance_valid(src):
								src.is_healing_top_locked = false
								src.update_stats()
							if is_instance_valid(tgt):
								tgt.update_stats()
				_refresh_tongue_icons()

func _clear_source_heals(source: Card) -> void:
				for i in range(heal_connections.size() - 1, -1, -1):
						var c = heal_connections[i]
						if c["source"] == source:
							var tgt = c["target"]
							heal_connections.remove_at(i)
							if is_instance_valid(source):
								source.is_healing_top_locked = false
								source.update_stats()
							if is_instance_valid(tgt):
								tgt.update_stats()
				_refresh_tongue_icons()

func _remove_flank_connections_for_card(card: Card) -> void:
				var changed := false
				for i in range(flank_connections.size() - 1, -1, -1):
						var connection: Dictionary = flank_connections[i]
						if connection.get("source") == card or connection.get("target") == card:
							flank_connections.remove_at(i)
							changed = true
				if changed and is_inside_tree():
						_refresh_tongue_icons()
						_update_lines_and_auras()

func _create_flank_attack(source: Card, target: Card) -> bool:
				if _busy or _battle_over:
						return false
				if not is_instance_valid(source) or not is_instance_valid(target):
						return false
				if not source.is_on_board or not (source.get_parent() is Slot):
						log_lbl.text = LocX.t("flank_attack_is_only_possible_with_a_card_on_the_field")
						return false
				if not target.is_enemy_card or target.current_defense <= 0 or not (target.get_parent() is Slot):
						log_lbl.text = LocX.t("choose_a_living_enemy_and_click_the_card_edge_under_the_hp")
						return false
				# v31: лечение — стандартная способность ВСЕХ карт игрока; перк нужен
				# только картам противника.
				if not source.data.card_traits.has(CardData.CardTrait.HEAL_AS_FLANK):
						log_lbl.text = LocX.t("battle_log_no_flank_trait")
						return false
				var source_slot := source.get_parent() as Slot
				var target_slot := target.get_parent() as Slot
				if source_slot == null or source_slot.is_enemy_slot or target_slot == null or not target_slot.is_enemy_slot:
						log_lbl.text = LocX.t("a_flank_attack_links_your_card_with_an_enemy_card")
						return false
				# v94: ПРОВОКАЦИЯ — авто-связь не мешает фланговой атаке.
				if bool(source.auto_locked.get("top", false)) and not _casino_card_perk(source, "provocation"):
						log_lbl.text = LocX.t("an_automatic_link_cannot_be_replaced_by_a_flank_attack")
						return false
				if source.current_top <= 0 or source.is_dirty_top or source.is_healing_top_locked:
						log_lbl.text = LocX.t("a_flank_attack_requires_an_available_top_defense")
						return false
				for connection in flank_connections:
						if connection.get("target") == target:
							log_lbl.text = LocX.t("battle_log_flank_exists")
							return false
				# У одной атакующей карты только одна активная фланговая связь.
				for i in range(flank_connections.size() - 1, -1, -1):
						if flank_connections[i].get("source") == source:
							flank_connections.remove_at(i)
				# Снимаем прежнее лечение/вампиризм этой карты, но фланг не заносим
				# в обычные connections и не используем как нейтрализацию.
				_cancel_heals_for_source(source)
				# Верхняя защита используется как источник фланга, но это не обычная связь.
				source.connections.erase("top")
				source.auto_locked.erase("top")
				source.update_defense_label()
				flank_connections.append({"source": source, "target": target, "type": "flank"})
				source.play_card_sfx("connection", "connection")
				target.play_card_sfx("connection", "connection")
				_refresh_tongue_icons()
				_update_lines_and_auras()
				log_lbl.text = LocX.t("flank_attack_established")
				return true


func _get_defense_modifiers(card: Card) -> Dictionary:
	# v190: обёртка — правило описано один раз в BattleRules.defense_modifiers (без обращения к Card).
	return BattleRulesScript.defense_modifiers(card.connections, _combat_balance())

func _get_pooled_line() -> Line2D:
				var line: Line2D
				if _line_pool.is_empty():
						line = Line2D.new()
						add_child(line)
				else:
						line = _line_pool.pop_back()

				line.move_to_front()
				line.clear_points()
				line.show()
				return line

func _clear_visuals() -> void:
				# Прячем линии и сохраняем их для следующего обновления вместо queue_free().
				for line in lines:
						if is_instance_valid(line):
							line.clear_points()
							line.hide()
							_line_pool.append(line)
				lines.clear()

				for line in heal_lines:
						if is_instance_valid(line):
							line.clear_points()
							line.hide()
							_line_pool.append(line)
				heal_lines.clear()

				for s in player_slots:
						if s.current_card: s.current_card.remove_aura()
				for s in enemy_slots:
						if s.current_card: s.current_card.remove_aura()

func _count_capacity(target_idx: int) -> int:
				return _get_blockers_for(target_idx).size()

func _max_conns(card: Card) -> int:
				var m := 1
				if card.data.card_traits.has(CardData.CardTrait.BLOCK_3):
						m = maxi(1, roundi(_combat_value("block_3_connections", 3.0)))
				elif card.data.card_traits.has(CardData.CardTrait.BLOCK_2):
						m = maxi(1, roundi(_combat_value("block_2_connections", 2.0)))
				elif _casino_card_perk(card, "multiblock"):
						# v114: МУЛЬТИБЛОК — перк танка: две связи защиты.
						m = maxi(1, roundi(_combat_value("block_2_connections", 2.0)))
				if card.data.card_traits.has(CardData.CardTrait.STAN_ALL):
						m = maxi(m, maxi(1, roundi(_combat_value("stan_all_connections", 3.0))))
				# v141: перк танка «СВЯЗКА» — +N связей мультиблока (несколько зон на
				# одного врага: перенос за верхнюю/переднюю/заднюю защиту ставит отдельные связи).
				var multi_link_extra := roundi(_casino_card_number(card, "multi_link"))
				if multi_link_extra > 0:
					m = maxi(m, 2 + multi_link_extra)
				return m

# Проверяет всю итоговую двустороннюю схему связей с учётом новой связи,
# не изменяя текущие соединения. Каждая карта игрока ограничена числом своих
# защитных зон, каждая карта противника — лимитом мультиатаки.
func _connection_graph_is_valid(extra_player: Card = null, extra_enemy_idx: int = -1, extra_zone: String = "") -> bool:
				var player_cards: Array[Card] = []
				for player_slot in player_slots:
						var player_card: Card = player_slot.current_card
						if player_card != null and not player_cards.has(player_card):
							player_cards.append(player_card)
				if is_instance_valid(extra_player) and not player_cards.has(extra_player):
						player_cards.append(extra_player)

				var defenders_by_enemy: Dictionary = {}
				for player_card in player_cards:
						var proposed_connections: Dictionary = player_card.connections.duplicate()
						if player_card == extra_player and extra_zone != "":
							if proposed_connections.has(extra_zone):
								return false
							proposed_connections[extra_zone] = extra_enemy_idx
						if proposed_connections.size() > _max_conns(player_card):
							return false
						# Мультизащита позволяет карте иметь несколько связей, но один
						# атакующий враг может быть связан только с одной её защитной зоной.
						# Его DOUBLE/TRIPLE/PENTA_ATTACK при этом по-прежнему наносит все
						# свои удары в эту единственную выбранную защиту.
						if _is_multi_def_card(player_card):
							var targets_used_by_multi_def: Dictionary = {}
							for linked_zone in proposed_connections.keys():
								var linked_enemy_idx := int(proposed_connections[linked_zone])
								if targets_used_by_multi_def.has(linked_enemy_idx):
									return false
								targets_used_by_multi_def[linked_enemy_idx] = true
						for zone in proposed_connections.keys():
							var enemy_idx := int(proposed_connections[zone])
							if enemy_idx < 0 or enemy_idx >= enemy_slots.size():
								return false
							if not defenders_by_enemy.has(enemy_idx):
								defenders_by_enemy[enemy_idx] = []
							var defenders: Array = defenders_by_enemy[enemy_idx]
							if not defenders.has(player_card):
								defenders.append(player_card)
								defenders_by_enemy[enemy_idx] = defenders

				for enemy_idx_variant in defenders_by_enemy.keys():
						var enemy_idx := int(enemy_idx_variant)
						var enemy_card: Card = enemy_slots[enemy_idx].current_card
						if enemy_card == null:
							return false
						var defenders: Array = defenders_by_enemy[enemy_idx]
						if defenders.size() > _trait_max_attacks(enemy_card.data):
							return false
				return true

# Возвращает все карты игрока, участвующие в графе связей.
# Дополнительная карта нужна для сценария, когда её ещё не вернули в слот.
func _get_connection_player_cards(extra_card: Card = null) -> Array[Card]:
				var result: Array[Card] = []
				for player_slot in player_slots:
						var player_card: Card = player_slot.current_card
						if player_card != null and is_instance_valid(player_card) and not result.has(player_card):
							result.append(player_card)
				if is_instance_valid(extra_card) and not result.has(extra_card):
						result.append(extra_card)
				return result


# Уникальные цели одной карты. Повторное использование двух зон на одного
# врага не считается двумя разными целями для правила мультиатаки/мультизащиты.
func _get_connection_enemy_neighbors(player_card: Card, manual_only: bool = false) -> Array[int]:
				var result: Array[int] = []
				if not is_instance_valid(player_card):
						return result
				for zone_variant in player_card.connections.keys():
						var zone := str(zone_variant)
						if manual_only and bool(player_card.auto_locked.get(zone, false)):
							continue
						var enemy_idx := int(player_card.connections[zone_variant])
						if enemy_idx >= 0 and enemy_idx < enemy_slots.size() and not result.has(enemy_idx):
							result.append(enemy_idx)
				return result


# Уникальные защитники конкретного врага.
func _get_connection_defenders(enemy_idx: int, cards: Array[Card], manual_only: bool = false) -> Array[Card]:
				var result: Array[Card] = []
				for player_card in cards:
						if not is_instance_valid(player_card):
							continue
						for zone_variant in player_card.connections.keys():
							var zone := str(zone_variant)
							if manual_only and bool(player_card.auto_locked.get(zone, false)):
								continue
							if int(player_card.connections[zone_variant]) == enemy_idx:
								if not result.has(player_card):
									result.append(player_card)
								break
				return result


# Считает расстояния внутри компоненты двудольного графа связей:
# карта игрока -> враг -> карта игрока. Авто-связи учитываются как мосты,
# но ниже они не попадают под удаление и не создают обычный конфликт ветвей.
func _get_connection_graph_distances(start_player: Card, cards: Array[Card]) -> Dictionary:
				var player_distances: Dictionary = {}
				var enemy_distances: Dictionary = {}
				if not is_instance_valid(start_player):
						return {"players": player_distances, "enemies": enemy_distances}
				player_distances[start_player] = 0

				var max_iterations := cards.size() * 4 + enemy_slots.size() * 2 + 10
				for iteration in range(max_iterations):
						var changed := false
						for player_card in cards:
							if not player_distances.has(player_card):
								continue
							var next_distance := int(player_distances[player_card]) + 1
							for enemy_idx in _get_connection_enemy_neighbors(player_card, false):
								if not enemy_distances.has(enemy_idx) or next_distance < int(enemy_distances[enemy_idx]):
									enemy_distances[enemy_idx] = next_distance
									changed = true

						for player_card in cards:
							for enemy_idx in _get_connection_enemy_neighbors(player_card, false):
								if not enemy_distances.has(enemy_idx):
									continue
								var candidate_distance := int(enemy_distances[enemy_idx]) + 1
								if not player_distances.has(player_card) or candidate_distance < int(player_distances[player_card]):
									player_distances[player_card] = candidate_distance
									changed = true
						if not changed:
							break

				return {"players": player_distances, "enemies": enemy_distances}


# Удаляет только обычные связи одной карты с указанным врагом.
# Авто-связи (auto_locked) намеренно остаются нетронутыми.
func _remove_manual_connection_to_enemy(player_card: Card, enemy_idx: int) -> bool:
				if not is_instance_valid(player_card):
						return false
				var zones_to_remove: Array[String] = []
				for zone_variant in player_card.connections.keys():
						var zone := str(zone_variant)
						if int(player_card.connections[zone_variant]) != enemy_idx:
							continue
						if bool(player_card.auto_locked.get(zone, false)):
							continue
						zones_to_remove.append(zone)
				for zone in zones_to_remove:
						player_card.connections.erase(zone)
				return not zones_to_remove.is_empty()


# Если внутри одной компоненты одновременно возникли ветви с обеих сторон,
# последняя ручная связь задаёт приоритет. Приоритет ветви игрока убирает
# лишних защитников с ветвящихся врагов; приоритет ветви врага убирает
# лишние цели у ветвящихся карт игрока.
func _resolve_manual_connection_conflicts(start_player: Card, cards: Array[Card], player_side_has_priority: bool) -> void:
				var max_iterations := cards.size() * 3 + enemy_slots.size() + 5
				for iteration in range(max_iterations):
						var distances := _get_connection_graph_distances(start_player, cards)
						var player_distances: Dictionary = distances["players"]
						var enemy_distances: Dictionary = distances["enemies"]
						var branching_players: Array[Card] = []
						var branching_enemies: Array[int] = []

						for player_variant in player_distances.keys():
							var player_card: Card = player_variant
							if _get_connection_enemy_neighbors(player_card, true).size() > 1:
								branching_players.append(player_card)
						for enemy_variant in enemy_distances.keys():
							var enemy_idx := int(enemy_variant)
							if _get_connection_defenders(enemy_idx, cards, true).size() > 1:
								branching_enemies.append(enemy_idx)

						if branching_players.is_empty() or branching_enemies.is_empty():
							return

						var changed := false
						if player_side_has_priority:
							# Оставляем у каждого ветвящегося врага защитника, который ближе
							# всего к карте, создавшей последнюю связь.
							for enemy_idx in branching_enemies:
								var defenders := _get_connection_defenders(enemy_idx, cards, true)
								if defenders.size() <= 1:
									continue
								var keeper: Card = defenders[0]
								var keeper_distance := int(player_distances.get(keeper, 1000000))
								for defender in defenders:
									var distance := int(player_distances.get(defender, 1000000))
									if distance < keeper_distance:
										keeper = defender
										keeper_distance = distance
								for defender in defenders:
									if defender != keeper:
										changed = _remove_manual_connection_to_enemy(defender, enemy_idx) or changed
								if changed:
									break
						else:
							# Оставляем у каждой ветвящейся карты цель, которая ближе всего
							# к врагу, получившему последнюю связь.
							for player_card in branching_players:
								var neighbors := _get_connection_enemy_neighbors(player_card, true)
								if neighbors.size() <= 1:
									continue
								var keeper_enemy_idx := neighbors[0]
								var keeper_distance := int(enemy_distances.get(keeper_enemy_idx, 1000000))
								for enemy_idx in neighbors:
									var distance := int(enemy_distances.get(enemy_idx, 1000000))
									if distance < keeper_distance:
										keeper_enemy_idx = enemy_idx
										keeper_distance = distance
								for enemy_idx in neighbors:
									if enemy_idx != keeper_enemy_idx:
										changed = _remove_manual_connection_to_enemy(player_card, enemy_idx) or changed
								if changed:
									break

						if not changed:
							return


# Новая ручная связь применяется транзакционно. Сначала делается пробная
# перестройка графа; если ограничения не соблюдаются, старые связи полностью
# восстанавливаются. commit=false используется для проверки перед анимацией.
func _has_auto_connection_to_enemy(source: Card, target_enemy_idx: int) -> bool:
				if not is_instance_valid(source):
						return false
				# v94: ПРОВОКАЦИЯ — карта может связываться с ЛЮБОЙ целью, даже с
				# авто-целью: авто-связь больше не блокирует замену/новую связь.
				if _casino_card_perk(source, "provocation"):
						return false
				for zone_variant in source.connections.keys():
						var zone := str(zone_variant)
						if int(source.connections[zone_variant]) == target_enemy_idx and bool(source.auto_locked.get(zone, false)):
							return true
				return false


func _can_replace_manual_connection_to_enemy(source: Card, target_enemy_idx: int) -> bool:
				if not is_instance_valid(source) or target_enemy_idx < 0 or target_enemy_idx >= enemy_slots.size():
						return false
				if enemy_slots[target_enemy_idx].current_card == null or not source.has_clean_defense():
						return false
				# v94: фланг по-прежнему запрещён при ЛЮБОЙ активной связи лечения.
				if _has_active_heal(source, true) or _has_auto_connection_to_enemy(source, target_enemy_idx):
						return false

				for zone_variant in source.connections.keys():
						if int(source.connections[zone_variant]) == target_enemy_idx:
							return true
				return false


func _apply_manual_connection(source: Card, target_enemy_idx: int, zone: String, commit: bool) -> bool:
				if not is_instance_valid(source) or target_enemy_idx < 0 or target_enemy_idx >= enemy_slots.size():
						return false
				if enemy_slots[target_enemy_idx].current_card == null or source.connections.has(zone):
						return false
				# A manual action must never create a second link around an auto-target
				# connection to the same enemy.
				if _has_auto_connection_to_enemy(source, target_enemy_idx):
						return false

				var cards := _get_connection_player_cards(source)
				var saved_connections: Dictionary = {}
				for player_card in cards:
						saved_connections[player_card] = player_card.connections.duplicate(true)

				# If this card already has a manual edge to this same enemy, moving the
				# connection to another free defense replaces the old edge instead of
				# creating a duplicate link to the same target. Auto-target edges are kept.
				if _can_replace_manual_connection_to_enemy(source, target_enemy_idx):
						_remove_manual_connection_to_enemy(source, target_enemy_idx)

				var source_had_connections := not _get_connection_enemy_neighbors(source, false).is_empty()
				var target_had_defenders := not _get_connection_defenders(target_enemy_idx, cards, false).is_empty()
				source.connections[zone] = target_enemy_idx
				# Если исходная карта уже имела другие связи, приоритет у мультизащиты.
				# Иначе, если враг уже был защищён, приоритет у его мультиатаки.
				var player_side_priority := source_had_connections or not target_had_defenders
				_resolve_manual_connection_conflicts(source, cards, player_side_priority)

				# Лимит мультиатаки также соблюдается по принципу последней связи:
				# новая связь сохраняется, старые обычные защитники при необходимости
				# снимаются с этого врага. Защищённые авто-связи не удаляются.
				var distances := _get_connection_graph_distances(source, cards)
				var player_distances: Dictionary = distances["players"]
				var enemy_distances: Dictionary = distances["enemies"]
				for enemy_variant in enemy_distances.keys():
						var enemy_idx := int(enemy_variant)
						var enemy_card: Card = enemy_slots[enemy_idx].current_card
						if enemy_card == null:
							continue
						var defenders := _get_connection_defenders(enemy_idx, cards, false)
						var attack_limit := _trait_max_attacks(enemy_card.data)
						while defenders.size() > attack_limit:
							var removable: Array[Card] = []
							for defender in defenders:
								# Не снимаем связь, только что созданную этой картой.
								if defender == source:
									continue
								var has_manual_edge := false
								for zone_variant in defender.connections.keys():
									var edge_zone := str(zone_variant)
									if int(defender.connections[zone_variant]) == enemy_idx and not bool(defender.auto_locked.get(edge_zone, false)):
										has_manual_edge = true
										break
								if has_manual_edge:
									removable.append(defender)
							if removable.is_empty():
								break
							var remove_card: Card = removable[0]
							var remove_distance := int(player_distances.get(remove_card, -1))
							for candidate in removable:
								var candidate_distance := int(player_distances.get(candidate, -1))
								if candidate_distance > remove_distance:
									remove_card = candidate
									remove_distance = candidate_distance
							_remove_manual_connection_to_enemy(remove_card, enemy_idx)
							defenders = _get_connection_defenders(enemy_idx, cards, false)

				var valid := _connection_graph_is_valid(source)
				if not valid or not commit:
						for player_card in cards:
							if not is_instance_valid(player_card):
								continue
							player_card.connections = saved_connections[player_card].duplicate(true)
							player_card.update_defense_label()
						return valid

				for player_card in cards:
						if is_instance_valid(player_card):
							player_card.update_defense_label()
				_update_lines_and_auras()
				_update_global_stan_button()
				return true


func _cancel_multi_def() -> void:
				pending_multi_def_card = null
				pending_multi_def_target = null
				pending_multi_def_zone = ""


func _card_stat_center(card: Card, stat: String) -> Vector2:
				if not is_instance_valid(card):
						return Vector2.ZERO
				var label: Label = null
				match stat:
						"top": label = card.def_top_lbl
						"front": label = card.def_front_lbl
						"back": label = card.def_back_lbl
						"hp": label = card.def_hp_lbl
						"attack": label = card.atk_label
				if is_instance_valid(label):
						# v125: центр значка — через глобальный ПРЕОБРАЗОВАТЕЛЬ: у повёрнутой
						# (лежащей) карты Control.global_position — это УГОЛ прям., а не центр;
						# старая формула уводила точку удара/цифру урона в сторону.
						return label.get_global_transform() * (label.size * 0.5)
				return card.get_global_transform() * (card.size * 0.5)

# v122: плавающий ТЕКСТОВЫЙ статус над картой (объявление автопризыва и др.)
# — как цифра урона, но с произвольным текстом и цветом.
func _spawn_status_text(world_pos: Vector2, text_value: String, tint: Color) -> void:
				if text_value.is_empty():
						return
				var lbl := Label.new()
				lbl.text = text_value
				lbl.add_theme_font_size_override("font_size", 22)
				lbl.add_theme_color_override("font_color", tint)
				lbl.add_theme_color_override("font_outline_color", Color(0.015, 0.015, 0.02))
				lbl.add_theme_constant_override("outline_size", 5)
				var stat_font: Font = Loc.get_custom_font("ITC-Eras.otf")
				if stat_font != null:
						lbl.add_theme_font_override("font", stat_font)
				lbl.z_index = 2000
				lbl.position = world_pos - Vector2(120, 22)
				lbl.size = Vector2(240, 44)
				lbl.pivot_offset = lbl.size * 0.5
				lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				add_child(lbl)
				var tw := create_tween()
				tw.set_parallel(true)
				tw.tween_property(lbl, "position", lbl.position + Vector2(0, -62), 0.82).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				tw.tween_property(lbl, "modulate:a", 0.0, 0.82).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				tw.chain().tween_callback(lbl.queue_free)

func _spawn_dmg_text(world_pos: Vector2, amount: int, is_heal: bool = false, is_crit: bool = false) -> void:
				if amount <= 0:
						return
				var lbl := Label.new()
				lbl.text = ("+" if is_heal else "-") + str(amount)
				# v110: цифра урона РАСТЁТ с уроном — тяжёлые удары крупнее.
				var dmg_font_size := 29 if is_crit else 25
				if not is_heal and amount >= 60:
						dmg_font_size = 37
				elif not is_heal and amount >= 30:
						dmg_font_size = 32
				lbl.add_theme_font_size_override("font_size", dmg_font_size)
				var col := Color(0.38, 0.95, 0.48) if is_heal else (Color(1.0, 0.12, 0.12) if is_crit else Color(0.92, 0.08, 0.08))
				lbl.add_theme_color_override("font_color", col)
				# Damage is always red; healing keeps its existing green color.
				lbl.add_theme_color_override("font_outline_color", Color(0.015, 0.015, 0.02))
				lbl.add_theme_constant_override("outline_size", 5)
				var stat_font: Font = Loc.get_custom_font("ITC-Eras.otf")
				if stat_font != null:
						lbl.add_theme_font_override("font", stat_font)
				lbl.z_index = 2000
				lbl.position = world_pos - Vector2(42, 22)
				lbl.size = Vector2(84, 44)
				lbl.pivot_offset = lbl.size * 0.5
				lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
				add_child(lbl)
				var tw := create_tween()
				tw.set_parallel(true)
				tw.tween_property(lbl, "position", lbl.position + Vector2(0, -62), 0.82).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				tw.tween_property(lbl, "scale", Vector2(1.12, 1.12), 0.18).from(Vector2(0.86, 0.86)).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.tween_property(lbl, "modulate:a", 0.0, 0.82).set_delay(0.12).set_ease(Tween.EASE_IN)
				tw.finished.connect(func():
						if is_instance_valid(lbl):
							lbl.queue_free()
				)

func _build_battle_journal() -> void:
				battle_journal_button = Button.new()
				battle_journal_button.name = "BattleJournalButton"
				battle_journal_button.text = LocX.t("battle_journal_2")
				_apply_metallic_button_style(battle_journal_button)
				battle_journal_button.pressed.connect(func():
						if is_instance_valid(battle_journal_panel):
							battle_journal_panel.visible = not battle_journal_panel.visible
				)

				battle_journal_panel = Panel.new()
				battle_journal_panel.name = "BattleJournalPanel"
				battle_journal_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
				battle_journal_panel.offset_left = 10.0
				battle_journal_panel.offset_top = 102.0
				battle_journal_panel.offset_right = 480.0
				battle_journal_panel.offset_bottom = 610.0
				# v70: панель журнала ВЫШЕ эффекта крови (кровь больше не перекрывает
				# интерфейс боя: панели интерфейса — z 3000, кровь — z 2000).
				battle_journal_panel.z_as_relative = false
				battle_journal_panel.z_index = 3000
				battle_journal_panel.visible = false
				battle_journal_panel.mouse_filter = Control.MOUSE_FILTER_STOP
				var panel_style := StyleBoxFlat.new()
				# v20c: журнал перекрашен — тёмно-синий фон и золотая рамка в тон
				# остальному оформлению боя.
				panel_style.bg_color = Color(0.045, 0.055, 0.08, 0.97)
				panel_style.border_color = Color(0.88, 0.72, 0.38, 0.8)
				panel_style.set_border_width_all(2)
				panel_style.set_corner_radius_all(10)
				panel_style.content_margin_left = 10.0
				panel_style.content_margin_right = 10.0
				panel_style.content_margin_top = 8.0
				panel_style.content_margin_bottom = 8.0
				battle_journal_panel.add_theme_stylebox_override("panel", panel_style)
				add_child(battle_journal_panel)

				var journal_layout := VBoxContainer.new()
				journal_layout.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				journal_layout.offset_left = 10.0
				journal_layout.offset_top = 8.0
				journal_layout.offset_right = -10.0
				journal_layout.offset_bottom = -8.0
				journal_layout.add_theme_constant_override("separation", 6)
				battle_journal_panel.add_child(journal_layout)

				var header := HBoxContainer.new()
				journal_layout.add_child(header)
				var header_label := Label.new()
				header_label.text = LocX.t("battle_journal")
				header_label.add_theme_font_size_override("font_size", 18)
				header_label.add_theme_color_override("font_color", Color(0.94, 0.8, 0.45))
				header_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				header.add_child(header_label)
				var clear_button := Button.new()
				clear_button.text = LocX.t("clear_2")
				clear_button.custom_minimum_size = Vector2(78.0, 28.0)
				_apply_metallic_button_style(clear_button)
				clear_button.pressed.connect(func():
						_battle_journal_entries.clear()
						_journal_content_count = 0   # v187
						if is_instance_valid(battle_journal_text):
							battle_journal_text.clear()
				)
				header.add_child(clear_button)
				var close_button := Button.new()
				close_button.text = "×"
				close_button.custom_minimum_size = Vector2(30.0, 28.0)
				_apply_metallic_button_style(close_button)
				close_button.pressed.connect(func(): battle_journal_panel.hide())
				header.add_child(close_button)
				journal_layout.add_child(HSeparator.new())

				# v20c: RichTextLabel — цветные записи по типу события.
				battle_journal_text = RichTextLabel.new()
				battle_journal_text.name = "BattleJournalText"
				battle_journal_text.bbcode_enabled = true
				battle_journal_text.selection_enabled = true
				battle_journal_text.scroll_active = true
				battle_journal_text.scroll_following = true
				battle_journal_text.fit_content = false
				battle_journal_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				battle_journal_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
				battle_journal_text.add_theme_font_size_override("normal_font_size", 14)
				battle_journal_text.add_theme_color_override("default_color", Color(0.88, 0.9, 0.93))
				battle_journal_text.add_theme_color_override("selection_color", Color(0.88, 0.72, 0.38, 0.35))
				var journal_text_style := StyleBoxFlat.new()
				journal_text_style.bg_color = Color(0.03, 0.04, 0.06, 0.92)
				journal_text_style.set_corner_radius_all(6)
				journal_text_style.content_margin_left = 8.0
				journal_text_style.content_margin_right = 8.0
				journal_text_style.content_margin_top = 6.0
				journal_text_style.content_margin_bottom = 6.0
				battle_journal_text.add_theme_stylebox_override("normal", journal_text_style)
				journal_layout.add_child(battle_journal_text)

func _append_battle_journal_entry(entry: String, kind: String = "info", cards: Array = []) -> void:
				# v20c: записи журнала раскрашиваются по типу события:
				# damage_out — наша атака (тёплый янтарный), damage_in — урон по нашим
				# картам (красный), round — разделитель раундов (золото), info — обычный.
				if entry.strip_edges().is_empty():
						return
				_battle_journal_entries.append(entry)
				if is_instance_valid(battle_journal_text):
						if _journal_content_count > 0:
							battle_journal_text.append_text("\n\n")
						# v187: миниатюры карт-участниц перед текстом записи.
						var thumbs: Array[Texture2D] = []
						for card_value in cards:
							var thumb := _journal_thumbnail_for(card_value as Card)
							if thumb != null and not thumbs.has(thumb):
								thumbs.append(thumb)
						for thumb in thumbs:
							battle_journal_text.add_image(thumb, thumb.get_width(), thumb.get_height())
						if not thumbs.is_empty():
							battle_journal_text.append_text(" ")
						battle_journal_text.append_text("[color=#%s]%s[/color]" % [_journal_entry_color_hex(kind), _escape_journal_bbcode(entry)])
						_journal_content_count += 1

# v187: МИНИАТЮРЫ В ЖУРНАЛЕ БОЯ — у записи события (удар, смерть, бафф/дебафф)
# перед текстом идут миниатюры карт-участниц (та же обложка, что на карте в бою,
# включая обложку смерти у погибшей). Миниатюра печётся один раз на текстуру
# и кэшируется; у карты без обложки — заглушка коллекции.
const JOURNAL_THUMB_HEIGHT := 44
var _journal_thumbnail_cache: Dictionary = {}
var _journal_content_count := 0

func _journal_thumbnail_for(card: Card) -> Texture2D:
				if not is_instance_valid(card) or card.data == null:
						return null
				var source: Texture2D = null
				if is_instance_valid(card.art_texture_rect):
						source = card.art_texture_rect.texture
				if source == null:
						source = CardDatabase.get_card_placeholder_texture(card.is_enemy_card)
				if source == null:
						return null
				if _journal_thumbnail_cache.has(source):
						return _journal_thumbnail_cache[source] as Texture2D
				var image := source.get_image()
				if image == null or image.is_empty():
						return null
				var thumb_width := maxi(1, roundi(float(image.get_width()) * float(JOURNAL_THUMB_HEIGHT) / float(maxi(1, image.get_height()))))
				image.resize(thumb_width, JOURNAL_THUMB_HEIGHT, Image.INTERPOLATE_LANCZOS)
				var thumb := ImageTexture.create_from_image(image)
				_journal_thumbnail_cache[source] = thumb
				return thumb

func _append_battle_journal_cards(entry: String, kind: String, cards: Array) -> void:
				# v187: запись с миниатюрами карт (см. _append_battle_journal_entry).
				_append_battle_journal_entry(entry, kind, cards)

func _journal_entry_color_hex(kind: String) -> String:
				match kind:
						"damage_out":
							return "ffc46e"
						"damage_in":
							return "ff7a70"
						"round":
							return "d9b45f"
						_:
							return "e0e6ec"

func _escape_journal_bbcode(entry: String) -> String:
				# Имена карт и формулы могут содержать «[» — экранируем, чтобы bbcode
				# записи не ломался пользовательским текстом.
				return entry.replace("[", "[lb]")

func _format_damage_value(value: float) -> String:
				if is_equal_approx(value, float(roundi(value))):
						return str(roundi(value))
				return "%.2f" % value

func _calculate_damage_breakdown(base_damage: float, steps: Array) -> Dictionary:
	# v190: обёртка — тело перенесено дословно в BattleRules.calculate_damage.
	return BattleRulesScript.calculate_damage(base_damage, steps)

# v190: раздел combat баланса (GameData/game_balance.cfg) — вход для правил BattleRules.
func _combat_balance() -> Dictionary:
	if not is_instance_valid(Global):
		return {}
	var combat: Variant = Global.game_balance.get("combat", {})
	return combat if combat is Dictionary else {}

func _damage_card_name(card: Card) -> String:
				if not is_instance_valid(card) or card.data == null:
						return LocX.t("unknown_card")
				return LocX.t(card.data.title)

func _damage_zone_name(zone: String) -> String:
				match zone:
						"top": return LocX.t("top_defense_2")
						"front": return LocX.t("front_defense_3")
						"back": return LocX.t("back_defense_3")
						"hp": return "HP"
						"attack": return LocX.t("attack_3")
				return zone

# --- v90: ЗАТЯЖНЫЕ ЭФФЕКТЫ ВРАГОВ (ушибы/стук) --------------------------------
# После пропущенного удара врага в бою ЗАБЕГА с шансом появляется «ушиб»
# зоны (-2 защиты зоны за уровень, максимум 4) или «стук» (-4 атаки за
# уровень, максимум 3). Эффекты пишутся в Global.casino_run и ПЕРЕЖИВАЮТ
# бои: лечатся уходом (массаж/лёд/покраска); стук сам ослабевает на уровень
# после каждой ПОБЕДЫ (см. Casino.gd _handle_casino_result).
func _apply_enemy_bruise(target: Card, zone: String, damage: int) -> void:
				if damage <= 0:
						return
				if not Global.casino_battle_active or str(Global.casino_battle_meta.get("kind", "")) != "run":
						return
				if Global.casino_run.is_empty() or not is_instance_valid(target):
						return
				if target.has_meta("casino_summon"):
						return
				var source := target.source_data if target.source_data != null else target.data
				if source == null:
						return
				var card_id := str(source.database_id)
				if card_id.is_empty() or not (Global.casino_run.get("deck_ids", []) as Array).has(card_id):
						return
				var conditions: Dictionary = Global.casino_run.get("card_conditions", {})
				if not conditions is Dictionary:
						conditions = {}
				var entry_raw: Variant = conditions.get(card_id, {})
				var entry: Dictionary = entry_raw if entry_raw is Dictionary else {}
				var changed := false
				# ушиб зоны: шанс 30% при любом пропущенном ударе
				if randf() < 0.30 and (zone == "front" or zone == "top" or zone == "back"):
					var level := mini(CASINO_BRUISE_MAX, int(entry.get(zone, 0)) + 1)
					if level != int(entry.get(zone, 0)):
						entry[zone] = level
						changed = true
				# стук (ослабление атаки): шанс 12%
				if randf() < 0.12:
					var stiff := mini(CASINO_STIFF_MAX, int(entry.get("atk", 0)) + 1)
					if stiff != int(entry.get("atk", 0)):
						entry["atk"] = stiff
						changed = true
				if not changed:
						return
				conditions[card_id] = entry
				Global.casino_run["card_conditions"] = conditions
				var card_name := LocX.t("unknown_card")
				if source != null:
					card_name = Loc.get_text(source.title)
				log_lbl.text = LocX.t("casino_battle_bruise") % card_name
				_refresh_card_status_chips(target)

# v110: РЕАКЦИЯ НА УДАР УСИЛИВАЕТСЯ С УРОНОМ (отзыв «анимация должна
# усиливаться от наносимого урона — дрожание и так далее»): чем больнее
# удар (доля снятого здоровья), тем сильнее дрожит карта и заметнее
# красная вспышка. allow_shake=False — когда позицию карты уже ведёт
# другой tween (возврат атакующего после контратаки); allow_rotation=False
# — в сценах горизонтального поворота защитника.
func _apply_hit_impact(card: Card, damage: int, allow_rotation: bool = true, allow_shake: bool = true) -> void:
				if not is_instance_valid(card) or damage <= 0 or _battle_over:
						return
				var hp_pool := float(card.current_front + card.current_top + card.current_back)
				if card.is_enemy_card:
						hp_pool += float(card.current_defense)
				var damage_ratio := damage / maxf(1.0, hp_pool)
				var heavy_hit := damage_ratio >= 0.35 or damage >= 60
				var medium_hit := damage_ratio >= 0.15 or damage >= 25
				if allow_shake and not card.is_enemy_card:
						# v129: КАРТЫ ИГРОКА ПРИ УРОНЕ НЕ ОТЛЕТАЮТ (отзыв): у карт игрока
						# дрожь со смещением ВЫКЛЮЧЕНА — остаются вспышка и поворот на месте.
						allow_shake = false
				if allow_shake:
						# v125: дрожь — по ЛОКАЛЬНОЙ position, не global_position: у повёрнутой
						# Control global_position — угол прям., и гонка дрожи с обратным поворотом
						# фото защиты оставляла карту СМЕЩЁННОЙ после удара (главная причина
						# «карты игрока смещаются при анимации атаки»).
						# v129: страховка от «отлёта со слота»: прошлый твин дрожи этой карты
						# ГАСИТСЯ, а дом дрожи — ТОЧНАЯ позиция в слоте (не снятая во время
						# чужой анимации позиция) — дрожь стартует и возвращается только в дом.
						var prev_impact_value: Variant = card.get_meta("hit_impact_tween", null)
						if prev_impact_value is Tween and (prev_impact_value as Tween).is_valid() and (prev_impact_value as Tween).is_running():
							(prev_impact_value as Tween).kill()
						var base_position := card.position
						if not card.top_level and card.get_parent() is Slot:
							base_position = Vector2.ZERO
						var shake_steps := 8 if heavy_hit else (5 if medium_hit else 3)
						var shake_amplitude := 11.0 if heavy_hit else (7.0 if medium_hit else 3.0)
						var step_time := 0.075 if heavy_hit else (0.065 if medium_hit else 0.05)
						var impact := _anim_tween()
						card.set_meta("hit_impact_tween", impact)
						for step_index in shake_steps:
								var direction := 1.0 if step_index % 2 == 0 else -1.0
								var shake_offset := Vector2(randf_range(-shake_amplitude, shake_amplitude), randf_range(-shake_amplitude * 0.6, shake_amplitude * 0.6)) * direction
								impact.tween_property(card, "position", base_position + shake_offset, step_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
						# возврат в стойку — ПОСЛЕ всех шагов дрожи (вне цикла)
						impact.tween_property(card, "position", base_position, step_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				if allow_rotation and absf(card.rotation) < 0.01 and medium_hit:
						var rotation_amplitude := 2.6 if heavy_hit else 1.6
						var wobble := _anim_tween()
						wobble.tween_property(card, "rotation", deg_to_rad(rotation_amplitude), 0.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
						wobble.tween_property(card, "rotation", deg_to_rad(-rotation_amplitude), 0.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
						wobble.tween_property(card, "rotation", 0.0, 0.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				if medium_hit:
						card.modulate = Color(1.0, 0.45, 0.4) if heavy_hit else Color(1.0, 0.72, 0.66)
						var flash := _anim_tween()
						flash.tween_property(card, "modulate", Color(1.0, 1.0, 1.0, 1.0), 0.28 if heavy_hit else 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

# v114: ВОРОВСТВО ФИШЕЙ ПРИ УДАРЕ (класс «критограбитель», перки steal_per_hit):
# каждая карта класса крадёт N фишек за ход с нанесённым уроном; фишки сразу
# идут в копилку забега (видна в магазине между боями).
func _casino_robber_steal_chips(source: Card) -> void:
	if not is_instance_valid(source) or source.is_enemy_card:
		return
	if not Global.casino_battle_active or str(Global.casino_battle_meta.get("kind", "")) != "run":
		return
	if Global.casino_run.is_empty():
		return
	var steal_amount := int(_casino_modifiers().get("casino_steal_per_hit", 0))
	if steal_amount <= 0:
		return
	var robber_ids: Variant = _casino_modifiers().get("casino_robber_card_ids", [])
	var steal_data: CardData = source.source_data if source.source_data != null else source.data
	if steal_data == null or not (robber_ids is Array) or not (robber_ids as Array).has(str(steal_data.database_id)):
		return
	# не чаще ОДНОГО раза за ход на карту.
	if int(source.get_meta("casino_steal_turn", -1)) == turn:
		return
	source.set_meta("casino_steal_turn", turn)
	Global.casino_run["chips"] = int(Global.casino_run.get("chips", 0)) + steal_amount
	# v165: краденые фишки — тоже ЗАРАБОТАННЫЕ (без записи сейва в бою;
	# сохранит обработка результата в Casino.gd). v171: пока забег активен,
	# они копятся в ОТЛОЖЕННОМ счёте прогрессии — уровни трека открываются
	# только после завершения забега.
	Global.add_casino_progression_chips(steal_amount, false)
	if is_instance_valid(log_lbl):
		log_lbl.text = LocX.t("casino_steal_log_d") % steal_amount
	source.set_status(LocX.t("casino_steal_badge"), Color(1.0, 0.85, 0.3))

func _record_damage_event(source: Card, target: Card, zone: String, damage_type: String, calculation: Dictionary, amount: int) -> void:
				if amount <= 0:
						return
				# v114: ВОРОВСТВО ФИШЕЙ ЗА УДАР — карта класса «критограбитель» с перком
				# steal_per_hit крадёт фишки забега за нанесённый урон (раз в ход на карту).
				_casino_robber_steal_chips(source)
				var details := str(calculation.get("formula", LocX.t("base_not_specified")))
				var entry := LocX.t("round_d_s_n_s_s_s_n_s_ntotal_d_damage") % [
						maxi(1, turn), damage_type, _damage_card_name(source), _damage_card_name(target), _damage_zone_name(zone), details, amount
				]
				# v20c: наши удары — янтарным, урон по нашим картам — красным.
				var journal_kind := "damage_in" if is_instance_valid(source) and source.is_enemy_card else "damage_out"
				_append_battle_journal_entry(entry, journal_kind, [source, target])   # v187: миниатюры

func _refresh_tongue_icons() -> void:
				var board_cards: Array[Card] = []
				for slot in player_slots:
						if is_instance_valid(slot.current_card):
							board_cards.append(slot.current_card)
				for slot in enemy_slots:
						if is_instance_valid(slot.current_card):
							board_cards.append(slot.current_card)
				for card in board_cards:
						card.set_meta("battle_raised_defense_effect", false)
						var old_raised_icon: Node = card.effects_row.get_node_or_null("BattleRaisedDefenseEffect") if is_instance_valid(card.effects_row) else null
						if is_instance_valid(old_raised_icon):
							old_raised_icon.queue_free()
						if is_instance_valid(card.chain_icon):
							card.chain_icon.modulate = Color(0.025, 0.025, 0.03)
						var show_tongue := false
						for connection in heal_connections:
							if connection.get("source") == card:
								show_tongue = true
								break
						if not show_tongue:
							for connection in flank_connections:
								if connection.get("source") == card:
									show_tongue = true
									break
						card.set_meta("battle_tongue_effect", show_tongue)
						var tongue_icon: Node = card.effects_row.get_node_or_null("BattleTongueEffect") if is_instance_valid(card.effects_row) else null
						if show_tongue and tongue_icon == null and is_instance_valid(card.effects_row):
							var new_tongue_icon := TongueEffectIcon.new()
							card.effects_row.add_child(new_tongue_icon)
						elif not show_tongue and tongue_icon != null:
							tongue_icon.queue_free()

						if is_instance_valid(card.effects_row):
							card._refresh_effects_panel()

# v192: КЭШ ПРОГНОЗА. Ключ — подпись состояния стола (_forecast_board_signature) + вид прогноза +
# id карты/врага. Пока подпись та же, пересчёт не повторяется (перетаскивание по тем же зонам,
# смена выделения, Alt). Сброс — ТОЛЬКО в _clear_interaction_forecast; _clear_combat_forecast кэш
# НЕ трогает: она лишь снимает подсветку с карт, состояние стола не меняет, и «залипнуть» нечему —
# любое изменение стола меняет подпись и попадает в другой ключ.
var _forecast_cache: Dictionary = {}
var _forecast_snapshot_signature: String = ""
var _forecast_snapshot: Dictionary = {}
const FORECAST_CACHE_LIMIT: int = 1024

func _clear_combat_forecast() -> void:
				for card in _forecasted_cards:
						if is_instance_valid(card):
							card.clear_battle_forecast()
				_forecasted_cards.clear()

func _apply_card_forecast(card: Card, values: Dictionary, dirty_zones: Array, forecast_dead: bool) -> void:
				if not is_instance_valid(card):
						return
				card.set_battle_forecast(values, dirty_zones, forecast_dead)
				if not _forecasted_cards.has(card):
						_forecasted_cards.append(card)

func _get_single_or_random_forecast_value(outcomes: Dictionary) -> Variant:
				if outcomes.is_empty():
						return null
				if outcomes.size() > 1:
						return "?"
				return int(outcomes.keys()[0])

func _refresh_combat_forecast() -> void:
				_interaction_forecast_key = ""
				if _busy or _battle_over:
						_clear_interaction_forecast()
						_clear_combat_forecast()
						return
				var modifier_active := is_instance_valid(selected_card) or _alt_forecast_active
				var show_forecast := _casino_forecast_default() != modifier_active
				if not show_forecast:
						_clear_combat_forecast()
						return
				if _alt_forecast_active or (_casino_forecast_default() and not modifier_active):
						_update_all_combat_forecasts()
				elif is_instance_valid(selected_card):
						_update_combat_forecast(selected_card)
				else:
						_update_all_combat_forecasts()

func _clear_interaction_forecast() -> void:
	_interaction_forecast_key = ""
	# v192: сброс кэша прогноза и клона стола (здесь и только здесь — см. комментарий у _forecast_cache).
	_forecast_cache.clear()
	_forecast_snapshot.clear()
	_forecast_snapshot_signature = ""
	_clear_combat_forecast()

func preview_interaction_forecast(source: Card, target: Card, zone: String, action_type: String, drag_visual: Card = null) -> void:
				if not is_instance_valid(drag_visual) and is_instance_valid(source) and is_instance_valid(source._active_drag_preview):
						drag_visual = source._active_drag_preview
				if action_type == "clear":
						if _interaction_forecast_key != "":
							_clear_interaction_forecast()
							_refresh_combat_forecast()
						return
				if _busy or _battle_over or not is_instance_valid(source) or not is_instance_valid(target):
						_clear_interaction_forecast()
						return
				var key := "%d:%d:%s:%s" % [source.get_instance_id(), target.get_instance_id(), zone, action_type]
				if key == _interaction_forecast_key:
						return
				_interaction_forecast_key = key
				_clear_combat_forecast()

				var enemy_idx := enemy_slots.find(target.get_parent() as Slot) if target.is_enemy_card else -1
				if action_type in ["block", "flank"] and enemy_idx < 0:
						_clear_interaction_forecast()
						return
				if action_type == "block":
						if _has_auto_connection_to_enemy(source, enemy_idx):
							_clear_interaction_forecast()
							return
						var current_zone_value := int(source.get("current_" + zone)) if zone in ["top", "front", "back"] else 0
						var zone_dirty := source.is_dirty_top if zone == "top" else (source.is_dirty_front if zone == "front" else source.is_dirty_back)
						if current_zone_value <= 0 or zone_dirty or source.connections.has(zone):
							_clear_interaction_forecast()
							return
				var old_connections: Dictionary = source.connections.duplicate(true)
				var old_auto_locked: Dictionary = source.auto_locked.duplicate(true)
				var old_heal_connections: Array[Dictionary] = heal_connections.duplicate(true)
				var old_flank_connections: Array[Dictionary] = flank_connections.duplicate(true)
				var old_on_board := source.is_on_board
				var temporary_slot: Slot = null
				if action_type == "block" and not _get_player_slot_for_card(source):
						for candidate_slot in player_slots:
							if candidate_slot.current_card == null:
								temporary_slot = candidate_slot
								candidate_slot.current_card = source
								source.is_on_board = true
								break
				var added_heal := false
				var added_flank := false
				var added_block := false
				var heal_entry: Dictionary = {}

				match action_type:
						"block":
							if enemy_idx < 0 or zone not in ["top", "front", "back"]:
								_clear_interaction_forecast()
								return
							if _can_replace_manual_connection_to_enemy(source, enemy_idx):
								_remove_manual_connection_to_enemy(source, enemy_idx)
							source.connections[zone] = enemy_idx
							added_block = true
						"flank":
							if enemy_idx < 0:
								_clear_interaction_forecast()
								return
							# A flank consumes the source's top-defense connection and cancels
							# its healing link, exactly like _create_flank_attack().
							source.connections.erase("top")
							source.auto_locked.erase("top")
							for heal_index in range(heal_connections.size() - 1, -1, -1):
								if heal_connections[heal_index].get("source") == source:
									heal_connections.remove_at(heal_index)
							for flank_index in range(flank_connections.size() - 1, -1, -1):
								if flank_connections[flank_index].get("source") == source:
									flank_connections.remove_at(flank_index)
							flank_connections.append({"source": source, "target": target, "type": "flank"})
							added_flank = true
						"heal":
							heal_entry = {"source": source, "target": target, "type": zone}
							heal_connections.append(heal_entry)
							added_heal = true
						"reverse_heal":
							heal_entry = {"source": target, "target": source, "type": zone, "is_reverse": true}
							heal_connections.append(heal_entry)
							added_heal = true
						"top_vamp":
							heal_entry = {"source": target, "target": source, "type": "top", "is_reverse": true}
							heal_connections.append(heal_entry)
							added_heal = true
						_:
							_clear_interaction_forecast()
							return

				# Recalculate the entire board while the proposed action is temporarily
				# present. This keeps forecasts from other attackers/targets visible and
				# makes every enemy HP forecast include all of its current blockers.
				_apply_all_forecasts_for_current_state(drag_visual, source, zone, action_type)
				# Apply the HP preview directly to the card under the cursor. The general
				# board pass also updates enemy HP, but it chooses its own participant; when
				# a frontal connection is being previewed, that can be a different blocker
				# and may leave the hovered target without its preview. Use the dragged /
				# selected source for both ordinary blocks and flank attacks.
				if action_type in ["block", "flank"] and enemy_idx >= 0:
						var targeted_hp_forecast := _get_enemy_hp_forecast(source, enemy_idx)
						_apply_enemy_hp_forecast(target, targeted_hp_forecast)

				# Restore the live board state immediately; only the forecast visuals remain.
				if added_block or added_flank:
						source.connections = old_connections
						source.auto_locked = old_auto_locked
				if added_heal or added_flank:
						heal_connections = old_heal_connections
				if added_flank:
						flank_connections = old_flank_connections
				if is_instance_valid(temporary_slot):
						temporary_slot.current_card = null
				source.is_on_board = old_on_board

func _get_enemy_slot_index(slot: Slot) -> int:
				if not is_instance_valid(slot):
						return -1
				return enemy_slots.find(slot)


func _get_player_slot_for_card(card: Card) -> bool:
				for candidate_slot in player_slots:
						if candidate_slot.current_card == card:
							return true
				return false

# v191: СНИМОК КАРТЫ ДЛЯ ПРАВИЛ — обычный словарь без Card со всеми входами правил урона, контратаки,
# лечения и фланга (BattleRules). Бой строит его на момент удара, прогноз — один раз на подпись стола
# (_forecast_board_snapshot). Месть за стан считается здесь же правилом BattleRules.stun_revenge_multiplier.
func _rules_card_state(card: Card) -> Dictionary:
	if not is_instance_valid(card) or card.data == null:
		return {}
	var is_enemy := card.is_enemy_card
	var traits: Array = card.data.card_traits
	var modifiers: Dictionary = _get_defense_modifiers(card)
	var stunner_id := 0
	if is_instance_valid(card.grudge_stunner):
		stunner_id = card.grudge_stunner.get_instance_id()
	# v116: «ЗАРЯД» (дамагер) — копится до 3 ходов без атак карты.
	var charge_turns := 0
	if _casino_card_perk(card, "charge_strike"):
		charge_turns = mini(3, maxi(0, int(card.get_meta("casino_charge_turns", 0))))
	var state := {
		"id": card.get_instance_id(),
		"enemy": is_enemy,
		"on_board": card.is_on_board,
		"attack": card.current_attack,
		"defense": card.current_defense,
		"top": card.current_top, "front": card.current_front, "back": card.current_back,
		"def_top": card.data.def_top, "def_front": card.data.def_front, "def_back": card.data.def_back,
		"dirty_top": card.is_dirty_top, "dirty_front": card.is_dirty_front, "dirty_back": card.is_dirty_back,
		"ws_front": card.is_water_shield_front, "ws_back": card.is_water_shield_back,
		"hardcore": traits.has(CardData.CardTrait.HARDCORE),
		"bushes": traits.has(CardData.CardTrait.BUSHES),
		"monster": traits.has(CardData.CardTrait.MONSTER),
		"booby": traits.has(CardData.CardTrait.BOOBY_TRAPS),
		"raised": traits.has(CardData.CardTrait.RAISED_DEFENSE),
		"multi_def": _is_multi_def_card(card),
		"max_attacks": _trait_max_attacks(card.data),
		"stun_turns": card.stun_turns,
		"kill_factor": _kill_bonus_counter_factor(card),
		"atk_mod": float(modifiers["atk"]),
		"taken": modifiers["taken"],
		"dmg_cut": _casino_card_number(card, "dmg_cut"),
		# v114: крит и усиление контратаки — только в бою забега и только у карт игрока.
		"crit_active": Global.casino_battle_active and not is_enemy,
		"crit_bonus": _casino_card_number(card, "crit_bonus"),
		"crit_mult": _casino_card_number(card, "crit_mult"),
		"counter_mult": _casino_card_number(card, "counter_mult"),
		"charge_turns": charge_turns,
		"vs_high_hp": _casino_card_number(card, "vs_high_hp"),
		"same_target_bonus": int(_casino_card_number(card, "same_target_bonus")),
		"diff_target_bonus": int(_casino_card_number(card, "diff_target_bonus")),
		"shield_perk": _casino_card_perk(card, "shield"),
		"shield_used": _casino_shield_used.has(card),
		"multi_spread": _casino_card_perk(card, "multi_spread"),
		"heal_mult": _casino_card_number(card, "heal_mult"),
		"heal_bonus": _casino_card_number(card, "heal_bonus"),
		"heal_gift": _casino_card_number(card, "heal_gift"),
		"heal_inspire": _casino_card_number(card, "heal_inspire"),
		"heal_all_zones": _healer_heals_all_zones(card),
		"flank_power": _casino_card_perk(card, "flank_power"),
		"stun_revenge": BattleRulesScript.stun_revenge_multiplier(int(card.get_meta("casino_stun_revenge_turn", -1)), turn, bool(_casino_modifiers().get("casino_stun_soft", false))),
		"is_enraged": card.is_enraged,
		"stunner_id": stunner_id,
		"kill_bonus_attack": int(card.get_meta("kill_bonus_attack", 0)),
		"connections": card.connections.duplicate(),
		"auto_locked": card.auto_locked.duplicate()
	}
	return state

# v192: ПОДПИСЬ СОСТОЯНИЯ СТОЛА — всё, от чего зависит прогноз: ход, выделенная карта, флаг Alt,
# настройка «прогноз по умолчанию», КЛЮЧ интерактивного прогноза (иначе при возврате к прежнему
# состоянию залип бы чужой результат), модификаторы боя; по каждой карте стола — id, атака/HP/
# верх/перёд/тыл, стан, ярость и её источник, износ зон, водяные щиты, метка «+атака»
# (kill_bonus_attack), потраченный щит забега, связи защиты и авто-связи; затем связи лечения
# и флангов. Изменилось хоть что-то — иная подпись → иной ключ кэша (_forecast_cache).
func _forecast_board_signature() -> String:
				var parts: PackedStringArray = []
				parts.append("t%d" % turn)
				parts.append("s%d" % (selected_card.get_instance_id() if is_instance_valid(selected_card) else 0))
				parts.append("a%d" % int(_alt_forecast_active))
				parts.append("f%d" % int(_casino_forecast_default()))
				parts.append("k%s" % _interaction_forecast_key)
				parts.append("m%d" % _casino_modifiers().hash())
				for slot in player_slots:
					if is_instance_valid(slot) and is_instance_valid(slot.current_card):
						parts.append(_forecast_card_signature(slot.current_card))
				for slot in enemy_slots:
					if is_instance_valid(slot) and is_instance_valid(slot.current_card):
						parts.append(_forecast_card_signature(slot.current_card))
				for connection in heal_connections:
					var heal_source: Card = connection.get("source")
					var heal_target: Card = connection.get("target")
					parts.append("h%d:%d:%s:%d" % [heal_source.get_instance_id() if is_instance_valid(heal_source) else 0, heal_target.get_instance_id() if is_instance_valid(heal_target) else 0, str(connection.get("type", "")), int(bool(connection.get("is_reverse", false)))])
				for connection in flank_connections:
					var flank_source: Card = connection.get("source")
					var flank_target: Card = connection.get("target")
					parts.append("g%d:%d" % [flank_source.get_instance_id() if is_instance_valid(flank_source) else 0, flank_target.get_instance_id() if is_instance_valid(flank_target) else 0])
				return "|".join(parts)

# v192: подпись одной карты стола (см. _forecast_board_signature).
func _forecast_card_signature(board_card: Card) -> String:
				var connection_parts: PackedStringArray = []
				for zone_value in board_card.connections.keys():
					connection_parts.append("%s%d" % [str(zone_value), int(board_card.connections[zone_value])])
				var lock_parts: PackedStringArray = []
				for lock_key in board_card.auto_locked.keys():
					if bool(board_card.auto_locked[lock_key]):
						lock_parts.append(str(lock_key))
				var database_id := ""
				if board_card.data != null:
					database_id = str(board_card.data.database_id)
				return "%d|%s|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%d|%s|%s" % [
					board_card.get_instance_id(), database_id, int(board_card.is_on_board),
					board_card.current_attack, board_card.current_defense,
					board_card.current_top, board_card.current_front, board_card.current_back,
					board_card.stun_turns, int(board_card.is_enraged),
					board_card.grudge_stunner.get_instance_id() if is_instance_valid(board_card.grudge_stunner) else 0,
					int(board_card.is_dirty_top), int(board_card.is_dirty_front), int(board_card.is_dirty_back),
					int(board_card.is_water_shield_front), int(board_card.is_water_shield_back),
					int(board_card.get_meta("kill_bonus_attack", 0)), int(_casino_shield_used.has(board_card)),
					",".join(connection_parts), ",".join(lock_parts)
				]

# v192: КЛОН СОСТОЯНИЯ СТОЛА для правил прогноза: cards — снимки карт (Battle._rules_card_state,
# обычные словари без Card), nodes — id → Card (только найти карту по id), порядок слотов,
# связи лечения/фланга по id, раздел combat баланса. Перестраивается лишь при смене подписи;
# правила считаются на нём (BattleRules внутрь Card не смотрит).
func _forecast_board_snapshot() -> Dictionary:
				var signature := _forecast_board_signature()
				if signature == _forecast_snapshot_signature and not _forecast_snapshot.is_empty():
					return _forecast_snapshot
				var cards: Dictionary = {}
				var nodes: Dictionary = {}
				var player_order: Array[int] = []
				for slot in player_slots:
					var player_card: Card = slot.current_card if is_instance_valid(slot) else null
					var player_id: int = player_card.get_instance_id() if is_instance_valid(player_card) else 0
					player_order.append(player_id)
					if is_instance_valid(player_card):
						cards[player_id] = _rules_card_state(player_card)
						nodes[player_id] = player_card
				var enemy_order: Array[int] = []
				for slot in enemy_slots:
					var enemy_card: Card = slot.current_card if is_instance_valid(slot) else null
					var enemy_id: int = enemy_card.get_instance_id() if is_instance_valid(enemy_card) else 0
					enemy_order.append(enemy_id)
					if is_instance_valid(enemy_card):
						cards[enemy_id] = _rules_card_state(enemy_card)
						nodes[enemy_id] = enemy_card
				var heals: Array[Dictionary] = []
				for connection in heal_connections:
					var heal_source: Card = connection.get("source")
					var heal_target: Card = connection.get("target")
					if not is_instance_valid(heal_source) or not is_instance_valid(heal_target):
						continue
					heals.append({"source": heal_source.get_instance_id(), "target": heal_target.get_instance_id(), "zone": str(connection.get("type", "")), "reverse": bool(connection.get("is_reverse", false))})
				var flanks: Array[Dictionary] = []
				for connection in flank_connections:
					var flank_source: Card = connection.get("source")
					var flank_target: Card = connection.get("target")
					if not is_instance_valid(flank_source) or not is_instance_valid(flank_target):
						continue
					flanks.append({"source": flank_source.get_instance_id(), "target": flank_target.get_instance_id()})
				var snapshot := {"signature": signature, "cards": cards, "nodes": nodes, "player_order": player_order, "enemy_order": enemy_order, "heals": heals, "flanks": flanks, "balance": _combat_balance(), "group_defenders": _forecast_group_defenders(cards, player_order, enemy_order)}
				_forecast_snapshot = snapshot
				_forecast_snapshot_signature = signature
				return snapshot

# v192: снимок карты из клона (пустой словарь — карты нет на столе).
func _forecast_card_state(snapshot: Dictionary, card: Card) -> Dictionary:
				if not is_instance_valid(card):
					return {}
				var cards: Dictionary = snapshot["cards"]
				if not cards.has(card.get_instance_id()):
					return {}
				var card_state: Dictionary = cards[card.get_instance_id()]
				return card_state

# v192: запись в кэш прогноза (при переполнении просто очищаем — записи пересчитываются быстро).
func _forecast_store(cache_key: String, value: Dictionary) -> void:
				if _forecast_cache.size() >= FORECAST_CACHE_LIMIT:
					_forecast_cache.clear()
				_forecast_cache[cache_key] = value

# Блокирующие врага enemy_idx — id карт по КЛОНУ (зеркало _get_blockers_for: карта с двумя зонами
# на одном враге входит дважды; исчерпанная зона не блокирует).
func _forecast_blockers_by(cards: Dictionary, player_order: Array, enemy_idx: int) -> Array[int]:
				var result: Array[int] = []
				for player_id_value in player_order:
					var player_id: int = int(player_id_value)
					if player_id == 0:
						continue
					var card_state: Dictionary = cards[player_id]
					var connections: Dictionary = card_state["connections"]
					for zone_value in connections.keys():
						if int(connections[zone_value]) != enemy_idx:
							continue
						var zone := str(zone_value)
						var current_zone_value := 0
						if zone == "top":
							current_zone_value = int(card_state["top"])
						elif zone == "front":
							current_zone_value = int(card_state["front"])
						elif zone == "back":
							current_zone_value = int(card_state["back"])
						if current_zone_value > 0:
							result.append(player_id)
				return result

# То же, что _forecast_blockers_by, но возвращает карты стола (для сигнатур вида Array[Card]).
func _forecast_blockers(snapshot: Dictionary, enemy_idx: int) -> Array[Card]:
				var result: Array[Card] = []
				var nodes: Dictionary = snapshot["nodes"]
				for player_id in _forecast_blockers_by(snapshot["cards"], snapshot["player_order"], enemy_idx):
					var blocker: Card = nodes[player_id]
					result.append(blocker)
				return result

# Зеркало _is_multi_def_active_for_target на снимке карты.
func _forecast_is_multi_def_active(card_state: Dictionary, enemy_idx: int) -> bool:
				var connections: Dictionary = card_state.get("connections", {})
				if not bool(card_state.get("multi_def", false)) or connections.size() < 2:
					return false
				for existing_target in connections.values():
					if int(existing_target) != enemy_idx:
						return false
				return true

# Зеркало _has_raised_defense_connection на клоне: поднята только передняя защита, связь
# единственная и блокирует она этого врага одна.
func _forecast_has_raised_connection(card_state: Dictionary, enemy_idx: int, snapshot: Dictionary) -> bool:
				if not bool(card_state.get("raised", false)):
					return false
				var connections: Dictionary = card_state.get("connections", {})
				if connections.size() != 1 or not connections.has("front") or int(connections.get("front", -1)) != enemy_idx:
					return false
				var blockers := _forecast_blockers(snapshot, enemy_idx)
				return blockers.size() == 1 and blockers[0].get_instance_id() == int(card_state.get("id", 0))

# v191: карты-защитницы ГРУПП мультизащиты (зеркало _collect_multi_defense_attack_groups): мультизащита
# с ≥2 связями к РАЗНЫМ атакующим врагам, каждый из которых блокирует только она; без ловушек. Для них бой
# идёт по ветке группы: задняя защита ×2 всегда и одна контратака на удар.
func _forecast_group_defenders(cards: Dictionary, player_order: Array, enemy_order: Array) -> Dictionary:
				var result: Dictionary = {}
				for player_id_value in player_order:
					var player_id: int = int(player_id_value)
					if player_id == 0:
						continue
					var card_state: Dictionary = cards[player_id]
					var connections: Dictionary = card_state["connections"]
					if not bool(card_state["multi_def"]) or connections.size() < 2 or bool(card_state["booby"]):
						continue
					var seen: Dictionary = {}
					var participants := 0
					var invalid_group := false
					for zone in ["top", "front", "back"]:
						if not connections.has(zone) or int(card_state[zone]) <= 0:
							continue
						var enemy_idx := int(connections[zone])
						if enemy_idx < 0 or enemy_idx >= enemy_order.size():
							continue
						var enemy_id: int = int(enemy_order[enemy_idx])
						if enemy_id == 0 or not cards.has(enemy_id):
							continue
						var enemy_state: Dictionary = cards[enemy_id]
						if not bool(enemy_state["on_board"]) or int(enemy_state["attack"]) <= 0:
							continue
						if int(enemy_state["stun_turns"]) > 0 or bool(enemy_state["is_enraged"]):
							continue
						if seen.has(enemy_idx):
							invalid_group = true
							continue
						seen[enemy_idx] = true
						var blockers := _forecast_blockers_by(cards, player_order, enemy_idx)
						if blockers.size() != 1 or int(blockers[0]) != player_id:
							invalid_group = true
							continue
						participants += 1
					if not invalid_group and participants >= 2:
						result[player_id] = true
				return result

# v191: множество карт-защитниц групп мультизащиты (хранится в клоне, см. _forecast_board_snapshot).
func _forecast_snapshot_group(snapshot: Dictionary) -> Dictionary:
				var groups: Dictionary = snapshot.get("group_defenders", {})
				return groups

# v191: «ФОКУС»/«ВЕЕР» в прогнозе — сколько разных врагов карта бьёт контратакой в раунде,
# считая текущего. Порядок ударов в бою детерминирован по слотам, поэтому модель: сам враг плюс
# более ранние враги, к которым у карты есть связь и которые в этом раунде атакуют.
func _forecast_round_target_count(card_state: Dictionary, enemy_idx: int, snapshot: Dictionary) -> int:
				var count := 1
				var seen: Dictionary = {enemy_idx: true}
				var cards: Dictionary = snapshot["cards"]
				var enemy_order: Array = snapshot["enemy_order"]
				var connections: Dictionary = card_state.get("connections", {})
				for target_value in connections.values():
					var target_idx := int(target_value)
					if seen.has(target_idx) or target_idx >= enemy_idx or target_idx < 0 or target_idx >= enemy_order.size():
						continue
					seen[target_idx] = true
					var earlier_id: int = int(enemy_order[target_idx])
					if earlier_id == 0 or not cards.has(earlier_id):
						continue
					var earlier_state: Dictionary = cards[earlier_id]
					if int(earlier_state["attack"]) > 0 and int(earlier_state["stun_turns"]) <= 0:
						count += 1
				return count

# v191/v192: НАЧАЛЬНОЕ СОСТОЯНИЕ карты для прогноза — плоский клон (без Card) плюс лечение этого
# хода по правилам боя (BattleRules.heal_*): бонусы хилера, «ХИЛ ВСЕХ ЗАЩИТ» (75%), водяной щит
# на леченой передней/задней зоне, «вдохновение» (атака цели). Без duplicate(true).
# Treatment is resolved before enemy attacks in the real combat phase.
func _forecast_initial_state(card: Card, snapshot: Dictionary) -> Dictionary:
				var card_state := _forecast_card_state(snapshot, card)
				if card_state.is_empty():
					return {}
				var state := {
					"top": int(card_state["top"]), "front": int(card_state["front"]), "back": int(card_state["back"]),
					"dirty_top": bool(card_state["dirty_top"]), "dirty_front": bool(card_state["dirty_front"]), "dirty_back": bool(card_state["dirty_back"]),
					"water_shield_front": bool(card_state["ws_front"]), "water_shield_back": bool(card_state["ws_back"]),
					"shield_used": bool(card_state["shield_used"]),
					"attack": int(card_state["attack"]),
					"dead": false
				}
				var cards: Dictionary = snapshot["cards"]
				var card_id := card.get_instance_id()
				# v143: var amount выровнен на тело цикла — в v141 строка попала внутрь «if ...: continue» (мёртвая зона), отсюда «Identifier "amount" not declared» на 3205/3210/3214/3217. Формула (усиленный хил ×N из v141) не менялась.
				# v191: сама формула и все бонусы лечения — в BattleRules.heal_* (одно описание с боем).
				for connection in snapshot.get("heals", []):
					var source_id := int(connection["source"])
					var target_id := int(connection["target"])
					var source_is_card := source_id == card_id
					var target_is_card := target_id == card_id
					if not source_is_card and not target_is_card:
						continue
					if not cards.has(source_id) or not cards.has(target_id):
						continue
					var source_state: Dictionary = cards[source_id]
					var target_state: Dictionary = cards[target_id]
					var zone := str(connection["zone"])
					var inspire: int = BattleRulesScript.heal_inspire(source_state, target_state)
					if target_is_card and inspire > 0:
						state["attack"] = int(state["attack"]) + inspire
					# v145/v163: источник с «ХИЛ ВСЕХ ЗАЩИТ» лечит ВСЕ зоны цели по 75% (обратная связь — обычная).
					if bool(source_state["heal_all_zones"]) and not bool(connection["reverse"]):
						for zone_name in ["top", "front", "back"]:
							if int(target_state["def_" + zone_name]) > 0:
								_forecast_apply_heal_effect(state, target_is_card, source_is_card, zone_name, BattleRulesScript.heal_effect(source_state, target_state, zone_name, true))
						continue
					_forecast_apply_heal_effect(state, target_is_card, source_is_card, zone, BattleRulesScript.heal_effect(source_state, target_state, zone, false))
				return state

# v191: применить к клону прогноза эффект лечения одной зоны (BattleRules.heal_effect): прибавка
# зоне цели, чистка износа, водяной щит на передней/задней, отдача верхней защиты хилеру.
func _forecast_apply_heal_effect(state: Dictionary, target_is_card: bool, source_is_card: bool, zone: String, heal_fx: Dictionary) -> void:
				if target_is_card and state.has(zone):
					state[zone] = int(state[zone]) + int(heal_fx["target_delta"])
					state["dirty_" + zone] = false
					if bool(heal_fx["water_shield"]):
						state["water_shield_" + zone] = true
				if source_is_card and zone == "top" and int(heal_fx["source_top_delta"]) > 0:
					state["top"] = int(state["top"]) + int(heal_fx["source_top_delta"])
					state["dirty_top"] = false

func _forecast_is_card_dead(card: Card, state: Dictionary, snapshot: Dictionary) -> bool:
				var card_state := _forecast_card_state(snapshot, card)
				var connections: Dictionary = card_state.get("connections", {})
				if bool(card_state.get("multi_def", false)) and connections.size() >= 2:
					var has_active_defense := false
					for zone_variant in connections.keys():
						var zone := str(zone_variant)
						if state.has(zone) and int(state[zone]) > 0:
							has_active_defense = true
					return not has_active_defense
				for zone_variant in connections.keys():
					var zone := str(zone_variant)
					if state.has(zone) and int(state[zone]) <= 0:
						return true
				return false

func _forecast_get_selected_zone(card: Card, enemy_idx: int, state: Dictionary, hit_multiplier: int, snapshot: Dictionary) -> String:
				var card_state := _forecast_card_state(snapshot, card)
				var connections: Dictionary = card_state.get("connections", {})
				var active_zones: Array[String] = []
				if connections.has("front") and int(connections["front"]) == enemy_idx and int(state["front"]) > 0:
					active_zones.append("front")
				if connections.has("top") and int(connections["top"]) == enemy_idx and int(state["top"]) > 0:
					active_zones.append("top")
				if connections.has("back") and int(connections["back"]) == enemy_idx and int(state["back"]) > 0:
					active_zones.append("back")
				if active_zones.is_empty():
					return ""
				return active_zones[(hit_multiplier - 1) % active_zones.size()]

# v191: удар врага по защите в прогнозе — те же правила, что в бою (BattleRules.trap_roll /
# enemy_hit_steps / shield_absorbs): «Монстр», «каменная кожа», месть за стан, щит забега.
# trap — состояние ловушек мультиатаки врага (attempted) и исход последнего удара (avoids/counter).
func _forecast_apply_normal_hit(card: Card, enemy_idx: int, enemy_card: Card, state: Dictionary, hit_multiplier: int, snapshot: Dictionary, trap: Dictionary) -> String:
				var zone := _forecast_get_selected_zone(card, enemy_idx, state, hit_multiplier, snapshot)
				trap["avoids"] = false
				trap["counter"] = false
				if zone.is_empty():
					return ""
				var card_state := _forecast_card_state(snapshot, card)
				var enemy_state := _forecast_card_state(snapshot, enemy_card)
				var damage_multiplier: int = hit_multiplier
				# v158: «РАСПРЕДЕЛЕНИЕ» (танк) — множитель копится ПО ЗОНЕ: удар в ДРУГУЮ
				# защиту НЕ усиливается (прогноз повторяет правило реального боя).
				if bool(card_state.get("multi_spread", false)):
					var zone_hits: Dictionary = state.get("forecast_zone_hits", {})
					damage_multiplier = int(zone_hits.get(zone, 0)) + 1
					zone_hits[zone] = damage_multiplier
					state["forecast_zone_hits"] = zone_hits
				var trap_state: Dictionary = BattleRulesScript.trap_roll(card_state, true, bool(trap.get("attempted", false)), snapshot["balance"], true)
				trap["attempted"] = bool(trap_state["attempted"])
				trap["avoids"] = bool(trap_state["avoids"])
				trap["counter"] = bool(trap_state["counter"])
				if bool(trap_state["avoids"]):
					# v141: ловушка поглотила удар — водяной щит не тратится (как в бою).
					return zone
				var water_shield := (zone == "front" and bool(state["water_shield_front"])) or (zone == "back" and bool(state["water_shield_back"]))
				var in_group := _forecast_snapshot_group(snapshot).has(card.get_instance_id())
				var hit_steps: Dictionary = BattleRulesScript.enemy_hit_steps(enemy_state, card_state, zone, water_shield, damage_multiplier, in_group, snapshot["balance"])
				var damage: int = BattleRulesScript.damage_amount(float(hit_steps["base"]), hit_steps["steps"])
				if damage > 0 and not bool(state["shield_used"]) and BattleRulesScript.shield_absorbs(card_state):
					# v94: ЩИТ ЗАБЕГА — удар поглощается целиком (раз за бой).
					damage = 0
					state["shield_used"] = true
				state[zone] = int(state[zone]) - damage
				if zone != "top":
					state["water_shield_" + zone] = false
				return zone

func _forecast_apply_enraged_hit(card: Card, enemy_card: Card, state: Dictionary, snapshot: Dictionary) -> void:
				var zone := ""
				if int(state["top"]) > 0:
					zone = "top"
				elif int(state["front"]) > 0:
					zone = "front"
				elif int(state["back"]) > 0:
					zone = "back"
				if zone == "":
					return
				var card_state := _forecast_card_state(snapshot, card)
				var enemy_state := _forecast_card_state(snapshot, enemy_card)
				if card_state.is_empty() or enemy_state.is_empty():
					return
				# v125/v191: разъярённая атака — единое правило боя и прогноза (BattleRules.enraged_hit_steps):
				# множитель ярости из баланса (по умолчанию 1.0, как в бою), «каменная кожа», множитель зоны.
				var water_shield := (zone == "front" and bool(state["water_shield_front"])) or (zone == "back" and bool(state["water_shield_back"]))
				var hit_steps: Dictionary = BattleRulesScript.enraged_hit_steps(enemy_state, card_state, zone, water_shield, snapshot["balance"])
				var damage: int = BattleRulesScript.damage_amount(float(hit_steps["base"]), hit_steps["steps"])
				state[zone] = maxi(0, int(state[zone]) - damage)
				if zone != "top":
					state["water_shield_" + zone] = false

func _factorial_float(value: int) -> float:
				var result := 1.0
				for i in range(2, value + 1):
						result *= float(i)
				return result

func _append_attack_sequences(current: Array[int], counts: Array[int], total_length: int, blocker_count: int, output: Array[Dictionary]) -> void:
				if current.size() == total_length:
						for amount in counts:
							if amount <= 0:
								return
						var extras := maxi(0, total_length - blocker_count)
						var multiplicity := 1.0
						for amount in counts:
							multiplicity *= float(amount)
						var denominator := _factorial_float(total_length) * pow(float(blocker_count), float(extras))
						var probability := _factorial_float(extras) * multiplicity / denominator
						output.append({"sequence": current.duplicate(), "probability": probability})
						return

				for defender_index in range(blocker_count):
						current.append(defender_index)
						counts[defender_index] += 1
						_append_attack_sequences(current, counts, total_length, blocker_count, output)
						counts[defender_index] -= 1
						current.pop_back()

# v147: МЕМОИЗАЦИЯ ПОСЛЕДОВАТЕЛЬНОСТЕЙ АТАК. Полный перебор распределения
	# ударов по блокерам растёт ЭКСПОНЕНЦИАЛЬНО (3 блокера × 5 ударов = 243
	# варианта, 4 × 5 = 1024, ...), а вызывался для КАЖДОГО врага на КАЖДЫЙ
	# пересчёт прогноза боя (перетаскивание карт, каждый удар в фазе).
	# Последовательность зависит только от (blocker_count, hits) — считаем
	# ОДИН РАЗ за бой и кэшируем. Вызывающие коды результат только читают.
var _attack_sequences_cache: Dictionary = {}

func _get_attack_sequences(blocker_count: int, hits: int) -> Array[Dictionary]:
				var cache_key: int = (blocker_count << 8) | clampi(hits, 0, 255)
				if _attack_sequences_cache.has(cache_key):
						return _attack_sequences_cache[cache_key]
				var output: Array[Dictionary] = []
				if blocker_count <= 0:
						return output
				var total_length := maxi(blocker_count, hits)
				var current: Array[int] = []
				var counts: Array[int] = []
				for _i in range(blocker_count):
						counts.append(0)
				_append_attack_sequences(current, counts, total_length, blocker_count, output)
				_attack_sequences_cache[cache_key] = output
				return output

func _forecast_simulate_enemy_sequence(enemy_idx: int, enemy_card: Card, blockers: Array[Card], sequence: Array, initial_states: Dictionary, snapshot: Dictionary) -> Dictionary:
				# v192: states — плоские клоны состояния защитников; initial_states передаёт СВЕЖИЕ словари на
				# каждый сценарий × последовательность, поэтому повторных duplicate(true) нет.
				var states: Dictionary = {}
				for defender in blockers:
					if not is_instance_valid(defender):
						continue
					var defender_id := defender.get_instance_id()
					if initial_states.has(defender_id):
						var supplied_state: Dictionary = initial_states[defender_id]
						states[defender_id] = supplied_state
					else:
						states[defender_id] = _forecast_initial_state(defender, snapshot)
				var enemy_state := _forecast_card_state(snapshot, enemy_card)
				if enemy_state.is_empty():
					return {"states": states, "enemy_hp": 0}
				var balance: Dictionary = snapshot["balance"]
				var enemy_hp := int(enemy_state["defense"])
				var hits_per_target: Dictionary = {}
				var trap := {"attempted": false, "avoids": false, "counter": false}
				for defender_index_variant in sequence:
					if enemy_hp <= 0:
						break
					var defender_index := int(defender_index_variant)
					if defender_index < 0 or defender_index >= blockers.size():
						continue
					var defender: Card = blockers[defender_index]
					if not is_instance_valid(defender):
						continue
					var defender_id := defender.get_instance_id()
					if not states.has(defender_id):
						continue
					var state: Dictionary = states[defender_id]
					if bool(state.get("dead", false)) or _forecast_is_card_dead(defender, state, snapshot):
						state["dead"] = true
						continue

					var multiplier := int(hits_per_target.get(defender_id, 0)) + 1
					hits_per_target[defender_id] = multiplier
					var used_zone := _forecast_apply_normal_hit(defender, enemy_idx, enemy_card, state, multiplier, snapshot, trap)

					# In the real battle the defender counters immediately after every hit,
					# before the death check and before the next target in the shuffled list.
					# v191: контратака — те же правила, что в бою (BattleRules.counter_steps / counter_target_bonus /
					# raised_counter_steps): крит (ожидаемый), усиление контратаки, «ЗАРЯД»/«ВЕРЗИЛА», «ФОКУС»/«ВЕЕР»,
					# поднятая защита, мульти-контратака карты; ловушка без контратаки гасит её.
					var defender_state := _forecast_card_state(snapshot, defender)
					var counter_steps: Dictionary = BattleRulesScript.counter_steps(defender_state, int(state["attack"]), enemy_hp, balance, true)
					var counter: int = BattleRulesScript.damage_amount(float(counter_steps["base"]), counter_steps["steps"])
					counter += BattleRulesScript.counter_target_bonus(int(defender_state["same_target_bonus"]), int(defender_state["diff_target_bonus"]), _forecast_round_target_count(defender_state, enemy_idx, snapshot))
					if bool(trap["avoids"]) and not bool(trap["counter"]):
						counter = 0
					if used_zone == "front" and _forecast_has_raised_connection(defender_state, enemy_idx, snapshot) and counter > 0:
						var extra_steps: Dictionary = BattleRulesScript.raised_counter_steps(counter, balance)
						counter += BattleRulesScript.damage_amount(float(extra_steps["base"]), extra_steps["steps"])
					var in_group := _forecast_snapshot_group(snapshot).has(defender_id)
					var player_hits: int = 1 if in_group else maxi(1, int(defender_state["max_attacks"]))   # группа мультизащиты контратакует один раз на удар
					for _player_hit in range(player_hits):
						if enemy_hp <= 0:
							break
						enemy_hp = maxi(0, enemy_hp - counter)
					state["dead"] = _forecast_is_card_dead(defender, state, snapshot)
					if enemy_hp <= 0:
						# v131: смерть врага от КОНТРАТАКИ — грязь только на защите,
						# которая его убила (зеркало _kill_enemy_card).
						var killer_id := defender.get_instance_id()
						if states.has(killer_id) and used_zone != "":
							var killer_state: Dictionary = states[killer_id]
							if not bool(killer_state.get("dead", false)):
								killer_state["dirty_" + used_zone] = true
								if used_zone == "front" or used_zone == "back":
									killer_state["water_shield_" + used_zone] = false

				return {"states": states, "enemy_hp": enemy_hp}

func _merge_forecast_scenarios(source_scenarios: Array[Dictionary]) -> Array[Dictionary]:
				var merged: Dictionary = {}
				for scenario in source_scenarios:
					# v192: в ключ добавлены потраченный щит забега и атака сценария («вдохновение»)
					var key := "%d|%d|%d|%s|%s|%s|%s|%s|%s|%s|%d" % [
						int(scenario["top"]), int(scenario["front"]), int(scenario["back"]),
						str(bool(scenario["dead"])), str(bool(scenario.get("dirty_top", false))),
						str(bool(scenario.get("dirty_front", false))), str(bool(scenario.get("dirty_back", false))),
						str(bool(scenario.get("water_shield_front", false))), str(bool(scenario.get("water_shield_back", false))),
						str(bool(scenario.get("shield_used", false))), int(scenario.get("attack", 0))
					]
					if merged.has(key):
						var existing: Dictionary = merged[key]
						existing["probability"] = float(existing["probability"]) + float(scenario["probability"])
						merged[key] = existing
					else:
						merged[key] = scenario.duplicate()   # v192: плоский словарь — достаточно поверхностной копии
				var result: Array[Dictionary] = []
				for scenario_variant in merged.values():
					var scenario: Dictionary = scenario_variant
					result.append(scenario)
				return result

func _get_flank_source_for_enemy(enemy_card: Card) -> Card:
				for connection in flank_connections:
						if connection.get("target") == enemy_card:
							return connection.get("source")
				return null

func _forecast_top_is_dirty_after_heal(card: Card) -> bool:
				var dirty := card.is_dirty_top
				for connection in heal_connections:
						if connection.get("is_reverse", false) or str(connection.get("type", "")) != "top":
							continue
						if connection.get("source") == card or connection.get("target") == card:
							dirty = false
				return dirty

# v191: урон фланга — то же правило, что в бою (BattleRules.flank_steps): коэффициент фланга,
# «Двойной фланг» ×2, множитель связи источника; атака источника — из клона (с «вдохновлением»).
func _forecast_flank_damage(enemy_card: Card, simulated_states: Dictionary, snapshot: Dictionary) -> int:
				var source := _get_flank_source_for_enemy(enemy_card)
				if not is_instance_valid(source) or not source.is_on_board or not (source.get_parent() is Slot):
					return 0
				var source_state := _forecast_card_state(snapshot, source)
				if source_state.is_empty():
					return 0
				var source_id := source.get_instance_id()
				var source_sim := _forecast_initial_state(source, snapshot)
				if source_sim.is_empty():
					return 0
				if simulated_states.has(source_id):
					var supplied_state: Dictionary = simulated_states[source_id]
					source_sim = supplied_state
				if bool(source_sim.get("dead", false)) or int(source_sim.get("top", 0)) <= 0:
					return 0
				if bool(source_sim.get("dirty_top", false)):
					return 0
				var flank_steps: Dictionary = BattleRulesScript.flank_steps(int(source_sim["attack"]), source_state, snapshot["balance"])
				return BattleRulesScript.damage_amount(float(flank_steps["base"]), flank_steps["steps"])

func _get_enemy_hp_forecast(selected: Card, enemy_idx: int) -> Dictionary:
				# v192: кэш по подписи стола + выделенная карта + враг; сброс — в _clear_interaction_forecast.
				var empty := {"values": {}, "death": 0.0, "flank_death": 0.0, "affected": false}
				var enemy_card: Card = enemy_slots[enemy_idx].current_card
				if not is_instance_valid(enemy_card) or enemy_card.current_defense <= 0:
					return empty
				var selected_id: int = selected.get_instance_id() if is_instance_valid(selected) else 0
				var cache_key := "%s|H|%d|%d" % [_forecast_board_signature(), selected_id, enemy_idx]
				if _forecast_cache.has(cache_key):
					var cached: Dictionary = _forecast_cache[cache_key]
					return cached
				var computed := _compute_enemy_hp_forecast(selected, enemy_idx)
				_forecast_store(cache_key, computed)
				return computed

# v192: сам расчёт прогноза HP врага (вызывается один раз на подпись стола).
func _compute_enemy_hp_forecast(selected: Card, enemy_idx: int) -> Dictionary:
				var result := {"values": {}, "death": 0.0, "flank_death": 0.0, "affected": false}
				var enemy_card: Card = enemy_slots[enemy_idx].current_card
				if not is_instance_valid(enemy_card) or enemy_card.current_defense <= 0:
					return result
				var snapshot := _forecast_board_snapshot()
				var balance: Dictionary = snapshot["balance"]

				var flank_source := _get_flank_source_for_enemy(enemy_card)
				var selected_is_flanker := flank_source == selected
				var blockers := _forecast_blockers(snapshot, enemy_idx)
				var focused_defender: Card = null
				for candidate in blockers:
					if _forecast_is_multi_def_active(_forecast_card_state(snapshot, candidate), enemy_idx):
						focused_defender = candidate
						break
				if focused_defender != null:
					blockers.clear()
					blockers.append(focused_defender)
				var selected_is_blocker := blockers.has(selected)
				# v196: оглушительница разъярённого врага — участник прогноза его HP (контратака), даже когда
				# она не блокирует этого врага (связана с другими врагами): раньше прогноз отвечал «без изменений»,
				# а враг в бою получал урон от контратаки (F9 parity давал FAIL на доске с яростью).
				var enemy_stunner_id := int(_forecast_card_state(snapshot, enemy_card).get("stunner_id", 0))
				var selected_is_enraged_stunner := enemy_stunner_id != 0 and is_instance_valid(selected) and selected.get_instance_id() == enemy_stunner_id
				if not selected_is_blocker and not selected_is_flanker and not selected_is_enraged_stunner:
					return result

				# Flank damage still resolves for an unblocked enemy: the breakthrough
				# check is performed only after the flank phase now.

				var enemy_state := _forecast_card_state(snapshot, enemy_card)
				var base_hp := int(enemy_state["defense"])
				var attack_sequences: Array[Dictionary] = []
				var fixed_states: Dictionary = {}
				var stunner_id := int(enemy_state["stunner_id"])
				var stunner_state: Dictionary = {}
				if stunner_id != 0 and bool(enemy_state["is_enraged"]) and snapshot["cards"].has(stunner_id):
					stunner_state = snapshot["cards"][stunner_id]
				var use_enraged_attack := int(enemy_state["attack"]) > 0 and int(enemy_state["stun_turns"]) <= 0 and not stunner_state.is_empty() and (int(stunner_state["top"]) > 0 or int(stunner_state["front"]) > 0 or int(stunner_state["back"]) > 0)

				if use_enraged_attack:
					var enraged_stunner: Card = snapshot["nodes"][stunner_id]
					if selected != enraged_stunner and not selected_is_flanker:
						return result
					var stunner_sim := _forecast_initial_state(enraged_stunner, snapshot)
					_forecast_apply_enraged_hit(enraged_stunner, enemy_card, stunner_sim, snapshot)
					stunner_sim["dead"] = _forecast_is_card_dead(enraged_stunner, stunner_sim, snapshot)
					fixed_states[stunner_id] = stunner_sim
					# v191: контратака оглушительницы — то же правило, что в бою (BattleRules.enraged_counter_steps).
					var counter_steps: Dictionary = BattleRulesScript.enraged_counter_steps(_forecast_card_state(snapshot, enraged_stunner), balance)
					base_hp = maxi(0, base_hp - BattleRulesScript.damage_amount(float(counter_steps["base"]), counter_steps["steps"]))
					attack_sequences.append({"sequence": [], "probability": 1.0})
				elif int(enemy_state["attack"]) > 0 and int(enemy_state["stun_turns"]) <= 0 and not blockers.is_empty():
					attack_sequences = _get_attack_sequences(blockers.size(), int(enemy_state["max_attacks"]))
				else:
					attack_sequences.append({"sequence": [], "probability": 1.0})

				var values: Dictionary = {}
				var death_probability := 0.0
				var flank_death_probability := 0.0
				for attack_outcome in attack_sequences:
					var hp_after_attack := base_hp
					var simulated_states: Dictionary = fixed_states
					if not attack_outcome["sequence"].is_empty():
						var initial_states: Dictionary = {}
						for defender in blockers:
							initial_states[defender.get_instance_id()] = _forecast_initial_state(defender, snapshot)
						var simulation := _forecast_simulate_enemy_sequence(enemy_idx, enemy_card, blockers, attack_outcome["sequence"], initial_states, snapshot)
						hp_after_attack = int(simulation["enemy_hp"])
						simulated_states = simulation["states"]
					var flank_damage := _forecast_flank_damage(enemy_card, simulated_states, snapshot)
					var hp_value := maxi(0, hp_after_attack - flank_damage)
					var probability := float(attack_outcome["probability"])
					values[hp_value] = float(values.get(hp_value, 0.0)) + probability
					if hp_value <= 0:
						death_probability += probability
					if hp_after_attack > 0 and flank_damage >= hp_after_attack:
						flank_death_probability += probability

				result["values"] = values
				result["death"] = death_probability
				result["flank_death"] = flank_death_probability
				result["affected"] = values.size() > 1 or (not values.is_empty() and int(values.keys()[0]) != enemy_card.current_defense)
				return result

func _get_card_defense_forecast(card: Card) -> Dictionary:
				# v192: кэш по подписи стола + id карты (см. _forecast_board_signature); сброс — в _clear_interaction_forecast.
				if not is_instance_valid(card) or card.is_enemy_card or not card.is_on_board:
					return {"values": {}, "dirty_zones": [], "dead": false, "affected": false, "death_probability": 0.0}
				var cache_key := "%s|D|%d" % [_forecast_board_signature(), card.get_instance_id()]
				if _forecast_cache.has(cache_key):
					var cached: Dictionary = _forecast_cache[cache_key]
					return cached
				var computed := _compute_card_defense_forecast(card)
				_forecast_store(cache_key, computed)
				return computed

# v192: сам расчёт прогноза защиты карты (вызывается один раз на подпись стола).
func _compute_card_defense_forecast(card: Card) -> Dictionary:
				var result := {"values": {}, "dirty_zones": [], "dead": false, "affected": false, "death_probability": 0.0}
				if not is_instance_valid(card) or card.is_enemy_card or not card.is_on_board:
					return result
				var snapshot := _forecast_board_snapshot()
				var balance: Dictionary = snapshot["balance"]
				var card_id := card.get_instance_id()

				var initial := _forecast_initial_state(card, snapshot)
				if initial.is_empty():
					return result
				# v192: сценарий = плоский клон состояния + вероятность (без duplicate(true))
				initial["probability"] = 1.0
				var scenarios: Array[Dictionary] = [initial]
				var affected := false
				for enemy_idx in range(enemy_slots.size()):
					var enemy_card: Card = enemy_slots[enemy_idx].current_card
					if not is_instance_valid(enemy_card):
						continue
					var enemy_state := _forecast_card_state(snapshot, enemy_card)
					if enemy_state.is_empty() or int(enemy_state["attack"]) <= 0 or int(enemy_state["stun_turns"]) > 0:
						continue
					var stunner_id := int(enemy_state["stunner_id"])
					var stunner_state: Dictionary = {}
					if stunner_id != 0 and bool(enemy_state["is_enraged"]) and snapshot["cards"].has(stunner_id):
						stunner_state = snapshot["cards"][stunner_id]
					if not stunner_state.is_empty() and (int(stunner_state["top"]) > 0 or int(stunner_state["front"]) > 0 or int(stunner_state["back"]) > 0):
						if stunner_id != card_id:
							continue
						affected = true
						for scenario in scenarios:
							if not bool(scenario["dead"]):
								var state := scenario.duplicate()   # v192: плоский клон
								_forecast_apply_enraged_hit(card, enemy_card, state, snapshot)
								state["dead"] = _forecast_is_card_dead(card, state, snapshot)
								for stat_key in ["top", "front", "back", "dirty_top", "dirty_front", "dirty_back", "water_shield_front", "water_shield_back", "shield_used", "dead"]:
									scenario[stat_key] = state[stat_key]
						continue

					var blockers := _forecast_blockers(snapshot, enemy_idx)
					if blockers.is_empty():
						continue
					var focused_defender: Card = null
					for candidate in blockers:
						if _forecast_is_multi_def_active(_forecast_card_state(snapshot, candidate), enemy_idx):
							focused_defender = candidate
							break
					if focused_defender != null:
						if focused_defender != card:
							continue
						blockers.clear()
						blockers.append(focused_defender)
					elif not blockers.has(card):
						continue

					affected = true
					var sequences := _get_attack_sequences(blockers.size(), int(enemy_state["max_attacks"]))
					var next_scenarios: Array[Dictionary] = []
					for scenario in scenarios:
						for attack_outcome in sequences:
							var initial_states: Dictionary = {}
							for defender in blockers:
								var defender_id := defender.get_instance_id()
								if defender == card:
									initial_states[defender_id] = scenario.duplicate()   # v192: плоский клон (без duplicate(true))
								else:
									initial_states[defender_id] = _forecast_initial_state(defender, snapshot)
							var simulation := _forecast_simulate_enemy_sequence(enemy_idx, enemy_card, blockers, attack_outcome["sequence"], initial_states, snapshot)
							var simulated_states: Dictionary = simulation["states"]
							var next_state: Dictionary = simulated_states[card_id] if simulated_states.has(card_id) else initial_states[card_id]
							next_state.erase("forecast_zone_hits")
							next_state["probability"] = float(scenario["probability"]) * float(attack_outcome["probability"])
							next_scenarios.append(next_state)
					scenarios = _merge_forecast_scenarios(next_scenarios)

				for connection in flank_connections:
					if connection.get("source") == card:
						affected = true
						break
				if not affected and heal_connections.is_empty():
					return result

				var zone_names: Array[String] = ["top", "front", "back"]
				var original_values := {"top": card.current_top, "front": card.current_front, "back": card.current_back}
				var projected_values: Dictionary = {}
				var projected_dirty: Array[String] = []
				var death_probability := 0.0
				for scenario in scenarios:
					if bool(scenario.get("dead", false)):
						death_probability += float(scenario.get("probability", 0.0))
				for zone in zone_names:
					var outcomes: Dictionary = {}
					var dirty_probability := 0.0
					for scenario in scenarios:
						var value := maxi(0, int(scenario[zone]))
						var probability := float(scenario["probability"])
						outcomes[value] = float(outcomes.get(value, 0.0)) + probability
						if bool(scenario.get("dirty_" + zone, false)):
							dirty_probability += probability
					var display_value: Variant = _get_single_or_random_forecast_value(outcomes)
					if display_value == null:
						continue
					var changed := outcomes.size() > 1 or int(outcomes.keys()[0]) != int(original_values[zone])
					if changed or dirty_probability > 0.0001:
						projected_values[zone] = display_value
					if dirty_probability > 0.0001:
						projected_dirty.append(zone)

				# If a flank strike finishes an enemy after its attack sequence, all other
				# surviving defenses still linked to that enemy become dirty in the real
				# _kill_enemy_card() flow. Reflect that in the selected card's preview too.
				var card_state := _forecast_card_state(snapshot, card)
				var card_connections: Dictionary = card_state.get("connections", {})
				for enemy_idx in range(enemy_slots.size()):
					var linked_enemy: Card = enemy_slots[enemy_idx].current_card
					if not is_instance_valid(linked_enemy):
						continue
					var flank_source := _get_flank_source_for_enemy(linked_enemy)
					if not is_instance_valid(flank_source) or flank_source == card:
						continue
					var linked_blockers := _forecast_blockers(snapshot, enemy_idx)
					if not linked_blockers.has(card):
						continue
					var linked_hp_forecast := _get_enemy_hp_forecast(card, enemy_idx)
					if float(linked_hp_forecast.get("flank_death", 0.0)) <= 0.0001:
						continue
					for zone_variant in card_connections.keys():
						var linked_zone := str(zone_variant)
						if int(card_connections[zone_variant]) != enemy_idx:
							continue
						if not projected_dirty.has(linked_zone):
							projected_dirty.append(linked_zone)
						if not projected_values.has(linked_zone):
							projected_values[linked_zone] = int(card.get("current_" + linked_zone))

				result["values"] = projected_values
				result["dirty_zones"] = projected_dirty
				result["death_probability"] = death_probability
				result["dead"] = death_probability >= 0.999
				result["affected"] = affected or not projected_values.is_empty() or not projected_dirty.is_empty()
				return result

func _get_enemy_hp_forecast_participant(enemy_idx: int, enemy_card: Card) -> Card:
				if not is_instance_valid(enemy_card):
						return null
				if enemy_card.is_enraged and enemy_card.current_attack > 0 and enemy_card.stun_turns <= 0 and is_instance_valid(enemy_card.grudge_stunner):
						var stunner := enemy_card.grudge_stunner
						if stunner.current_top > 0 or stunner.current_front > 0 or stunner.current_back > 0:
							return stunner
				var blockers := _get_blockers_for(enemy_idx)
				for candidate in blockers:
						if _is_multi_def_active_for_target(candidate, enemy_idx):
							return candidate
				if not blockers.is_empty():
						return blockers[0]
				return _get_flank_source_for_enemy(enemy_card)

func _apply_enemy_hp_forecast(enemy_card: Card, hp_forecast: Dictionary) -> void:
				if not is_instance_valid(enemy_card) or not bool(hp_forecast.get("affected", false)):
						return
				var hp_outcomes: Dictionary = hp_forecast.get("values", {})
				var display_value: Variant = _get_single_or_random_forecast_value(hp_outcomes)
				if display_value == null:
						return
				var values := {"hp": display_value}
				var forecast_dead := float(hp_forecast.get("death", 0.0)) >= 0.999
				_apply_card_forecast(enemy_card, values, [], forecast_dead)

func _apply_all_forecasts_for_current_state(drag_visual: Card = null, drag_source: Card = null, drag_zone: String = "", action_type: String = "") -> void:
				for player_slot in player_slots:
						var player_card: Card = player_slot.current_card
						if not is_instance_valid(player_card):
							continue
						var card_forecast := _get_card_defense_forecast(player_card)
						if bool(card_forecast.get("affected", false)):
							var values: Dictionary = card_forecast.get("values", {})
							var dirty: Array = card_forecast.get("dirty_zones", [])
							var forecast_dead := bool(card_forecast.get("dead", false))
							_apply_card_forecast(player_card, values, dirty, forecast_dead)

				# The built-in drag preview is a separate duplicated Card Control, not the
				# board card. Always feed it a complete stat snapshot (including unchanged
				# values) and then overlay any projected changes. Otherwise it can look as
				# if forecasts only work on cards that remain in the board tree.
				if is_instance_valid(drag_source):
						if not is_instance_valid(drag_visual) and is_instance_valid(drag_source._active_drag_preview):
							drag_visual = drag_source._active_drag_preview
				if is_instance_valid(drag_source) and is_instance_valid(drag_visual):
						drag_visual.visible = true
						drag_visual.modulate = Color(1.0, 1.0, 1.0, 0.52)
						var source_forecast := _get_card_defense_forecast(drag_source)
						var drag_values: Dictionary = {
							"top": drag_source.current_top,
							"front": drag_source.current_front,
							"back": drag_source.current_back,
							"hp": drag_source.current_defense
						}
						var projected: Dictionary = source_forecast.get("values", {})
						for stat_key in projected.keys():
							drag_values[stat_key] = projected[stat_key]
						var preview_dirty: Array = []
						for zone_name in ["top", "front", "back"]:
							var actual_dirty := drag_source.is_dirty_top if zone_name == "top" else (drag_source.is_dirty_front if zone_name == "front" else drag_source.is_dirty_back)
							var forecast_values: Dictionary = source_forecast.get("values", {})
							if forecast_values.has(zone_name):
								if source_forecast.get("dirty_zones", []).has(zone_name):
									preview_dirty.append(zone_name)
							elif actual_dirty:
								preview_dirty.append(zone_name)
						_apply_card_forecast(drag_visual, drag_values, preview_dirty, bool(source_forecast.get("dead", false)))
						var preview_zone := "top" if action_type == "heal" else drag_zone
						if preview_zone in ["top", "front", "back"] and drag_visual.has_method("set_drag_interaction_preview"):
							drag_visual.call("set_drag_interaction_preview", preview_zone)

				for enemy_idx in range(enemy_slots.size()):
						var enemy_card: Card = enemy_slots[enemy_idx].current_card
						if not is_instance_valid(enemy_card):
							continue
						var participant := _get_enemy_hp_forecast_participant(enemy_idx, enemy_card)
						if not is_instance_valid(participant):
							continue
						var hp_forecast := _get_enemy_hp_forecast(participant, enemy_idx)
						_apply_enemy_hp_forecast(enemy_card, hp_forecast)

func _update_combat_forecast(card: Card) -> void:
				_clear_combat_forecast()
				if not is_instance_valid(card) or card.is_enemy_card or not card.is_on_board:
						return
				var card_forecast := _get_card_defense_forecast(card)
				if bool(card_forecast.get("affected", false)):
						var projected_values: Dictionary = card_forecast.get("values", {})
						var projected_dirty: Array = card_forecast.get("dirty_zones", [])
						_apply_card_forecast(card, projected_values, projected_dirty, bool(card_forecast.get("dead", false)))
				for enemy_idx in range(enemy_slots.size()):
						var enemy_card: Card = enemy_slots[enemy_idx].current_card
						if not is_instance_valid(enemy_card):
							continue
						var hp_forecast := _get_enemy_hp_forecast(card, enemy_idx)
						_apply_enemy_hp_forecast(enemy_card, hp_forecast)

func _update_all_combat_forecasts() -> void:
				_clear_combat_forecast()
				_apply_all_forecasts_for_current_state()

func _raise_for_animation(card: Card) -> Dictionary:
				# Capture the rendered canvas position before changing parent or top_level.
				var orig_parent := card.get_parent()
				var saved_global := card.global_position
				var saved_scale := card.scale
				var saved_rotation := card.rotation
				if orig_parent != null:
						orig_parent.remove_child(card)
				add_child(card)
				card.top_level = true
				card.z_as_relative = false
				# The flying card must pass in front of every board card, including cards
				# whose path crosses another active healer.
				card.z_index = 4096
				card.global_position = saved_global
				card.visible = true
				card.scale = saved_scale
				card.rotation = saved_rotation
				return {"parent": orig_parent, "pos": saved_global, "scale": saved_scale, "rotation": saved_rotation}

func _restore_after_animation(card: Card, ctx: Dictionary, target_slot: Slot = null) -> void:
				if card.get_parent() != null:
						card.get_parent().remove_child(card)
				var par = target_slot if target_slot != null else ctx.get("parent")
				if par != null:
						par.add_child(card)
				else:
						add_child(card)
				card.top_level = false
				card.z_as_relative = true
				card.z_index = 0
				card.position = Vector2.ZERO
				card.scale = Vector2.ONE
				card.rotation = 0.0

# ========== DRAG ==========

func _on_card_drag_started(_card: Card) -> void:
				_cancel_water_shield_targeting()
				_cancel_cleanse_targeting()
				_clear_zone_action()
				# v71: снятие выделения (с полным пересчётом прогноза боя) — ОТЛОЖЕННО:
				# в первый кадр перетаскивания не попадает тяжёлая пересборка, и карта
				# больше не «прилипает» к слоту в самом начале переноса.
				call_deferred("_deselect_card")
				_update_lines_and_auras()

func _on_card_drag_ended(_card: Card) -> void:
				_update_lines_and_auras()

# ========== STAN ==========

func _has_all_defenses_connected(card: Card) -> bool:
				if card.data.def_top > 0 and not card.connections.has("top"): return false
				if card.data.def_front > 0 and not card.connections.has("front"): return false
				if card.data.def_back > 0 and not card.connections.has("back"): return false
				return true


func _update_global_stan_button() -> void:
				# v38: КНОПКА СТАНА УБРАНА — перк работает автоматически. Функция
				# сохранена под прежним именем: все места обновления состояния просто
				# подчищают оставшиеся кнопки (например, после отката сохранения).
				for p_slot in player_slots:
						var card: Card = p_slot.current_card
						if not is_instance_valid(card):
							continue
						var button_root: Control = card.get_node_or_null("BattleStunActionButton") as Control
						if is_instance_valid(button_root):
							button_root.queue_free()

func _remove_card_stan_button(card: Card) -> void:
				if not is_instance_valid(card):
						return
				var button_root := card.get_node_or_null("BattleStunActionButton")
				if is_instance_valid(button_root):
						button_root.queue_free()

func _is_stun_suspended(enemy_card: Card) -> bool:
				# v38: стан карты ПРИОСТАНОВЛЕН, если у неё появилась связь: запись о
				# стане сохранена (возобновится, когда связь снимут), но stun_turns = 0.
				if not is_instance_valid(enemy_card) or not is_instance_valid(enemy_card.grudge_stunner):
						return false
				var slot := enemy_card.get_parent() as Slot
				if slot == null:
						return false
				var enemy_index := enemy_slots.find(slot)
				if enemy_index < 0:
						return false
				return enemy_card.grudge_stunner.stunned_enemies.has(enemy_index) and enemy_card.stun_turns <= 0

func _check_stan_validity() -> void:
				# v38: перк СТАН работает АВТОМАТИЧЕСКИ (кнопка стана убрана):
				# как только у карты со СТАНОМ заполнены все требуемые защиты
				# (все связи на месте), застанены ВСЕ не нейтрализованные карты
				# противника (без связей, не AUTO_TARGET, с атакой).
				#   - у застаненной карты появилась СВЯЗЬ -> её стан ПРИОСТАНАВЛИВАЕТСЯ
				#     (карта снова может действовать);
				#   - связь сняли -> стан ВОЗОБНОВЛЯЕТСЯ (запись сохранялась);
				#   - условие на стороне стунера пропало -> стан снимается полностью.
				for p_slot in player_slots:
						var pc = p_slot.current_card
						if not is_instance_valid(pc) or pc.data == null or not pc.data.card_traits.has(CardData.CardTrait.STAN_ALL):
							continue
						var stunner_ready := _has_all_defenses_connected(pc)
						var changed := false
						for e_idx in range(enemy_slots.size()):
							var ec = enemy_slots[e_idx].current_card
							if not is_instance_valid(ec) or ec.data == null:
								continue
							var is_stunned_by_pc: bool = pc.stunned_enemies.has(e_idx) and ec.grudge_stunner == pc
							var enemy_free: bool = ec.connections.is_empty()
							var enemy_neutralized: bool = ec.data.card_traits.has(CardData.CardTrait.AUTO_TARGET) or ec.current_attack <= 0 or not _get_blockers_for(e_idx).is_empty()
							var should_stun: bool = stunner_ready and enemy_free and not enemy_neutralized
							if should_stun and not is_stunned_by_pc:
								if not pc.stunned_enemies.has(e_idx):
									pc.stunned_enemies.append(e_idx)
								ec.stun_turns = 1
								ec.grudge_stunner = pc
								ec.is_enraged = false
								ec.set_status("STUN", Color(0.6, 0.4, 1.0))
								ec.update_stats()
								changed = true
							elif is_stunned_by_pc and not should_stun:
								if enemy_free:
									# Стунер больше не готов (или карта нейтрализована) —
									# стан снимается ПОЛНОСТЬЮ.
									pc.stunned_enemies.erase(e_idx)
									ec.stun_turns = 0
									ec.grudge_stunner = null
									ec.is_enraged = false
									ec.set_status("", Color.WHITE)
									ec.update_stats()
									changed = true
								else:
									# У застаненной карты появилась связь — стан
									# ПРИОСТАНОВЛЕН (запись остаётся, возобновится).
									ec.stun_turns = 0
									ec.set_status("", Color.WHITE)
									ec.update_stats()
									changed = true
							elif is_stunned_by_pc and should_stun and ec.stun_turns <= 0:
								# Связь у застаненной карты снята — стан ВОЗОБНОВЛЯЕТСЯ.
								ec.stun_turns = 1
								ec.set_status("STUN", Color(0.6, 0.4, 1.0))
								ec.update_stats()
								changed = true
						if changed and pc.stunned_enemies.size() > 0:
							pc.gain_action_experience("stun")
							log_lbl.text = LocX.t("stun_d_enemies_stunned") % pc.stunned_enemies.size()
				_update_global_stan_button()

# ========== ЯРОСТЬ ==========

func _enraged_attack(e_card: Card, stunner: Card) -> void:
				var slot_p = stunner.get_parent() as Slot
				if slot_p == null: return

				var original_pos = e_card.global_position
				e_card.top_level = true
				e_card.global_position = original_pos
				e_card.z_index = 200
				# v166: атакуемая карта (оглушительница) — ПОВЕРХ остальных карт стола на
				# время выпада разъярённого (как защитница в обычной атаке врага, v131).
				var stunner_prev_z := stunner.z_index
				stunner.z_index = 190

				e_card.play_card_sfx("attack", "attack")

				var ti = _anim_tween()
				ti.tween_property(e_card, "global_position", stunner.global_position, _scaled_attack_animation_time(0.2)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
				await ti.finished

				stunner.play_card_sfx("hit", "hit")

				# v125: стан ОТ КАРТЫ игрока убирает двойной урон (отзыв): разъярённая
				# карта направляет удар на свою оглушительницу, но бьёт её обычным уроном
				# (перенаправление остаётся). Множитель по умолчанию — 1.0.
				# v114: КАМЕННАЯ КОЖА (dmg_cut). v191: разъярённая атака — единое правило боя и прогноза
				# (BattleRules.enraged_hit_steps): ярость, «каменная кожа», множитель зоны (водяной щит);
				# без «Монстра», кустов и мести. Шаги и их порядок — прежние.
				var enemy_state: Dictionary = _rules_card_state(e_card)
				var stunner_state: Dictionary = _rules_card_state(stunner)
				var damage_balance: Dictionary = _combat_balance()
				var actual_dmg := 0
				var used_zone := ""
				var calculation: Dictionary = {}
				if stunner.current_top > 0:
					used_zone = "top"
					var top_steps: Dictionary = BattleRulesScript.enraged_hit_steps(enemy_state, stunner_state, "top", false, damage_balance)
					calculation = BattleRulesScript.calculate_damage(float(top_steps["base"]), top_steps["steps"])
					actual_dmg = int(calculation["amount"])
					stunner.current_top = max(0, stunner.current_top - actual_dmg)
				elif stunner.current_front > 0:
					used_zone = "front"
					var front_steps: Dictionary = BattleRulesScript.enraged_hit_steps(enemy_state, stunner_state, "front", stunner.is_water_shield_front, damage_balance)
					calculation = BattleRulesScript.calculate_damage(float(front_steps["base"]), front_steps["steps"])
					actual_dmg = int(calculation["amount"])
					stunner.current_front = max(0, stunner.current_front - actual_dmg)
					_consume_water_shield(stunner, "front")
				elif stunner.current_back > 0:
					used_zone = "back"
					var back_steps: Dictionary = BattleRulesScript.enraged_hit_steps(enemy_state, stunner_state, "back", stunner.is_water_shield_back, damage_balance)
					calculation = BattleRulesScript.calculate_damage(float(back_steps["base"]), back_steps["steps"])
					actual_dmg = int(calculation["amount"])
					stunner.current_back = max(0, stunner.current_back - actual_dmg)
					_consume_water_shield(stunner, "back")

				if actual_dmg > 0 and used_zone != "":
						_spawn_dmg_text(_card_stat_center(stunner, used_zone), actual_dmg, false, true)
						_record_damage_event(e_card, stunner, used_zone, LocX.t("fierce_attack"), calculation, actual_dmg)

				stunner.update_stats()
				if actual_dmg > 0:
						stunner.gain_action_experience("player_damaged")

				# v191: контратака оглушительницы — единое правило боя и прогноза (BattleRules.enraged_counter_steps).
				var counter_steps: Dictionary = BattleRulesScript.enraged_counter_steps(stunner_state, _combat_balance())
				var counter_calculation := BattleRulesScript.calculate_damage(float(counter_steps["base"]), counter_steps["steps"])
				var counter := int(counter_calculation["amount"])
				_kill_bonus_note_suppressed_counter(stunner)   # v181
				if counter > 0:
						e_card.current_defense -= counter
						stunner.gain_action_experience("counter_attack")
						stunner.gain_action_experience("enemy_damaged")
						e_card.update_stats()
						_spawn_dmg_text(_card_stat_center(e_card, "hp"), counter)
						_record_damage_event(stunner, e_card, "hp", LocX.t("counterattack"), counter_calculation, counter)

				var tout = _anim_tween()
				tout.tween_property(e_card, "global_position", original_pos, _scaled_attack_animation_time(0.3)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				await tout.finished
				e_card.top_level = false
				e_card.position = Vector2.ZERO
				e_card.scale = Vector2.ONE
				e_card.z_index = 0
				# v166: возврат z оглушительницы после анимации атаки.
				if is_instance_valid(stunner):
					stunner.z_index = stunner_prev_z

				e_card.is_enraged = false
				e_card.grudge_stunner = null
				e_card.update_stats()
				e_card.set_status("", Color.WHITE)

				if stunner.current_top <= 0 and stunner.current_front <= 0 and stunner.current_back <= 0:
						_kill_player_card(stunner, slot_p)

				if e_card.current_defense <= 0:
						var des = e_card.get_parent() as Slot
						if des:
							if counter > 0:
								stunner.gain_action_experience("enemy_killed")
							_kill_enemy_card(e_card, des, null, stunner)   # v181: убийца — оглушительница

# ========== АВТОЦЕЛЬ ==========

func _assign_auto_target(e_card: Card, e_slot: Slot) -> void:
				var e_idx := enemy_slots.find(e_slot)
				var valid_targets: Array[Dictionary] = []
				for p_slot in player_slots:
						var candidate_card: Card = p_slot.current_card
						if candidate_card == null or not candidate_card.can_add_connection():
							continue
						var defs: Array[String] = []
						if candidate_card.current_top > 0 and not candidate_card.is_dirty_top and not candidate_card.connections.has("top"):
							defs.append("top")
						if candidate_card.current_front > 0 and not candidate_card.is_dirty_front and not candidate_card.connections.has("front"):
							defs.append("front")
						if candidate_card.current_back > 0 and not candidate_card.is_dirty_back and not candidate_card.connections.has("back"):
							defs.append("back")
						var graph_valid_defs: Array[String] = []
						for defense_zone in defs:
							if _connection_graph_is_valid(candidate_card, e_idx, defense_zone):
								graph_valid_defs.append(defense_zone)
						if not graph_valid_defs.is_empty():
							valid_targets.append({"slot": p_slot, "defs": graph_valid_defs})
				if valid_targets.is_empty():
						return
				var target_data: Dictionary = valid_targets.pick_random()
				var target_player_slot: Slot = target_data["slot"]
				var pc: Card = target_player_slot.current_card
				var had_existing_connections := pc.connections.size() > 0
				var dt: String = target_data["defs"].pick_random()
				pc.connections[dt] = e_idx
				pc.auto_locked[dt] = true
				pc.update_defense_label()
				if is_instance_valid(e_card.active_defense_label):
						e_card.active_defense_label.text = ""
						e_card.active_defense_label.hide()
				log_lbl.text = LocX.t("battle_log_assassin")
				if had_existing_connections:
						# Auto-target is the exception to normal placement: the selected enemy
						# remains central above the chosen player card while existing enemies shift aside.
						var center_enemy_idx := await _cluster_enemies_for_p_card(pc, e_card, target_player_slot, true)
						if center_enemy_idx >= 0:
							await _cluster_player_defenders_for_enemy(center_enemy_idx, pc)
				else:
						await _move_enemy_to_player_column(e_card, target_player_slot)

func _move_enemy_to_player_column(e_card: Card, player_slot: Slot) -> void:
				if not is_instance_valid(e_card) or not is_instance_valid(player_slot):
						return
				var old_slot := e_card.get_parent() as Slot
				if old_slot == null or not old_slot.is_enemy_slot:
						return
				var old_idx := enemy_slots.find(old_slot)
				var new_idx := player_slots.find(player_slot)
				if old_idx < 0 or new_idx < 0 or old_idx == new_idx:
						return
				var destination := enemy_slots[new_idx]
				if destination.current_card != null:
						var displaced: Card = destination.current_card
						await _rearrange_enemy_cards([e_card, displaced], [new_idx, old_idx])
				else:
						await _rearrange_enemy_cards([e_card], [new_idx])

func _move_enemy_card_manual(card: Card, target_slot: Slot, visual_start: Vector2 = Vector2.INF) -> void:
				if _busy or _battle_over or not is_instance_valid(card) or not is_instance_valid(target_slot):
						return
				var old_slot := card.get_parent() as Slot
				if old_slot == null or not old_slot.is_enemy_slot or not target_slot.is_enemy_slot:
						return
				var old_idx := enemy_slots.find(old_slot)
				var new_idx := enemy_slots.find(target_slot)
				if old_idx < 0 or new_idx < 0 or old_idx == new_idx:
						return
				_remove_flank_connections_for_card(card)
				var start_positions: Dictionary = {}
				if visual_start != Vector2.INF:
						start_positions[card] = visual_start
				if target_slot.current_card != null:
						var displaced: Card = target_slot.current_card
						await _rearrange_enemy_cards([card, displaced], [new_idx, old_idx], [], start_positions)
				else:
						await _rearrange_enemy_cards([card], [new_idx], [], start_positions)

func _move_player_card_manual(card: Card, target_slot: Slot, visual_start: Vector2 = Vector2.INF) -> void:
				if _busy or _battle_over or not is_instance_valid(card) or not is_instance_valid(target_slot):
						return
				var old_slot := card.get_parent() as Slot
				if old_slot == target_slot:
						return
				if card.is_on_board and old_slot != null:
						# Перемещение игроком отменяет активное лечение/вампиризм именно этой карты.
						_cancel_heals_for_source(card)
						_remove_flank_connections_for_card(card)
						card.clear_normal_connections()
						card.update_defense_label()
						if target_slot.current_card != null:
							await _swap_cards(card, target_slot.current_card, old_slot, target_slot, false, false, true, visual_start)
						else:
							_busy = true
							await _fly_card_to_slot(card, target_slot, visual_start)
							_busy = false
				else:
						if target_slot.current_card != null:
							return
						if card.get_parent() is Hand:
							(card.get_parent() as Hand).detach_card(card)
						player_energy -= card.data.cost
						_refresh_ui()
						card.played_turn = turn
						var placement_start := visual_start if visual_start != Vector2.INF else card.global_position
						await _place_card_on_board_animated(card, player_slots.find(target_slot), placement_start, null)
						_on_card_placed(card, target_slot)
				_check_stan_validity()
				_update_lines_and_auras()

func _reassign_auto_targets() -> void:
				var auto_cards: Array[Card] = []
				for e_slot in enemy_slots:
						var e_card: Card = e_slot.current_card
						if e_card and e_card.data.card_traits.has(CardData.CardTrait.AUTO_TARGET):
							auto_cards.append(e_card)
				for p_slot in player_slots:
						var pc: Card = p_slot.current_card
						if pc == null:
							continue
						for zone in pc.auto_locked.keys():
							if bool(pc.auto_locked[zone]):
								pc.connections.erase(zone)
								pc.auto_locked.erase(zone)
						pc.update_defense_label()
				for e_card in auto_cards:
						var slot := e_card.get_parent() as Slot
						if slot and slot.is_enemy_slot:
							await _assign_auto_target(e_card, slot)
				_update_lines_and_auras()
				for p_slot in player_slots:
						if p_slot.current_card != null:
							p_slot.current_card.update_defense_label()
				_update_global_stan_button()

# ========== СТАРТ ==========

func _ready() -> void:
				# v110: СЛЕДУЮЩЕЕ МЕНЮ ПРОГРУЖАЕТСЯ ВО ВРЕМЯ БОЯ (отзыв «прогрузка
				# следующего меню между миссиями — во время боя»): сцена главного
				# меню качается в фоне, возврат после боя — мгновенный.
				var menu_load_status := ResourceLoader.load_threaded_get_status("res://MainMenu.tscn")
				if menu_load_status != ResourceLoader.THREAD_LOAD_IN_PROGRESS and menu_load_status != ResourceLoader.THREAD_LOAD_LOADED:
						ResourceLoader.load_threaded_request("res://MainMenu.tscn")
				# v42: у миссии кампании СВОЯ музыка; если не задана или не открылась —
				# играет стандартная боевая музыка.
				var mission_music := ""
				if Global.campaign_mission is Dictionary and not (Global.campaign_mission as Dictionary).is_empty():
						mission_music = str((Global.campaign_mission as Dictionary).get("music", "")).strip_edges()
				if mission_music.is_empty() or not AudioManager.play_music_path(mission_music):
						AudioManager.play_music("battle_music")
				if not Global.card_visual_styles_changed.is_connected(_on_card_visual_styles_changed):
						Global.card_visual_styles_changed.connect(_on_card_visual_styles_changed)
				if not Global.combat_forecast_setting_changed.is_connected(_refresh_combat_forecast):
						Global.combat_forecast_setting_changed.connect(_refresh_combat_forecast)
				set_anchor(SIDE_LEFT, 0.0); set_anchor(SIDE_TOP, 0.0)
				set_anchor(SIDE_RIGHT, 1.0); set_anchor(SIDE_BOTTOM, 1.0)
				set_offset(SIDE_LEFT, 0); set_offset(SIDE_TOP, 0); set_offset(SIDE_RIGHT, 0); set_offset(SIDE_BOTTOM, 0)
				randomize()
				if not Global.energy_bar_config_changed.is_connected(_on_energy_bar_config_changed):
						Global.energy_bar_config_changed.connect(_on_energy_bar_config_changed)
				_build_ui()
				# v32: бусты награды («ОПЫТ ×2», «ВАЛЮТА ×2») тратятся на этот бой.
				Global.activate_battle_boosts()
				_team_definitions = TEAM_DATABASE_SCRIPT.get_teams()
				_activated_team_sides.clear()
				# v127: перки команд (из редактора) в новом бое выдаются заново.
				_team_member_perk_cards.clear()
				# v181: ПРОДОЛЖЕНИЕ ВЫЖИВАНИЯ — сохранённый снимок боя (Global, из профиля).
				# Новый забег выживания (не восстановление) стирает старое сохранение.
				var _v181_resume: Dictionary = Global.take_survival_snapshot() if str(Global.battle_mode) == "survival" else {}
				if _v181_resume.is_empty() and str(Global.battle_mode) == "survival":
					Global.clear_survival_save()

				_busy = true
				var player_special_card_ids := _get_team_special_card_ids("player")
				# v84: КАЗИНО — забег подменяет колоду игрока (аренда карт, выбывшие
				# карты не возвращаются): приоритет у battle_player_deck_override.
				# v100: РАЗДЕЛЕНИЕ РЕЖИМОВ — битва забега работает ТОЛЬКО в забеге
				# и казино (их миссии содержат ключ casino_modifiers). Обычный бой
				# и кампания стартуют с ЧИСТЫМ состоянием: никакие устаревшие
				# колода-аренда, флаги и модификаторы забега не протекают в их правила.
				var _v100_mission_dict: Dictionary = Global.campaign_mission if Global.campaign_mission is Dictionary else {}
				if not _v100_mission_dict.has("casino_modifiers"):
					Global.battle_player_deck_override.clear()
					Global.casino_battle_active = false
					Global.casino_battle_meta = {}
				var deck_source: Array = Global.player_deck
				if Global.battle_player_deck_override.size() > 0:
						deck_source = Global.battle_player_deck_override
				player_deck.clear()
				for player_data in deck_source:
						if player_data == null or player_special_card_ids.has(player_data.database_id):
							continue
						player_deck.append(player_data)
				# v133: МОДИФИКАТОРЫ ЗАБЕГА — ПЛОСКИЕ прибавки ПОСЛЕ баланса карты.
				# Раньше ±N писались в сырые поля копии и СЖИМАЛИСЬ формулой
				# apply_card_balance до ±0.9 — «+8 защиты» меняли в бою 1-2 очка,
				# износ/бонусы «не переносились». Теперь копия карты несёт мету
				# "casino_run_flat_mods" {attack, def_front, def_top, def_back};
				# Card._apply_level_data применяет её ПОСЛЕ балансировки на каждом
				# уровне; меню (Casino.gd _casino_display_card_data) считает в том же
				# порядке — числа меню и следующей битвы совпадают ТОЧНО.
				var casino_bonuses := _casino_player_stat_bonuses()
				var flat_attack_common := maxi(0, int(casino_bonuses.get("attack", 0)))
				var flat_defense_common := maxi(0, int(casino_bonuses.get("defense", 0)))
				var casino_card_buffs: Dictionary = {}
				var raw_card_buffs: Variant = _casino_modifiers().get("card_buffs", {})
				if raw_card_buffs is Dictionary:
					casino_card_buffs = raw_card_buffs
				var casino_card_taxes: Dictionary = {}
				var raw_card_taxes: Variant = _casino_modifiers().get("card_defense_tax", {})
				if raw_card_taxes is Dictionary:
					casino_card_taxes = raw_card_taxes
				var casino_card_conditions: Dictionary = {}
				var raw_conditions: Variant = _casino_modifiers().get("card_conditions", {})
				if raw_conditions is Dictionary:
					casino_card_conditions = raw_conditions
				var casino_temp_buffs: Dictionary = {}
				var raw_temp_buffs: Variant = _casino_modifiers().get("card_temp_buffs", {})
				if raw_temp_buffs is Dictionary:
					casino_temp_buffs = raw_temp_buffs
				var casino_card_wear: Dictionary = {}
				var raw_card_wear: Variant = _casino_modifiers().get("card_wear", {})
				if raw_card_wear is Dictionary:
					casino_card_wear = raw_card_wear
				# v169: ПРИБАВКИ ПРОГРЕССИИ — статовые бонусы СТАРТОВЫМ картам забега
				# (модификатор «casino_start_card_bonuses» {ids, attack, defense};
				# собирается в Casino.gd _launch_round по треку прогрессии).
				var start_bonuses_dict := {}
				var start_bonuses_raw: Variant = _casino_modifiers().get("casino_start_card_bonuses", {})
				if start_bonuses_raw is Dictionary:
					start_bonuses_dict = start_bonuses_raw
				var start_bonus_ids: Array = []
				var start_ids_raw: Variant = start_bonuses_dict.get("ids", [])
				if start_ids_raw is Array:
					start_bonus_ids = start_ids_raw
				var start_bonus_attack := maxi(0, int(start_bonuses_dict.get("attack", 0)))
				var start_bonus_defense := maxi(0, int(start_bonuses_dict.get("defense", 0)))
				var has_any_source := flat_attack_common != 0 or flat_defense_common != 0 \
					or not casino_card_buffs.is_empty() or not casino_card_taxes.is_empty() \
					or not casino_card_conditions.is_empty() or not casino_temp_buffs.is_empty() \
					or not casino_card_wear.is_empty() \
					or not start_bonuses_dict.is_empty()
				if has_any_source:
					for deck_index in range(player_deck.size()):
						var deck_data := player_deck[deck_index] as CardData
						if deck_data == null:
							continue
						var card_key := str(deck_data.database_id)
						var per_entry: Dictionary = {}
						var raw_entry: Variant = casino_card_buffs.get(card_key, {})
						if raw_entry is Dictionary:
							per_entry = raw_entry
						var defense_tax := maxi(0, int(casino_card_taxes.get(card_key, 0)))
						var cond_entry_raw: Variant = casino_card_conditions.get(card_key, {})
						var cond_entry: Dictionary = cond_entry_raw if cond_entry_raw is Dictionary else {}
						var temp_entry_raw: Variant = casino_temp_buffs.get(card_key, {})
						var temp_entry: Dictionary = temp_entry_raw if temp_entry_raw is Dictionary else {}
						var wear_entry_raw: Variant = casino_card_wear.get(card_key, {})
						var wear_entry: Dictionary = wear_entry_raw if wear_entry_raw is Dictionary else {}
						var extra_attack := int(per_entry.get("attack", 0))
						var extra_defense := int(per_entry.get("defense", 0))
						var bruise_atk := int(cond_entry.get("atk", 0))
						var flat_mods := {}
						# v169: прибавки прогрессии — только СТАРТОВЫМ картам забега.
						var start_atk_bonus := start_bonus_attack if start_bonus_ids.has(card_key) else 0
						var start_def_bonus := start_bonus_defense if start_bonus_ids.has(card_key) else 0
						if flat_attack_common != 0 or extra_attack != 0 or bruise_atk > 0 or start_atk_bonus != 0:
							var flat_attack := flat_attack_common + extra_attack + start_atk_bonus
							if bruise_atk > 0:
								flat_attack -= CASINO_BRUISE_ATTACK * bruise_atk
							if flat_attack != 0 and int(deck_data.attack) > 0:
								flat_mods["attack"] = flat_attack
						for zone_pair_flat in [["front", "def_front"], ["top", "def_top"], ["back", "def_back"]]:
							var zone_key_flat := str(zone_pair_flat[0])
							var zone_stat_flat: String = str(zone_pair_flat[1])
							if int(deck_data.get(zone_stat_flat)) <= 0:
								continue
							var flat_zone := flat_defense_common + extra_defense + start_def_bonus
							flat_zone += int(per_entry.get(zone_key_flat, 0)) + int(temp_entry.get(zone_key_flat, 0))
							flat_zone -= defense_tax
							var bruise_zone := int(cond_entry.get(zone_key_flat, 0))
							if bruise_zone > 0:
								flat_zone -= CASINO_BRUISE_DEFENSE * bruise_zone
							flat_zone -= mini(maxi(0, int(wear_entry.get(zone_key_flat, 0))), maxi(0, int(deck_data.get(zone_stat_flat)) - 1))   # v137: зона не уходит в 0 от износа
							if flat_zone != 0:
								flat_mods[zone_stat_flat] = flat_zone
						# v94/v133: СТЕКЛЯННАЯ ПУШКА и ОБОРОННЫЙ СТРОЙ — преобразования от
						# СБАЛАНСИРОВАННЫХ статов (раньше «атака 500» сжималась формулой до ~15).
						var wants_transform := bool(per_entry.get("glass500", false)) or bool(per_entry.get("defensive", false))
						if wants_transform:
							var probe_level := Global.get_deck_card_battle_level(deck_data)
							if probe_level <= 0:
								probe_level = clampi(int(Global.get_card_progress(deck_data).get("level", 1)), 1, 3)
							var probe_data := deck_data.duplicate(true) as CardData
							if probe_data != null:
								Global.apply_card_balance(probe_data, deck_data, false, probe_level)
								if bool(per_entry.get("glass500", false)):
									if int(deck_data.attack) > 0:
										flat_mods["attack"] = CASINO_GLASS_ATTACK - int(probe_data.attack)
									for zone_pair_glass in [["front", "def_front"], ["top", "def_top"], ["back", "def_back"]]:
										var glass_zone_stat: String = str(zone_pair_glass[1])
										if int(deck_data.get(glass_zone_stat)) > 0:
											flat_mods[glass_zone_stat] = 1 - int(probe_data.get(glass_zone_stat))
								if bool(per_entry.get("defensive", false)):
									if int(deck_data.attack) > 0:
										var halved_attack := maxi(1, roundi(float(int(probe_data.attack)) * 0.5))
										flat_mods["attack"] = halved_attack - int(probe_data.attack)
									for zone_pair_stance in [["front", "def_front"], ["top", "def_top"], ["back", "def_back"]]:
										var stance_zone_stat: String = str(zone_pair_stance[1])
										# v141: гейт УДВОЕНИЯ — по СБАЛАНСИРОВАННОЙ зоне (как в меню), а не по
										# сырому стату: защита, появившаяся только на УРОВНЕ карты (сырьё 0),
										# теперь тоже удваивается в бою (раньше меню показывало удвоение,
										# а бой — нет, отзыв №4).
										if int(probe_data.get(stance_zone_stat)) > 0:
												# v141: удвоение НЕ затирает прочие плоские моды (налог/ушибы/бонусы):
												# флэт = сбалансированная зона + удвоенные прочие моды + износ.
												var stance_zone_key := str(zone_pair_stance[0])
												var stance_existing := int(flat_mods.get(stance_zone_stat, 0))
												var stance_wear_flat := -mini(maxi(0, int(wear_entry.get(stance_zone_key, 0))), maxi(0, int(deck_data.get(stance_zone_stat)) - 1))
												flat_mods[stance_zone_stat] = int(probe_data.get(stance_zone_stat)) + (stance_existing - stance_wear_flat) * 2 + stance_wear_flat
						var needs_duplicate := not flat_mods.is_empty() or bool(per_entry.get("double_attack", false))
						if not needs_duplicate:
							continue
						var buffed_data := deck_data.duplicate(true) as CardData
						if buffed_data == null:
							continue
						# v114: ДВОЙНАЯ АТАКА — перк дамагера «Шквал» (атрибут копии).
						if bool(per_entry.get("double_attack", false)) and not buffed_data.card_traits.has(CardData.CardTrait.DOUBLE_ATTACK):
							buffed_data.card_traits.append(CardData.CardTrait.DOUBLE_ATTACK)
						if not flat_mods.is_empty():
							buffed_data.set_meta("casino_run_flat_mods", flat_mods)
						player_deck[deck_index] = buffed_data
				player_deck.shuffle()
				# v181: продолжение выживания — порядок остатка колоды как в снимке.
				if not _v181_resume.is_empty():
					player_deck.clear()
					for resume_id_value in _v181_resume.get("deck", []):
						var resume_data := CardDatabase.get_player_card_by_id(str(resume_id_value))
						if resume_data != null:
							player_deck.append(resume_data)
			# Enemy CardData resources are read in small frame-spread batches. Their
				# artwork remains unloaded until a card using it is actually instantiated.
				# Cards marked as team summons are excluded from the regular enemy deck.
				var enemy_special_card_ids := _get_team_special_card_ids("enemy")
				var enemy_card_pool: Array[CardData] = CardDatabase.get_enemy_cards()
				enemy_deck.clear()
				var unique_enemy_card_ids: Dictionary = {}
				for enemy_data in enemy_card_pool:
						if enemy_data == null:
							continue
						var enemy_card_id := CardDatabase.get_card_id(enemy_data)
						if enemy_card_id.is_empty() or unique_enemy_card_ids.has(enemy_card_id) or enemy_special_card_ids.has(enemy_data.database_id):
							continue
						unique_enemy_card_ids[enemy_card_id] = true
						enemy_deck.append(enemy_data)
				enemy_deck.shuffle()
				# v41: КАМПАНИЯ — фиксированные враги миссии. Порядок сохраняется:
				# враги выходят в бою в том порядке, в котором заданы в миссии
				# (повторы в списке = несколько копий). Если ни один id не нашёлся —
				# остаётся обычный набор врагов.
				if Global.campaign_mission is Dictionary and not (Global.campaign_mission as Dictionary).is_empty():
						var mission_enemy_ids: Array = (Global.campaign_mission as Dictionary).get("enemies", [])
						if mission_enemy_ids is Array and not mission_enemy_ids.is_empty():
							var mission_deck: Array[CardData] = []
							for enemy_id_value in mission_enemy_ids:
												var mission_enemy: CardData = _find_team_deploy_card(str(enemy_id_value), true)
												if mission_enemy != null:
													# v42: ПАРАМЕТРЫ АТАКУЮЩИХ КАРТ из миссии (переопределение статов).
													var mission_enemy_card := mission_enemy.duplicate(true) as CardData
													var enemy_stats: Dictionary = (Global.campaign_mission as Dictionary).get("enemy_stats", {})
													if mission_enemy_card != null and enemy_stats is Dictionary and (enemy_stats as Dictionary).has(str(enemy_id_value)):
														var stat_override: Variant = (enemy_stats as Dictionary)[str(enemy_id_value)]
														if stat_override is Dictionary:
															for stat_key in ["attack", "defense", "def_top", "def_front", "def_back"]:
																# v45: ПАРАМЕТРЫ АТАКУЮЩИХ — БОНУСЫ: 0 = как в карте, +N — прибавка,
																# −N — убавка (v42 хранил абсолютные значения; старые сохранённые значения
																# станут большими прибавками — перепроверьте врагов в редакторе).
																var stat_bonus := int((stat_override as Dictionary).get(stat_key, 0))
																if stat_bonus != 0:
																	var base_stat := maxi(0, int(mission_enemy_card.get(stat_key)))
																	mission_enemy_card.set(stat_key, maxi(0, base_stat + stat_bonus))
															# v167: РЕДКОСТЬ врага из миссии (забег): рамка на карте в бою —
															# по СИЛЕ врага: золотой = сильный, серебряный = средний,
															# обычный = слабый (итоговые статы считает Casino.gd: раунд,
															# роль, редкость и перки — НЕ стандартные статы карты).
															var rarity_override := int((stat_override as Dictionary).get("rarity", -1))
															if rarity_override >= 0:
																mission_enemy_card.rarity = clampi(rarity_override, 0, 2)
													mission_deck.append(mission_enemy_card)
							if not mission_deck.is_empty():
								enemy_deck.clear()
								for mission_enemy_card in mission_deck:
									enemy_deck.append(mission_enemy_card)

				# v180: картинки атак карт обеих колод — в фоновый прогрев (пока идёт
				# стартовая анимация, к первым ударам текстуры уже готовы).
				_prime_attack_images_for_decks()
				# v49: В МИССИИ все карты противника выходят на стол ОДНОВРЕМЕННО —
				# вся колода миссии попадает в руку и разворачивается каскадом прямо
				# на старте боя; дальнейшие ходы противника = фаза атаки и перки.
				if _is_mission_battle():
						while not enemy_deck.is_empty():
							enemy_hand.append(enemy_deck.pop_back())
						_update_enemy_hand_ui()
						await _deploy_all_enemy_cards()
				else:
						# v179: ВЫЖИВАНИЕ — колода врага БЕСКОНЕЧНА: пул = все обычные
						# карты врага; на старте в руке несколько рубашек, дальше враг
						# добирает карты по мере фаз (см. _survival_enemy_play).
						_survival_active = str(Global.battle_mode) == "survival"
						if _survival_active:
							_survival_enemy_pool = enemy_deck.duplicate()
							var survival_start := mini(enemy_deck.size(), maxi(0, int(Global.SURVIVAL_BATTLE.get("enemy_start_hand", 2))))
							for i in survival_start:
								if not enemy_deck.is_empty(): enemy_hand.append(enemy_deck.pop_back())
						else:
							# v179: ОБЫЧНЫЙ БОЙ — у противника НЕ вся колода, а N случайных карт
							# (колода уже перемешана — берём первые N) и меньше карт на старте.
							var standard_total := maxi(1, int(Global.STANDARD_BATTLE.get("enemy_cards", 6)))
							if enemy_deck.size() > standard_total:
								enemy_deck.resize(standard_total)
							# v181: ВРАГИ СИЛЬНЕЕ — атака × enemy_attack_mult, HP × enemy_hp_mult (копии карт,
							# исходные карты врага не трогаются; 1.0 = сила как в v179).
							var standard_attack_mult := float(Global.STANDARD_BATTLE.get("enemy_attack_mult", 1.0))
							var standard_hp_mult := float(Global.STANDARD_BATTLE.get("enemy_hp_mult", 1.0))
							if not is_equal_approx(standard_attack_mult, 1.0) or not is_equal_approx(standard_hp_mult, 1.0):
								for standard_index in range(enemy_deck.size()):
									var standard_base := enemy_deck[standard_index] as CardData
									if standard_base == null:
										continue
									var scaled_standard := standard_base.duplicate(true) as CardData
									if scaled_standard == null:
										continue
									scaled_standard.attack = maxi(0, roundi(float(standard_base.attack) * standard_attack_mult))
									scaled_standard.defense = maxi(1, roundi(float(standard_base.defense) * standard_hp_mult))
									enemy_deck[standard_index] = scaled_standard
							var standard_start := mini(enemy_deck.size(), maxi(0, int(Global.STANDARD_BATTLE.get("enemy_start_hand", 3))))
							for i in standard_start:
								if not enemy_deck.is_empty(): enemy_hand.append(enemy_deck.pop_back())
						_update_enemy_hand_ui()

				# v107: РАУНД ЗАБЕГА — надпись с номером раунда в начале каждого боя.
				if Global.casino_battle_active and str(Global.casino_battle_meta.get("kind", "")) == "run":
						_show_run_round_banner(maxi(1, int(Global.casino_battle_meta.get("round", 1))))

				# v47: реплики с «ХОД 0» показываются СРАЗУ при попадании на экран боя
				# (до стартовой анимации); после их закрытия бой начинается как раньше.
				var start_entries := _battle_dialogues_for_turn(0)
				if not start_entries.is_empty():
						_shown_battle_dialogue_turns.append(0)
						await _show_battle_dialogues(start_entries)

				# v181: ПРОДОЛЖЕНИЕ ВЫЖИВАНИЯ — стол и рука из снимка, ход сразу игроку.
				if not _v181_resume.is_empty():
					_survival_restore_from(_v181_resume)
					return
				turn_lbl.text = LocX.t("battle_turn") + "1"
				log_lbl.text = LocX.t("battle_enemy_turn")
				await _wait(1.0)
				await _enemy_play()
				await _wait(0.5)
				_busy = false
				_start_player_turn()

# The battle arena background is chosen once per match: either the image fixed
# in the appearance editor or a random one from assets/Pics/background/battle.
# The plain ColorRect stays below as the click catcher and the no-image fallback.
func _apply_battle_background_image() -> void:
				var image_path := Global.get_battle_background_for_match()
				# v41: у миссии кампании СВОЙ фон боя (путь из MissionData).
				if Global.campaign_mission is Dictionary and not (Global.campaign_mission as Dictionary).is_empty():
						var mission_background := str((Global.campaign_mission as Dictionary).get("background", "")).strip_edges()
						if not mission_background.is_empty():
							if mission_background.begins_with("gamedata://"):
								image_path = Global.get_game_data_path(mission_background.trim_prefix("gamedata://"))
							else:
								image_path = mission_background
				if image_path.is_empty():
						return
				var background_texture := _load_battle_background_texture(image_path)
				if background_texture == null:
						push_warning("Фон боя не загрузился: %s" % image_path)
						return
				var image_layer := TextureRect.new()
				image_layer.name = "BattleBackgroundImage"
				image_layer.texture = background_texture
				image_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				image_layer.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				image_layer.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
				# v148: фильтр мипмап-выборки фона боя (растягивается на весь экран —
				# крупная картинка без мипмапов «рябит» при уменьшении, отзыв №3).
				image_layer.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				image_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
				image_layer.z_index = -9
				add_child(image_layer)
				Global.register_ui_element(image_layer, "battle.background_image")
				var shading := Global.get_battle_background_shading(image_path)
				if shading > 0.001:
						var shading_layer := ColorRect.new()
						shading_layer.name = "BattleBackgroundShading"
						shading_layer.color = Color(0.0, 0.0, 0.0, clampf(shading, 0.0, 1.0))
						shading_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
						shading_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
						shading_layer.z_index = -8
						add_child(shading_layer)

func _load_battle_background_texture(image_path: String) -> Texture2D:
				if image_path.is_empty():
						return null
				if ResourceLoader.exists(image_path):
						var loaded_resource: Resource = load(image_path)
						var loaded_texture := loaded_resource as Texture2D
						if loaded_texture != null:
							# v148: мипмапы крупного фона боя (паттерн v146, отзыв №3).
							return CardDatabase.texture_with_mipmaps(loaded_texture)
				# v180: фон боя БЕЗ ИМПОРТА (gamedata:// или файл рядом с exe) — через общий
				# кэш обложек CardDatabase.load_cover_texture: раньше КАЖДЫЙ старт боя заново
				# читал и расшифровывал PNG/JPG фона на главном потоке (кэша не было).
				# Ключ кэша — путь + mtime: заменённый фон подхватывается сразу;
				# мипмапы крупных фонов — как раньше (v148).
				return CardDatabase.load_cover_texture(image_path, false)


func _build_ui() -> void:
				# НОВАЯ ЕДИНАЯ ТЕМА БИТВЫ: шрифты Inter/Cormorant и новый дизайн
				# кнопок из UiStyle.make_theme() для всех надписей и кнопок экрана.
				# Панель энергии строится отдельно по своему конфигу и не меняется.
				theme = UiStyle.make_theme()
				var bg := ColorRect.new()
				bg.color = Color(0.08, 0.09, 0.12)
				bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				bg.z_index = -10
				bg.mouse_filter = Control.MOUSE_FILTER_STOP
				bg.set_meta("battle_background", true)
				bg.gui_input.connect(_on_background_clicked)
				add_child(bg)
				Global.register_ui_element(bg, "battle.background")
				_apply_battle_background_image()

				# Fallen cards are decorative battlefield debris. This layer sits above the
				# plain background and below every slot, card row and interactive control.
				dead_card_layer = Control.new()
				dead_card_layer.name = "DeadCardBackgroundLayer"
				dead_card_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				dead_card_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
				dead_card_layer.clip_contents = false
				dead_card_layer.z_index = -1
				add_child(dead_card_layer)
				enemy_discard = Control.new()
				enemy_discard.name = "EnemyDeadCardScatter"
				enemy_discard.anchor_left = 0.0
				enemy_discard.anchor_top = 0.0
				enemy_discard.anchor_right = 1.0
				enemy_discard.anchor_bottom = 0.5
				enemy_discard.mouse_filter = Control.MOUSE_FILTER_IGNORE
				enemy_discard.clip_contents = false
				dead_card_layer.add_child(enemy_discard)
				player_discard = Control.new()
				player_discard.name = "PlayerDeadCardScatter"
				player_discard.anchor_left = 0.0
				player_discard.anchor_top = 0.5
				player_discard.anchor_right = 1.0
				player_discard.anchor_bottom = 1.0
				player_discard.mouse_filter = Control.MOUSE_FILTER_IGNORE
				player_discard.clip_contents = false
				dead_card_layer.add_child(player_discard)

				popup_layer = CanvasLayer.new(); popup_layer.layer = 90; add_child(popup_layer)
				preview_layer = CanvasLayer.new(); preview_layer.layer = 95; add_child(preview_layer)
				selection_layer = CanvasLayer.new(); selection_layer.layer = 100; add_child(selection_layer)
				# v24: окно предпросмотра приведено к качественному виду — акцентная
				# рамка, заголовок карты сверху, слева сама карта, справа структурированное
				# описание (RichTextLabel с цветными строками характеристик и перков).
				preview_bg = Panel.new()
				preview_bg.name = "BattleCardPreview"
				preview_bg.custom_minimum_size = Vector2(880, 560)
				preview_bg.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
				preview_bg.offset_left = -440
				preview_bg.offset_top = -280
				preview_bg.offset_right = 440
				preview_bg.offset_bottom = 280
				var pstyle: StyleBoxFlat = ThemeManager.panel_style(14, "line_strong", "panel")
				pstyle.bg_color.a = 0.985
				pstyle.content_margin_left = 18.0
				pstyle.content_margin_top = 14.0
				pstyle.content_margin_right = 18.0
				pstyle.content_margin_bottom = 14.0
				preview_bg.add_theme_stylebox_override("panel", pstyle)
	# v70: окно параметров карты — ВЫШЕ крови (z 4096).
				preview_bg.z_as_relative = false
				preview_bg.z_index = 3000
				preview_bg.hide(); preview_layer.add_child(preview_bg)
				Global.register_ui_element(preview_bg, "battle.card_preview")

				preview_title = Label.new()
				preview_title.name = "BattleCardPreviewTitle"
				UiStyle.style_heading(preview_title, 27)
				preview_title.add_theme_color_override("font_color", ThemeManager.c("accent"))
				preview_title.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
				preview_title.offset_left = 24
				preview_title.offset_right = -24
				preview_title.offset_top = 12
				preview_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				preview_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				preview_bg.add_child(preview_title)

				preview_card = Card.new()
				preview_card.setup(CardData.new(), true, true)
				preview_card.scale = Vector2(1.3, 1.3)
				preview_card.position = Vector2(24, 64)
				preview_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
				preview_bg.add_child(preview_card)

				preview_info_scroll = ScrollContainer.new()
				preview_info_scroll.name = "BattleCardPreviewDetailsScroll"
				preview_info_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
				preview_info_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
				preview_info_scroll.mouse_filter = Control.MOUSE_FILTER_STOP
				preview_bg.add_child(preview_info_scroll)
				preview_info = RichTextLabel.new()
				preview_info.name = "BattleCardPreviewDetails"
				preview_info.bbcode_enabled = true
				preview_info.fit_content = true
				preview_info.scroll_active = true
				preview_info.mouse_filter = Control.MOUSE_FILTER_PASS
				preview_info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				var preview_body_font: Font = UiStyle.body_font()
				if preview_body_font != null:
						preview_info.add_theme_font_override("normal_font", preview_body_font)
				preview_info.add_theme_font_size_override("normal_font_size", 17)
				preview_info.add_theme_color_override("default_color", ThemeManager.c("text"))
				preview_info_scroll.add_child(preview_info)

				# The two discard Controls above collect fallen card visuals directly.
				# They remain independent from the grid slots and are excluded from input.

				var board_area := Control.new()
				board_area.mouse_filter = Control.MOUSE_FILTER_IGNORE
				board_area.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				board_area.offset_top = 20
				board_area.offset_bottom = -320
				add_child(board_area)
				Global.register_ui_element(board_area, "battle.board_area")

				var main_vbox := VBoxContainer.new()
				main_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
				main_vbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				main_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
				main_vbox.add_theme_constant_override("separation", 40)
				board_area.add_child(main_vbox)

				var enemy_board_host := Control.new()
				enemy_board_host.custom_minimum_size = Vector2(0, 280)
				enemy_board_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				main_vbox.add_child(enemy_board_host)
				enemy_board = HBoxContainer.new()
				enemy_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
				enemy_board.alignment = BoxContainer.ALIGNMENT_CENTER
				enemy_board.add_theme_constant_override("separation", 10)
				enemy_board.z_index = 20
				enemy_board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				enemy_board_host.add_child(enemy_board)
				Global.register_ui_element(enemy_board, "battle.enemy_board")
				for i in 9: 
						var slot = Slot.new(); slot.is_enemy_slot = true
						slot.card_dropped_on_enemy.connect(_on_card_dropped_on_enemy)
						slot.slot_clicked.connect(_on_slot_clicked) 
						enemy_board.add_child(slot); enemy_slots.append(slot)

				var player_board_host := Control.new()
				player_board_host.custom_minimum_size = Vector2(0, 280)
				player_board_host.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				main_vbox.add_child(player_board_host)
				player_board = HBoxContainer.new()
				player_board.mouse_filter = Control.MOUSE_FILTER_IGNORE
				player_board.alignment = BoxContainer.ALIGNMENT_CENTER
				player_board.add_theme_constant_override("separation", 10)
				player_board.z_index = 20
				player_board.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				player_board_host.add_child(player_board)
				Global.register_ui_element(player_board, "battle.player_board")
				for i in 9: 
						var slot = Slot.new()
						slot.slot_clicked.connect(_on_slot_clicked) 
						player_board.add_child(slot); player_slots.append(slot)

				enemy_hand_box = HBoxContainer.new(); enemy_hand_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
				enemy_hand_box.alignment = BoxContainer.ALIGNMENT_CENTER; enemy_hand_box.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); enemy_hand_box.offset_top = 10; enemy_hand_box.add_theme_constant_override("separation", 10); add_child(enemy_hand_box)
				Global.register_ui_element(enemy_hand_box, "battle.enemy_hand")
				# v29: «карты противника сверху показывают, сколько у него ещё осталось»:
				# подпись под рядом рубашек с общим числом карт врага (рука + колода).
				_enemy_cards_left_label = Label.new()
				_enemy_cards_left_label.name = "EnemyCardsLeftLabel"
				_enemy_cards_left_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				_enemy_cards_left_label.add_theme_font_size_override("font_size", 14)
				_enemy_cards_left_label.add_theme_color_override("font_color", Color(0.9, 0.9, 0.92))
				_enemy_cards_left_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
				_enemy_cards_left_label.add_theme_constant_override("outline_size", 4)
				_enemy_cards_left_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
				_enemy_cards_left_label.offset_top = 82
				_enemy_cards_left_label.offset_bottom = 104
				_enemy_cards_left_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				add_child(_enemy_cards_left_label)
				Global.register_ui_element(_enemy_cards_left_label, "battle.enemy_cards_left")

				# v24: счётчик ходов перенесён на панель команд (слева внизу, над
				# кнопками МЕНЮ/КЛАДБИЩЕ/ЖУРНАЛ БОЯ) — добавляется прямо в колонку
				# панели в _build_battle_command_panel().
				turn_lbl = _lbl(LocX.t("battle_turn") + "1", 22, Color.WHITE)
				turn_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER



				hand = Hand.new(); hand.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); hand.offset_top = -260; hand.offset_bottom = 30; hand.z_index = 50; add_child(hand)
				Global.register_ui_element(hand, "battle.player_hand")


				_build_energy_bar()

				# v52: ИНФОРМАЦИЯ О БОЕ — КОРОТКАЯ СТРОКА СВЕРХУ ПО ЦЕНТРУ: одна строка,
				# длинный текст обрезается многоточием. Больше не пересекается с панелью
				# энергии (она внизу) и не мешает обзору стола.
				var battle_status_bar := Panel.new()
				battle_status_bar.name = "BattleStatusBar"
				battle_status_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
				battle_status_bar.offset_left = 340.0
				battle_status_bar.offset_right = -340.0
				battle_status_bar.offset_top = 10.0
				battle_status_bar.offset_bottom = 42.0
				battle_status_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var battle_status_style := StyleBoxFlat.new()
				battle_status_style.bg_color = Color(0.03, 0.035, 0.05, 0.78)
				battle_status_style.set_corner_radius_all(8)
				battle_status_style.border_color = UiStyle.COLOR_LINE
				battle_status_style.set_border_width_all(1)
				battle_status_style.set_meta("tm_managed", true)
				battle_status_bar.add_theme_stylebox_override("panel", battle_status_style)
				add_child(battle_status_bar)
				Global.register_ui_element(battle_status_bar, "battle.status_bar")
				log_lbl = _lbl("", 14, Color(0.86, 0.88, 0.92))
				log_lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				log_lbl.offset_left = 14.0
				log_lbl.offset_right = -14.0
				log_lbl.offset_top = 4.0
				log_lbl.offset_bottom = -4.0
				# v52: ОДНА строка без переноса — длинный текст обрезается многоточием.
				log_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
				log_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
				log_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				log_lbl.clip_contents = true
				battle_status_bar.add_child(log_lbl)
				Global.register_ui_element(log_lbl, "battle.log")
				_build_battle_journal()
				_build_battle_command_panel()
				_apply_battle_ui_fonts()
				# v24: светлая/тёмная тема — перекрашиваем построенное и подписываемся
				# на переключение темы в настройках.
				ThemeManager.register_refresh(_apply_theme_to_battle_ui)
				_apply_theme_to_battle_ui()
				Global.register_ui_screen(self, "battle", bg)
func _apply_battle_ui_fonts() -> void:
				# v24: журнал боя и лог получают шрифт интерфейса явным образом.
				var body_font: Font = UiStyle.body_font()
				if body_font == null:
						return
				if is_instance_valid(log_lbl):
						log_lbl.add_theme_font_override("font", body_font)
				if is_instance_valid(turn_lbl):
						turn_lbl.add_theme_font_override("font", body_font)
				if is_instance_valid(battle_journal_text):
						battle_journal_text.add_theme_font_override("normal_font", body_font)
						battle_journal_text.add_theme_font_size_override("normal_font_size", 15)

func _apply_theme_to_battle_ui() -> void:
				# v24: перекраска «хрома» боя при смене светлой/тёмной темы.
				# v27: фон поля боя тоже следует теме (ColorRect с meta
				# battle_background; светлая тема — светлое поле).
				for child in get_children():
						if child is ColorRect and child.has_meta("battle_background"):
							(child as ColorRect).color = ThemeManager.c("bg")
							break
				if is_instance_valid(battle_journal_panel):
						ThemeManager.apply(battle_journal_panel)
				if is_instance_valid(preview_bg):
						ThemeManager.apply(preview_bg)
						var accent := ThemeManager.c("accent")
						if is_instance_valid(preview_title):
							preview_title.add_theme_color_override("font_color", accent)
				var dock := get_node_or_null("BattleCommandDock")
				if dock != null:
						ThemeManager.apply(dock)
				if is_instance_valid(turn_lbl):
						turn_lbl.add_theme_color_override("font_color", ThemeManager.c("text"))
				if is_instance_valid(log_lbl):
						log_lbl.add_theme_color_override("font_color", ThemeManager.c("text"))

func _build_battle_command_panel() -> void:
				# ПАНЕЛЬ КОМАНД СЛЕВА ВНИЗУ (v20): кнопки МЕНЮ, КЛАДБИЩЕ и ЖУРНАЛ БОЯ
				# в ОСНОВНОМ меню; СПЕЦСПОСОБНОСТЬ ЩИТА вынесена ОТДЕЛЬНО — своей
				# панелью ПРАВЕЕ основного меню. Обе панели подогнаны под размеры
				# кнопок (масштаб по содержимому, без фиксированных размеров), и
				# держатся в общем HBox у левого нижнего угла. Панель энергии
				# остаётся в своём месте без изменений.
				var dock := HBoxContainer.new()
				dock.name = "BattleCommandDock"
				dock.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
				dock.offset_left = 16.0
				dock.offset_top = -16.0
				dock.offset_right = 16.0
				dock.offset_bottom = -16.0
				dock.grow_horizontal = Control.GROW_DIRECTION_END
				dock.grow_vertical = Control.GROW_DIRECTION_BEGIN
				dock.add_theme_constant_override("separation", 12)
	# v70: панель команд (МЕНЮ/КЛАДБИЩЕ/ЖУРНАЛ + панель ЩИТА) — ВЫШЕ крови:
	# кровь погибшей карты (z 4096) больше не перекрывает кнопки.
				dock.z_as_relative = false
				dock.z_index = 3000
				add_child(dock)

				var panel := PanelContainer.new()
				panel.name = "BattleCommandPanel"
				var panel_style: StyleBoxFlat = UiStyle.panel_style(Color(0.035, 0.04, 0.055, 0.88), 14, UiStyle.COLOR_LINE)
				panel_style.content_margin_left = 10.0
				panel_style.content_margin_top = 10.0
				panel_style.content_margin_right = 10.0
				panel_style.content_margin_bottom = 10.0
				panel.add_theme_stylebox_override("panel", panel_style)
				dock.add_child(panel)
				var column := VBoxContainer.new()
				column.add_theme_constant_override("separation", 8)
				panel.add_child(column)

				# v24: счётчик ходов живёт на самой панели команд.
				if is_instance_valid(turn_lbl):
						turn_lbl.custom_minimum_size = Vector2(0, 28)
						turn_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
						column.add_child(turn_lbl)
						Global.register_ui_element(turn_lbl, "battle.turn_counter")

				menu_btn = Button.new()
				menu_btn.text = LocX.t("m_e_n_u")
				menu_btn.custom_minimum_size = Vector2(0, 44)
				menu_btn.focus_mode = Control.FOCUS_NONE
				_apply_metallic_button_style(menu_btn)
				menu_btn.pressed.connect(func(): AudioManager.play_sfx("click"); _pause_game())
				column.add_child(menu_btn)
				Global.register_ui_element(menu_btn, "battle.menu_button")

				var grave_btn := Button.new()
				grave_btn.text = LocX.t("graveyard")
				grave_btn.custom_minimum_size = Vector2(0, 44)
				grave_btn.focus_mode = Control.FOCUS_NONE
				_apply_metallic_button_style(grave_btn)
				grave_btn.pressed.connect(func(): AudioManager.play_sfx("click"); _show_graveyard())
				column.add_child(grave_btn)
				Global.register_ui_element(grave_btn, "battle.graveyard_button")

				battle_journal_button.text = LocX.t("battle_journal")
				battle_journal_button.custom_minimum_size = Vector2(0, 44)
				battle_journal_button.focus_mode = Control.FOCUS_NONE
				_apply_metallic_button_style(battle_journal_button)
				column.add_child(battle_journal_button)

				# СПЕЦСПОСОБНОСТЬ ЩИТА — ОТДЕЛЬНАЯ панель ПРАВЕЕ основного меню (v20):
				# клик запускает выбор передней/задней защиты для водяного щита,
				# значок можно перетащить прямо на защиту карты.
				# v172: СПОСОБНОСТИ В ДВЕ СТРОКИ (отзыв): раньше щит, стан, очистка и
				# способность забега шли ОДНОЙ горизонтальной линией. Теперь это сетка
				# 2 колонки x 2 ряда, заполненная ПО КОЛОНКАМ: 1-я способность (водный
				# щит) — слева сверху, 2-я (стан) — ПОД НЕЙ, 3-я (очистка) — СПРАВА ОТ
				# щита, 4-я (способность забега) — под третьей. Колонки равной ширины
				# держатся в общем HBox рядом с панелью команд — во ВСЕХ боях.
				var abilities_row := HBoxContainer.new()
				abilities_row.name = "BattleAbilitiesGrid"
				abilities_row.add_theme_constant_override("separation", 12)
				abilities_row.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				dock.add_child(abilities_row)
				var abilities_col_left := VBoxContainer.new()
				abilities_col_left.name = "BattleAbilitiesColLeft"
				abilities_col_left.add_theme_constant_override("separation", 12)
				abilities_row.add_child(abilities_col_left)
				var abilities_col_right := VBoxContainer.new()
				abilities_col_right.name = "BattleAbilitiesColRight"
				abilities_col_right.add_theme_constant_override("separation", 12)
				abilities_row.add_child(abilities_col_right)
				var shield_panel := PanelContainer.new()
				shield_panel.name = "BattleShieldPanel"
				var shield_panel_style: StyleBoxFlat = UiStyle.panel_style(Color(0.035, 0.04, 0.055, 0.88), 14, UiStyle.COLOR_LINE)
				shield_panel_style.content_margin_left = 10.0
				shield_panel_style.content_margin_top = 10.0
				shield_panel_style.content_margin_right = 10.0
				shield_panel_style.content_margin_bottom = 10.0
				shield_panel.add_theme_stylebox_override("panel", shield_panel_style)
				shield_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				abilities_col_left.add_child(shield_panel)
				panel_shield_button = WaterShieldAbilityButton.new()
				panel_shield_button.name = "PanelWaterShieldButton"
				panel_shield_button.battle_controller = self
				panel_shield_button.ghost_texture = SHIELD_ICON   # v187: картинка «призрака» переноса щита
				# v29: кнопка щита — КРУГ с крупной иконкой, БЕЗ надписи «ЩИТ».
				panel_shield_button.custom_minimum_size = Vector2(64, 64)
				panel_shield_button.focus_mode = Control.FOCUS_NONE
				panel_shield_button.text = ""
				panel_shield_button.icon = null
				panel_shield_button.tooltip_text = LocX.t("water_shield_cost_d_energy_click_then_pick_a_front_or_back_defen") % _water_shield_energy_cost()
				panel_shield_button.mouse_filter = Control.MOUSE_FILTER_STOP
				# v32: подложка кнопки щита — по теме (см. _apply_shield_button_visuals).
				panel_shield_button.pressed.connect(_on_water_shield_button_pressed)
				ThemeManager.register_refresh(_apply_shield_button_visuals)
				_apply_shield_button_visuals()
				var shield_icon := TextureRect.new()
				shield_icon.name = "PanelShieldIcon"
				shield_icon.texture = SHIELD_ICON
				shield_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				shield_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				shield_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				shield_icon.offset_left = 12.0
				shield_icon.offset_top = 12.0
				shield_icon.offset_right = -12.0
				shield_icon.offset_bottom = -12.0
				shield_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				panel_shield_button.add_child(shield_icon)
				shield_panel.add_child(panel_shield_button)
				_refresh_water_shield_button()

				# v85: КАЗИНО ЗАБЕГ — активируемая способность СВОЕЙ панелью рядом со
				# щитом (подкрепление / кувалда / двойник). Видна только когда в забеге
				# куплена способность; активировать можно ОДИН раз за бой.
				# v172: раскладка 2x2 по КОЛОНКАМ: стан — под щитом (левая колонка),
				# очистка и способность забега — правая колонка.
				_setup_stun_ability_button(abilities_col_left)
				_setup_cleanse_ability_button(abilities_col_right)
				# v187: ШЛЕПОК — под очисткой (щит+стан | очистка+шлепок); способность
				# забега — ТРЕТЬЕЙ колонкой, и только когда она есть в этом бою.
				_setup_slap_ability_button(abilities_col_right)
				var abilities_col_casino := VBoxContainer.new()
				abilities_col_casino.name = "BattleAbilitiesColCasino"
				abilities_col_casino.add_theme_constant_override("separation", 12)
				abilities_row.add_child(abilities_col_casino)
				_setup_casino_ability_button(abilities_col_casino)
				if abilities_col_casino.get_child_count() == 0:
					abilities_row.remove_child(abilities_col_casino)
					abilities_col_casino.queue_free()


# --- v131/v168: СТАН — отдельная способность игрока (как применение щита) ---
# Кнопка в доке рядом со щитом: клик — режим выбора, затем клик по карте
# ВРАГА — она пропустит следующую атаку (stun_turns). v168: применений
# СКОЛЬКО УГОДНО за бой (каждое стоит ЭНЕРГИЮ, по умолчанию 2), но цель —
# только НЕСВЯЗАННЫЙ враг (без связей с картами игрока): связанные и так
# «держатся» защитами, а несвязанные устраивают «ПРОРЫВ» — мгновенное
# поражение при численном превосходстве противника. Значок:
# res://assets/CardIcons/stun_ability.png (нет файла — значок щита).
const STUN_ABILITY_ICON_PATH := "res://assets/CardIcons/stun_ability.png"
var stun_ability_button: Button = null
var _stun_targeting := false
# v188: шейдер клипа иконки стана компилируется ОДИН раз за запуск (строка .code та же).
static var _stun_clip_shader: Shader = null

# v168: СТАН больше НЕ ограничен числом применений — он стоит ЭНЕРГИЮ
# (по умолчанию 2; как у щита/очистки, настраивается балансом
# «stun_energy_cost»). Оглушать можно ЛЮБОГО несвязанного врага.
func _stun_energy_cost() -> int:
	return maxi(0, roundi(_combat_value("stun_energy_cost", 2.0)))

func _can_use_stun() -> bool:
	return not _busy and not _battle_over and player_energy >= _stun_energy_cost()

func _setup_stun_ability_button(parent: Node) -> void:
	_stun_targeting = false
	if not is_instance_valid(parent):
		return
	var stun_panel := PanelContainer.new()
	stun_panel.name = "BattleStunPanel"
	var stun_panel_style: StyleBoxFlat = UiStyle.panel_style(Color(0.05, 0.035, 0.055, 0.88), 14, UiStyle.COLOR_LINE)
	stun_panel_style.content_margin_left = 10.0
	stun_panel_style.content_margin_top = 10.0
	stun_panel_style.content_margin_right = 10.0
	stun_panel_style.content_margin_bottom = 10.0
	stun_panel.add_theme_stylebox_override("panel", stun_panel_style)
	stun_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(stun_panel)
	stun_ability_button = WaterShieldAbilityButton.new()   # v187: переносимая способность (как щит)
	stun_ability_button.battle_controller = self
	stun_ability_button.drag_type = "stun"
	stun_ability_button.ghost_texture = _stun_ability_icon_texture()
	stun_ability_button.can_use_method = "_can_use_stun"
	stun_ability_button.name = "PanelStunAbilityButton"
	stun_ability_button.custom_minimum_size = Vector2(64, 64)
	stun_ability_button.focus_mode = Control.FOCUS_NONE
	stun_ability_button.text = ""
	stun_ability_button.mouse_filter = Control.MOUSE_FILTER_STOP
	stun_ability_button.pressed.connect(_on_stun_ability_pressed)
	# v142: правка отступа: блок иконки стана из v141 был вставлен с отступом 2 таба вместо 1 — parse error «Expected statement, found Indent» (Battle.gd:4913); сам код блока не менялся. Той же правкой выровнены 3 строки журнала поглощённого щитом урона (были на 1 таб глубже).
	# v141: иконка стана РАСТЯНУТА НА ВСЮ КНОПКУ и обрезается её скруглениями
	# (раньше значок сидел с отступами 12px на малой рабочей области кнопки).
	var stun_icon := TextureRect.new()
	stun_icon.name = "PanelStunIcon"
	stun_icon.texture = _stun_ability_icon_texture()
	stun_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stun_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	stun_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# v141: выходим за контент-поля стиля кнопки (18/9) — иконка = вся кнопка 64x64.
	stun_icon.offset_left = -18.0
	stun_icon.offset_top = -9.0
	stun_icon.offset_right = 18.0
	stun_icon.offset_bottom = 9.0
	stun_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var stun_clip_shader: Shader = _stun_clip_shader   # v188: шейдер клипа иконки стана — общий на процесс (static), а не новый Shader в каждом бою.
	if stun_clip_shader == null:
		stun_clip_shader = Shader.new()
		_stun_clip_shader = stun_clip_shader
	# v146: ЗОЛОТОЕ КОЛЬЦО РАМКИ рисуется в ЭТОМ ЖЕ шейдере (тот же SDF-контур, что
	# и клип иконки) — рамка совпадает с видимой иконкой при любом размере и скруглении
	# (панель-рамка 64x64 из v145 «не подходила по размеру» к иконке 100x82, отзыв №3).
	stun_clip_shader.code = "shader_type canvas_item;\nuniform float clip_radius = 12.0;\nuniform vec2 clip_size = vec2(64.0, 64.0);\nuniform float frame_width = 3.0;\nuniform vec4 frame_color : source_color = vec4(1.0, 0.82, 0.42, 0.9);\nvoid fragment() {\n\tvec2 half_size = clip_size * 0.5;\n\tvec2 p = UV * clip_size - half_size;\n\tvec2 q = abs(p) - (half_size - vec2(clip_radius));\n\tfloat dist = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - clip_radius;\n\tif (dist > frame_width) {\n\t\tCOLOR.a = 0.0;\n\t} else if (dist > 0.0) {\n\t\tCOLOR = frame_color;\n\t}\n}"
	var stun_clip_material := ShaderMaterial.new()
	stun_clip_material.shader = stun_clip_shader
	stun_clip_material.set_shader_parameter("clip_radius", 12.0)
	stun_clip_material.set_shader_parameter("clip_size", Vector2(64.0, 64.0))
	stun_icon.material = stun_clip_material
	stun_ability_button.add_child(stun_icon)
	# v146: панель-рамка «PanelStunFrame» УДАЛЕНА — рамку рисует шейдер клипа иконки
	# выше (кольцо по SDF-контуру); рамка больше не «не подходит по размеру» (отзыв №3).
	_apply_metallic_button_style(stun_ability_button)
	stun_panel.add_child(stun_ability_button)
	_refresh_stun_ability_button()

func _stun_ability_icon_texture() -> Texture2D:
	if ResourceLoader.exists(STUN_ABILITY_ICON_PATH):
		return load(STUN_ABILITY_ICON_PATH) as Texture2D
	return SHIELD_ICON

func _refresh_stun_ability_button() -> void:
	if not is_instance_valid(stun_ability_button):
		return
	# v168: кнопка тускнеет только когда НЕ ХВАТАЕТ ЭНЕРГИИ — применений
	# сколько угодно за бой.
	var stun_ready := player_energy >= _stun_energy_cost()
	stun_ability_button.modulate = Color(1, 1, 1, 1.0 if stun_ready else 0.35)
	if stun_ready:
		stun_ability_button.tooltip_text = LocX.t("stun_ability_tip") % _stun_energy_cost()
	else:
		stun_ability_button.tooltip_text = LocX.t("stun_ability_none") % _stun_energy_cost()

func _on_stun_ability_pressed() -> void:
	if _stun_targeting:
		_cancel_stun_targeting()
		if is_instance_valid(log_lbl):
			log_lbl.text = LocX.t("stun_cancel")
		return
	# v168: лимита применений НЕТ — нужна только энергия.
	if not _can_use_stun():
		if is_instance_valid(log_lbl):
			log_lbl.text = LocX.t("stun_ability_none") % _stun_energy_cost()
		return
	_clear_zone_action()
	_cancel_multi_def()
	_deselect_card()
	_stun_targeting = true
	if is_instance_valid(log_lbl):
		log_lbl.text = LocX.t("stun_ability_pick")

func _cancel_stun_targeting() -> void:
	_stun_targeting = false

func _apply_player_stun(card: Card) -> void:
	# v168: стан — только по НЕСВЯЗАННЫМ врагам (нет связей с картами
	# игрока): связанные «держатся» защитами, несвязанные — прорываются
	# и проигрывают бой за один ход. Клик по связанному врагу НЕ тратит
	# энергию — выбор цели продолжается.
	var stun_slot := card.get_parent() as Slot
	var stun_enemy_idx := -1
	if is_instance_valid(stun_slot):
		stun_enemy_idx = enemy_slots.find(stun_slot)
	if stun_enemy_idx < 0 or not _get_blockers_for(stun_enemy_idx).is_empty():
		if is_instance_valid(log_lbl):
			log_lbl.text = LocX.t("stun_ability_invalid")
		return
	# v168: применение стоит ЭНЕРГИЮ (лимитов нет); энергию проверяем и
	# ЗДЕСЬ — между нажатием и кликом по врагу она могла уйти.
	if player_energy < _stun_energy_cost():
		_cancel_stun_targeting()
		if is_instance_valid(log_lbl):
			log_lbl.text = LocX.t("stun_ability_none") % _stun_energy_cost()
		return
	player_energy -= _stun_energy_cost()
	card.stun_turns = maxi(1, card.stun_turns)
	card.update_stats()
	AudioManager.play_sfx("click")
	# v187: журнал боя — стан врага как дебафф (миниатюра).
	_append_battle_journal_entry(LocX.t("journal_stun_s") % LocX.t(card.data.title), "damage_out", [card])
	_cancel_stun_targeting()
	_refresh_ui()
	if is_instance_valid(log_lbl):
		log_lbl.text = LocX.t("stun_ability_done") % Loc.get_text(card.data.title)
	_spawn_status_text(_card_stat_center(card, "hp"), LocX.t("stun_ability_done") % Loc.get_text(card.data.title), Color(0.95, 0.8, 0.35))


# --- v166: ОЧИСТКА — отдельная способность игрока (как СТАН) -----------------
# Кнопка в доке рядом со станом: снимает ЗАГРЯЗНЕНИЕ с ОДНОЙ зоны защиты
# (верх/перед/зад) кликом по значку зоны. Работает во ВСЕХ битвах — и в
# забеге, и в обычном бою/кампании; применений сколько угодно (энергия).
# v169: ЗНАЧОК КНОПКИ ЗАМЕНЁН: светлая капля с пеной и искрами вместо
# текстуры загрязнения — assets/CardIcons/cleanse_ability.png (нет — щит).
const CLEANSE_ABILITY_ICON_PATH := "res://assets/CardIcons/cleanse_ability.png"
var cleanse_ability_button: Button = null
var _cleanse_targeting := false
# v188: шейдер клипа иконки очистки компилируется ОДИН раз за запуск (строка .code та же).
static var _cleanse_clip_shader: Shader = null

# v167: ОЧИСТКА больше НЕ ограничена числом применений — она стоит ЭНЕРГИЮ
# (по умолчанию 2; как у щита, настраивается балансом «cleanse_energy_cost»).
func _cleanse_energy_cost() -> int:
				return maxi(0, roundi(_combat_value("cleanse_energy_cost", 2.0)))

func _can_use_cleanse() -> bool:
				return not _busy and not _battle_over and player_energy >= _cleanse_energy_cost()

func _setup_cleanse_ability_button(parent: Node) -> void:
				_cleanse_targeting = false
				if not is_instance_valid(parent):
					return
				var cleanse_panel := PanelContainer.new()
				cleanse_panel.name = "BattleCleansePanel"
				var cleanse_panel_style: StyleBoxFlat = UiStyle.panel_style(Color(0.035, 0.05, 0.055, 0.88), 14, UiStyle.COLOR_LINE)
				cleanse_panel_style.content_margin_left = 10.0
				cleanse_panel_style.content_margin_top = 10.0
				cleanse_panel_style.content_margin_right = 10.0
				cleanse_panel_style.content_margin_bottom = 10.0
				cleanse_panel.add_theme_stylebox_override("panel", cleanse_panel_style)
				cleanse_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				parent.add_child(cleanse_panel)
				cleanse_ability_button = WaterShieldAbilityButton.new()   # v187: переносимая способность (как щит)
				cleanse_ability_button.battle_controller = self
				cleanse_ability_button.drag_type = "cleanse"
				cleanse_ability_button.ghost_texture = _cleanse_ability_icon_texture()
				cleanse_ability_button.can_use_method = "_can_use_cleanse"
				cleanse_ability_button.name = "PanelCleanseAbilityButton"
				cleanse_ability_button.custom_minimum_size = Vector2(64, 64)
				cleanse_ability_button.focus_mode = Control.FOCUS_NONE
				cleanse_ability_button.text = ""
				cleanse_ability_button.mouse_filter = Control.MOUSE_FILTER_STOP
				cleanse_ability_button.pressed.connect(_on_cleanse_ability_pressed)
				# v166/v169: иконка очистки растянута на всю кнопку, обрезана скруглениями и
				# обведена ГОЛУБЫМ кольцом шейдера (как стан у v146; кольцо голубое — «вода»).
				var cleanse_icon := TextureRect.new()
				cleanse_icon.name = "PanelCleanseIcon"
				cleanse_icon.texture = _cleanse_ability_icon_texture()
				cleanse_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				cleanse_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				cleanse_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				cleanse_icon.offset_left = -18.0
				cleanse_icon.offset_top = -9.0
				cleanse_icon.offset_right = 18.0
				cleanse_icon.offset_bottom = 9.0
				cleanse_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var cleanse_clip_shader: Shader = _cleanse_clip_shader   # v188: шейдер клипа иконки очистки — общий на процесс (static), а не новый Shader в каждом бою.
				if cleanse_clip_shader == null:
					cleanse_clip_shader = Shader.new()
					_cleanse_clip_shader = cleanse_clip_shader
				cleanse_clip_shader.code = "shader_type canvas_item;\nuniform float clip_radius = 12.0;\nuniform vec2 clip_size = vec2(64.0, 64.0);\nuniform float frame_width = 3.0;\nuniform vec4 frame_color : source_color = vec4(0.45, 0.85, 1.0, 0.9);\nvoid fragment() {\n\tvec2 half_size = clip_size * 0.5;\n\tvec2 p = UV * clip_size - half_size;\n\tvec2 q = abs(p) - (half_size - vec2(clip_radius));\n\tfloat dist = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - clip_radius;\n\tif (dist > frame_width) {\n\t\tCOLOR.a = 0.0;\n\t} else if (dist > 0.0) {\n\t\tCOLOR = frame_color;\n\t}\n}"
				var cleanse_clip_material := ShaderMaterial.new()
				cleanse_clip_material.shader = cleanse_clip_shader
				cleanse_clip_material.set_shader_parameter("clip_radius", 12.0)
				cleanse_clip_material.set_shader_parameter("clip_size", Vector2(64.0, 64.0))
				cleanse_icon.material = cleanse_clip_material
				cleanse_ability_button.add_child(cleanse_icon)
				_apply_metallic_button_style(cleanse_ability_button)
				cleanse_panel.add_child(cleanse_ability_button)
				_refresh_cleanse_ability_button()

func _cleanse_ability_icon_texture() -> Texture2D:
				if ResourceLoader.exists(CLEANSE_ABILITY_ICON_PATH):
					return load(CLEANSE_ABILITY_ICON_PATH) as Texture2D
				return SHIELD_ICON

func _refresh_cleanse_ability_button() -> void:
				if not is_instance_valid(cleanse_ability_button):
					return
				# v167: кнопка тускнеет только когда НЕ ХВАТАЕТ ЭНЕРГИИ —
				# применений сколько угодно за бой.
				var cleanse_ready := player_energy >= _cleanse_energy_cost()
				cleanse_ability_button.modulate = Color(1, 1, 1, 1.0 if cleanse_ready else 0.35)
				if cleanse_ready:
					cleanse_ability_button.tooltip_text = LocX.t("cleanse_ability_tip") % _cleanse_energy_cost()
				else:
					cleanse_ability_button.tooltip_text = LocX.t("cleanse_ability_none") % _cleanse_energy_cost()

func _on_cleanse_ability_pressed() -> void:
				if _cleanse_targeting:
					_cancel_cleanse_targeting()
					if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("cleanse_cancel")
					return
				# v167: лимита применений НЕТ — нужна только энергия.
				if not _can_use_cleanse():
					if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("cleanse_ability_none") % _cleanse_energy_cost()
					return
				_clear_zone_action()
				_cancel_multi_def()
				_deselect_card()
				_cleanse_targeting = true
				if is_instance_valid(log_lbl):
					log_lbl.text = LocX.t("cleanse_ability_pick")

func _cancel_cleanse_targeting() -> void:
				_cleanse_targeting = false

# v166: применить ОЧИСТКУ: убрать загрязнение с зоны (своей или вражеской),
# обновить оверлей защиты, поднять опыт «чистки» и показать надпись.
func _apply_zone_cleanse(card: Card, zone: String) -> void:
				# v167: применение стоит ЭНЕРГИЮ (лимитов нет); энергию проверяем и
				# ЗДЕСЬ — между нажатием и кликом по зоне она могла уйти.
				if player_energy < _cleanse_energy_cost():
					_cancel_cleanse_targeting()
					if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("cleanse_ability_none") % _cleanse_energy_cost()
					return
				player_energy -= _cleanse_energy_cost()
				# v187: журнал боя — очистка зоны (до снятия грязи — та же карта).
				var cleanse_owner: Card = card
				match zone:
					"top":
						card.is_dirty_top = false
						card.gain_action_experience("clean_dirty_top")
					"front":
						card.is_dirty_front = false
						card.gain_action_experience("clean_dirty_front")
					"back":
						card.is_dirty_back = false
						card.gain_action_experience("clean_dirty_back")
				card.gain_action_experience("clean_dirty_defense")
				card.update_stats()
				AudioManager.play_sfx("click")
				# v187: журнал боя — очистка как снятый дебафф (миниатюра).
				_append_battle_journal_entry(LocX.t("journal_cleanse_s_s") % [LocX.t(cleanse_owner.data.title), LocX.zone_name(zone)], "info", [cleanse_owner])
				_cancel_cleanse_targeting()
				_refresh_ui()
				if is_instance_valid(log_lbl):
					log_lbl.text = LocX.t("cleanse_ability_done")
				_spawn_status_text(_card_stat_center(card, zone), LocX.t("cleanse_ability_done"), Color(0.55, 0.95, 0.6))

# --- v187: ШЛЕПОК — способность игрока (как щит/стан/очистка) ----------------
# Кнопка в доке способностей; переносится с дока на СВОЮ карту на столе
# (клик по кнопке — режим выбора, затем клик по карте — тоже работает).
# Цена — энергия (баланс «slap_energy_cost», по умолчанию 4), действие —
# каждая защита карты получает прибавку («slap_defense_amount», по умолчанию 6)
# К МАКСИМУМУ и к текущему значению — до конца боя. Смысл: энергия нужна
# игроку, даже когда все карты уже выложены на стол. Прибавка хранится плоским
# модификатором карты (casino_run_flat_mods) — переживает пересчёт уровня
# карты и ограничение «перегрева» в начале хода. Значок — рисуется кодом
# (ладонь со вспышкой), файл res://assets/CardIcons/slap_ability.png не нужен.
const SLAP_ABILITY_ICON_PATH := "res://assets/CardIcons/slap_ability.png"
var slap_ability_button: Button = null
var _slap_targeting := false
var _slap_icon_cache: Texture2D = null

func _slap_energy_cost() -> int:
	return maxi(0, roundi(_combat_value("slap_energy_cost", 4.0)))

func _slap_defense_amount() -> int:
	return maxi(1, roundi(_combat_value("slap_defense_amount", 6.0)))

func _can_use_slap() -> bool:
	return not _busy and not _battle_over and player_energy >= _slap_energy_cost()

# Цель шлепка — своя карта на столе с хотя бы одной зоной защиты.
func _can_apply_slap(card: Card) -> bool:
	if not _can_use_slap() or not is_instance_valid(card) or not card.is_on_board or card.is_enemy_card or card.data == null:
		return false
	var slap_slot := card.get_parent() as Slot
	if slap_slot == null or slap_slot.is_enemy_slot or slap_slot.current_card != card:
		return false
	return int(card.data.def_front) > 0 or int(card.data.def_top) > 0 or int(card.data.def_back) > 0

func _setup_slap_ability_button(parent: Node) -> void:
	_slap_targeting = false
	if not is_instance_valid(parent):
		return
	var slap_panel := PanelContainer.new()
	slap_panel.name = "BattleSlapPanel"
	var slap_panel_style: StyleBoxFlat = UiStyle.panel_style(Color(0.05, 0.04, 0.05, 0.88), 14, UiStyle.COLOR_LINE)
	slap_panel_style.content_margin_left = 10.0
	slap_panel_style.content_margin_top = 10.0
	slap_panel_style.content_margin_right = 10.0
	slap_panel_style.content_margin_bottom = 10.0
	slap_panel.add_theme_stylebox_override("panel", slap_panel_style)
	slap_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	parent.add_child(slap_panel)
	# v187: кнопка-«переносилка» (как щит): клик — режим выбора, перенос — сразу на карту.
	slap_ability_button = WaterShieldAbilityButton.new()
	slap_ability_button.name = "PanelSlapAbilityButton"
	slap_ability_button.battle_controller = self
	slap_ability_button.drag_type = "slap"
	slap_ability_button.ghost_texture = _slap_icon_texture()
	slap_ability_button.can_use_method = "_can_use_slap"
	slap_ability_button.custom_minimum_size = Vector2(64, 64)
	slap_ability_button.focus_mode = Control.FOCUS_NONE
	slap_ability_button.text = ""
	slap_ability_button.mouse_filter = Control.MOUSE_FILTER_STOP
	slap_ability_button.pressed.connect(_on_slap_ability_pressed)
	# Иконка растянута на всю кнопку и обрезана скруглениями, розовое кольцо шейдера
	# (как стан/очистка). Выходит за контент-поля стиля кнопки (18/9).
	var slap_icon := TextureRect.new()
	slap_icon.name = "PanelSlapIcon"
	slap_icon.texture = _slap_icon_texture()
	slap_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	slap_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	slap_icon.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	slap_icon.offset_left = -18.0
	slap_icon.offset_top = -9.0
	slap_icon.offset_right = 18.0
	slap_icon.offset_bottom = 9.0
	slap_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var slap_clip_shader := Shader.new()
	slap_clip_shader.code = "shader_type canvas_item;\nuniform float clip_radius = 12.0;\nuniform vec2 clip_size = vec2(64.0, 64.0);\nuniform float frame_width = 3.0;\nuniform vec4 frame_color : source_color = vec4(0.96, 0.55, 0.72, 0.9);\nvoid fragment() {\n\tvec2 half_size = clip_size * 0.5;\n\tvec2 p = UV * clip_size - half_size;\n\tvec2 q = abs(p) - (half_size - vec2(clip_radius));\n\tfloat dist = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - clip_radius;\n\tif (dist > frame_width) {\n\t\tCOLOR.a = 0.0;\n\t} else if (dist > 0.0) {\n\t\tCOLOR = frame_color;\n\t}\n}"
	var slap_clip_material := ShaderMaterial.new()
	slap_clip_material.shader = slap_clip_shader
	slap_clip_material.set_shader_parameter("clip_radius", 12.0)
	slap_clip_material.set_shader_parameter("clip_size", Vector2(64.0, 64.0))
	slap_icon.material = slap_clip_material
	slap_ability_button.add_child(slap_icon)
	_apply_metallic_button_style(slap_ability_button)
	slap_panel.add_child(slap_ability_button)
	_refresh_slap_ability_button()

func _slap_icon_texture() -> Texture2D:
	if ResourceLoader.exists(SLAP_ABILITY_ICON_PATH):
		return load(SLAP_ABILITY_ICON_PATH) as Texture2D
	if _slap_icon_cache == null:
		_slap_icon_cache = _bake_slap_icon()
	if _slap_icon_cache != null:
		return _slap_icon_cache
	return SHIELD_ICON

# v187: Значок шлепка печётся один раз: тёмная скруглённая плитка, ладонь
# (с 4 пальцами и большим пальцем) и вспышка удара справа вверху.
func _bake_slap_icon() -> Texture2D:
	var side := 96
	var image := Image.create(side, side, false, Image.FORMAT_RGBA8)
	var tile_radius := 0.2
	var palm_center := Vector2(0.44, 0.62)
	var palm_half := Vector2(0.17, 0.15)
	var fingers := [
		[Vector2(0.30, 0.50), Vector2(0.29, 0.30), 0.043],
		[Vector2(0.40, 0.48), Vector2(0.40, 0.22), 0.046],
		[Vector2(0.50, 0.48), Vector2(0.51, 0.24), 0.046],
		[Vector2(0.59, 0.50), Vector2(0.61, 0.33), 0.042]
	]
	var thumb_a := Vector2(0.30, 0.66)
	var thumb_b := Vector2(0.14, 0.52)
	var sparks := [
		[Vector2(0.72, 0.33), Vector2(0.80, 0.24), 0.016],
		[Vector2(0.77, 0.43), Vector2(0.89, 0.41), 0.016],
		[Vector2(0.67, 0.25), Vector2(0.70, 0.13), 0.016]
	]
	var palm_color := Color(0.99, 0.80, 0.56)
	var palm_shade := Color(0.88, 0.62, 0.40)
	var outline := Color(0.26, 0.11, 0.09)
	var spark_color := Color(1.0, 0.96, 0.74)
	var tile_color := Color(0.09, 0.09, 0.12, 0.92)
	for py in range(side):
		for px in range(side):
			var p := Vector2((float(px) + 0.5) / float(side), (float(py) + 0.5) / float(side))
			var color := Color(0.0, 0.0, 0.0, 0.0)
			var q_tile := (p - Vector2(0.5, 0.5)).abs() - (Vector2(0.5, 0.5) - Vector2(tile_radius, tile_radius))
			var d_tile := Vector2(maxf(q_tile.x, 0.0), maxf(q_tile.y, 0.0)).length() + minf(maxf(q_tile.x, q_tile.y), 0.0) - tile_radius
			if d_tile < 0.0:
				color = tile_color
			var q_palm := (p - palm_center).abs() - (palm_half - Vector2(0.08, 0.08))
			var d_hand := Vector2(maxf(q_palm.x, 0.0), maxf(q_palm.y, 0.0)).length() + minf(maxf(q_palm.x, q_palm.y), 0.0) - 0.08
			for finger_value in fingers:
				var finger: Array = finger_value
				d_hand = minf(d_hand, _sdf_segment(p, finger[0], finger[1]) - float(finger[2]))
			d_hand = minf(d_hand, _sdf_segment(p, thumb_a, thumb_b) - 0.045)
			var spark_dist := 1.0
			for spark_value in sparks:
				var spark: Array = spark_value
				spark_dist = minf(spark_dist, _sdf_segment(p, spark[0], spark[1]) - float(spark[2]))
			if spark_dist < 0.0:
				color = spark_color if spark_dist > -0.012 else outline
			elif d_hand < 0.0:
				if d_hand > -0.012:
					color = outline
				else:
					var shade := clampf((p.y - 0.22) / 0.5, 0.0, 1.0)
					color = palm_color.lerp(palm_shade, shade)
			image.set_pixel(px, py, color)
	return ImageTexture.create_from_image(image)

func _sdf_segment(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := clampf((p - a).dot(ab) / maxf(ab.dot(ab), 0.000001), 0.0, 1.0)
	return (p - (a + ab * t)).length()

func _refresh_slap_ability_button() -> void:
	if not is_instance_valid(slap_ability_button):
		return
	var slap_ready := player_energy >= _slap_energy_cost()
	slap_ability_button.modulate = Color(1, 1, 1, 1.0 if slap_ready else 0.35)
	if slap_ready:
		slap_ability_button.tooltip_text = LocX.t("slap_ability_tip") % [_slap_energy_cost(), _slap_defense_amount()]
	else:
		slap_ability_button.tooltip_text = LocX.t("slap_ability_none") % _slap_energy_cost()

func _on_slap_ability_pressed() -> void:
	if _slap_targeting:
		_cancel_slap_targeting()
		if is_instance_valid(log_lbl):
			log_lbl.text = LocX.t("slap_cancel")
		return
	if not _can_use_slap():
		if is_instance_valid(log_lbl):
			log_lbl.text = LocX.t("slap_ability_none") % _slap_energy_cost()
		return
	_clear_zone_action()
	_cancel_multi_def()
	_deselect_card()
	_slap_targeting = true
	if is_instance_valid(log_lbl):
		log_lbl.text = LocX.t("slap_ability_pick")

func _cancel_slap_targeting() -> void:
	_slap_targeting = false

# v187: применить ШЛЕПОК: прибавка к МАКСИМУМУ и текущим защитам карты до конца боя.
func _apply_player_slap(card: Card) -> void:
	if not _can_apply_slap(card):
		if is_instance_valid(log_lbl):
			log_lbl.text = LocX.t("slap_ability_invalid") if not is_instance_valid(card) or card.is_enemy_card or not card.is_on_board else LocX.t("slap_ability_none") % _slap_energy_cost()
		_cancel_slap_targeting()
		return
	var amount := _slap_defense_amount()
	player_energy -= _slap_energy_cost()
	# v196: ШЛЕПОК — бонус ДО КОНЦА ФАЗЫ АТАКИ этого хода (не до конца боя). Для каждой
	# затронутой зоны запоминаем значение ДО шлепка (base) и прибавку (bonus): повторный
	# шлепок в том же ходу прибавляет к bonus, base остаётся первым. Снимается в
	# _expire_slap_bonuses (конец _combat_phase) и в конце боя.
	_slap_record_zones(card, amount)
	card.add_battle_defense_bonus(amount)
	card.set_meta("slap_defense", int(card.get_meta("slap_defense", 0)) + amount)
	AudioManager.play_sfx("defense")
	_cancel_slap_targeting()
	_refresh_ui()
	_update_lines_and_auras()
	_refresh_card_status_chips(card)
	_spawn_status_text(card.get_global_rect().get_center(), LocX.t("slap_ability_done_d") % amount, Color(1.0, 0.78, 0.45))
	if is_instance_valid(log_lbl):
		log_lbl.text = LocX.t("slap_ability_done_card_s") % LocX.t(card.data.title)
	# v187: журнал боя — шлепок как бафф (миниатюра карты).
	_append_battle_journal_entry(LocX.t("journal_slap_d_s") % [LocX.t(card.data.title), amount], "damage_out", [card])

# v187: «+N к защитам» от шлепка — значок в списке бафов карты (как «+N» атаки
# от метки убийства). В забеге не показывается (v125: постоянные прибавки к защитам
# в забеге значками не показываются — статы видны цифрами).
func _slap_defense_text(card: Card) -> String:
	if not is_instance_valid(card) or card.is_enemy_card or card.data == null:
		return ""
	var total := int(card.get_meta("slap_defense", 0))
	if total <= 0:
		return ""
	return LocX.t("slap_badge_d") % total

# v196: записи ШЛЕПКА по зонам карты: meta "slap_zones" = {zone: {"base": int, "bonus": int}}.
# Зоны — те же, что прибавляет Card.add_battle_defense_bonus (максимум зоны больше нуля).
# base — значение зоны ДО шлепка (запоминается один раз), bonus — суммарная прибавка всех
# шлепков этого хода.
func _slap_record_zones(card: Card, amount: int) -> void:
	if not is_instance_valid(card) or card.data == null or amount == 0:
		return
	var slap_zones: Dictionary = card.get_meta("slap_zones", {})
	for zone_pair in [["front", "def_front"], ["top", "def_top"], ["back", "def_back"]]:
		if int(card.data.get(str(zone_pair[1]))) <= 0:
			continue
		var zone := str(zone_pair[0])
		if not slap_zones.has(zone):
			slap_zones[zone] = {"base": int(card.get("current_" + zone)), "bonus": 0}
		var entry: Dictionary = slap_zones[zone]
		entry["bonus"] = int(entry.get("bonus", 0)) + amount
	card.set_meta("slap_zones", slap_zones)

# v196: ШЛЕПОК спадает в КОНЦЕ фазы атаки хода (вызов в _do_end_turn сразу после
# _combat_phase) и в конце боя (_show_end_game_ui). Для каждой карты игрока на столе и в
# руке, для каждой зоны с активным шлепком: current = min(current, base) — зона, которую
# не атаковали или урон по которой не превысил бонус, возвращается к значению до шлепка;
# если урон больше бонуса, остаётся текущее значение (base − (урон − бонус)). Максимум
# зоны и плоская прибавка возвращаются к значениям до шлепка (Card.expire_slap_zone),
# бейдж «ЗАЩ +N» снимается. На следующий ход бонус не переносится.
func _expire_slap_bonuses() -> void:
	for card in _slap_candidate_cards():
		if not is_instance_valid(card) or not card.has_meta("slap_zones"):
			continue
		var slap_zones: Dictionary = card.get_meta("slap_zones", {})
		for zone_variant in slap_zones.keys():
			var entry: Dictionary = slap_zones[zone_variant]
			card.expire_slap_zone(str(zone_variant), int(entry.get("base", 0)), int(entry.get("bonus", 0)))
		card.remove_meta("slap_zones")
		card.remove_meta("slap_defense")
		card.update_stats()
		_refresh_card_status_chips(card)

# v196: карты игрока на столе и в руке — кандидаты на снятие ШЛЕПКА.
func _slap_candidate_cards() -> Array[Card]:
	var cards: Array[Card] = []
	for p_slot in player_slots:
		if is_instance_valid(p_slot) and is_instance_valid(p_slot.current_card) and not cards.has(p_slot.current_card):
			cards.append(p_slot.current_card)
	if is_instance_valid(hand):
		for child in hand.get_children():
			if child is Card and is_instance_valid(child) and not cards.has(child):
				cards.append(child)
	return cards

# --- v187: СПОСОБНОСТИ ПЕРЕНОСОМ ---------------------------------------------
# Общая точка для Card._can_drop_data/_drop_data: кнопка способности (стан,
# очистка, шлепок — как щит с v29) переносится на карту. Годность цели решают
# те же правила, что в режиме выбора кликом.
func _can_apply_drag_ability(ability_type: String, card: Card, zone: String) -> bool:
	match ability_type:
		"stun":
			return _can_apply_stun(card)
		"cleanse":
			return _can_apply_cleanse(card, zone)
		"slap":
			return _can_apply_slap(card)
	return false

func _apply_drag_ability(ability_type: String, card: Card, zone: String) -> void:
	match ability_type:
		"stun":
			_apply_player_stun(card)
		"cleanse":
			_apply_zone_cleanse(card, zone)
		"slap":
			_apply_player_slap(card)

# СТАН переносом: цель — несвязанный враг на столе (как кликом в режиме выбора).
func _can_apply_stun(card: Card) -> bool:
	if not _can_use_stun() or not is_instance_valid(card) or not card.is_on_board or not card.is_enemy_card:
		return false
	var stun_slot := card.get_parent() as Slot
	var stun_enemy_idx := enemy_slots.find(stun_slot) if is_instance_valid(stun_slot) else -1
	if stun_enemy_idx < 0 or enemy_slots[stun_enemy_idx].current_card != card:
		return false
	return _get_blockers_for(stun_enemy_idx).is_empty()

# ОЧИСТКА переносом: цель — загрязнённая зона защиты любой карты на столе.
func _can_apply_cleanse(card: Card, zone: String) -> bool:
	if not _can_use_cleanse() or not is_instance_valid(card) or not card.is_on_board:
		return false
	match zone:
		"top":
			return card.is_dirty_top
		"front":
			return card.is_dirty_front
		"back":
			return card.is_dirty_back
	return false

# --- КАЗИНО ЗАБЕГ: активируемая способность (v85) -----------------------------

var _casino_ability_uses_left := 1

func _setup_casino_ability_button(parent: Node) -> void:
				_casino_ability = {}
				_casino_ability_used = false
				_casino_ability_uses_left = 1
				var ability_value: Variant = _casino_modifiers().get("casino_ability", {})
				if ability_value is Dictionary and not (ability_value as Dictionary).is_empty():
						_casino_ability = ability_value
						# v114: число использований за бой (перки призывателя и «Взрыв» дамагера).
						_casino_ability_uses_left = maxi(1, int(_casino_ability.get("uses", 1)))
				# v117/v133: призыв КЛАССА «призыватель» — АВТО-способность карты (кнопки
				# нет) и живёт в ОТДЕЛЬНОМ словаре _casino_class_summon (модификатор
				# casino_class_summon от Casino.gd); читаем ДО выхода — авто-призыв
				# работает и когда кнопки-способности нет вовсе. КНОПКА — для способностей
				# ИГРОКА: купленный «ЗОВ» команд, стан, «взрыв», клон.
				var class_summon_value: Variant = _casino_modifiers().get("casino_class_summon", {})
				if class_summon_value is Dictionary and not (class_summon_value as Dictionary).is_empty():
					_casino_class_summon = class_summon_value
				if _casino_ability.is_empty() or not is_instance_valid(parent):
						return
				if bool(_casino_ability.get("class_summon", false)):
					# старое сохранение: классовый словарь в ability — кнопки не создаём.
					_casino_class_summon = _casino_ability
					return
				# v135: СТАН — уже есть отдельная кнопка со ЗНАЧКОМ (см. выше
				# _setup_stun_ability_button); текстовая кнопка «СТАН» без картинки
				# из этой же панели больше НЕ дублируется (было ДВЕ кнопки стана).
				if str(_casino_ability.get("kind", "")) == "stun":
					_casino_ability = {}
					return
				var casino_panel := PanelContainer.new()
				casino_panel.name = "BattleCasinoAbilityPanel"
				var casino_panel_style: StyleBoxFlat = UiStyle.panel_style(Color(0.05, 0.045, 0.02, 0.88), 14, UiStyle.COLOR_LINE)
				casino_panel_style.content_margin_left = 10.0
				casino_panel_style.content_margin_top = 10.0
				casino_panel_style.content_margin_right = 10.0
				casino_panel_style.content_margin_bottom = 10.0
				casino_panel.add_theme_stylebox_override("panel", casino_panel_style)
				casino_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				parent.add_child(casino_panel)
				panel_casino_button = Button.new()
				panel_casino_button.name = "PanelCasinoAbilityButton"
				panel_casino_button.custom_minimum_size = Vector2(64, 64)
				panel_casino_button.focus_mode = Control.FOCUS_NONE
				panel_casino_button.clip_text = true
				panel_casino_button.text = LocX.t("casino_battle_btn_" + str(_casino_ability.get("kind", "")))
				panel_casino_button.add_theme_font_size_override("font_size", 16)
				panel_casino_button.mouse_filter = Control.MOUSE_FILTER_STOP
				panel_casino_button.pressed.connect(_on_casino_ability_pressed)
				_apply_metallic_button_style(panel_casino_button)
				casino_panel.add_child(panel_casino_button)
				_refresh_casino_ability_button()

# v90: секция «КАЗИНО В БОЮ» (ставка на исход боя) удалена целиком.

# --- v86: ТЕСТОВЫЙ чит забега — «ownb» ---------------------------------------

func _ownb_cheat_buffer(event: InputEventKey) -> void:
				# В боях забега наберите «ownb» — раунд завершается автопобедой (для теста).
				if not Global.casino_battle_active or str(Global.casino_battle_meta.get("kind", "")) != "run":
					return
				if _battle_over:
					return
				if event.unicode <= 0:
					return
				var ch := char(event.unicode).to_lower()
				if ch.length() != 1 or ch < "a" or ch > "z":
					return
				_ownb_buffer = (_ownb_buffer + ch).right(8)
				if _ownb_buffer.ends_with("ownb"):
					_ownb_buffer = ""
					_cheat_force_run_win()

func _cheat_force_run_win() -> void:
				# Автопобеда раунда забега: враги считаются уничтоженными.
				if is_instance_valid(log_lbl):
					log_lbl.text = LocX.t("casino_cheat_win")
				_battle_over = true
				_play_victory_animation()

func _refresh_casino_ability_button() -> void:
				if not is_instance_valid(panel_casino_button):
						return
				# v114: способность тратит заданное перками число использований.
				panel_casino_button.disabled = _casino_ability_uses_left <= 0 or _battle_over
				panel_casino_button.tooltip_text = _casino_ability_tooltip()

# v109: СТАН — активная способность забега «как щит» (отзыв): при нажатии
# оглушает часть врагов — их атаки в ЭТОМ ходу блокируются (stun_turns),
# в СЛЕДУЮЩЕМ ходу застанённые бьют ЗЛЕЕ (×1.5; перк танка — ×1.25).
# «Блокирует атаки врагов, если карт меньше»: стан выравнивает число
# атакующих по числу карт игрока (минимум один враг).
func _casino_stun_enemies() -> bool:
				var candidates: Array = []
				for e_slot in enemy_slots:
								if is_instance_valid(e_slot) and is_instance_valid(e_slot.current_card):
												candidates.append(e_slot.current_card)
				if candidates.is_empty():
								if is_instance_valid(log_lbl):
												log_lbl.text = LocX.t("casino_battle_no_targets")
								return false
				var player_count := 0
				for p_slot in player_slots:
								if is_instance_valid(p_slot) and is_instance_valid(p_slot.current_card):
												player_count += 1
				var stun_count := maxi(1, candidates.size() - player_count)
				stun_count = mini(stun_count + maxi(0, int(_casino_modifiers().get("casino_stun_extra", 0))), candidates.size())
				candidates.shuffle()
				var stunned := 0
				for enemy_value in candidates:
								if stunned >= stun_count:
												break
								var enemy_card: Card = enemy_value
								if enemy_card.stun_turns > 0:
												continue
								enemy_card.stun_turns = 1
								enemy_card.set_meta("casino_stun_revenge_turn", turn + 1)
								enemy_card.set_status(LocX.t("casino_stun_badge"), Color(0.65, 0.85, 1.0))
								enemy_card.update_stats()
								stunned += 1
				if stunned <= 0:
								if is_instance_valid(log_lbl):
												log_lbl.text = LocX.t("casino_battle_no_targets")
								return false
				if is_instance_valid(log_lbl):
								log_lbl.text = LocX.t("casino_stun_log_d") % stunned
				_refresh_all_card_status_chips()
				_refresh_ui()
				return true

# v109: множитель МЕСТИ застанённых (ход после стана).
func _casino_stun_revenge_multiplier(e_card: Card) -> float:
	# v191: обёртка — правило в BattleRules.stun_revenge_multiplier; бой и прогноз берут множитель из снимка карты.
	if not is_instance_valid(e_card):
		return 1.0
	return BattleRulesScript.stun_revenge_multiplier(int(e_card.get_meta("casino_stun_revenge_turn", -1)), turn, bool(_casino_modifiers().get("casino_stun_soft", false)))

# v114: КРИТ КАРТЫ — шанс и множитель читаются ПЕР-КАРТОЧНО из card_buffs
# (ключи crit_bonus/crit_mult кладут перки классов КРИТОГРАБИТЕЛЯ и ДАМАГЕРА
# в card_buffs карты в Casino.gd). Сюда же множится УСИЛЕНИЕ контратаки
# (counter_mult перков танка/критограбителя): функция вызывается во ВСЕХ
# ветках подсчёта контратак.
func _casino_crit_multiplier(card: Card, target: Card = null) -> float:
	# v191: обёртка — правило в BattleRules.crit_multiplier (контратака берёт его через BattleRules.counter_steps).
	if not is_instance_valid(card) or not Global.casino_battle_active:
		return 1.0
	if card.is_enemy_card:
		return 1.0
	var crit: Dictionary = BattleRulesScript.crit_multiplier(_rules_card_state(card), target.current_defense if is_instance_valid(target) else 0, false)
	if bool(crit["crit"]) and is_instance_valid(log_lbl):
		log_lbl.text = LocX.t("casino_crit_log")
	return float(crit["multiplier"])

# v114: ЧИСЛОВОЙ ключ card_buffs карты (crit_bonus/crit_mult/counter_mult/
# dmg_cut/heal_bonus/heal_gift/heal_inspire — перки классов) или 0.
func _casino_card_number(card: Card, buff_key: String) -> float:
				if not is_instance_valid(card) or card.data == null:
								return 0.0
				var raw_buffs: Variant = _casino_modifiers().get("card_buffs", {})
				if not (raw_buffs is Dictionary):
								return 0.0
				var raw_entry: Variant = (raw_buffs as Dictionary).get(str(card.data.database_id), {})
				if not (raw_entry is Dictionary):
								return 0.0
				return float((raw_entry as Dictionary).get(buff_key, 0.0))

# v141: СКОЛЬКО источников МУЛЬТИЛЕЧЕНИЯ у карты: предмет магазина + перк +
# перк команды. Значение card_buffs["multiheal"] теперь ЧИСЛО (стакается, +1
# цель на источник); старые булевы сейвы считаются одним источником.
func _casino_multiheal_count(card: Card) -> int:
			if not is_instance_valid(card) or card.data == null:
					return 0
			var total := 0
			var team_perk_entry: Variant = _team_member_perk_cards.get(str(card.data.database_id), {})
			if team_perk_entry is Dictionary:
					var team_value: Variant = (team_perk_entry as Dictionary).get("multiheal", 0)
					if team_value is bool:
						if team_value:
								total += 1
					else:
							total += maxi(0, int(team_value))
			var raw_buffs: Variant = _casino_modifiers().get("card_buffs", {})
			if raw_buffs is Dictionary:
					var raw_entry: Variant = (raw_buffs as Dictionary).get(str(card.data.database_id), {})
					if raw_entry is Dictionary:
						var value: Variant = (raw_entry as Dictionary).get("multiheal", 0)
						if value is bool:
							if value:
									total += 1
							else:
									total += maxi(0, int(value))
			return total

# v141: бонус контратаки дамагера: «ФОКУС» — все контратаки раунда по ОДНОЙ
# цели; «ВЕЕР» — по ДВУМ И БОЛЕЕ разным целям. Бонус прибавляется к урону.
func _casino_counter_target_bonus(card: Card, enemy: Card) -> int:
	# v191: обёртка — правило в BattleRules.counter_target_bonus; цели контратак раунда — боевой словарь _counter_targets_round.
	if not is_instance_valid(card) or not is_instance_valid(enemy):
		return 0
	var targets: Array = []
	if _counter_targets_round.has(card):
		targets = (_counter_targets_round[card] as Array).duplicate()
	if not targets.has(enemy):
		targets.append(enemy)
	return BattleRulesScript.counter_target_bonus(int(_casino_card_number(card, "same_target_bonus")), int(_casino_card_number(card, "diff_target_bonus")), targets.size())



# v109: ВРЕМЕННАЯ карта забега (список из Casino.gd — casino_temp_card_ids).
func _casino_is_temp_card(card: Card) -> bool:
				if not is_instance_valid(card) or card.data == null:
								return false
				var temp_ids: Variant = _casino_modifiers().get("casino_temp_card_ids", [])
				if not (temp_ids is Array):
								return false
				var source_data: CardData = card.source_data if card.source_data != null else card.data
				return (temp_ids as Array).has(str(source_data.database_id))


# v113: КЛАСС КАРТЫ ЗАБЕГА для рамки/ауры в бою — модификаторы боя
# casino_card_classes (Casino.gd): id карты → {"class": ключ, "level": ур}.
func _casino_card_class_info(card: Card) -> Array:
				if not is_instance_valid(card) or card.is_enemy_card:
								return ["", 1]
				var classes_raw: Variant = _casino_modifiers().get("casino_card_classes", {})
				if not (classes_raw is Dictionary) or (classes_raw as Dictionary).is_empty():
								return ["", 1]
				var source_data: CardData = card.source_data if card.source_data != null else card.data
				if source_data == null:
								return ["", 1]
				var entry_raw: Variant = (classes_raw as Dictionary).get(str(source_data.database_id), {})
				if not (entry_raw is Dictionary):
								return ["", 1]
				var entry: Dictionary = entry_raw
				return [str(entry.get("class", "")), maxi(1, int(entry.get("level", 1)))]

# v114: «МИНУС ХП» (survive_zero) — перк КАРТЫ (танка «Последний рубеж» и
# дамагера «Минус ХП»): карта с обнулённой защитой не гибнет сразу — ходит
# «в минусе» (атаковать не может, зоны обнулены), в начале СЛЕДУЮЩЕГО хода
# гибнет, если её не вылечили. Флаг читается ПЕР-КАРТОЧНО из card_buffs.
func _casino_negative_hp_save(card: Card) -> bool:
				if not is_instance_valid(card) or card.has_meta("casino_summon"):
								return false
				if not Global.casino_battle_active or str(Global.casino_battle_meta.get("kind", "")) != "run":
								return false
				if not _casino_card_perk(card, "survive_zero"):
								return false
				if card.is_enemy_card:
								return false
				if card.has_meta("casino_negative_hp"):
								return false
				card.set_meta("casino_negative_hp", true)
				card.set_meta("casino_negative_hp_turn", turn)
				card.connections.clear()
				card.auto_locked.clear()
				card.update_defense_label()
				_update_lines_and_auras()
				_cancel_heals_for_source(card)
				card.set_status(LocX.t("casino_negative_hp_badge"), Color(1.0, 0.45, 0.35))
				if is_instance_valid(log_lbl):
								log_lbl.text = LocX.t("casino_negative_hp_log")
				AudioManager.play_sfx("shield")
				return true


func _casino_ability_tooltip() -> String:
				if _casino_ability_used:
						return LocX.t("casino_battle_tip_used")
				var kind := str(_casino_ability.get("kind", ""))
				match kind:
						"summon_team":
								# v86: в подсказке — названия КУПЛЕННЫХ КОМАНД.
								var names: Array[String] = []
								for team_id_value in _casino_ability.get("team_ids", []):
										names.append(_casino_team_title(str(team_id_value)))
								if names.is_empty():
										# Совместимость с v85: старое подкрепление из случайных карт.
										for id_value in _casino_ability.get("card_ids", []):
												var card_data := _casino_card_data_by_id(str(id_value))
												if card_data == null:
														names.append(LocX.t("unknown_card"))
												else:
														names.append(Loc.get_text(card_data.title))
								return LocX.t("casino_battle_tip_summon") % ", ".join(names)
						"nuke":
								return LocX.t("casino_battle_tip_nuke")
						"stun":
								return LocX.t("casino_battle_tip_stun")
						"clone":
								return LocX.t("casino_battle_tip_clone")
				return ""

func _on_casino_ability_pressed() -> void:
				if _casino_ability_uses_left <= 0 or _busy or _battle_over:
						return
				AudioManager.play_sfx("click")
				var done := false
				match str(_casino_ability.get("kind", "")):
						"summon_team":
								done = _casino_summon_team()
						"nuke":
								done = _casino_nuke_enemy()
						"stun":
								done = _casino_stun_enemies()
						"clone":
								done = _casino_clone_strongest()
				if not done:
						return
				_casino_ability_used = true
				# v114: списываем одно использование; остаток виден в кнопке.
				_casino_ability_uses_left -= 1
				_casino_ability_used = _casino_ability_uses_left <= 0
				_refresh_casino_ability_button()

				# v116: КОНТРATAКА КАРТЫ СЫГРАНА — «ЗАРЯД» израсходован (сброс), а «СПЛЭШ»
# бьёт по остальным врагам долей урона этой контратаки. Вызывается во всех
# ветках, где карта игрока наносит контратакный урон врагу; сплэш — не
# чаще ПЕРВОЙ контратаки карты в ходу (мультиудары не удваивают его).
func _casino_after_player_attack(source: Card, enemy: Card, base_damage: int) -> void:
				# v137: ВАМПИРИЗМ (перк дамагера «Кровопийца»): 25% нанесённого
				# урона лечит самую повреждённую зону атакующего.
				if _casino_card_perk(source, "vampirism") and base_damage > 0:
					var vamp_heal := maxi(1, roundi(float(base_damage) * 0.25))
					var best_zone := ""
					var best_gap := 0
					for zone_key_value in ["front", "top", "back"]:
						var zone_key := str(zone_key_value)
						var zone_max := int(source.data.get("def_" + zone_key))
						var zone_now := int(source.get("current_" + zone_key))
						if zone_max > 0 and zone_now < zone_max and zone_max - zone_now > best_gap:
							best_gap = zone_max - zone_now
							best_zone = zone_key
					if not best_zone.is_empty():
						var healed_key := "current_" + best_zone
						var healed_max := int(source.data.get("def_" + best_zone))
						source.set(healed_key, mini(healed_max, int(source.get(healed_key)) + vamp_heal))
						source.update_stats()
						_spawn_status_text(_card_stat_center(source, best_zone), LocX.t("casino_vampirism_d") % vamp_heal, Color(0.9, 0.3, 0.45))
				if not is_instance_valid(source) or not is_instance_valid(enemy):
					return
				if source.is_enemy_card or not enemy.is_enemy_card:
					return
				var first_attack_this_turn := int(source.get_meta("casino_attack_turn", -1)) != turn
				if first_attack_this_turn:
					source.set_meta("casino_attack_turn", turn)
				if int(source.get_meta("casino_charge_turns", 0)) > 0:
					source.set_meta("casino_charge_turns", 0)
					_refresh_card_status_chips(source)
				if first_attack_this_turn and base_damage > 0:
					_casino_splash_damage(source, enemy, base_damage)

				# v116: «СПЛЭШ» (дамагер): контратака карты бьёт и по ОСТАЛЬНЫМ врагам на
				# столе (доля урона из card_buffs). Жертвы сплэша умирают сразу (как от «НУК»).
func _casino_splash_damage(source: Card, primary: Card, base_damage: int) -> void:
				var splash_mult := _casino_card_number(source, "splash")
				if splash_mult <= 0.0 or base_damage <= 0:
					return
				var splash_damage := maxi(1, roundi(float(base_damage) * splash_mult))
				for e_slot in enemy_slots:
					if not is_instance_valid(e_slot):
						continue
					var other: Card = e_slot.current_card
					if other == null or not is_instance_valid(other) or other == primary:
						continue
					other.current_defense = maxi(0, int(other.current_defense) - splash_damage)
					_spawn_dmg_text(_card_stat_center(other, "hp"), splash_damage)
					_record_damage_event(source, other, "hp", LocX.t("casino_splash_log"), {}, splash_damage)
					_apply_hit_impact(other, splash_damage, true, false)
					if int(other.current_defense) <= 0:
						var death_slot := other.get_parent() as Slot
						if death_slot != null:
							_kill_enemy_card(other, death_slot, null, source)   # v181: убийца — источник сплэша

				# v116: «ЗАРЯД» (дамагер): в конце раунда боя каждая карта с перком, НЕ
				# бившая контратакой в этом раунде, копит +1 заряд (до 3).
func _casino_accumulate_charge() -> void:
				if not Global.casino_battle_active:
					return
				for p_slot in player_slots:
					if not is_instance_valid(p_slot) or p_slot.current_card == null:
						continue
					var charge_card: Card = p_slot.current_card
					if charge_card.is_enemy_card or not _casino_card_perk(charge_card, "charge_strike"):
						continue
					if int(charge_card.get_meta("casino_attack_turn", -1)) == turn:
						continue
					var stacks := mini(3, int(charge_card.get_meta("casino_charge_turns", 0)) + 1)
					charge_card.set_meta("casino_charge_turns", stacks)
					_refresh_card_status_chips(charge_card)

func _casino_card_data_by_id(card_id: String) -> CardData:
				# v147: словарный индекс каталога (CardDatabase.get_player_card_by_id)
				# вместо линейного скана всего каталога на каждого участника команды —
				# вызывается на каждого призывателя каждый ход казино-забега.
				return CardDatabase.get_player_card_by_id(card_id)

func _casino_team_title(team_id: String) -> String:
				for team_value in _team_definitions:
						var team: Resource = team_value
						if team != null and str(team.get("team_id")) == team_id:
								return str(team.get("title"))
				return LocX.t("unknown_card")

func _casino_team_member_cards(team_id: String) -> Array[CardData]:
				# v86: участники команды призываются КАК ЕСТЬ (их CardData из базы).
				var result: Array[CardData] = []
				for team_value in _team_definitions:
						var team: Resource = team_value
						if team == null or str(team.get("team_id")) != team_id:
								continue
						var members_value: Variant = team.get("member_card_ids")
						if members_value is PackedStringArray or members_value is Array:
								for member_id_value in members_value:
										var member_data := _casino_card_data_by_id(str(member_id_value))
										if member_data != null:
												result.append(member_data)
						break
				return result

func _casino_free_player_slot() -> Slot:
				for slot_index in [4, 3, 5, 2, 6, 1, 7, 0, 8]:
						if slot_index < player_slots.size() and is_instance_valid(player_slots[slot_index]) and player_slots[slot_index].current_card == null:
								return player_slots[slot_index]
				return null

func _casino_summon_card_on_slot(card_data: CardData, expire_turn: int, clone_level: int = 0, weak: bool = false, summoner: Card = null, power_scale: float = 0.6) -> bool:
				var slot := _casino_free_player_slot()
				if slot == null or card_data == null:
						return false
				# v160: КОПИЯ ПРИЗЫВА — ЧИСТЫЙ дубликат карты (уровень и баланс применяет
				# Card.setup); ослабление мощью — ПОСЛЕ балансировки
				# (_casino_apply_summon_weakness): прежде множитель умножал СЫРЫЕ статы
				# ДО apply_card_balance, и формула баланса СЖИМАЛА сырьё — «ослабленная»
				# копия шла почти в ПОЛНУЮ силу карты (отзыв: «должна быть ослаблена —
				# усилена»).
				var summon_data := card_data
				if weak:
					summon_data = _casino_summon_data_for_summoner(card_data, summoner, power_scale)
				var created_card := Card.new()
				created_card.setup(summon_data, false, false, false, clone_level)
				# v160: мощь призыва — к ГОТОВЫМ статам: ослабленная копия ВСЕГДА слабее
				# оригинала того же уровня (нулевой стат остаётся нулём).
				if weak:
					_casino_apply_summon_weakness(created_card, power_scale)
				created_card.can_drag = true
				_connect_team_spawned_card(created_card)
				created_card.top_level = false
				created_card.set_board_mode()
				created_card.is_on_board = true
				created_card.set_meta("casino_summon", true)
				created_card.set_meta("casino_summon_expire", expire_turn)
				# v120: ОПЫТ ПРИЗВАННОЙ КАРТЫ ПОЛУЧАЕТ ПРИЗЫВАТЕЛЬ: призыв помнит
				# СВОЕГО призывателя — Card.gain_action_experience перекладывает
				# заработанный им опыт на эту карту призывателя.
				if summoner != null and is_instance_valid(summoner):
					created_card.set_meta("casino_summon_owner", summoner)
				# v125/v153: бейдж «ОСЛАБЛ.» — призыв слабее ПОЛНОГО (бездействующий
				# призыватель даёт ×0.75); «полный» призыв — без бейджа.
				if weak and power_scale < CASINO_SUMMON_POWER_IDLE:
					created_card.set_meta("casino_summon_weak", true)
				# v153: КРУЖОК ОСТАВШИХСЯ ХОДОВ — сразу при появлении на столе
				# («1» = следующим ходом призыв уйдёт). Бессрочные (expire < 0,
				# например «ДВОЙНИК») кружок не показывают.
				if expire_turn >= 0:
					created_card.set_summon_countdown_digits(_summon_life_countdown_digit(created_card))
				slot.add_child(created_card)
				created_card.position = Vector2.ZERO
				created_card.scale = Vector2.ONE
				slot.current_card = created_card
				created_card.played_turn = turn
				_casino_summons.append(created_card)
				# v133: призыв АНИМИРУЕТСЯ «из руки на стол»: карта стартует от позиции
				# своего «ожидания» в руке (или от центра руки), выкладывается на слот
				# и одновременно проявляется (0.45 -> 0.8; остаётся полупрозрачной).
				created_card.modulate = Color(1.0, 1.0, 1.0, 0.45)
				var start_global_value: Variant = _summon_from_hand_pos.get(str(card_data.database_id), null)
				if not (start_global_value is Vector2) and is_instance_valid(hand):
					start_global_value = hand.get_global_rect().get_center()
				if start_global_value is Vector2:
					var start_local: Vector2 = slot.get_global_transform().affine_inverse() * (start_global_value as Vector2)
					created_card.position = start_local
				created_card.play_card_sfx("play", "card_play")
				var materialize := _anim_tween()
				materialize.set_parallel(true)
				materialize.tween_property(created_card, "position", Vector2.ZERO, 0.4)
				materialize.tween_property(created_card, "modulate:a", 0.85, 0.4)
				_on_card_placed(created_card, slot)
				return true


				# v119: ПОДГОТОВКА ДАННЫХ копии призыва. v160: копия — ЧИСТЫЙ дубликат
				# карты: уровень и баланс применяет Card.setup; статы ПРИЗЫВАТЕЛЯ в копию
				# больше НЕ подмешиваются (гибрид v153 смешивал СБАЛАНСИРОВАННЫЕ статы
				# призывателя с СЫРЫМИ статами карты — копии слабых карт выходили СИЛЬНЕЕ
				# оригинала). Ослабление мощью — ПОСЛЕ балансировки, см. функцию ниже.
func _casino_summon_data_for_summoner(data: CardData, _summoner: Card, _power_scale: float = CASINO_SUMMON_POWER_IDLE) -> CardData:
				var copy_data := data.duplicate(true) as CardData
				return copy_data if copy_data != null else data


				# v160: ОСЛАБЛЕНИЕ ПРИЗЫВА — ПОСЛЕ балансировки статов (отзыв: «карта в
				# призыве, которая должна быть ослаблена, на самом деле усилена»).
				# Множитель мощи (×0.6 ЗОВ/первый призыв, ×0.75 бездействие, ×0.45-0.75
				# действие, ×1.0 «В ПОЛНУЮ СИЛУ») применяется к ГОТОВЫМ статам копии:
				# ненулевой стат = максимум(1, стат × мощь), нулевой остаётся нулём — копия
				# НИКОГДА не сильнее оригинала того же уровня. Прежний порядок (умножение
				# СЫРЫХ статов ДО apply_card_balance) терял ослабление: формула баланса
				# сжимала и 30, и 18 сырой атаки в ~15 — копия была «полной силой».
func _casino_apply_summon_weakness(card: Card, power: float) -> void:
				if not is_instance_valid(card) or card.data == null:
					return
				var safe_power := clampf(power, 0.1, 1.0)
				var current_keys := {"attack": "current_attack", "defense": "current_defense", "def_front": "current_front", "def_top": "current_top", "def_back": "current_back"}
				for stat_key in ["attack", "defense", "def_front", "def_top", "def_back"]:
					var base_value := int(card.data.get(stat_key))
					if base_value <= 0:
						continue
					var scaled_value := maxi(1, roundi(float(base_value) * safe_power))
					card.data.set(stat_key, scaled_value)
					card.set(str(current_keys[stat_key]), scaled_value)
				card.update_stats()


func _casino_summon_team() -> bool:
				# v119: купленный призыв расчищает «ожидания призыва» со свободных слотов.
				# v133: перед очисткой запоминаем их позиции В РУКЕ — анимация призыва.
				_capture_summon_ghost_starts()
				_clear_summon_ghosts()
				# v86: призыв РЕАЛЬНОЙ КОМАНДЫ: бой циклически перебирает купленные

				# команды (next_index) и призывает на поле её участников на один ход.
				var member_datas: Array[CardData] = []
				var summon_message := LocX.t("casino_battle_summon_done")
				var team_ids: Array = _casino_ability.get("team_ids", [])
				# v114: призыв класса «ПРИЗЫВАТЕЛЬ» — случайные карты игрока на помощь:
				# количество/уровень/жизнь приходят из перков класса (Casino.gd).
				var class_summon := bool(_casino_ability.get("class_summon", false))
				var summon_level := clampi(int(_casino_ability.get("summon_level", 1)), 1, 3) if class_summon else 0
				var summon_life := maxi(1, int(_casino_ability.get("summon_life", 1))) if class_summon else 1
				# v120: призыв по кнопке КЛАССА тоже идёт ОТ ПРИЗЫВАТЕЛЯ: статы копий —
				# от текущих статов призывателя (как у автопризыва в конце хода),
				# и ОПЫТ призывов получает он (мета casino_summon_owner).
				var manual_summoner: Card = null
				if class_summon:
					for p_slot_value in player_slots:
						if not is_instance_valid(p_slot_value):
							continue
						var board_summoner: Card = p_slot_value.current_card
						if not is_instance_valid(board_summoner) or board_summoner.is_enemy_card \
								or board_summoner.has_meta("casino_summon") or not board_summoner.is_on_board:
							continue
						if str(_casino_card_class_info(board_summoner)[0]) == "summoner":
							manual_summoner = board_summoner
							break
				# v137: ЗОВ призывает СЛУЧАЙНУЮ команду из ВСЕХ команд редактора;
				# чем ВЫШЕ команда в списке — тем МЕНЬШЕ шанс (вес = позиция с конца).
				var zov_mode := not team_ids.is_empty()
				if zov_mode:
					var zov_teams: Array[Resource] = []
					for zov_team_value in _team_definitions:
						if zov_team_value != null:
							zov_teams.append(zov_team_value)
					if not zov_teams.is_empty():
						var weight_sum := 0
						for weight_index in zov_teams.size():
							weight_sum += weight_index + 1
						var zov_roll := randi() % weight_sum
						var zov_acc := 0
						var zov_team: Resource = zov_teams[zov_teams.size() - 1]
						for weight_index in zov_teams.size():
							zov_acc += weight_index + 1
							if zov_roll < zov_acc:
								zov_team = zov_teams[weight_index]
								break
						var team_id := str(zov_team.get("team_id"))
						if not team_id.is_empty():
							member_datas = _casino_team_member_cards(team_id)
							summon_message = LocX.t("casino_battle_summon_team_done") % _casino_team_title(team_id)
				if member_datas.is_empty():
					# Совместимость с v85: старое подкрепление из случайных карт.
					for id_value in _casino_ability.get("card_ids", []):
						var legacy_data := _casino_card_data_by_id(str(id_value))
						if legacy_data != null:
							member_datas.append(legacy_data)
					summon_message = LocX.t("casino_battle_summon_done")
				if member_datas.is_empty():
					return false
				var summoned := 0
				for card_data in member_datas:
					var summoned_ok := false
					# v137: копии ЗОВА — как призывы призывателя: ослабленные (х0.6),
					# полупрозрачные, БЕЗ класса (см. _casino_summon_card_on_slot).
					if not class_summon and zov_mode:
						summoned_ok = _casino_summon_card_on_slot(card_data, turn + summon_life + 1, 0, true, null, 0.6)
					else:
						summoned_ok = _casino_summon_card_on_slot(card_data, turn + summon_life, summon_level, class_summon, manual_summoner)
					if summoned_ok:
						summoned += 1
				if summoned <= 0:
					if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("casino_battle_no_slot")
					return false
				if class_summon:
					summon_message = LocX.t("casino_battle_summon_class_done") % summoned
				if is_instance_valid(log_lbl):
					log_lbl.text = summon_message
				_refresh_ui()
				return true

func _casino_nuke_enemy() -> bool:
				# v137: КУВАЛДА больше НЕ ваншотит всех подряд: слабых — сразу,
				# средним — половина HP, сильным — четверть, боссам — 1/10.
				var candidates: Array = []
				for e_slot in enemy_slots:
					if is_instance_valid(e_slot) and is_instance_valid(e_slot.current_card):
						candidates.append(e_slot)
				if candidates.is_empty():
					if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("casino_battle_no_targets")
					return false
				var pick: Slot = candidates[randi() % candidates.size()]
				var victim: Card = pick.current_card
				if victim == null or victim.data == null:
					return false
				var comp_kind := str(Global.casino_battle_meta.get("comp", ""))
				var boss_comp := comp_kind == "boss" or comp_kind == "boss_swarm" or comp_kind == "boss_guard"
				var max_def := 0
				for e_slot_value in enemy_slots:
					if is_instance_valid(e_slot_value) and is_instance_valid(e_slot_value.current_card):
						max_def = maxi(max_def, int(e_slot_value.current_card.current_defense))
				var victim_def := maxi(1, int(victim.current_defense))
				var is_boss := boss_comp and int(victim.current_defense) >= max_def and max_def > 0
				var share := 1.0
				if is_boss:
					share = 0.1
				elif max_def > 0 and victim_def >= max_def:
					share = 0.25
				elif max_def > 0 and victim_def * 2 >= max_def:
					share = 0.5
				if share >= 1.0:
					# слабый противник — уничтожается целиком (как раньше).
					if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("casino_battle_nuke_done")
					_kill_enemy_card(victim, pick)
					_refresh_ui()
					return true
				var nuke_damage := maxi(1, roundi(float(victim_def) * share))
				victim.current_defense = maxi(0, int(victim.current_defense) - nuke_damage)
				if victim.current_defense <= 0:
					if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("casino_battle_nuke_done")
					_kill_enemy_card(victim, pick)
					_refresh_ui()
					return true
				victim.update_stats()
				var nuke_text := LocX.t("casino_battle_nuke_dmg_d") % [roundi(share * 100.0), Loc.get_text(victim.data.title)]
				if is_instance_valid(log_lbl):
					log_lbl.text = nuke_text
				_spawn_status_text(_card_stat_center(victim, "hp"), nuke_text, Color(1.0, 0.8, 0.3))
				_refresh_ui()
				return true


func _casino_clone_strongest() -> bool:
				# v119: клон тоже расчищает «ожидания призыва» со свободных слотов.
				# v133: перед очисткой запоминаем их позиции В РУКЕ — анимация призыва.
				_capture_summon_ghost_starts()
				_clear_summon_ghosts()
				var best: Card = null

				var best_attack := -1
				for p_slot in player_slots:
						if not is_instance_valid(p_slot) or not is_instance_valid(p_slot.current_card):
								continue
						var candidate: Card = p_slot.current_card
						var attack_value := int(candidate.current_attack)
						if attack_value > best_attack:
								best_attack = attack_value
								best = candidate
				if best == null or best.data == null:
						if is_instance_valid(log_lbl):
								log_lbl.text = LocX.t("casino_battle_no_own")
						return false
				if _casino_free_player_slot() == null:
						if is_instance_valid(log_lbl):
								log_lbl.text = LocX.t("casino_battle_no_slot")
						return false
				var clone_level := clampi(int(best.progress_level), 1, 3)
				if not _casino_summon_card_on_slot(best.data, -1, clone_level):
						return false
				if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("casino_battle_clone_done")
				_refresh_ui()
				return true

# v117/v119: АВТОПРИЗЫВ — «призыв» — способность КАРТЫ класса «призыватель»:
# кнопки в бою НЕТ. Заряды (uses за бой) карта получает при выходе на стол;
# САМ призыв срабатывает в КОНЦЕ хода, в котором призыватель НЕ ДЕЙСТВОВАЛ
# (лечение/фланг — см. _casino_idle_summons_process из _do_end_turn).
# Пока призыв готов — на свободных слотах полупрозрачно ВИДНЫ карты,
# которые придут (см. _refresh_summon_ghosts). Значок на карте:
# «ПРИЗЫВ ГОТОВ» / «ПРИЗЫВ: N» / «ОЖИДАЕТ ПРИЗЫВА» (ход действия).
# v125: КД призыва 2 хода (было 3) — призыв заметнее и чаще.
const CASINO_SUMMON_COOLDOWN := 2
# v119: полупрозрачные «ожидания призыва» на свободных слотах.
var _summon_ghosts: Array[Card] = []
# v141: цели контратак за ТЕКУЩИЙ раунд (карта → список врагов) — для перков
# дамагера «ФОКУС» (все удары по одной цели) и «ВЕЕР» (по разным целям).
var _counter_targets_round: Dictionary = {}

# v153: КД призыва — из параметров класса (база 2 хода; перк «ЧАСТЫЙ ПРИЗЫВ»
# снижает до 1 — призыв каждый ход). Перки дают ключ summon_cooldown.
func _casino_summon_cooldown() -> int:
	if _casino_class_summon.is_empty():
		return CASINO_SUMMON_COOLDOWN
	return maxi(1, int(_casino_class_summon.get("cooldown", CASINO_SUMMON_COOLDOWN)))

# v153: СРОК ЖИЗНИ призывов класса «призыватель» — из параметров (база 1 ход;
# перки «ЖИВУЧИЕ»/«НЕУМИРАЮЩИЕ»/«ЛЕГЕНДА»/«АВАТАР» продлевают).
func _casino_summon_life() -> int:
	if _casino_class_summon.is_empty():
		return 1
	return maxi(1, int(_casino_class_summon.get("summon_life", 1)))

# v153: ПАРТИЯ ОДНОГО ВЫЗОВА — база 1 карта (как и должно быть у класса);
# перками «количества» (ОРДА/ПРИЛИВ/ЛЕГИОН/ГРОЗА/РОЙ/АРМИЯ ТЬМЫ) растёт.
func _casino_summon_batch() -> int:
	if _casino_class_summon.is_empty():
		return 1
	return maxi(1, int(_casino_class_summon.get("summon_count", 1)))

# v154: МОЩЬ ПРИЗЫВА — множители ПОВЕДЕНИЯ призывателя из АРХЕТИПА (1-й ряд
# древа призывателя; база без архетипа — ×0.75 бездействие / ×0.5 действие):
# ЗАТВОРНИК ×1.0/×0.45, БОЕЦ ×0.75/×0.75 (штрафа за действие НЕТ),
# МАСТЕР ×0.9/×0.5. Проводка: Casino.gd — _run_summon_params/_make_summoner_ability.
func _casino_summon_power_idle() -> float:
	if _casino_class_summon.is_empty():
		return CASINO_SUMMON_POWER_IDLE
	return clampf(float(_casino_class_summon.get("power_idle", CASINO_SUMMON_POWER_IDLE)), 0.1, 1.5)

func _casino_summon_power_acted() -> float:
	if _casino_class_summon.is_empty():
		return CASINO_SUMMON_POWER_ACTED
	return clampf(float(_casino_class_summon.get("power_acted", CASINO_SUMMON_POWER_ACTED)), 0.1, 1.5)

# v154: ПЕРВЫЙ призыв (при выкладывании призывателя) — ОСЛАБЛЕННАЯ версия
# призыва карты: та же партия/уровень/жизнь, но мощь ×0.6 от полной мощи.
# v156: перк «В ПОЛНУЮ СИЛУ» снимает ослабление — первый призыв приходит
# мощью БЕЗДЕЙСТВИЯ подкласса (у «ПРИЗЫВАТЕЛЯ» это полная ×1.0).
func _casino_summon_power_first() -> float:
	if _casino_summon_first_full():
		return _casino_summon_power_idle()
	return clampf(_casino_summon_power_idle() * CASINO_SUMMON_FIRST_SCALE, 0.1, 1.0)

# v156: КРИТ ПРИЗЫВА — шанс из подкласса/перков (ПРИЗЫВАТЕЛЬ 30% (+ «ЗНАК
# ПРИЗЫВА»), БАЛАНС 10%, ВОИН — НЕТ); при крите призывается ВСЯ КОМАНДА.
func _casino_summon_crit() -> float:
	if _casino_class_summon.is_empty():
		return 0.0
	return clampf(float(_casino_class_summon.get("crit", 0.0)), 0.0, 0.75)

func _casino_summoner_crit_roll() -> bool:
	var crit_chance := _casino_summon_crit()
	return crit_chance > 0.0 and randf() < crit_chance

# v156: УЛЬТА «КОМАНДА» — каждый цикл призыва приносит ВСЮ команду (как
# «крит каждый раз»); превью «ожиданий призыва» показывает всю команду.
func _casino_summon_full_team() -> bool:
	return not _casino_class_summon.is_empty() and bool(_casino_class_summon.get("full_team", false))

# v156: УЛЬТА «ДВОЙНИК» — призыв копии самой карты призывателя.
func _casino_summon_ult_twin() -> bool:
	return not _casino_class_summon.is_empty() and bool(_casino_class_summon.get("ult_twin", false))

# v156: перк «В ПОЛНУЮ СИЛУ» — первый призыв без ослабления.
func _casino_summon_first_full() -> bool:
	return not _casino_class_summon.is_empty() and bool(_casino_class_summon.get("first_full", false))



func _casino_auto_summons_process() -> void:
				if not Global.casino_battle_active or str(Global.casino_battle_meta.get("kind", "")) != "run":
						return
				if _casino_class_summon.is_empty():
						return
				for p_slot in player_slots:
					if not is_instance_valid(p_slot):
						continue
					var summoner: Card = p_slot.current_card
					if not is_instance_valid(summoner) or summoner.is_enemy_card or summoner.has_meta("casino_summon"):
						continue
					var class_info := _casino_card_class_info(summoner)
					if str(class_info[0]) != "summoner":
						continue
					# v156: УЛЬТА «ДВОЙНИК» — призыв копии САМОЙ карты призывателя: двойник
					# НЕ исчезает (бессрочный призыв, без кружка) и даёт баф +2/+2 на весь
					# бой ОБЕИМ картам. Проверяется каждый ход: нет места — повтор позже.
					if _casino_summon_ult_twin() and not summoner.has_meta("casino_twin_summoned"):
						_casino_summon_twin(summoner)
					if not summoner.has_meta("casino_summon_charges"):
						# v129: ПЕРВЫЙ ХОД — ЧАСТЬ ПРИЗЫВА (отзыв): отсчёт начинается в
						# момент выкладывания карты, и СЛАБЕЙШАЯ версия отряда приходит СРАЗУ
						# (заряд НЕ тратится); дальше — обычный отсчёт до НОРМАЛЬНОГО
						# призыва (КД 2 хода с момента выкладывания).
						summoner.set_meta("casino_summon_charges", maxi(1, int(_casino_class_summon.get("uses", 1))))
						# v154: ПЕРВЫЙ призыв — ОСЛАБЛЕННАЯ версия ПРИЗЫВА КАРТЫ: приходит та же
						# ПАРТИЯ того же уровня и жизни, что даст цикл призыва («ожидания призыва»
						# показывают именно её), но мощь ×0.6 от полной — и РАСТЁТ вместе с прокачкой
						# перков (карт больше, уровень копий выше). Заряд НЕ тратится, в руке за 0
						# энергии: призыватель ПОЛЕЗЕН С ПЕРВОГО хода, но слабее циклового призыва.
						# v156: перк «В ПОЛНУЮ СИЛУ» снимает ослабление; КРИТ ПРИЗЫВА действует и
						# на первый призыв — при крите в руку приходит ВСЯ КОМАНДА.
						var first_crit := _casino_summoner_crit_roll()
						var first_batch: Array[CardData] = _casino_summoner_preview_datas(summoner)
						if first_crit:
							first_batch = _casino_summoner_member_datas(summoner)
						var first_delivered := 0
						for first_member in first_batch:
							if _casino_add_start_summon_to_hand(summoner, _casino_summon_power_first(), first_member):
								first_delivered += 1
						if first_delivered > 0:
							# v153: КД — из параметров класса (база 2 хода; перк до 1);
							# превью следующего цикла выбирается заново (свежая партия).
							if summoner.has_meta("casino_summon_preview_ids"):
								summoner.remove_meta("casino_summon_preview_ids")
							summoner.set_meta("casino_summon_next_turn", turn + _casino_summon_cooldown())
							if is_instance_valid(log_lbl) and summoner.data != null:
								log_lbl.text = LocX.t("casino_battle_summon_auto_log_d") % Loc.get_text(summoner.data.title)
							_spawn_status_text(_card_stat_center(summoner, "attack"), LocX.t("casino_summon_ready_weak"), Color(0.75, 0.95, 0.55))
							if first_crit:
								_spawn_status_text(_card_stat_center(summoner, "attack") + Vector2(0.0, -56.0), LocX.t("casino_summon_crit_badge"), Color(1.0, 0.82, 0.35))
						else:
							# Нет участников/места — первая попытка на следующем ходу.
							summoner.set_meta("casino_summon_next_turn", turn + 1)
						_refresh_card_status_chips(summoner)
				_refresh_summon_ghosts()

# v125: ПРИЗЫВ ПО РАСПИСАНИЮ — вызывается из _do_end_turn сразу после боя
# хода. Правила призыва призывателя: 1) призыв срабатывает по готовности КД
# (каждый 2-й ход), ДАЖЕ если призыватель действовал (атака/лечение/фланг);
# 2) действовавший в ход призыва призывает СЛАБЫЙ отряд (мощь х0.3 от статов
# призывателя вместо х0.6 — вдвое слабее обычного призыва); 3) бездействовавший
# призывает обычный (х0.6); 4) призыв НЕ ждёт смерти остальных карт.
func _casino_idle_summons_process() -> void:
				if _battle_over:
						return
				if not Global.casino_battle_active or str(Global.casino_battle_meta.get("kind", "")) != "run":
						return
				if _casino_class_summon.is_empty():
						return
				_capture_summon_ghost_starts()
				_clear_summon_ghosts()
				for p_slot in player_slots:
					if not is_instance_valid(p_slot):
						continue
					var summoner: Card = p_slot.current_card
					if not is_instance_valid(summoner) or summoner.is_enemy_card or summoner.has_meta("casino_summon"):
						continue
					var class_info := _casino_card_class_info(summoner)
					if str(class_info[0]) != "summoner":
						continue
					var charges := int(summoner.get_meta("casino_summon_charges", 0))
					if charges <= 0:
						continue
					var next_turn := int(summoner.get_meta("casino_summon_next_turn", turn))
					if turn < next_turn:
						continue
					# v125/v153: призыв НЕ откладывается из-за действий призывателя:
					# действует (бил/лечил/фланг) в ход призыва — призывает СЛАБУЮ партию
					# (гибридная мощь ×0.5); бездействует — МОЩНУЮ (×0.75 — «хилый
					# призыватель мощных карт» получает полные копии команды).
					var acted_this_turn := int(summoner.get_meta("casino_acted_turn", -1)) == turn
					if _casino_summon_for_summoner(summoner, acted_this_turn):
						summoner.set_meta("casino_summon_charges", charges - 1)
						# v153: КД — из параметров (база 2, перк «ЧАСТЫЙ ПРИЗЫВ» — 1).
						summoner.set_meta("casino_summon_next_turn", turn + _casino_summon_cooldown())
						if is_instance_valid(log_lbl) and summoner.data != null:
							log_lbl.text = LocX.t("casino_battle_summon_auto_log_d") % Loc.get_text(summoner.data.title)
						# v122: автопризыв стало ХОРОШО ВИДНО — плавающая надпись
						# «ПРИЗЫВ!» над картой призывателя (раньше событие было
						# заметно только в строке лога внизу).
						# v125: надпись над призывателем честно говорит, какой призыв
						# пришёл: обычный («ПРИЗЫВ ГОТОВ») или СЛАБЫЙ (×0.5 от обычного).
						_spawn_status_text(_card_stat_center(summoner, "attack"), LocX.t("casino_summon_ready_weak") if acted_this_turn else LocX.t("casino_summon_ready_badge"), Color(0.75, 0.95, 0.55) if acted_this_turn else Color(0.55, 0.95, 0.75))
					else:
						# Нет свободных слотов — повтор на следующем ходу.
						summoner.set_meta("casino_summon_next_turn", turn + 1)
					_refresh_card_status_chips(summoner)
				_refresh_summon_ghosts()

# v119: ЧТО ПРИЗОВЁТ призыватель — ПРИОРИТЕТ СВОЕЙ КОМАНДЫ (перки карт):
# сначала участники КОМАНДЫ, в которой состоит сама карта призывателя
# (кроме копии себя); с прокачкой «КОМАНДА» (sum_r3_teams) подтягивается
# и ДРУГАЯ случайная команда. Нет команды у карты — прежний пул
# способности (случайные карты из Casino.gd).
func _casino_summoner_member_datas(summoner: Card) -> Array[CardData]:
				var result: Array[CardData] = []
				var source: CardData = summoner.source_data if summoner.source_data != null else summoner.data
				if source == null:
						return result
				var own_id := str(source.database_id)
				var team_mode := bool((Global.casino_run.get("class_effects", {}) as Dictionary).get("summon_team_mode", false))
				for team_value in _team_definitions:
					var team: Resource = team_value
					if team == null:
						continue
					var members_value: Variant = team.get("member_card_ids")
					if not (members_value is PackedStringArray or members_value is Array):
						continue
					var members: Array = []
					for member_id_value in members_value:
						members.append(str(member_id_value))
					if not members.has(own_id):
						continue
					# Своя команда — в приоритете (себя не призываем).
					for member_id in members:
						if str(member_id) == own_id:
							continue
						var member_data := _casino_card_data_by_id(str(member_id))
						if member_data != null and not result.has(member_data):
							result.append(member_data)
					# Прокачка «КОМАНДА»: подтягивается и ДРУГАЯ случайная команда.
					if team_mode:
						var other_teams: Array[Resource] = []
						for other_value in _team_definitions:
							if other_value != team_value:
								other_teams.append(other_value)
						if not other_teams.is_empty():
							# v145: «дёргание» ожиданий (отзыв №5): «другая случайная команда» выбиралась при КАЖДОМ
							# вызове — состав ожиданий менялся, заготовки пересоздавались и рука «дёргалась».
							# Теперь команда выбирается ОДИН раз на призывателя и запоминается метой.
							var extra_team: Resource = null
							if summoner.has_meta("casino_summon_extra_team"):
								var cached_extra: Variant = summoner.get_meta("casino_summon_extra_team")
								if cached_extra is Resource and other_teams.has(cached_extra):
									extra_team = cached_extra
							if extra_team == null:
								extra_team = other_teams[randi() % other_teams.size()]
								summoner.set_meta("casino_summon_extra_team", extra_team)
							var other_members: Variant = extra_team.get("member_card_ids")
							if other_members is PackedStringArray or other_members is Array:
								for other_id_value in other_members:
									var other_data := _casino_card_data_by_id(str(other_id_value))
									if other_data != null and not result.has(other_data):
										result.append(other_data)
					break
				if not result.is_empty():
						return result
				# Нет команды — прежний пул КЛАССА (случайные карты из Casino.gd).
				for id_value in _casino_class_summon.get("card_ids", []):
					var fallback_data := _casino_card_data_by_id(str(id_value))
					if fallback_data != null:
						result.append(fallback_data)
				return result

# v153: ПРЕВЬЮ СЛЕДУЮЩЕГО ВЫЗОВА — партии ОДНОГО цикла призыва (база 1 карта,
# перками «количества» больше). Выбирается ОДИН раз и запоминается в мете
# casino_summon_preview_ids — «ожидания призыва» в руке показывают ИМЕННО ЭТИ
# карты, и ЦИКЛ ПРИЗЫВА ПРИЗЫВАЕТ ИМЕННО ИХ («что обещано — то и приходит»).
# Прежнее поведение (v119) показывало превью ВСЕЙ команды призывателя — со
# стороны это выглядело как «первым вызовом призвалась вся команда из 5 карт»
# (отзыв о Maitland_Ward). Превью перевыбирается после каждой выдачи партии
# и при выкладывании призывателя.
func _casino_summoner_preview_datas(summoner: Card) -> Array[CardData]:
				var result: Array[CardData] = []
				if not is_instance_valid(summoner):
					return result
				var member_datas: Array[CardData] = _casino_summoner_member_datas(summoner)
				if member_datas.is_empty():
					return result
				# v156: УЛЬТА «КОМАНДА» — превью/цикл приносят ВСЮ команду (партию не режем).
				if _casino_summon_full_team():
					return member_datas
				var deliver_count := _casino_summon_batch()
				# v153: запомненная партия — между обновлениями «ожиданий» состав НЕ меняется
				# (иначе превью «дёргается» на каждый чип — как с командой в v145).
				var preview_ids: Array = []
				if summoner.has_meta("casino_summon_preview_ids"):
					var cached: Variant = summoner.get_meta("casino_summon_preview_ids")
					if cached is Array:
						preview_ids = (cached as Array).duplicate()
				var expected_count := mini(deliver_count, member_datas.size())
				var cached_ok := preview_ids.size() == expected_count
				if cached_ok:
					for id_value in preview_ids:
						if _casino_card_data_by_id(str(id_value)) == null:
							cached_ok = false
							break
				if not cached_ok:
					var pool: Array[CardData] = member_datas.duplicate()
					pool.shuffle()
					preview_ids.clear()
					for pick_index in range(expected_count):
						preview_ids.append(str((pool[pick_index] as CardData).database_id))
					summoner.set_meta("casino_summon_preview_ids", preview_ids)
				for id_value in preview_ids:
					var preview_data := _casino_card_data_by_id(str(id_value))
					if preview_data != null and not result.has(preview_data):
						result.append(preview_data)
				return result

# v119/v153: ЦИКЛ ПРИЗЫВА ПРИЗЫВАТЕЛЯ (по КД, в конце хода): в РУКУ
# приходит ПАРТИЯ ОДНОГО ВЫЗОВА — база 1 карта, перками «количества» больше.
# Приходят ИМЕННО ТЕ карты, что показывались «ожиданиями призыва»
# (_casino_summoner_preview_datas — обещание выполняется). Мощность копий —
# гибрид «карта × призыватель» (см. _casino_summon_data_for_summoner):
# ×0.75 призыватель бездействовал / ×0.5 действовал в ход призыва.
# v125: призыв больше НЕ откладывается из-за действий призывателя —
# действует (бил/лечил/фланг) в ход призыва — призывает СЛАБУЮ партию,
# бездействует — обычную (мощность выше, чем у «действовавшего»).
func _casino_summon_for_summoner(summoner: Card, acted: bool = false) -> bool:
			# v133: позиции «ожиданий» в руке — для анимации призыва.
			_capture_summon_ghost_starts()
			# v135: призыватель АНИМИРУЕТСЯ: «выходит» к столу, выкладывает карты
			# и возвращается на место.
			_animate_summoner_delivery(summoner)
			# v153: партия призыва = обещанное превью (ожидания призыва).
			# v156: КРИТ ПРИЗЫВА — при крите вместо партии приходит ВСЯ КОМАНДА
			# (у «ВОИНА» критов нет, у «БАЛАНСА» — редкие, у «ПРИЗЫВАТЕЛЯ» — частые).
			var crit_summon := _casino_summoner_crit_roll()
			var batch: Array[CardData] = _casino_summoner_preview_datas(summoner)
			if crit_summon and not _casino_summon_full_team():
				batch = _casino_summoner_member_datas(summoner)
			if batch.is_empty():
				return false
			var delivered := 0
			for member_data in batch:
				# v154: мощность — ГИБРИДНАЯ (карта × призыватель); множители поведения —
				# от АРХЕТИПА (1-й ряд древа): бездействие/действие задают свой масштаб.
				# v162: цикловой призыв — раздача В КОНЦЕ хода: срок получает +1
				# (life_extra), иначе призыв с «жизнью 1» исчезал в начале следующего
				# хода, не побывав на столе. Первый призыв (при выкладывании карты)
				# идёт БЕЗ надбавки: он приходит В СЕРЕДИНЕ хода и успевает его отыграть.
				if _casino_add_start_summon_to_hand(summoner, _casino_summon_power_acted() if acted else _casino_summon_power_idle(), member_data, 1):
					delivered += 1
			if delivered <= 0:
				if is_instance_valid(log_lbl):
					log_lbl.text = LocX.t("casino_battle_no_slot")
				return false
			# v153: партия обещанных карт ВЫДАНА — превью перевыбирается для СЛЕДУЮЩЕГО
			# цикла (ожидания призыва снова показывают честное будущее).
			if summoner.has_meta("casino_summon_preview_ids"):
				summoner.remove_meta("casino_summon_preview_ids")
			if is_instance_valid(log_lbl):
				if crit_summon:
					log_lbl.text = LocX.t("casino_battle_summon_crit_log") % delivered
				else:
					log_lbl.text = LocX.t("casino_battle_summon_class_done") % delivered
				if crit_summon:
					_spawn_status_text(_card_stat_center(summoner, "attack") + Vector2(0.0, -56.0), LocX.t("casino_summon_crit_badge"), Color(1.0, 0.82, 0.35))
			_refresh_ui()
			return true

func _casino_add_start_summon_to_hand(summoner: Card, power: float = CASINO_SUMMON_POWER_FIRST, picked_member: CardData = null, life_extra: int = 0) -> bool:
				if not is_instance_valid(summoner) or not is_instance_valid(hand):
					return false
				# v144: участник не задан — берём случайного из команды (стартовый призыв).
				var picked_data: CardData = picked_member
				if picked_data == null:
					var member_datas: Array[CardData] = _casino_summoner_member_datas(summoner)
					if member_datas.is_empty():
						return false
					picked_data = member_datas[randi() % member_datas.size()]
				var summon_level := clampi(int(_casino_class_summon.get("summon_level", 1)), 1, 3)
				# v135: призыватель АНИМИРУЕТСЯ — «выдаёт» карту в руку и возвращается.
				_animate_summoner_delivery(summoner)
				var hand_data := _casino_summon_data_for_summoner(picked_data, summoner, maxf(0.1, power))
				# v135: карта-призыв в руке БЕСПЛАТНАЯ — цена 0 энергии.
				hand_data.cost = 0
				var hand_card := Card.new()
				hand_card.setup(hand_data, false, false, false, summon_level)
				# v160: ослабление мощью — ПОСЛЕ балансировки (копия всегда СЛАБЕЕ карты).
				_casino_apply_summon_weakness(hand_card, power)
				hand_card.can_drag = true
				_connect_team_spawned_card(hand_card)
				hand_card.set_meta("casino_summon", true)
				# v153: ЖИЗНЬ ПРИЗЫВА — от перков (база 1 ход, «ЖИВУЧИЕ»/«НЕУМИРАЮЩИЕ» +).
				# v137 ставил хардкод turn + 1 — перки долговечности не работали.
				# v162: life_extra — надбавка к сроку для раздачи В КОНЦЕ хода: списание
				# призывов идёт в НАЧАЛЕ хода игрока, и без +1 призыв «жизнь 1», выданный
				# ПОСЛЕ боевой фазы, исчезал, не побывав в руке НИ ОДНОГО хода игрока
				# (отзыв: «карта пропала непойми куда, вместо того чтобы появиться на столе»).
				hand_card.set_meta("casino_summon_expire", turn + _casino_summon_life() + life_extra)
				hand_card.set_meta("casino_summon_owner", summoner)
				# v154: бейдж «ОСЛАБЛ.» — только если копия слабее ПОЛНОГО призыва выбранного
				# архетипа (бездействующая мощь; у «БОЙЦА» штрафа за действие нет).
				if power < _casino_summon_power_idle() - 0.01:
					hand_card.set_meta("casino_summon_weak", true)
				# v135: призыв в руке чуть полупрозрачный — видно, что это призыв.
				hand_card.modulate = Color(1.0, 1.0, 1.0, 0.85)
				hand_card.set_battle_statuses([LocX.t("casino_summon_hand_badge")], [])
				# v154: ПОДСВЕТКА ЦВЕТОМ КЛАССА ПРИЗЫВАТЕЛЯ — призыв в руке виден
				# фиолетовой рамкой/аурой (как на столе и у «ожиданий призыва»).
				hand_card.set_class_visual("summoner", 1)
				# v153: КРУЖОК оставшихся ходов виден СРАЗУ и в руке («1» — следующим
				# ходом призыва уйдёт), и на столе (обновляется каждый ход —
				# _refresh_card_status_chips / _refresh_all_card_status_chips).
				hand_card.set_summon_countdown_digits(_summon_life_countdown_digit(hand_card))
				hand.add_card(hand_card)
				_casino_summons.append(hand_card)
				if is_instance_valid(log_lbl) and summoner.data != null:
					log_lbl.text = LocX.t("casino_battle_summon_auto_log_d") % Loc.get_text(summoner.data.title)
				return true

# v156: УЛЬТА «ДВОЙНИК» — призыв КОПИИ КАРТЫ ПРИЗЫВАТЕЛЯ: двойник — снимок
# ТЕКУЩИХ боевых статов призывателя + баф ульты +2/+2, НЕИСЧЕЗАЮЩИЙСЯ призыв
# (expire −1 — без кружка сроков, живёт весь бой); баф +2/+2 на весь бой
# ОБЕИМ картам (двойнику — вшит в копию, оригиналу — прямым бафом).
func _casino_summon_twin(summoner: Card) -> void:
	if not is_instance_valid(summoner) or summoner.data == null:
		return
	var twin_source: CardData = summoner.source_data if summoner.source_data != null else summoner.data
	var twin_data := twin_source.duplicate(true) as CardData
	if twin_data == null:
		return
	# копия снимает ТЕКУЩИЕ статы призывателя и баф ульты +2/+2.
	twin_data.attack = maxi(0, int(summoner.current_attack)) + 2
	twin_data.defense = maxi(0, int(summoner.current_defense)) + 2
	twin_data.def_front = int(summoner.current_front)
	twin_data.def_top = int(summoner.current_top)
	twin_data.def_back = int(summoner.current_back)
	# двойник — ПОЛНАЯ копия (без ослабления), БЕССРОЧНЫЙ призыв (expire −1).
	if _casino_summon_card_on_slot(twin_data, -1, 0, false, summoner):
		# мету ставим только при УСПЕХЕ — нет места, повтор на следующем ходу.
		summoner.set_meta("casino_twin_summoned", true)
		# баф ОРИГИНАЛУ призывателю на весь бой (+2/+2, как и двойнику).
		summoner.current_attack = maxi(0, int(summoner.current_attack) + 2)
		summoner.current_defense = maxi(0, int(summoner.current_defense) + 2)
		summoner.update_stats()
		_spawn_status_text(_card_stat_center(summoner, "attack"), LocX.t("casino_battle_twin_badge"), Color(0.78, 0.52, 1.0))
		if is_instance_valid(log_lbl) and summoner.data != null:
			log_lbl.text = LocX.t("casino_battle_twin_log") % Loc.get_text(summoner.data.title)

# v135: АНИМАЦИЯ ПРИЗЫВАТЕЛЯ — карта «выходит» к столу (выкладывает призванные
# карты), затем ВОЗВРАЩАЕТСЯ на своё место; призванные карты в это время
# проявляются на слотах (обычная анимация призыва из руки/центра).
func _animate_summoner_delivery(summoner: Card) -> void:
				if not is_instance_valid(summoner) or _battle_over:
					return
				var slot_parent := summoner.get_parent()
				if not (slot_parent is Slot):
					return
				var home_position: Vector2 = summoner.position
				var walk_target := home_position
				if is_instance_valid(hand):
					# «выход» — на треть пути к центру руки (туда приходят новые карты).
					var hand_center: Vector2 = slot_parent.get_global_transform().affine_inverse() * hand.get_global_rect().get_center()
					walk_target = home_position + (hand_center - home_position) * 0.3
				summoner.z_index = 150
				var walk_tween := _anim_tween()
				walk_tween.tween_property(summoner, "position", walk_target, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				walk_tween.tween_property(summoner, "position", home_position, 0.3).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				walk_tween.tween_callback(func() -> void:
					if is_instance_valid(summoner):
						summoner.z_index = 0
				)

# v133: запомнить, ГДЕ в руке лежат «ожидания призыва» — призыв анимируется
# от этих позиций (карта «выкладывается из руки на стол»).
func _capture_summon_ghost_starts() -> void:
				for ghost_value in _summon_ghosts:
					var ghost_card := ghost_value as Card
					if is_instance_valid(ghost_card) and ghost_card.data != null:
						_summon_from_hand_pos[str(ghost_card.data.database_id)] = ghost_card.global_position

# v119: ПОЛУПРОЗРАЧНЫЕ «ОЖИДАНИЯ ПРИЗЫВА» — карты, которые придут от
# БЕЗДЕЙСТВУЮЩЕГО призывателя, видны на свободных слотах ЗАРАНЕЕ
# (полупрозрачно, с меткой «ОЖИДАЕТ ПРИЗЫВА»). Слот остаётся СВОБОДНЫМ:
# реальная карта (из руки или сам призыв) встаёт на него вместо ожидания;
# сам призыв «проявляется» (modulate 0.45 → 1). Обновляются: старт хода,
# призыв, постановка карт, гибель призывателя, действие призывателя.
func _clear_summon_ghosts() -> void:
					for ghost_value in _summon_ghosts:
						if not is_instance_valid(ghost_value):
							continue
						# v133: «ожидания призыва» живут в РУКЕ — вынимаем их оттуда.
						if is_instance_valid(hand) and ghost_value.get_parent() == hand:
							hand.detach_card(ghost_value)
						ghost_value.queue_free()
					_summon_ghosts.clear()


func _refresh_summon_ghosts() -> void:
			# v141: «ОЖИДАНИЯ ПРИЗЫВА» НЕ пересоздаются, если состав не изменился —
			# обновляется только ЦИФРА отсчёта (раньше после каждой выложенной карты
			# ожидания заново «выкладывались» в руку — отзыв №17).
			# v153: показываются только карты ПАРТИИ СЛЕДУЮЩЕГО вызова (база — 1 карта;
			# прежнее «вся команда разом» выглядело как призыв всей команды из 5 карт).
			var previous_ghosts: Array[Card] = _summon_ghosts.duplicate()
			var had_ghosts := not previous_ghosts.is_empty()
			if _battle_over:
					_clear_summon_ghosts()
					return
			if not Global.casino_battle_active or str(Global.casino_battle_meta.get("kind", "")) != "run":
					_clear_summon_ghosts()
					return
			if _casino_class_summon.is_empty():
					_clear_summon_ghosts()
					return
			if not is_instance_valid(hand):
					_clear_summon_ghosts()
					return
			var preview_datas: Array[CardData] = []
			var countdown_by_data: Dictionary = {}
			for p_slot in player_slots:
					if not is_instance_valid(p_slot):
							continue
					var summoner: Card = p_slot.current_card
					if not is_instance_valid(summoner) or summoner.is_enemy_card or summoner.has_meta("casino_summon"):
							continue
					var class_info := _casino_card_class_info(summoner)
					if str(class_info[0]) != "summoner":
							continue
					if int(summoner.get_meta("casino_summon_charges", 0)) <= 0:
							continue
					var remain_turns := maxi(0, int(summoner.get_meta("casino_summon_next_turn", turn)) - turn)
					# v153: превью — ТОЛЬКО ПАРТИЯ СЛЕДУЮЩЕГО ВЫЗОВА (база 1 карта),
					# а не вся команда призывателя: ожидания показывают РОВНО то,
					# что придёт следующим циклом призыва (обещание = доставка).
					for preview_member in _casino_summoner_preview_datas(summoner):
							if not preview_datas.has(preview_member):
									preview_datas.append(preview_member)
									countdown_by_data[preview_member] = remain_turns
			if preview_datas.is_empty():
					if had_ghosts:
							_clear_summon_ghosts()
					return
			# v141: тот же состав ожиданий — обновляем ТОЛЬКО цифры, ничего не пересоздаём.
			if previous_ghosts.size() == preview_datas.size() and had_ghosts:
					var same_set := true
					for ghost_index in range(preview_datas.size()):
							var ghost_card: Card = previous_ghosts[ghost_index]
							# v145: «дёргание» ожиданий (отзыв №5): у заготовки data — ДУБЛИКАТ CardData (Card.setup
							# дублирует ресурс), сравнение по data НИКОГДА не совпадало — состав считался
							# изменившимся и заготовки ПЕРЕСОЗДАВАЛИСЬ при каждом обновлении (перетасовка руки).
							# Сравниваем исходник (source_data).
							if not is_instance_valid(ghost_card) or ghost_card.source_data != preview_datas[ghost_index]:
									same_set = false
									break
					if same_set:
							for ghost_index in range(preview_datas.size()):
									var ghost_card: Card = previous_ghosts[ghost_index]
									var ghost_remain := maxi(0, int(countdown_by_data.get(preview_datas[ghost_index], 0)))
									var ghost_label: Label = ghost_card.get_node_or_null("GhostCountdownLabel")
									if ghost_label != null and is_instance_valid(ghost_label):
											ghost_label.text = str(ghost_remain)
											ghost_label.visible = ghost_remain > 0
							return
			_clear_summon_ghosts()
			var summon_level := clampi(int(_casino_class_summon.get("summon_level", 1)), 1, 3)
			for preview_data in preview_datas:
						var ghost := Card.new()
						ghost.setup(preview_data, false, false, false, summon_level)
						# v160: превью «ожиданий призыва» показывает статы МОЩИ БЕЗДЕЙСТВИЯ —
						# те же числа, что придут копией следующего цикла (прежде — полные
						# статы карты: копия на их фоне выглядела «усиленной» против обещания).
						_casino_apply_summon_weakness(ghost, _casino_summon_power_idle())
						ghost.can_drag = false
						ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
						ghost.is_on_board = false
						ghost.modulate = Color(1.0, 1.0, 1.0, 0.3)
						ghost.set_meta("casino_summon_ghost", true)
						ghost.set_battle_statuses([LocX.t("casino_summon_wait_badge")], [])
						# v154: «ОЖИДАНИЯ ПРИЗЫВА» подсвечены ЦВЕТОМ КЛАССА ПРИЗЫВАТЕЛЯ
						# (фиолетовая рамка/аура) — видно, чьи копии придут.
						ghost.set_class_visual("summoner", 1)
						var ghost_remain := maxi(0, int(countdown_by_data.get(preview_data, 0)))
						if ghost_remain > 0:
								var remain_label := Label.new()
								remain_label.name = "GhostCountdownLabel"
								remain_label.text = str(ghost_remain)
								remain_label.add_theme_font_size_override("font_size", 40)
								remain_label.add_theme_color_override("font_color", Color(1.0, 0.85, 0.4))
								remain_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
								remain_label.add_theme_constant_override("outline_size", 8)
								remain_label.size = Vector2(Card.CARD_SIZE.x, 48)
								remain_label.position = Vector2(0.0, 6.0)
								remain_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
								remain_label.z_index = 40
								remain_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
								ghost.add_child(remain_label)
						hand.add_card(ghost)
						_summon_ghosts.append(ghost)



func _expire_casino_summons() -> void:
				if _casino_summons.is_empty():
						return
				var remaining: Array[Card] = []
				for summoned in _casino_summons:
						if not is_instance_valid(summoned):
								continue
						var expire := int(summoned.get_meta("casino_summon_expire", -1))
						if expire >= 0 and expire <= turn:
								_remove_casino_summon(summoned)
						else:
								remaining.append(summoned)
				_casino_summons = remaining

func _remove_casino_summon(card: Card) -> void:
				if not is_instance_valid(card):
						return
				# v135: призыв, лежащий В РУКЕ (стартовый призыв призывателя), уходит из руки.
				if is_instance_valid(hand) and card.get_parent() == hand:
					hand.remove_card(card)
					return
				_remove_card_stan_button(card)
				_remove_flank_connections_for_card(card)
				card.connections.clear()
				card.auto_locked.clear()
				# Оглушённые этим призывом враги освобождаются — как при смерти карты.
				if not card.stunned_enemies.is_empty():
						for e_idx in card.stunned_enemies:
								if e_idx < 0 or e_idx >= enemy_slots.size():
										continue
								var ec = enemy_slots[e_idx].current_card
								if ec:
										ec.stun_turns = 0
										ec.is_enraged = false
										ec.update_stats()
										ec.set_status("", Color.WHITE)
										ec.grudge_stunner = null
						card.stunned_enemies.clear()
				for e_slot in enemy_slots:
						var ec = e_slot.current_card
						if ec and ec.grudge_stunner == card:
								ec.grudge_stunner = null
								ec.is_enraged = false
								ec.update_stats()
								ec.set_status("", Color.WHITE)
				var card_slot := card.get_parent() as Slot
				if is_instance_valid(card_slot) and card_slot.current_card == card:
						card_slot.current_card = null
				card.is_on_board = false
				card.mouse_filter = Control.MOUSE_FILTER_IGNORE
				var fade_tween := _anim_tween()
				fade_tween.tween_property(card, "modulate", Color(1, 1, 1, 0), 0.4)
				fade_tween.tween_callback(func():
						if is_instance_valid(card) and card.get_parent():
								card.get_parent().remove_child(card)
						card.queue_free())
				_refresh_teams_on_table()
				_update_lines_and_auras()
				_update_global_stan_button()


func _build_energy_bar() -> void:
				if is_instance_valid(energy_bar_panel):
						energy_bar_panel.queue_free()

				energy_labels.clear()
				var config: Dictionary = Global.energy_bar_config
				var bar_size: Vector2 = config.get("size", Vector2(300, 50))
				var cells: Array = config.get("cells", [])

				energy_bar_panel = Panel.new()
				var config_position: Vector2 = config.get("position", Vector2(500, 650))
				# v81: панель энергии ПРИВЯЗАНА К ПРАВОМУ КРАЮ ЭКРАНА — отступ от края
				# ТОТ ЖЕ, что у панели МЕНЮ/КЛАДБИЩЕ от левого края (16px — отступ панели
				# команд). Прежняя привязка к центру (v37) и сдвиг на ширину МЕНЮ (v67)
				# убраны: из-за них панель не получалось сместить влево — позиция каждый
				# раз пересчитывалась заново (просьба игрока). Высота Y — из редактора.
				var energy_edge_distance := 16.0
				if is_instance_valid(menu_btn) and menu_btn.is_inside_tree():
					var dock_ancestor: Node = menu_btn.get_parent()
					while dock_ancestor != null and not (dock_ancestor is PanelContainer):
									dock_ancestor = dock_ancestor.get_parent()
					if dock_ancestor is PanelContainer and (dock_ancestor as PanelContainer).is_inside_tree():
									energy_edge_distance = maxf(4.0, (dock_ancestor as PanelContainer).get_global_rect().position.x)
				var bar_x := get_viewport_rect().size.x - bar_size.x - energy_edge_distance
				var max_bar_x := maxf(4.0, get_viewport_rect().size.x - bar_size.x - 4.0)
				energy_bar_panel.position = Vector2(clampf(bar_x, 4.0, max_bar_x), config_position.y)
				energy_bar_panel.size = bar_size
				energy_bar_panel.custom_minimum_size = bar_size
				energy_bar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
				energy_bar_panel.clip_contents = true
	# v70: панель энергии тоже ВЫШЕ крови.
				energy_bar_panel.z_as_relative = false
				energy_bar_panel.z_index = 3000

				var energy_style := StyleBoxFlat.new()
				energy_style.bg_color = config.get("bg_color", Color.BLACK)
				energy_style.border_color = config.get("border_color", Color.WHITE)
				energy_style.set_border_width_all(int(config.get("border_width", 2)))
				energy_style.set_corner_radius_all(4)
				energy_style.content_margin_left = 3
				energy_style.content_margin_right = 3
				energy_style.content_margin_top = 3
				energy_style.content_margin_bottom = 3
				energy_bar_panel.add_theme_stylebox_override("panel", energy_style)
				add_child(energy_bar_panel)
				Global.register_ui_element(energy_bar_panel, "battle.energy_bar")
				# v37: при изменении размера окна панель энергии остаётся по центру.
				if not get_viewport().size_changed.is_connected(_on_viewport_resized):
						get_viewport().size_changed.connect(_on_viewport_resized)

				if cells.is_empty():
						return

				var slot_width := bar_size.x / float(cells.size())
				for index in range(cells.size()):
						var cell: Dictionary = cells[index]
						var label := Label.new()
						label.text = LocX.t(str(cell.get("text", "?")))
						label.position = Vector2(slot_width * index, 0) + Vector2(cell.get("offset", Vector2.ZERO))
						label.size = Vector2(slot_width, bar_size.y)
						label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
						label.add_theme_font_size_override("font_size", int(cell.get("font_size", 24)))
						label.add_theme_color_override("font_outline_color", Color.BLACK)
						label.add_theme_constant_override("outline_size", 4)
						label.mouse_filter = Control.MOUSE_FILTER_IGNORE

						var font_path: String = cell.get("font_path", "")
						if not font_path.is_empty():
							var selected_font := Global.make_typography_font(font_path, false)
							if selected_font != null:
								label.add_theme_font_override("font", selected_font)

						energy_bar_panel.add_child(label)
						energy_labels.append(label)

				# The energy bar itself is the end-turn control.
				end_turn_btn = Button.new()
				end_turn_btn.name = "EnergyBarEndTurnButton"
				end_turn_btn.set_meta("ui_editor_ignore", true)
				end_turn_btn.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				end_turn_btn.mouse_filter = Control.MOUSE_FILTER_STOP
				end_turn_btn.focus_mode = Control.FOCUS_NONE
				end_turn_btn.flat = true
				end_turn_btn.tooltip_text = LocX.t("click_to_end_the_turn")
				var empty_style := StyleBoxEmpty.new()
				end_turn_btn.add_theme_stylebox_override("normal", empty_style)
				end_turn_btn.add_theme_stylebox_override("hover", empty_style)
				end_turn_btn.add_theme_stylebox_override("pressed", empty_style)
				end_turn_btn.add_theme_stylebox_override("disabled", empty_style)
				end_turn_btn.pressed.connect(func():
						AudioManager.play_sfx("click")
						_end_turn()
				)
				end_turn_btn.disabled = _busy or _battle_over
				energy_bar_panel.add_child(end_turn_btn)

func _water_shield_energy_cost() -> int:
				return maxi(0, roundi(_combat_value("water_shield_energy_cost", 2.0)))

func _can_use_water_shield() -> bool:
				return not _busy and not _battle_over and player_energy >= _water_shield_energy_cost()

func _can_apply_water_shield(card: Card, zone: String) -> bool:
				if not _can_use_water_shield() or not is_instance_valid(card):
						return false
				if not card.is_on_board or card.is_enemy_card:
						return false
				var target_slot := card.get_parent() as Slot
				if target_slot == null or target_slot.is_enemy_slot or target_slot.current_card != card:
						return false
				if zone == "front":
						return card.current_front > 0 and not card.is_water_shield_front
				if zone == "back":
						return card.current_back > 0 and not card.is_water_shield_back
				return false

func _apply_shield_button_visuals() -> void:
				# v32: круглая подложка щита вписывается в тему: светлая — светлая
				# подложка с тёмным значком, тёмная — тёмная подложка со светлым.
				# Значок щита всегда контрастен фону подложки.
				# v39: цвет круга под щитом — ЗОЛОТОЙ (был синий).
				if not is_instance_valid(panel_shield_button):
						return
				var bg := Color(0.20, 0.14, 0.045, 0.92)
				var border := Color(0.88, 0.72, 0.38, 0.8)
				var hover_border := Color(1.0, 0.86, 0.5, 1.0)
				var icon_color := Color(1.0, 0.93, 0.72)
				if ThemeManager.is_light:
						bg = Color(0.995, 0.96, 0.88, 0.95)
						border = Color(0.55, 0.42, 0.14, 0.85)
						hover_border = Color(0.42, 0.30, 0.08, 1.0)
						icon_color = Color(0.42, 0.30, 0.08)
				for state_name in ["normal", "hover", "pressed", "disabled", "focus"]:
						var shield_style := StyleBoxFlat.new()
						shield_style.bg_color = bg
						shield_style.border_color = border
						shield_style.set_border_width_all(2)
						shield_style.set_corner_radius_all(32)
						if state_name == "hover":
							shield_style.border_color = hover_border
						elif state_name == "pressed":
							shield_style.bg_color = Color(bg.r, bg.g, bg.b, minf(1.0, bg.a + 0.03))
						elif state_name == "disabled":
							shield_style.bg_color = Color(bg.r, bg.g, bg.b, bg.a * 0.55)
						elif state_name == "focus":
							shield_style.bg_color = Color(0, 0, 0, 0)
							shield_style.border_color = Color(0, 0, 0, 0)
						panel_shield_button.add_theme_stylebox_override(state_name, shield_style)
				var shield_icon := panel_shield_button.get_node_or_null("PanelShieldIcon") as TextureRect
				if is_instance_valid(shield_icon):
						shield_icon.modulate = icon_color

func _refresh_water_shield_button() -> void:
				# v28: осталась только постоянная кнопка «ЩИТ» на панели боя —
				# плавающий значок у курсора (вызов удержанием ПКМ) удалён целиком.
				if is_instance_valid(panel_shield_button):
						# v24: кнопка щита ВЕЧНО доступна для нажатия — при нехватке энергии
						# показывается подсказка в логе, а сама кнопка не «исчезает».
						panel_shield_button.disabled = false
						panel_shield_button.tooltip_text = LocX.t("water_shield_cost_d_energy_click_then_pick_a_front_or_back_defen") % _water_shield_energy_cost()

func _on_water_shield_button_pressed() -> void:
				if _water_shield_targeting:
						_cancel_water_shield_targeting()
						if is_instance_valid(log_lbl):
							log_lbl.text = LocX.t("water_shield_selection_canceled")
						return
				if not _can_use_water_shield():
						if is_instance_valid(log_lbl):
							log_lbl.text = LocX.t("the_water_shield_requires_d_energy") % _water_shield_energy_cost()
						return
				_clear_zone_action()
				_cancel_multi_def()
				_deselect_card()
				_water_shield_targeting = true
				for slot in player_slots:
						if not is_instance_valid(slot):
							continue
						var card: Card = slot.current_card
						if not is_instance_valid(card):
							continue
						var valid_zones: Array[String] = []
						if card.current_front > 0 and not card.is_water_shield_front:
							valid_zones.append("front")
						if card.current_back > 0 and not card.is_water_shield_back:
							valid_zones.append("back")
						card.set_meta("battle_water_shield_target_zones", valid_zones)
						card._target_hover_zone = ""
						card.update_stats()
				if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("click_the_front_or_back_defense_of_an_allied_card")
				_refresh_water_shield_button()

func _cancel_water_shield_targeting() -> void:
				_water_shield_targeting = false
				for slot in player_slots:
						if not is_instance_valid(slot):
							continue
						var card: Card = slot.current_card
						if not is_instance_valid(card):
							continue
						if card.has_meta("battle_water_shield_target_zones"):
							card.remove_meta("battle_water_shield_target_zones")
							card.update_stats()
				_refresh_water_shield_button()

func _apply_water_shield(card: Card, zone: String) -> bool:
				if not _can_apply_water_shield(card, zone):
						if is_instance_valid(log_lbl):
							log_lbl.text = LocX.t("the_water_shield_can_only_be_applied_to_an_existing_front_or_bac")
						# v20c: выходим из режима выбора при неудаче — раньше режим
						# оставался включённым, кнопка щита переставала реагировать и
						# выглядела «пропавшей» после использования.
						_cancel_water_shield_targeting()
						return false
				player_energy -= _water_shield_energy_cost()
				if zone == "front":
						card.is_water_shield_front = true
				else:
						card.is_water_shield_back = true
				# v37: у наложения щита СВОЙ звук (ключ «shield»; файл
				# assets/Sounds/sfx/shield.ogg, резерв — прежний звук защиты).
				AudioManager.play_sfx("shield")
				card.update_stats()
				_cancel_water_shield_targeting()
				_refresh_ui()
				_update_lines_and_auras()
				if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("the_water_shield_is_applied_it_will_soften_the_first_hit_on_the")
				# v187: журнал боя — щит как бафф (миниатюра карты).
				_append_battle_journal_entry(LocX.t("journal_shield_s_s") % [LocX.t(card.data.title), LocX.zone_name(zone)], "info", [card])
				return true

# --- v29: одноразовые модификаторы карт ------------------------------------
func _apply_card_battle_modifiers(card: Card) -> void:
						if card == null or not is_instance_valid(card) or card.is_enemy_card or card.data == null:
							return
						var mod_key := card.data.get_progress_key()
						if _used_modifier_keys.has(mod_key):
							return
						var battle_mods := Global.get_card_battle_modifiers(card.data)
						# v37: новые виды — усиление ПЕРЕДНЕЙ защиты (defense_front) и
						# усиление ЗАДНЕЙ защиты (defense_back); старые «defense»/«attack»
						# применяются как раньше, пока не сгорят после боя.
						var front_bonus := int(battle_mods.get("defense_front", 0))
						var back_bonus := int(battle_mods.get("defense_back", 0))
						var legacy_defense := int(battle_mods.get("defense", 0))
						var attack_bonus := int(battle_mods.get("attack", 0))
						var applied_any := false
						# «применяться к существующим защитам и урону»: бонус идёт только к тем
						# значениям, которые У КАРТЫ УЖЕ ЕСТЬ (ненулевым).
						if attack_bonus > 0 and card.current_attack > 0:
							card.current_attack += attack_bonus
							applied_any = true
						if legacy_defense > 0:
							if card.current_top > 0:
								card.current_top += legacy_defense
								applied_any = true
							if card.current_front > 0:
								card.current_front += legacy_defense
								applied_any = true
							if card.current_back > 0:
								card.current_back += legacy_defense
								applied_any = true
						if front_bonus > 0 and card.current_front > 0:
							card.current_front += front_bonus
							applied_any = true
						if back_bonus > 0 and card.current_back > 0:
							card.current_back += back_bonus
							applied_any = true
						if applied_any:
							_used_modifier_keys.append(mod_key)
							card.update_stats()

func _get_zone_taken_damage_multiplier(card: Card, zone: String, modifiers: Dictionary) -> float:
	# v191: обёртка — правило в BattleRules.zone_taken_multiplier (водяной щит: урон как по верхней).
	var water_shield := (zone == "front" and card.is_water_shield_front) or (zone == "back" and card.is_water_shield_back)
	var taken: Dictionary = modifiers.get("taken", {})
	return BattleRulesScript.zone_taken_multiplier(zone, water_shield, taken, _combat_balance())

func _consume_water_shield(card: Card, zone: String) -> void:
	# v137: после снятия щита карта обязательно перерисовывается —
	# иначе синий ореол оставался на карте врага («щиты не снимаются»).
				# v20c: механика возвращена к прежней — щит смягчает ПЕРВОЕ попадание
				# по выбранной защите и затем исчезает (с зоны уходит «мокрая» аура).
				var shield_consumed := false
				if zone == "front" and card.is_water_shield_front:
						card.is_water_shield_front = false
						shield_consumed = true
				elif zone == "back" and card.is_water_shield_back:
						card.is_water_shield_back = false
						shield_consumed = true
				if shield_consumed:
						# v38: отметка «щит от лечения» снимается вместе с щитом.
						_consume_water_shield_clear_meta(card, zone)
				if shield_consumed:
						_update_lines_and_auras()
						card.update_stats()   # v137: перерисовать зоны (снятие щита видно)
						# v187: журнал боя — щит погас, смягчив удар.
						_append_battle_journal_entry(LocX.t("journal_shield_spent_s_s") % [LocX.t(card.data.title), LocX.zone_name(zone)], "info", [card])

func _on_viewport_resized() -> void:
				# v37: пересобирает панель энергии при изменении размера окна
				# (разворачивание на весь экран больше не уводит её влево).
				if is_instance_valid(energy_bar_panel) and energy_bar_panel.is_inside_tree():
						_build_energy_bar()

func _on_energy_bar_config_changed() -> void:
				player_energy = mini(player_energy, Global.energy_bar_config.cells.size())
				_build_energy_bar()
				_refresh_ui()

# ========== КЛАДБИЩЕ ==========

func _show_graveyard() -> void:
				var cl = CanvasLayer.new(); cl.layer = 200; add_child(cl)

				var bg = ColorRect.new()
				bg.color = Color(0, 0, 0, 0.8)
				bg.z_index = -10
				bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				bg.mouse_filter = Control.MOUSE_FILTER_STOP
				bg.gui_input.connect(func(e): 
						if e is InputEventMouseButton and e.pressed and e.button_index == MOUSE_BUTTON_LEFT:
							cl.queue_free()
				)
				cl.add_child(bg)
				Global.register_ui_element(bg, "graveyard.background")

				var panel = Panel.new()
				panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
				# v39: размер окна подгоняется под экран — раньше фиксированные 1000x600
				# вылезали за границы маленьких окон.
				var viewport_size := get_viewport_rect().size
				var grave_width := maxf(520.0, minf(1000.0, viewport_size.x - 48.0))
				var grave_height := maxf(360.0, minf(600.0, viewport_size.y - 48.0))
				panel.custom_minimum_size = Vector2(grave_width, grave_height)
				panel.size = panel.custom_minimum_size
				panel.position = -panel.custom_minimum_size / 2.0
				var style: StyleBox = Global.make_metallic_stylebox(Color(0.12, 0.12, 0.18, 0.98), Color(0.72, 0.76, 0.84), 3, 15, 10)
				panel.add_theme_stylebox_override("panel", style)
				cl.add_child(panel)
				Global.register_ui_element(panel, "graveyard.panel")

				var hbox = HBoxContainer.new()
				hbox.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				hbox.offset_left = 20; hbox.offset_top = 20; hbox.offset_right = -20; hbox.offset_bottom = -20
				hbox.add_theme_constant_override("separation", 20)
				panel.add_child(hbox)
				Global.register_ui_element(hbox, "graveyard.content")

				for side in ["player", "enemy"]:
						var vs = VBoxContainer.new()
						vs.size_flags_horizontal = Control.SIZE_EXPAND_FILL
						hbox.add_child(vs)

						var t = Label.new()
						t.text = LocX.t("your_graveyard") if side == "player" else LocX.t("enemy_graveyard")
						t.add_theme_font_size_override("font_size", 24)
						t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						vs.add_child(t)

						var sc = ScrollContainer.new()
						sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
						sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
						sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
						vs.add_child(sc)

						var h = HBoxContainer.new()
						h.add_theme_constant_override("separation", 10)
						sc.add_child(h)

						var container = player_discard if side == "player" else enemy_discard
						var count = 0
						for child in container.get_children():
							if child is Card:
								var c = Card.new()
								# v39: показываем ИСХОДНЫЕ данные карты (без боевых
								# изменений статов) и уменьшаем через set_display_size —
								# раньше двойное уменьшение (размер ×0.6 И scale 0.6)
								# ломало раскладку: карты на кладбище выглядели
								# крошечными и «разъехавшимися».
								var grave_data: CardData = child.source_data if child.source_data != null else child.data
								c.setup(grave_data, false, false, child.is_enemy_card)
								c.set_display_size(Card.CARD_SIZE * 0.6)
								c.mouse_filter = Control.MOUSE_FILTER_IGNORE
								h.add_child(c)
								count += 1
						if count == 0:
							var l = Label.new(); l.text = LocX.t("empty"); l.add_theme_font_size_override("font_size", 20); h.add_child(l)

				var close_btn = Button.new()
				close_btn.text = LocX.t("close_esc_2")
				close_btn.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
				close_btn.offset_left = -150; close_btn.offset_top = 10; close_btn.offset_right = -10; close_btn.offset_bottom = 50
				_apply_metallic_button_style(close_btn)
				close_btn.pressed.connect(func(): AudioManager.play_sfx("click"); cl.queue_free())
				cl.add_child(close_btn)
				Global.register_ui_element(close_btn, "graveyard.close")        
				Global.register_ui_screen(cl, "graveyard", bg)

# ========== ОБМЕНЫ ==========

func _send_swapped_card_to_hand(card: Card) -> void:
				if not is_instance_valid(card):
						return
				_remove_card_stan_button(card)
				_cancel_heals_for_source(card)
				_remove_flank_connections_for_card(card)
				if card.get_parent():
						card.get_parent().remove_child(card)
				card.is_on_board = false
				card.played_turn = -1
				card.received_play_experience = false
				card.connections.clear()
				card.auto_locked.clear()
				card.stunned_enemies.clear()
				card.update_defense_label()
				_restore_card_tint(card)
				card.is_dragging = false
				card.remove_aura()
				card.top_level = false
				card.z_as_relative = true
				card.z_index = 0
				card.position = Vector2.ZERO
				card.rotation = 0.0
				card.scale = Vector2.ONE
				card.mouse_filter = Control.MOUSE_FILTER_STOP
				card.kill_all_tweens()
				hand.add_card(card)
				_refresh_teams_on_table()

func _swap_cards(c1: Card, c2: Card, s1: Slot, s2: Slot, preserve_c1_connections: bool = false, preserve_c2_connections: bool = false, manual_c1: bool = false, manual_start_global: Vector2 = Vector2.INF) -> void:
				if _busy or _battle_over: return
				if c1 == c2: return
				# Отменяем лечение ТОЛЬКО у карты, которую перемещает игрок (c1).
				if manual_c1:
						_cancel_heals_for_source(c1)
				_busy = true

				c1.is_dragging = false; c2.is_dragging = false

				var c1_start = manual_start_global if manual_start_global != Vector2.INF else c1.global_position
				var c1_end = s2.global_position if s2 else c2.global_position
				var c2_start = c2.global_position
				var c2_end = s1.global_position if s1 else c1.global_position

				if s1: s1.current_card = null
				if s2: s2.current_card = null

				if not preserve_c1_connections:
						c1.clear_normal_connections()
						c1.update_defense_label()

				if not preserve_c2_connections:
						c2.clear_normal_connections()
						c2.update_defense_label()

				_raise_for_animation(c1)
				_raise_for_animation(c2)

				c1.global_position = c1_start; c2.global_position = c2_start
				c1.modulate.a = c1._summon_tint_alpha(); c2.modulate.a = c2._summon_tint_alpha()
				c1.visible = true; c2.visible = true

				var mid1 = (c1_start + c1_end) / 2.0
				var mid2 = (c2_start + c2_end) / 2.0
				if c1_end.x > c1_start.x: mid1.y -= 30.0
				else: mid1.y += 30.0
				if c2_end.x > c2_start.x: mid2.y -= 30.0
				else: mid2.y += 30.0

				var t1 = _anim_tween()
				t1.tween_property(c1, "global_position", mid1, 0.125).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				t1.tween_property(c1, "global_position", c1_end, 0.125).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

				var t2 = _anim_tween()
				t2.tween_property(c2, "global_position", mid2, 0.125).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				t2.tween_property(c2, "global_position", c2_end, 0.125).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)

				await t1.finished
				await t2.finished

				if c1.get_parent(): c1.get_parent().remove_child(c1)
				if c2.get_parent(): c2.get_parent().remove_child(c2)

				if s2:
						s2.add_child(c1); c1.position = Vector2.ZERO; c1.z_index = 0
						c1.z_as_relative = true; c1.top_level = false; c1.is_dragging = false; c1.modulate = Color(1.0, 1.0, 1.0, c1._summon_tint_alpha())
						c1.mouse_filter = Control.MOUSE_FILTER_STOP; c1.set_board_mode()
						s2.current_card = c1
				else:
						_send_swapped_card_to_hand(c1)

				if s1:
						s1.add_child(c2); c2.position = Vector2.ZERO; c2.z_index = 0
						c2.z_as_relative = true; c2.top_level = false; c2.is_dragging = false; c2.modulate = Color(1.0, 1.0, 1.0, c2._summon_tint_alpha())
						c2.mouse_filter = Control.MOUSE_FILTER_STOP; c2.set_board_mode()
						s1.current_card = c2
				else:
						_send_swapped_card_to_hand(c2)

				c1.play_card_sfx("play", "card_play")
				c2.play_card_sfx("play", "card_play")
				_busy = false
				_check_stan_validity()
				_update_lines_and_auras()



# ========== ВВОД ==========

func _on_background_clicked(event: InputEvent) -> void:
				# v145: окно информации НЕ закрывалось (отзыв №4): клики «вне панели» проверялись в
				# _unhandled_input, но фон стола и карты стоят с MOUSE_FILTER_STOP и ПОГЛОЩАЮТ клики —
				# до _unhandled_input они не доходили. Теперь клик ЛЮБОЙ кнопкой по фону закрывает окно.
				if event is InputEventMouseButton and event.pressed and is_instance_valid(preview_bg) and preview_bg.visible:
					if not preview_bg.get_global_rect().has_point(get_global_mouse_position()):
						_hide_preview()
						return
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
					_clear_all_selections()

func _clear_all_selections() -> void:
				# v145: окно информации закрывается и со снятием всех выделений (клик по слоту и т.п.).
				if is_instance_valid(preview_bg) and preview_bg.visible:
					_hide_preview()
				if _busy or _battle_over: return
				_cancel_water_shield_targeting()
				_cancel_multi_def()
				_cancel_cleanse_targeting()
				_cancel_stun_targeting()   # v187: клик по столу гасит и режим стана…
				_cancel_slap_targeting()   # …и шлепка (как у щита/очистки)
				if is_instance_valid(defense_menu): _cancel_pending_placement()
				if is_instance_valid(selected_card): _deselect_card()
				if heal_source_card != null:
						_clear_zone_action()
						log_lbl.text = LocX.t("battle_log_heal_cancel")

func _on_slot_clicked(_slot: Slot) -> void:
				_clear_all_selections()

func _unhandled_key_input(event: InputEvent) -> void:
				if event is InputEventKey and event.pressed:
					if event.keycode == KEY_ESCAPE:
						_pause_game(); get_viewport().set_input_as_handled(); return
					# v187: САМОПРОВЕРКА — F9 в ход игрока (не _busy): parity-тест «прогноз / факт»
					# (Scripts/SelfTest.gd, отчёт GameData/selftest_report.txt). Игру не меняет:
					# после сверки бой идёт своим ходом. Существующие клавиши не тронуты.
					if event.keycode == KEY_F9 and not event.echo:
						if _busy or _battle_over:
							return
						get_viewport().set_input_as_handled()
						var selftest_script: GDScript = load("res://Scripts/SelfTest.gd") as GDScript
						if selftest_script != null:
							selftest_script.call("run_parity_test", self)
						return
					if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER:
						if _busy: _skip_animations()
						else: _end_turn()
					# v86: ТЕСТОВЫЙ чит забега — наберите «ownb» (см. _ownb_cheat_buffer).
					_ownb_cheat_buffer(event as InputEventKey)

func _pause_game() -> void:
				Global.flush_pending_saves()   # v195: пауза — отложенные сохранения пишутся сразу
				if _battle_over or get_tree().paused: return
				if is_instance_valid(defense_menu): _cancel_pending_placement()
				if is_instance_valid(selected_card): _deselect_card()
				_clear_zone_action(); _cancel_multi_def(); _cancel_water_shield_targeting(); _cancel_cleanse_targeting()
				AudioManager.play_sfx("click")
				get_tree().paused = true
				var pause_script: Script = load("res://Scripts/PauseMenu.gd") as Script
				if pause_script == null:
						push_error("Не удалось загрузить PauseMenu.gd")
						get_tree().paused = false
						return
				pause_menu = pause_script.new() as CanvasLayer
				if pause_menu == null:
						push_error("PauseMenu.gd должен наследоваться от CanvasLayer")
						get_tree().paused = false
						return
				add_child(pause_menu)
				# v181: ВЫЖИВАНИЕ — снимок для продолжения (вне анимаций — точный, иначе начало хода).
				if _survival_active and not _battle_over:
					Global.save_survival_snapshot(_survival_capture_snapshot() if not _busy else _survival_turn_snapshot)

func _lbl(text: String, fs: int, col: Color) -> Label:
				var l := Label.new(); l.text = text; l.add_theme_font_size_override("font_size", fs); l.add_theme_color_override("font_color", col)
				# v24: шрифт интерфейса задаётся ЯВНО — раньше шрифт лога наследовался от
				# сцены и не менялся. Теперь все надписи боя рисуются шрифтом UiStyle.
				var ui_font: Font = UiStyle.body_font()
				if ui_font != null:
						l.add_theme_font_override("font", ui_font)
				l.add_theme_color_override("font_outline_color", Color.BLACK); l.add_theme_constant_override("outline_size", 4); return l

func _show_preview(card: Card) -> void:
				# v137: повторный клик мышь2 по той же карте ЗАКРЫВАЕТ окно (переключение).
				if preview_bg.visible and _preview_open_card == card:
					_hide_preview()
					return
				_preview_open_card = card
				if _battle_over or not is_instance_valid(card) or not is_instance_valid(preview_bg):
						return
				if is_instance_valid(preview_card):
						preview_card.queue_free()
				preview_card = Card.new()
				preview_card.setup(card.source_data if card.source_data != null else card.data, true, true, card.is_enemy_card)
				# v138: карта в окне показывает ТЕ ЖЕ ТЕКУЩИЕ значения, что и на столе:
				# бафы/износ/бонусы класса и команды видны и в окне (раньше окно
				# мышь2 рисовало «голые» статы исходной карты — ДРУГИЕ параметры).
				preview_card.data.attack = card.data.attack
				preview_card.data.defense = card.data.defense
				preview_card.data.def_front = card.data.def_front
				preview_card.data.def_top = card.data.def_top
				preview_card.data.def_back = card.data.def_back
				preview_card.current_attack = card.current_attack
				preview_card.current_defense = card.current_defense
				preview_card.current_front = card.current_front
				preview_card.current_top = card.current_top
				preview_card.current_back = card.current_back
				preview_card.is_dirty_top = card.is_dirty_top
				preview_card.is_dirty_front = card.is_dirty_front
				preview_card.is_dirty_back = card.is_dirty_back
				preview_card.update_stats()
				var viewport_size := get_viewport_rect().size
				var panel_width := maxf(340.0, minf(880.0, viewport_size.x - 32.0))
				var panel_height := maxf(260.0, minf(560.0, viewport_size.y - 32.0))
				preview_bg.set_anchors_preset(Control.PRESET_TOP_LEFT)
				preview_bg.custom_minimum_size = Vector2(panel_width, panel_height)
				preview_bg.size = preview_bg.custom_minimum_size
				preview_bg.position = (viewport_size - preview_bg.size) * 0.5
				var source_data: CardData = card.source_data if card.source_data != null else card.data
				var display_data: CardData = card.data
				# Заголовок: название карты, крупным шрифтом по центру сверху.
				if is_instance_valid(preview_title):
						preview_title.text = LocX.t(display_data.title)
				# Карта слева, крупная.
				var body_height := panel_height - 88.0
				var preview_scale := minf(1.3, minf(body_height / Card.CARD_SIZE.y, 280.0 / Card.CARD_SIZE.x))
				preview_scale = maxf(0.4, preview_scale)
				preview_card.scale = Vector2.ONE * preview_scale
				# v39: опорная точка масштаба — ВЕРХНИЙ ЛЕВЫЙ угол. Раньше опора была в
				# центре карты, и при масштабе 1.3 карта «выезжала» за левую и верхнюю
				# рамки окна предпросмотра. Теперь видимый прямоугольник карты точно
				# равен position..position+размер — карта не выходит за рамки.
				preview_card.pivot_offset = Vector2.ZERO
				var preview_draw_size := Card.CARD_SIZE * preview_scale
				preview_card.position = Vector2(
						26.0,
						62.0 + maxf(0.0, (body_height - preview_draw_size.y) * 0.5)
				)
				preview_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
				preview_bg.add_child(preview_card)
				var details_left := preview_card.position.x + preview_draw_size.x + 26.0
				preview_info_scroll.position = Vector2(details_left, 62)
				preview_info_scroll.size = Vector2(maxf(140.0, panel_width - details_left - 26.0), body_height)
				preview_info.custom_minimum_size = Vector2(maxf(100.0, preview_info_scroll.size.x - 10.0), 0)
				# Структурированное описание в BBCode.
				var accent_hex := _hex_color(ThemeManager.c("accent"))
				var muted_hex := _hex_color(ThemeManager.c("muted"))
				var text_hex := _hex_color(ThemeManager.c("text"))
				var rarity_names: Array[String] = [LocX.t("common_2"), LocX.t("silver_2"), LocX.t("gold_2")]
				var rarity_line := rarity_names[clampi(int(display_data.rarity), 0, 2)]
				if card.is_enemy_card:
						rarity_line += " · " + LocX.t("enemy_card")
				# v44: текст собирается ЕДИНЫМ форматом (как в кабинете по правому клику).
				var xp_line := ""
				if not card.is_enemy_card and source_data != null:
						var progress: Dictionary = Global.get_card_progress(source_data)
						var level_value := int(progress.get("level", 1))
						var xp_value := int(progress.get("xp", 0))
						if level_value >= 3:
							xp_line = LocX.t("max_level_xp_d") % xp_value
						else:
							xp_line = LocX.t("xp_d_d_d_to_the_next_level") % [xp_value, int(progress.get("current_level_xp", 0)), int(progress.get("next_level_xp", 1))]
				var perk_lines: Array[String] = []
# v152: скрытые параметры (MILF/TEEN/CURVY/PETITE) в списке перков НЕ
				# выводятся — «скрытый» он и скрыт, наличие перка не раскрываем.
				for trait_value in display_data.card_traits:
						if CardData.HIDDEN_PARAM_TRAITS.has(int(trait_value)):
								continue
						perk_lines.append(LocX.trait_info(int(trait_value)))
				var description := LocX.t(display_data.description)
				var bb := Global.build_card_info_bbcode(display_data, card.current_defense if display_data.defense > 0 else 0, card.current_top, card.current_front, card.current_back, display_data.cost, display_data.price, rarity_line, xp_line, perk_lines, _escape_preview_bbcode(description), accent_hex, muted_hex, text_hex)
				preview_info.clear()
				preview_info.append_text(bb)
				# v95: ВСЕ бафы/дебафы карты забега и максимальные защиты — зелёным/красным.
				var status_lists := _casino_status_lists(card)
				var buff_texts: Array = status_lists[0]
				var debuff_texts: Array = status_lists[1]
				var extra_info := ""
				if int(display_data.defense) > 0:
					extra_info += "\n[b]%s[/b] %d → %d" % [LocX.t("casino_info_hp_max"), card.current_defense, int(display_data.defense)]
				else:
					extra_info += "\n[b]%s[/b] %d/%d/%d" % [LocX.t("casino_info_defenses_max"), int(display_data.def_front), int(display_data.def_top), int(display_data.def_back)]
					extra_info += "\n%s: %d/%d/%d" % [LocX.t("casino_info_defenses_now"), card.current_front, card.current_top, card.current_back]
				if buff_texts.is_empty() and debuff_texts.is_empty():
					extra_info += "\n[i]" + LocX.t("casino_info_no_statuses") + "[/i]"
				else:
					if not buff_texts.is_empty():
						extra_info += "\n[b][color=#3fd66f]%s:[/color][/b] " % LocX.t("casino_info_buffs") + ", ".join(buff_texts)
					if not debuff_texts.is_empty():
						extra_info += "\n[b][color=#ff5a4f]%s:[/color][/b] " % LocX.t("casino_info_debuffs") + ", ".join(debuff_texts)
				preview_info.append_text(extra_info)
				# v181: МЕТКА УБИЙСТВА — эффект и число оставшихся ходов.
				if is_instance_valid(card) and card.kill_mark_active():
					var mark_hex := "#3fd66f" if card.kill_mark_positive else "#ff5a4f"
					preview_info.append_text("\n[b][color=%s]%s[/color][/b] %s — %s (%s)" % [mark_hex, LocX.t("kill_mark_heading"), _kill_mark_title(card.kill_mark_effect), _kill_mark_description(card.kill_mark_effect), LocX.t("kill_mark_turns_left_d") % card.kill_mark_turns])
				preview_bg.show()

func _hex_color(color: Color) -> String:
				# v24: цвет в #rrggbb для BBCode предпросмотра.
				return "#%02x%02x%02x" % [roundi(clampf(color.r, 0.0, 1.0) * 255.0), roundi(clampf(color.g, 0.0, 1.0) * 255.0), roundi(clampf(color.b, 0.0, 1.0) * 255.0)]

func _escape_preview_bbcode(text: String) -> String:
				return text.replace("[", "[lb]").replace("]", "[rb]")

func _hide_preview() -> void:
				preview_bg.hide()
				_preview_open_card = null

# v137: клик ЛЕВОЙ кнопкой ВНЕ окна информации закрывает его.
func _unhandled_input(event: InputEvent) -> void:
	# v138: перенесено из удалённого дубля (v49) — дубль _unhandled_input
	# вызывал Parse Error «same name as a previously declared function».
	if _battle_dialogue_active and event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_SPACE or event.keycode == KEY_ENTER or event.keycode == KEY_KP_ENTER:
			_battle_dialogue_advance()
			get_viewport().set_input_as_handled()
			return
	if not (event is InputEventMouseButton) or not event.pressed:
		return
	# v141: окно информации закрывает и ПРАВОКЛИК: ЛЮБОЙ клик вне панели
	# (ЛКМ или ПКМ) закрывает меню — раньше только ЛКМ (отзыв №13).
	if event.button_index != MOUSE_BUTTON_LEFT and event.button_index != MOUSE_BUTTON_RIGHT:
		return
	if not is_instance_valid(preview_bg) or not preview_bg.visible:
		return
	if preview_bg.get_global_rect().has_point(get_global_mouse_position()):
		return
	_hide_preview()

func _on_card_visual_styles_changed() -> void:
				if is_inside_tree() and is_instance_valid(enemy_hand_box):
						_update_enemy_hand_ui()

func _update_enemy_hand_ui() -> void:
				# v29: счётчик оставшихся карт врага обновляется при каждом изменении руки.
				if is_instance_valid(_enemy_cards_left_label):
					# v179: ВЫЖИВАНИЕ — вместо «осталось карт» показываем ФАЗУ и число карт за ход.
					if _survival_active:
						_enemy_cards_left_label.text = LocX.t("survival_phase_label_d_d") % [_survival_phase, _survival_cards_per_turn()]   # v181: v179 обращался к несуществующему ключу
					else:
						_enemy_cards_left_label.text = LocX.t("cards_left_d") % (enemy_hand.size() + enemy_deck.size())
				# v188: рубашка руки врага кэшируется НА БОЙ, а панели рубашек живут в ПУЛЕ.
				# Раньше при каждом изменении руки ВСЕ панели освобождались и создавались заново,
				# а рубашка заново грузилась и получала мипмапы. Теперь добавляется/убирается
				# только разница; лишние панели ждут в пуле. Смена рубашки (настройки) → пересборка.
				var back_path := Global.get_card_back_image_path()
				if back_path != _enemy_card_back_path:
					_enemy_card_back_path = back_path
					_enemy_card_back_texture = null
					if not back_path.is_empty() and ResourceLoader.exists(back_path):
						_enemy_card_back_texture = CardDatabase.texture_with_mipmaps(load(back_path) as Texture2D)
					for child in enemy_hand_box.get_children():
						enemy_hand_box.remove_child(child)
						child.free()
					for pooled_panel in _enemy_hand_panel_pool:
						if is_instance_valid(pooled_panel):
							pooled_panel.free()
					_enemy_hand_panel_pool.clear()
				var needed := enemy_hand.size()
				var present := enemy_hand_box.get_child_count()
				while present > needed:
					present -= 1
					var extra_panel := enemy_hand_box.get_child(enemy_hand_box.get_child_count() - 1) as Panel
					enemy_hand_box.remove_child(extra_panel)
					_enemy_hand_panel_pool.append(extra_panel)
				while present < needed:
					var card_back: Panel = null
					if _enemy_hand_panel_pool.is_empty():
						card_back = Panel.new(); card_back.custom_minimum_size = Vector2(45, 65)
						card_back.mouse_filter = Control.MOUSE_FILTER_IGNORE 
						var style: StyleBox = Global.make_metallic_stylebox(Color(0.035, 0.040, 0.050), Color(0.82, 0.86, 0.92), 1, 4, 3)
						card_back.add_theme_stylebox_override("panel", style)
						if _enemy_card_back_texture != null:
							var back_texture := TextureRect.new()
							# v148: рубашка в руке врага показывается в 45x65 — мипмапы крупной
							# картинки (паттерн v146) убирают «рябь» при уменьшении (отзыв №3).
							back_texture.texture = _enemy_card_back_texture
							back_texture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
							back_texture.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
							back_texture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
							back_texture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
							back_texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
							card_back.add_child(back_texture)
					else:
						card_back = _enemy_hand_panel_pool.pop_back()
					enemy_hand_box.add_child(card_back)
					present += 1

# ========== ХОД ИГРОКА ==========

# --- v29: перки, срабатывающие каждый ход (WET) -----------------------------
# v32: MILF/TEEN/CURVY/PETITE — скрытые параметры без боевых эффектов.
func _apply_per_turn_perks(slots: Array[Slot], _side_name: String) -> void:
				for slot in slots:
						if not is_instance_valid(slot) or not is_instance_valid(slot.current_card):
							continue
						var card: Card = slot.current_card
						if card.data == null or not card.is_on_board:
							continue
						var traits: Array = card.data.card_traits
						var changed := false
						# «Мокрая»: каждый ход бесплатный водяной щит на переднюю защиту.
						if traits.has(CardData.CardTrait.WET) and card.current_front > 0 and not card.is_water_shield_front and card.stun_turns <= 0:   # v182: в стане карта ничего не делает
							card.is_water_shield_front = true
							changed = true
							# v39: запись в лог — только когда щит реально поднят.
							if is_instance_valid(log_lbl):
								log_lbl.text = LocX.t("s_wet_raised_a_water_shield_on_the_front_defense") % Loc.get_text(card.data.title)
						if changed:
							card.update_stats()

func _apply_wet_on_play(card: Card) -> void:
				# v39: «Мокрая» срабатывает СРАЗУ, как только карта разыграна на стол —
				# водяной щит на передней защите поднимается в момент розыгрыша,
				# а не только в начале следующего хода.
				if not is_instance_valid(card) or card.data == null or not card.is_on_board:
						return
				if not card.data.card_traits.has(CardData.CardTrait.WET):
						return
				if card.current_front <= 0 or card.is_water_shield_front:
						return
				card.is_water_shield_front = true
				card.update_stats()
				if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("s_mokraya_srazu_podnyala_vodyanoy_schit_na_peredney_zaschite") % Loc.get_text(card.data.title)

func _start_player_turn() -> void:
				if _battle_over: return
				_reset_overheal_for_new_round()
				if is_instance_valid(defense_menu): _cancel_pending_placement()
				_deselect_card()
				_clear_zone_action(); _cancel_multi_def()

				await _reassign_auto_targets()
				_check_stan_validity()
				_kill_bonus_recover_stuns()   # v181: стан карт игрока (метка «стан») спадает
				_sweep_dead_cards()   # v187: то же — в начале хода игрока

				for p_slot in player_slots:
						if p_slot.current_card and p_slot.current_card.stun_cooldown > 0:
							p_slot.current_card.stun_cooldown -= 1

				if is_instance_valid(end_turn_btn): end_turn_btn.disabled = false
				turn += 1
				# v109: ОТРИЦАТЕЛЬНОЕ ЗДОРОВЬЕ (дамагер): карты, ушедшие в минус в
				# ПРОШЛОМ ходу, гибнут, если их так и не вылечили; вылеченным — снять метку.
				for p_slot_value in player_slots:
								var negative_slot: Slot = p_slot_value
								var negative_card: Card = null
								if is_instance_valid(negative_slot):
												negative_card = negative_slot.current_card
								if negative_card == null or not negative_card.has_meta("casino_negative_hp"):
												continue
								var negative_turn := int(negative_card.get_meta("casino_negative_hp_turn", turn))
								if negative_turn >= turn - 1:
												continue
								negative_card.remove_meta("casino_negative_hp")
								if _is_card_dead(negative_card):
												_kill_player_card(negative_card, negative_slot)
								else:
												negative_card.set_status("", Color.WHITE)
				# v85: призывы казино «на один ход» (подкрепление) исчезают в начале
				# нового хода игрока — они отыграли свой ход и приняли удары врагов.
				_expire_casino_summons()
				# v117/v119: заряды призывателя на ход + «ожидания призыва» (сам призыв —
				# в КОНЦЕ хода, см. _casino_idle_summons_process из _do_end_turn).
				_casino_auto_summons_process()

				# v84: казино — осложнение «меньше энергии» снижает энергию хода.
				player_energy = maxi(1, Global.energy_bar_config.cells.size() + _casino_int_modifier("energy_bonus") + _casino_int_modifier("energy_extra_once") - _casino_int_modifier("energy_penalty"))
				turn_lbl.text = LocX.t("battle_turn") + str(turn)
				log_lbl.text = LocX.t("battle_log_start")
				# v29: перки начала хода игрока («Мокрая»). v39: вызов РАСКОММЕНТИРОВАН —
				# перк работает каждый ход (и сразу при розыгрыше — см. _apply_wet_on_play).
				_apply_per_turn_perks(player_slots, LocX.t("karta_igroka"))

				# v110: КАЖДЫЙ ХОД КАРТЫ УСИЛИВАЮТСЯ (забег): карты на столе прибавляют
				# +1 к атаке на остаток боя; рост виден значком «РОСТ +N» на карте.
				if Global.casino_battle_active and str(Global.casino_battle_meta.get("kind", "")) == "run":
						for growth_slot in player_slots:
								if not is_instance_valid(growth_slot) or not is_instance_valid(growth_slot.current_card):
										continue
								var growth_card: Card = growth_slot.current_card
								if growth_card.is_enemy_card or growth_card.has_meta("casino_summon"):
										continue
								growth_card.current_attack += 1
								var grown_times := int(growth_card.get_meta("casino_turn_growth", 0)) + 1
								growth_card.set_meta("casino_turn_growth", grown_times)
								growth_card.update_stats()
						# v110: значки «РОСТ» обновляются сразу в начале хода игрока.
						_refresh_all_card_status_chips()

				for e_slot in enemy_slots:
						if e_slot.current_card and e_slot.current_card.data.card_traits.has(CardData.CardTrait.RAMPING_DAMAGE):
							e_slot.current_card.current_attack += roundi(_combat_value("ramping_damage_per_turn", 2.0))
							e_slot.current_card.update_stats()

				# v84: казино — осложнение «меньше рука» уменьшает размер руки.
				# v179: размер руки — по режиму. Забег/казино: прежняя формула (8 + бонусы).
				# Кампания: как раньше, 8. Обычный бой и ВЫЖИВАНИЕ: рука из Global
				# (STANDARD_BATTLE/SURVIVAL_BATTLE «hand_size» = 6).
				var hand_target := maxi(3, 8 + _casino_int_modifier("hand_bonus") + _casino_int_modifier("hand_extra_once") - _casino_int_modifier("hand_penalty"))
				if not Global.casino_battle_active and not _is_mission_battle():
						var hand_mode_params: Dictionary = Global.SURVIVAL_BATTLE if _survival_active else Global.STANDARD_BATTLE
						hand_target = maxi(1, int(hand_mode_params.get("hand_size", 6)))
				await _draw_to_hand(hand_target)
				# v179: ВЫЖИВАНИЕ — счётчик прожитых ходов (для награды) = номер хода игрока.
				if _survival_active:
					_survival_turns_survived = turn
					_survival_turn_snapshot = _survival_capture_snapshot()   # v181: страховка для продолжения
					_update_enemy_hand_ui()
				_refresh_ui()
				_update_lines_and_auras() 

# v133: число НАСТОЯЩИХ карт в руке (без полупрозрачных «ожиданий призыва»).
func _real_hand_count() -> int:
				var real_count := 0
				for hand_card_value in hand.cards:
					if not hand_card_value.has_meta("casino_summon_ghost"):
						real_count += 1
				return real_count

# v98: АНТИЛАГ — карты выдаются В РАЗНЫХ КАДРАХ (пауза один кадр между
# картами). Раньше весь набор (до 8 карт) строился В ОДНОМ кадре: каждая
# карта — дубликат CardData плюс полный визуал, поэтому кадр раздачи
# «лагал, когда берешь карту». Раздача теперь размазана на несколько кадров.
func _draw_to_hand(target: int) -> void:
				if _draw_in_progress:
					return
				_draw_in_progress = true
				# v133: «ожидания призыва» в руке НЕ считаются картами руки — раздача
				# полностью наберёт target НАСТОЯЩИХ карт.
				while _real_hand_count() < target:
						if player_deck.is_empty(): break
						var data: CardData = player_deck.pop_back()
						var c := Card.new()
						# v57: копия по UID (список копий в пикере) идёт в бой СВОИМ
						# уровнем; meta battle_copy_uid отправляет боевой опыт именно ей.
						var battle_level: int = Global.get_deck_card_battle_level(data)
						c.setup(data, false, false, false, battle_level)
						# v133: плоские модификаторы забега — на карту (после балансировки).
						var flat_mods_value: Variant = data.get_meta("casino_run_flat_mods", {})
						if flat_mods_value is Dictionary and not (flat_mods_value as Dictionary).is_empty():
							c.set_casino_run_flat_mods(flat_mods_value)
						var battle_copy_uid: int = Global.get_deck_card_copy_uid(data)
						if battle_copy_uid > 0:
							c.set_meta("battle_copy_uid", battle_copy_uid)
						c.set_meta("battle_rmb_click_mode", true)   # v137: мышь2 — клик-переключение
						c.can_drag = true
						c.preview_show.connect(_show_preview)
						c.preview_hide.connect(_hide_preview)
						c.pressed.connect(_on_card_single_click)
						c.double_clicked.connect(_on_card_double_click) 
						c.drag_started.connect(_on_card_drag_started)
						c.drag_ended.connect(_on_card_drag_ended)
						c.heal_dropped_on_me.connect(_on_heal_dropped) 
						hand.add_card(c)
						AudioManager.play_sfx("card_draw", -3.0)
						await get_tree().process_frame
				_draw_in_progress = false

# ========== КЛИКИ ==========

func _on_card_single_click(card: Card) -> void:
				if _busy or _battle_over:
						return
				# v145: клик ПО КАРТЕ тоже закрывает окно информации (панель не висит поверх боя).
				if is_instance_valid(preview_bg) and preview_bg.visible:
					_hide_preview()

				if _stun_targeting:
					# v131: СТАН — выбор карты врага (как выбор защиты для щита).
					if is_instance_valid(card) and card.is_on_board and card.is_enemy_card:
						_apply_player_stun(card)
					else:
						_cancel_stun_targeting()
					return

				if _cleanse_targeting:
					# v166: ОЧИСТКА — выбор ЗАГРЯЗНЁННОЙ зоны защиты (своей или вражеской).
					if is_instance_valid(card) and card.is_on_board:
						var cleanse_zone := card._get_def_zone_at(card.get_local_mouse_position(), false)
						if cleanse_zone == "":
							if is_instance_valid(log_lbl):
								log_lbl.text = LocX.t("cleanse_ability_pick_zone")
							return
						var cleanse_zone_dirty := false
						match cleanse_zone:
							"top":
								cleanse_zone_dirty = card.is_dirty_top
							"front":
								cleanse_zone_dirty = card.is_dirty_front
							"back":
								cleanse_zone_dirty = card.is_dirty_back
						if not cleanse_zone_dirty:
							if is_instance_valid(log_lbl):
								log_lbl.text = LocX.t("cleanse_ability_not_dirty")
							return
						_apply_zone_cleanse(card, cleanse_zone)
					else:
						_cancel_cleanse_targeting()
					return

				if _slap_targeting:
					# v187: ШЛЕПОК — выбор СВОЕЙ карты на столе (как стан — выбор врага).
					if is_instance_valid(card) and card.is_on_board and not card.is_enemy_card:
						_apply_player_slap(card)
					else:
						_cancel_slap_targeting()
					return

				if _water_shield_targeting:
						if card.is_on_board and not card.is_enemy_card:
							var water_zone := card._get_def_zone_at(card.get_local_mouse_position(), false)
							if water_zone in ["front", "back"]:
								_apply_water_shield(card, water_zone)
							else:
								if is_instance_valid(log_lbl):
									log_lbl.text = LocX.t("click_directly_on_the_highlighted_front_or_back_defense")
							return
						else:
							# Clicking a card in hand must remain an ordinary hand interaction;
							# the temporary targeting mode is cancelled instead of swallowing it.
							_cancel_water_shield_targeting()

				if is_instance_valid(pending_multi_def_card):
						if card == pending_multi_def_card:
							var multi_zone := card._get_def_zone_at(card.get_local_mouse_position(), false)
							if multi_zone == "":
								log_lbl.text = LocX.t("click_directly_on_a_free_defense_of_the_selected_card")
								return
							var multi_zone_available := false
							match multi_zone:
								"top":
									multi_zone_available = card.current_top > 0 and not card.is_dirty_top and not card.connections.has("top") and card.stun_turns <= 0
								"front":
									multi_zone_available = card.current_front > 0 and not card.is_dirty_front and not card.connections.has("front") and card.stun_turns <= 0
								"back":
									multi_zone_available = card.current_back > 0 and not card.is_dirty_back and not card.connections.has("back") and card.stun_turns <= 0
							if not multi_zone_available:
								log_lbl.text = LocX.t("this_defense_is_currently_unavailable_for_linking")
								return
							if pending_multi_def_target == null:
								pending_multi_def_zone = multi_zone
								log_lbl.text = LocX.t("now_click_the_enemy_card_body_to_create_the_link")
							else:
								_execute_multi_def(pending_multi_def_card, pending_multi_def_target, multi_zone)
							return
						if card.is_enemy_card:
							if pending_multi_def_zone == "" and pending_multi_def_target == null:
								log_lbl.text = LocX.t("first_click_directly_on_your_own_card_s_defense")
							else:
								_show_multi_def_menu(pending_multi_def_card, card)
							return
						_cancel_multi_def()
						log_lbl.text = LocX.t("action_canceled")
						return

				if card.get_parent() == defense_menu:
						return

				# Режим выбора цели после нажатия непосредственно на защиту своей карты.
				if is_instance_valid(heal_source_card) and active_defense_zone != "":
						var source: Card = heal_source_card
						if source == card:
							var source_clicked_zone := card._get_def_zone_at(card.get_local_mouse_position(), false)
							if source_clicked_zone != "" and source_clicked_zone != active_defense_zone:
								if _cancel_direct_zone_effect(card, source_clicked_zone):
									return
								var clicked_value := card.current_top if source_clicked_zone == "top" else (card.current_front if source_clicked_zone == "front" else card.current_back)
								if clicked_value <= 0:
									log_lbl.text = LocX.t("this_defense_is_exhausted_and_cannot_be_selected")
									return
								_begin_zone_action(card, source_clicked_zone)
							else:
								_clear_zone_action()
								log_lbl.text = LocX.t("battle_log_heal_cancel")
							return
						if not card.is_on_board:
							return

						if card.is_enemy_card:
							var zone := active_defense_zone
							_clear_heal_target_preview()
							if zone == "top" and source.is_dirty_top and source.connections.is_empty():
								# Верхний вампиризм: грязная верхняя защита игрока
								# восстанавливается за счёт чистой верхней защиты противника.
								if card.current_attack <= 0 or card.current_top <= 0 or card.is_dirty_top or card.connections.has("top") or card.is_healing_top_locked or card.is_zone_being_healed("top") or not source._zone_can_be_healed("top") or _has_active_flank(source):
									log_lbl.text = LocX.t("top_vampirism_requires_a_clean_and_free_top_defense_of_the_enemy")
									return
								_create_heal(card, source, "top", true)
							elif zone == "top" and (card._is_global_mouse_over_flank_anchor() or card._is_global_mouse_over_enemy_hp()) and (source.data.card_traits.has(CardData.CardTrait.HEAL_AS_FLANK)):
								_create_flank_attack(source, card)
							else:
								var zone_is_dirty := false
								if zone == "front":
									zone_is_dirty = source.is_dirty_front
								elif zone == "back":
									zone_is_dirty = source.is_dirty_back
								if zone_is_dirty:
									log_lbl.text = LocX.t("a_dirty_defense_cannot_be_used_for_linking_choose_an_allied_card")
									return
								var old_slot := source.get_parent() as Slot
								await _perform_block(source, card, zone, old_slot)
							_clear_zone_action()
							_deselect_card()
							return

						# Союзник. Если выбрана загрязнённая верхняя защита, клик по
						# союзнику запускает взаимный верхний вампиризм: лечатся обе карты.
						if active_defense_zone == "top" and source.is_dirty_top and source.connections.is_empty():
							var can_mutual_top_vamp := card.current_attack > 0 and card.current_top > 0 and not card.is_dirty_top and not card.connections.has("top") and not card.is_healing_top_locked and not card.is_zone_being_healed("top") and card._zone_can_be_healed("top") and source._zone_can_be_healed("top") and not _has_active_flank(source)
							if not can_mutual_top_vamp:
								log_lbl.text = LocX.t("mutual_top_vampirism_requires_the_ally_s_clean_and_free_top_defe")
								return
							_create_heal(card, source, "top", true)
							_clear_zone_action()
							_deselect_card()
							return

						# Обычное лечение союзника: нажатие по корпусу показывает доступные зоны,
						# нажатие непосредственно по защите сразу устанавливает лечение.
						if active_defense_zone == "top":
							if source.is_dirty_top or source.current_top <= 0 or source.connections.has("top"):
								log_lbl.text = LocX.t("top_vampirism_applies_to_an_enemy_with_a_clean_top_defense")
								return
							var team_player := source.data.card_traits.has(CardData.CardTrait.TEAM_PLAYER)
							var source_top_free := source.current_top > 0 and not source.is_dirty_top and not source.connections.has("top") and not source.is_healing_top_locked
							if source.current_attack <= 0 or (not source.connections.is_empty() and not team_player) or (team_player and not source_top_free) or _has_active_heal(source) or _has_active_flank(source):
								log_lbl.text = LocX.t("this_card_cannot_be_a_source_of_regular_healing")
								return
							var clicked_zone := card._get_def_zone_at(card.get_local_mouse_position(), false)
							var reciprocal_non_top := _has_reciprocal_non_top_heal(source, card)
							if reciprocal_non_top and clicked_zone == "top":
								log_lbl.text = LocX.t("mutual_healing_only_allows_picking_front_or_back_defenses")
								return
							if clicked_zone != "" and card._zone_can_be_healed(clicked_zone, team_player):
								_create_heal(source, card, clicked_zone, false)
								_clear_zone_action()
								_deselect_card()
							else:
								_clear_heal_target_preview()
								heal_target_card = card
								_set_heal_target_preview(card, team_player)
								var available_zones: Array = card.get_meta("battle_heal_target_zones", [])
								if available_zones.is_empty():
									log_lbl.text = LocX.t("this_card_has_no_defenses_available_for_healing")
								else:
									log_lbl.text = LocX.t("pick_one_of_the_defenses_with_a_green_number")
							return
						else:
							if not source._zone_can_be_healed(active_defense_zone):
								log_lbl.text = LocX.t("this_defense_is_currently_unavailable_for_vampirism")
								return
							_create_heal(card, source, active_defense_zone, true)
							_clear_zone_action()
							_deselect_card()
							return

				# Клик по защите своей карты начинает действие сразу, без меню и кнопок.
				if card.is_on_board and not card.is_enemy_card and card.data.defense <= 0:
						var clicked_source_zone := card._get_def_zone_at(card.get_local_mouse_position(), false)
						if clicked_source_zone != "":
							if _cancel_direct_zone_effect(card, clicked_source_zone):
								return
							var clicked_value := card.current_top if clicked_source_zone == "top" else (card.current_front if clicked_source_zone == "front" else card.current_back)
							if clicked_value <= 0:
								log_lbl.text = LocX.t("this_defense_is_exhausted_and_cannot_be_selected")
								return
							_begin_zone_action(card, clicked_source_zone)
							return

				if selected_card == card:
						_deselect_card()
						return
				_deselect_card()

				if not card.is_on_board:
						if player_energy >= card.data.cost:
							var order = [4, 3, 5, 2, 6, 1, 7, 0, 8]
							var empty_slot = null
							for i in order:
								if player_slots[i].current_card == null:
									empty_slot = player_slots[i]
									break
							if empty_slot:
								player_energy -= card.data.cost
								_refresh_ui()
								var placement_start := card.global_position
								hand.detach_card(card)
								card.played_turn = turn
								_busy = true
								await _fly_card_to_slot(card, empty_slot, placement_start, false)
								_busy = false
								_on_card_placed(card, empty_slot)
								# v129: выложили ПРИЗЫВАТЕЛЯ — отсчёт призыва стартует СЕЙЧАС:
								# слабейшая версия отряда приходит сразу же (первый ход —
								# часть призыва), см. _casino_auto_summons_process.
								_casino_auto_summons_process()
						return

				if card.data.defense > 0:
						return
				selected_card = card
				card.scale = Vector2(1.1, 1.1)
				_show_ability_ui(card)


func _cancel_direct_zone_effect(card: Card, zone: String) -> bool:
				if not is_instance_valid(card):
						return false
				if card.connections.has(zone):
						_cancel_specific_connection(card, zone)
						return true
				if zone == "top":
						var cancelled := false
						# v145: МУЛЬТИЛЕЧЕНИЕ (отзыв №7): клик по верхней зоне хилера С активным лечением
						# отменял ВСЕ связи (strict-проверка «хоть одна») — вторую цель было не выбрать.
						# Теперь отмена — только когда слоты лечения ИСЧЕРПАНЫ (счёт мультилечения 1+N),
						# иначе клик продолжает выбор цели.
						if _has_active_heal(card) or card.is_healing_top_locked:
							for i in range(heal_connections.size() - 1, -1, -1):
								var connection: Dictionary = heal_connections[i]
								if connection.get("source") != card and connection.get("target") != card:
									continue
								heal_connections.remove_at(i)
								var heal_source: Card = connection.get("source") as Card
								var heal_target: Card = connection.get("target") as Card
								if is_instance_valid(heal_source):
									heal_source.is_healing_top_locked = false
									heal_source.update_stats()
								if is_instance_valid(heal_target):
									heal_target.update_stats()
							cancelled = true
							_refresh_tongue_icons()
						if _has_active_flank(card):
							_remove_flank_connections_for_card(card)
							cancelled = true
						if cancelled:
							card.update_stats()
							_update_lines_and_auras()
							log_lbl.text = LocX.t("healing_link_or_flank_attack_canceled")
							return true
				return false

func _on_card_double_click(card: Card) -> void:
				if _busy or _battle_over: return
				if pending_multi_def_card != null: return
				if card.get_parent() == defense_menu: return 
				if card.is_on_board and card.played_turn == turn:
						_return_card_to_hand(card)

func _deselect_card() -> void:
				_clear_heal_target_preview()
				if selected_card:
						for zone in ["top", "front", "back"]:
							selected_card.set_def_hover_highlight(zone, false)
						selected_card.scale = Vector2.ONE
						selected_card = null
				if is_instance_valid(ability_menu):
						ability_menu.queue_free()
						ability_menu = null
				_update_global_stan_button()
				_refresh_combat_forecast()


func _show_ability_ui(_card: Card) -> void:
				# No defense-action controls are created. The selected defense is chosen
				# directly on the card; only the existing combat forecast and stun control remain.
				if is_instance_valid(ability_menu):
						ability_menu.queue_free()
						ability_menu = null
				_refresh_combat_forecast()
				_update_global_stan_button()

func _begin_zone_action(source: Card, zone: String) -> void:
				if not is_instance_valid(source) or _busy or _battle_over:
						return
				if zone not in ["top", "front", "back"]:
						return
				_clear_zone_action()
				_deselect_card()
				heal_source_card = source
				heal_target_card = null
				active_defense_zone = zone
				# Выбранная исходная защита остаётся визуально отмеченной до выбора цели.
				source.set_def_hover_highlight(zone, true)
				match zone:
						"top":
							if source.is_dirty_top:
								log_lbl.text = LocX.t("choose_an_enemy_with_a_clean_top_defense_for_vampirism")
							elif source.data.card_traits.has(CardData.CardTrait.HEAL_AS_FLANK):
								log_lbl.text = LocX.t("choose_an_enemy_click_the_body_for_a_link_or_the_flank_point_for")
							else:
								log_lbl.text = LocX.t("choose_an_enemy_for_a_link_or_an_allied_card_for_healing")
						"front", "back":
							log_lbl.text = LocX.t("choose_an_enemy_for_a_link_or_an_allied_card_for_vampirism")

func _set_heal_target_preview(card: Card, allow_connected: bool = false) -> void:
				if not is_instance_valid(card):
						return
				var zones: Array[String] = []
				for zone in ["top", "front", "back"]:
						if card._zone_can_be_healed(zone, allow_connected):
							zones.append(zone)
				card.set_meta("battle_heal_target_zones", zones)
				card._target_hover_zone = ""
				for zone in zones:
						card.set_def_highlight(zone, false)

func _clear_heal_target_preview() -> void:
				if is_instance_valid(heal_target_card):
						var target := heal_target_card
						var zones: Array = target.get_meta("battle_heal_target_zones", []) if target.has_meta("battle_heal_target_zones") else []
						if target._target_hover_zone != "":
							target.set_def_hover_highlight(target._target_hover_zone, false)
						target.remove_meta("battle_heal_target_zones")
						target._target_hover_zone = ""
						for zone in zones:
							target.set_def_highlight(zone, false)
				heal_target_card = null

func _clear_zone_action() -> void:
				_clear_heal_target_preview()
				if is_instance_valid(heal_source_card) and active_defense_zone != "":
						heal_source_card.set_def_hover_highlight(active_defense_zone, false)
				heal_source_card = null
				active_defense_zone = ""

func _cancel_specific_connection(card: Card, zone: String) -> void:
				# v94: ПРОВОКАЦИЯ — авто-связь этой карты можно отменить вручную.
				if bool(card.auto_locked.get(zone, false)) and not _casino_card_perk(card, "provocation"):
						log_lbl.text = LocX.t("an_automatic_link_cannot_be_canceled_manually")
						return
				if card.connections.has(zone):
						card.connections.erase(zone)
						card.auto_locked.erase(zone)
						card.update_defense_label()
				_deselect_card()
				_check_stan_validity()
				_update_lines_and_auras()




func _restore_block_source(source: Card, old_slot: Slot) -> void:
				if not is_instance_valid(source):
						return
				_restore_card_tint(source)
				source.is_dragging = false
				source.mouse_filter = Control.MOUSE_FILTER_STOP
				if old_slot and old_slot.current_card == null:
						_move_card_to_slot(source, old_slot)
				elif not source.is_on_board:
						if source.get_parent(): source.get_parent().remove_child(source)
						hand.add_card(source)
				elif source.get_parent() == null:
						if old_slot:
							_move_card_to_slot(source, old_slot)
						else:
							hand.add_card(source)
				_refresh_teams_on_table()

func _perform_block(source: Card, target: Card, def_type: String, old_slot: Slot = null, start_global_override: Vector2 = Vector2.INF, is_from_hand: bool = false) -> void:
				if _busy or _battle_over or not is_instance_valid(source) or not is_instance_valid(target):
						return
				var can := false
				match def_type:
						"top": can = source.current_top > 0 and not source.is_dirty_top
						"front": can = source.current_front > 0 and not source.is_dirty_front
						"back": can = source.current_back > 0 and not source.is_dirty_back
				if not can:
						log_lbl.text = LocX.t("this_defense_is_not_available_for_a_link")
						_restore_block_source(source, old_slot)
						return
				var target_slot := target.get_parent() as Slot
				if target_slot == null or not target_slot.is_enemy_slot:
						_restore_block_source(source, old_slot)
						return
				var target_idx := enemy_slots.find(target_slot)
				if target_idx < 0:
						_restore_block_source(source, old_slot)
						return
				if _has_auto_connection_to_enemy(source, target_idx):
						log_lbl.text = LocX.t("an_automatic_link_cannot_be_replaced_by_another_defense")
						_restore_block_source(source, old_slot)
						return

				# Разные защитные зоны мультизащиты могут связываться с разными врагами.

				# Проверяем количество связей, не удаляя уже созданные. Это позволяет
				# направить несколько защитных зон на одного мультиатакующего противника.
				var replacing_same_target := _can_replace_manual_connection_to_enemy(source, target_idx)
				if source.connections.size() >= _max_conns(source) and not replacing_same_target:
						log_lbl.text = LocX.t("this_card_has_no_free_defenses_left")
						_restore_block_source(source, old_slot)
						return
				if source.connections.has(def_type):
						log_lbl.text = LocX.t("this_defense_is_already_in_use")
						_restore_block_source(source, old_slot)
						return
				if not _apply_manual_connection(source, target_idx, def_type, false):
						log_lbl.text = LocX.t("cannot_create_a_link_no_valid_defense_rearrangement_available")
						_restore_block_source(source, old_slot)
						return
				# Если игрок вручную переводит уже стоящую карту в защиту, её активное
				# лечение/вампиризм прекращается. Автоматические боевые перемещения сюда
				# не попадают.
				if is_from_hand and not source.is_on_board:
						var occupied_player_slots := 0
						for player_slot in player_slots:
							if player_slot.current_card != null:
								occupied_player_slots += 1
						if occupied_player_slots >= player_slots.size():
							log_lbl.text = LocX.t("no_free_slot_on_the_field_for_this_card")
							_restore_block_source(source, old_slot)
							return
				if source.is_on_board and not is_from_hand:
						_cancel_heals_for_source(source)
						_remove_flank_connections_for_card(source)
				source.update_defense_label()

				var start_global := start_global_override if start_global_override != Vector2.INF else source.global_position
				if start_global == Vector2.ZERO:
						start_global = get_global_mouse_position()
				if is_from_hand:
						player_energy -= source.data.cost
						_refresh_ui()
						source.played_turn = turn
				var had_connections := source.connections.size() > 0
				if had_connections:
						await _execute_multi_def(source, target, def_type, old_slot, is_from_hand)
				else:
						if not _apply_manual_connection(source, target_idx, def_type, true):
							log_lbl.text = LocX.t("failed_to_apply_the_link")
							_restore_block_source(source, old_slot)
							return
						if source.get_parent():
							if source.get_parent() is Hand:
								(source.get_parent() as Hand).detach_card(source)
							elif source.get_parent() is Slot:
								(source.get_parent() as Slot).current_card = null
								source.get_parent().remove_child(source)
							else:
								source.get_parent().remove_child(source)
						if source.get_parent() == null:
							add_child(source)
						source.top_level = true
						source.z_as_relative = false
						source.z_index = 1000
						source.global_position = start_global
						source.visible = true
						_restore_card_tint(source)
						source.update_defense_label()
						_award_block_experience(source, def_type)
						source.mouse_filter = Control.MOUSE_FILTER_STOP
						# Один общий планировщик размещает карту под целью либо рядом с уже
						# связанными защитниками; все перестановки проходят одной анимацией.
						await _cluster_player_defenders_for_enemy(target_idx, source)
				_refresh_teams_on_table()
				_check_stan_validity()
				_update_lines_and_auras()
				_update_global_stan_button()

func _award_block_experience(card: Card, new_defense: String) -> void:
				if not is_instance_valid(card):
						return
				card.gain_action_experience("block")
				match new_defense:
						"top": card.gain_action_experience("block_top")
						"front": card.gain_action_experience("block_front")
						"back": card.gain_action_experience("block_back")

				# Combo rewards are given only when the corresponding connection count is reached.
				if card.connections.size() == 2:
						card.gain_action_experience("block_combo_2")
						if card.connections.has("top") and card.connections.has("front"):
							card.gain_action_experience("block_combo_top_front")
						elif card.connections.has("top") and card.connections.has("back"):
							card.gain_action_experience("block_combo_top_back")
						elif card.connections.has("front") and card.connections.has("back"):
							card.gain_action_experience("block_combo_front_back")
				elif card.connections.size() >= 3:
						card.gain_action_experience("block_combo_3")
						card.gain_action_experience("block_combo_all_three")
				if not card.received_play_experience:
						card.received_play_experience = true
						card.gain_action_experience("played")

func _try_block_via_zone(source: Card, target: Card, def_type: String) -> void:
				var old_slot = source.get_parent() if source.get_parent() is Slot else null
				await _perform_block(source, target, def_type, old_slot)

func _create_heal(heal_src: Card, heal_tgt: Card, zone: String, is_reverse: bool = false) -> void:
				if _busy or _battle_over: return

				if is_reverse:
						if heal_src.current_attack <= 0:
							log_lbl.text = LocX.t("the_healer_card_has_no_attack_to_heal_with"); return
						if heal_src.current_top <= 0 or heal_src.is_dirty_top or heal_src.connections.has("top") or heal_src.is_zone_being_healed("top"):
							log_lbl.text = LocX.t("vampirism_requires_the_target_s_free_and_clean_top_defense"); return
						if zone == "top" and (not heal_tgt.is_dirty_top or not heal_tgt.connections.is_empty() or _has_active_flank(heal_tgt)):
							log_lbl.text = LocX.t("top_vampirism_requires_the_dirty_top_defense_of_an_unlinked_card"); return
						if heal_src.is_healing_top_locked:
							log_lbl.text = LocX.t("the_healer_s_top_defense_is_already_taken_by_healing"); return
						if not heal_tgt._zone_can_be_healed(zone):
							log_lbl.text = LocX.t("this_zone_is_not_available_for_healing"); return

						for i in range(heal_connections.size() - 1, -1, -1):
							var c = heal_connections[i]
							if c.get("is_reverse", false) and c["target"] == heal_tgt:
								var old_src = c["source"]
								var old_tgt = c["target"]
								heal_connections.remove_at(i)
								if is_instance_valid(old_src):
									old_src.is_healing_top_locked = false
									old_src.update_stats()
								if is_instance_valid(old_tgt):
									old_tgt.update_stats()

						_clear_source_heals(heal_src)

						heal_connections.append({"source": heal_src, "target": heal_tgt, "type": zone, "is_reverse": true})
						heal_src.is_healing_top_locked = true

						heal_src.play_card_sfx("connection", "connection")
						heal_tgt.play_card_sfx("connection", "connection")
						heal_src.update_stats()
						heal_tgt.update_stats()
						_refresh_tongue_icons()
						_update_lines_and_auras()
				else:
						if heal_src.current_attack <= 0:
							log_lbl.text = LocX.t("the_healer_card_has_no_attack_to_heal_with"); return
						if _has_reciprocal_non_top_heal(heal_src, heal_tgt) and zone == "top":
							log_lbl.text = LocX.t("mutual_healing_can_only_restore_front_or_back_defenses"); return
						var team_player := heal_src.data.card_traits.has(CardData.CardTrait.TEAM_PLAYER)
						var source_top_free := heal_src.current_top > 0 and not heal_src.is_dirty_top and not heal_src.connections.has("top") and not heal_src.is_healing_top_locked
						if (not heal_src.connections.is_empty() and not team_player) or (team_player and not source_top_free) or _has_active_flank(heal_src):
							log_lbl.text = LocX.t("a_linked_card_cannot_be_a_source_of_regular_healing_without_the"); return
						if heal_tgt.is_overhealed:
							log_lbl.text = LocX.t("battle_log_overhealed"); return

						if not heal_tgt._zone_can_be_healed(zone, team_player):
							log_lbl.text = LocX.t("this_zone_is_not_available_for_healing"); return

						# v94: МУЛЬТИЛЕЧЕНИЕ — вторая связь лечения сохраняется,
						# прежние не стираются (третья и дальше заменяют старейшую).
						if not _casino_card_perk(heal_src, "multiheal"):   # v137: каждое применение добавляет ещё одну связь (+1)
							_clear_source_heals(heal_src)

						heal_connections.append({"source": heal_src, "target": heal_tgt, "type": zone})
						heal_src.play_card_sfx("connection", "connection")
						heal_tgt.play_card_sfx("connection", "connection")
						heal_src.update_stats()
						heal_tgt.update_stats()
						_refresh_tongue_icons()
						_update_lines_and_auras()

func _on_heal_dropped(source: Card, target: Card, def_type: String = "") -> void:
				_clear_zone_action()
				_deselect_card()

				if target.is_enemy_card:
						_create_flank_attack(source, target)
						return

				if def_type != "":
						_create_heal(source, target, def_type, false)
				else:
						_show_heal_menu(source, target)

func _on_reverse_heal(source: Card, target: Card, zone: String) -> void:
				_deselect_card()
				_create_heal(target, source, zone, true)

func _show_heal_menu(source: Card, target: Card) -> void:
				# Старое меню с тремя кнопками заменено прямым выбором защиты союзника.
				_begin_zone_action(source, "top")
				if not is_instance_valid(source) or not is_instance_valid(target):
						return
				heal_target_card = target
				_set_heal_target_preview(target, source.data.card_traits.has(CardData.CardTrait.TEAM_PLAYER))
				var available_zones: Array = target.get_meta("battle_heal_target_zones", [])
				if available_zones.is_empty():
						log_lbl.text = LocX.t("this_card_has_no_defenses_available_for_healing")
				else:
						log_lbl.text = LocX.t("click_directly_on_the_ally_s_defense_with_a_green_number")


func _on_click_catcher_input(event: InputEvent) -> void:
				if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
						_cancel_pending_placement()

func _return_card_to_hand(card: Card) -> void:
				if _busy or _battle_over: return
				if card.played_turn != turn: return
				if not card.connections.is_empty(): return
				_deselect_card()
				_remove_card_stan_button(card)
				player_energy += card.data.cost
				_refresh_ui()
				_cancel_heals_for_source(card)
				_remove_flank_connections_for_card(card)
				if card.get_parent() is Slot:
						card.get_parent().current_card = null
						card.get_parent().remove_child(card)
				card.is_on_board = false
				card.played_turn = -1
				card.received_play_experience = false
				card.connections.clear()
				card.stunned_enemies.clear()
				card.update_defense_label()
				_restore_card_tint(card)
				card.is_dragging = false
				card.remove_aura()
				card.top_level = false
				card.position = Vector2.ZERO
				card.kill_all_tweens() 
				card.scale = Vector2.ONE
				hand.add_card(card)
				_refresh_teams_on_table()
				_check_stan_validity()
				_update_lines_and_auras()

func _on_card_placed(card: Card, slot: Slot) -> void:
				card.play_card_sfx("play", "card_play")
				# v119: полупрозрачное «ожидание призыва» уступает слот настоящей карте.
				if is_instance_valid(slot):
					for ghost_child in slot.get_children():
						if ghost_child is Card and (ghost_child as Card).has_meta("casino_summon_ghost"):
							if _summon_ghosts.has(ghost_child):
								_summon_ghosts.erase(ghost_child)
							ghost_child.queue_free()

				# v29: ОДНОРАЗОВЫЕ модификаторы (усиление защит и урона) применяются
				# к карте при её установке на стол и действуют до конца этого боя.
				# v85: призывы казино — временные гости боя: не тратят одноразовые
				# модификаторы и не качают опыт настоящих карт.
				if not card.has_meta("casino_summon"):
						_apply_card_battle_modifiers(card)
				if card.played_turn == -1: card.played_turn = turn
				if not card.received_play_experience and not card.has_meta("casino_summon"):
						card.received_play_experience = true
						card.gain_action_experience("played")
				_cancel_heals_for_source(card)
				_refresh_teams_on_table()
				_update_lines_and_auras()

# ========== МУЛЬТИЗАЩИТА ==========

func _show_multi_def_menu(p_card: Card, target_enemy: Card) -> void:
				if _busy or _battle_over or not is_instance_valid(p_card) or not is_instance_valid(target_enemy):
						return
				var target_slot := target_enemy.get_parent() as Slot
				if target_slot == null or not target_slot.is_enemy_slot:
						return
				var target_idx := enemy_slots.find(target_slot)
				if _has_auto_connection_to_enemy(p_card, target_idx):
						log_lbl.text = LocX.t("an_automatic_link_cannot_be_replaced_by_another_defense")
						_cancel_multi_def()
						return
				var replacing_same_target := _can_replace_manual_connection_to_enemy(p_card, target_idx)
				if p_card.connections.size() >= _max_conns(p_card) and not replacing_same_target:
						log_lbl.text = LocX.t("this_card_has_no_free_defenses_left")
						_cancel_multi_def()
						return
				pending_multi_def_card = p_card
				pending_multi_def_target = target_enemy
				var available_defs: Array[String] = []
				if p_card.current_top > 0 and not p_card.is_dirty_top and not p_card.connections.has("top"):
						available_defs.append("top")
				if p_card.current_front > 0 and not p_card.is_dirty_front and not p_card.connections.has("front"):
						available_defs.append("front")
				if p_card.current_back > 0 and not p_card.is_dirty_back and not p_card.connections.has("back"):
						available_defs.append("back")
				if pending_multi_def_zone != "":
						var forced_zone := pending_multi_def_zone
						pending_multi_def_zone = ""
						if available_defs.has(forced_zone):
							_execute_multi_def(p_card, target_enemy, forced_zone)
						else:
							log_lbl.text = LocX.t("this_zone_is_not_available_for_linking")
							_cancel_multi_def()
						return
				if available_defs.is_empty():
						log_lbl.text = LocX.t("no_free_defense")
						_cancel_multi_def()
				elif available_defs.size() == 1:
						_execute_multi_def(p_card, target_enemy, available_defs[0])
				else:
						log_lbl.text = LocX.t("now_click_directly_on_a_free_defense_of_the_selected_card")

func _capture_slot_indices(slots: Array[Slot]) -> Dictionary:
				var result: Dictionary = {}
				for index in range(slots.size()):
						var card: Card = slots[index].current_card
						if is_instance_valid(card):
							result[card] = index
				return result

func _sync_single_link_partners_after_auto_layout(before_players: Dictionary, before_enemies: Dictionary) -> void:
				var enemy_targets: Dictionary = {}
				var player_targets: Dictionary = {}

				# First, follow automatically moved player cards with their unique enemy.
				for card_variant in before_players.keys():
						if not (card_variant is Card):
							continue
						var player_card: Card = card_variant as Card
						if not is_instance_valid(player_card) or player_card.connections.size() != 1:
							continue
						var old_player_idx := int(before_players[player_card])
						var player_slot := player_card.get_parent() as Slot
						var new_player_idx := player_slots.find(player_slot)
						if new_player_idx < 0 or new_player_idx == old_player_idx:
							continue
						var enemy_idx := int(player_card.connections.values()[0])
						if enemy_idx < 0 or enemy_idx >= enemy_slots.size():
							continue
						var blockers := _get_blockers_for(enemy_idx)
						if blockers.size() != 1 or blockers[0] != player_card:
							continue
						var enemy_card: Card = enemy_slots[enemy_idx].current_card
						if is_instance_valid(enemy_card) and enemy_idx != new_player_idx:
							enemy_targets[enemy_card] = new_player_idx

				# Then, follow automatically moved enemies with their unique player card.
				# If the same pair is already handled above, the player-side destination has
				# priority and we do not move it a second time.
				for card_variant in before_enemies.keys():
						if not (card_variant is Card):
							continue
						var enemy_card: Card = card_variant as Card
						if not is_instance_valid(enemy_card) or enemy_targets.has(enemy_card):
							continue
						var old_enemy_idx := int(before_enemies[enemy_card])
						var enemy_slot := enemy_card.get_parent() as Slot
						var new_enemy_idx := enemy_slots.find(enemy_slot)
						if new_enemy_idx < 0 or new_enemy_idx == old_enemy_idx:
							continue
						var blockers := _get_blockers_for(new_enemy_idx)
						if blockers.size() != 1:
							continue
						var player_card: Card = blockers[0]
						if not is_instance_valid(player_card) or player_card.connections.size() != 1:
							continue
						if int(player_card.connections.values()[0]) != new_enemy_idx:
							continue
						player_targets[player_card] = new_enemy_idx

				# Move the opposite-row cards only into empty or unlinked slots. The stable
				# rearrangers already swap an unlinked occupant into the moving card's old
				# slot; linked groups are deliberately left untouched to avoid breaking
				# their own layout.
				for enemy_variant in enemy_targets.keys():
						var enemy_card: Card = enemy_variant as Card
						if not is_instance_valid(enemy_card):
							continue
						var old_idx := enemy_slots.find(enemy_card.get_parent() as Slot)
						var target_idx := int(enemy_targets[enemy_card])
						if old_idx < 0 or target_idx < 0 or target_idx >= enemy_slots.size() or old_idx == target_idx:
							continue
						var occupant: Card = enemy_slots[target_idx].current_card
						if occupant != null and occupant != enemy_card and not _get_blockers_for(target_idx).is_empty():
							continue
						await _rearrange_enemy_cards([enemy_card], [target_idx], [], {}, true)

				for player_variant in player_targets.keys():
						var player_card: Card = player_variant as Card
						if not is_instance_valid(player_card):
							continue
						var old_idx := player_slots.find(player_card.get_parent() as Slot)
						var target_idx := int(player_targets[player_card])
						if old_idx < 0 or target_idx < 0 or target_idx >= player_slots.size() or old_idx == target_idx:
							continue
						var occupant: Card = player_slots[target_idx].current_card
						if occupant != null and occupant != player_card and not occupant.connections.is_empty():
							continue
						await _rearrange_player_cards([player_card], [target_idx])

func _execute_multi_def(p_card: Card, target_enemy: Card, def_type: String, start_slot: Slot = null, is_from_hand: bool = false) -> void:
				if _busy or _battle_over or not is_instance_valid(p_card) or not is_instance_valid(target_enemy):
						return
				var before_player_indices := _capture_slot_indices(player_slots)
				var before_enemy_indices := _capture_slot_indices(enemy_slots)
				if start_slot == null and p_card.get_parent() is Slot:
						start_slot = p_card.get_parent() as Slot
				var target_slot := target_enemy.get_parent() as Slot
				if target_slot == null or not target_slot.is_enemy_slot:
						_restore_card_after_multi_def(p_card, start_slot)
						return
				var target_idx := enemy_slots.find(target_slot)
				if target_idx < 0:
						_restore_card_after_multi_def(p_card, start_slot)
						return
				if _has_auto_connection_to_enemy(p_card, target_idx):
						log_lbl.text = LocX.t("an_automatic_link_cannot_be_replaced_by_another_defense")
						_restore_card_after_multi_def(p_card, start_slot)
						return
				var zone_available := false
				match def_type:
						"top": zone_available = p_card.current_top > 0 and not p_card.is_dirty_top
						"front": zone_available = p_card.current_front > 0 and not p_card.is_dirty_front
						"back": zone_available = p_card.current_back > 0 and not p_card.is_dirty_back
				if not zone_available:
						log_lbl.text = LocX.t("this_zone_is_not_available_for_linking")
						_restore_card_after_multi_def(p_card, start_slot)
						return
				if p_card.connections.has(def_type):
						log_lbl.text = LocX.t("this_defense_zone_is_already_in_use")
						_restore_card_after_multi_def(p_card, start_slot)
						return
				var replacing_same_target := _can_replace_manual_connection_to_enemy(p_card, target_idx)
				if p_card.connections.size() >= _max_conns(p_card) and not replacing_same_target:
						log_lbl.text = LocX.t("this_card_has_no_free_defenses_left")
						_restore_card_after_multi_def(p_card, start_slot)
						return
				if not _apply_manual_connection(p_card, target_idx, def_type, false):
						log_lbl.text = LocX.t("cannot_create_a_link_no_valid_defense_rearrangement_available")
						_restore_card_after_multi_def(p_card, start_slot)
						return
				if is_from_hand and not p_card.is_on_board:
						var occupied_player_slots := 0
						for player_slot in player_slots:
							if player_slot.current_card != null:
								occupied_player_slots += 1
						if occupied_player_slots >= player_slots.size():
							log_lbl.text = LocX.t("no_free_slot_on_the_field_for_this_card")
							_restore_card_after_multi_def(p_card, start_slot)
							return

				if not _apply_manual_connection(p_card, target_idx, def_type, true):
						log_lbl.text = LocX.t("failed_to_apply_the_link")
						_restore_card_after_multi_def(p_card, start_slot)
						return

				var saved_pos := p_card.global_position
				if p_card.get_parent():
						if p_card.get_parent() is Slot and (p_card.get_parent() as Slot).current_card == p_card:
							(p_card.get_parent() as Slot).current_card = null
						p_card.get_parent().remove_child(p_card)
				add_child(p_card)
				p_card.top_level = false
				p_card.z_as_relative = false
				p_card.z_index = 1000
				p_card.global_position = saved_pos
				p_card.visible = true
				_restore_card_tint(p_card)
				p_card.is_dragging = false
				if is_instance_valid(defense_menu):
						defense_menu.queue_free()
						defense_menu = null
				_cancel_multi_def()
				if is_from_hand:
						player_energy -= p_card.data.cost
						_refresh_ui()
						p_card.played_turn = turn

				_busy = true
				p_card.update_defense_label()
				_award_block_experience(p_card, def_type)
				# Если у карты есть защищённая авто-связь, её противник остаётся
				# центральным над картой даже после добавления обычных связей мультизащиты.
				var auto_priority_enemy: Card = null
				for locked_zone_variant in p_card.auto_locked.keys():
						var locked_zone := str(locked_zone_variant)
						if not bool(p_card.auto_locked.get(locked_zone, false)):
							continue
						if not p_card.connections.has(locked_zone):
							continue
						var locked_enemy_idx := int(p_card.connections[locked_zone])
						if locked_enemy_idx >= 0 and locked_enemy_idx < enemy_slots.size():
							auto_priority_enemy = enemy_slots[locked_enemy_idx].current_card
							if auto_priority_enemy != null:
								break
				var cluster_priority_enemy: Card = auto_priority_enemy if auto_priority_enemy != null else target_enemy
				var center_enemy_idx := await _cluster_enemies_for_p_card(
						p_card,
						cluster_priority_enemy,
						start_slot,
						auto_priority_enemy != null
				)
				var final_target_idx := enemy_slots.find(target_enemy.get_parent() as Slot)
				if final_target_idx < 0:
						final_target_idx = target_idx
				# Keep the multi-defense card under the center enemy (which may be an
				# already-linked multi-attacker). The selected enemy can be a side member.
				var player_anchor_enemy_idx := center_enemy_idx if center_enemy_idx >= 0 else final_target_idx
				await _cluster_player_defenders_for_enemy(player_anchor_enemy_idx, p_card)
				await _sync_single_link_partners_after_auto_layout(before_player_indices, before_enemy_indices)
				p_card.mouse_filter = Control.MOUSE_FILTER_STOP
				p_card.is_dragging = false
				_restore_card_tint(p_card)
				p_card.visible = true
				p_card.top_level = false
				p_card.z_as_relative = true
				p_card.z_index = 0
				_busy = false
				_check_stan_validity()
				_update_lines_and_auras()
				_update_global_stan_button()

func _cluster_enemies_for_p_card(p_card: Card, priority_enemy: Card, start_slot: Slot, force_priority_center: bool = false) -> int:
				var linked_enemies: Array[Card] = []
				for enemy_idx_variant in p_card.connections.values():
						var enemy_idx := int(enemy_idx_variant)
						if enemy_idx >= 0 and enemy_idx < enemy_slots.size():
							var enemy_card: Card = enemy_slots[enemy_idx].current_card
							if enemy_card and not linked_enemies.has(enemy_card):
								linked_enemies.append(enemy_card)
				if linked_enemies.is_empty():
						return -1

				var anchor_idx := player_slots.find(start_slot) if start_slot != null else -1
				if anchor_idx < 0:
						anchor_idx = enemy_slots.find(priority_enemy.get_parent() as Slot)
				if anchor_idx < 0:
						anchor_idx = int(p_card.connections.values()[0])
				anchor_idx = clampi(anchor_idx, 0, enemy_slots.size() - 1)
				var preferred_idx := _bounded_cluster_center(anchor_idx, linked_enemies.size(), enemy_slots.size())

				# Select the center from the complete link group, not from the order in
				# which links were created. Multi-attackers take precedence because their
				# own defender cluster must also be centered on them; ties use instance ID.
				var center_enemy: Card = priority_enemy if force_priority_center else linked_enemies[0]
				if not force_priority_center:
						for enemy_card in linked_enemies:
							var enemy_capacity := _trait_max_attacks(enemy_card.data)
							var center_capacity := _trait_max_attacks(center_enemy.data)
							if enemy_capacity > center_capacity or (enemy_capacity == center_capacity and enemy_card.get_instance_id() < center_enemy.get_instance_id()):
								center_enemy = enemy_card

				if linked_enemies.size() == 1:
						return enemy_slots.find(center_enemy.get_parent() as Slot)

				var ordered: Array[Card] = [center_enemy]
				var others: Array[Card] = []
				for enemy_card in linked_enemies:
						if enemy_card != center_enemy:
							others.append(enemy_card)
				others.sort_custom(func(a: Card, b: Card) -> bool:
						var sa := a.get_parent() as Slot
						var sb := b.get_parent() as Slot
						var ia := enemy_slots.find(sa) if sa else 99
						var ib := enemy_slots.find(sb) if sb else 99
						if absi(ia - preferred_idx) == absi(ib - preferred_idx):
							return a.get_instance_id() < b.get_instance_id()
						return absi(ia - preferred_idx) < absi(ib - preferred_idx)
				)
				ordered.append_array(others)
				var desired := _preferred_cluster_indices(preferred_idx, ordered.size())
				await _rearrange_enemy_cards(ordered, desired, [p_card])
				return enemy_slots.find(center_enemy.get_parent() as Slot)

func _rearrange_enemy_cards(ordered_cards: Array[Card], desired_indices: Array[int], extra_player_cards: Array = [], visual_start_positions: Dictionary = {}, skip_player_recluster: bool = false) -> void:
				# Calculate the whole new layout before moving anything. This keeps both
				# enemy slot contents and every player-to-enemy link consistent.
				var was_busy := _busy
				if not was_busy:
						_busy = true
				var old_cards: Array = []
				for slot in enemy_slots:
						old_cards.append(slot.current_card)

				var destinations: Dictionary = {}
				var reserved_destinations: Dictionary = {}
				for i in range(mini(ordered_cards.size(), desired_indices.size())):
						var card: Card = ordered_cards[i]
						if not is_instance_valid(card):
							continue
						if old_cards.find(card) < 0:
							continue
						var new_idx := clampi(desired_indices[i], 0, enemy_slots.size() - 1)
						if reserved_destinations.has(new_idx):
							continue
						destinations[card] = new_idx
						reserved_destinations[new_idx] = true

				if destinations.is_empty():
						if not was_busy:
							_busy = false
						return

				var final_cards: Array = old_cards.duplicate()
				# Free every source slot first so the destination arrangement can be solved
				# without order-dependent swaps.
				for card in destinations.keys():
						var old_idx := final_cards.find(card)
						if old_idx >= 0:
							final_cards[old_idx] = null

				for card in destinations.keys():
						var dest_idx := int(destinations[card])
						var occupant = final_cards[dest_idx]
						if occupant != null:
							var occupant_old_idx := old_cards.find(occupant)
							var best_free := -1
							var best_distance := 999999
							for candidate in range(enemy_slots.size()):
								if reserved_destinations.has(candidate) or final_cards[candidate] != null:
									continue
								var distance := absi(candidate - maxi(0, occupant_old_idx))
								if distance < best_distance:
									best_distance = distance
									best_free = candidate
							if best_free < 0:
								push_warning("Не удалось найти свободную ячейку для перестановки противника")
								if not was_busy:
									_busy = false
								return
							final_cards[best_free] = occupant
						final_cards[dest_idx] = card

				var old_to_new: Dictionary = {}
				var moved_cards: Array[Card] = []
				var moved_destinations: Dictionary = {}
				for new_idx in range(final_cards.size()):
						var card: Card = final_cards[new_idx]
						if card == null:
							continue
						var old_idx := old_cards.find(card)
						if old_idx < 0:
							continue
						old_to_new[old_idx] = new_idx
						if old_idx != new_idx:
							moved_cards.append(card)
							moved_destinations[card] = new_idx

				if moved_cards.is_empty():
						if not was_busy:
							_busy = false
						return

				var start_global_positions: Dictionary = {}
				for card in moved_cards:
						start_global_positions[card] = visual_start_positions.get(card, card.global_position)
				for card in moved_cards:
						var old_idx := old_cards.find(card)
						if old_idx >= 0 and enemy_slots[old_idx].current_card == card:
							enemy_slots[old_idx].current_card = null
						if card.get_parent():
							card.get_parent().remove_child(card)
						add_child(card)
						card.top_level = true
						card.z_as_relative = false
						card.z_index = 1000
						card.global_position = start_global_positions[card]
						card.visible = true
						_restore_card_tint(card)
						card.scale = Vector2.ONE

				if not moved_cards.is_empty():   # v137: пустой твин давал ошибку Tween no Tweeners
					var tween := _anim_tween()
					tween.set_parallel(true)
					for card in moved_cards:
							var dest_idx := int(moved_destinations[card])
							tween.tween_property(card, "global_position", enemy_slots[dest_idx].global_position, 0.30).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
					await tween.finished

				for card in moved_cards:
						var dest_idx := int(moved_destinations[card])
						var dest_slot: Slot = enemy_slots[dest_idx]
						if card.get_parent():
							card.get_parent().remove_child(card)
						dest_slot.add_child(card)
						dest_slot.current_card = card
						card.top_level = false
						card.z_as_relative = true
						card.z_index = 0
						card.position = Vector2.ZERO
						card.rotation = 0.0
						card.scale = Vector2.ONE
						card.is_dragging = false
						card.is_on_board = true
						card.mouse_filter = Control.MOUSE_FILTER_STOP
						_restore_card_tint(card)
						card.set_board_mode()

				var linked_player_cards: Array[Card] = []
				for slot in player_slots:
						if slot.current_card and not linked_player_cards.has(slot.current_card):
							linked_player_cards.append(slot.current_card)
				for extra_card in extra_player_cards:
						if extra_card is Card and is_instance_valid(extra_card) and not linked_player_cards.has(extra_card):
							linked_player_cards.append(extra_card)
				var affected_enemy_indices: Dictionary = {}
				for player_card in linked_player_cards:
						for zone in player_card.connections.keys():
							var old_idx := int(player_card.connections[zone])
							if old_to_new.has(old_idx):
								var remapped_idx := int(old_to_new[old_idx])
								player_card.connections[zone] = remapped_idx
								if remapped_idx != old_idx:
									affected_enemy_indices[remapped_idx] = true
						# Оглушение также хранится по индексам слотов врагов, поэтому переносим
						# его цели вместе с самими картами, не теряя состояние оглушения.
						var remapped_stunned_enemies: Array[int] = []
						for old_stun_idx in player_card.stunned_enemies:
							var new_stun_idx := int(old_to_new.get(old_stun_idx, old_stun_idx))
							if not remapped_stunned_enemies.has(new_stun_idx):
								remapped_stunned_enemies.append(new_stun_idx)
						player_card.stunned_enemies = remapped_stunned_enemies
						player_card.update_defense_label()

				# Re-align player groups affected by enemy movement. A multi-defense card
				# with several enemy links stays under the group's central enemy.
				if not skip_player_recluster:
						for affected_idx in affected_enemy_indices.keys():
							var idx := int(affected_idx)
							var blockers := _get_blockers_for(idx)
							var lifted_blocker: Card = null
							for extra_player_variant in extra_player_cards:
								if extra_player_variant is Card:
									var extra_player: Card = extra_player_variant
									if is_instance_valid(extra_player) and extra_player.connections.values().has(idx) and not blockers.has(extra_player):
										blockers.append(extra_player)
										if lifted_blocker == null:
											lifted_blocker = extra_player
							if blockers.size() == 1:
								var blocker: Card = blockers[0]
								# A multi-defense player card is the anchor below the center of its
								# enemy cluster; it must not be pulled under each side enemy separately.
								if blocker.connections.size() > 1:
									continue
								var blocker_slot := blocker.get_parent() as Slot
								if blocker_slot != null and player_slots.find(blocker_slot) != idx:
									await _rearrange_player_cards([blocker], [idx])
							elif blockers.size() > 1:
								var newest_blocker: Card = lifted_blocker if lifted_blocker != null else blockers[0]
								await _cluster_player_defenders_for_enemy(idx, newest_blocker, false)

				if not was_busy:
						_busy = false
				_check_stan_validity()
				_update_lines_and_auras()


func _restore_card_after_multi_def(card: Card, orig_slot: Slot) -> void:
				card.z_as_relative = true; card.z_index = 0
				card.mouse_filter = Control.MOUSE_FILTER_STOP
				card.is_dragging = false
				_restore_card_tint(card)
				card.visible = true
				card.scale = Vector2.ONE

				if orig_slot and orig_slot.current_card == card and card.get_parent() == orig_slot:
						return

				if orig_slot and orig_slot.current_card == null:
						_move_card_to_slot(card, orig_slot)
				else:
						_remove_card_stan_button(card)
						if card.get_parent(): card.get_parent().remove_child(card)
						card.is_on_board = false
						card.connections.clear()
						card.update_defense_label()
						card.remove_aura()
						hand.add_card(card)
						_refresh_teams_on_table()
				_check_stan_validity()
				_update_lines_and_auras()



# ========== БРОСОК НА ВРАГА (не is_heal drag) ==========

func _on_card_dropped_on_enemy(card: Card, enemy_slot: Slot, is_from_hand: bool) -> void:
				if not enemy_slot.current_card or not is_instance_valid(card):
						return
				if not card.has_clean_defense():
						return
				var target_idx := enemy_slots.find(enemy_slot)
				if target_idx < 0:
						return
				if _has_auto_connection_to_enemy(card, target_idx):
						log_lbl.text = LocX.t("an_automatic_link_cannot_be_replaced_by_another_defense")
						return
				var replacing_same_target := _can_replace_manual_connection_to_enemy(card, target_idx)
				if not card.can_add_connection() and not replacing_same_target:
						log_lbl.text = LocX.t("this_card_cannot_block_more_targets")
						return
				_deselect_card()
				var required_capacity := _trait_max_attacks(enemy_slot.current_card.data)
				var current_capacity := _count_capacity(target_idx)
				if current_capacity >= required_capacity and not _get_blockers_for(target_idx).has(card):
						log_lbl.text = LocX.t("this_card_is_already_fully_defended")
						return
				pending_old_slot = card.get_parent() as Slot if card.get_parent() is Slot else null
				_show_inline_defense_ui(card, enemy_slot, is_from_hand)

func _show_inline_defense_ui(card: Card, enemy_slot: Slot, is_from_hand: bool) -> void:
				if is_instance_valid(defense_menu):
						defense_menu.queue_free()
				pending_card = card
				pending_enemy_slot = enemy_slot
				pending_is_from_hand = is_from_hand
				if card.get_parent():
						if card.get_parent() is Hand:
							card.get_parent().detach_card(card)
						else:
							if card.get_parent() is Slot:
								card.get_parent().current_card = null
							card.get_parent().remove_child(card)
				_restore_card_tint(card)
				card.is_dragging = false
				card.top_level = true
				card.mouse_filter = Control.MOUSE_FILTER_STOP
				card.can_drag = false
				card.set_meta("battle_inline_defense_select", true)
				card.z_index = 0
				defense_menu = Control.new()
				defense_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				defense_menu.mouse_filter = Control.MOUSE_FILTER_IGNORE
				selection_layer.add_child(defense_menu)
				click_catcher = Control.new()
				click_catcher.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				click_catcher.mouse_filter = Control.MOUSE_FILTER_STOP
				click_catcher.gui_input.connect(_on_click_catcher_input)
				defense_menu.add_child(click_catcher)
				defense_menu.add_child(card)
				var viewport_size := get_viewport_rect().size
				var desired_card_position := get_viewport().get_mouse_position() - card.size * 0.5
				card.global_position = Vector2(
						clampf(desired_card_position.x, 0.0, maxf(0.0, viewport_size.x - card.size.x)),
						clampf(desired_card_position.y, 0.0, maxf(0.0, viewport_size.y - card.size.y))
				)
				var inline_click := Callable(self, "_on_inline_defense_card_pressed")
				if not card.pressed.is_connected(inline_click):
						card.pressed.connect(inline_click)
				log_lbl.text = LocX.t("click_directly_on_a_card_defense_to_select_it_for_the_link")


func _on_inline_defense_card_pressed(card: Card) -> void:
				if not is_instance_valid(card) or card != pending_card or card.get_parent() != defense_menu:
						return
				var zone := card._get_def_zone_at(card.get_local_mouse_position(), false)
				if zone == "":
						log_lbl.text = LocX.t("click_one_of_the_card_s_defense_areas")
						return
				var available := false
				match zone:
						"top":
							available = card.current_top > 0 and not card.is_dirty_top and not card.connections.has("top")
						"front":
							available = card.current_front > 0 and not card.is_dirty_front and not card.connections.has("front")
						"back":
							available = card.current_back > 0 and not card.is_dirty_back and not card.connections.has("back")
				if not available:
						log_lbl.text = LocX.t("this_defense_is_currently_unavailable")
						return
				_select_defense(card, zone)

func _apply_metallic_button_style(button: Button) -> void:
				if not is_instance_valid(button):
						return
				# ЕДИНЫЙ НОВЫЙ ДИЗАЙН КНОПОК ВСЕЙ ИГРЫ: тёмная «пилюля» с мягкой тенью
				# и тёплым золотом при наведении (как в UiStyle.make_theme). Прежний
				# «металлический» стиль полностью убран из боя. Шрифт кнопок — Inter.
				var normal: StyleBoxFlat = UiStyle.panel_style(Color(0.10, 0.10, 0.125), 10, Color(1.0, 1.0, 1.0, 0.16))
				normal.content_margin_left = 18.0
				normal.content_margin_right = 18.0
				normal.content_margin_top = 9.0
				normal.content_margin_bottom = 9.0
				normal.shadow_color = Color(0.0, 0.0, 0.0, 0.35)
				normal.shadow_size = 6
				normal.shadow_offset = Vector2(0.0, 2.0)
				var hover := normal.duplicate() as StyleBoxFlat
				hover.bg_color = Color(0.165, 0.145, 0.10)
				hover.border_color = Color(1.0, 0.82, 0.42, 0.9)
				var pressed := normal.duplicate() as StyleBoxFlat
				pressed.bg_color = Color(0.05, 0.05, 0.07)
				pressed.border_color = Color(1.0, 0.72, 0.30, 0.8)
				var disabled := normal.duplicate() as StyleBoxFlat
				disabled.bg_color = Color(0.075, 0.075, 0.09)
				disabled.border_color = Color(1.0, 1.0, 1.0, 0.07)
				disabled.shadow_color = Color(0.0, 0.0, 0.0, 0.0)
				button.add_theme_stylebox_override("normal", normal)
				button.add_theme_stylebox_override("hover", hover)
				button.add_theme_stylebox_override("pressed", pressed)
				button.add_theme_stylebox_override("disabled", disabled)
				button.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
				button.add_theme_color_override("font_color", Color(0.965, 0.953, 0.925))
				button.add_theme_color_override("font_hover_color", Color(1.0, 0.87, 0.55))
				button.add_theme_color_override("font_pressed_color", Color(0.95, 0.78, 0.45))
				button.add_theme_color_override("font_disabled_color", Color(0.561, 0.541, 0.506))
				var body_font: Font = UiStyle.body_font()
				if body_font != null:
						button.add_theme_font_override("font", body_font)




func _cancel_pending_placement() -> void:
				if is_instance_valid(pending_card):
						var inline_click := Callable(self, "_on_inline_defense_card_pressed")
						if pending_card.pressed.is_connected(inline_click):
							pending_card.pressed.disconnect(inline_click)
						if pending_card.has_meta("battle_inline_defense_select"):
							pending_card.remove_meta("battle_inline_defense_select")
				if pending_card and pending_card.get_parent() == defense_menu:
						defense_menu.remove_child(pending_card)
				if is_instance_valid(defense_menu):
						defense_menu.queue_free(); defense_menu = null
				if pending_card:
						pending_card.top_level = false; pending_card.position = Vector2.ZERO
						pending_card.scale = Vector2.ONE; pending_card.modulate = Color(1.0, 1.0, 1.0, pending_card._summon_tint_alpha())
						pending_card.is_dragging = false; pending_card.remove_aura()
						pending_card.mouse_filter = Control.MOUSE_FILTER_STOP
						pending_card.can_drag = true
						if pending_is_from_hand:
							hand.add_card(pending_card)
						else:
							if pending_old_slot and pending_old_slot.current_card == null:
								_move_card_to_slot(pending_card, pending_old_slot)
							else:
								hand.add_card(pending_card)
						_refresh_teams_on_table()
						_check_stan_validity()
						_update_lines_and_auras()
				pending_card = null; pending_enemy_slot = null; pending_old_slot = null
				_clear_zone_action()
				_cancel_multi_def()

func _select_defense(card: Card, def_type: String) -> void:
				var inline_click := Callable(self, "_on_inline_defense_card_pressed")
				if card.pressed.is_connected(inline_click):
						card.pressed.disconnect(inline_click)
				if card.has_meta("battle_inline_defense_select"):
						card.remove_meta("battle_inline_defense_select")
				card.can_drag = true
				var start_global = card.global_position
				var old_slot = pending_old_slot
				var target_enemy = pending_enemy_slot.current_card

				if card.get_parent() == defense_menu:
						defense_menu.remove_child(card)

				if is_instance_valid(defense_menu):
						defense_menu.queue_free(); defense_menu = null

				await _perform_block(card, target_enemy, def_type, old_slot, start_global, pending_is_from_hand)

				pending_card = null; pending_enemy_slot = null; pending_old_slot = null
				_clear_zone_action()


func _place_card_on_board_animated(card: Card, target_idx: int, start_global: Vector2 = Vector2.INF, old_slot: Slot = null) -> void:
				if _battle_over: return

				if card.get_parent() == null:
						add_child(card)
						card.top_level = true
						if start_global != Vector2.INF and start_global != Vector2.ZERO:
							card.global_position = start_global
						else:
							card.global_position = get_global_mouse_position()

				var center_slot = player_slots[target_idx]
				var center_card = center_slot.current_card

				if old_slot == center_slot:
						_move_card_to_slot(card, center_slot)
						_check_stan_validity()
						_update_lines_and_auras()
						return

				if center_card == null:
						_busy = true
						await _fly_card_to_slot(card, center_slot)
						_busy = false
						_check_stan_validity()
						_update_lines_and_auras()
						return

				if center_card != card:
						var occ_connected = false
						for dt in center_card.connections:
							if center_card.connections[dt] == target_idx:
								occ_connected = true
								break

						if not occ_connected:
							await _swap_cards(card, center_card, old_slot, center_slot, true, true, true)
							return

						for adj in [target_idx - 1, target_idx + 1]:
							if adj < 0 or adj > 8: continue
							var adj_slot = player_slots[adj]
							if adj_slot.current_card != null: continue

							var can = true
							for e_val in center_card.connections.values():
								if abs(e_val - adj) > 1:
									can = false
									break
							if not can: continue

							_busy = true
							center_slot.current_card = null
							if center_card.get_parent(): center_card.get_parent().remove_child(center_card)
							_move_card_to_slot(center_card, adj_slot)
							center_card.play_card_sfx("play", "card_play")

							await _fly_card_to_slot(card, center_slot)
							_busy = false
							_check_stan_validity()
							_update_lines_and_auras()
							return

				for adj in [target_idx - 1, target_idx + 1]:
						if adj < 0 or adj > 8: continue
						var adj_slot = player_slots[adj]
						var adj_card = adj_slot.current_card

						if adj_card == null:
							_busy = true
							await _fly_card_to_slot(card, adj_slot)
							_busy = false
							_check_stan_validity()
							_update_lines_and_auras()
							return
						elif adj_card != card:
							var adj_connected = false
							for dt in adj_card.connections:
								if adj_card.connections[dt] == target_idx:
									adj_connected = true
									break
							if not adj_connected:
								await _swap_cards(card, adj_card, old_slot, adj_slot, true, true, true)
								return

				if old_slot:
						_move_card_to_slot(card, old_slot)
				else:
						_remove_card_stan_button(card)
						card.is_on_board = false
						card.connections.clear()
						card.update_defense_label()
						card.remove_aura()
						hand.add_card(card)
						_refresh_teams_on_table()
				_check_stan_validity()
				_update_lines_and_auras()


func _fly_card_to_slot(card: Card, slot: Slot, visual_start: Vector2 = Vector2.INF, play_arrival_sfx: bool = true) -> void:
				var saved_global := visual_start
				if saved_global == Vector2.INF:
						saved_global = card.global_position if card.get_parent() else get_global_mouse_position()

				if card.get_parent() and card.get_parent() is Slot:
						var s = card.get_parent() as Slot
						if s.current_card == card: s.current_card = null
						card.get_parent().remove_child(card)
				elif card.get_parent():
						card.get_parent().remove_child(card)

				if card.get_parent() == null:
						add_child(card)
				card.z_as_relative = false
				card.z_index = 1000
				card.global_position = saved_global
				card.visible = true; card.modulate = Color(1.0, 1.0, 1.0, card._summon_tint_alpha()); card.scale = Vector2.ONE
				var tw = _anim_tween()
				tw.tween_property(card, "global_position", slot.global_position, 0.35).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				await tw.finished
				_move_card_to_slot(card, slot)
				card.top_level = false
				card.z_as_relative = true
				card.z_index = 0
				card.position = Vector2.ZERO
				if play_arrival_sfx:
						card.play_card_sfx("play", "card_play")
				card.mouse_filter = Control.MOUSE_FILTER_STOP
				card.is_dragging = false
				_refresh_teams_on_table()


func _move_card_to_slot(card: Card, slot: Slot) -> void:
				if not is_instance_valid(card) or not is_instance_valid(slot):
						return
				var saved_global := card.global_position
				if card.get_parent() == slot:
						slot.current_card = card
						return
				if slot.current_card != null and slot.current_card != card:
						push_warning("_move_card_to_slot called for occupied slot %s" % slot.name)
						return
				if card.get_parent():
						if card.get_parent() is Hand:
							(card.get_parent() as Hand).detach_card(card)
						elif card.get_parent() is Slot:
							var old_parent := card.get_parent() as Slot
							if old_parent.current_card == card: old_parent.current_card = null
							old_parent.remove_child(card)
						else:
							card.get_parent().remove_child(card)
				slot.add_child(card)
				slot.current_card = card
				card.top_level = false
				card.z_as_relative = true
				card.z_index = 0
				card.position = Vector2.ZERO
				card.rotation = 0.0
				_restore_card_tint(card)
				card.scale = Vector2.ONE
				card.is_dragging = false
				card.is_on_board = true
				card.mouse_filter = Control.MOUSE_FILTER_STOP
				card.set_board_mode()
				# v39: «Мокрая» — щит поднимается СРАЗУ при розыгрыше карты на стол.
				_apply_wet_on_play(card)
				if saved_global.distance_to(slot.global_position) > 3.0:
						card.top_level = true
						card.global_position = saved_global
						card.z_as_relative = false
						card.z_index = 1000
						var tween := _anim_tween()
						tween.tween_property(card, "global_position", slot.global_position, 0.28).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
						tween.finished.connect(func():
							if is_instance_valid(card) and card.get_parent() == slot:
								card.top_level = false
								card.z_as_relative = true
								card.z_index = 0
								card.position = Vector2.ZERO
						)

# ========== ЛИНИИ И АУРЫ ==========

func _update_lines_and_auras() -> void:
				_refresh_tongue_icons()
				# Multiple callbacks can request the same redraw during one input/movement
				# cycle. Coalesce them so pooled lines are rebuilt only once per idle frame.
				if _visual_refresh_queued:
						return
				_visual_refresh_queued = true
				_line_settle_rounds = 0
				call_deferred("_flush_visual_refresh")

func _flush_visual_refresh() -> void:
				_visual_refresh_queued = false
				if not is_inside_tree():
					return
				# v110: АНТИЛАГ ПЕРЕНОСКИ — пока карты ДВИГАЮТСЯ (перетаскивание,
				# анимации выставления), каждый кадр пересобираются только ЛИНИИ
				# и значки: полный пересчёт СТАТУСОВ и ПРОГНОЗА боя выполняется
				# ОДИН РАЗ, когда движение закончилось (раньше прогноз боя
				# пересчитывался каждый кадр — карты переносились с лагом).
				var still_moving := false
				var snapshot: Dictionary = {}
				for slot_list in [player_slots, enemy_slots]:
					for slot in slot_list:
						if not is_instance_valid(slot) or not is_instance_valid(slot.current_card):
							continue
						var board_card: Card = slot.current_card
						snapshot[board_card.get_instance_id()] = board_card.global_position
						if board_card.is_dragging:
							still_moving = true
				for card_id_variant in snapshot.keys():
					var card_id := int(card_id_variant)
					var previous: Variant = _last_line_positions.get(card_id)
					if previous == null or (previous as Vector2).distance_to(snapshot[card_id]) > 0.5:
						still_moving = true
				_last_line_positions = snapshot
				if still_moving:
					_refresh_tongue_icons()
					_rebuild_lines_and_auras()
					_visual_moving_last = true
					if _line_settle_rounds < 240:
						_line_settle_rounds += 1
						_visual_refresh_queued = true
						call_deferred("_flush_visual_refresh")
					else:
						_line_settle_rounds = 0
					return
				if _visual_moving_last:
					# движение закончилось — один ПОЛНЫЙ пересчёт статусов и прогноза
					_visual_moving_last = false
					_line_settle_rounds = 0
				_refresh_all_card_status_chips()
				_refresh_tongue_icons()
				_rebuild_lines_and_auras()
				_refresh_combat_forecast()
				_line_settle_rounds = 0

func _refresh_monster_warning_visuals() -> void:
				var warning_zones_by_card: Dictionary = {}
				var monster_attack_boost_by_card: Dictionary = {}
				for player_slot in player_slots:
						if not is_instance_valid(player_slot):
							continue
						var player_card: Card = player_slot.current_card
						if is_instance_valid(player_card):
							warning_zones_by_card[player_card] = []

				for enemy_index in range(enemy_slots.size()):
						var enemy_card: Card = enemy_slots[enemy_index].current_card
						if not is_instance_valid(enemy_card):
							continue
						monster_attack_boost_by_card[enemy_card] = false
						# v38: задняя защита предупреждает и усиливает урон от ЛЮБОГО
						# атакующего (урон ×2 как от Монстра); передняя — ×1,5 только
						# против Монстра.
						var enemy_is_monster: bool = enemy_card.data != null and enemy_card.data.card_traits.has(CardData.CardTrait.MONSTER)
						if enemy_card.current_attack <= 0 or enemy_card.stun_turns > 0 or enemy_card.is_enraged:
							continue
						for player_card in warning_zones_by_card.keys():
							if not is_instance_valid(player_card):
								continue
							var warning_zones: Array = warning_zones_by_card[player_card]
							if enemy_is_monster and player_card.current_front > 0 and player_card.connections.has("front") and int(player_card.connections["front"]) == enemy_index and not player_card.is_water_shield_front:
								warning_zones.append("front")
								monster_attack_boost_by_card[enemy_card] = true
							if player_card.current_back > 0 and player_card.connections.has("back") and int(player_card.connections["back"]) == enemy_index and not player_card.is_water_shield_back:
								warning_zones.append("back")
								monster_attack_boost_by_card[enemy_card] = true
							warning_zones_by_card[player_card] = warning_zones

				for player_card in warning_zones_by_card.keys():
						if not is_instance_valid(player_card):
							continue
						var new_zones: Array = warning_zones_by_card[player_card]
						var old_zones: Array = player_card.get_meta("battle_monster_warning_zones", [])
						if old_zones != new_zones:
							player_card.set_meta("battle_monster_warning_zones", new_zones.duplicate())
							player_card.update_stats()

				for enemy_card_variant in monster_attack_boost_by_card.keys():
						var enemy_card := enemy_card_variant as Card
						if not is_instance_valid(enemy_card):
							continue
						var should_show_multiplier := bool(monster_attack_boost_by_card[enemy_card_variant])
						var currently_shown := bool(enemy_card.get_meta("battle_monster_attack_boost", false))
						if currently_shown != should_show_multiplier:
							enemy_card.set_meta("battle_monster_attack_boost", should_show_multiplier)
							enemy_card.update_stats()

func _rebuild_lines_and_auras() -> void:
				_clear_visuals()
				_refresh_monster_warning_visuals()
				if _combat_phase_active:
						return
				var neutralized: Array[Card] = []
				var engaged: Array[Card] = []

				for e_idx in range(9):
						var e_card = enemy_slots[e_idx].current_card
						if not e_card or e_card.current_attack <= 0: continue
						var blockers = _get_blockers_for(e_idx)
						if blockers.size() > 0:
							neutralized.append(e_card)
							for p_card in blockers:
								engaged.append(p_card)
								if p_card.is_dragging: continue
								# v141: ЛИНИИ — ПО ЧИСЛУ СВЯЗЕЙ: карта, связанная с врагом НЕСКОЛЬКИМИ
								# зонами (мультиблок/«СВЯЗКА»), получает ОТДЕЛЬНУЮ линию на каждую зону;
								# линии идут РЯДОМ (с боковым смещением), не накладываясь. Если враг
								# с мультиатакой закрыт ОДНОЙ картой — линий столько, сколько атак.
								var linked_zone_count := 0
								for zone_key in p_card.connections.keys():
										if int(p_card.connections[zone_key]) == e_idx:
												linked_zone_count += 1
								var line_total := maxi(1, linked_zone_count)
								if blockers.size() == 1:
										line_total = maxi(line_total, _trait_max_attacks(e_card.data))
								for link_index in range(line_total):
										var line := _get_pooled_line()
										line.width = 3.0 if line_total == 1 else 2.0
										line.default_color = STANDARD_CONNECTION_COLOR
										line.z_index = -1
										var lateral := (float(link_index) - float(line_total - 1) * 0.5) * 12.0
										line.add_point(p_card.global_position + Vector2(p_card.size.x * 0.5 + lateral, 0))
										line.add_point(e_card.global_position + Vector2(e_card.size.x * 0.5 + lateral, e_card.size.y))
										lines.append(line)

				for conn in heal_connections:
						var source: Card = conn["source"]
						var target: Card = conn["target"]
						if not is_instance_valid(source) or not is_instance_valid(target):
							continue
						if source.is_dragging or target.is_dragging:
							continue
						var line := _get_pooled_line()
						line.width = 4
						line.default_color = HEAL_CONNECTION_COLOR
						line.z_index = 60
						var s_bot := source.global_position + Vector2(source.size.x * 0.5, source.size.y)
						var t_bot := target.global_position + Vector2(target.size.x * 0.5, target.size.y)
						var mid_y := maxf(s_bot.y, t_bot.y) + 60.0
						var mid := Vector2((s_bot.x + t_bot.x) * 0.5, mid_y)
						var points := PackedVector2Array()
						for point_index in range(11):
							var t := float(point_index) / 10.0
							points.append(s_bot.lerp(mid, t).lerp(mid.lerp(t_bot, t), t))
						line.points = points
						heal_lines.append(line)

				# Фланг рисуется отдельной оранжевой линией и не попадает в neutralized.
				for conn in flank_connections:
						var source: Card = conn["source"]
						var target: Card = conn["target"]
						if not is_instance_valid(source) or not is_instance_valid(target):
							continue
						if source.is_dragging or target.is_dragging:
							continue
						var line := _get_pooled_line()
						line.width = 4.0
						line.default_color = FLANK_CONNECTION_COLOR
						line.z_index = 70
						var source_point := source.global_position + Vector2(source.size.x * 0.5, 0.0)
						var target_point: Vector2 = target.get_flank_anchor_global_position()
						var mid_point := (source_point + target_point) * 0.5 + Vector2(40.0, 0.0)
						var flank_points := PackedVector2Array()
						for point_index in range(11):
							var t := float(point_index) / 10.0
							flank_points.append(source_point.lerp(mid_point, t).lerp(mid_point.lerp(target_point, t), t))
						line.points = flank_points
						heal_lines.append(line)

				for e_idx in range(9):
						var e_card = enemy_slots[e_idx].current_card
						if not is_instance_valid(e_card):
							continue
						if e_card.current_attack > 0 and not neutralized.has(e_card):
							e_card.set_aura(Color.RED)
						else:
							# A previously unblocked enemy may still be fading its red threat aura.
							# Clear it immediately when a new connection neutralizes that attack.
							e_card.remove_aura()
				for p_slot in player_slots:
						var p_card = p_slot.current_card
						if p_card and not engaged.has(p_card):
							p_card.set_aura(Color(1, 1, 1))

				for e_idx in range(9):
						var e_card = enemy_slots[e_idx].current_card
						if e_card and e_card.grudge_stunner != null:
							var stunner = e_card.grudge_stunner
							if is_instance_valid(stunner) and (stunner.current_top > 0 or stunner.current_front > 0 or stunner.current_back > 0):
								var has_link = false
								for def_type in stunner.connections:
									if stunner.connections[def_type] == e_idx:
										has_link = true
										break
								if has_link:
									if e_card.is_enraged:
										e_card.is_enraged = false
										e_card.update_stats()
										e_card.set_status("", Color.WHITE)
								else:
									if e_card.stun_turns == 0 and not e_card.is_enraged:
										e_card.is_enraged = true
										e_card.update_stats()
										e_card.set_status("RAGE!", Color(1, 0.3, 0.3))
							else:
								e_card.grudge_stunner = null
								e_card.is_enraged = false
								e_card.update_stats()
								e_card.set_status("", Color.WHITE)

				for p_slot in player_slots:
						var pc = p_slot.current_card
						if pc == null: continue
						if not pc.data.card_traits.has(CardData.CardTrait.STAN_ALL): continue
						if pc.stunned_enemies.is_empty(): continue
						for e_idx in pc.stunned_enemies:
							if e_idx < 0 or e_idx > 8: continue
							var e_card = enemy_slots[e_idx].current_card
							if e_card == null: continue
							if e_card.stun_turns <= 0 and not e_card.is_enraged: continue
							var stun_line := _get_pooled_line()
							stun_line.width = 3
							stun_line.default_color = STUN_CONNECTION_COLOR
							stun_line.z_index = -1
							stun_line.add_point(pc.global_position + Vector2(pc.size.x * 0.5, 0))
							stun_line.add_point(e_card.global_position + Vector2(e_card.size.x * 0.5, e_card.size.y))
							lines.append(stun_line)

				for p_slot in player_slots:
						if p_slot.current_card:
							p_slot.current_card.target_icon.hide()
				for e_slot in enemy_slots:
						var ec = e_slot.current_card
						if ec and is_instance_valid(ec.grudge_stunner):
							var stun = ec.grudge_stunner
							if stun.current_top > 0 or stun.current_front > 0 or stun.current_back > 0:
								stun.target_icon.show()

# ========== КОНЕЦ ХОДА ==========

func _needs_end_turn_confirmation() -> bool:
				for e_idx in range(enemy_slots.size()):
						var e_card: Card = enemy_slots[e_idx].current_card
						if e_card == null or e_card.current_attack <= 0 or e_card.stun_turns > 0:
							continue
						if e_card.is_enraged and is_instance_valid(e_card.grudge_stunner):
							continue
						if _get_blockers_for(e_idx).is_empty():
							return true
				return false

func _show_end_turn_confirm() -> void:
				if is_instance_valid(confirm_menu): return
				confirm_menu = CanvasLayer.new(); confirm_menu.layer = 150; add_child(confirm_menu)

				var bg := ColorRect.new()
				# v29: затемнение по теме (в светлой теме — светлое).
				var confirm_dim := Color(0, 0, 0, 0.6)
				if ThemeManager.is_light:
						confirm_dim = ThemeManager.c("bg")
						confirm_dim.a = 0.7
				bg.color = confirm_dim
				bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				bg.mouse_filter = Control.MOUSE_FILTER_STOP
				confirm_menu.add_child(bg)

				var center := CenterContainer.new()
				center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				confirm_menu.add_child(center)

				var panel := Panel.new()
				panel.custom_minimum_size = Vector2(460, 240)
				# v29: окно предупреждения о ненейтрализованных атаках — в ЦВЕТАХ
				# ТЕКУЩЕЙ ТЕМЫ (метка tm_managed — перекрашивается при смене темы).
				var style: StyleBox = ThemeManager.panel_style(15)
				style.set_meta("tm_managed", true)
				panel.add_theme_stylebox_override("panel", style)
				center.add_child(panel)

				var vb := VBoxContainer.new()
				vb.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				vb.offset_left = 25; vb.offset_top = 25; vb.offset_right = -25; vb.offset_bottom = -25
				vb.alignment = BoxContainer.ALIGNMENT_CENTER
				vb.add_theme_constant_override("separation", 25)
				panel.add_child(vb)

				var lbl := Label.new()
				lbl.text = LocX.t("enemy_attacks_remain_unneutralized_n_nend_the_turn_anyway")
				lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				lbl.add_theme_font_size_override("font_size", 20)
				# v29: цвет текста — из палитры темы.
				lbl.add_theme_color_override("font_color", ThemeManager.c("text"))
				lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
				vb.add_child(lbl)

				var hbox := HBoxContainer.new()
				hbox.alignment = BoxContainer.ALIGNMENT_CENTER
				hbox.add_theme_constant_override("separation", 30)
				vb.add_child(hbox)

				var yes_btn := Button.new()
				yes_btn.text = LocX.t("finish")
				yes_btn.custom_minimum_size = Vector2(160, 50)
				yes_btn.add_theme_font_size_override("font_size", 20)
				_apply_metallic_button_style(yes_btn)
				yes_btn.pressed.connect(func():
						AudioManager.play_sfx("click")
						if is_instance_valid(confirm_menu):
							confirm_menu.queue_free(); confirm_menu = null
						_do_end_turn()
				)
				hbox.add_child(yes_btn)

				var no_btn := Button.new()
				no_btn.text = LocX.t("cancel_2")
				no_btn.custom_minimum_size = Vector2(160, 50)
				no_btn.add_theme_font_size_override("font_size", 20)
				_apply_metallic_button_style(no_btn)
				no_btn.pressed.connect(func():
						AudioManager.play_sfx("click")
						if is_instance_valid(confirm_menu):
							confirm_menu.queue_free(); confirm_menu = null
				)
				hbox.add_child(no_btn)

func _end_turn() -> void:
				if _busy or _battle_over: return
				if is_instance_valid(confirm_menu): return
				if _needs_end_turn_confirmation():
						_show_end_turn_confirm(); return
				_do_end_turn()

func _do_end_turn() -> void:
				if _busy or _battle_over: return
				_cancel_water_shield_targeting()
				_busy = true
				if is_instance_valid(end_turn_btn): end_turn_btn.disabled = true
				player_energy = 0
				_kill_mark_tick()   # v181: отсчёт меток убийств
				_refresh_ui(); _deselect_card(); _clear_visuals()
				await _combat_phase()
				if _battle_over: return
				_expire_slap_bonuses()   # v196: ШЛЕПОК — бонус до конца фазы атаки этого хода
				# v119: АВТОПРИЗЫВ БЕЗДЕЙСТВУЮЩИХ ПРИЗЫВАТЕЛЕЙ — сразу после боя хода
				# (см. _casino_idle_summons_process): призыв срабатывает, только если
				# карта призывателя НЕ действовала в этот ход.
				_casino_idle_summons_process()
				if _battle_over: return
				await _wait(0.5)

				await _enemy_play()
				if _battle_over: return
				await _wait(0.5)
				# v44/v47: после КАЖДОГО хода противника — реплики этого хода
				# (after_turn = N — сразу после N-й выкладки карты противником).
				_turn_count += 1
				var turn_entries := _battle_dialogues_for_turn(_turn_count)
				if not turn_entries.is_empty():
						_shown_battle_dialogue_turns.append(_turn_count)
						await _show_battle_dialogues(turn_entries)
				# v45: бой мог закончиться, пока висел диалог (пролистнули ход) —
				# тогда новый ход игрока не начинаем.
				if _battle_over: return
				_busy = false
				_start_player_turn()

func _battle_dialogues_for_turn(turn_number: int) -> Array[Dictionary]:
		# v47: ВСЕ реплики для хода. 0 = СРАЗУ при входе на экран боя;
		# N >= 1 — после N-го хода противника (момент его выкладки карты).
		var result: Array[Dictionary] = []
		if not (Global.campaign_mission is Dictionary):
				return result
		var battle_dialogues: Variant = (Global.campaign_mission as Dictionary).get("battle_dialogues", [])
		if not (battle_dialogues is Array):
				return result
		for entry in (battle_dialogues as Array):
				if not (entry is Dictionary):
						continue
				if int((entry as Dictionary).get("after_turn", 1)) == turn_number and not _shown_battle_dialogue_turns.has(turn_number):
						result.append(entry as Dictionary)
		return result


# --- v49: БОЕВЫЕ ДИАЛОГИ — ТОТ ЖЕ НАДЁЖНЫЙ МЕХАНИЗМ, ЧТО И ДО БОЯ ---------
# Причина «ДАЛЕЕ не пропускает» в v47: окно ПЕРЕСОЗДАВАЛОСЬ при каждом
# показе (queue_free + новая сборка) и жило прямо в сцене боя с z_index=800,
# а карты и эффекты боя рисуются с z_index до 4096 — клик мог уходить мимо
# кнопки. v49: окно ОДНО, живёт на CanvasLayer (слой 100 — ВЫШЕ всего боя),
# реплики листаются индексом (как в диалоге до боя), окно скрывается, а не
# удаляется. Закрытие: «ДАЛЕЕ», клик по затемнению, ПРОБЕЛ или ENTER.
func _is_mission_battle() -> bool:
	return Global.campaign_mission is Dictionary and not (Global.campaign_mission as Dictionary).is_empty()


# --- v79: ПРОПУСК ОБУЧЕНИЯ ИЗ МЕНЮ ПАУЗЫ -----------------------------------------
# Вызывается пунктом «ПРОПУСТИТЬ ОБУЧЕНИЕ» меню паузы (PauseMenu). ВСЕ
# непройденные миссии кампании текущей миссии отмечаются пройденными, награды
# каждой выдаются тем же кодом, что и за победу (_grant_mission_reward_entry):
# пропущенная кампания считается пройденной. Флаг Global.campaign_mission
# сбрасывается — окно результата не выдаёт её награды второй раз.
func skip_current_campaign_tutorial() -> int:
	if not (Global.campaign_mission is Dictionary) or (Global.campaign_mission as Dictionary).is_empty():
		return 0
	var mission_dict: Dictionary = Global.campaign_mission as Dictionary
	var current_id := str(mission_dict.get("id", "")).strip_edges()
	var campaign_id := ""
	var all_missions: Array = MISSION_DATA_SCRIPT.load_all()
	for mission in all_missions:
		var current_mission := mission as MissionData
		if current_mission != null and str(current_mission.id) == current_id:
			campaign_id = current_mission.campaign_id.strip_edges()
			break
	var skipped := 0
	for mission in all_missions:
		var chain_mission := mission as MissionData
		if chain_mission == null:
			continue
		if chain_mission.campaign_id.strip_edges() != campaign_id:
			continue
		if Global.is_campaign_mission_completed(chain_mission.id):
			continue
		for reward_entry in chain_mission.rewards:
			_grant_mission_reward_entry((reward_entry as Dictionary).duplicate(true))
		Global.mark_campaign_mission_completed(chain_mission.id)
		skipped += 1
	Global.campaign_mission = {}
	return skipped


func _show_battle_dialogues(entries: Array) -> void:
	if entries.is_empty():
		return
	_battle_dialogue_lines.clear()
	for entry in entries:
		if entry is Dictionary:
			_battle_dialogue_lines.append((entry as Dictionary).duplicate(true))
	if _battle_dialogue_lines.is_empty():
		return
	_battle_dialogue_index = 0
	_battle_dialogue_active = true
	# v50: панели боя прячутся на время диалога (см. _set_battle_dialogue_chrome).
	_set_battle_dialogue_chrome(false)
	_ensure_battle_dialogue_window()
	if is_instance_valid(_battle_dialogue_root):
		_battle_dialogue_root.visible = true
		_apply_battle_dialogue_entry()
	# Надёжное ожидание закрытия — опрос флага (проверено автотестом: кнопка,
	# клик по затемнению и ПРОБЕЛ всегда доводят бой до продолжения).
	while _battle_dialogue_active and is_instance_valid(_battle_dialogue_root):
		await _wait(0.05)
	# v50: диалог закрыт — панели боя возвращаются.
	_set_battle_dialogue_chrome(true)

var _battle_chrome_journal_was_visible := false

func _set_battle_dialogue_chrome(shown: bool) -> void:
	# v50: пока на экране окно диалога, панель энергии (вместе с кнопкой
	# «завершить ход»), панель МЕНЮ/КЛАДБИЩЕ/ЖУРНАЛ БОЯ, панель щита и
	# сам журнал ПРЯЧУТСЯ; после завершения диалога возвращаются.
	var dock := get_node_or_null("BattleCommandDock")
	if dock != null:
		(dock as Control).visible = shown
	# v172: панель щита переехала ВНУТРЬ сетки способностей (две строки)
	# — ищем рекурсивно, прямой дочерний узел больше не подходит.
	var shield_panel := find_child("BattleShieldPanel", true, false)
	if shield_panel != null:
		(shield_panel as Control).visible = shown
	if is_instance_valid(energy_bar_panel):
		energy_bar_panel.visible = shown
	if is_instance_valid(battle_journal_panel):
		if shown:
			battle_journal_panel.visible = _battle_chrome_journal_was_visible
		else:
			_battle_chrome_journal_was_visible = battle_journal_panel.visible
			battle_journal_panel.visible = false

func _ensure_battle_dialogue_window() -> void:
	if is_instance_valid(_battle_dialogue_root):
		return
	if not is_instance_valid(_battle_dialogue_layer):
		_battle_dialogue_layer = CanvasLayer.new()
		# v50: слой 400 — ВЫШЕ кладбища (200) и подтверждения конца хода (150):
		# никакая панель боя не может перехватить клики диалога.
		_battle_dialogue_layer.layer = 400
		add_child(_battle_dialogue_layer)
	var root := Control.new()
	root.name = "BattleDialogue"
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# v53: корень диалога тоже листает реплики — клик по любому месту,
	# не занятому панелями боя, продолжает диалог.
	# v54: корень ЯВНО принимает ввод (STOP) — гарантирует, что клик по
	# любому свободному месту экрана доходит до обработчика диалога.
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	root.gui_input.connect(_on_battle_dialogue_gui_input)
	# v47: ФОН МИССИИ в боевом диалоге БОЛЬШЕ НЕ показывается — бой виден
	# сквозь лёгкое затемнение.
	var dimmer := ColorRect.new()
	dimmer.color = Color(0.0, 0.0, 0.0, 0.55)
	dimmer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	# Клик по затемнению тоже листает диалог.
	dimmer.gui_input.connect(_on_battle_dialogue_gui_input)
	root.add_child(dimmer)
	# v47: КАРТИНКА РЕПЛИКИ (поле «image») — большая, по центру над окном;
	# у каждой реплики своя (заполняется в _apply_battle_dialogue_entry).
	var line_image := TextureRect.new()
	line_image.name = "LineImage"
	line_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	line_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	line_image.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	line_image.offset_left = -330.0
	line_image.offset_right = 330.0
	line_image.offset_top = -384.0
	line_image.offset_bottom = 76.0
	line_image.grow_horizontal = Control.GROW_DIRECTION_BOTH
	line_image.grow_vertical = Control.GROW_DIRECTION_BOTH
	line_image.visible = false
	# v53: КАРТИНКА РЕПЛИКИ больше не глотает клики (TextureRect с
	# mouse_filter STOP накрывал центр экрана — диалог «не скипался»).
	line_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(line_image)
	var window := PanelContainer.new()
	var window_style := UiStyle.panel_style(UiStyle.COLOR_PANEL, 18, UiStyle.COLOR_LINE_STRONG)
	window_style.content_margin_left = 22.0
	window_style.content_margin_top = 18.0
	window_style.content_margin_right = 22.0
	window_style.content_margin_bottom = 18.0
	window.add_theme_stylebox_override("panel", window_style)
	# v50: клик по ЛЮБОМУ месту окна листает реплики — «ДАЛЕЕ» не единственный
	# способ продолжить (страховка от любых перекрытий ввода).
	window.gui_input.connect(_on_battle_dialogue_gui_input)
	window.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	window.offset_left = 120.0
	window.offset_right = -120.0
	window.offset_top = -260.0
	window.offset_bottom = -36.0
	window.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(window)
	var window_row := HBoxContainer.new()
	window_row.add_theme_constant_override("separation", 18)
	window_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window.add_child(window_row)
	var text_column := VBoxContainer.new()
	text_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_column.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_column.add_theme_constant_override("separation", 8)
	text_column.mouse_filter = Control.MOUSE_FILTER_IGNORE
	window_row.add_child(text_column)
	var speaker_label := Label.new()
	speaker_label.name = "SpeakerName"
	UiStyle.style_heading(speaker_label, 22)
	text_column.add_child(speaker_label)
	var text_label := Label.new()
	text_label.name = "SpeakerText"
	text_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	# v47: ШРИФТ РЕПЛИКИ КРУПНЕЕ (было 17).
	text_label.add_theme_font_size_override("font_size", 22)
	text_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	text_column.add_child(text_label)
	# v52: кнопка «ДАЛЕЕ» УБРАНА — реплика листается кликом по окну диалога, по затемнению и ПРОБЕЛОМ/ENTER.
	# v47: ФОТО ГОВОРЯЩЕГО — НАД ОКНОМ (нижняя грань фото = верхняя грань
	# окна), ТОЧНО КАК в диалоге до боя; имя узла прежнее (SpeakerPhoto).
	var photo := TextureRect.new()
	photo.name = "SpeakerPhoto"
	photo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	photo.custom_minimum_size = Vector2(165, 220)
	photo.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	photo.offset_left = 122.0
	photo.offset_right = 122.0 + 165.0
	photo.offset_bottom = -260.0
	photo.offset_top = -260.0 - 220.0
	photo.grow_vertical = Control.GROW_DIRECTION_BEGIN
	# v53: ФОТО тоже IGNORE — клики над окном листают реплику.
	photo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(photo)
	_battle_dialogue_layer.add_child(root)
	_battle_dialogue_root = root

func _on_battle_dialogue_gui_input(event: InputEvent) -> void:
	# v54: реплику листает ЛЮБАЯ кнопка мыши (левая/правая/средняя) —
	# чтобы «кликнуть куда угодно» гарантированно продолжало диалог.
	if event is InputEventMouseButton and event.pressed:
					_battle_dialogue_advance()

func _apply_battle_dialogue_entry() -> void:
	if not is_instance_valid(_battle_dialogue_root) or _battle_dialogue_index < 0 or _battle_dialogue_index >= _battle_dialogue_lines.size():
		return
	var entry := _battle_dialogue_lines[_battle_dialogue_index]
	var speaker_label := _battle_dialogue_root.find_child("SpeakerName", true, false) as Label
	var text_label := _battle_dialogue_root.find_child("SpeakerText", true, false) as Label
	var photo := _battle_dialogue_root.find_child("SpeakerPhoto", true, false) as TextureRect
	if speaker_label == null or text_label == null or photo == null:
		return
	var speaker_name := str(entry.get("name", "")).strip_edges()
	speaker_label.text = LocX.t(speaker_name) if not speaker_name.is_empty() else LocX.t("unknown_speaker")
	# v50: реплика боевого диалога локализуется через LocX (Translations).
	text_label.text = LocX.t(str(entry.get("text", "")))
	var MissionDataScript := MISSION_DATA_SCRIPT
	photo.texture = MissionDataScript.load_texture(str(entry.get("photo", "")))
	# v148: мипмапы крупных фото/картинок диалогов (отзыв №3).
	photo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if photo.texture == null:
		photo.modulate = Color(0.5, 0.5, 0.55)
	else:
		photo.modulate = Color.WHITE
	# v47: отдельная КАРТИНКА этой реплики (пусто — картинки нет).
	var line_image := _battle_dialogue_root.find_child("LineImage", true, false) as TextureRect
	if line_image != null:
		line_image.texture = MissionDataScript.load_texture(str(entry.get("image", "")))
		line_image.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
		line_image.visible = line_image.texture != null
	AudioManager.play_sfx("click")

func _battle_dialogue_advance() -> void:
	# v49: следующая реплика по индексу — или скрытие окна и ПРОДОЛЖЕНИЕ БОЯ.
	if not _battle_dialogue_active:
		return
	_battle_dialogue_index += 1
	if _battle_dialogue_index >= _battle_dialogue_lines.size():
		_battle_dialogue_active = false
		if is_instance_valid(_battle_dialogue_root):
			_battle_dialogue_root.visible = false
		battle_dialogue_closed.emit()
	else:
		_apply_battle_dialogue_entry()

# ========== v181: МЕТКИ УБИЙСТВ (эффект при смерти карты противника) ==========
# Часть карт противника выходит на стол с МЕТКОЙ (шанс — Global.KILL_BONUS по
# режиму: обычный бой, выживание, забег; миссии кампании и ставки — без меток).
# Метка живёт KILL_BONUS.turns ходов игрока (отсчёт — в конце хода игрока) и
# видна на карте: цветная рамка-подсветка + значок с числом оставшихся ходов
# (Card.KillMarkOverlay; зелёно-золотая — польза, красно-фиолетовая — вред).
# Убийство карты с АКТИВНОЙ меткой (все пути смерти врага идут через
# _kill_enemy_card) срабатывает эффект — полезный игроку или вредный; метка
# при этом тратится. Врага с меткой, умершего «естественно», эффект не даёт.
# Все пути смерти изнутри: _kill_enemy_card → _kill_mark_trigger → эффект
# (цепочки «метка убивает врага с меткой» ограничены глубиной 3).
var _kill_mark_chain := 0

func _kill_mark_chance() -> float:
					# Шанс метки для ВЫШЕДШЕЙ карты врага в текущем режиме (0.0 = меток нет).
					var params: Dictionary = Global.KILL_BONUS
					if Global.casino_battle_active:
						if str(Global.casino_battle_meta.get("kind", "")) == "run":
							return float(params.get("chance_run", 0.0))
						return 0.0
					if _is_mission_battle():
						return 0.0
					if _survival_active:
						return float(params.get("chance_survival", 0.0)) + float(params.get("chance_survival_per_phase", 0.0)) * float(maxi(0, _survival_phase - 1))
					return float(params.get("chance_standard", 0.0))

func _kill_mark_positive_share() -> float:
					var share := float(Global.KILL_BONUS.get("positive_share", 0.5))
					if _survival_active:
						share -= float(Global.KILL_BONUS.get("survival_negative_per_phase", 0.0)) * float(maxi(0, _survival_phase - 1))
					return clampf(share, 0.2, 1.0)

func _kill_mark_effect_params(effect: String) -> Dictionary:
					var raw_effects: Variant = Global.KILL_BONUS.get("effects", {})
					if not (raw_effects is Dictionary):
						return {}
					var raw_entry: Variant = (raw_effects as Dictionary).get(effect, {})
					return raw_entry if raw_entry is Dictionary else {}

# Случайный эффект нужного класса (польза/вред) по весам из Global.KILL_BONUS.
func _kill_mark_pick_effect() -> String:
					var effects: Dictionary = Global.KILL_BONUS.get("effects", {})
					var want_positive := randf() < _kill_mark_positive_share()
					var pool: Array[String] = []
					var total := 0.0
					for key_value in effects.keys():
						var key := str(key_value)
						if bool(Global.KILL_BONUS_POSITIVE.get(key, true)) != want_positive:
							continue
						if not (effects[key] is Dictionary):
							continue
						pool.append(key)
						total += float((effects[key] as Dictionary).get("weight", 1))
					if pool.is_empty():
						return ""
					var roll := randf() * total
					for key in pool:
						roll -= float(((effects[key] as Dictionary).get("weight", 1)))
						if roll <= 0.0:
							return key
					return pool[0]

func _kill_mark_title(effect: String) -> String:
					return LocX.t("kill_mark_name_" + effect)

# Описание метки с числом силы эффекта (для окна информации и журнала).
func _kill_mark_description(effect: String) -> String:
					var entry := _kill_mark_effect_params(effect)
					match effect:
						"heal_killer":
							return LocX.t("kill_mark_desc_heal_killer_d") % int(entry.get("percent", 30))
						"attack_up":
							return LocX.t("kill_mark_desc_attack_up_d") % int(entry.get("amount", 3))
						"heal_all":
							return LocX.t("kill_mark_desc_heal_all_d") % int(entry.get("amount", 8))
						"stun_enemies":
							return LocX.t("kill_mark_desc_stun_enemies_d") % int(entry.get("turns", 1))
						"damage_all_enemies":
							return LocX.t("kill_mark_desc_damage_all_enemies_d") % int(entry.get("amount", 12))
						"damage_all_players":
							return LocX.t("kill_mark_desc_damage_all_players_d") % int(entry.get("amount", 8))
						_:
							return LocX.t("kill_mark_desc_" + effect)

# v181: выдать метку вышедшей на стол карте врага (шанс по режиму).
func _kill_mark_try_assign(enemy_card: Card) -> void:
					if not is_instance_valid(enemy_card) or not enemy_card.is_enemy_card or _battle_over:
						return
					var chance := _kill_mark_chance()
					if chance <= 0.0 or randf() >= chance:
						return
					var effect := _kill_mark_pick_effect()
					if effect.is_empty():
						return
					var positive := bool(Global.KILL_BONUS_POSITIVE.get(effect, true))
					enemy_card.set_kill_mark(effect, int(Global.KILL_BONUS.get("turns", 3)), positive)
					var mark_color := Color(0.36, 0.92, 0.45) if positive else Color(0.95, 0.30, 0.40)
					_spawn_status_text(enemy_card.get_global_rect().get_center() + Vector2(0.0, -Card.CARD_SIZE.y * 0.25), LocX.t("kill_mark_arrived_s_d") % [_kill_mark_title(effect), int(Global.KILL_BONUS.get("turns", 3))], mark_color)
					_append_battle_journal_entry(LocX.t("kill_mark_journal_s_s") % [LocX.t(enemy_card.data.title), _kill_mark_title(effect)], "info", [enemy_card])

# v181: отсчёт меток — в КОНЦЕ хода игрока (в _do_end_turn, до боя): метка,
# поставленная врагом между ходами, живёт ровно turns ПОЛНЫХ ходов игрока.
# Истёкшая метка гаснет (рамка исчезает, журнал — «метка истекла»).
func _kill_mark_tick() -> void:
					for e_slot in enemy_slots:
						if not is_instance_valid(e_slot) or not is_instance_valid(e_slot.current_card):
							continue
						var enemy_card: Card = e_slot.current_card
						if not enemy_card.kill_mark_active():
							continue
						var effect := enemy_card.kill_mark_effect
						enemy_card.kill_mark_turns -= 1
						if enemy_card.kill_mark_turns > 0:
							enemy_card.set_kill_mark(effect, enemy_card.kill_mark_turns, enemy_card.kill_mark_positive)
							continue
						enemy_card.clear_kill_mark()
						_append_battle_journal_entry(LocX.t("kill_mark_expired_s_s") % [LocX.t(enemy_card.data.title), _kill_mark_title(effect)], "info", [enemy_card])

# «Убийца», когда карта врага умерла без явного источника (способность, цепочка):
# карта игрока, связанная с этим врагом, иначе случайная своя карта на столе.
func _kill_mark_pick_killer(dying: Card) -> Card:
					var dying_slot := dying.get_parent() as Slot
					var e_idx := enemy_slots.find(dying_slot) if is_instance_valid(dying_slot) else -1
					var connected: Array[Card] = []
					var any_player: Array[Card] = []
					for p_slot in player_slots:
						if not is_instance_valid(p_slot) or not is_instance_valid(p_slot.current_card) or not p_slot.current_card.is_on_board:
							continue
						any_player.append(p_slot.current_card)
						if e_idx >= 0 and p_slot.current_card.connections.values().has(e_idx) and not connected.has(p_slot.current_card):
							connected.append(p_slot.current_card)
					if not connected.is_empty():
						return connected.pick_random()
					if not any_player.is_empty():
						return any_player.pick_random()
					return null

# v181: СРАБАТЫВАНИЕ метки — из _kill_enemy_card ДО снятия врага со стола.
func _kill_mark_trigger(dying: Card, killer: Card) -> void:
					if not is_instance_valid(dying) or _battle_over:
						return
					var effect := dying.kill_mark_effect
					var positive := dying.kill_mark_positive
					dying.clear_kill_mark()
					if effect.is_empty() or _kill_mark_chain >= 3:
						return
					var killer_card: Card = null
					if is_instance_valid(killer) and killer.is_on_board and not killer.is_enemy_card:
						killer_card = killer
					else:
						killer_card = _kill_mark_pick_killer(dying)
					_show_kill_mark_banner(effect, positive, _kill_mark_banner_detail(effect, killer_card))
					AudioManager.play_sfx("heal" if positive else "hit")
					if is_instance_valid(log_lbl):
						log_lbl.text = LocX.t("kill_mark_log_s_s") % [LocX.t(dying.data.title), _kill_mark_title(effect)]
					_append_battle_journal_entry(LocX.t("kill_mark_journal_s_s") % [LocX.t(dying.data.title), _kill_mark_title(effect)], "damage_out" if positive else "damage_in", [dying, killer_card])
					_kill_mark_chain += 1
					match effect:
						"heal_killer":
							_kill_mark_heal_killer(killer_card)
						"attack_up":
							_kill_mark_attack_up(killer_card)
						"heal_all":
							_kill_mark_heal_all()
						"stun_enemies":
							_kill_mark_stun_enemies(dying)
						"kill_random_enemy":
							_kill_mark_kill_random_enemy(dying, killer_card)
						"damage_all_enemies":
							_kill_mark_damage_all_enemies(dying, killer_card)
						"dirty_killer":
							_kill_mark_dirty_killer(killer_card)
						"stun_killer":
							_kill_mark_stun_killer(killer_card)
						"damage_all_players":
							_kill_mark_damage_all_players()
					_kill_mark_chain -= 1

# v182: ЦЕНТРАЛЬНОЕ СООБЩЕНИЕ МЕТКИ — «МЕТКА СРАБОТАЛА: …» с глифом и описанием
# по ЦЕНТРУ экрана (не над картой: погибшая уже уходит на кладбище). Только
# визуально: панель не ловит мышь, следующее сообщение заменяет предыдущее.
var _kill_mark_banner_layer: CanvasLayer = null
var _kill_mark_banner: Control = null
var _kill_mark_banner_tween: Tween = null
# v182: номер фазы врага (растёт в начале каждого боя). Метка «стан» помечает
# карту игрока номером фазы — стан спадает, когда фаза врага ПОЛНОСТЬЮ прошла.
var _kill_mark_phase_serial: int = 0

# Описание срабатывания: текст эффекта + «карта „…“», если эффект бьёт/лечит убившую карту.
func _kill_mark_banner_detail(effect: String, killer_card: Card) -> String:
					var detail := _kill_mark_description(effect)
					if is_instance_valid(killer_card) and killer_card.data != null and effect in ["heal_killer", "attack_up", "dirty_killer", "stun_killer"]:
						detail += " · " + LocX.t("kill_mark_killer_line_s") % LocX.t(killer_card.data.title)
					return detail

func _show_kill_mark_banner(effect: String, positive: bool, detail: String) -> void:
					if not is_inside_tree():
						return
					if _kill_mark_banner_tween != null and _kill_mark_banner_tween.is_valid():
						_kill_mark_banner_tween.kill()
					_kill_mark_banner_tween = null
					if _kill_mark_banner != null and is_instance_valid(_kill_mark_banner):
						_kill_mark_banner.queue_free()
					_kill_mark_banner = null
					if _kill_mark_banner_layer == null or not is_instance_valid(_kill_mark_banner_layer):
						_kill_mark_banner_layer = CanvasLayer.new()
						_kill_mark_banner_layer.layer = 940
						_kill_mark_banner_layer.name = "KillMarkBannerLayer"
						add_child(_kill_mark_banner_layer)
					var mark_color := Color(0.36, 0.92, 0.45) if positive else Color(1.0, 0.42, 0.38)
					var center_box := CenterContainer.new()
					center_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
					center_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
					_kill_mark_banner_layer.add_child(center_box)
					var panel := PanelContainer.new()
					panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
					var panel_bg := ThemeManager.c("panel")
					panel_bg.a = 0.94
					panel.add_theme_stylebox_override("panel", Global.make_metallic_stylebox(panel_bg, mark_color, 2, 14, 14))
					center_box.add_child(panel)
					var row := HBoxContainer.new()
					row.mouse_filter = Control.MOUSE_FILTER_IGNORE
					row.add_theme_constant_override("separation", 14)
					panel.add_child(row)
					var icon := Card.KillMarkIcon.new(effect, mark_color)
					icon.custom_minimum_size = Vector2(44, 44)
					icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					row.add_child(icon)
					var column := VBoxContainer.new()
					column.mouse_filter = Control.MOUSE_FILTER_IGNORE
					column.add_theme_constant_override("separation", 2)
					row.add_child(column)
					var title_label := Label.new()
					title_label.text = LocX.t("kill_mark_fired_s") % _kill_mark_title(effect)
					title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					title_label.add_theme_font_size_override("font_size", 22)
					title_label.add_theme_color_override("font_color", mark_color)
					column.add_child(title_label)
					var detail_label := Label.new()
					detail_label.text = detail
					detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					detail_label.custom_minimum_size = Vector2(380, 0)
					detail_label.add_theme_font_size_override("font_size", 15)
					detail_label.add_theme_color_override("font_color", ThemeManager.c("text"))
					column.add_child(detail_label)
					panel.modulate.a = 0.0
					panel.scale = Vector2(0.86, 0.86)
					panel.resized.connect(func() -> void:
						panel.pivot_offset = panel.size * 0.5
					)
					_kill_mark_banner = panel
					var tw := create_tween()
					tw.set_parallel(true)
					tw.tween_property(panel, "modulate:a", 1.0, 0.18)
					tw.tween_property(panel, "scale", Vector2.ONE, 0.24).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
					tw.chain().tween_interval(1.8)
					tw.chain().tween_property(panel, "modulate:a", 0.0, 0.4)
					tw.chain().tween_callback(func() -> void:
						if is_instance_valid(center_box):
							center_box.queue_free()
					)
					_kill_mark_banner_tween = tw

# v182: ПОДСКАЗКА МЕТКИ при переносе своей карты на врага с меткой — «что будет,
# если ЭТА карта его убьёт». Окно исключительно визуальное (мышь не ловит),
# висит над картой врага, пока перетаскивание держится над ней.
var _kill_mark_hint_layer: CanvasLayer = null
var _kill_mark_hint: Control = null
var _kill_mark_hint_key: String = ""

func _kill_mark_link_hint_tick() -> void:
					var target: Card = null
					var dragged_card: Card = null
					if is_inside_tree() and not _battle_over and get_viewport().gui_is_dragging():
						var drag_data: Variant = get_viewport().gui_get_drag_data()
						if drag_data is Dictionary and (drag_data as Dictionary).get("card") is Card and not bool((drag_data as Dictionary).get("is_heal", false)):
							var candidate: Variant = (drag_data as Dictionary)["card"]
							if candidate is Card and is_instance_valid(candidate) and not (candidate as Card).is_enemy_card:
								dragged_card = candidate
								var mouse_pos := get_global_mouse_position()
								for e_slot in enemy_slots:
									if is_instance_valid(e_slot) and is_instance_valid(e_slot.current_card) and e_slot.current_card.is_on_board and e_slot.current_card.kill_mark_active() and e_slot.get_global_rect().has_point(mouse_pos):
										target = e_slot.current_card
										break
					if target == null:
						_hide_kill_mark_link_hint()
						return
					var key := "%d:%d:%s:%d" % [target.get_instance_id(), dragged_card.get_instance_id(), target.kill_mark_effect, target.kill_mark_turns]
					if key == _kill_mark_hint_key and _kill_mark_hint != null and is_instance_valid(_kill_mark_hint):
						return
					_hide_kill_mark_link_hint()
					_show_kill_mark_link_hint(target, dragged_card)
					_kill_mark_hint_key = key

func _hide_kill_mark_link_hint() -> void:
					_kill_mark_hint_key = ""
					if _kill_mark_hint != null and is_instance_valid(_kill_mark_hint):
						_kill_mark_hint.queue_free()
					_kill_mark_hint = null

# «Если ЭТА карта убьёт врага — …»: последствие для перетаскиваемой карты
# (эффекты, которые бьют/лечат именно убившую карту); прочие — общее описание.
func _kill_mark_link_consequence(effect: String, dragged_card: Card) -> String:
					var card_name := ""
					if is_instance_valid(dragged_card) and dragged_card.data != null:
						card_name = LocX.t(dragged_card.data.title)
					var params := _kill_mark_effect_params(effect)
					var consequence := ""
					match effect:
						"heal_killer":
							consequence = LocX.t("kill_mark_consequence_heal_killer_d") % int(params.get("percent", 30))
						"attack_up":
							consequence = LocX.t("kill_mark_consequence_attack_up_d") % int(params.get("amount", 3))
						"stun_killer":
							consequence = LocX.t("kill_mark_consequence_stun_killer_d") % int(params.get("turns", 1))
						"dirty_killer":
							consequence = LocX.t("kill_mark_consequence_dirty_killer")
						_:
							return _kill_mark_description(effect)
					return LocX.t("kill_mark_hint_if_s_s") % [card_name, consequence]

func _show_kill_mark_link_hint(enemy_card: Card, dragged_card: Card) -> void:
					if _kill_mark_hint_layer == null or not is_instance_valid(_kill_mark_hint_layer):
						_kill_mark_hint_layer = CanvasLayer.new()
						_kill_mark_hint_layer.layer = 480
						_kill_mark_hint_layer.name = "KillMarkHintLayer"
						add_child(_kill_mark_hint_layer)
					var effect := enemy_card.kill_mark_effect
					var mark_color := Color(0.36, 0.92, 0.45) if enemy_card.kill_mark_positive else Color(1.0, 0.42, 0.38)
					var panel := PanelContainer.new()
					panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
					var panel_bg := ThemeManager.c("panel")
					panel_bg.a = 0.97
					panel.add_theme_stylebox_override("panel", Global.make_metallic_stylebox(panel_bg, mark_color, 2, 10, 10))
					_kill_mark_hint_layer.add_child(panel)
					var column := VBoxContainer.new()
					column.mouse_filter = Control.MOUSE_FILTER_IGNORE
					column.add_theme_constant_override("separation", 4)
					panel.add_child(column)
					var head := HBoxContainer.new()
					head.mouse_filter = Control.MOUSE_FILTER_IGNORE
					head.add_theme_constant_override("separation", 8)
					column.add_child(head)
					var icon := Card.KillMarkIcon.new(effect, mark_color)
					icon.custom_minimum_size = Vector2(24, 24)
					icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					head.add_child(icon)
					var title_label := Label.new()
					title_label.text = LocX.t("kill_mark_heading") + " · " + _kill_mark_title(effect)
					title_label.add_theme_font_size_override("font_size", 18)
					title_label.add_theme_color_override("font_color", mark_color)
					head.add_child(title_label)
					var turns_label := Label.new()
					turns_label.text = LocX.t("kill_mark_turns_left_d") % enemy_card.kill_mark_turns
					turns_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
					UiStyle.style_muted(turns_label, 14)
					head.add_child(turns_label)
					var body := Label.new()
					body.text = _kill_mark_link_consequence(effect, dragged_card)
					body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
					body.custom_minimum_size = Vector2(330, 0)
					UiStyle.style_muted(body, 15)
					body.add_theme_color_override("font_color", ThemeManager.c("text"))
					column.add_child(body)
					_kill_mark_hint = panel
					# Позиция — над картой врага (или под ней, если сверху не хватает места), в пределах экрана.
					panel.resized.connect(func() -> void:
						if not is_instance_valid(panel) or not is_instance_valid(enemy_card) or not enemy_card.is_inside_tree():
							return
						var card_rect := enemy_card.get_global_rect()
						var view_size := panel.get_viewport_rect().size
						var pos := Vector2(card_rect.get_center().x - panel.size.x * 0.5, card_rect.position.y - panel.size.y - 10.0)
						pos.x = clampf(pos.x, 8.0, maxf(8.0, view_size.x - panel.size.x - 8.0))
						if pos.y < 8.0:
							pos.y = card_rect.end.y + 10.0
						panel.position = pos
					)

# --- польза игроку --------------------------------------------------------------

# ЛЕЧЕНИЕ: зоны убившей карты +percent% своего максимума, загрязнение снято.
func _kill_mark_heal_killer(killer_card: Card) -> void:
					if not is_instance_valid(killer_card) or not killer_card.is_on_board:
						return
					var percent := int(_kill_mark_effect_params("heal_killer").get("percent", 30))
					var healed_total := 0
					for zone_value in ["top", "front", "back"]:
						var zone := str(zone_value)
						var zone_max := int(killer_card.data.get("def_" + zone))
						if zone_max <= 0:
							continue
						var before_value := int(killer_card.get("current_" + zone))
						var after_value := mini(zone_max, before_value + maxi(1, roundi(float(zone_max) * float(percent) / 100.0)))
						killer_card.set("current_" + zone, after_value)
						healed_total += maxi(0, after_value - before_value)
						if zone == "top":
							killer_card.is_dirty_top = false
						elif zone == "front":
							killer_card.is_dirty_front = false
						else:
							killer_card.is_dirty_back = false
					killer_card.update_stats()
					if healed_total > 0:
						_spawn_dmg_text(_card_stat_center(killer_card, "top"), healed_total, true)
					# v187: журнал боя — лечение убившей карты (бафф, миниатюра).
					_append_battle_journal_entry(LocX.t("journal_buff_heal_s_d") % [LocX.t(killer_card.data.title), healed_total], "info", [killer_card])

# ЯРОСТЬ: убившей карте +amount атаки до конца боя (значок «+N» на карте).
func _kill_mark_attack_up(killer_card: Card) -> void:
					if not is_instance_valid(killer_card) or not killer_card.is_on_board:
						return
					var amount := maxi(1, int(_kill_mark_effect_params("attack_up").get("amount", 3)))
					killer_card.current_attack += amount
					killer_card.set_meta("kill_bonus_attack", int(killer_card.get_meta("kill_bonus_attack", 0)) + amount)
					killer_card.update_stats()
					_spawn_status_text(_get_attack_stat_global_center(killer_card), LocX.t("kill_mark_attack_up_d") % amount, Color(0.36, 0.92, 0.45))
					# v187: журнал боя — бафф «+N атаки» (миниатюра).
					_append_battle_journal_entry(LocX.t("journal_buff_attack_s_d") % [LocX.t(killer_card.data.title), amount], "damage_out", [killer_card])
					_kill_bonus_refresh_chips(killer_card)

# ГЛОТОК: слабое лечение всех своих карт на столе (+amount к каждой зоне).
func _kill_mark_heal_all() -> void:
					var amount := maxi(1, int(_kill_mark_effect_params("heal_all").get("amount", 8)))
					for p_slot in player_slots:
						if not is_instance_valid(p_slot) or not is_instance_valid(p_slot.current_card) or not p_slot.current_card.is_on_board:
							continue
						var player_card: Card = p_slot.current_card
						var healed_total := 0
						for zone_value in ["top", "front", "back"]:
							var zone := str(zone_value)
							var zone_max := int(player_card.data.get("def_" + zone))
							if zone_max <= 0:
								continue
							var before_value := int(player_card.get("current_" + zone))
							var after_value := mini(zone_max, before_value + amount)
							player_card.set("current_" + zone, after_value)
							healed_total += maxi(0, after_value - before_value)
						player_card.update_stats()
						if healed_total > 0:
							_spawn_dmg_text(_card_stat_center(player_card, "top"), healed_total, true)

# ПАРАЛИЧ: остальные враги на столе пропускают следующий ход (стан без «мести»).
func _kill_mark_stun_enemies(dying: Card) -> void:
					var turns := maxi(1, int(_kill_mark_effect_params("stun_enemies").get("turns", 1)))
					var stunned := 0
					for e_slot in enemy_slots:
						if not is_instance_valid(e_slot) or not is_instance_valid(e_slot.current_card):
							continue
						var enemy_card: Card = e_slot.current_card
						if enemy_card == dying or not enemy_card.is_on_board:
							continue
						enemy_card.stun_turns = maxi(enemy_card.stun_turns, turns)
						enemy_card.update_stats()
						_spawn_status_text(enemy_card.get_global_rect().get_center(), LocX.t("stun_the_card_cannot_act"), Color(0.62, 0.56, 0.9))
						stunned += 1
					if stunned > 0:
						_append_battle_journal_entry(LocX.t("casino_stun_log_d") % stunned, "info")

# ОХОТА: погибает случайный ДРУГОЙ враг на столе (его метка срабатывает тоже).
func _kill_mark_kill_random_enemy(dying: Card, killer_card: Card) -> void:
					var victims: Array[Card] = []
					for e_slot in enemy_slots:
						if is_instance_valid(e_slot) and is_instance_valid(e_slot.current_card) and e_slot.current_card != dying and e_slot.current_card.is_on_board and e_slot.current_card.current_defense > 0:
							victims.append(e_slot.current_card)
					if victims.is_empty():
						return
					var victim: Card = victims.pick_random()
					var victim_slot := victim.get_parent() as Slot
					if not is_instance_valid(victim_slot):
						return
					victim.current_defense = 0
					_append_battle_journal_entry(LocX.t("kill_mark_slain_s") % LocX.t(victim.data.title), "damage_out", [victim])
					_show_kill_mark_banner("kill_random_enemy", true, LocX.t("kill_mark_slain_s") % LocX.t(victim.data.title))
					_kill_enemy_card(victim, victim_slot, null, killer_card)

# ВЗРЫВ: damage урона всем остальным врагам на столе.
func _kill_mark_damage_all_enemies(dying: Card, killer_card: Card) -> void:
					var damage := maxi(1, int(_kill_mark_effect_params("damage_all_enemies").get("amount", 12)))
					for e_slot in enemy_slots:
						if not is_instance_valid(e_slot) or not is_instance_valid(e_slot.current_card):
							continue
						var enemy_card: Card = e_slot.current_card
						if enemy_card == dying or not enemy_card.is_on_board:
							continue
						enemy_card.current_defense = maxi(0, int(enemy_card.current_defense) - damage)
						_spawn_dmg_text(_card_stat_center(enemy_card, "hp"), damage)
						_record_damage_event(killer_card, enemy_card, "hp", _kill_mark_title("damage_all_enemies"), {}, damage)
						_apply_hit_impact(enemy_card, damage, true, false)
						if int(enemy_card.current_defense) <= 0:
							var death_slot := enemy_card.get_parent() as Slot
							if is_instance_valid(death_slot):
								_kill_enemy_card(enemy_card, death_slot, null, killer_card)

# --- вред игроку ----------------------------------------------------------------

# ЯД: все зоны убившей карты загрязнены (связывать ими нельзя до очистки/лечения).
func _kill_mark_dirty_killer(killer_card: Card) -> void:
					if not is_instance_valid(killer_card) or not killer_card.is_on_board:
						return
					if int(killer_card.data.def_top) > 0:
						killer_card.is_dirty_top = true
					if int(killer_card.data.def_front) > 0:
						killer_card.is_dirty_front = true
						killer_card.is_water_shield_front = false
					if int(killer_card.data.def_back) > 0:
						killer_card.is_dirty_back = true
						killer_card.is_water_shield_back = false
					killer_card.update_stats()
					# v187: журнал боя — дебафф «все зоны загрязнены» (миниатюра).
					_append_battle_journal_entry(LocX.t("journal_debuff_dirt_s") % LocX.t(killer_card.data.title), "damage_in", [killer_card])
					_spawn_status_text(_card_stat_center(killer_card, "top"), LocX.t("kill_mark_dirty_badge"), Color(1.0, 0.42, 0.38))

# СТАН: убившая карта пропускает следующую контратаку и не связывается (см.
# _kill_bonus_card_stunned / _kill_bonus_recover_stuns).
func _kill_mark_stun_killer(killer_card: Card) -> void:
					if not is_instance_valid(killer_card) or not killer_card.is_on_board:
						return
					_kill_bonus_stun_player_card(killer_card)

# ГРЯЗНЫЙ ВЗРЫВ: damage урона каждой своей карте на столе (по каждой зоне).
func _kill_mark_damage_all_players() -> void:
					var damage := maxi(1, int(_kill_mark_effect_params("damage_all_players").get("amount", 8)))
					for p_slot in player_slots:
						if not is_instance_valid(p_slot) or not is_instance_valid(p_slot.current_card) or not p_slot.current_card.is_on_board:
							continue
						var player_card: Card = p_slot.current_card
						for zone_value in ["top", "front", "back"]:
							var zone := str(zone_value)
							if int(player_card.data.get("def_" + zone)) <= 0:
								continue
							player_card.set("current_" + zone, maxi(0, int(player_card.get("current_" + zone)) - damage))
						player_card.update_stats()
						_spawn_dmg_text(_card_stat_center(player_card, "top"), damage)
						_record_damage_event(player_card, player_card, "top", _kill_mark_title("damage_all_players"), {}, damage)
						if _is_card_dead(player_card) and not _is_multi_defense_death_deferred(player_card):
							_kill_player_card(player_card, p_slot)

# --- СТАН карты игрока (метка «стан») ------------------------------------------
# v181/v182: карта ИГРОКА со станом (stun_turns > 0; значок стана — стандартный,
# карта ТЕМНЕЕТ на время стана): контратак НЕТ (множитель 0 в формуле, все удары
# фазы врага), новые связи не ставятся (Card.can_add_connection / has_clean_defense),
# авто-цель её не выбирает, «Мокрая» и ловушки не срабатывают. Держится ДО КОНЦА
# следующей фазы врага (см. _kill_bonus_recover_stuns в начале хода игрока).

func _kill_bonus_card_stunned(card: Card) -> bool:
					return is_instance_valid(card) and not card.is_enemy_card and card.stun_turns > 0

func _kill_bonus_counter_factor(card: Card) -> float:
					return 0.0 if _kill_bonus_card_stunned(card) else 1.0

func _kill_bonus_stun_player_card(card: Card) -> void:
				if not is_instance_valid(card) or card.is_enemy_card or not card.is_on_board:
					return
				# v196: СТАН РАЗРЫВАЕТ СВЯЗИ карты. Связи и авто-связи сохраняются в meta
				# kill_bonus_stun_saved ({connections, auto_locked}) и снимаются: застаненная карта
				# больше не держит врагов (в том числе мультиатакующих), не считается блокером
				# (_get_blockers_for) и не входит в группы мультизащиты. Снятие стана возвращает
				# то, что ещё легально (_kill_bonus_restore_stun_connections).
				if card.stun_turns <= 0 and not card.has_meta("kill_bonus_stun_saved"):
					card.set_meta("kill_bonus_stun_saved", {
						"connections": card.connections.duplicate(),
						"auto_locked": card.auto_locked.duplicate(true)
					})
				card.stun_turns = maxi(card.stun_turns, 1)
				card.set_meta("kill_bonus_stun_phase", _kill_mark_phase_serial)
				card.remove_meta("kill_bonus_stun_noted")
				card.update_stats()
				card.connections.clear()
				card.auto_locked.clear()
				card.update_defense_label()
				_update_lines_and_auras()
				_check_stan_validity()
				_spawn_status_text(card.get_global_rect().get_center(), LocX.t("stun_the_card_cannot_act"), Color(0.62, 0.56, 0.9))
				# v187: журнал боя — стан карты игрока как дебафф (миниатюра).
				_append_battle_journal_entry(LocX.t("journal_debuff_stun_s") % LocX.t(card.data.title), "damage_in", [card])

# Контратака застанённой карты пропала: надпись «СТАН: контратаки нет» — один раз
# за фазу врага на карту (при серии ударов не мельтешило).
func _kill_bonus_note_suppressed_counter(card: Card) -> void:
					if not _kill_bonus_card_stunned(card):
						return
					if int(card.get_meta("kill_bonus_stun_noted", -1)) == _kill_mark_phase_serial:
						return
					card.set_meta("kill_bonus_stun_noted", _kill_mark_phase_serial)
					_spawn_status_text(_get_attack_stat_global_center(card), LocX.t("kill_mark_stunned_no_counter"), Color(0.62, 0.56, 0.9))

# Начало хода игрока: стан спадает, только когда ПОЛНОСТЬЮ прошла фаза врага после
# его наложения — карта темнеет на один свой ход и один ход врага, ничего не делая.
func _kill_bonus_recover_stuns() -> void:
				for p_slot in player_slots:
					if not is_instance_valid(p_slot) or not is_instance_valid(p_slot.current_card):
						continue
					var player_card: Card = p_slot.current_card
					var has_saved: bool = player_card.has_meta("kill_bonus_stun_saved")
					if not player_card.has_meta("kill_bonus_stun_phase") and not has_saved:
						continue
					var set_phase := int(player_card.get_meta("kill_bonus_stun_phase", _kill_mark_phase_serial))
					var stun_expired: bool = player_card.has_meta("kill_bonus_stun_phase") and _kill_bonus_card_stunned(player_card) and _kill_mark_phase_serial > set_phase
					if stun_expired:
						player_card.stun_turns = 0
						player_card.remove_meta("kill_bonus_stun_phase")
						player_card.remove_meta("kill_bonus_stun_noted")
						player_card.update_stats()
						_spawn_status_text(player_card.get_global_rect().get_center(), LocX.t("kill_mark_recovered"), Color(0.6, 0.9, 0.6))
					# v196: стан спал (или снят иным путём) — связи, снятые станом, возвращаются,
					# если они ещё легальны; нелегальные отбрасываются.
					if stun_expired or (has_saved and not _kill_bonus_card_stunned(player_card)):
						_kill_bonus_restore_stun_connections(player_card)

# v196: возврат связей, снятых станом карты игрока (meta kill_bonus_stun_saved).
# Возвращаются только легальные связи: враг жив и на столе, защита зоны больше нуля,
# зона не загрязнена и граф связей остаётся корректным (_connection_graph_is_valid).
# Нелегальные отбрасываются. После восстановления — линии/ауры и проверка СТАНОВ.
func _kill_bonus_restore_stun_connections(card: Card) -> void:
				if not is_instance_valid(card):
					return
				if not card.is_on_board or card.is_enemy_card:
					if card.has_meta("kill_bonus_stun_saved"):
						card.remove_meta("kill_bonus_stun_saved")
					return
				if not card.has_meta("kill_bonus_stun_saved"):
					return
				var saved: Dictionary = card.get_meta("kill_bonus_stun_saved", {})
				card.remove_meta("kill_bonus_stun_saved")
				var saved_connections: Dictionary = saved.get("connections", {})
				var saved_auto_locked: Dictionary = saved.get("auto_locked", {})
				var restored_any := false
				for zone_variant in ["top", "front", "back"]:
					if not saved_connections.has(zone_variant):
						continue
					var enemy_idx := int(saved_connections[zone_variant])
					if enemy_idx < 0 or enemy_idx >= enemy_slots.size():
						continue
					var enemy_card: Card = enemy_slots[enemy_idx].current_card
					if not is_instance_valid(enemy_card) or not enemy_card.is_on_board or enemy_card.data == null:
						continue
					if int(card.get("current_" + zone_variant)) <= 0 or bool(card.get("is_dirty_" + zone_variant)):
						continue
					if card.connections.has(zone_variant):
						continue
					card.connections[zone_variant] = enemy_idx
					if not _connection_graph_is_valid():
						card.connections.erase(zone_variant)
						continue
					if bool(saved_auto_locked.get(zone_variant, false)):
						card.auto_locked[zone_variant] = true
					restored_any = true
				if restored_any:
					card.update_defense_label()
				_update_lines_and_auras()
				_check_stan_validity()

# v181: значок «+N» к атаке (метка «ярость») на карте — в бою забега входит в
# общий список бафов (_casino_status_lists), в остальных боях ставится отдельно.
func _kill_bonus_attack_text(card: Card) -> String:
					var bonus := int(card.get_meta("kill_bonus_attack", 0)) if is_instance_valid(card) and card.has_meta("kill_bonus_attack") else 0
					return LocX.t("kill_mark_attack_up_d") % bonus if bonus > 0 else ""

func _kill_bonus_refresh_chips(card: Card) -> void:
					if not is_instance_valid(card):
						return
					if Global.casino_battle_active:
						_refresh_card_status_chips(card)
						return
					var buff_texts: Array[String] = []
					var attack_text := _kill_bonus_attack_text(card)
					if not attack_text.is_empty():
						buff_texts.append(attack_text)
					card.set_battle_statuses(buff_texts, [])
# ========== v181: ВЫЖИВАНИЕ — ПРОДОЛЖЕНИЕ С ТОГО ЖЕ ХОДА И ФИНАЛ В ЛЮБОЙ МОМЕНТ
# Выход в меню из выживания (пауза → «В МЕНЮ») больше не теряет забег. Battle.gd
# делает СНИМОК боя (стол обеих сторон со связями/грязью/станами/метками, рука,
# остаток колоды, энергия, фаза и счётчики); Global хранит его в профиле, а
# пункт меню «ВЫЖИВАНИЕ» предлагает продолжить с ТОГО ЖЕ хода (Battle.gd
# восстанавливает состояние в _ready и отдаёт ход игроку). Снимок берётся в
# спокойный момент: в начале хода игрока (после раздачи) и при каждом открытии
# паузы вне анимаций; выход посреди боя фазы откатывает ход к его началу.
# Кнопка «ЗАВЕРШИТЬ И ЗАБРАТЬ НАГРАДУ» (пауза) заканчивает выживание в любой
# момент хода игрока с экраном результата и наградой за прожитые ходы/фазу.

# Снимок состояния на НАЧАЛО текущего хода игрока (страховка для выхода во время анимаций).
var _survival_turn_snapshot: Dictionary = {}

func is_survival_battle() -> bool:
					return _survival_active and not _battle_over

func can_finish_survival_now() -> bool:
					return _survival_active and not _battle_over and not _busy

# v181: завершить выживание СЕЙЧАС (вызов — из меню паузы): экран результата
# с наградой за прожитые ходы и достигнутую фазу (та же формула, что при гибели).
func survival_finish_now() -> void:
					if not can_finish_survival_now():
						return
					get_tree().paused = false
					# Звук поражения не играет: это добровольный финиш, а не проигрыш.
					_lose_sfx_played = true
					_append_battle_journal_entry(LocX.t("survival_finished_early"), "info")
					_show_end_game_ui(false)

# v181: сохранение снимка при уходе в меню (вызывает PauseMenu.gd); после
# «НАЧАТЬ ЗАНОВО» сохранение стирается (новый забег вместо старого).
func survival_store_snapshot() -> void:
					if not _survival_active or _battle_over:
						return
					var snapshot := _survival_capture_snapshot() if not _busy else _survival_turn_snapshot
					Global.save_survival_snapshot(snapshot)

func survival_clear_snapshot() -> void:
					Global.clear_survival_save()

# --- СНИМОК ---------------------------------------------------------------------

func _survival_capture_traits(card: Card) -> Array:
					var traits: Array = []
					if not is_instance_valid(card) or card.data == null:
						return traits
					for trait_value in card.data.card_traits:
						traits.append(int(trait_value))
					return traits

func _survival_capture_connections(card: Card) -> Dictionary:
					var conns: Dictionary = {}
					if not is_instance_valid(card):
						return conns
					for zone_key in card.connections.keys():
						conns[str(zone_key)] = int(card.connections[zone_key])
					return conns

func _survival_capture_player_card(card: Card) -> Dictionary:
					var state: Dictionary = {}
					if not is_instance_valid(card) or card.data == null:
						return state
					var source := card.source_data if card.source_data != null else card.data
					state["id"] = str(source.database_id)
					state["level"] = int(card.progress_level)
					state["uid"] = int(card.get_meta("battle_copy_uid", 0))
					state["attack"] = int(card.data.attack)
					state["defense"] = int(card.data.defense)
					state["front"] = int(card.data.def_front)
					state["top"] = int(card.data.def_top)
					state["back"] = int(card.data.def_back)
					state["traits"] = _survival_capture_traits(card)
					state["cur_attack"] = int(card.current_attack)
					state["cur_front"] = int(card.current_front)
					state["cur_top"] = int(card.current_top)
					state["cur_back"] = int(card.current_back)
					state["dirty_top"] = bool(card.is_dirty_top)
					state["dirty_front"] = bool(card.is_dirty_front)
					state["dirty_back"] = bool(card.is_dirty_back)
					state["water_front"] = bool(card.is_water_shield_front)
					state["water_back"] = bool(card.is_water_shield_back)
					state["conns"] = _survival_capture_connections(card)
					state["auto_locked"] = card.auto_locked.duplicate(true)
					state["stun"] = int(card.stun_turns)
					state["stun_phase"] = int(card.get_meta("kill_bonus_stun_phase", _kill_mark_phase_serial))
					state["bonus_attack"] = int(card.get_meta("kill_bonus_attack", 0))
					state["flat_mods"] = card.casino_run_flat_mods.duplicate(true)   # v187: прибавки шлепка
					state["slap"] = int(card.get_meta("slap_defense", 0))
					state["slap_zones"] = (card.get_meta("slap_zones", {}) as Dictionary).duplicate(true)   # v196: записи ШЛЕПКА по зонам
					state["stun_saved"] = (card.get_meta("kill_bonus_stun_saved", {}) as Dictionary).duplicate(true)   # v196: связи, снятые станом
					state["team_id"] = str(card.active_team_id)
					state["team_bonuses"] = card.active_team_bonus_values.duplicate(true)
					state["team_title"] = str(card.get_meta("active_team_title", ""))
					state["played_turn"] = int(card.played_turn)
					var stunned: Array = []
					for e_index in card.stunned_enemies:
						stunned.append(int(e_index))
					state["stunned_enemies"] = stunned
					return state

func _survival_capture_enemy_card(card: Card) -> Dictionary:
					var state: Dictionary = {}
					if not is_instance_valid(card) or card.data == null:
						return state
					var source := card.source_data if card.source_data != null else card.data
					state["id"] = str(source.database_id)
					state["attack"] = int(card.data.attack)
					state["defense"] = int(card.data.defense)
					state["traits"] = _survival_capture_traits(card)
					state["cur_attack"] = int(card.current_attack)
					state["cur_hp"] = int(card.current_defense)
					state["stun"] = int(card.stun_turns)
					state["enraged"] = bool(card.is_enraged)
					var grudge_slot: Slot = null
					if is_instance_valid(card.grudge_stunner):
						grudge_slot = card.grudge_stunner.get_parent() as Slot
					state["grudge"] = player_slots.find(grudge_slot) if is_instance_valid(grudge_slot) else -1
					state["conns"] = _survival_capture_connections(card)
					state["team_id"] = str(card.active_team_id)
					state["team_bonuses"] = card.active_team_bonus_values.duplicate(true)
					state["team_title"] = str(card.get_meta("active_team_title", ""))
					var mark: Dictionary = {}
					if card.kill_mark_active():
						mark = {"effect": str(card.kill_mark_effect), "turns": int(card.kill_mark_turns), "positive": bool(card.kill_mark_positive)}
					state["mark"] = mark
					return state

func _survival_capture_enemy_data(card_data: CardData) -> Dictionary:
					return {"id": str(card_data.database_id), "attack": int(card_data.attack), "defense": int(card_data.defense)}

# СНИМОК боя. Только простые типы (словари/списки/числа/строки) — хранится в профиле.
func _survival_capture_snapshot() -> Dictionary:
					var snapshot: Dictionary = {
						"version": 1,
						"turn": int(turn),
						"energy": int(player_energy),
						"phase": int(_survival_phase),
						"enemy_turns": int(_survival_enemy_turns),
						"turns_survived": int(_survival_turns_survived),
						"level_overrides": Global.deck_card_level_overrides.duplicate(true),
						"copy_overrides": Global.deck_card_copy_uids.duplicate(true),
						"deck": [],
						"hand": [],
						"dead": [],
						"player_board": [],
						"enemy_board": [],
						"enemy_hand": [],
						"enemy_deck": [],
						"activated": _activated_team_sides.duplicate(true),
						"deployed": _team_deployed_sides.duplicate(true),
						"team_perks": _team_member_perk_cards.duplicate(true),
					}
					for deck_value in player_deck:
						if deck_value is CardData and deck_value != null:
							snapshot["deck"].append(str((deck_value as CardData).database_id))
					if is_instance_valid(hand):
						for hand_value in hand.cards:
							if is_instance_valid(hand_value) and hand_value.data != null:
								var hand_source := hand_value.source_data if hand_value.source_data != null else hand_value.data
								snapshot["hand"].append(str(hand_source.database_id))
					for dead_value in _dead_player_card_datas:
						if dead_value != null:
							snapshot["dead"].append(str((dead_value as CardData).database_id))
					for p_index in range(player_slots.size()):
						var p_card: Card = player_slots[p_index].current_card if is_instance_valid(player_slots[p_index]) else null
						snapshot["player_board"].append(_survival_capture_player_card(p_card))
					for e_index in range(enemy_slots.size()):
						var e_card: Card = enemy_slots[e_index].current_card if is_instance_valid(enemy_slots[e_index]) else null
						snapshot["enemy_board"].append(_survival_capture_enemy_card(e_card))
					for hand_data in enemy_hand:
						if hand_data != null:
							snapshot["enemy_hand"].append(_survival_capture_enemy_data(hand_data))
					for deck_data in enemy_deck:
						if deck_data != null:
							snapshot["enemy_deck"].append(_survival_capture_enemy_data(deck_data))
					return snapshot

# --- ВОССТАНОВЛЕНИЕ -------------------------------------------------------------

func _survival_apply_saved_data(card: Card, state: Dictionary) -> void:
					if not is_instance_valid(card) or card.data == null:
						return
					card.data.attack = int(state.get("attack", card.data.attack))
					card.data.defense = int(state.get("defense", card.data.defense))
					card.data.def_front = int(state.get("front", card.data.def_front))
					card.data.def_top = int(state.get("top", card.data.def_top))
					card.data.def_back = int(state.get("back", card.data.def_back))
					var traits: Array = []
					for trait_value in state.get("traits", []):
						traits.append(int(trait_value))
					card.data.card_traits = traits

# Активная команда на карте: обложки команды, id, бонус (статы уже сохранены в данных).
func _survival_apply_saved_team(card: Card, state: Dictionary) -> void:
					var team_id := str(state.get("team_id", ""))
					if team_id.is_empty() or not is_instance_valid(card):
						return
					var covers: Variant = {}
					for team in _team_definitions:
						if is_instance_valid(team) and str(team.get("team_id")) == team_id:
							covers = team.get("alternate_covers")
							break
					card.set_meta("active_team_title", str(state.get("team_title", "")))
					# v82: set_team_effect с ПУСТЫМИ бонусами не меняет статы — только арт и id команды.
					card.set_team_effect(team_id, {}, covers, true)
					card.active_team_bonus_values = (state.get("team_bonuses", {}) as Dictionary).duplicate(true)

func _survival_connect_board_signals(card: Card, is_enemy: bool) -> void:
					card.set_meta("battle_rmb_click_mode", true)   # v137: мышь2 — клик-переключение
					card.can_drag = true
					card.preview_show.connect(_show_preview)
					card.preview_hide.connect(_hide_preview)
					card.drag_started.connect(_on_card_drag_started)
					card.drag_ended.connect(_on_card_drag_ended)
					card.pressed.connect(_on_card_single_click)
					card.double_clicked.connect(_on_card_double_click)
					card.heal_dropped_on_me.connect(_on_heal_dropped)
					card.mouse_filter = Control.MOUSE_FILTER_PASS if is_enemy else Control.MOUSE_FILTER_STOP

func _survival_seat_card(card: Card, slot: Slot, is_enemy: bool) -> void:
					slot.add_child(card)
					slot.current_card = card
					card.top_level = false
					card.z_as_relative = true
					card.z_index = 0
					card.position = Vector2.ZERO
					card.rotation = 0.0
					card.scale = Vector2.ONE
					card.is_on_board = true
					card.set_board_mode()
					_survival_connect_board_signals(card, is_enemy)

func _survival_restore_player_card(state: Dictionary, slot: Slot) -> Card:
					var base := CardDatabase.get_player_card_by_id(str(state.get("id", "")))
					if base == null or not is_instance_valid(slot):
						return null
					var card := Card.new()
					card.setup(base, false, false, false, clampi(int(state.get("level", 1)), 1, 3))
					_survival_apply_saved_data(card, state)
					card.current_attack = int(state.get("cur_attack", card.data.attack))
					card.current_front = int(state.get("cur_front", card.data.def_front))
					card.current_top = int(state.get("cur_top", card.data.def_top))
					card.current_back = int(state.get("cur_back", card.data.def_back))
					card.is_dirty_top = bool(state.get("dirty_top", false))
					card.is_dirty_front = bool(state.get("dirty_front", false))
					card.is_dirty_back = bool(state.get("dirty_back", false))
					card.is_water_shield_front = bool(state.get("water_front", false))
					card.is_water_shield_back = bool(state.get("water_back", false))
					card.auto_locked = (state.get("auto_locked", {}) as Dictionary).duplicate(true)
					card.stun_turns = int(state.get("stun", 0))
					if card.stun_turns > 0:
						# v182: номер фазы — ТЕКУЩИЙ (серийные номера в новом бою начинаются с 0):
						# стан держится до конца ближайшей фазы врага после продолжения.
						card.set_meta("kill_bonus_stun_phase", _kill_mark_phase_serial)
					var bonus_attack := int(state.get("bonus_attack", 0))
					if bonus_attack > 0:
						card.set_meta("kill_bonus_attack", bonus_attack)
					# v187: прибавки шлепка — статы карты уже восстановлены из снимка, восстанавливаются только записи.
					var saved_flat_mods: Variant = state.get("flat_mods", {})
					if saved_flat_mods is Dictionary:
						card.casino_run_flat_mods = (saved_flat_mods as Dictionary).duplicate(true)
					var saved_slap := int(state.get("slap", 0))
					if saved_slap > 0:
						card.set_meta("slap_defense", saved_slap)
					var saved_slap_zones: Variant = state.get("slap_zones", {})
					if saved_slap_zones is Dictionary and not (saved_slap_zones as Dictionary).is_empty():
						card.set_meta("slap_zones", (saved_slap_zones as Dictionary).duplicate(true))   # v196
					var saved_stun_saved: Variant = state.get("stun_saved", {})
					if saved_stun_saved is Dictionary and not (saved_stun_saved as Dictionary).is_empty():
						card.set_meta("kill_bonus_stun_saved", (saved_stun_saved as Dictionary).duplicate(true))   # v196
					_survival_apply_saved_team(card, state)
					var copy_uid := int(state.get("uid", 0))
					if copy_uid > 0:
						card.set_meta("battle_copy_uid", copy_uid)
					card.played_turn = int(state.get("played_turn", -1))
					var stunned: Array[int] = []
					for e_index_value in state.get("stunned_enemies", []):
						stunned.append(int(e_index_value))
					card.stunned_enemies = stunned
					card.received_play_experience = true
					_survival_seat_card(card, slot, false)
					card.update_stats()
					return card

func _survival_restore_enemy_card(state: Dictionary, slot: Slot) -> Card:
					var base := CardDatabase.get_enemy_card_by_id(str(state.get("id", "")))
					if base == null or not is_instance_valid(slot):
						return null
					var data := base.duplicate(true) as CardData
					if data == null:
						return null
					var card := Card.new()
					card.setup(data, false, false, true)
					_survival_apply_saved_data(card, state)
					card.current_attack = int(state.get("cur_attack", card.data.attack))
					card.current_defense = int(state.get("cur_hp", card.data.defense))
					card.stun_turns = int(state.get("stun", 0))
					card.is_enraged = bool(state.get("enraged", false))
					_survival_apply_saved_team(card, state)
					var mark_raw: Variant = state.get("mark", {})
					if mark_raw is Dictionary and not (mark_raw as Dictionary).is_empty():
						card.set_kill_mark(str((mark_raw as Dictionary).get("effect", "")), int((mark_raw as Dictionary).get("turns", 0)), bool((mark_raw as Dictionary).get("positive", true)))
					_survival_seat_card(card, slot, true)
					card.update_stats()
					return card

func _survival_enemy_data_from(entry: Variant) -> CardData:
					if not (entry is Dictionary):
						return null
					var base := CardDatabase.get_enemy_card_by_id(str((entry as Dictionary).get("id", "")))
					if base == null:
						return null
					var data := base.duplicate(true) as CardData
					if data == null:
						return null
					data.attack = int((entry as Dictionary).get("attack", base.attack))
					data.defense = int((entry as Dictionary).get("defense", base.defense))
					return data

# Восстановление боя из снимка: рука → стол → связи/месть → колоды врага → интерфейс.
func _survival_restore_from(snapshot: Dictionary) -> void:
					var overrides_raw: Variant = snapshot.get("level_overrides", {})
					if overrides_raw is Dictionary:
						Global.deck_card_level_overrides = (overrides_raw as Dictionary).duplicate(true)
					var copies_raw: Variant = snapshot.get("copy_overrides", {})
					if copies_raw is Dictionary:
						Global.deck_card_copy_uids = (copies_raw as Dictionary).duplicate(true)
					turn = maxi(0, int(snapshot.get("turn", 1)))
					player_energy = maxi(0, int(snapshot.get("energy", 0)))
					_survival_phase = maxi(1, int(snapshot.get("phase", 1)))
					_survival_enemy_turns = maxi(0, int(snapshot.get("enemy_turns", 0)))
					_survival_turns_survived = maxi(0, int(snapshot.get("turns_survived", turn)))
					var activated_raw: Variant = snapshot.get("activated", {})
					if activated_raw is Dictionary:
						_activated_team_sides = (activated_raw as Dictionary).duplicate(true)
					var deployed_raw: Variant = snapshot.get("deployed", {})
					if deployed_raw is Dictionary:
						_team_deployed_sides = (deployed_raw as Dictionary).duplicate(true)
					var perks_raw: Variant = snapshot.get("team_perks", {})
					if perks_raw is Dictionary:
						_team_member_perk_cards = (perks_raw as Dictionary).duplicate(true)
					# Рука (порядок как был).
					if is_instance_valid(hand):
						for hand_id_value in snapshot.get("hand", []):
							var hand_data := CardDatabase.get_player_card_by_id(str(hand_id_value))
							if hand_data == null:
								continue
							var hand_card := Card.new()
							hand_card.setup(hand_data, false, false, false, Global.get_deck_card_battle_level(hand_data))
							var hand_uid := Global.get_deck_card_copy_uid(hand_data)
							if hand_uid > 0:
								hand_card.set_meta("battle_copy_uid", hand_uid)
							hand.add_card(hand_card)
					# Стол.
					var saved_player_board: Array = snapshot.get("player_board", [])
					var saved_enemy_board: Array = snapshot.get("enemy_board", [])
					for p_index in range(mini(player_slots.size(), saved_player_board.size())):
						var p_state: Variant = saved_player_board[p_index]
						if p_state is Dictionary and not (p_state as Dictionary).is_empty():
							_survival_restore_player_card(p_state as Dictionary, player_slots[p_index])
					for e_index in range(mini(enemy_slots.size(), saved_enemy_board.size())):
						var e_state: Variant = saved_enemy_board[e_index]
						if e_state is Dictionary and not (e_state as Dictionary).is_empty():
							_survival_restore_enemy_card(e_state as Dictionary, enemy_slots[e_index])
					# Связи и «месть» — когда все карты на местах.
					for p_index in range(mini(player_slots.size(), saved_player_board.size())):
						var p_state: Variant = saved_player_board[p_index]
						if not (p_state is Dictionary):
							continue
						var p_card := player_slots[p_index].current_card
						if not is_instance_valid(p_card):
							continue
						p_card.connections = ((p_state as Dictionary).get("conns", {}) as Dictionary).duplicate(true)
						p_card.update_defense_label()
						p_card.update_stats()
					for e_index in range(mini(enemy_slots.size(), saved_enemy_board.size())):
						var e_state: Variant = saved_enemy_board[e_index]
						if not (e_state is Dictionary):
							continue
						var e_card := enemy_slots[e_index].current_card
						if not is_instance_valid(e_card):
							continue
						e_card.connections = ((e_state as Dictionary).get("conns", {}) as Dictionary).duplicate(true)
						var grudge_index := int((e_state as Dictionary).get("grudge", -1))
						if grudge_index >= 0 and grudge_index < player_slots.size() and is_instance_valid(player_slots[grudge_index].current_card):
							e_card.grudge_stunner = player_slots[grudge_index].current_card
						e_card.update_stats()
					# Колода и рука врага (выживание: масштабированные копии).
					enemy_hand.clear()
					for hand_entry_value in snapshot.get("enemy_hand", []):
						var hand_enemy := _survival_enemy_data_from(hand_entry_value)
						if hand_enemy != null:
							enemy_hand.append(hand_enemy)
					enemy_deck.clear()
					for deck_entry_value in snapshot.get("enemy_deck", []):
						var deck_enemy := _survival_enemy_data_from(deck_entry_value)
						if deck_enemy != null:
							enemy_deck.append(deck_enemy)
					_dead_player_card_datas.clear()
					for dead_id_value in snapshot.get("dead", []):
						var dead_data := CardDatabase.get_player_card_by_id(str(dead_id_value))
						if dead_data != null:
							_dead_player_card_datas.append(dead_data)
					# Начало хода игрока — как после раздачи.
					_check_stan_validity()
					_kill_bonus_recover_stuns()
					_update_lines_and_auras()
					_refresh_all_card_status_chips()
					turn_lbl.text = LocX.t("battle_turn") + str(turn)
					log_lbl.text = LocX.t("survival_resumed_log_d") % turn
					_update_enemy_hand_ui()
					_refresh_ui()
					if is_instance_valid(end_turn_btn):
						end_turn_btn.disabled = false
					_survival_turn_snapshot = _survival_capture_snapshot()
					_busy = false
# ========== ХОД ВРАГА ==========

func _enemy_play() -> void:
				if _battle_over: return
				# v88: ФЛИРТ — враг пропускает свой ПЕРВЫЙ ход (не выкладывает карту).
				if not _casino_flirt_used and _casino_flag("casino_flirt"):
						_casino_flirt_used = true
						log_lbl.text = LocX.t("casino_flirt_skip")
						return
				# v179: ВЫЖИВАНИЕ — свой ход противника (фазы, несколько карт за ход).
				if _survival_active:
						await _survival_enemy_play()
						return
				# v179: обычный бой — враг добирает до «enemy_hand_max» карт (было 5).
				var enemy_hand_cap := maxi(1, int(Global.STANDARD_BATTLE.get("enemy_hand_max", 4)))
				if enemy_hand.size() < enemy_hand_cap and not enemy_deck.is_empty():
						enemy_hand.append(enemy_deck.pop_back()); _update_enemy_hand_ui()
						await _wait(0.3)
				if enemy_hand.is_empty():
						# v49: в миссии все карты уже на столе — ход противника
						# состоит из перков начала хода и обновления линий.
						if _is_mission_battle():
							_apply_per_turn_perks(enemy_slots, LocX.t("enemy_card"))
							await _wait(0.3)
							_update_lines_and_auras()
						return

				# v29: перки начала хода врага («Мокрая») — до розыгрыша. v39: вызов РАСКОММЕНТИРОВАН.
				_apply_per_turn_perks(enemy_slots, LocX.t("enemy_card"))
				# v29: карта с «Автоцелью» не разыгрывается ПЕРВОЙ — если в руке есть
				# другие карты, враг разыграет одну из них.
				var data: CardData = enemy_hand[0]
				if data != null and data.card_traits.has(CardData.CardTrait.AUTO_TARGET) and enemy_hand.size() > 1:
						for alternative in enemy_hand:
							if alternative != null and not alternative.card_traits.has(CardData.CardTrait.AUTO_TARGET):
								data = alternative
								break
				await _deploy_enemy_card_data(data)
				await _wait(0.3)

# ========== v179: ВЫЖИВАНИЕ — ХОД ПРОТИВНИКА ==========
# Карт за ход = номер фазы (потолок max_cards_per_turn). Фаза растёт на 1
# каждые turns_per_phase ходов противника: ходы 1–5 — ФАЗА 1 (по 1 карте),
# 6–10 — ФАЗА 2 (по 2), 11–15 — ФАЗА 3 (по 3) и так далее. При смене фазы на
# экране — баннер «ФАЗА N». Колода врага бесконечна: когда она кончается, пул
# перемешивается заново, а новые карты сильнее на enemy_stat_mult_per_phase
# за каждую фазу после первой (итог = база × (1 + 0.10 × (фаза − 1))).
func _survival_cards_per_turn() -> int:
				var ceiling := maxi(1, int(Global.SURVIVAL_BATTLE.get("max_cards_per_turn", 6)))
				return clampi(_survival_phase, 1, ceiling)

func _survival_phase_for_turn(enemy_turn: int) -> int:
				var per_phase := maxi(1, int(Global.SURVIVAL_BATTLE.get("turns_per_phase", 5)))
				return 1 + int(float(maxi(1, enemy_turn) - 1) / float(per_phase))

# Единственное место, где враг выживания берёт карту: колода пуста — пул
# перемешивается, и карты масштабируются под ТЕКУЩУЮ фазу (дубликаты .tres
# врага с пересчитанными атакой/HP; исходные карты не трогаются).
func _survival_draw_enemy_data() -> CardData:
				if enemy_deck.is_empty():
					if _survival_enemy_pool.is_empty():
						return null
					var mult := 1.0 + float(Global.SURVIVAL_BATTLE.get("enemy_stat_mult_per_phase", 0.10)) * float(maxi(0, _survival_phase - 1))
					var fresh: Array[CardData] = []
					for base_data in _survival_enemy_pool:
						if base_data == null:
							continue
						var scaled := base_data.duplicate(true) as CardData
						if scaled == null:
							continue
						scaled.attack = maxi(0, roundi(float(base_data.attack) * mult))
						scaled.defense = maxi(1, roundi(float(base_data.defense) * mult))
						fresh.append(scaled)
					fresh.shuffle()
					enemy_deck = fresh
				if enemy_deck.is_empty():
					return null
				return enemy_deck.pop_back()

func _survival_enemy_play() -> void:
				if _battle_over: return
				_survival_enemy_turns += 1
				var new_phase := _survival_phase_for_turn(_survival_enemy_turns)
				if new_phase != _survival_phase:
					_survival_phase = new_phase
					_show_survival_phase_banner(new_phase)
					_update_enemy_hand_ui()
					# Баннер видно ДО первой выкладки новой фазы: враг «замирает» на момент показа.
					await _wait(1.2)
					if _battle_over: return
				_apply_per_turn_perks(enemy_slots, LocX.t("enemy_card"))
				var to_play := _survival_cards_per_turn()
				# Рука врага — его «очередь»: добираем ровно до числа карт на ход.
				while enemy_hand.size() < to_play:
					var drawn := _survival_draw_enemy_data()
					if drawn == null:
						break
					enemy_hand.append(drawn)
				_update_enemy_hand_ui()
				await _wait(0.3)
				if _battle_over: return
				for _play_index in range(to_play):
					if _battle_over: return
					if enemy_hand.is_empty():
						break
					var data: CardData = enemy_hand[0]
					# Как в обычном ходе: карта с «Автоцелью» не выходит первой, если есть другая.
					if data != null and data.card_traits.has(CardData.CardTrait.AUTO_TARGET) and enemy_hand.size() > 1:
						for alternative in enemy_hand:
							if alternative != null and not alternative.card_traits.has(CardData.CardTrait.AUTO_TARGET):
								data = alternative
								break
					var placed := await _deploy_enemy_card_data(data)
					if not placed:
						# Нет места — остальные карты ждут следующего хода в руке.
						break
					await _wait(0.3)
				_update_enemy_hand_ui()

# v179: ФАЗА N — крупная надпись по центру (как «РАУНД N» забега): плавно
# проявляется, висит и гаснет; кликов не ловит, бой не блокирует.
func _show_survival_phase_banner(phase_index: int) -> void:
				# v187: журнал боя — новая фаза выживания и её прибавка к награде.
				var phase_growth := _survival_reward_growth_text()
				_append_battle_journal_entry(LocX.t("journal_survival_phase_d_s") % [phase_index, phase_growth if not phase_growth.is_empty() else LocX.t("survival_reward_now_line_d_d") % [int(Global.survival_reward_breakdown(_survival_turns_survived, _survival_phase).get("bbucks", 0)), int(Global.survival_reward_breakdown(_survival_turns_survived, _survival_phase).get("material", 0))]], "round")
				var layer := CanvasLayer.new()
				layer.layer = 950
				layer.name = "SurvivalPhaseBannerLayer"
				add_child(layer)
				var label := Label.new()
				label.text = LocX.t("survival_phase_banner_d_d") % [phase_index, _survival_cards_per_turn()]
				label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				label.add_theme_font_size_override("font_size", 72)
				label.add_theme_color_override("font_color", Color(1.0, 0.62, 0.35))
				label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.06, 0.92))
				label.add_theme_constant_override("outline_size", 12)
				label.modulate.a = 0.0
				layer.add_child(label)
				# v182: под фазой — накопленная награда за прожитые ходы.
				var reward_label := Label.new()
				reward_label.text = _survival_reward_now_text()
				reward_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				reward_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				reward_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
				reward_label.offset_top = -150.0
				reward_label.offset_bottom = -110.0
				reward_label.grow_horizontal = Control.GROW_DIRECTION_BOTH
				reward_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
				reward_label.add_theme_font_size_override("font_size", 34)
				reward_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
				reward_label.add_theme_color_override("font_outline_color", Color(0.05, 0.05, 0.06, 0.92))
				reward_label.add_theme_constant_override("outline_size", 8)
				reward_label.modulate.a = 0.0
				layer.add_child(reward_label)
				var tween := create_tween()
				tween.tween_property(label, "modulate:a", 1.0, 0.35)
				tween.parallel().tween_property(reward_label, "modulate:a", 1.0, 0.35)
				tween.tween_interval(1.5)
				tween.tween_property(label, "modulate:a", 0.0, 0.7)
				tween.parallel().tween_property(reward_label, "modulate:a", 0.0, 0.5)
				tween.tween_callback(layer.queue_free)

# v49: выложить КАРТУ противника в свободный слот (выбор места с учётом
# зон защиты и занятости + анимация полёта). Возвращает true, если карта
# размещена. Общая для обычной игры и выкладки всей миссии.
func _deploy_enemy_card_data(data: CardData) -> bool:
				if data == null or _battle_over: return false
				var req = _trait_max_attacks(data)
				var half_1 = floori((req - 1) / 2.0)
				var half_2 = ceili((req - 1) / 2.0)

				var blocked = []
				blocked.resize(9); blocked.fill(false)
				for i in range(9):
						if enemy_slots[i].current_card != null: blocked[i] = true
				for e_idx in range(9):
						var e_card = enemy_slots[e_idx].current_card
						if e_card:
							var c_req = _trait_max_attacks(e_card.data)
							var c_half_1 = floori((c_req - 1) / 2.0)
							var c_half_2 = ceili((c_req - 1) / 2.0)
							for k in range(e_idx - c_half_1, e_idx + c_half_2 + 1):
								if k >= 0 and k <= 8: blocked[k] = true
				for p_idx in range(9):
						var p_card = player_slots[p_idx].current_card
						if p_card and not p_card.connections.is_empty(): blocked[p_idx] = true

				var empty_slot: Slot = null
				var order = [4, 3, 5, 2, 6, 1, 7, 0, 8]
				for i in order:
						if enemy_slots[i].current_card == null:
							if i - half_1 < 0 or i + half_2 > 8: continue
							var overlap = false
							for j in range(i - half_1, i + half_2 + 1):
								if blocked[j]: overlap = true; break
							if not overlap: empty_slot = enemy_slots[i]; break
				if not empty_slot:
						for i in order:
							if enemy_slots[i].current_card == null: empty_slot = enemy_slots[i]; break
				if not empty_slot:
						log_lbl.text = LocX.t("the_enemy_lacks_space_to_deploy"); return false

				enemy_hand.erase(data); _update_enemy_hand_ui()

				var visual = Panel.new(); visual.mouse_filter = Control.MOUSE_FILTER_IGNORE
				visual.custom_minimum_size = Vector2(126, 172); visual.size = Vector2(126, 172)
				var style: StyleBox = Global.make_metallic_stylebox(Color(0.10, 0.12, 0.17), Color(0.66, 0.74, 0.90), 2, 10, 5)
				visual.add_theme_stylebox_override("panel", style); add_child(visual)

				var start_pos = enemy_hand_box.global_position + Vector2(enemy_hand_box.size.x/2 - 63, 0)
				visual.global_position = start_pos
				var tween = _anim_tween()
				tween.tween_property(visual, "global_position", empty_slot.global_position, 0.4).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				await tween.finished; visual.queue_free()

				var c := Card.new(); c.setup(data, false, false, true); c.set_board_mode()
				c.set_meta("battle_rmb_click_mode", true)   # v137: мышь2 — клик-переключение
				c.mouse_filter = Control.MOUSE_FILTER_PASS
				c.can_drag = true
				c.preview_show.connect(_show_preview); c.preview_hide.connect(_hide_preview)
				c.drag_started.connect(_on_card_drag_started)
				c.drag_ended.connect(_on_card_drag_ended)
				c.pressed.connect(_on_card_single_click)
				c.double_clicked.connect(_on_card_double_click)
				c.heal_dropped_on_me.connect(_on_heal_dropped)
				_kill_mark_try_assign(c)   # v181: метка убийства (шанс по режиму)
				empty_slot.add_child(c); c.position = Vector2.ZERO; c.scale = Vector2.ONE; empty_slot.current_card = c
				_refresh_teams_on_table()
				c.play_card_sfx("play", "card_play")

				log_lbl.text = LocX.t("battle_log_enemy_play") + Loc.get_text(data.title)
				_update_lines_and_auras()
				return true

# v49: ВЫКЛАДКА ВСЕЙ РУКИ противника ОДНОВРЕМЕННО (миссии кампании):
# карты выходят коротким каскадом и сразу стоят ВСЕ — игрок с первого
# хода видит весь состав противника.
func _deploy_all_enemy_cards() -> void:
				var safety := 0
				while not enemy_hand.is_empty() and safety < 12 and not _battle_over:
						safety += 1
						var data: CardData = enemy_hand[0]
						if data != null and data.card_traits.has(CardData.CardTrait.AUTO_TARGET) and enemy_hand.size() > 1:
							for alternative in enemy_hand:
								if alternative != null and not alternative.card_traits.has(CardData.CardTrait.AUTO_TARGET):
									data = alternative
									break
						var placed: bool = await _deploy_enemy_card_data(data)
						if not placed:
							break
						await _wait(0.15)
				_update_enemy_hand_ui()
				_update_lines_and_auras()

# ========== БОЙ ==========

func _uses_multi_defense_shared_target_rule(card: Card) -> bool:
				if not is_instance_valid(card) or not _is_multi_def_card(card) or card.connections.size() < 2:
						return false
				var linked_zone_count: int = 0
				var shared_target_index: int = -1
				var shared_target_set: bool = false
				for zone_variant in card.connections.keys():
						var zone: String = str(zone_variant)
						if zone not in ["top", "front", "back"]:
							continue
						var target_index: int = int(card.connections[zone_variant])
						if not shared_target_set:
							shared_target_index = target_index
							shared_target_set = true
						elif target_index != shared_target_index:
							return false
						linked_zone_count += 1
				return linked_zone_count >= 2

func _is_multi_defense_card_exhausted(card: Card) -> bool:
				if not is_instance_valid(card) or not _is_multi_def_card(card):
						return false
				if _uses_multi_defense_shared_target_rule(card):
						for zone_variant in card.connections.keys():
							var zone: String = str(zone_variant)
							if zone not in ["top", "front", "back"]:
								continue
							var current_value: int = int(card.get("current_" + zone))
							var zone_is_dirty: bool = false
							match zone:
								"top": zone_is_dirty = card.is_dirty_top
								"front": zone_is_dirty = card.is_dirty_front
								"back": zone_is_dirty = card.is_dirty_back
							# Any still-clean, positive linked zone keeps the card alive.
							if current_value > 0 and not zone_is_dirty:
								return false
						return true
				# If every printed protection value is depleted, the defender is exhausted
				# even if another cleanup path already removed its links.
				return card.current_top <= 0 and card.current_front <= 0 and card.current_back <= 0

func _is_multi_defense_death_deferred(card: Card) -> bool:
				return is_instance_valid(card) and _deferred_multi_defense_death_cards.has(card)

func _is_card_dead(card: Card) -> bool:
				if not is_instance_valid(card):
						return false
				# For a BLOCK_2/BLOCK_3 card guarding one enemy with several zones, this
				# result is final. Do not fall through to the single-zone death checks below:
				# one depleted lane must not kill a card while another linked lane is active.
				if _uses_multi_defense_shared_target_rule(card):
						return _is_multi_defense_card_exhausted(card)
				if _is_multi_defense_card_exhausted(card):
						return true
				if card.connections.has("front") and card.current_front <= 0: return true
				if card.connections.has("top") and card.current_top <= 0: return true
				if card.connections.has("back") and card.current_back <= 0: return true
				return false

# v187: СТРАХОВКА «КАРТА С НУЛЁВОЙ ЗАЩИТОЙ ЖИВА». Все пути смерти сходятся к
# правилу _is_card_dead (связанная зона защиты на 0) и к проверке
# current_defense <= 0 у врага, но в длинных анимационных цепочках проверку мог
# пропустить ранний выход. Сверка в конце фазы боя и в начале хода игрока: карта
# на столе со связанной зоной на 0 (враг — с 0 HP) уходит в сброс тем же кодом
# смерти. Исключения прежние: карта «в минусе» (перк дамагера — ход в минусе),
# карта мультизащиты, чью смерть до конца группы держит сама группа, призывы.
# Карту мультизащиты с zones на 0 это НЕ трогает: для неё _is_card_dead
# возвращает «все связи исчерпаны», а не «одна зона на нуле».
func _sweep_dead_cards() -> void:
				if _battle_over:
						return
				for player_slot in player_slots:
						if not is_instance_valid(player_slot) or not is_instance_valid(player_slot.current_card):
								continue
						var player_card: Card = player_slot.current_card
						if not player_card.is_on_board or player_card.has_meta("casino_negative_hp"):
								continue
						if _is_multi_defense_death_deferred(player_card):
								continue
						if _is_card_dead(player_card):
								# v187: подсказка — почему карта уходит (один раз за карту за фазу).
								_spawn_status_text(player_card.get_global_rect().get_center(), LocX.t("card_zero_defense_falls"), Color(1.0, 0.55, 0.45))
								_kill_player_card(player_card, player_slot)
				for enemy_slot in enemy_slots:
						if not is_instance_valid(enemy_slot) or not is_instance_valid(enemy_slot.current_card):
								continue
						var enemy_card: Card = enemy_slot.current_card
						if enemy_card.is_on_board and int(enemy_card.current_defense) <= 0:
								_kill_enemy_card(enemy_card, enemy_slot)

# v187: МУЛЬТИЗАЩИТА — зона на нуле, но карта жива, пока активна другая её связь
# с ТЕМ ЖЕ врагом (правило _uses_multi_defense_shared_target_rule). Подсказка
# и запись журнала — один раз за карту за фазу (при серии ударов не мельтешило).
func _note_zero_zone_holds(card: Card, zone: String) -> void:
				if not is_instance_valid(card) or zone == "":
						return
				if int(card.get_meta("zero_zone_holds_noted", -1)) == _kill_mark_phase_serial:
						return
				card.set_meta("zero_zone_holds_noted", _kill_mark_phase_serial)
				_spawn_status_text(_card_stat_center(card, zone), LocX.t("card_zero_zone_holds"), Color(0.95, 0.85, 0.5))
				_append_battle_journal_entry(LocX.t("journal_holds_s_s") % [LocX.t(card.data.title), LocX.zone_name(zone)], "info", [card])

func _get_dead_card_destination(side: String, visible_card_size: Vector2) -> Dictionary:
				var viewport_size := get_viewport_rect().size
				var half_top := 0.0 if side == "enemy" else viewport_size.y * 0.5
				var half_bottom := viewport_size.y * 0.5 if side == "enemy" else viewport_size.y
				var target_slots: Array[Slot] = enemy_slots if side == "enemy" else player_slots
				var target_container := enemy_discard if side == "enemy" else player_discard
				var safe_margin := 8.0
				var last_position := Vector2(safe_margin, half_top + safe_margin)
				# v188: прямоугольники слотов и «трупов» собираются ОДИН раз до цикла (раньше —
				# на каждой из 180 попыток); попыток 60, порог «можно поверх трупов» — 45-я.
				# Формат возврата {"position", "rotation"} и fallback-сетка — без изменений.
				var slot_rects: Array[Rect2] = []
				for target_slot in target_slots:
					if is_instance_valid(target_slot):
						slot_rects.append(target_slot.get_global_rect().grow(5.0))
				var dead_rects: Array[Rect2] = []
				for existing in target_container.get_children():
					if existing is Control:
						dead_rects.append((existing as Control).get_global_rect().grow(-12.0))
				for attempt in range(60):
					var angle := randf_range(-0.42, 0.42)
					var rotated_size := Vector2(
						absf(cos(angle)) * visible_card_size.x + absf(sin(angle)) * visible_card_size.y,
						absf(sin(angle)) * visible_card_size.x + absf(cos(angle)) * visible_card_size.y
					)
					var max_x := maxf(safe_margin, viewport_size.x - rotated_size.x - safe_margin)
					var max_y := maxf(half_top + safe_margin, half_bottom - rotated_size.y - safe_margin)
					var candidate := Vector2(randf_range(safe_margin, max_x), randf_range(half_top + safe_margin, max_y))
					var candidate_rect := Rect2(candidate, rotated_size)
					var overlaps_slot := false
					for slot_rect in slot_rects:
						if candidate_rect.intersects(slot_rect):
							overlaps_slot = true
							break
					if overlaps_slot:
						continue
					var overlaps_dead_card := false
					for dead_rect in dead_rects:
						if candidate_rect.intersects(dead_rect):
							overlaps_dead_card = true
							break
					if overlaps_dead_card and attempt < 45:
						continue
					last_position = candidate
					return {"position": candidate, "rotation": angle}
				# Last fallback: scan a loose grid and keep the card in the proper half.
				# Even when many dead cards are already present, never place one under a slot.
				var fallback_size := Vector2(
					absf(cos(0.2)) * visible_card_size.x + absf(sin(0.2)) * visible_card_size.y,
					absf(sin(0.2)) * visible_card_size.x + absf(cos(0.2)) * visible_card_size.y
				)
				for row in range(1, 8):
					for column in range(1, 13):
						var fallback_position := Vector2(
							float(column) * viewport_size.x / 13.0 - fallback_size.x * 0.5,
							half_top + float(row) * (half_bottom - half_top) / 8.0 - fallback_size.y * 0.5
						)
						fallback_position.x = clampf(fallback_position.x, safe_margin, maxf(safe_margin, viewport_size.x - fallback_size.x - safe_margin))
						fallback_position.y = clampf(fallback_position.y, half_top + safe_margin, maxf(half_top + safe_margin, half_bottom - fallback_size.y - safe_margin))
						var fallback_rect := Rect2(fallback_position, fallback_size)
						var overlaps_slot := false
						for slot_rect in slot_rects:
							if fallback_rect.intersects(slot_rect):
								overlaps_slot = true
								break
						if not overlaps_slot:
							return {"position": fallback_position, "rotation": 0.2}
				# This should only be reachable if slots physically cover the entire half.
				# Keep the object in its own territory; never move it to the opposite side.
				last_position.x = clampf(last_position.x, safe_margin, maxf(safe_margin, viewport_size.x - fallback_size.x - safe_margin))
				last_position.y = clampf(half_top + safe_margin, half_top + safe_margin, maxf(half_top + safe_margin, half_bottom - fallback_size.y - safe_margin))
				return {"position": last_position, "rotation": randf_range(-0.25, 0.25)}

func _place_dead_card_immediately(card: Card, side: String) -> void:
				if not is_instance_valid(card):
						return
				var death_scale := 1.0
				var tint := Color(0.76, 0.76, 0.78, 0.92)
				var destination := _get_dead_card_destination(side, card.size * death_scale)
				var target_container := enemy_discard if side == "enemy" else player_discard
				if card.get_parent():
						card.get_parent().remove_child(card)
				target_container.add_child(card)
				card.position = destination.get("position", Vector2.ZERO) - target_container.global_position
				card.scale = Vector2.ONE * death_scale
				card.rotation = float(destination.get("rotation", 0.0))
				card.modulate = tint
				card.z_as_relative = true
				card.z_index = 0
				card.mouse_filter = Control.MOUSE_FILTER_IGNORE
				card.is_on_board = false

func _kill_player_card(card: Card, slot: Slot) -> void:
				# v88: ТАЛИСМАН — первая погибшая карта забега выживает с 1 HP.
				if not _casino_talisman_used and not card.has_meta("casino_summon") \
							and Global.casino_battle_active and str(Global.casino_battle_meta.get("kind", "")) == "run" \
							and _casino_flag("casino_talisman"):
						_casino_talisman_used = true
						card.current_defense = 1
						# v90: подняты и ЗОНОВЫЕ защиты — смерть проверяется по зонам,
						# карта с обнулённой зоной умирала бы сразу после спасения.
						for talisman_zone in ["front", "top", "back"]:
							if card.connections.has(talisman_zone):
								var zone_value := int(card.get("current_" + talisman_zone))
								card.set("current_" + talisman_zone, maxi(1, zone_value))
						card.update_stats()
						card.set_status(LocX.t("casino_talisman_saved"), Color(1.0, 0.85, 0.4))
						log_lbl.text = LocX.t("casino_talisman_saved_log")
						AudioManager.play_sfx("shield")
				# v109: ОТРИЦАТЕЛЬНОЕ ЗДОРОВЬЕ (дамагер) — карта не умирает сразу:
				# ход «в минусе», гибнет в начале следующего хода без лечения.
				if _casino_negative_hp_save(card):
								return
				_remove_card_stan_button(card)
				card.connections.clear()
				card.auto_locked.clear()
				card.update_defense_label()
				_update_lines_and_auras()
				_cancel_heals_for_source(card)
				if slot.current_card == card: slot.current_card = null
				_refresh_teams_on_table()
				_update_global_stan_button()
				# v119: призыватель погиб — его «ожидания призыва» убираются.
				_refresh_summon_ghosts()


				if not card.stunned_enemies.is_empty():
						for e_idx in card.stunned_enemies:
							var ec = enemy_slots[e_idx].current_card
							if ec:
								ec.stun_turns = 0
								ec.is_enraged = false
								ec.update_stats()
								ec.set_status("", Color.WHITE)
								ec.grudge_stunner = null
						card.stunned_enemies.clear()

				for e_slot in enemy_slots:
						var ec = e_slot.current_card
						if ec and ec.grudge_stunner == card:
							ec.grudge_stunner = null
							ec.is_enraged = false
							ec.update_stats()
							ec.set_status("", Color.WHITE)

				# v85: призывы казино (подкрепление/двойник) НЕ считаются погибшими
				# картами колоды забега — их смерть не выбивает настоящие карты и
				# не даёт опыт несуществующим копиям.
				if not card.has_meta("casino_summon"):
					card.gain_action_experience("player_death")
				card.play_card_sfx("death", "death_player")
				# v20: погибшая карта игрока учитывается в награде за бой.
				# v85: призывы казино не попадают в список погибших карт.
				var dead_source := card.source_data if card.source_data != null else card.data
				if dead_source != null and not card.has_meta("casino_summon"):
						_dead_player_card_datas.append(dead_source)
				# v61/v66: снимаем возможную боевую подмену картинки — обложка смерти
				# должна показаться без помех.
				card.pop_temporary_art()

				card.set_dead_visual()
				# v187: журнал боя — гибель карты игрока (миниатюра обложки смерти).
				_append_battle_journal_entry(LocX.t("journal_player_died_s") % LocX.t(card.data.title), "damage_in", [card])
				# v67: ЭФФЕКТ КРОВИ на погибшей карте игрока (вкл/выкл в настройках).
				_show_death_blood_effect(card)
				card.remove_aura(); card.mouse_filter = Control.MOUSE_FILTER_IGNORE
				card.is_on_board = false
				var start_global = card.global_position
				if card.get_parent(): card.get_parent().remove_child(card)
				add_child(card); card.top_level = false; card.z_as_relative = false; card.z_index = 1000; card.global_position = start_global
				var target_info := _get_dead_card_destination("player", card.size)
				var target_pos: Vector2 = target_info.get("position", Vector2.ZERO)
				var target_rotation: float = float(target_info.get("rotation", 0.0))
				var death_scale := 1.0
				var dead_tint := Color(0.76, 0.76, 0.78, 0.92)
				var tw = _anim_tween()
				tw.tween_interval(0.2)
				tw.tween_property(card, "global_position", target_pos, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
				tw.parallel().tween_property(card, "scale", Vector2.ONE * death_scale, 0.6)
				tw.parallel().tween_property(card, "rotation", target_rotation, 0.6)
				tw.parallel().tween_property(card, "modulate", dead_tint, 0.6)
				tw.tween_callback(func():
						if is_instance_valid(card):
							var final_global_position := card.global_position
							if card.get_parent(): card.get_parent().remove_child(card)
							player_discard.add_child(card)
							card.top_level = false
							card.z_as_relative = true
							card.z_index = 0
							card.position = final_global_position - player_discard.global_position
							card.scale = Vector2.ONE * death_scale
							card.rotation = target_rotation
							card.modulate = dead_tint
				)

# --- v67: ЭФФЕКТ КРОВИ НА ПОГИБШЕЙ КАРТЕ ИГРОКА --------------------------------
# assets/Pics/Cards/Blood.png растягивается ПО ШИРИНЕ карты (пропорции
# сохранены) и центрируется на карте. Наложение — ПРЯМОЙ ребёнок карты.
# v118: z КРОВИ — ОТНОСИТЕЛЬНЫЙ (z_as_relative = true, z_index = 1):
# раньше был абсолютный 2000, и кровь погибшей карты, улетевшей в сброс
# (карта там z 0), рисовала ПОВЕРХ КАРТ В РУКЕ (рука — z 50). Теперь кровь
# всегда на +1 выше СВОЕЙ карты: в полёте (карта z 1000) кровь летит вместе
# с картой (1001), в сбросе (карта z 0) кровь остаётся под картами руки,
# под панелями интерфейса (z 3000) и под окном параметров (z 4096).
# Картинки нет — эффект просто не показывается. Включается/выключается
# в настройках («Эффект смерти (кровь)», Global.death_blood_enabled).
func _show_death_blood_effect(card: Card) -> void:
	if not Global.death_blood_enabled:
		return
	if not is_instance_valid(card):
		return
	var texture := CardDatabase.load_cover_texture(CardDatabase.CARD_COVERS_DIRECTORY.path_join("Blood.png"), false)
	if texture == null:
		return
	var texture_size := texture.get_size()
	if texture_size.x <= 0.0 or texture_size.y <= 0.0:
		return
	var blood := TextureRect.new()
	blood.name = "DeathBloodOverlay"
	blood.texture = texture
	blood.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	blood.stretch_mode = TextureRect.STRETCH_SCALE
	# Пропорции ПО ШИРИНЕ карты.
	var blood_height := card.size.x * texture_size.y / texture_size.x
	blood.size = Vector2(card.size.x, blood_height)
	# Центр на карте.
	blood.position = Vector2((card.size.x - blood.size.x) * 0.5, (card.size.y - blood.size.y) * 0.5)
	blood.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# v118: поверх СВОЕЙ карты (+1), но под картами в руке и панелями.
	blood.z_as_relative = true
	blood.z_index = 1
	card.add_child(blood)

func _kill_enemy_card(card: Card, slot: Slot, flank_source: Card = null, killer_card: Card = null, killer_zone: String = "") -> void:
				# v181: МЕТКА УБИЙСТВА — эффект при смерти (пока враг ещё на столе); метка тратится.
				_kill_mark_trigger(card, killer_card if is_instance_valid(killer_card) else flank_source)
				card.clear_kill_mark()
				_remove_flank_connections_for_card(card)
				card.set_dead_visual()
				# v187: журнал боя — карта врага повержена (миниатюра обложки смерти).
				_append_battle_journal_entry(LocX.t("journal_enemy_slain_s") % LocX.t(card.data.title), "damage_out", [card])
				var e_idx = enemy_slots.find(slot)
				if e_idx == -1: return
				var affected_player_cards: Array[Card] = []
				for p_slot in player_slots:
						var p_card = p_slot.current_card
						if p_card:
							if p_card.stunned_enemies.has(e_idx):
								p_card.stunned_enemies.erase(e_idx)

							for def_type in p_card.connections.keys():
								if p_card.connections[def_type] == e_idx:
									if not affected_player_cards.has(p_card):
										affected_player_cards.append(p_card)
									if p_card.auto_locked.has(def_type):
										p_card.auto_locked.erase(def_type)
									if p_card == flank_source and def_type == "top":
										# Фланговая смерть снимает верхнюю связь без загрязнения зоны.
										p_card.connections.erase(def_type)
										p_card.update_defense_label()
										continue

									# v131: если врага убила КОНТРАТАКА конкретной защиты — грязь только на ней.
									var dirt_this_zone: bool = killer_card == null or (p_card == killer_card and def_type == killer_zone)
									var newly_dirtied := false
									if not dirt_this_zone:
										p_card.update_defense_label()
										continue
									if def_type == "top" and not p_card.is_dirty_top:
										p_card.is_dirty_top = true
										p_card.gain_action_experience("dirty_top")
										newly_dirtied = true
									elif def_type == "front":
										if not p_card.is_dirty_front:
											p_card.is_dirty_front = true
											p_card.gain_action_experience("dirty_front")
											newly_dirtied = true
										# Загрязнение поглощает водяной щит этой защиты.
										p_card.is_water_shield_front = false
									elif def_type == "back":
										if not p_card.is_dirty_back:
											p_card.is_dirty_back = true
											p_card.gain_action_experience("dirty_back")
											newly_dirtied = true
										# Загрязнение поглощает водяной щит этой защиты.
										p_card.is_water_shield_back = false
									if newly_dirtied:
										p_card.gain_action_experience("dirty_defense")
										# v187: журнал боя — защита загрязнена (дебафф, миниатюра).
										_append_battle_journal_entry(LocX.t("journal_dirt_s_s") % [LocX.t(p_card.data.title), LocX.zone_name(def_type)], "damage_in", [p_card])
									p_card.update_stats()

				if slot.current_card == card: slot.current_card = null
				# Removing a defeated enemy can deactivate the final surviving link of a
				# BLOCK_2/BLOCK_3 defender. Recheck affected player cards only after this
				# enemy has left its slot, so the liveness test sees the final board state.
				for player_card in affected_player_cards:
						if not is_instance_valid(player_card) or not player_card.is_on_board:
							continue
						# A multi-defense group owns the defender's lifetime until the full
						# round-robin animation and all queued attacks have completed.
						if _is_multi_defense_death_deferred(player_card):
							continue
						if not _is_card_dead(player_card):
							continue
						var player_slot := player_card.get_parent() as Slot
						if is_instance_valid(player_slot) and player_slot.current_card == player_card:
							_kill_player_card(player_card, player_slot)
				_refresh_teams_on_table()
				# Перестраиваем линии до полёта погибшей карты в сброс.
				_update_lines_and_auras()
				_update_global_stan_button()
				card.play_card_sfx("death", "death_enemy")
				card.remove_aura(); card.mouse_filter = Control.MOUSE_FILTER_IGNORE
				card.is_on_board = false
				var start_global = card.global_position
				if card.get_parent(): card.get_parent().remove_child(card)
				add_child(card); card.top_level = false; card.z_as_relative = false; card.z_index = 1000; card.global_position = start_global
				var target_info := _get_dead_card_destination("enemy", card.size)
				var target_pos: Vector2 = target_info.get("position", Vector2.ZERO)
				var target_rotation: float = float(target_info.get("rotation", 0.0))
				var death_scale := 1.0
				var dead_tint := Color(0.76, 0.76, 0.78, 0.92)
				var tw = _anim_tween()
				tw.tween_interval(0.2)
				tw.tween_property(card, "global_position", target_pos, 0.6).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
				tw.parallel().tween_property(card, "scale", Vector2.ONE * death_scale, 0.6)
				tw.parallel().tween_property(card, "rotation", target_rotation, 0.6)
				tw.parallel().tween_property(card, "modulate", dead_tint, 0.6)
				tw.tween_callback(func():
						if is_instance_valid(card):
							var final_global_position := card.global_position
							if card.get_parent(): card.get_parent().remove_child(card)
							enemy_discard.add_child(card)
							card.top_level = false
							card.z_as_relative = true
							card.z_index = 0
							card.position = final_global_position - enemy_discard.global_position
							card.scale = Vector2.ONE * death_scale
							card.rotation = target_rotation
							card.modulate = dead_tint
				)

# v187: прирост награды выживания с прошлой записи журнала: «+8 B$ · +1 материи»
# (+ пак, когда фаза впервые его даёт). Пусто — награда не выросла.
var _survival_reward_last: Dictionary = {}
func _survival_reward_growth_text() -> String:
				var breakdown := Global.survival_reward_breakdown(_survival_turns_survived, _survival_phase)
				var bbucks := int(breakdown.get("bbucks", 0))
				var material := int(breakdown.get("material", 0))
				var pack_rarity := int(breakdown.get("pack_rarity", -1))
				var prev_bbucks := int(_survival_reward_last.get("bbucks", 0))
				var prev_material := int(_survival_reward_last.get("material", 0))
				var prev_pack := int(_survival_reward_last.get("pack_rarity", -1))
				_survival_reward_last = {"bbucks": bbucks, "material": material, "pack_rarity": pack_rarity}
				if bbucks <= prev_bbucks and material <= prev_material and pack_rarity <= prev_pack:
					return ""
				var parts: Array[String] = []
				if bbucks > prev_bbucks:
					parts.append(LocX.t("survival_growth_bbucks_d") % (bbucks - prev_bbucks))
				if material > prev_material:
					parts.append(LocX.t("survival_growth_material_d") % (material - prev_material))
				if pack_rarity > prev_pack:
					parts.append(LocX.t("survival_growth_pack_s") % LocX.t(["common_2", "silver_2", "gold_2"][clampi(pack_rarity, 0, 2)]))
				return LocX.t("survival_growth_line_s") % " · ".join(parts)

# v182: строка награды выживания «на сейчас» — одна формула с экраном результата.
func _survival_reward_now_text() -> String:
				var breakdown := Global.survival_reward_breakdown(_survival_turns_survived, _survival_phase)
				var line: String = LocX.t("survival_reward_now_line_d_d") % [int(breakdown.get("bbucks", 0)), int(breakdown.get("material", 0))]
				var pack_rarity := int(breakdown.get("pack_rarity", -1))
				if pack_rarity >= 0:
					line += " · " + LocX.t("survival_resume_pack_s") % LocX.t(["common_2", "silver_2", "gold_2"][clampi(pack_rarity, 0, 2)])
				return line

func _combat_phase() -> void:
				_combat_phase_active = true
				_kill_mark_phase_serial += 1   # v182: фаза врага началась (стан метки живёт до её конца)
				log_lbl.text = LocX.t("battle_log_battle")
				_append_battle_journal_entry(LocX.t("round_d_battle_start") % maxi(1, turn), "round")
				if _survival_active:   # v182: в выживании рядом с раундом — накопленная награда
					_append_battle_journal_entry(_survival_reward_now_text(), "info")
					var reward_growth := _survival_reward_growth_text()   # v187: насколько награда выросла
					if not reward_growth.is_empty():
						_append_battle_journal_entry(reward_growth, "round")
				_clear_visuals()

				var heals: Array = heal_connections.duplicate(true)
				var flanks: Array = flank_connections.duplicate(true)

				await _phase_heal(heals)
				# Remember who could break through before attacks resolve. Enemy attacks may
				# remove blockers or decrement stun counters, but those changes must not
				# create a new breakthrough during this same round.
				var breakthrough_candidates := _get_breakthrough_candidates()
				await _phase_enemy_attacks()
				await _phase_flank_attacks(flanks)
				if await _phase_breakthrough(breakthrough_candidates):
						_combat_phase_active = false
						return

				heal_connections.clear()
				flank_connections.clear()
				for p_slot in player_slots:
						if p_slot.current_card:
							p_slot.current_card.is_healing_top_locked = false
							p_slot.current_card.update_stats()
				# Верхний вампиризм может использовать противника как источник, поэтому
				# после фазы лечения освобождаем его верхнюю защиту так же, как у игрока.
				for e_slot in enemy_slots:
						if e_slot.current_card:
							e_slot.current_card.is_healing_top_locked = false
							e_slot.current_card.update_stats()
				await _wait(0.3)

				for e_slot in enemy_slots:
						var ec = e_slot.current_card
						# v38: стан, ПРИОСТАНОВЛЕННЫЙ связью, ярость не вызывает — это не
						# снятый стан, а пауза (связь снимут — стан возобновится).
						if ec and ec.grudge_stunner != null and not ec.is_enraged and ec.stun_turns == 0 and not _is_stun_suspended(ec):
							ec.is_enraged = true
							ec.update_stats()
							ec.set_status("RAGE!", Color(1, 0.3, 0.3))

				for p_slot in player_slots:
						var pc = p_slot.current_card
						if pc:
							pc.stunned_enemies.clear()

				for s in player_slots:
						if s.current_card:
							s.current_card.clear_normal_connections()
							s.current_card.update_defense_label()

				_check_stan_validity()
				# v116: «ЗАРЯД» дамагера — копится за ходы без контратак.
				_casino_accumulate_charge()
				_combat_phase_active = false
				_update_lines_and_auras()
				for player_slot in player_slots:
						if player_slot.current_card != null:
							player_slot.current_card.gain_action_experience("survived_round")
				await get_tree().process_frame
				_sweep_dead_cards()   # v187: страховка — «карта с 0 защиты жива» невозможна
				_check_win()

func _phase_heal(heals: Array) -> void:
				for conn in heals:
						var source = conn["source"]; var target = conn["target"]; var type = conn["type"]
						if not is_instance_valid(source) or not is_instance_valid(target): continue
						# v119: ДЕЙСТВИЕ карты (лечение) — задействованный в этот ход призыватель
						# НЕ призывает в конце хода (см. _casino_idle_summons_process).
						if is_instance_valid(source) and not source.is_enemy_card:
							source.set_meta("casino_acted_turn", turn)
							# v145: «ХИЛ ВСЕХ ЗАЩИТ» — ПОСЛЕДОВАТЕЛЬНОЕ лечение всех зон одной цели
							# (верхняя → передняя → задняя, если есть), а не мгновенная цифра после
							# лечения одной зоны (отзыв №8). Зоны подсвечиваются зелёным и ведут себя
							# как обычные лечимые — см. _phase_heal_all_zones и Card._zone_can_be_healed.
							# v163: источник — карта с перком «Лечение всех защит» (редактор)
							# ИЛИ перк забега «ХИЛ ВСЕХ ЗАЩИТ»: лечим все зоны по 75%.
							if _healer_heals_all_zones(source) and not bool(conn.get("is_reverse", false)):
								await _phase_heal_all_zones(source, target)
								continue


						var flying: Card
						var receiving: Card
						if conn.get("is_reverse", false):
							flying = target
							receiving = source
						else:
							flying = source
							receiving = target

						var ctx = _raise_for_animation(flying)

						# Normal healing brings the healer's TOP defense onto the healed zone.
						# Vampirism reverses the pair: the healed zone touches the healer's TOP.
						var is_vampirism := bool(conn.get("is_reverse", false))
						var flying_anchor_zone := str(type) if is_vampirism else "top"
						var receiving_anchor_zone := "top" if is_vampirism else str(type)
						var flying_anchor := _get_defense_zone_local_center(flying, flying_anchor_zone)
						var receiving_anchor := _get_defense_zone_local_center(receiving, receiving_anchor_zone)
						# Calculate the destination for the enlarged 1.2x contact pose so the
						# two defense badges still meet precisely after the scale tween completes.
						var starting_scale: Vector2 = ctx.get("scale", Vector2.ONE)
						flying.scale = Vector2(1.2, 1.2)
						var receiving_anchor_world: Vector2 = receiving.get_global_transform() * receiving_anchor
						var final_contact_position := _get_position_for_anchor_at_world_point(flying, flying_anchor, receiving_anchor_world)
						flying.scale = starting_scale
						var approach_position := final_contact_position + Vector2(0.0, -Card.CARD_SIZE.y * 0.38)
						var t1 = _anim_tween()
						t1.set_parallel(true)
						t1.tween_property(flying, "global_position", approach_position, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
						# v20: плавный разгон масштаба вместо линейного рывка.
						t1.tween_property(flying, "scale", Vector2(1.2, 1.2), 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
						await t1.finished

						var t2 = _anim_tween()
						t2.tween_property(flying, "global_position", final_contact_position, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
						await t2.finished

						flying.play_card_sfx("heal", "heal")
						var t3 = _anim_tween()
						for i in range(8):
							t3.tween_property(flying, "global_position", final_contact_position + Vector2(randf_range(-6, 6), randf_range(-6, 6)), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
						await t3.finished

						# v114: сила лечения = атака хилера + heal_bonus (перк саппорта);
						# heal_gift — доп. защиты леченой зоне; heal_inspire — +атаки цели.
						# v141: «УСИЛЕННЫЙ ХИЛ» (перк хилера) — лечение ×N.
						# v191: сила лечения и бонусы хилера — единое правило боя и прогноза (BattleRules.heal_*).
						var heal_source_state: Dictionary = _rules_card_state(source)
						var heal_target_state: Dictionary = _rules_card_state(target)
						var amount: int = BattleRulesScript.heal_amount(heal_source_state)
						var heal_gift: int = BattleRulesScript.heal_gift(heal_source_state)
						var heal_inspire: int = BattleRulesScript.heal_inspire(heal_source_state, heal_target_state)
						if heal_inspire > 0 and target != source and not target.is_enemy_card:
							target.current_attack += heal_inspire
						if type == "top":
							target.current_top += amount + heal_gift
							if target.current_top > target.data.def_top: target.is_overhealed = true

							if source.data.def_top > 0 and target.data.def_top > 0:
								source.current_top += amount
								if source.current_top > source.data.def_top: source.is_overhealed = true
							# Clean each card independently. One dirty card must not prevent the
							# other card's top protection from being cleaned by this heal action.
							if source.is_dirty_top:
								source.is_dirty_top = false
								source.gain_action_experience("clean_dirty_top")
								source.gain_action_experience("clean_dirty_defense")
							if target.is_dirty_top:
								target.is_dirty_top = false
								target.gain_action_experience("clean_dirty_top")
								target.gain_action_experience("clean_dirty_defense")
						elif type == "front":
							target.current_front += amount + heal_gift
							if target.current_front > target.data.def_front: target.is_overhealed = true
							if target.is_dirty_front:
								target.is_dirty_front = false
								target.gain_action_experience("clean_dirty_front")
								target.gain_action_experience("clean_dirty_defense")
							# v38: лечение передней защиты (в том числе вампиризмом)
							# накладывает на зону ЩИТ: смягчает первое попадание.
							target.is_water_shield_front = true
							_mark_heal_shield(target, "front")
						elif type == "back":
							target.current_back += amount + heal_gift
							if target.current_back > target.data.def_back: target.is_overhealed = true
							if target.is_dirty_back:
								target.is_dirty_back = false
								target.gain_action_experience("clean_dirty_back")
								target.gain_action_experience("clean_dirty_defense")
							# v38: лечение задней защиты (в том числе вампиризмом)
							# накладывает на зону ЩИТ: смягчает первое попадание.
							target.is_water_shield_back = true
							_mark_heal_shield(target, "back")
						source.update_stats()
						# v161: ЛЕЧЕНИЕ ЗАСЧИТЫВАЕТСЯ СРАЗУ после анимации лечения: цифры
						# ЛЕЧЁНОЙ карты (защиты зоны, атака от «вдохновения») обновляются
						# на ней НЕМЕДЛЕННО — рядом с зелёной цифрой лечения, а не общим
						# обновлением после всех атак в конце боевой фазы.
						if is_instance_valid(target):
							target.update_stats()
						source.gain_action_experience("heal")
						if conn.get("is_reverse", false):
							source.gain_action_experience("vampirism")
						if target != source:
							target.gain_action_experience("healed")

						# v187: журнал боя — лечение/вампиризм с миниатюрами обеих карт.
						_append_battle_journal_entry(LocX.t("journal_vampirism_s_s_d_s" if conn.get("is_reverse", false) else "journal_heal_s_s_d_s") % [LocX.t(source.data.title), LocX.t(target.data.title), LocX.zone_name(type), amount], "info", [source, target])
						_spawn_dmg_text(_card_stat_center(target, type), amount, true)
						if type == "top" and not conn.get("is_reverse", false) and source != target and source.data.def_top > 0:
							_spawn_dmg_text(_card_stat_center(source, "top"), amount, true)

						var t4 = _anim_tween()
						t4.set_parallel(true)
						t4.tween_property(flying, "global_position", ctx["pos"], 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
						t4.tween_property(flying, "scale", Vector2.ONE, 0.6)
						await t4.finished
						_restore_after_animation(flying, ctx)
				await _wait(0.3)
				# v119: лечение закончилось — «ожидания призыва» обновить.
				_refresh_summon_ghosts()


# v145: «ХИЛ ВСЕХ ЗАЩИТ» — последовательная анимация лечения ВСЕХ зон цели:
# карта-хилер подлетает к ВЕРХНЕЙ зоне и лечит её, перемещается к ПЕРЕДНЕЙ
# и лечит её, затем к ЗАДНЕЙ (если она есть) и лечит её — и возвращается на
# место (отзыв №8). Каждая зона при лечении подсвечивается зелёным, как
# обычная лечимая зона. Вызывается из _phase_heal при перке хилера.
func _phase_heal_all_zones(source: Card, target: Card) -> void:
	var flying: Card = source
	var ctx = _raise_for_animation(flying)
	# v191: сила лечения и бонусы хилера — единое правило боя и прогноза (BattleRules.heal_*).
	var heal_source_state: Dictionary = _rules_card_state(source)
	var amount: int = BattleRulesScript.heal_amount(heal_source_state)
	var heal_gift: int = BattleRulesScript.heal_gift(heal_source_state)
	# v162: ЛЕЧЕНИЕ КАЖДОЙ ЗОНЫ — 75% от лечения ОДНОЙ зоны (отзыв): полный
	# хил всех трёх зон был втрое сильнее обычного лечения одной зоны.
	var zone_amount: int = BattleRulesScript.heal_all_zone_amount(amount, heal_gift)
	var heal_inspire: int = BattleRulesScript.heal_inspire(heal_source_state, _rules_card_state(target))
	if heal_inspire > 0 and target != source and not target.is_enemy_card:
		target.current_attack += heal_inspire
	var zones: Array = []
	for zone_value in ["top", "front", "back"]:
		if int(target.data.get("def_" + str(zone_value))) > 0:
			zones.append(str(zone_value))
	if zones.is_empty():
		_restore_after_animation(flying, ctx)
		return
	var starting_scale: Vector2 = ctx.get("scale", Vector2.ONE)
	# подлёт к ПЕРВОЙ зоне (как у обычного лечения — сверху, с разгоном масштаба)
	var first_zone_world: Vector2 = target.get_global_transform() * _get_defense_zone_local_center(target, str(zones[0]))
	flying.scale = Vector2(1.2, 1.2)
	var first_contact := _get_position_for_anchor_at_world_point(flying, _get_defense_zone_local_center(flying, "top"), first_zone_world)
	flying.scale = starting_scale
	var first_approach := first_contact + Vector2(0.0, -Card.CARD_SIZE.y * 0.38)
	var t1 := _anim_tween()
	t1.set_parallel(true)
	t1.tween_property(flying, "global_position", first_approach, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	t1.tween_property(flying, "scale", Vector2(1.2, 1.2), 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await t1.finished
	for zone in zones:
		var zone_world: Vector2 = target.get_global_transform() * _get_defense_zone_local_center(target, str(zone))
		flying.scale = Vector2(1.2, 1.2)
		var zone_contact := _get_position_for_anchor_at_world_point(flying, _get_defense_zone_local_center(flying, "top"), zone_world)
		flying.scale = starting_scale
		var t2 := _anim_tween()
		t2.tween_property(flying, "global_position", zone_contact, 0.3).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		await t2.finished
		flying.play_card_sfx("heal", "heal")
		var t3 := _anim_tween()
		for shake_index in range(4):
			t3.tween_property(flying, "global_position", zone_contact + Vector2(randf_range(-6, 6), randf_range(-6, 6)), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		await t3.finished
		_apply_heal_zone_effects(source, target, str(zone), zone_amount, 0)
		# v145: зона подсвечивается ЗЕЛЁНЫМ и ведёт себя как обычная лечимая.
		target.set_def_highlight(str(zone), true)
		_spawn_dmg_text(_card_stat_center(target, str(zone)), zone_amount, true)
		target.update_stats()
		source.update_stats()
	# возврат на место — один, в самом конце
	var t4 := _anim_tween()
	t4.set_parallel(true)
	t4.tween_property(flying, "global_position", ctx["pos"], 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	t4.tween_property(flying, "scale", Vector2.ONE, 0.6)
	await t4.finished
	_restore_after_animation(flying, ctx)
	source.gain_action_experience("heal")
	if target != source:
		target.gain_action_experience("healed")

# v145: применение лечения к ОДНОЙ зоне (для «ХИЛА ВСЕХ ЗАЩИТ»; эффекты —
# как у обычного лечения выбранной зоны: перегрев, чистка износа, щит на
# передней/задней, отдача верхней зоне хилера при лечении верхней).
func _apply_heal_zone_effects(source: Card, target: Card, zone: String, amount: int, heal_gift: int) -> void:
	match zone:
		"top":
			target.current_top += amount + heal_gift
			if target.current_top > target.data.def_top: target.is_overhealed = true
			if source.data.def_top > 0 and target.data.def_top > 0:
				source.current_top += amount
				if source.current_top > source.data.def_top: source.is_overhealed = true
			if source.is_dirty_top:
				source.is_dirty_top = false
				source.gain_action_experience("clean_dirty_top")
				source.gain_action_experience("clean_dirty_defense")
			if target.is_dirty_top:
				target.is_dirty_top = false
				target.gain_action_experience("clean_dirty_top")
				target.gain_action_experience("clean_dirty_defense")
		"front":
			target.current_front += amount + heal_gift
			if target.current_front > target.data.def_front: target.is_overhealed = true
			if target.is_dirty_front:
				target.is_dirty_front = false
				target.gain_action_experience("clean_dirty_front")
				target.gain_action_experience("clean_dirty_defense")
			# v38: щит на леченой передней зоне смягчает первое попадание.
			target.is_water_shield_front = true
			_mark_heal_shield(target, "front")
		"back":
			target.current_back += amount + heal_gift
			if target.current_back > target.data.def_back: target.is_overhealed = true
			if target.is_dirty_back:
				target.is_dirty_back = false
				target.gain_action_experience("clean_dirty_back")
				target.gain_action_experience("clean_dirty_defense")
			# v38: щит на леченой задней зоне смягчает первое попадание.
			target.is_water_shield_back = true
			_mark_heal_shield(target, "back")


func _mark_heal_shield(card: Card, zone: String) -> void:
				# v38: запоминает, что щит на зоне появился ОТ ЛЕЧЕНИЯ (цифра защиты
				# остаётся зеленоватой, а не серой, как у обычного водяного щита).
				if not is_instance_valid(card):
						return
				var zones: Array = card.get_meta("battle_heal_shield_zones", []) if card.has_meta("battle_heal_shield_zones") else []
				if not zones.has(zone):
						zones.append(zone)
				card.set_meta("battle_heal_shield_zones", zones)

func _consume_water_shield_clear_meta(card: Card, zone: String) -> void:
				# v38: щит зоны поглощён — отметка «щит от лечения» снимается.
				if not is_instance_valid(card) or not card.has_meta("battle_heal_shield_zones"):
						return
				var zones: Array = card.get_meta("battle_heal_shield_zones")
				if zones.has(zone):
						zones.erase(zone)
						card.set_meta("battle_heal_shield_zones", zones)

func _get_breakthrough_candidates() -> Array[Card]:
				var candidates: Array[Card] = []
				for e_idx in range(enemy_slots.size()):
						var e_card: Card = enemy_slots[e_idx].current_card
						if not is_instance_valid(e_card) or e_card.current_attack <= 0:
							continue
						if e_card.stun_turns > 0:
							continue
						if e_card.is_enraged and e_card.grudge_stunner != null:
							continue
						if _get_blockers_for(e_idx).is_empty():
							candidates.append(e_card)
				return candidates

func _phase_breakthrough(candidates: Array[Card]) -> bool:
				var unneutralized: Array[Card] = []
				for e_card in candidates:
						if not is_instance_valid(e_card) or e_card.current_attack <= 0:
							continue
						var enemy_slot := e_card.get_parent() as Slot
						if enemy_slot == null:
							continue
						var e_idx := enemy_slots.find(enemy_slot)
						if e_idx < 0 or enemy_slot.current_card != e_card:
							continue
						if e_card.stun_turns > 0 or (e_card.is_enraged and e_card.grudge_stunner != null):
							continue
						if not _get_blockers_for(e_idx).is_empty():
							continue
						e_card.set_aura(Color.RED)
						unneutralized.append(e_card)

				if not unneutralized.is_empty():
						var breaker: Card = unneutralized[0]
						_battle_over = true 
						log_lbl.text = LocX.t("battle_log_breakthrough")
						log_lbl.add_theme_color_override("font_color", Color.RED)
						var original_pos = breaker.global_position
						breaker.top_level = true; breaker.global_position = original_pos; breaker.z_index = 200
						var vp = get_viewport_rect().size
						var charge_pos = Vector2(vp.x / 2 - Card.CARD_SIZE.x / 2, 200)

						var t1 = _anim_tween()
						t1.tween_property(breaker, "global_position", charge_pos, 0.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
						await t1.finished

						var t2 = _anim_tween()
						t2.set_parallel(true)
						t2.tween_property(breaker, "scale", Vector2(1.5, 1.5), 1.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
						for i in range(15):
							t2.tween_property(breaker, "global_position", charge_pos + Vector2(randf_range(-10, 10), randf_range(-10, 10)), 0.1)
						await t2.finished

						# v20: звук поражения помечается как проигранный — в окне
						# результата он повторно не включится.
						if not _lose_sfx_played:
							_lose_sfx_played = true
							AudioManager.play_sfx("lose")
						var strike_pos = Vector2(vp.x / 2 - Card.CARD_SIZE.x / 2, vp.y - 50)
						var t3 = _anim_tween()
						t3.tween_property(breaker, "global_position", strike_pos, 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
						t3.parallel().tween_property(breaker, "scale", Vector2.ONE, 0.08)
						await t3.finished

						await _finish_game_over()
						return true
				return false

func _get_defense_zone_local_center(card: Card, zone: String) -> Vector2:
				if not is_instance_valid(card):
						return Vector2.ZERO
				var label: Label = null
				match zone:
						"top": label = card.def_top_lbl
						"front": label = card.def_front_lbl
						"back": label = card.def_back_lbl
				if is_instance_valid(label):
						return label.position + label.size * 0.5
				match zone:
						"top": return Vector2(27.5, 27.5)
						"front": return Vector2(27.5, card.size.y - 32.5)
						"back": return Vector2(card.size.x - 27.5, card.size.y - 32.5)
				return card.size * 0.5

func _get_front_defense_anchor(card: Card) -> Vector2:
				if is_instance_valid(card.def_front_lbl):
						return card.def_front_lbl.position + card.def_front_lbl.size * 0.5
				return Vector2(28.0, card.size.y - 32.0)

# --- v61/v65: КАРТИНКИ АТАК И ДЕЙСТВИЙ (assets/Pics/Cards/<Карта>/attacks/...) ---
# Во время анимаций (обычная атака, мультизащита, поднятая защита, ловушки,
# тыловое лечение) обложка карты временно заменяется случайной картинкой:
# для ДЕЙСТВИЙ — из своей папки (raised_defense/traps/flank_heal), для атак —
# из папки по зонам (top/front/back/top+front/back+front/top+back/all, внутри
# vertical|horizontal; имена v65 — английские). Если папка пуста — запасный
# выбор по зонам, затем рекурсивный поиск по всей папке attacks; совсем пусто
# — остаётся стандартная картинка (обложка). v120: ПОВОРОТ КАРТЫ ВОЗВРАЩЁН —
# картинка из подпапки horizontal ЛОЖИТ КАРТУ НА БОК (см. в функции).
func _prime_attack_images_for_decks() -> void:
				# v180: картинки атак всех карт боя (колода игрока + колода противника)
				# уходят в фоновую расшифровку (CardDatabase.prime_attack_images_warmup).
				# Своя папка атак — у каждой карты, папка арта — у участников команд
				# (та же пара «id команды + название», что в _apply_attack_photo).
				for deck_index in range(player_deck.size()):
					_prime_attack_images_for_data(player_deck[deck_index])
				for deck_index in range(enemy_deck.size()):
					_prime_attack_images_for_data(enemy_deck[deck_index])

func _prime_attack_images_for_data(card_data: CardData) -> void:
				if card_data == null:
					return
				CardDatabase.prime_attack_images_warmup(card_data, "", "")
				for team in _team_definitions:
					if not is_instance_valid(team):
						continue
					var member_ids: Variant = team.get("member_card_ids")
					if member_ids is PackedStringArray and (member_ids as PackedStringArray).has(str(card_data.database_id)):
						CardDatabase.prime_attack_images_warmup(card_data, str(team.get("team_id")), str(team.get("title")))

func _apply_attack_photo(card: Card, zones: Array, preferred_folder: String = "", allow_rotation: bool = true) -> Dictionary:
	if not is_instance_valid(card) or card == null or card.data == null:
		return {}
	# v67: папка арта ищется по ИСХОДНЫМ данным карты (source_data): у боевой
	# карты data — дубликат (Card.setup) БЕЗ пути ресурса, и папка, названная
	# по файлу карты, находилась не всегда (одно из «почему картинки атак
	# не переключаются»). ПРИОРИТЕТ КОМАНДЫ: если у карты активная команда,
	# сначала ищем в Teams/<Команда>/<Участник>/attacks.
	var art_data: CardData = card.source_data if card.source_data != null else card.data
	# v70: арта команды — ТОЛЬКО у АКТИВИРОВАННОЙ команды (активация даёт
	# active_team_id). Пока команда не активирована, участник показывает
	# СВОИ картинки (карту/папку карты), а не команды.
	var photo_team_id := card.active_team_id
	var team_title := ""
	if card.has_meta("active_team_title"):
		team_title = str(card.get_meta("active_team_title"))
	elif card.has_meta("member_team_title"):
		team_title = str(card.get_meta("member_team_title"))
	var team_art_root := CardDatabase.get_team_member_art_directory(art_data, photo_team_id, team_title)
	# v120: ПОВОРОТ КАРТЫ ВОЗВРАЩЁН (отзыв): НЕТ «экрана»-плоскости, кроссфейда
	# и контр-поворотов значков — карта просто ПОВОРАЧИВАЕТСЯ вокруг центра
	# (опора = центр, позиция не смещается), а картинка из папки ложится на
	# неё ОБЫЧНОЙ подменой арта (push_temporary_art). Картинки в подпапках
	# horizontal/left|right заготавливаются ПОЛЬЗОВАТЕЛЕМ ПОВЁРНУТЫМИ заранее
	# (вертикальный файл с лежащим содержанием) — при наклоне карты такая
	# картинка выглядит как должно. allow_rotation=false — только ветки с
	# СОБСТВЕННОЙ хореографией поворота (контратака поднятой защиты).
	var pick: Dictionary = CardDatabase.pick_card_attack_image(art_data, zones, preferred_folder, team_art_root, "")
	var attack_path := str(pick.get("path", ""))
	if attack_path.is_empty():
		return {}
	var texture := CardDatabase.load_attack_texture(attack_path)
	if texture == null:
		return {}
	var context := {"card": card}
	if allow_rotation and bool(pick.get("horizontal", false)):
		var rotation_dir := str(pick.get("dir", "right"))
		if rotation_dir != "left" and rotation_dir != "right":
			rotation_dir = "right"
		var horizontal_angle := deg_to_rad(-90.0) if rotation_dir == "left" else deg_to_rad(90.0)
		context["horizontal"] = true
		context["pivot"] = card.pivot_offset
		context["rotation"] = card.rotation
		card.pivot_offset = card.size * 0.5
		card.rotation = horizontal_angle
	if card.push_temporary_art(texture):
		context["temporary"] = true
	elif is_instance_valid(card.art_texture_rect):
		context["texture_rect"] = card.art_texture_rect
		context["original_texture"] = card.art_texture_rect.texture
		card.art_texture_rect.texture = texture
	return context


func _restore_attack_photo_texture(context: Dictionary) -> void:
	# v120: возврат обложки И ПОВОРОТА: горизонтальная картинка ложила карту
	# на бок — карта выпрямляется, опора возвращается. Ключи поворота
	# СТИРАЮТСЯ из context — повторный вызов для того же контекста (контекст
	# переиспользуется между ударами одной серии) безвреден.
	if context.is_empty():
		return
	if context.has("rotation"):
		var rot_card: Card = context.get("card")
		if is_instance_valid(rot_card):
			rot_card.pivot_offset = context.get("pivot", rot_card.pivot_offset)
			rot_card.rotation = float(context.get("rotation", rot_card.rotation))
		context.erase("rotation")
		context.erase("pivot")
		context.erase("horizontal")
	# v66: подмена снимается парным pop_temporary_art — возвращается
	# стандартный арт и разрывается защита от перерисовки.
	if bool(context.get("temporary", false)):
		var photo_card: Card = context.get("card")
		if is_instance_valid(photo_card):
			photo_card.pop_temporary_art()
		return
	var texture_rect: TextureRect = context.get("texture_rect")
	if is_instance_valid(texture_rect):
		texture_rect.texture = context.get("original_texture")



func _await_tween_finished_safe(tween: Tween) -> void:
	# v117: await по твину, который УЖЕ закончился, висит навсегда (сигнал
	# finished уже был) — ждём только ещё живой твин.
	if is_instance_valid(tween) and tween.is_running():
		await tween.finished


# v120: гашение ХРАНИМОЙ картинки атаки между ударами — возврат обложки
# И выпрямление лежащей защитницы перед новым подлётом врага.
func _drop_kept_defense_photo(context: Dictionary) -> void:
	_restore_attack_photo_texture(context)



func _get_attack_stat_global_center(card: Card) -> Vector2:
				# Use the exact rendered CardAttack control, not an estimated position
				# derived from the HP badge or the card rectangle.
				if is_instance_valid(card) and is_instance_valid(card.atk_label):
						return card.atk_label.get_global_transform() * (card.atk_label.size * 0.5)
				return card.get_global_transform() * (card.size * 0.5)

func _get_position_for_anchor_at_world_point(card: Control, local_anchor: Vector2, world_point: Vector2) -> Vector2:
				# Translate the control by the difference between its current transformed
				# anchor and the requested point. This works with rotation and scale.
				var current_anchor_world: Vector2 = card.get_global_transform() * local_anchor
				return card.global_position + (world_point - current_anchor_world)

func _restore_raised_defense_card(card: Card, context: Dictionary) -> void:
				if not is_instance_valid(card):
						return
				card.pivot_offset = context.get("pivot", card.pivot_offset)
				card.rotation = float(context.get("rotation", 0.0))
				card.scale = context.get("scale", Vector2.ONE)
				card.top_level = bool(context.get("top_level", false))
				card.z_as_relative = bool(context.get("z_relative", true))
				card.z_index = int(context.get("z_index", 0))
				if bool(context.get("top_level", false)):
						card.global_position = context.get("global_position", card.global_position)
				else:
						card.position = context.get("local_position", Vector2.ZERO)

func _perform_raised_defense_counter(source: Card, target: Card, normal_damage: int, extra_damage: int, normal_calculation: Dictionary, extra_calculation: Dictionary) -> void:
				if not is_instance_valid(source) or not is_instance_valid(target):
						return
				# v37: отдельный звук ВЕРХНЕЙ (поднятой) защиты — ключ «top_defense»
				# (файл assets/Sounds/sfx/top_defense.ogg).
				AudioManager.play_sfx("top_defense")

				var source_context := {
						"global_position": source.global_position,
						"local_position": source.position,
						"rotation": source.rotation,
						"pivot": source.pivot_offset,
						"scale": source.scale,
						"top_level": source.top_level,
						"z_relative": source.z_as_relative,
						"z_index": source.z_index
				}
				var front_anchor := _get_front_defense_anchor(source)
				# The visual destination is the enemy's ATTACK badge. The counter still
				# damages the enemy's HP below; this point is only for the animation.
				var target_attack_point := _get_attack_stat_global_center(target)
				var staging_contact_point := target_attack_point + Vector2(-18.0, -50.0)
				# v61/v65: ПОДНЯТАЯ ЗАЩИТА — у контратакующей карты своя картинка:
				# сначала папка действия «raised_defense» (пусто — прежний выбор по
				# зоне «front», совсем пусто — стандартная обложка).
				var counter_photo_context := _apply_attack_photo(source, ["front"], CardDatabase.ATTACK_FOLDER_RAISED_DEFENSE, false)
				var attack_angle := deg_to_rad(-20.0)


				# Switching to top-level changes the transform space. Restore the actual
				# world position, then rotate around the front-defense badge and calculate
				# its transformed (scaled/rotated) location for precise alignment.
				source.top_level = true
				source.z_as_relative = false
				source.z_index = 520
				source.global_position = source_context["global_position"]
				source.pivot_offset = front_anchor
				source.rotation = attack_angle
				var staging_position := _get_position_for_anchor_at_world_point(source, front_anchor, staging_contact_point)
				var impact_position := _get_position_for_anchor_at_world_point(source, front_anchor, target_attack_point)
				# Restore the starting angle so the first phase visibly rotates the card
				# while it travels; the destination was calculated for the -20 degree pose.
				source.rotation = float(source_context["rotation"])

				# Phase 1: move from the actual slot position to the staging point left of
				# the enemy, rotating around the front-defense badge.
				var approach_duration := _scaled_attack_animation_time(0.42)
				var approach := _anim_tween()
				approach.set_parallel(true)
				approach.tween_property(source, "global_position", staging_position, approach_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				approach.tween_property(source, "rotation", attack_angle, approach_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				await approach.finished

				# Phases 2 and 3: one continuous attack sound spans both impacts. Each
				# contact has its own hit sound and its own damage number.
				var attack_duration := _scaled_attack_animation_time(maxf(source.get_card_sfx_length("attack", "attack"), 0.24), 0.08)
				var beat_duration := attack_duration * 0.5
				var lunge_duration := maxf(_scaled_attack_animation_time(0.035, 0.01), beat_duration * 0.22)
				var contact_duration := maxf(_scaled_attack_animation_time(0.02, 0.01), beat_duration * 0.08)
				var return_duration := maxf(_scaled_attack_animation_time(0.035, 0.01), beat_duration - lunge_duration - contact_duration)
				source.play_card_sfx("attack", "attack")

				var first_lunge := _anim_tween()
				first_lunge.tween_property(source, "global_position", impact_position, lunge_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
				await first_lunge.finished
				# v37: в контратаке верхней защиты звучит ОДИН файл атаки — БЕЗ звука удара.
				target.current_defense = maxi(0, target.current_defense - normal_damage)
				_spawn_dmg_text(_get_attack_stat_global_center(target) + Vector2(-14.0, -8.0), normal_damage)
				_record_damage_event(source, target, "hp", LocX.t("counterattack_first_strike"), normal_calculation, normal_damage)
				target.update_stats()
				await _wait(contact_duration)

				var first_recoil := _anim_tween()
				first_recoil.tween_property(source, "global_position", staging_position, return_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				await first_recoil.finished

				var second_lunge := _anim_tween()
				second_lunge.tween_property(source, "global_position", impact_position, lunge_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
				await second_lunge.finished
				if extra_damage > 0:
						target.current_defense = maxi(0, target.current_defense - extra_damage)
						_spawn_dmg_text(_get_attack_stat_global_center(target) + Vector2(15.0, 10.0), extra_damage, false, true)
						_record_damage_event(source, target, "hp", LocX.t("counterattack_extra_strike"), extra_calculation, extra_damage)
				target.update_stats()
				await _wait(contact_duration)

				var second_recoil := _anim_tween()
				second_recoil.tween_property(source, "global_position", staging_position, return_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				await second_recoil.finished

				# Phase 4: a small lift beside the enemy, followed by a return to the
				# exact original slot transform.
				# v61: обложка возвращается перед отходом; поворот вернётся сам
				# (return_home крутит rotation к исходному, pivot вернёт
				# _restore_raised_defense_card из source_context).
				_restore_attack_photo_texture(counter_photo_context)
				var lift := _anim_tween()
				lift.tween_property(source, "global_position", staging_position + Vector2(0.0, -18.0), _scaled_attack_animation_time(0.12)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				await lift.finished
				var return_home := _anim_tween()
				return_home.set_parallel(true)
				return_home.tween_property(source, "global_position", source_context["global_position"], _scaled_attack_animation_time(0.38)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
				return_home.tween_property(source, "rotation", float(source_context["rotation"]), _scaled_attack_animation_time(0.38)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
				return_home.tween_property(source, "scale", source_context["scale"], _scaled_attack_animation_time(0.38))
				await return_home.finished
				_restore_raised_defense_card(source, source_context)

func _perform_raised_defense_multi_counter(source: Card, target: Card, normal_damage: int, extra_damage: int, normal_calculation: Dictionary, extra_calculation: Dictionary, incoming_damage: int, incoming_position: Vector2, hit_index: int, total_hits: int, context: Dictionary) -> void:
				if not is_instance_valid(source) or not is_instance_valid(target):
						return

				# v37: отдельный звук верхней (поднятой) защиты — и в многократной
				# контратаке (ключ «top_defense»).
				AudioManager.play_sfx("top_defense")

				# The player card is staged only once and remains there for the entire
				# multi-attack sequence. The attacking enemy card performs every lunge.
				if not bool(context.get("initialized", false)):
						var source_context := {
							"global_position": source.global_position,
							"local_position": source.position,
							"rotation": source.rotation,
							"pivot": source.pivot_offset,
							"scale": source.scale,
							"top_level": source.top_level,
							"z_relative": source.z_as_relative,
							"z_index": source.z_index
						}
						var front_anchor := _get_front_defense_anchor(source)
						var target_attack_point := _get_attack_stat_global_center(target)
						var staging_contact_point := target_attack_point + Vector2(-18.0, -50.0)
						# v118: КАРТИНКА КОНТРАТАКИ — ТОЖЕ В МНОГОКРАТНОЙ КОНТРАТАКЕ (отзыв:
						# раньше она была только в одиночной — «иногда при поднятой защите не
						# отображается картинка»). Ставится ОДИН раз и живёт до конца серии.
						var counter_photo_context := _apply_attack_photo(source, ["front"], CardDatabase.ATTACK_FOLDER_RAISED_DEFENSE, false)
						source.top_level = true
						source.z_as_relative = false
						source.z_index = 520
						source.global_position = source_context["global_position"]
						source.pivot_offset = front_anchor
						var raised_angle := deg_to_rad(-20.0)

						source.rotation = raised_angle
						var staging_position := _get_position_for_anchor_at_world_point(source, front_anchor, staging_contact_point)
						source.rotation = float(source_context["rotation"])
						var approach_duration := _scaled_attack_animation_time(0.42)
						var approach := _anim_tween()
						approach.set_parallel(true)
						approach.tween_property(source, "global_position", staging_position, approach_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
						approach.tween_property(source, "rotation", raised_angle, approach_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
						await approach.finished
						context["source_context"] = source_context
						context["source_card"] = source
						context["staging_position"] = staging_position
						context["source_anchor"] = front_anchor
						context["photo"] = counter_photo_context
						context["initialized"] = true

				var source_anchor: Vector2 = context["source_anchor"]
				var target_anchor := _get_front_defense_anchor(target)
				var source_anchor_world: Vector2 = source.get_global_transform() * source_anchor
				var target_context := {
						"global_position": target.global_position,
						"rotation": target.rotation,
						"pivot": target.pivot_offset,
						"scale": target.scale,
						"z_relative": target.z_as_relative,
						"z_index": target.z_index
				}
				target.pivot_offset = target_anchor
				target.z_as_relative = false
				# v27: поднятая защита — карта игрока ПОВЕРХ атакующей карты противника
				# (источник получил z 520, враг остаётся на 500).
				target.z_index = 500
				var target_contact_position := _get_position_for_anchor_at_world_point(target, target_anchor, source_anchor_world)

				var attack_duration := _scaled_attack_animation_time(maxf(target.get_card_sfx_length("attack", "attack"), 0.2), 0.08)
				# Spend most of the attack beat on the approach, then return promptly.
				# This removes the old long pause with the enemy hovering over the player.
				var lunge_duration := maxf(_scaled_attack_animation_time(0.06, 0.02), attack_duration * 0.68)
				var return_duration := maxf(_scaled_attack_animation_time(0.04, 0.02), attack_duration - lunge_duration)
				target.play_card_sfx("attack", "attack")
				var lunge := _anim_tween()
				lunge.tween_property(target, "global_position", target_contact_position, lunge_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
				await lunge.finished

				# Contact: the incoming strike hits the raised front defense; the raised
				# defense then returns the normal counter damage plus its perk bonus.
				# v37: без отдельного звука удара — звучит только один файл атаки.
				if incoming_damage > 0:
						_spawn_dmg_text(incoming_position, incoming_damage)
				var total_counter_damage := normal_damage + extra_damage
				target.current_defense = maxi(0, target.current_defense - total_counter_damage)
				_spawn_dmg_text(_get_attack_stat_global_center(target), total_counter_damage)
				_record_damage_event(source, target, "hp", LocX.t("counterattack_counterstrike"), normal_calculation, normal_damage)
				if extra_damage > 0:
						_record_damage_event(source, target, "hp", LocX.t("counterattack_extra_damage"), extra_calculation, extra_damage)
				target.update_stats()

				var retreat := _anim_tween()
				retreat.tween_property(target, "global_position", target_context["global_position"], return_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				await retreat.finished
				target.pivot_offset = target_context["pivot"]
				target.rotation = float(target_context["rotation"])
				target.scale = target_context["scale"]
				target.z_as_relative = bool(target_context["z_relative"])
				target.z_index = int(target_context["z_index"])
				target.global_position = target_context["global_position"]

				if hit_index >= total_hits:
						var source_context: Dictionary = context["source_context"]
						var staging_position: Vector2 = context["staging_position"]
						# v118: обложка возвращается перед отходом (как в одиночной контратаке).
						_restore_attack_photo_texture(context.get("photo", {}))
						var lift := _anim_tween()
						lift.tween_property(source, "global_position", staging_position + Vector2(0.0, -18.0), _scaled_attack_animation_time(0.12)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
						await lift.finished
						var return_home := _anim_tween()
						return_home.set_parallel(true)
						return_home.tween_property(source, "global_position", source_context["global_position"], _scaled_attack_animation_time(0.38)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
						return_home.tween_property(source, "rotation", float(source_context["rotation"]), _scaled_attack_animation_time(0.38)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
						return_home.tween_property(source, "scale", source_context["scale"], _scaled_attack_animation_time(0.38))
						await return_home.finished
						_restore_raised_defense_card(source, source_context)
						context.clear()

func _play_booby_trap_animation(player_card: Card, enemy_card: Card) -> void:
				if not is_instance_valid(player_card) or not is_instance_valid(enemy_card):
						return
				# v28: отдельный звук сработавшей ловушки (ключ «trap»; файлы можно
				# положить в assets/Sounds/sfx/trap/ — играется случайный из папки).
				AudioManager.play_sfx("trap")
				var context: Dictionary = _raise_for_animation(player_card)
				player_card.z_index = 4096
				# v61/v65: ЛОВУШКИ — своя картинка: сначала папка действия «traps»,
				# пусто — прежний выбор (папка «top+front», затем по отдельным зонам);
				# пусто везде — остаётся обложка.
				var trap_photo_context := _apply_attack_photo(player_card, ["top", "front"], CardDatabase.ATTACK_FOLDER_TRAPS)
				# The contact point is halfway between the enemy's front and top defenses;
				# both anchors lie in the upper half of the enemy card.
				var front_anchor: Vector2 = _card_stat_center(enemy_card, "front")
				var top_anchor: Vector2 = _card_stat_center(enemy_card, "top")
				var contact_point: Vector2 = front_anchor.lerp(top_anchor, 0.5)
				var contact_position: Vector2 = contact_point - player_card.size * 0.5
				var approach := _anim_tween()
				approach.tween_property(player_card, "global_position", contact_position, _scaled_attack_animation_time(0.48)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
				await approach.finished
				# The rubbing motion follows a small, smooth loop instead of snapping
				# between distant left/right offsets. The enemy card remains stationary.
				var rub := _anim_tween()
				for i in range(8):
						var phase := TAU * float(i + 1) / 8.0
						var offset := Vector2(cos(phase) * 1.5, sin(phase) * 0.9)
						rub.tween_property(player_card, "global_position", contact_position + offset, _scaled_attack_animation_time(0.10)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
				await rub.finished
				# v125: фото/поворот — ДО обратного полёта (как во фланге): полёт с ещё
				# повёрнутой картой оставлял карту игрока смещённой после анимации.
				_restore_attack_photo_texture(trap_photo_context)
				var restore_tween := _anim_tween()
				restore_tween.tween_property(player_card, "global_position", context["pos"], _scaled_attack_animation_time(0.48)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
				await restore_tween.finished
				_restore_after_animation(player_card, context)


# Собирает независимые группы мультизащиты. В очередь попадают только те
# атакующие, у которых эта карта является единственным защитником: тогда
# распределение ударов не меняется, меняется только порядок их анимации.
# v84: y_shift больше НЕ фиксированный (бывшие +10% высоты защитника спускали
# атакующего НИЖЕ защиты даже без перекрытий). По умолчанию атакующий стоит
# НА УРОВНЕ атакуемой защиты; смещение по Y включается только если иначе
# атакующие перекрывают друг друга или соседние карты (см.
# _stage_multi_defense_attackers / _resolve_stage_position_overlap).
func _get_multi_defense_stage_position(defender: Card, attacker: Card, zone: String, y_shift: float = 0.0, rotation_dir: String = "") -> Vector2:
				# v125: центр карты — преобразованием (точен при любом повороте).
				var defender_center: Vector2 = defender.get_global_transform() * (defender.size * 0.5)
				var gap: float = 12.0
				# v122: ГОРИЗОНТАЛЬНАЯ (повёрнутая) защита — атакующие встают РЯДОМ С
				# защитами повёрнутой карты (отзыв): при повороте ВПРАВО атакующий ВЕРХНЕЙ
				# защиты — СПРАВА от карты, атакующие ПЕРЕДНЕЙ и ЗАДНЕЙ — СЛЕВА; при повороте
				# ВЛЕВО — наоборот (верхняя — слева, передняя/задняя — справа). Каждый стоит
				# НА СВОЕЙ ГОРИЗОНТАЛЬНОЙ ЛИНИИ — по вертикали НАПРОТИВ атакуемой защиты
				# (центр атакующего на высоте значка защиты).
				var horizontal_dir := rotation_dir
				if horizontal_dir.is_empty() and is_instance_valid(defender):
					var angle_deg: float = absf(rad_to_deg(wrapf(defender.rotation, -PI, PI)))
					if angle_deg > 45.0 and angle_deg < 135.0:
						horizontal_dir = "right" if wrapf(defender.rotation, -PI, PI) > 0.0 else "left"
				if not horizontal_dir.is_empty():
					var side_sign: float = 1.0
					if horizontal_dir == "right":
						side_sign = 1.0 if zone == "top" else -1.0
					else:
						side_sign = -1.0 if zone == "top" else 1.0
					# Повёрнутая карта лежит на боку: её ПОЛУширина по X — это ПОЛУвысота.
					var rotated_half_width: float = defender.size.y * 0.5
					var badge_center: Vector2 = _horizontal_badge_world_center(defender, zone, horizontal_dir)
					var stage_center_x: float = defender_center.x + side_sign * (rotated_half_width + attacker.size.x * 0.5 + gap)
					return _clamp_stage_to_viewport(Vector2(stage_center_x - attacker.size.x * 0.5, badge_center.y - attacker.size.y * 0.5 + y_shift), attacker)
				var stage_center: Vector2 = defender_center
				match zone:
						"top":
							stage_center += Vector2(0.0, -(defender.size.y * 0.5 + attacker.size.y * 0.5 + gap))
						"front":
							stage_center += Vector2(-(defender.size.x * 0.5 + attacker.size.x * 0.5 + gap), y_shift)
						"back":
							stage_center += Vector2(defender.size.x * 0.5 + attacker.size.x * 0.5 + gap, y_shift)
				return _clamp_stage_to_viewport(stage_center - attacker.size * 0.5, attacker)

# v141: СТАНЦИЯ атаки не уводит карту за край экрана: при мультиатаке по
# ПЕРЕДНЕЙ защите атакующего смещало на целую карту ВЛЕВО — у левого края
# стола он «улетал» за экран (отзыв №6). Позиция зажимается в видимую область.
func _clamp_stage_to_viewport(stage_pos: Vector2, attacker: Card) -> Vector2:
			if not is_instance_valid(attacker):
					return stage_pos
			var vp_size := get_viewport_rect().size
			var margin := 6.0
			var max_x := vp_size.x - attacker.size.x - margin
			var max_y := vp_size.y - attacker.size.y - margin
			if max_x < margin or max_y < margin:
					return stage_pos
			return Vector2(clampf(stage_pos.x, margin, max_x), clampf(stage_pos.y, margin, max_y))
# v122: определение НАПРАВЛЕНИЯ горизонтального поворота защиты ЗАРАНЕЕ (карта
# ещё стоит вертикально — расстановка уже «повёрнутая»). Детерминированно по
# папкам арта защиты: подпапка right есть — «вправо», иначе left — «влево».
func _predict_defense_rotation_dir(defender: Card, zone: String) -> String:
				if not is_instance_valid(defender) or defender.data == null or zone.is_empty():
					return ""
				var art_data: CardData = defender.source_data if defender.source_data != null else defender.data
				var team_title := ""
				if defender.has_meta("active_team_title"):
					team_title = str(defender.get_meta("active_team_title"))
				elif defender.has_meta("member_team_title"):
					team_title = str(defender.get_meta("member_team_title"))
				var team_art_root := CardDatabase.get_team_member_art_directory(art_data, defender.active_team_id, team_title)
				var paths: Dictionary = CardDatabase.get_card_attack_image_paths(art_data, [zone], "", team_art_root)
				var left_side: Array = paths.get("horizontal_left", [])
				var right_side: Array = paths.get("horizontal_right", [])
				if left_side.is_empty() and right_side.is_empty():
					right_side = paths.get("horizontal", [])
				if not right_side.is_empty():
					return "right"
				if not left_side.is_empty():
					return "left"
				return ""

# v122: ЦЕНТР значка защиты в МИРЕ ПОСЛЕ поворота карты на ±90° вокруг центра.
# Значок — потомок карты: локальный центр поворачивается вместе с картой.
func _horizontal_badge_world_center(defender: Card, zone: String, rotation_dir: String) -> Vector2:
				# v125: центр карты — преобразованием (точен при любом повороте).
				var defender_center: Vector2 = defender.get_global_transform() * (defender.size * 0.5)
				var label: Label = null
				if zone == "top":
					label = defender.def_top_lbl
				elif zone == "front":
					label = defender.def_front_lbl
				elif zone == "back":
					label = defender.def_back_lbl
				if label == null or not is_instance_valid(label):
					return defender_center
				var local_center: Vector2 = label.position + label.size * 0.5
				var rel: Vector2 = local_center - defender.size * 0.5
				var angle: float = deg_to_rad(90.0) if rotation_dir == "right" else deg_to_rad(-90.0)
				var rotated_rel: Vector2 = Vector2(rel.x * cos(angle) - rel.y * sin(angle), rel.x * sin(angle) + rel.y * cos(angle))
				return defender_center + rotated_rel

# v122: перекрытия при ГОРИЗОНТАЛЬНОЙ расстановке гасятся СДВИГОМ ПО X НАРУЖУ
# от карты — атакующий остаётся НА СВОЕЙ ГОРИЗОНТАЛЬНОЙ ЛИНИИ (по вертикали
# напротив своей защиты), одновременные атакующие не перекрывают друг друга.
func _resolve_horizontal_stage_overlap(base_position: Vector2, attacker: Card, side_sign: float, obstacles: Array[Rect2]) -> Vector2:
				var candidate: Vector2 = base_position
				var step: float = maxf(28.0, attacker.size.x * 0.35)
				for push_index in range(10):
					if not _rect_overlaps_any(Rect2(candidate, attacker.size), obstacles):
						return candidate
					candidate.x += side_sign * step
				return candidate

# v84: служебные прямоугольники для проверки перекрытий при расстановке.
func _shrunk_hit_rect(rect: Rect2) -> Rect2:
				return rect.grow(-4.0)

func _rect_overlaps_any(rect: Rect2, rects: Array[Rect2]) -> bool:
				var shrunk := _shrunk_hit_rect(rect)
				for other in rects:
						if shrunk.intersects(other):
									return true
				return false

# v84: если базовая позиция перекрывает препятствие — подбираем смещение по Y
# (вниз/вверх с шагом), иначе возвращаем базовую позицию БЕЗ смещения.
func _resolve_stage_position_overlap(defender: Card, base_position: Vector2, attacker: Card, obstacles: Array[Rect2]) -> Vector2:
				if not _rect_overlaps_any(Rect2(base_position, attacker.size), obstacles):
						return base_position
				var shift_step: float = maxf(24.0, defender.size.y * 0.12)
				for shift_index in range(1, 7):
						var shift: float = shift_step * float(shift_index)
						for direction in [1.0, -1.0]:
								var candidate: Vector2 = base_position + Vector2(0.0, shift * direction)
								if not _rect_overlaps_any(Rect2(candidate, attacker.size), obstacles):
										return candidate
				return base_position

func _stage_multi_defense_attackers(defender: Card, participants: Array) -> void:
				if not is_instance_valid(defender) or participants.is_empty():
						return
				var tween: Tween = _anim_tween()
				tween.set_parallel(true)
				var stage_index: int = 0
				# v84: препятствия — остальные карты игрока на столе (кроме защитника).
				var obstacles: Array[Rect2] = []
				for p_slot in player_slots:
						var other_card: Card = p_slot.current_card
						if is_instance_valid(other_card) and other_card != defender and other_card.is_on_board:
							obstacles.append(_shrunk_hit_rect(Rect2(other_card.global_position, other_card.size)))
				# v84: базовые позиции БЕЗ смещения по Y.
				var placements: Array[Dictionary] = []
				for participant_variant in participants:
						var participant: Dictionary = participant_variant
						var attacker: Card = participant.get("enemy_card") as Card
						if not is_instance_valid(attacker) or not attacker.is_on_board:
							continue
						# v122: направление поворота защиты этой зоны — заранее по папкам арта.
						var stage_dir: String = _predict_defense_rotation_dir(defender, str(participant.get("zone", "")))
						participant["stage_dir"] = stage_dir
						var base_position: Vector2 = _get_multi_defense_stage_position(defender, attacker, str(participant.get("zone", "")), 0.0, stage_dir)
						placements.append({"participant": participant, "attacker": attacker, "base": base_position})
				for placement_variant in placements:
						var placement: Dictionary = placement_variant
						var participant: Dictionary = placement["participant"]
						var attacker: Card = placement["attacker"] as Card
						# v84: смещение по Y ТОЛЬКО если иначе карты перекрываются.
						# v122: ГОРИЗОНТАЛЬНАЯ защита — перекрытия гасятся сдвигом ПО X наружу
						# (атакующий не сходит со своей горизонтальной линии).
						var placement_dir: String = str(placement["participant"].get("stage_dir", ""))
						var target_position: Vector2
						if not placement_dir.is_empty():
							var dir_side: float = 1.0
							if placement_dir == "right":
								dir_side = 1.0 if str(participant.get("zone", "")) == "top" else -1.0
							else:
								dir_side = -1.0 if str(participant.get("zone", "")) == "top" else 1.0
							target_position = _resolve_horizontal_stage_overlap(placement["base"], attacker, dir_side, obstacles)
						else:
							target_position = _resolve_stage_position_overlap(defender, placement["base"], attacker, obstacles)
						obstacles.append(_shrunk_hit_rect(Rect2(target_position, attacker.size)))
						var context: Dictionary = {
							"parent": attacker.get_parent(),
							"global_position": attacker.global_position,
							"local_position": attacker.position,
							"top_level": attacker.top_level,
							"z_relative": attacker.z_as_relative,
							"z_index": attacker.z_index,
							"rotation": attacker.rotation,
							"scale": attacker.scale,
							"pivot": attacker.pivot_offset
						}
						participant["stage_context"] = context
						attacker.top_level = true
						attacker.z_as_relative = false
						attacker.global_position = context["global_position"]
						attacker.z_index = 210 + stage_index
						attacker.visible = true
						tween.tween_property(attacker, "global_position", target_position, _scaled_attack_animation_time(0.42)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
						stage_index += 1
				await tween.finished

func _restore_multi_defense_attackers(participants: Array) -> void:
				var tween: Tween = _anim_tween()
				tween.set_parallel(true)
				var has_motion: bool = false
				for participant_variant in participants:
						var participant: Dictionary = participant_variant
						var attacker: Card = participant.get("enemy_card") as Card
						var context: Dictionary = participant.get("stage_context", {})
						if not is_instance_valid(attacker) or not attacker.is_on_board or context.is_empty():
							continue
						var original_parent: Node = context.get("parent") as Node
						if attacker.get_parent() != original_parent:
							continue
						var original_global: Vector2 = context.get("global_position", attacker.global_position)
						tween.tween_property(attacker, "global_position", original_global, _scaled_attack_animation_time(0.30)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
						has_motion = true
				if has_motion:
						await tween.finished
				else:
						tween.kill()
				for participant_variant in participants:
						var participant: Dictionary = participant_variant
						var attacker: Card = participant.get("enemy_card") as Card
						var context: Dictionary = participant.get("stage_context", {})
						if not is_instance_valid(attacker) or not attacker.is_on_board or context.is_empty():
							continue
						var original_parent: Node = context.get("parent") as Node
						if attacker.get_parent() != original_parent:
							continue
						attacker.top_level = bool(context.get("top_level", false))
						attacker.z_as_relative = bool(context.get("z_relative", true))
						attacker.z_index = int(context.get("z_index", 0))
						attacker.rotation = float(context.get("rotation", 0.0))
						attacker.scale = context.get("scale", Vector2.ONE)
						attacker.pivot_offset = context.get("pivot", attacker.pivot_offset)
						if bool(context.get("top_level", false)):
							attacker.global_position = context.get("global_position", attacker.global_position)
						else:
							attacker.position = context.get("local_position", Vector2.ZERO)

func _stage_multi_attack_defenders_arc(attacker: Card, target_cards: Array[Card]) -> Array[Dictionary]:
				var contexts: Array[Dictionary] = []
				if not is_instance_valid(attacker) or target_cards.size() < 2:
						return contexts

				var attacker_center: Vector2 = attacker.global_position + attacker.size * 0.5
				var central_card: Card = null
				var nearest_distance: float = 999999999.0
				for target_card in target_cards:
						if not is_instance_valid(target_card) or not target_card.is_on_board:
							continue
						var target_center: Vector2 = target_card.global_position + target_card.size * 0.5
						var distance: float = attacker_center.distance_to(target_center)
						if distance < nearest_distance:
							nearest_distance = distance
							central_card = target_card
				if not is_instance_valid(central_card):
						return contexts

				var central_center: Vector2 = central_card.global_position + central_card.size * 0.5
				var radius: float = attacker_center.distance_to(central_center)
				var vertical_direction: float = 1.0 if central_center.y >= attacker_center.y else -1.0
				var tween: Tween = null
				var stage_index: int = 0
				for target_card in target_cards:
						if not is_instance_valid(target_card) or not target_card.is_on_board:
							continue
						var context: Dictionary = {
							"card": target_card,
							"parent": target_card.get_parent(),
							"global_position": target_card.global_position,
							"local_position": target_card.position,
							"top_level": target_card.top_level,
							"z_relative": target_card.z_as_relative,
							"z_index": target_card.z_index,
							"rotation": target_card.rotation,
							"scale": target_card.scale,
							"pivot": target_card.pivot_offset
						}
						contexts.append(context)
						target_card.top_level = true
						target_card.z_as_relative = false
						target_card.global_position = context["global_position"]
						target_card.z_index = 220 + stage_index
						if target_card != central_card:
							var target_center: Vector2 = target_card.global_position + target_card.size * 0.5
							var horizontal_distance: float = absf(target_center.x - attacker_center.x)
							if horizontal_distance <= radius:
								var vertical_squared: float = maxf(0.0, radius * radius - horizontal_distance * horizontal_distance)
								var vertical_distance: float = sqrt(vertical_squared)
								var current_vertical_distance: float = absf(target_center.y - attacker_center.y)
								# Side cards are raised only; the nearest (central) card stays exactly
								# where it was, and all feasible side centers lie on its radius.
								if vertical_distance <= current_vertical_distance + 0.5:
									var target_center_y: float = attacker_center.y + vertical_direction * vertical_distance
									var original_position: Vector2 = context.get("global_position", target_card.global_position)
									var target_position: Vector2 = Vector2(original_position.x, target_center_y - target_card.size.y * 0.5)
									if absf(target_position.y - original_position.y) > 0.5:
										if tween == null:
											tween = _anim_tween()
											tween.set_parallel(true)
										tween.tween_property(target_card, "global_position", target_position, _scaled_attack_animation_time(0.36)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
						stage_index += 1
				if tween != null:
						await tween.finished
				return contexts

func _restore_multi_attack_defenders_arc(contexts: Array[Dictionary]) -> void:
				if contexts.is_empty():
						return
				var tween: Tween = null
				for context in contexts:
						var target_card: Card = context.get("card") as Card
						if not is_instance_valid(target_card) or not target_card.is_on_board:
							continue
						var original_parent: Node = context.get("parent") as Node
						if target_card.get_parent() != original_parent:
							continue
						var original_global: Vector2 = context.get("global_position", target_card.global_position)
						if target_card.global_position.distance_to(original_global) > 0.5:
							if tween == null:
								tween = _anim_tween()
								tween.set_parallel(true)
							tween.tween_property(target_card, "global_position", original_global, _scaled_attack_animation_time(0.30)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
				if tween != null:
						await tween.finished
				for context in contexts:
						var target_card: Card = context.get("card") as Card
						if not is_instance_valid(target_card) or not target_card.is_on_board:
							continue
						var original_parent: Node = context.get("parent") as Node
						if target_card.get_parent() != original_parent:
							continue
						target_card.top_level = bool(context.get("top_level", false))
						target_card.z_as_relative = bool(context.get("z_relative", true))
						target_card.z_index = int(context.get("z_index", 0))
						target_card.rotation = float(context.get("rotation", 0.0))
						target_card.scale = context.get("scale", Vector2.ONE)
						target_card.pivot_offset = context.get("pivot", target_card.pivot_offset)
						if bool(context.get("top_level", false)):
							target_card.global_position = context.get("global_position", target_card.global_position)
						else:
							target_card.position = context.get("local_position", Vector2.ZERO)


func _collect_multi_defense_attack_groups() -> Array[Dictionary]:
				var groups: Array[Dictionary] = []
				for player_slot in player_slots:
						var defender: Card = player_slot.current_card
						if not is_instance_valid(defender) or defender.data == null or not defender.is_on_board:
							continue
						if defender.stun_turns > 0:   # v196: застаненный защитник в группу мультизащиты не входит
							continue
						if not _is_multi_def_card(defender) or defender.connections.size() < 2:
							continue
						# Ловушка должна заменять конкретный удар своей анимацией; оставляем
						# такие карты в обычном обработчике, где уже работает учёт срабатывания.
						if defender.data.card_traits.has(CardData.CardTrait.BOOBY_TRAPS):
							continue

						var participants: Array[Dictionary] = []
						var seen_enemy_indices: Dictionary = {}
						var invalid_group: bool = false
						for zone in ["top", "front", "back"]:
							if not defender.connections.has(zone):
								continue
							var defense_value: int = int(defender.get("current_" + zone))
							if defense_value <= 0:
								continue
							var enemy_idx: int = int(defender.connections[zone])
							if enemy_idx < 0 or enemy_idx >= enemy_slots.size():
								continue
							var enemy_card: Card = enemy_slots[enemy_idx].current_card
							if not is_instance_valid(enemy_card):
								continue
							if not enemy_card.is_on_board or enemy_card.current_attack <= 0 or enemy_card.data == null:
								continue
							if enemy_card.stun_turns > 0 or enemy_card.is_enraged:
								continue
							# One attacker cannot occupy two zones of the same multi-defender.
							# If the current layout contains that invalid combination, leave the
							# whole defender to the original attack scheduler instead of partially
							# interleaving only some of its attackers.
							if seen_enemy_indices.has(enemy_idx):
								invalid_group = true
								continue
							seen_enemy_indices[enemy_idx] = true
							var blockers: Array[Card] = _get_blockers_for(enemy_idx)
							if blockers.size() != 1 or blockers[0] != defender:
								invalid_group = true
								continue
							participants.append({
								"zone": zone,
								"enemy_idx": enemy_idx,
								"enemy_card": enemy_card,
								"defender": defender,
								"hits": _trait_max_attacks(enemy_card.data)
							})

						if invalid_group or participants.size() < 2:
							continue
						var member_indices: Array[int] = []
						var leader_index: int = 8
						for participant in participants:
							var participant_enemy_idx: int = int(participant["enemy_idx"])
							member_indices.append(participant_enemy_idx)
							leader_index = mini(leader_index, participant_enemy_idx)
						groups.append({
							"leader": leader_index,
							"members": member_indices,
							"participants": participants
						})
				return groups

func _is_multi_defense_group_participant_active(participant: Dictionary) -> bool:
				var defender: Card = participant.get("defender") as Card
				var enemy_card: Card = participant.get("enemy_card") as Card
				var enemy_idx: int = int(participant.get("enemy_idx", -1))
				var zone: String = str(participant.get("zone", ""))
				if not is_instance_valid(defender) or not is_instance_valid(enemy_card):
						return false
				if defender.stun_turns > 0:   # v196: застаненный защитник не участвует в группе
						return false
				if not defender.is_on_board or not enemy_card.is_on_board:
						return false
				if enemy_idx < 0 or enemy_idx >= enemy_slots.size():
						return false
				var defender_slot: Slot = defender.get_parent() as Slot
				var enemy_slot: Slot = enemy_slots[enemy_idx]
				if not is_instance_valid(defender_slot) or defender_slot.current_card != defender:
						return false
				if not is_instance_valid(enemy_slot) or enemy_slot.current_card != enemy_card:
						return false
				if not defender.connections.has(zone) or int(defender.connections[zone]) != enemy_idx:
						return false
				# Keep the participant in the visual queue even after its linked defense
				# reaches zero or the attacker is reduced to zero HP by a counterattack.
				# Damage/counterattack are suppressed separately for an exhausted zone;
				# attacker death is deferred until the whole multi-defense group is done.
				return enemy_card.current_attack > 0

func _apply_multi_defense_group_damage(attacker: Card, defender: Card, zone: String, hit_multiplier: int, damage_position_override: Vector2 = Vector2.ZERO) -> void:
				if not is_instance_valid(attacker) or not is_instance_valid(defender):
						return
				if not attacker.is_on_board or not defender.is_on_board or defender.data == null:
						return
				# A zeroed defense still receives its remaining visual attack animations,
				# but no further damage or counterattack is resolved against that attacker.
				if int(defender.get("current_" + zone)) <= 0:
						# v141: ЖУРНАЛ — удар по исчерпанной защите не исчезает молча.
						_append_battle_journal_entry(LocX.t("casino_journal_zone_empty"), "info")
						return

				# v114: КАМЕННАЯ КОЖА (dmg_cut). v191: урон врага по зоне — единое правило боя и прогноза
				# (BattleRules.enemy_hit_steps); в группе мультизащиты задняя защита получает ×2 ВСЕГДА
				# (back_always_double = true) — как было в этой ветке до патча.
				var attacker_state: Dictionary = _rules_card_state(attacker)
				var defender_state: Dictionary = _rules_card_state(defender)
				var water_shield_hit := (zone == "front" and defender.is_water_shield_front) or (zone == "back" and defender.is_water_shield_back)
				var hit_steps: Dictionary = BattleRulesScript.enemy_hit_steps(attacker_state, defender_state, zone, water_shield_hit, hit_multiplier, true, _combat_balance())
				var damage_calculation: Dictionary = {}
				var damage: int = 0
				# v69: позиция цифры урона может приходить ДО поворота защитника
				# (фото защиты поворачивает карту — значки смещаются).
				var damage_position: Vector2 = damage_position_override if damage_position_override != Vector2.ZERO else _card_stat_center(defender, zone)

				match zone:
					"front", "top", "back":
						damage_calculation = BattleRulesScript.calculate_damage(float(hit_steps["base"]), hit_steps["steps"])
						damage = int(damage_calculation["amount"])
						if damage > 0 and _casino_shield_absorb(defender, zone):
							# v94: ЩИТ ЗАБЕГА — удар по карте поглощается целиком (раз за бой).
							damage = 0
							_append_battle_journal_entry(LocX.t("casino_journal_absorbed"), "info")
						else:
							if zone == "front":
								defender.current_front -= damage
							elif zone == "top":
								defender.current_top -= damage
							elif zone == "back":
								defender.current_back -= damage
						if zone != "top":
							_consume_water_shield(defender, zone)
					_:
						return

				if damage > 0:
						defender.gain_action_experience("player_damaged")
						_spawn_dmg_text(damage_position, damage)
						_record_damage_event(attacker, defender, zone, LocX.t("attack"), damage_calculation, damage)
						_apply_enemy_bruise(defender, zone, damage)
						# v110: реакция защитника на удар — дрожь/вспышка по силе урона.
						_apply_hit_impact(defender, damage, false)
				defender.is_overhealed = false

				# v191: контратака — единое правило боя и прогноза (BattleRules.counter_steps).
				var counter_steps: Dictionary = BattleRulesScript.counter_steps(defender_state, defender.current_attack, attacker.current_defense, _combat_balance(), false)
				if bool(counter_steps["crit"]) and is_instance_valid(log_lbl):
					log_lbl.text = LocX.t("casino_crit_log")
				var counter_calculation: Dictionary = BattleRulesScript.calculate_damage(float(counter_steps["base"]), counter_steps["steps"])
				var counter_damage: int = int(counter_calculation["amount"])
				_kill_bonus_note_suppressed_counter(defender)   # v181
				# v141: перки дамагера «ФОКУС»/«ВЕЕР» — по целям контратак раунда (BattleRules.counter_target_bonus).
				counter_damage += int(_casino_counter_target_bonus(defender, attacker))
				if counter_damage > 0:
						attacker.current_defense -= counter_damage
						defender.gain_action_experience("counter_attack")
						defender.gain_action_experience("enemy_damaged")
						_spawn_dmg_text(_card_stat_center(attacker, "hp"), counter_damage)
						_record_damage_event(defender, attacker, "hp", LocX.t("counterattack"), counter_calculation, counter_damage)
						# v110: врагу — вспышка попадания (позицию уже ведёт возврат).
						_apply_hit_impact(attacker, counter_damage, true, false)
						_casino_after_player_attack(defender, attacker, counter_damage)
						if not _counter_targets_round.has(defender):
							_counter_targets_round[defender] = []
						if not (_counter_targets_round[defender] as Array).has(attacker):
							(_counter_targets_round[defender] as Array).append(attacker)

				defender.update_stats()
				attacker.update_stats()
				# Multi-defense death is resolved only after every participant has finished
				# its scheduled animation, so one exhausted zone cannot cancel later turns.

				if defender == attacker.grudge_stunner:
						attacker.is_enraged = false
						attacker.grudge_stunner = null
						attacker.update_stats()
						attacker.set_status("", Color.WHITE)

func _animate_multi_defense_group_contact(participant: Dictionary, _contact_index: int, hit_multiplier: int, apply_damage: bool, lunge_duration: float, return_duration: float) -> void:
				if not _is_multi_defense_group_participant_active(participant):
						return
				var attacker: Card = participant.get("enemy_card") as Card
				var defender: Card = participant.get("defender") as Card
				var zone: String = str(participant.get("zone", ""))
				var enemy_idx: int = int(participant.get("enemy_idx", -1))
				var home_parent: Node = attacker.get_parent()
				var home_global: Vector2 = attacker.global_position
				var home_local: Vector2 = attacker.position
				var home_top_level: bool = attacker.top_level
				var home_z_relative: bool = attacker.z_as_relative
				var home_z_index: int = attacker.z_index
				var home_rotation: float = attacker.rotation
				var home_scale: Vector2 = attacker.scale
				var home_pivot: Vector2 = attacker.pivot_offset

				if not bool(participant.get("attack_sfx_played", false)):
						attacker.play_card_sfx("attack", "attack")
						participant["attack_sfx_played"] = true

				attacker.top_level = true
				attacker.z_as_relative = false
				attacker.global_position = home_global
				# v166: активный выпад — z 300: АТАКУЮЩИЙ проходит ПОВЕРХ всех карт, включая
				# подставленных рядом врагов (210+); между контактами остаётся z 200 (v141).
				attacker.z_index = 300
				# Align the visible attack-number badge directly with the selected defense
				# badge. Using global rect centers avoids parent/slot transform mismatches
				# and makes the attacking card visibly travel onto the correct defense.
				var source_anchor_world: Vector2 = attacker.atk_label.get_global_rect().get_center() if is_instance_valid(attacker.atk_label) else attacker.get_global_rect().get_center()
				var target_label: Label = null
				match zone:
						"top": target_label = defender.def_top_lbl
						"front": target_label = defender.def_front_lbl
						"back": target_label = defender.def_back_lbl
				var target_anchor_world: Vector2 = target_label.get_global_rect().get_center() if is_instance_valid(target_label) else _card_stat_center(defender, zone)
				var impact_position: Vector2 = attacker.global_position + target_anchor_world - source_anchor_world
				# v69: фото защиты — на КАРТЕ ИГРОКА (защитника), не на враге: зоны
				# контакта ищутся в ЕЁ папке, и горизонтально поворачивается ЕЁ карта.
				# Фото ПОСЛЕ расчёта якорей выпада — враг целится по доповоротной
				# геометрии защитника; поворот защитника начинается вместе с подлётом.
				var group_photo_context := {}
				var defender_damage_center: Vector2 = target_anchor_world
				if is_instance_valid(defender) and not defender.is_enemy_card:
					# v69: фото защиты — на КАРТЕ ИГРОКА (защитника), не на враге.
					group_photo_context = _apply_attack_photo(defender, [zone])
				# v122: точка контакта — по АКТУАЛЬНОЙ (повёрнутой) позиции защиты:
				# фото могло положить защитника на бок, и выпад в доповоротную точку
				# заводил атакующего внутрь лежащей карты.
				if not group_photo_context.is_empty() and is_instance_valid(defender):
					target_anchor_world = _card_stat_center(defender, zone)
					impact_position = attacker.global_position + target_anchor_world - source_anchor_world
					defender_damage_center = target_anchor_world

				var lunge: Tween = _anim_tween()
				lunge.tween_property(attacker, "global_position", impact_position, lunge_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
				await lunge.finished

				if is_instance_valid(defender):
						defender.play_card_sfx("hit", "hit")
						if apply_damage:
							_apply_multi_defense_group_damage(attacker, defender, zone, hit_multiplier, defender_damage_center)

				# The first visual contact retreats to the original slot before yielding
				# to the next defender. The second contact completes the same timing budget.
				if is_instance_valid(attacker) and attacker.is_on_board and enemy_idx >= 0 and enemy_idx < enemy_slots.size() and enemy_slots[enemy_idx].current_card == attacker:
						var return_tween: Tween = _anim_tween()
						return_tween.tween_property(attacker, "global_position", home_global, return_duration).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
						_restore_attack_photo_texture(group_photo_context)

						await return_tween.finished
						# v69/v71: защитник гарантированно выпрямляется в конце контакта
						# (погибшая не выпрямляется — полёт смерти повернёт её сам), и подмена
						# гарантированно снимается.
						_restore_attack_photo_texture(group_photo_context)
						# v141: между контактами группы мультизащиты враг остаётся ПОВЕРХ карт
						# игрока (z 200): раньше z сбрасывался в «домашний» — враг проваливался ПОД
						# соседние карты игрока, пока стоял рядом с защитницей (отзыв №5).
						if attacker.is_on_board and attacker.get_parent() == home_parent:
							attacker.top_level = home_top_level
							attacker.z_as_relative = home_z_relative
							attacker.z_index = maxi(home_z_index, 200)
							attacker.pivot_offset = home_pivot
							attacker.scale = home_scale
							attacker.rotation = home_rotation
							if home_top_level:
								attacker.global_position = home_global
							else:
								attacker.position = home_local
						# Do not remove a zero-HP attacker here: it must finish all scheduled
						# contacts in the multi-defense queue before dying at group end.

func _perform_multi_defense_attack_group(group: Dictionary) -> void:
				var participants: Array = group.get("participants", [])
				if participants.size() < 2:
						return
				var defender: Card = participants[0].get("defender") as Card
				if not is_instance_valid(defender):
						return
				if not _deferred_multi_defense_death_cards.has(defender):
						_deferred_multi_defense_death_cards.append(defender)
				# v166: атакуемая карта мультизащиты — ПОВЕРХ остальных карт стола на время
				# всей группы ударов (раньше её повёрнутую картинку перекрывали соседи).
				var defender_prev_z := defender.z_index
				defender.z_index = 150

				# Bring every enemy to its own side of the protected card and keep it there
				# throughout the round-robin sequence. Each actual strike returns to this
				# staged position, not to the original enemy row.
				await _stage_multi_defense_attackers(defender, participants)

				var priority_participants: Array[Dictionary] = []
				var regular_participants: Array[Dictionary] = []
				var max_events: int = 0
				for participant_variant in participants:
						var participant: Dictionary = participant_variant
						var enemy_card: Card = participant.get("enemy_card") as Card
						if not is_instance_valid(enemy_card):
							continue
						var hits: int = maxi(1, int(participant.get("hits", 1)))
						var attack_length: float = enemy_card.get_card_sfx_length("attack", "attack")
						# Multi-defense is paced faster than a standard isolated attack. Keep
						# the same two-contact / multi-hit order, but shorten each participant's
						# animation window by roughly 22 percent.
						var time_per_hit: float = _scaled_attack_animation_time(maxf(attack_length / float(hits), 0.125))
						var event_count: int = hits if hits > 1 else 2
						participant["hits"] = hits
						participant["time_per_hit"] = time_per_hit
						participant["event_count"] = event_count
						participant["normal_budget"] = maxf(time_per_hit, _scaled_attack_animation_time(0.95)) if hits <= 1 else 0.0
						participant["attack_sfx_played"] = false
						if hits > 1:
							# Multi-attack has priority only for the opening turn. It still yields
							# immediately after each individual hit like every other participant.
							priority_participants.append(participant)
						else:
							regular_participants.append(participant)
						max_events = maxi(max_events, event_count)

				var attack_order: Array[Dictionary] = []
				attack_order.append_array(priority_participants)
				attack_order.append_array(regular_participants)

				# One visual hit per participant per cycle: multi-attack cards lead the first
				# cycle, then everyone takes turns in zone order. The following cycle repeats
				# that same order until each participant has used all scheduled contacts.
				for event_index in range(max_events):
						for participant in attack_order:
							if event_index >= int(participant.get("event_count", 0)):
								continue
							if not _is_multi_defense_group_participant_active(participant):
								continue
							var hits: int = int(participant.get("hits", 1))
							var apply_damage: bool = hits > 1 or event_index > 0
							var hit_multiplier: int = event_index + 1 if hits > 1 else 1
							var lunge_duration: float = 0.0
							var return_duration: float = 0.0
							if hits > 1:
								var time_per_hit: float = float(participant.get("time_per_hit", 0.2))
								lunge_duration = maxf(time_per_hit * 0.68, _scaled_attack_animation_time(0.12))
								return_duration = maxf(time_per_hit - lunge_duration, _scaled_attack_animation_time(0.04))
							else:
								var normal_budget: float = float(participant.get("normal_budget", _scaled_attack_animation_time(1.25)))
								lunge_duration = normal_budget * 0.38
								if event_index == 0:
									return_duration = normal_budget * 0.10
								else:
									return_duration = maxf(normal_budget - lunge_duration * 2.0 - normal_budget * 0.10, _scaled_attack_animation_time(0.04))
							await _animate_multi_defense_group_contact(participant, event_index, hit_multiplier, apply_damage, lunge_duration, return_duration)

				# Restore the attackers after every scheduled contact. Then remove defeated
				# enemies so their links are converted into dirty defenses before the final
				# multi-defense death check. The defender must not be judged before this
				# cleanup: a last remaining link may become invalid only when its attacker
				# actually leaves the enemy slot.
				await _restore_multi_defense_attackers(participants)
				# v166: группа закончилась — возврат z защитницы.
				if is_instance_valid(defender):
					defender.z_index = defender_prev_z

				for participant_variant in participants:
						var participant: Dictionary = participant_variant
						var attacker: Card = participant.get("enemy_card") as Card
						var enemy_idx: int = int(participant.get("enemy_idx", -1))
						if not is_instance_valid(attacker) or enemy_idx < 0 or enemy_idx >= enemy_slots.size():
							continue
						if attacker.is_on_board and enemy_slots[enemy_idx].current_card == attacker and attacker.current_defense <= 0:
							var enemy_slot: Slot = attacker.get_parent() as Slot
							if is_instance_valid(enemy_slot):
								if is_instance_valid(defender):
									defender.gain_action_experience("enemy_killed")
								_kill_enemy_card(attacker, enemy_slot, null, defender)   # v181: убийца — защитница группы

				# Release deferred death only after every attacker has completed and been
				# removed if defeated. Now the check sees the final defense/link state.
				_deferred_multi_defense_death_cards.erase(defender)
				if is_instance_valid(defender) and defender.is_on_board and (_is_multi_defense_card_exhausted(defender) or _is_card_dead(defender)):
						var defender_slot: Slot = null
						for player_slot in player_slots:
							if is_instance_valid(player_slot) and player_slot.current_card == defender:
								defender_slot = player_slot
								break
						if is_instance_valid(defender_slot):
							_kill_player_card(defender, defender_slot)


func _phase_enemy_attacks() -> void:
				var multi_def_groups: Array[Dictionary] = _collect_multi_defense_attack_groups()
				var multi_def_groups_by_leader: Dictionary = {}
				var grouped_enemy_indices: Dictionary = {}
				for multi_def_group in multi_def_groups:
						var leader_index: int = int(multi_def_group.get("leader", -1))
						if leader_index >= 0:
							multi_def_groups_by_leader[leader_index] = multi_def_group
						for member_index_variant in multi_def_group.get("members", []):
							grouped_enemy_indices[int(member_index_variant)] = true

				for e_idx in range(9):
						if multi_def_groups_by_leader.has(e_idx):
							# v109: СТАН действует и на группу мультизащиты: лидер оглушён —
							# группа пропускает атаку, стан спадает (как у обычных врагов).
							var stun_leader: Card = enemy_slots[e_idx].current_card
							if stun_leader != null and stun_leader.stun_turns > 0:
								stun_leader.stun_turns -= 1
								continue
							await _perform_multi_defense_attack_group(multi_def_groups_by_leader[e_idx])
						if grouped_enemy_indices.has(e_idx):
							continue
						var e_card = enemy_slots[e_idx].current_card
						if not e_card or e_card.current_attack <= 0: continue

						if e_card.stun_turns > 0:
							e_card.stun_turns -= 1
							continue

						if e_card.is_enraged:
							var stunner = e_card.grudge_stunner
							if stunner != null and is_instance_valid(stunner) and (stunner.current_top > 0 or stunner.current_front > 0 or stunner.current_back > 0):
								await _enraged_attack(e_card, stunner)
								continue

						var blockers: Array[Card] = _get_blockers_for(e_idx)
						if blockers.is_empty(): continue

						var hits := _trait_max_attacks(e_card.data)
						# If a BLOCK_2/BLOCK_3 defender has linked two or more zones to this
						# same attacker, it absorbs the entire multi-attack. The attack cannot
						# be split across other player cards or targets.
						var focused_defender: Card = null
						for candidate in blockers:
							if _is_multi_def_active_for_target(candidate, e_idx):
								focused_defender = candidate
								break
						if focused_defender != null:
							blockers.clear()
							blockers.append(focused_defender)

						var distribution: Array[Card] = []
						for b in blockers:
							distribution.append(b)
						for i in range(maxi(0, hits - blockers.size())):
							distribution.append(blockers.pick_random())
						if distribution.is_empty():
							continue
						distribution.shuffle()

						var attack_len = e_card.get_card_sfx_length("attack", "attack")
						var time_per_hit = _scaled_attack_animation_time(maxf(attack_len / distribution.size(), 0.2), 0.08)

						# When one enemy performs a multi-attack against several player cards,
						# arrange those defenders along an arc around the attacker. The nearest
						# defender remains fixed; the side defenders move only on the Y axis.
						var multi_attack_arc_contexts: Array[Dictionary] = []
						if hits > 1:
							var arc_targets: Array[Card] = []
							for distribution_target in distribution:
								var arc_card: Card = distribution_target as Card
								if is_instance_valid(arc_card) and arc_card.is_on_board and not arc_targets.has(arc_card):
									arc_targets.append(arc_card)
							if arc_targets.size() > 1:
								multi_attack_arc_contexts = await _stage_multi_attack_defenders_arc(e_card, arc_targets)

						var hits_per_target = {}
						var hits_per_zone = {}   # v158: «РАСПРЕДЕЛЕНИЕ» — счёт ударов ПО ЗОНЕ
						var raised_multi_context: Dictionary = {}
						# A trap can replace at most one hit in this enemy's entire multi-attack.
						# v118: КАРТИНКА АТАКИ ЖИВЁТ ДО КОНЦА АТАКИ (отзыв): при многоударной атаке
						# (тройная и т.д.) «экран» горизонтальной картинки и лежачее положение
						# защитника СОХРАНЯЮТСЯ между последовательными ударами ПО ТОЙ ЖЕ КАРТЕ —
						# раньше каждый удар заново подменял обложку и перекладывал карту на бок.
						var kept_photo_context: Dictionary = {}
						var kept_photo_card: Card = null
						var booby_trap_attempted := false
						for distribution_index in range(distribution.size()):
							var target_p: Card = distribution[distribution_index] as Card
							# A card travelling to the discard pile is still a valid Node and can
							# still be alive according to its cleared connection list. Validate its
							# board slot as well, otherwise later scheduled hits are spent on a corpse.
							# v118: удар уходит к ДРУГОЙ карте — горизонтальный показ предыдущей
							# защитницы гасим (поворот обратно + кроссфейд обложки) перед новым подлётом.
							if kept_photo_card != null:
								if not is_instance_valid(kept_photo_card) or kept_photo_card != target_p:
									_drop_kept_defense_photo(kept_photo_context)
									kept_photo_context = {}
									kept_photo_card = null
							var target_is_current_blocker := false
							if is_instance_valid(target_p):
								var target_slot := target_p.get_parent() as Slot
								target_is_current_blocker = (
									target_p.is_on_board
									and is_instance_valid(target_slot)
									and target_slot.current_card == target_p
									and target_p.connections.values().has(e_idx)
									and not _is_card_dead(target_p)
								)
							if not target_is_current_blocker:
								# If a defender died before all scheduled hits landed, assign each
								# remaining hit to another still-connected living defender.
								var remaining_blockers: Array[Card] = []
								for candidate in _get_blockers_for(e_idx):
									if not is_instance_valid(candidate) or not candidate.is_on_board:
										continue
									if _is_card_dead(candidate):
										continue
									remaining_blockers.append(candidate)
								if remaining_blockers.is_empty():
									# No legal target remains. Consume the remaining scheduled hit
									# slots without trying to damage a removed card.
									continue
								target_p = remaining_blockers.pick_random()
							if not hits_per_target.has(target_p): hits_per_target[target_p] = 0
							hits_per_target[target_p] += 1
							var total_hit: int = hits_per_target[target_p]

							var active_zones: Array[String] = []
							if target_p.connections.has("front") and int(target_p.connections["front"]) == e_idx and target_p.current_front > 0:
								active_zones.append("front")
							if target_p.connections.has("top") and int(target_p.connections["top"]) == e_idx and target_p.current_top > 0:
								active_zones.append("top")
							if target_p.connections.has("back") and int(target_p.connections["back"]) == e_idx and target_p.current_back > 0:
								active_zones.append("back")
							var planned_zone := active_zones[(total_hit - 1) % active_zones.size()] if not active_zones.is_empty() else ""
							# v158: перк танка «РАСПРЕДЕЛЕНИЕ» — множитель мультиатаки копится ПО ЗОНЕ:
							# удар в ДРУГУЮ защиту той же карты НЕ усиливается (защиты разные, хоть
							# и на одной карте); перенос ещё одной защиты даёт СВЯЗЬ в неё (multi_link).
							var mult: int = total_hit
							if not active_zones.is_empty() and _casino_card_perk(target_p, "multi_spread"):
								if not hits_per_zone.has(target_p):
									hits_per_zone[target_p] = {}
								var zone_counts: Dictionary = hits_per_zone[target_p]
								mult = int(zone_counts.get(planned_zone, 0)) + 1
								zone_counts[planned_zone] = mult
								hits_per_zone[target_p] = zone_counts
							# v141: ЖУРНАЛ УРОНА — «тихий» удар без доступных зон тоже описан.
							if active_zones.is_empty() and is_instance_valid(target_p) and not _is_card_dead(target_p):
								_append_battle_journal_entry(LocX.t("casino_journal_zone_empty"), "info")
							var raised_defense_hit := planned_zone == "front" and _has_raised_defense_connection(target_p, e_idx)
							# v182: в стане ловушки не срабатывают. v191: бросок ловушки — единое правило боя и прогноза
							# (BattleRules.trap_roll): одна попытка на мультиатаку врага; прогноз зовёт его же с deterministic=true.
							var trap_state: Dictionary = BattleRulesScript.trap_roll(_rules_card_state(target_p), not planned_zone.is_empty(), booby_trap_attempted, _combat_balance(), false)
							booby_trap_attempted = bool(trap_state["attempted"])
							var booby_trap_hit := bool(trap_state["hit"])
							var booby_avoids_damage := bool(trap_state["avoids"])
							var booby_counter_triggers := bool(trap_state["counter"])
							# v32: скрытые параметры (PETITE и др.) без боевых эффектов.
							if booby_trap_hit:
								await _play_booby_trap_animation(target_p, e_card)

							# v118: удар уходит в контратаку поднятой защиты или в ловушку — хранёный
							# показ предыдущего удара гасим: эти ветки ставят СВОЮ картинку и сами
							# управляют поворотом карты.
							if (booby_trap_hit or raised_defense_hit) and kept_photo_card == target_p and not kept_photo_context.is_empty():
								_drop_kept_defense_photo(kept_photo_context)
								kept_photo_context = {}
								kept_photo_card = null

							# Keep the exact slot transform so the attacking card can never remain
							# suspended over the defender after a cancelled/shortened animation.
							# v131: защищающаяся карта — ПОВЕРХ остальных карт стола на время атаки.
							if is_instance_valid(target_p):
								target_p.z_index = 150
							var attack_home_parent: Node = e_card.get_parent()
							var attack_home_global: Vector2 = e_card.global_position
							var attack_home_local: Vector2 = e_card.position
							var attack_home_top_level: bool = e_card.top_level
							var attack_home_z_relative: bool = e_card.z_as_relative
							var attack_home_z_index: int = e_card.z_index
							var attack_home_rotation: float = e_card.rotation
							var attack_home_scale: Vector2 = e_card.scale
							var attack_home_pivot: Vector2 = e_card.pivot_offset
							var original_pos: Vector2 = attack_home_global
							e_card.top_level = true
							e_card.z_as_relative = false
							e_card.global_position = original_pos
							e_card.z_index = 500 if hits > 1 else 200
							# Набор зон: у мультиудара — все зоны атаки (комбинированная папка),
							# у одиночного — атакуемая зона (верхняя/передняя/задняя).
							var attack_photo_zones: Array = ([] if planned_zone == "" else [planned_zone])
							if hits > 1 and active_zones.size() > 1:
								attack_photo_zones = active_zones.duplicate()
							# v69: КАРТИНКА ЗАЩИТЫ — НА КАРТЕ ИГРОКА, а не на карте противника.
							# Раньше фото ставилось на АТАКУЮЩЕГО (врага) и искалось в ЕГО пустых
							# папках — картинки игрока «не переключались». Теперь фото защищающейся
							# КАРТЫ ИГРОКА (зоны front/top/back из ЕЁ папки) показывается на НЕЙ, и
							# горизонтально поворачивается ТОЖЕ ОНА. Карта противника больше не
							# подменяется. Фото — ПОСЛЕ расчёта якорей выпада: враг целится по
							# доповоротной геометрии защитника, поворот защитника начинается вместе
							# с подлётом. У ловушки своя подмена внутри _play_booby_trap_animation,
							# на поднятой защите — подмена в контратаке, поэтому в этих ветках фото
							# здесь не ставится (иначе обложка не вернётся — выпад пропущен).
							var attack_photo_context := {}
							var source_attack_anchor_world: Vector2 = e_card.atk_label.get_global_rect().get_center() if is_instance_valid(e_card.atk_label) else e_card.get_global_rect().get_center()
							var target_defense_anchor_world: Vector2 = _card_stat_center(target_p, planned_zone) if planned_zone != "" else target_p.get_global_rect().get_center()
							var attack_target_position: Vector2 = e_card.global_position + target_defense_anchor_world - source_attack_anchor_world
							var defense_photo_center: Vector2 = target_defense_anchor_world
							if not booby_trap_hit and not raised_defense_hit and is_instance_valid(target_p) and not target_p.is_enemy_card:
								var photo_reused := false
								# v118: повторный удар ПО ТОЙ ЖЕ карте — картинка и лежачее положение
								# остаются с прошлого удара (до конца атаки), обложка не подменяется.
								if kept_photo_card == target_p and not kept_photo_context.is_empty():
									attack_photo_context = kept_photo_context
									photo_reused = true
								if not photo_reused:
									# v118/v119: картинка подменяется ОДИН раз на всю серию ударов по этой карте.
									attack_photo_context = _apply_attack_photo(target_p, attack_photo_zones)
									if not attack_photo_context.is_empty():
										kept_photo_context = attack_photo_context
										kept_photo_card = target_p
							# v122: точка выпада и цифра урона — по АКТУАЛЬНОЙ (повёрнутой)
							# позиции защиты. Фото могло положить защитника на бок: значки
							# защит съехали, и выпад в ДОПОВОРОТНУЮ точку заводил атакующего
							# внутрь лежащей карты (визуальное «наезжание» и «съезд вправо»).
							if not attack_photo_context.is_empty() and planned_zone != "":
								target_defense_anchor_world = _card_stat_center(target_p, planned_zone)
								attack_target_position = e_card.global_position + target_defense_anchor_world - source_attack_anchor_world
								defense_photo_center = target_defense_anchor_world

							var standard_attack_visual_duration := 0.07
							var standard_attack_return_duration := -1.0
							var standard_attack_return_tween: Tween = null
							if not raised_defense_hit and not booby_trap_hit:
								e_card.play_card_sfx("attack", "attack")
								# v61: атакующая карта сначала СТАНОВИТСЯ РЯДОМ с атакуемой защитой,
								# затем влетает СВОЕЙ АТАКОЙ в атакуемую защиту.
								var attack_stage_position := original_pos if planned_zone == "" else _get_multi_defense_stage_position(target_p, e_card, planned_zone)
								if hits <= 1:
									# Distribute both visible contacts over the full hit slot instead
									# of playing them at once and leaving one long idle return.
									var normal_attack_budget := maxf(time_per_hit, _scaled_attack_animation_time(1.25))
									# v61: подход к защите поделён: подлёт К защите, потом два выпада.
									var stage_duration := normal_attack_budget * 0.30
									var first_lunge_duration := normal_attack_budget * 0.25
									var recoil_duration := normal_attack_budget * 0.10
									var second_lunge_duration := normal_attack_budget * 0.25
									standard_attack_visual_duration = stage_duration + first_lunge_duration + recoil_duration + second_lunge_duration
									standard_attack_return_duration = normal_attack_budget - standard_attack_visual_duration
									var stage_tween := _anim_tween()
									stage_tween.tween_property(e_card, "global_position", attack_stage_position, stage_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
									await stage_tween.finished
									var first_lunge := _anim_tween()
									first_lunge.tween_property(e_card, "global_position", attack_target_position, first_lunge_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
									await first_lunge.finished
									target_p.play_card_sfx("hit", "hit")
									var recoil := _anim_tween()
									recoil.tween_property(e_card, "global_position", attack_stage_position, recoil_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
									await recoil.finished
									var second_lunge := _anim_tween()
									second_lunge.tween_property(e_card, "global_position", attack_target_position, second_lunge_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
									await second_lunge.finished
									target_p.play_card_sfx("hit", "hit")
								else:
									# A multi-hit strike now uses most of its time slot for a visible,
									# smooth approach. The return is deliberately shorter so the card
									# does not hang over the defender between consecutive hits.
									standard_attack_visual_duration = maxf(time_per_hit * 0.68, _scaled_attack_animation_time(0.12))
									standard_attack_return_duration = maxf(time_per_hit - standard_attack_visual_duration, _scaled_attack_animation_time(0.04))
									# v61: мультиудар — сначала рядом с защитой, потом выпад в атаку.
									var multi_stage_duration := standard_attack_visual_duration * 0.55
									var multi_lunge_duration := standard_attack_visual_duration * 0.45
									var multi_stage_tween := _anim_tween()
									multi_stage_tween.tween_property(e_card, "global_position", attack_stage_position, multi_stage_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
									await multi_stage_tween.finished
									var ti := _anim_tween()
									ti.tween_property(e_card, "global_position", attack_target_position, multi_lunge_duration).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
									await ti.finished
									target_p.play_card_sfx("hit", "hit")

								# v71: обложка НЕ возвращается сразу. Для горизонтального поворота
								# хореография возврата (поворот обратно + кроссфейд обложки) запускается
								# ПОСЛЕ нанесения урона — см. блок «if not raised_multi_hit» ниже.
								# Retreat starts immediately after impact and runs while damage,
								# counterattack and death bookkeeping are processed.
								var return_time := standard_attack_return_duration
								if return_time <= 0.0:
									return_time = _scaled_attack_animation_time(0.045, 0.02)
								standard_attack_return_duration = return_time
								standard_attack_return_tween = _anim_tween()
								standard_attack_return_tween.tween_property(e_card, "global_position", original_pos, return_time).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

							var enemy_dmg := 0
							var damage_calculation: Dictionary = {}
							var dmg_pos := Vector2.ZERO
							var used_zone := ""
							if not active_zones.is_empty():
								used_zone = planned_zone
								# v114: КАМЕННАЯ КОЖА (dmg_cut). v191: урон врага по зоне — единое правило боя и прогноза
								# (BattleRules.enemy_hit_steps): множитель мультиудара, «каменная кожа», кусты, «Монстр»,
								# множитель зоны (водяной щит — как верхняя), месть за стан. Шаги и их порядок — прежние.
								var water_shield_hit := (used_zone == "front" and target_p.is_water_shield_front) or (used_zone == "back" and target_p.is_water_shield_back)
								var hit_steps: Dictionary = BattleRulesScript.enemy_hit_steps(_rules_card_state(e_card), _rules_card_state(target_p), used_zone, water_shield_hit, mult, false, _combat_balance())
								damage_calculation = BattleRulesScript.calculate_damage(float(hit_steps["base"]), hit_steps["steps"])
								enemy_dmg = int(damage_calculation["amount"])
								if booby_avoids_damage:
									enemy_dmg = 0
								else:
									if enemy_dmg > 0 and _casino_shield_absorb(target_p, used_zone):
										# v94: ЩИТ ЗАБЕГА — удар по карте поглощается целиком (раз за бой).
										enemy_dmg = 0
										_append_battle_journal_entry(LocX.t("casino_journal_absorbed"), "info")
									else:
										if used_zone == "front":
											target_p.current_front -= enemy_dmg
										elif used_zone == "top":
											target_p.current_top -= enemy_dmg
										elif used_zone == "back":
											target_p.current_back -= enemy_dmg
									if used_zone != "top":
										_consume_water_shield(target_p, used_zone)
								dmg_pos = _card_stat_center(target_p, used_zone)

							var raised_multi_hit := raised_defense_hit and _trait_max_attacks(e_card.data) > 1
							if enemy_dmg > 0 and used_zone != "":
								target_p.gain_action_experience("player_damaged")
								if not raised_multi_hit:
									# v69: цифра урона — по доповоротной позиции значка защиты (защитник
									# сейчас повёрнут, его значки смещены).
									if not attack_photo_context.is_empty():
										dmg_pos = defense_photo_center
									_spawn_dmg_text(dmg_pos, enemy_dmg)
								_record_damage_event(e_card, target_p, used_zone, LocX.t("attack"), damage_calculation, enemy_dmg)
								# v90: затяжной эффект от пропущенного удара (ушиб/стук).
								_apply_enemy_bruise(target_p, used_zone, enemy_dmg)
								# v110: реакция карты на удар — дрожь/вспышка по силе урона
								# (в сценах ответной защиты и ловушки — своя хореография).
								if not raised_defense_hit and not booby_trap_hit:
										_apply_hit_impact(target_p, enemy_dmg)
							target_p.is_overhealed = false

							var killing_zone := ""
							var killing_card: Card = null
							# v191: контратака — единое правило боя и прогноза (BattleRules.counter_steps): крит и усиление
							# контратаки, «ЗАРЯД», «ВЕРЗИЛА», общий множитель, множитель связи, множитель стана (метки убийства).
							var counter_steps: Dictionary = BattleRulesScript.counter_steps(_rules_card_state(target_p), target_p.current_attack, e_card.current_defense, _combat_balance(), false)
							if bool(counter_steps["crit"]) and is_instance_valid(log_lbl):
								log_lbl.text = LocX.t("casino_crit_log")
							var counter_calculation: Dictionary = BattleRulesScript.calculate_damage(float(counter_steps["base"]), counter_steps["steps"])
							var counter := int(counter_calculation["amount"])
							_kill_bonus_note_suppressed_counter(target_p)   # v181
							# v141: перки дамагера «ФОКУС»/«ВЕЕР» — бонус по целям контратак раунда (BattleRules.counter_target_bonus).
							counter += _casino_counter_target_bonus(target_p, e_card)
							if booby_trap_hit and not booby_counter_triggers:
								counter = 0
							var raised_counter := raised_defense_hit and used_zone == "front" and counter > 0
							if raised_counter:
								# v191: дополнительный урон поднятой защиты — единое правило боя и прогноза (BattleRules.raised_counter_steps).
								var extra_steps: Dictionary = BattleRulesScript.raised_counter_steps(counter, _combat_balance())
								var extra_calculation := BattleRulesScript.calculate_damage(float(extra_steps["base"]), extra_steps["steps"])
								var extra_counter := int(extra_calculation["amount"])
								if raised_multi_hit:
									await _perform_raised_defense_multi_counter(target_p, e_card, counter, extra_counter, counter_calculation, extra_calculation, enemy_dmg, dmg_pos, mult, hits, raised_multi_context)
								else:
									await _perform_raised_defense_counter(target_p, e_card, counter, extra_counter, counter_calculation, extra_calculation)
								# v116: ЗАРЯД израсходован + СПЛЭШ по остальным врагам.
								_casino_after_player_attack(target_p, e_card, counter)
								target_p.gain_action_experience("counter_attack")
								target_p.gain_action_experience("enemy_damaged")
								if is_instance_valid(e_card) and e_card.current_defense <= 0:
									killing_zone = "front"
									killing_card = target_p
							elif counter > 0:
								# v141: ДВОЙНАЯ/ТРОЙНАЯ АТАКА игрока (перки дамагера «Шквал»/танка
								# «Залп»): контратака бьёт столько раз, сколько атак у карты.
								var player_hit_count := maxi(1, _trait_max_attacks(target_p.data))
								for player_hit_index in range(player_hit_count):
									if not is_instance_valid(e_card) or e_card.current_defense <= 0:
										break
									e_card.current_defense -= counter
									target_p.gain_action_experience("counter_attack")
									target_p.gain_action_experience("enemy_damaged")
									_spawn_dmg_text(_card_stat_center(e_card, "hp"), counter)
									_record_damage_event(target_p, e_card, "hp", LocX.t("counterattack"), counter_calculation, counter)
									# v110: врагу — вспышка попадания (позицию уже ведёт возврат).
									_apply_hit_impact(e_card, counter, true, false)
									# v116: ЗАРЯД израсходован + СПЛЭШ по остальным врагам.
									_casino_after_player_attack(target_p, e_card, counter)
									if not _counter_targets_round.has(target_p):
										_counter_targets_round[target_p] = []
									if not (_counter_targets_round[target_p] as Array).has(e_card):
										(_counter_targets_round[target_p] as Array).append(e_card)
									if e_card.current_defense <= 0:
										killing_zone = used_zone
										killing_card = target_p
										break

							target_p.update_stats(); e_card.update_stats()

							# v39: карта с обнулённой защитой НЕ умирает прямо во время удара —
							# смерть откладывается до конца анимации атаки по этой карте.
							# Мультизащитная группа сама управляет смертью своей карты,
							# поэтому отложенная смерть для неё не назначается.
							var deferred_death_slot: Slot = null
							if _is_card_dead(target_p) and not _is_multi_defense_death_deferred(target_p):
								deferred_death_slot = target_p.get_parent() as Slot
							# v187: мультизащита — зона на нуле, но карта жива, пока активна другая её связь с ТЕМ ЖЕ врагом: подсказка (раз за фазу).
							elif is_instance_valid(target_p) and target_p.is_on_board and used_zone != "" and target_p.connections.has(used_zone) and int(target_p.get("current_" + used_zone)) <= 0 and not _is_multi_defense_death_deferred(target_p):
								_note_zero_zone_holds(target_p, used_zone)

							if target_p == e_card.grudge_stunner:
								e_card.is_enraged = false
								e_card.grudge_stunner = null
								e_card.update_stats()
								e_card.set_status("", Color.WHITE)

							# v118: продолжается ли серия ударов ПО ТОЙ ЖЕ защитнице — тогда «экран»
							# и лежачее положение живут до конца атаки (гасятся после последнего удара).
							var keep_photo_between_hits := (
								kept_photo_card == target_p
								and not kept_photo_context.is_empty()
								and is_instance_valid(target_p)
								and not _is_card_dead(target_p)
								and distribution_index + 1 < distribution.size()
								and (distribution[distribution_index + 1] as Card) == target_p
							)
							if not raised_multi_hit:
								# v71: возврат фото/поворота защитника — ПОСЛЕ нанесения урона, когда
								# известно, выжила ли карта: поворот обратно синхронно с отходом врага,
								# кроссфейд обложки в момент возврата в вертикальное положение.
								# v117: твин обратного поворота ВОЗВРАЩАЕТСЯ и ожидается тоже — отход мог
								# закончиться во время длинной контратаки, и раньше обратный поворот не
								# играл (карта с горизонтальной анимацией защиты не вставала на место);
								# await по уже законченному твину заменён на безопасное ожидание.
								if not keep_photo_between_hits:
									_restore_attack_photo_texture(attack_photo_context)
									kept_photo_context = {}
									kept_photo_card = null
								if is_instance_valid(standard_attack_return_tween):
									await _await_tween_finished_safe(standard_attack_return_tween)
								elif e_card.global_position.distance_to(original_pos) > 1.0:
									var safety_return := _anim_tween()
									safety_return.tween_property(e_card, "global_position", original_pos, _scaled_attack_animation_time(0.045, 0.02)).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
									await safety_return.finished

							elif e_card.global_position.distance_to(original_pos) > 1.0:
								# The raised-defense multi-counter normally returns the enemy itself;
								# this short safety retreat covers interrupted counter tweens.
								var safety_return := _anim_tween()
								safety_return.tween_property(e_card, "global_position", original_pos, _scaled_attack_animation_time(0.12)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
								await safety_return.finished

							# Reapply the card's original transform explicitly. Avoid relying on a
							# hard-coded zero local position: cards can be nested under scaled slots.
							if is_instance_valid(e_card):
								# v61: обложка возвращается гарантированно (для веток поднятой
								# защиты текстура не восстанавливалась внутри их анимаций).
								if not keep_photo_between_hits:
									_restore_attack_photo_texture(attack_photo_context)
								if e_card.get_parent() != attack_home_parent and is_instance_valid(attack_home_parent):
									if e_card.get_parent() != null:
										e_card.get_parent().remove_child(e_card)
									attack_home_parent.add_child(e_card)
								e_card.top_level = attack_home_top_level
								e_card.z_as_relative = attack_home_z_relative
								e_card.z_index = attack_home_z_index
								if is_instance_valid(target_p):
									target_p.z_index = 0
								e_card.pivot_offset = attack_home_pivot
								e_card.scale = attack_home_scale
								e_card.rotation = attack_home_rotation
								if attack_home_top_level:
									e_card.global_position = attack_home_global
								else:
									e_card.position = attack_home_local

							# v39: отложенная смерть — ПОСЛЕ завершения анимации атаки:
							# карта с обнулённой защитой уходит в сброс ровно тогда,
							# когда атакующий вернулся на своё место.
							if deferred_death_slot != null and is_instance_valid(target_p) and target_p.is_on_board and not _is_multi_defense_death_deferred(target_p):
								deferred_death_slot = null
								var ds = target_p.get_parent() as Slot
								if ds:
									_kill_player_card(target_p, ds)

							if e_card.current_defense <= 0:
								var des = e_card.get_parent() as Slot
								if des:
									target_p.gain_action_experience("enemy_killed")
									_kill_enemy_card(e_card, des, null, killing_card, killing_zone)
								# v118: серия прервана смертью врага — гасим «экран» последней защитницы.
								if not kept_photo_context.is_empty():
									_drop_kept_defense_photo(kept_photo_context)
									kept_photo_context = {}
									kept_photo_card = null
								break

						# v118: серия ударов закончилась — гасим «экран» последней защитницы
						# (плавный обратный поворот + кроссфейд обложки).
						if not kept_photo_context.is_empty():
							_drop_kept_defense_photo(kept_photo_context)
							kept_photo_context = {}
							kept_photo_card = null

						if not multi_attack_arc_contexts.is_empty():
							await _restore_multi_attack_defenders_arc(multi_attack_arc_contexts)

						# If a multi-attacking enemy dies before exhausting all planned hits,
						# do not leave the player's raised-defense card suspended at position 2.
						if bool(raised_multi_context.get("initialized", false)):
							var raised_source := raised_multi_context.get("source_card") as Card
							var raised_source_context: Dictionary = raised_multi_context.get("source_context", {})
							if is_instance_valid(raised_source) and not raised_source_context.is_empty():
								var cleanup_tween := _anim_tween()
								cleanup_tween.set_parallel(true)
								cleanup_tween.tween_property(raised_source, "global_position", raised_source_context["global_position"], _scaled_attack_animation_time(0.24)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
								cleanup_tween.tween_property(raised_source, "rotation", float(raised_source_context["rotation"]), _scaled_attack_animation_time(0.24))
								await cleanup_tween.finished
								_restore_raised_defense_card(raised_source, raised_source_context)
							# v118: картинка контратаки гасится и при досрочном завершении серии.
							_restore_attack_photo_texture(raised_multi_context.get("photo", {}))
							raised_multi_context.clear()
				# Final safety pass: no board card may remain in the temporary top-level
				# attack layer after this phase. This also recovers from a tween interrupted
				# by a target dying/removing itself during a multi-hit sequence.
				for board_slot in player_slots + enemy_slots:
						if not is_instance_valid(board_slot):
							continue
						var board_card: Card = board_slot.current_card
						if not is_instance_valid(board_card) or board_card.get_parent() != board_slot:
							continue
						# v129: страховка стала БЕЗУСЛОВНОЙ: в конце фазы атаки ЛЮБАЯ карта стола
						# обязана стоять дома — сбрасываем и топ-уровень, и поворот, и ПОЗИЦИЮ
						# (смещение от дрожи больше не может «остаться» на карте).
						board_card.top_level = false
						board_card.z_as_relative = true
						board_card.z_index = 0
						board_card.rotation = 0.0
						board_card.scale = Vector2.ONE
						board_card.position = Vector2.ZERO

				# v39: СТРАХОВКА ФАЗЫ АТАКИ — карта, обнулённая во время мультизащиты,
				# обязана умереть ПОСЛЕ завершения анимаций фазы, а не остаться лежать
				# на столе с нулями. Группа мультизащиты освобождает свою карту сама
				# (deferred-список), остальные пути страхуются здесь.
				await _wait(0.2)
				for sweep_index in range(player_slots.size()):
						var sweep_card: Card = player_slots[sweep_index].current_card
						if not is_instance_valid(sweep_card) or not sweep_card.is_on_board:
							continue
						if _is_multi_defense_death_deferred(sweep_card):
							continue
						if _is_card_dead(sweep_card):
							_kill_player_card(sweep_card, player_slots[sweep_index])

func _phase_flank_attacks(flanks: Array) -> void:
				var resolved_targets: Array[Card] = []
				for connection in flanks:
						var source: Card = connection.get("source")
						var target: Card = connection.get("target")
						if not is_instance_valid(source) or not is_instance_valid(target):
							continue
						# v119: ДЕЙСТВИЕ карты (фланг) — задействованный в этот ход призыватель
						# НЕ призывает в конце хода (см. _casino_idle_summons_process).
						if not source.is_enemy_card:
							source.set_meta("casino_acted_turn", turn)

						if resolved_targets.has(target):
							continue
						resolved_targets.append(target)
						if not source.is_on_board or not (source.get_parent() is Slot):
							continue
						if not target.is_enemy_card or target.current_defense <= 0 or not (target.get_parent() is Slot):
							continue
						if source.current_top <= 0 or source.is_dirty_top:
							continue

						var context := _raise_for_animation(source)
						# v166: атакуемый враг — ПОВЕРХ остальных карт на время флангового удара.
						var flank_target_prev_z := target.z_index
						target.z_index = 190
						# v65: ТЫЛОВОЕ ЛЕЧЕНИЕ (фланговая атака) — ТЕПЕРЬ ТОЖЕ ЕСТЬ картинка:
						# сначала папка действия «flank_heal» (пусто — зона «back», совсем
						# пусто — обложка).

						var flank_photo_context := _apply_attack_photo(source, ["back"], CardDatabase.ATTACK_FOLDER_FLANK_HEAL)
						var hp_center := target.global_position + Vector2(target.size.x - 30.0, target.size.y - 30.0)
						var attack_position := hp_center - Vector2(source.size.x * 0.5, source.size.y * 0.25)

						var approach := _anim_tween()
						approach.set_parallel(true)
						approach.tween_property(source, "global_position", attack_position + Vector2(0.0, -20.0), _scaled_attack_animation_time(0.45)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
						approach.tween_property(source, "scale", Vector2(1.15, 1.15), _scaled_attack_animation_time(0.45))
						await approach.finished

						var strike := _anim_tween()
						strike.tween_property(source, "global_position", attack_position, _scaled_attack_animation_time(0.14)).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
						await strike.finished

						# Фланговая атака использует только собственный звук; звук получения удара не проигрываем.
						source.play_card_sfx("flank", "flank")
						source.gain_action_experience("flank_attack")
						var impact := _anim_tween()
						for shake_index in range(6):
							impact.tween_property(source, "global_position", attack_position + Vector2(randf_range(-5.0, 5.0), randf_range(-5.0, 5.0)), _scaled_attack_animation_time(0.06))
						await impact.finished

						# v158: «ДВОЙНОЙ ФЛАНГ» (дамагер) — урон фланга по ХП врага ×2
						# (контратака ×2 — через counter_mult в card_buffs).
						# v191: урон фланга — единое правило боя и прогноза (BattleRules.flank_steps).
						var flank_steps: Dictionary = BattleRulesScript.flank_steps(source.current_attack, _rules_card_state(source), _combat_balance())
						var damage_calculation := BattleRulesScript.calculate_damage(float(flank_steps["base"]), flank_steps["steps"])
						var damage := int(damage_calculation["amount"])
						target.current_defense = maxi(0, target.current_defense - damage)
						if damage > 0:
							source.gain_action_experience("enemy_damaged")
							_record_damage_event(source, target, "hp", LocX.t("flank_attack"), damage_calculation, damage)
						_spawn_dmg_text(_card_stat_center(target, "hp"), damage)
						target.update_stats()
						if target.current_defense <= 0:
							var enemy_slot := target.get_parent() as Slot
							if enemy_slot != null:
								source.gain_action_experience("enemy_killed")
								# Карта-инициатор фланга не получает грязную верхнюю защиту за эту смерть.
								_kill_enemy_card(target, enemy_slot, source)

						# v125: обложка и поворот возвращаются ДО обратного полёта: возврат твинит
						# global_position, и полёт с ещё повёрнутой картой (гориз. арт фланга)
						# оставлял карту игрока СМЕЩЁННОЙ после атаки.
						_restore_attack_photo_texture(flank_photo_context)
						var retreat := _anim_tween()
						retreat.set_parallel(true)
						retreat.tween_property(source, "global_position", context["pos"], _scaled_attack_animation_time(0.45)).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
						retreat.tween_property(source, "scale", Vector2.ONE, _scaled_attack_animation_time(0.45))
						await retreat.finished
						_restore_after_animation(source, context)
						# v166: фланг закончен — возврат z атакованного врага.
						if is_instance_valid(target) and target.is_on_board:
							target.z_index = flank_target_prev_z
						# v119: действие состоялось — «ожидания призыва» обновить.
						_refresh_summon_ghosts()


# ========== ПОБЕДА / ПОРАЖЕНИЕ ==========

func _play_victory_animation() -> void:
				var to_animate = []
				for s in player_slots:
						if s.current_card: to_animate.append(s.current_card)
				# v109: в анимации победы участвуют и карты, ОСТАВШИЕСЯ В РУКЕ (отзыв).
				# v141: «ОЖИДАНИЯ ПРИЗЫВА» (полупрозрачные заготовки) в победной анимации
				# НЕ участвуют — они просто исчезают (отзыв №7).
				for hand_card_value in hand.cards:
						var hand_card: Card = hand_card_value
						if hand_card == null:
								continue
						if hand_card.has_meta("casino_summon_ghost"):
								hand_card.hide()
								continue
						if not to_animate.has(hand_card):
								to_animate.append(hand_card)
				await _wait(1.0)
				AudioManager.play_sfx("win")
				var win_len = AudioManager.get_sfx_length("win")

				if to_animate.size() > 0:
						var tween = _anim_tween()
						tween.set_parallel(true)
						for c in to_animate:
							var orig = c.global_position
							c.top_level = true; c.global_position = orig; c.z_index = 200; c.remove_aura()
							tween.tween_property(c, "global_position", Vector2(randf_range(200, get_viewport_rect().size.x - 200), randf_range(100, 300)), 1.5).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
							# v20: поворот с плавным разгоном/торможением — синхронно с полётом.
							tween.tween_property(c, "rotation", randf_range(-PI/4, PI/4), 1.5).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)

				await _wait(win_len)
				_show_end_game_ui(true)

func _check_win() -> bool:
				# v167: СНАЧАЛА — СТОРОНА ИГРОКА. Если своих карт не осталось
				# (колода пуста, стол пуст, рука пуста) — это ПОРАЖЕНИЕ, ДАЖЕ если
				# враги погибли ОДНОВРЕМЕННО с последней картой игрока. Раньше победа
				# врага проверялась первой: «взаимное истребление» засчитывалось
				# победой, и игрок переходил на следующий этап забега БЕЗ КАРТ.
				var player_empty = true
				for s in player_slots:
						if s.current_card != null: player_empty = false
				if player_deck.is_empty() and player_empty and _real_hand_count() == 0:
						_battle_over = true; _show_end_game_ui(false); return true
				var enemy_empty = true
				for s in enemy_slots:
						if s.current_card != null: enemy_empty = false
				# v179: ВЫЖИВАНИЕ — колода врага бесконечна, победы «враги кончились» нет:
				# бой заканчивается только гибелью всех карт игрока.
				if not _survival_active and enemy_deck.is_empty() and enemy_empty and enemy_hand.is_empty():
						_battle_over = true; _play_victory_animation(); return true
				return false

func _finish_game_over() -> void:
				if not player_deck.is_empty(): 
						var defeated_data: CardData = player_deck.pop_back()
						# v20: эта карта тоже считается погибшей — участвует в награде.
						if defeated_data != null:
							_dead_player_card_datas.append(defeated_data)
						var dead_proxy := Card.new()
						# v57: погибшая копия отображается СВОИМ уровнем (учёт выбора по UID).
						dead_proxy.setup(defeated_data, false, false, false, Global.get_deck_card_battle_level(defeated_data))
						dead_proxy.set_dead_visual()
						_place_dead_card_immediately(dead_proxy, "player")
				await _wait(0.8)
				_show_end_game_ui(false)

func _show_end_game_ui(is_win: bool) -> void:
				if _result_screen_opened:
						return
				# v29: одноразовость модификаторов — после боя они снимаются.
				Global.consume_all_card_battle_modifiers(_used_modifier_keys)
				_result_screen_opened = true
				# v189: бой закончен — отложенные сохранения (опыт копий) пишутся сразу.
				Global.flush_pending_saves()
				# v196: бой закончен — состояние ШЛЕПКА очищается, бонус не переживает бой.
				_expire_slap_bonuses()
				# v181: выживание закончено — сохранённый забег больше не предлагать к продолжению.
				if _survival_active:
					Global.clear_survival_save()
				_result_transition_started = false
				_busy = false
				_battle_over = true
				get_tree().paused = false
				# v20: звук поражения — РОВНО один раз за бой. На прорыве базы он
				# уже прозвучал (_lose_sfx_played), здесь он играет только если бой
				# кончился поражением без прорыва.
				if not is_win and not _lose_sfx_played:
						_lose_sfx_played = true
						AudioManager.play_sfx("lose")
				if is_instance_valid(end_turn_btn):
						end_turn_btn.disabled = true

				var result_layer := CanvasLayer.new()
				result_layer.name = "BattleResultLayer"
				result_layer.layer = 1000
				result_layer.process_mode = Node.PROCESS_MODE_ALWAYS
				add_child(result_layer)

				var bg := ColorRect.new()
				bg.name = "BattleResultBackground"
				# v23: экран результата однотонный — ПОБЕДА: белый с чёрными буквами,
				# ПОРАЖЕНИЕ: чёрный с белыми буквами.
				# v24: фон почти не затеняет стол (было 0.94) — видна сама доска.
				bg.color = Color(1.0, 1.0, 1.0, 0.22) if is_win else Color(0.0, 0.0, 0.0, 0.22)
				bg.set_meta("tm_keep_color", true)
				bg.z_index = -10
				bg.mouse_filter = Control.MOUSE_FILTER_STOP
				bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				result_layer.add_child(bg)
				Global.register_ui_element(bg, "battle_result.background")

				var center := Control.new()
				center.name = "BattleResultCenter"
				center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				center.mouse_filter = Control.MOUSE_FILTER_IGNORE
				center.z_index = 10
				result_layer.add_child(center)
				Global.register_ui_element(center, "battle_result.group")

				var panel := PanelContainer.new()
				panel.name = "BattleResultPanel"
				# v23: панель ПОДОГНАНА ПО СОДЕРЖИМОМУ — PanelContainer в
				# CenterContainer растягивается ровно на текст и награды (минимум 660).
				panel.custom_minimum_size = Vector2(660, 0)
				panel.mouse_filter = Control.MOUSE_FILTER_STOP
				# Тема и новые шрифты окна результата.
				panel.theme = UiStyle.make_theme()
				# v23: ПОБЕДА — белое поле с чёрной рамкой; ПОРАЖЕНИЕ — чёрное поле
				# с белой рамкой.
				var result_frame: Color = Color(0.05, 0.05, 0.06, 1.0) if is_win else Color(0.93, 0.93, 0.95, 1.0)
				var result_interior: Color = Color(0.99, 0.99, 0.995, 0.99) if is_win else Color(0.02, 0.02, 0.03, 0.99)
				var style: StyleBox = Global.make_metallic_stylebox(result_interior, result_frame, 4, 16, 12)
				panel.add_theme_stylebox_override("panel", style)
				var result_center := CenterContainer.new()
				result_center.name = "BattleResultCenterBox"
				result_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				result_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
				center.add_child(result_center)
				result_center.add_child(panel)
				Global.register_ui_element(panel, "battle_result.panel")

				var content := VBoxContainer.new()
				content.name = "BattleResultContent"
				content.alignment = BoxContainer.ALIGNMENT_CENTER
				content.add_theme_constant_override("separation", 14)
				content.mouse_filter = Control.MOUSE_FILTER_PASS
				var result_margin := MarginContainer.new()
				result_margin.name = "BattleResultMargin"
				result_margin.add_theme_constant_override("margin_left", 24)
				result_margin.add_theme_constant_override("margin_top", 20)
				result_margin.add_theme_constant_override("margin_right", 24)
				result_margin.add_theme_constant_override("margin_bottom", 20)
				panel.add_child(result_margin)
				result_margin.add_child(content)
				Global.register_ui_element(content, "battle_result.content")

				var title := Label.new()
				title.name = "BattleResultTitle"
				# v179: ВЫЖИВАНИЕ — свой заголовок итога (бой бесконечный, «поражение» — не проигрыш).
				title.text = LocX.t("battle_win") if is_win else LocX.t("survival_result_title" if _survival_active else "battle_lose")
				title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				title.add_theme_font_size_override("font_size", 42)
				# v23: чёрный заголовок на белом экране победы, белый — на чёрном экране поражения.
				title.add_theme_color_override("font_color", Color(0.04, 0.04, 0.05) if is_win else Color(0.97, 0.97, 0.99))
				var result_heading_font: Font = UiStyle.heading_font()
				if result_heading_font != null:
						title.add_theme_font_override("font", result_heading_font)
				content.add_child(title)
				var result_title_id := "battle_result.win_title" if is_win else "battle_result.lose_title"
				Global.register_ui_element(title, result_title_id)
				# v179: ВЫЖИВАНИЕ — «Прожито ходов: N · Достигнута фаза: P».
				if _survival_active:
					var survival_stats := Label.new()
					survival_stats.name = "SurvivalResultStats"
					survival_stats.text = LocX.t("survival_result_stats_d_d") % [maxi(0, _survival_turns_survived), _survival_phase]
					survival_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					survival_stats.add_theme_font_size_override("font_size", 22)
					survival_stats.add_theme_color_override("font_color", Color(0.97, 0.97, 0.99))
					content.add_child(survival_stats)

				# --- НАГРАДЫ ЗА БОЙ (v20; фрагмент и вид — v23) -------------------
				# Поражение: 25% цены погибших карт + 25% их стоимости в материи +
				# фрагмент карты (если погибла хотя бы одна своя карта).
				# Победа: то же + 50% цены выживших (монеты и материя) + обычный пак.
	# v70: снимок миссии делается ДО выдачи наград — _grant_battle_rewards
	# снимает флаг кампании в любом исходе, а кнопкам результата он ещё нужен.
				if Global.campaign_mission is Dictionary and not (Global.campaign_mission as Dictionary).is_empty():
					_mission_battle_snapshot = (Global.campaign_mission as Dictionary).duplicate(true)
				var rewards: Dictionary = _grant_battle_rewards(is_win)
				# v84: КАЗИНО — снимок результата для экрана казино (победа/мёртвые карты).
				if Global.casino_battle_active:
						var casino_dead_ids: Array = []
						for casino_dead_data in _dead_player_card_datas:
								if casino_dead_data != null:
										casino_dead_ids.append(str(casino_dead_data.database_id))
						# v95: фишки забега, заработанные победой (экран результата показывает их;
						# Casino.gd начисляет ИМЕННО эту сумму — формула одна на оба файла).
						var casino_chips_earned := 0
						if is_win and str(Global.casino_battle_meta.get("kind", "")) == "run":
							casino_chips_earned = _casino_result_chips_earned()
# v98: ИЗНОС — сколько урона каждая ПЕРЕЖИВШАЯ карта забега получила в
# этом бою (эффективное значение зоны при выходе минус текущее). Casino.gd
# прибавляет это к run["card_wear"]: урон ПЕРЕНОСИТСЯ между раундами, а
# плитки колоды и массаж («Забота») работают с ним напрямую.
						var casino_wear_taken: Dictionary = {}
						if str(Global.casino_battle_meta.get("kind", "")) == "run":
							for wear_slot in player_slots:
								if not is_instance_valid(wear_slot) or not is_instance_valid(wear_slot.current_card):
									continue
								var wear_card: Card = wear_slot.current_card
								var wear_card_id := str(wear_card.source_data.database_id) if is_instance_valid(wear_card.source_data) else str(wear_card.data.database_id)
								if wear_card_id.is_empty():
									continue
								var wear_zones: Dictionary = {}
								for wear_zone_key in ["front", "top", "back"]:
									# v146: износ считается от базы БЕЗ КОМАНДНОГО БОНУСА (отзыв №4): текущее
									# значение защиты СОХРАНЯЕТСЯ как есть (переходит в следующий раунд),
									# срезается только сверх максимума без командного бонуса — бонус команды
									# больше не «уводит карту в 0 защиты» через износ между раундами.
									var wear_max := maxi(0, int(wear_card.data.get("def_" + str(wear_zone_key))) - maxi(0, int(wear_card.active_team_bonus_values.get("def_" + str(wear_zone_key), 0))))
									var wear_now := int(wear_card.get("current_" + str(wear_zone_key)))
									var wear_taken := maxi(0, wear_max - wear_now)
									if wear_taken > 0:
										wear_zones[wear_zone_key] = wear_taken
								if not wear_zones.is_empty():
									var prev_wear_raw: Variant = casino_wear_taken.get(wear_card_id, {})
									var prev_wear: Dictionary = prev_wear_raw if prev_wear_raw is Dictionary else {}
									for wear_zone_key in wear_zones.keys():
										prev_wear[str(wear_zone_key)] = maxi(int(prev_wear.get(str(wear_zone_key), 0)), int(wear_zones[wear_zone_key]))
									casino_wear_taken[wear_card_id] = prev_wear
						Global.casino_last_result = {
								"win": is_win,
								"kind": str(Global.casino_battle_meta.get("kind", "run")),
								"round": int(Global.casino_battle_meta.get("round", 0)),
								"bet": int(Global.casino_battle_meta.get("bet", 0)),
								"dead_ids": casino_dead_ids,
								"chips_earned": casino_chips_earned,
								"wear_taken": casino_wear_taken
						}
				content.add_child(_make_battle_rewards_block(rewards, is_win))

				var play_again := Button.new()
				play_again.name = "BattleResultPlayAgain"
	# v70: МИССИЯ — победа показывает «ПРОДОЛЖИТЬ» (возврат в кампанию),
	# поражение оставляет «ИГРАТЬ СНОВА», которая перезапускает ИМЕННО бой
	# миссии. Обычный бой — «ИГРАТЬ СНОВА» без изменений.
				var casino_result := Global.casino_battle_active
				var mission_result := _is_mission_battle() or not _mission_battle_snapshot.is_empty()
				if casino_result:
						# v84: КАЗИНО — повторной ставки нет: и победа, и поражение
						# возвращают в казино (награда ставки выдана боем).
						play_again.text = LocX.t("battle_continue") if is_win else LocX.t("casino_open")
				elif mission_result and is_win:
					play_again.text = LocX.t("battle_continue")
				else:
					play_again.text = LocX.t("battle_play_again")
				play_again.custom_minimum_size = Vector2(240, 52)
				play_again.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				play_again.mouse_filter = Control.MOUSE_FILTER_STOP
				play_again.focus_mode = Control.FOCUS_ALL
				play_again.process_mode = Node.PROCESS_MODE_ALWAYS
				play_again.z_index = 20
				_apply_metallic_button_style(play_again)
				if casino_result:
					play_again.pressed.connect(_on_result_casino_pressed)
				elif mission_result and is_win:
					play_again.pressed.connect(_on_result_continue_pressed)
				elif mission_result:
					play_again.pressed.connect(_on_result_replay_mission_pressed)
				else:
					play_again.pressed.connect(_on_result_play_again_pressed)
				content.add_child(play_again)
				Global.register_ui_element(play_again, "battle_result.play_again")

				var menu_button := Button.new()
				menu_button.name = "BattleResultMainMenu"
				menu_button.text = LocX.t("pause_menu")
				menu_button.custom_minimum_size = Vector2(240, 52)
				menu_button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				menu_button.mouse_filter = Control.MOUSE_FILTER_STOP
				menu_button.focus_mode = Control.FOCUS_ALL
				menu_button.process_mode = Node.PROCESS_MODE_ALWAYS
				menu_button.z_index = 20
				_apply_metallic_button_style(menu_button)
				menu_button.pressed.connect(_on_result_menu_pressed)
				content.add_child(menu_button)
				Global.register_ui_element(menu_button, "battle_result.menu")

				Global.register_ui_screen(result_layer, "battle_result", bg)
				call_deferred("_focus_result_button", play_again)

# --- НАГРАДЫ ЗА БОЙ (v20; фрагмент — v23) -----------------------------------------
# Поражение: за каждую погибшую карту — 25% её цены монетами + 25% её
# стоимости в материи; v23 — плюс ФРАГМЕНТ карты, но только если погибла
# хотя бы одна своя карта. Победа: то же самое за погибших + за каждую
# ВЫЖИВШУЮ карту 50% цены монетами и 50% в материи + 1 обычный пак;
# фрагмента за победу больше НЕТ. Начисляется ОДИН раз, вместе с
# открытием окна результата (окно открывается ровно один раз).

func _grant_battle_rewards(is_win: bool) -> Dictionary:
	# v92: забег — ОБЫЧНЫХ наград нет: ни валюты за выживших/погибших,
	# ни пака за победу, ни фрагмента за поражение (п. отзыва «за победы
	# не должны быть награды как за обычную битву»). Опыт карт остаётся:
	# он начисляется в бою. Награды забега — фишки/добыча в Casino.gd.
	if Global.casino_battle_active:
		return {
			"dead_count": 0,
			"dead_bbucks": 0,
			"dead_matter": 0,
			"alive_count": 0,
			"alive_bbucks": 0,
			"alive_matter": 0,
			"total_bbucks": 0,
			"total_matter": 0,
			"pack": false,
			"buck_boost": 1.0,
			"fragment_card": null,
			"fragments": 0,
			"mission_rewards": [],
		}
	# v179: ВЫЖИВАНИЕ — своя награда (B$ и материя за прожитые ходы и фазы,
	# пак за достигнутую фазу, фрагмент за погибшие карты — как при поражении).
	if _survival_active:
		return _survival_grant_rewards()
	var dead_bbucks := 0
	var dead_matter := 0
	var dead_count := 0
	for card_data in _dead_player_card_datas:
			if card_data == null:
				continue
			dead_count += 1
			dead_bbucks += roundi(float(maxi(0, card_data.price)) * 0.25)
			dead_matter += roundi(float(Global.get_card_material_cost(card_data)) * 0.25)
	var alive_bbucks := 0
	var alive_matter := 0
	var alive_count := 0
	if is_win:
			for slot in player_slots:
				if not is_instance_valid(slot) or not is_instance_valid(slot.current_card):
					continue
				var card := slot.current_card
				var data: CardData = card.source_data if card.source_data != null else card.data
				if data == null:
					continue
				alive_count += 1
				alive_bbucks += roundi(float(maxi(0, data.price)) * 0.5)
				alive_matter += roundi(float(Global.get_card_material_cost(data)) * 0.5)
	var total_bbucks := dead_bbucks + alive_bbucks
	var total_matter := dead_matter + alive_matter
	# v32: буст «ВАЛЮТА ×2» удваивает B-баксы, заработанные за этот бой.
	var buck_boost_active: bool = Global.is_battle_boost_active("buck")
	if buck_boost_active and total_bbucks > 0:
			total_bbucks *= 2
	if total_bbucks > 0:
			Global.add_player_bbucks(total_bbucks)
	if total_matter > 0:
			Global.add_player_material(total_matter)
	if is_win:
			Global.add_player_pack(0, 1)
	# v41: КАМПАНИЯ — ФИКСИРОВАННЫЕ награды миссии за победу. Миссия
	# отмечается пройденной; флаг кампании снимается в любом исходе боя.
			# v49: НАГРАДЫ МИССИИ — СПИСОК ЛЮБЫХ, НЕ ВЗАИМОИСКЛЮЧАЮЩИХ: валюта,
	# модификатор, пак, универсальный фрагмент, ФРАГМЕНТ КОНКРЕТНОЙ
	# карты и сама карта. Формат — mission.rewards (MissionData); старые
	# фиксированные поля конвертируются при загрузке.
	var mission_rewards: Array = []
	if Global.campaign_mission is Dictionary:
			var mission_dict: Dictionary = Global.campaign_mission as Dictionary
			if is_win and not mission_dict.is_empty():
				mission_rewards = _mission_rewards_list(mission_dict)
				for reward_entry in mission_rewards:
					_grant_mission_reward_entry(reward_entry)
				var completed_mission_id := str(mission_dict.get("id", ""))
				# v84: бои казино не отмечаются в прогрессе кампании.
				if not completed_mission_id.begins_with("casino_"):
						Global.mark_campaign_mission_completed(completed_mission_id)
			Global.campaign_mission = {}
	# v23: фрагмент карты выдаётся ТОЛЬКО за поражение и только если
	# погибла хотя бы одна карта игрока; начисляется один раз вместе
	# с открытием окна результата.
	var fragment_card: CardData = null
	var fragment_total := 0
	if not is_win and dead_count > 0:
			var fragment_result: Dictionary = Global.award_defeat_fragment()
			if bool(fragment_result.get("awarded", false)):
				fragment_card = fragment_result.get("card") as CardData
				fragment_total = maxi(1, int(fragment_result.get("fragments", 1)))
	return {
			"dead_count": dead_count,
			"dead_bbucks": dead_bbucks,
			"dead_matter": dead_matter,
			"alive_count": alive_count,
			"alive_bbucks": alive_bbucks,
			"alive_matter": alive_matter,
			"total_bbucks": total_bbucks,
			"total_matter": total_matter,
			"pack": is_win,
			"buck_boost": buck_boost_active,
			"fragment_card": fragment_card,
			"fragments": fragment_total,
			"mission_rewards": mission_rewards,
	}

# v179: НАГРАДА ЗА ВЫЖИВАНИЕ. B$ = за ход × прожито ходов + за фазу × (фаза − 1);
# материя — по той же формуле (свои коэффициенты); пак — за достигнутую фазу
# (обычный с 3-й, серебряный с 5-й, золотой с 7-й). Все числа — Global.SURVIVAL_BATTLE.
# v181: формула и начисление вынесены в Global.grant_survival_rewards — одна на
# экран результата, завершение «в любой момент» и пункт меню (и убрано затенение
# члена CanvasItem.material локальной переменной). Здесь — фрагмент за погибшие карты.
func _survival_grant_rewards() -> Dictionary:
				return Global.grant_survival_rewards(_survival_turns_survived, _survival_phase, _dead_player_card_datas.size())

# --- v49: НАГРАДЫ МИССИИ — СПИСОК (выдача и показ) ----------------------------
func _mission_rewards_list(mission_dict: Dictionary) -> Array:
				# Новый формат — ключ «rewards»; старые фиксированные поля v41–v47
				# конвертируются, если списка в миссии нет.
				var result: Array = []
				var saved: Variant = mission_dict.get("rewards", [])
				if saved is Array:
						for entry in (saved as Array):
							if entry is Dictionary and not (entry as Dictionary).is_empty():
								result.append(_normalize_mission_reward(entry as Dictionary))
				if result.is_empty():
						var legacy_bbucks := maxi(0, int(mission_dict.get("reward_bbucks", 0)))
						var legacy_silver := maxi(0, int(mission_dict.get("reward_silver", 0)))
						var legacy_gold := maxi(0, int(mission_dict.get("reward_gold", 0)))
						var legacy_material := maxi(0, int(mission_dict.get("reward_material", 0)))
						if legacy_bbucks > 0:
							result.append({"type": "bbucks", "count": legacy_bbucks})
						if legacy_silver > 0:
							result.append({"type": "silver", "count": legacy_silver})
						if legacy_gold > 0:
							result.append({"type": "gold", "count": legacy_gold})
						if legacy_material > 0:
							result.append({"type": "material", "count": legacy_material})
						var legacy_modifier := str(mission_dict.get("reward_modifier_kind", "")).strip_edges()
						var legacy_modifier_count := maxi(0, int(mission_dict.get("reward_modifier_count", 0)))
						if legacy_modifier != "" and legacy_modifier_count > 0:
							result.append({"type": "modifier", "kind": legacy_modifier, "count": legacy_modifier_count})
						var legacy_pack_rarity := int(mission_dict.get("reward_pack_rarity", -1))
						var legacy_pack_count := maxi(0, int(mission_dict.get("reward_pack_count", 0)))
						if legacy_pack_rarity >= 0 and legacy_pack_count > 0:
							result.append({"type": "pack", "rarity": legacy_pack_rarity, "count": legacy_pack_count})
						var legacy_fragment := str(mission_dict.get("reward_fragment_kind", "")).strip_edges()
						var legacy_fragment_count := maxi(0, int(mission_dict.get("reward_fragment_count", 0)))
						if legacy_fragment != "" and legacy_fragment_count > 0:
							result.append({"type": "fragment", "kind": legacy_fragment, "count": legacy_fragment_count})
						var legacy_card := str(mission_dict.get("reward_card_id", "")).strip_edges()
						var legacy_card_count := maxi(0, int(mission_dict.get("reward_card_count", 0)))
						if legacy_card != "" and legacy_card_count > 0:
							result.append({"type": "card", "card_id": legacy_card, "count": legacy_card_count})
				return result

func _normalize_mission_reward(entry: Dictionary) -> Dictionary:
				var kind := str(entry.get("type", "")).strip_edges()
				var count := maxi(0, int(entry.get("count", 0)))
				var out := {"type": kind, "count": count}
				match kind:
						"modifier", "fragment":
							out["kind"] = str(entry.get("kind", "")).strip_edges()
						"pack":
							out["rarity"] = clampi(int(entry.get("rarity", 0)), 0, 2)
						"card_fragment", "card":
							out["card_id"] = str(entry.get("card_id", entry.get("kind", ""))).strip_edges()
				return out

func _grant_mission_reward_entry(reward: Dictionary) -> void:
				var kind := str(reward.get("type", ""))
				var count := maxi(0, int(reward.get("count", 0)))
				if count <= 0:
						return
				match kind:
						"bbucks":
							Global.add_player_bbucks(count)
						"silver":
							Global.add_player_silver(count)
						"gold":
							Global.add_player_gold(count)
						"material":
							Global.add_player_material(count)
						"modifier":
							var mod_kind := str(reward.get("kind", ""))
							if not mod_kind.is_empty():
								Global.grant_card_modifier_item(mod_kind, count)
						"pack":
							Global.add_player_pack(clampi(int(reward.get("rarity", 0)), 0, 2), count)
						"fragment":
							var frag_kind := str(reward.get("kind", ""))
							if not frag_kind.is_empty():
								Global.grant_card_modifier_item(frag_kind, count)
						"card_fragment":
							var frag_card_id := str(reward.get("card_id", ""))
							if not frag_card_id.is_empty():
								for player_data in CardDatabase.get_player_cards(true):
									if player_data != null and str(player_data.database_id) == frag_card_id:
										Global.add_card_fragments(player_data, count)
										break
						"card":
							var reward_card_id := str(reward.get("card_id", ""))
							if not reward_card_id.is_empty():
								Global.grant_reward_card(reward_card_id, count)

# Строка результата для ОДНОЙ награды из списка.
func _make_mission_reward_display_row(reward: Dictionary, is_win: bool) -> Control:
				var kind := str(reward.get("type", ""))
				var count := maxi(0, int(reward.get("count", 0)))
				if count <= 0:
						return null
				match kind:
						"bbucks":
							return _make_battle_currency_row(UiStyle.make_bbucks_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL), "+%d" % count, is_win)
						"silver":
							return _make_battle_currency_row(UiStyle.make_silver_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL), "+%d" % count, is_win)
						"gold":
							return _make_battle_currency_row(UiStyle.make_gold_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL), "+%d" % count, is_win)
						"material":
							return _make_battle_currency_row(UiStyle.make_material_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL), LocX.t("d_m") % count, is_win)
						"modifier", "fragment":
							var item_kind := str(reward.get("kind", ""))
							if item_kind.is_empty():
								return null
							return _make_battle_item_reward_row(item_kind, count, is_win)
						"pack":
							return _make_battle_pack_reward_row(clampi(int(reward.get("rarity", 0)), 0, 2), count, is_win)
						"card":
							var card_id := str(reward.get("card_id", ""))
							if card_id.is_empty():
								return null
							return _make_battle_card_reward_row(card_id, count, is_win)
						"card_fragment":
							var frag_card_id := str(reward.get("card_id", ""))
							if frag_card_id.is_empty():
								return null
							return _make_battle_card_fragment_row(frag_card_id, count, is_win)
				return null

func _make_battle_card_fragment_row(card_database_id: String, count: int, is_win: bool) -> HBoxContainer:
				# v49: награда «ФРАГМЕНТ КОНКРЕТНОЙ КАРТЫ» — обложка карты + подпись.
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 10)
				var reward_card: CardData = null
				for player_data in CardDatabase.get_player_cards(true):
						if player_data != null and str(player_data.database_id) == str(card_database_id):
							reward_card = player_data
							break
				if reward_card != null:
						var cover_path := CardDatabase.get_card_auto_cover_path(reward_card, 1)
						var cover_texture: Texture2D = CardDatabase.load_cover_texture(cover_path) if not cover_path.is_empty() else null
						if cover_texture != null:
							var cover_rect := TextureRect.new()
							cover_rect.texture = cover_texture
							cover_rect.custom_minimum_size = Vector2(26, 36)
							cover_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
							cover_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
							cover_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
							row.add_child(cover_rect)
				var amount_label := Label.new()
				var card_title := Loc.get_text(reward_card.title) if reward_card != null else str(card_database_id)
				amount_label.text = LocX.t("fragment_s_d") % [card_title, maxi(1, count)]
				amount_label.add_theme_font_size_override("font_size", 20)
				amount_label.add_theme_color_override("font_color", Color(0.04, 0.04, 0.05) if is_win else Color(0.97, 0.97, 0.99))
				amount_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(amount_label)
				return row

func _make_battle_currency_row(icon: Control, amount_text: String, is_win: bool) -> HBoxContainer:
				# v23: строка награды — ТОЛЬКО значок ресурса и полученное количество.
				# v107: строка ЦЕНТРИРУЕТСЯ в колонке награды (отзыв «на окне победы
				# фишки съехали вбок»): раньше VBox растягивал строку на всю ширину,
				# и значок с числом прижимались к левому краю под центрированными
				# строками выше.
				var row := HBoxContainer.new()
				row.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				row.add_theme_constant_override("separation", 10)
				if icon != null:
						icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
						row.add_child(icon)
				var amount_label := Label.new()
				amount_label.text = amount_text
				amount_label.add_theme_font_size_override("font_size", 26)
				amount_label.add_theme_color_override("font_color", Color(0.04, 0.04, 0.05) if is_win else Color(0.97, 0.97, 0.99))
				amount_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(amount_label)
				return row

func _make_battle_item_reward_row(item_kind: String, count: int, is_win: bool) -> HBoxContainer:
		# v47: предметная награда миссии — значок из папки предмета + количество.
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var icon_path := "res://assets/Pics/Modifiers/%s/icon.png" % item_kind
		var icon: Control = null
		if ResourceLoader.exists(icon_path, "Texture2D"):
				var icon_rect := TextureRect.new()
				# v149: мипмапы иконки награды — теперь БЕЗ ПОРОГА 512/768
				# (texture_with_mipmaps_always): исходник бывает меньше порога,
				# а показывается в 30x30 — уменьшение «звенело».
				icon_rect.texture = CardDatabase.texture_with_mipmaps_always(load(icon_path) as Texture2D)
				icon_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
				icon_rect.custom_minimum_size = Vector2(30, 30)
				icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				icon = icon_rect
		else:
				icon = UiStyle.make_fragment_shape_icon(Color(0.93, 0.90, 0.80), Vector2(30.0, 16.0))
		icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(icon)
		var amount_label := Label.new()
		amount_label.text = LocX.t("x_amount_d") % maxi(1, count)
		amount_label.add_theme_font_size_override("font_size", 20)
		amount_label.add_theme_color_override("font_color", Color(0.04, 0.04, 0.05) if is_win else Color(0.97, 0.97, 0.99))
		amount_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(amount_label)
		return row

func _make_battle_pack_reward_row(pack_rarity: int, count: int, is_win: bool) -> HBoxContainer:
		# v47: награда «ПАК» — картинка пака редкости + количество.
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var pack_texture: Texture2D = CardDatabase.load_card_pack_texture(clampi(pack_rarity, 0, 2))
		if pack_texture != null:
				var pack_rect := TextureRect.new()
				pack_rect.texture = pack_texture
				pack_rect.custom_minimum_size = Vector2(26, 36)
				pack_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				pack_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				pack_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
				row.add_child(pack_rect)
		var amount_label := Label.new()
		amount_label.text = LocX.t("pak_d") % maxi(1, count)
		amount_label.add_theme_font_size_override("font_size", 20)
		amount_label.add_theme_color_override("font_color", Color(0.04, 0.04, 0.05) if is_win else Color(0.97, 0.97, 0.99))
		amount_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(amount_label)
		return row

func _make_battle_card_reward_row(card_database_id: String, count: int, is_win: bool) -> HBoxContainer:
		# v47: награда «КАРТА» — обложка карты (если нашлась) + название/количество.
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 10)
		var reward_card: CardData = null
		for player_data in CardDatabase.get_player_cards(true):
				if player_data != null and str(player_data.database_id) == str(card_database_id):
						reward_card = player_data
						break
		if reward_card != null:
				var cover_path := CardDatabase.get_card_auto_cover_path(reward_card, 1)
				var cover_texture: Texture2D = CardDatabase.load_cover_texture(cover_path) if not cover_path.is_empty() else null
				if cover_texture != null:
						var cover_rect := TextureRect.new()
						cover_rect.texture = cover_texture
						cover_rect.custom_minimum_size = Vector2(26, 36)
						cover_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
						cover_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
						cover_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
						row.add_child(cover_rect)
		var amount_label := Label.new()
		var card_title := Loc.get_text(reward_card.title) if reward_card != null else str(card_database_id)
		amount_label.text = "%s ×%d" % [card_title, maxi(1, count)]
		amount_label.add_theme_font_size_override("font_size", 20)
		amount_label.add_theme_color_override("font_color", Color(0.04, 0.04, 0.05) if is_win else Color(0.97, 0.97, 0.99))
		amount_label.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		row.add_child(amount_label)
		return row

func _make_battle_rewards_block(rewards: Dictionary, is_win: bool) -> Control:
				var box := PanelContainer.new()
				# v23: панель награды в цвет экрана результата — светлая у победы,
				# тёмная у поражения.
				var box_style: StyleBoxFlat = UiStyle.panel_style(
						Color(0.94, 0.94, 0.95, 0.97) if is_win else Color(0.07, 0.07, 0.09, 0.97),
						12,
						Color(0.05, 0.05, 0.06, 0.85) if is_win else Color(0.9, 0.9, 0.92, 0.7)
				)
				box_style.content_margin_left = 18.0
				box_style.content_margin_top = 14.0
				box_style.content_margin_right = 18.0
				box_style.content_margin_bottom = 14.0
				box.add_theme_stylebox_override("panel", box_style)
				var column := VBoxContainer.new()
				column.add_theme_constant_override("separation", 10)
				box.add_child(column)
				var heading := Label.new()
				# v179: ВЫЖИВАНИЕ — «НАГРАДА ЗА ВЫЖИВАНИЕ».
				heading.text = LocX.t("survival_reward_heading") if rewards.has("survival") else (LocX.t("reward_for_victory") if is_win else LocX.t("reward_for_defeat"))
				heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				heading.add_theme_font_size_override("font_size", 18)
				heading.add_theme_color_override("font_color", Color(0.04, 0.04, 0.05) if is_win else Color(0.97, 0.97, 0.99))
				column.add_child(heading)
				# v23: показывается ТОЛЬКО значок монетки и полученное количество —
				# без строк «25% цены …» и итоговой суммы.
				var coins_row := HBoxContainer.new()
				coins_row.name = "BattleRewardCoins"
				coins_row.alignment = BoxContainer.ALIGNMENT_CENTER
				coins_row.add_theme_constant_override("separation", 28)
				column.add_child(coins_row)
				var coins_bbucks := int(rewards.get("total_bbucks", 0))
				var coins_matter := int(rewards.get("total_matter", 0))
				if coins_bbucks > 0 or coins_matter > 0:
						if coins_bbucks > 0:
							coins_row.add_child(_make_battle_currency_row(UiStyle.make_bbucks_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL), "+%d" % coins_bbucks, is_win))
						if coins_matter > 0:
							coins_row.add_child(_make_battle_currency_row(UiStyle.make_material_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL), LocX.t("d_m") % coins_matter, is_win))
				else:
						var no_reward := Label.new()
						no_reward.text = LocX.t("no_reward_granted")
						no_reward.add_theme_font_size_override("font_size", 14)
						no_reward.add_theme_color_override("font_color", Color(0.45, 0.45, 0.5) if is_win else Color(0.6, 0.6, 0.66))
						no_reward.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						column.add_child(no_reward)
				# v179: ВЫЖИВАНИЕ — строка «Прожито ходов: N · Фаза: P» и пак за фазу.
				var survival_info: Variant = rewards.get("survival", null)
				if survival_info is Dictionary:
					var survival_dict: Dictionary = survival_info
					var survival_note := Label.new()
					survival_note.name = "SurvivalRewardLine"
					survival_note.text = LocX.t("survival_reward_line_d_d") % [int(survival_dict.get("turns", 0)), int(survival_dict.get("phase", 1))]
					survival_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
					survival_note.add_theme_font_size_override("font_size", 16)
					survival_note.add_theme_color_override("font_color", Color(0.85, 0.68, 0.2) if is_win else Color(0.95, 0.8, 0.35))
					column.add_child(survival_note)
					var survival_pack := int(survival_dict.get("pack_rarity", -1))
					if survival_pack >= 0:
						column.add_child(_make_battle_pack_reward_row(survival_pack, 1, is_win))
				# v49: НАГРАДЫ МИССИИ — СПИСКОМ, каждая награда отдельной ячейкой
				# (валюта, модификатор, пак, фрагменты, карта — всё в одном месте).
				var mission_rewards_list: Array = []
				var mission_rewards_value: Variant = rewards.get("mission_rewards", [])
				if mission_rewards_value is Array:
						mission_rewards_list = mission_rewards_value
				if not mission_rewards_list.is_empty():
						var mission_note := Label.new()
						mission_note.text = LocX.t("nagrada_missii")
						mission_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						mission_note.add_theme_font_size_override("font_size", 14)
						mission_note.add_theme_color_override("font_color", Color(0.85, 0.68, 0.2) if is_win else Color(0.95, 0.8, 0.35))
						column.add_child(mission_note)
						var mission_grid := GridContainer.new()
						mission_grid.columns = 4
						mission_grid.add_theme_constant_override("h_separation", 24)
						mission_grid.add_theme_constant_override("v_separation", 8)
						mission_grid.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
						column.add_child(mission_grid)
						for reward_entry in mission_rewards_list:
							if not (reward_entry is Dictionary):
								continue
							var reward_row := _make_mission_reward_display_row(reward_entry as Dictionary, is_win)
							if reward_row != null:
								mission_grid.add_child(reward_row)
				# v32: отметка об активном бусте валюты на экране награды.
				if bool(rewards.get("buck_boost", false)):
						var boost_note := Label.new()
						boost_note.text = LocX.t("currency_2_boost_used")
						boost_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						boost_note.add_theme_font_size_override("font_size", 13)
						boost_note.add_theme_color_override("font_color", Color(0.85, 0.68, 0.2) if is_win else Color(0.95, 0.8, 0.35))
						column.add_child(boost_note)
				# v23: пак за победу — КАРТИНКА; фрагмент за поражение — КАРТИНКА
				# с подписью, чей это фрагмент.
				# v104: НАГРАДА — ПО РЕЖИМУ (отзыв): ФИШКИ ЗАБЕГА показываются на
				# экране результата ТОЛЬКО в забеге; режим КАЗИНО показывает СВОЮ
				# награду — выплату ставки ×2 B$; обычный бой — пак, как раньше.
				if is_win and Global.casino_battle_active:
						if str(Global.casino_battle_meta.get("kind", "run")) == "run":
								column.add_child(_make_run_chips_reward_row(true))
						else:
								var mode_payout := maxi(0, int(Global.casino_battle_meta.get("bet", 0)) * 2)
								column.add_child(_make_battle_currency_row(UiStyle.make_bbucks_icon(UiStyle.CURRENCY_ICON_SIZE_SMALL), LocX.t("casino_mode_win") % mode_payout, true))
				elif is_win:
						column.add_child(_make_battle_pack_picture())
				else:
						var fragment_card: CardData = rewards.get("fragment_card") as CardData
						if fragment_card != null:
							column.add_child(_make_battle_fragment_picture(fragment_card, maxi(1, int(rewards.get("fragments", 1)))))
				return box

func _make_battle_pack_picture() -> Control:
				# v23: наградной пак показывается КАРТИНКОЙ — той же, что в магазине
				# (assets/Pics/Cardpacks); если своей картинки нет, рисуется запасной пак.
				var holder := VBoxContainer.new()
				holder.alignment = BoxContainer.ALIGNMENT_CENTER
				holder.add_theme_constant_override("separation", 6)
				var pack_frame := PanelContainer.new()
				var pack_frame_style: StyleBoxFlat = UiStyle.panel_style(Color(0.98, 0.98, 0.99, 1.0), 10, Color(0.05, 0.05, 0.06, 0.9))
				pack_frame_style.content_margin_left = 10.0
				pack_frame_style.content_margin_top = 10.0
				pack_frame_style.content_margin_right = 10.0
				pack_frame_style.content_margin_bottom = 10.0
				pack_frame.add_theme_stylebox_override("panel", pack_frame_style)
				pack_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				holder.add_child(pack_frame)
				var pack_texture: Texture2D = CardDatabase.load_card_pack_texture(0)
				if pack_texture != null:
						var pack_image := TextureRect.new()
						pack_image.texture = pack_texture
						pack_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
						pack_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
						pack_image.custom_minimum_size = Vector2(96, 132)
						pack_image.mouse_filter = Control.MOUSE_FILTER_IGNORE
						pack_frame.add_child(pack_image)
				else:
						var pack_placeholder := Panel.new()
						var placeholder_style := StyleBoxFlat.new()
						placeholder_style.bg_color = Color(0.82, 0.78, 0.7)
						placeholder_style.set_border_width_all(0)
						placeholder_style.set_corner_radius_all(10)
						pack_placeholder.add_theme_stylebox_override("panel", placeholder_style)
						pack_placeholder.custom_minimum_size = Vector2(96, 132)
						pack_placeholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
						var placeholder_label := Label.new()
						placeholder_label.text = LocX.t("common_pack")
						placeholder_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
						placeholder_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
						placeholder_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
						placeholder_label.add_theme_font_size_override("font_size", 12)
						placeholder_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
						placeholder_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
						pack_placeholder.add_child(placeholder_label)
						pack_frame.add_child(pack_placeholder)
				var pack_caption := Label.new()
				pack_caption.text = LocX.t("n_1_common_pack")
				pack_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				pack_caption.add_theme_font_size_override("font_size", 13)
				pack_caption.add_theme_color_override("font_color", Color(0.3, 0.3, 0.34))
				holder.add_child(pack_caption)
				return holder

func _make_battle_fragment_picture(card: CardData, fragment_count: int) -> Control:
				# v23: фрагмент за поражение показывается КАРТИНКОЙ — обложка той карты,
				# ЧЬИМ он является, с диагональной разметкой частей (как в списках
				# фрагментов; светится столько нижних частей, сколько фрагментов уже
				# собрано) — и подписью с названием карты.
				var holder := VBoxContainer.new()
				holder.alignment = BoxContainer.ALIGNMENT_CENTER
				holder.add_theme_constant_override("separation", 6)
				var mini_frame := PanelContainer.new()
				var mini_frame_style: StyleBoxFlat = UiStyle.panel_style(Color(0.05, 0.05, 0.07, 1.0), 10, Color(0.9, 0.9, 0.92, 0.85))
				mini_frame_style.content_margin_left = 10.0
				mini_frame_style.content_margin_top = 10.0
				mini_frame_style.content_margin_right = 10.0
				mini_frame_style.content_margin_bottom = 10.0
				mini_frame.add_theme_stylebox_override("panel", mini_frame_style)
				mini_frame.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
				holder.add_child(mini_frame)
				var mini_view := Control.new()
				mini_view.custom_minimum_size = Vector2(110, 154)
				mini_view.mouse_filter = Control.MOUSE_FILTER_IGNORE
				mini_frame.add_child(mini_view)
				var cover_texture: Texture2D = _load_battle_card_cover(card)
				if cover_texture != null:
						var art := TextureRect.new()
						art.texture = cover_texture
						art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
						art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
						art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
						art.mouse_filter = Control.MOUSE_FILTER_IGNORE
						mini_view.add_child(art)
				else:
						var fallback := ColorRect.new()
						fallback.color = Color(0.16, 0.17, 0.2)
						fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
						fallback.mouse_filter = Control.MOUSE_FILTER_IGNORE
						mini_view.add_child(fallback)
				var shade_script: Script = FRAGMENT_SHADE_SCRIPT
				if shade_script != null:
						var shade: Control = shade_script.new()
						mini_view.add_child(shade)
						shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
						# Вызов через call(): setup_shading есть у скрипта FragmentShadeOverlay,
						# а переменная типизирована как Control (анализатор не знает её членов).
						shade.call("setup_shading", clampi(fragment_count, 0, 5))
				var caption := Label.new()
				caption.text = LocX.t("fragment_s_d_5") % [Loc.get_text(card.title), clampi(fragment_count, 0, 5)]
				caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				caption.add_theme_font_size_override("font_size", 14)
				caption.add_theme_color_override("font_color", Color(0.97, 0.97, 0.99))
				holder.add_child(caption)
				return holder

func _load_battle_card_cover(card: CardData) -> Texture2D:
				# Обложка по тем же правилам, что в кабинете игрока (как в
				# CardFragmentsFX): обложка уровня -> image_path -> рубашка.
				if card == null:
						return null
				var progress: Dictionary = Global.get_card_progress(card)
				var level := clampi(int(progress.get("level", 1)), 1, 3)
				var texture: Texture2D = null
				var cover_path := CardDatabase.get_card_auto_cover_path(card, level)
				if not cover_path.is_empty():
						texture = CardDatabase.load_cover_texture(cover_path)
				if texture == null and not card.image_path.strip_edges().is_empty():
						texture = CardDatabase.load_cover_texture(card.image_path)
				if texture == null:
						texture = CardDatabase.get_card_back_texture()
				return texture

func _focus_result_button(button: Button) -> void:
				if is_instance_valid(button):
						button.grab_focus()

func _on_result_play_again_pressed() -> void:
				if _result_transition_started:
						return
				_result_transition_started = true
				AudioManager.play_sfx("click")
				get_tree().paused = false
				call_deferred("_reload_battle_after_result")

	# v70: «ПРОДОЛЖИТЬ» после ПОБЕДЫ в миссии — в главное меню с открытой
	# кампанией (mission там уже отмечена пройденной).
func _on_result_continue_pressed() -> void:
				if _result_transition_started:
						return
				_result_transition_started = true
				AudioManager.play_sfx("click")
				get_tree().paused = false
				# v72: «ПРОДОЛЖИТЬ» после победы в миссии запускает СЛЕДУЮЩУЮ
				# миссию цепочки (если она есть); иначе просто открывает кампанию.
				var next_mission_id := ""
				if not _mission_battle_snapshot.is_empty():
					var mission_data_script := MISSION_DATA_SCRIPT
					if mission_data_script != null:
						var all_missions: Array = mission_data_script.load_all()
						var current_mission_id := str(_mission_battle_snapshot.get("id", ""))
						# v74: «следующая миссия» — по цепочке кампании (порядок из
						# редактора), а не по порядку строк в missions.json.
						var mission_chain: Array = MissionData.sorted_chain(all_missions)
						for chain_index in range(mission_chain.size()):
							var chain_item: MissionData = mission_chain[chain_index]
							if chain_item != null and str(chain_item.id) == current_mission_id and chain_index + 1 < mission_chain.size():
								var next_chain_mission: MissionData = mission_chain[chain_index + 1]
								next_mission_id = str(next_chain_mission.id)
								break
				Global.auto_start_campaign_mission_id = next_mission_id
				Global.auto_open_menu_screen = "campaign"
				call_deferred("_return_to_main_menu_after_result")

	# v70: «ИГРАТЬ СНОВА» после ПОРАЖЕНИЯ в миссии — перезапускается ИМЕННО
	# бой миссии: флаг кампании возвращается из снимка перед перезагрузкой
	# сцены (иначе reload_current_scene открывал ОБЫЧНЫЙ бой).
func _on_result_replay_mission_pressed() -> void:
				if _result_transition_started:
						return
				_result_transition_started = true
				AudioManager.play_sfx("click")
				get_tree().paused = false
				if not _mission_battle_snapshot.is_empty():
					Global.campaign_mission = _mission_battle_snapshot.duplicate(true)
				call_deferred("_reload_battle_after_result")

func _reload_battle_after_result() -> void:
				var error := get_tree().reload_current_scene()
				if error != OK:
						_result_transition_started = false
						push_error("Не удалось перезапустить бой: %s" % error_string(error))

	# v84: КАЗИНО — возврат в казино после боя ставки/забега (без повторов).
func _on_result_casino_pressed() -> void:
				if _result_transition_started:
						return
				_result_transition_started = true
				AudioManager.play_sfx("click")
				get_tree().paused = false
				Global.auto_open_menu_screen = "casino"
				call_deferred("_return_to_main_menu_after_result")

func _on_result_menu_pressed() -> void:
				if _result_transition_started:
						return
				_result_transition_started = true
				AudioManager.play_sfx("click")
				get_tree().paused = false
				call_deferred("_return_to_main_menu_after_result")

func _return_to_main_menu_after_result() -> void:
				# v84: флаг казино снимается при ЛЮБОМ возврате в меню — иначе обычный
				# бой после выхода из результата мог бы считаться казинным.
				Global.casino_battle_active = false
				# v179: режим обычного боя сбрасывается — «ВЫЖИВАНИЕ» включается только пунктом меню.
				Global.battle_mode = "standard"
				# v110: меню ПРОГРУЖАЛОСЬ ВО ВРЕМЯ БОЯ — открываем мгновенно.
				var menu_packed: PackedScene = null
				if ResourceLoader.load_threaded_get_status("res://MainMenu.tscn") == ResourceLoader.THREAD_LOAD_LOADED:
						menu_packed = ResourceLoader.load_threaded_get("res://MainMenu.tscn")
				var error := OK
				if menu_packed != null:
						error = get_tree().change_scene_to_packed(menu_packed)
				else:
						error = get_tree().change_scene_to_file("res://MainMenu.tscn")
				if error != OK:
						_result_transition_started = false
						push_error("Не удалось открыть главное меню: %s" % error_string(error))

func _refresh_ui() -> void:
				_update_global_stan_button()
				_refresh_water_shield_button()
				_refresh_stun_ability_button()
				_refresh_cleanse_ability_button()
				_refresh_slap_ability_button()
				var cells: Array = Global.energy_bar_config.cells
				for index in range(mini(energy_labels.size(), cells.size())):
						var cell: Dictionary = cells[index]
						var color: Color = cell.full if index < player_energy else cell.empty
						energy_labels[index].add_theme_color_override("font_color", color)

				for card in hand.cards:
					# v133: «ожидания призыва» остаются полупрозрачными.
					if card.has_meta("casino_summon_ghost"):
						continue
					# v135: карта-призыв в руке — остаётся полупрозрачной (отличима от обычных).
					if card.has_meta("casino_summon"):
						card.modulate = Color(1.0, 1.0, 1.0, 0.85)
						continue
					card.modulate = Color.WHITE if player_energy >= card.data.cost else Color(0.4, 0.4, 0.4)


func _exit_tree() -> void:
				# v32: бусты награды действуют только на текущий бой.
				Global.end_battle_boosts()
