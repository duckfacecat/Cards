# v137: без изменений от v136 (маркер версии — для проверки замены файлов).
# v82: СКРЫТЫЕ ПАРАМЕТРЫ ПО КОМАНДЕ (hidden_perks) — для каждой карты-участника можно задать СВОЙ набор скрытых параметров (MILF/TEEN/CURVY/PETITE); пока команда активна, они заменяют собственные скрытые параметры карты. # v60: имя новой команды по умолчанию через латинский ключ new_team_2 (был русский ключ «Новая команда»); # v43: TAB-отступы по всему проекту — исправление «Parse Error: Used space character for indentation instead of tab».
class_name TeamData
extends Resource
# v42: отступы приведены к пробелам (смешение табуляций Godot 4.7
# считает фатальной ошибкой разбора). Логика файла не менялась.

@export var team_id: String = ""
@export var title: String = LocX.t("new_team_2")
@export var priority: int = 99999
@export_multiline var description: String = ""
@export_range(0, 9, 1) var minimum_members: int = 0
@export var player_deploy_card_id: String = ""
@export var enemy_deploy_card_id: String = ""
@export var member_card_ids: PackedStringArray = PackedStringArray()
@export var bonuses: Dictionary = {
		"attack": 0,
		"defense": 0,
		"def_front": 0,
		"def_top": 0,
		"def_back": 0
}
@export var alternate_covers: Dictionary = {}
# v23: порядковый номер особой карты в порядке выхода на стол
# (0 — первой, N — после N участников). Раньше номер сохранялся только
# через team.set() на несуществующем свойстве и терялся в .tres.
@export var deploy_order_index: int = -1
# v82: СКРЫТЫЕ ПАРАМЕТРЫ КОМАНДЫ: database_id карты -> массив id скрытых
# параметров (MILF/TEEN/CURVY/PETITE из CardData.HIDDEN_PARAM_TRAITS).
# Пока команда активна, заданный набор ЗАМЕНЯЕТ собственные скрытые
# параметры этой карты. Пусто / карты нет в словаре — карта сохраняет свои.
@export var hidden_perks: Dictionary = {}
# v83: применять ли скрытые параметры команды (hidden_perks) в бою. true —
# заданные наборы заменяют собственные скрытые параметры карт; false — наборы
# игнорируются целиком (все карты команды остаются со своими параметрами).
@export var use_hidden_perks: bool = true
# v127: СПЕЦ-ПЕРКИ КОМАНДЫ: database_id карты-участника → ключ перка
# («shield» — щит, «multiblock» — мультиблок, «multiheal» — 2×лечение,
# «provocation» — провокация). Пусто / карты нет в словаре — перка нет.
# Перк выдаётся карте при активации команды (в любом бою, обе стороны).
@export var member_perks: Dictionary = {}
