# v73: аудит — удалён мёртвый create_team.
class_name TeamDatabase
extends RefCounted

const TEAM_DATA_SCRIPT = preload("res://Scripts/TeamData.gd")

static func _team_directory() -> String:
	return Global.get_game_data_path("teams") + "/"

static func _team_resource_directory() -> String:
	var path := ProjectSettings.localize_path(_team_directory())
	return path if path.ends_with("/") else path + "/"

static func _is_team_path(path: String) -> bool:
	return path.begins_with(_team_directory()) or path.begins_with(_team_resource_directory())

static func get_teams() -> Array[Resource]:
	var result: Array[Resource] = []
	var directory := DirAccess.open(_team_directory())
	if directory == null:
		return result
	var files := DirAccess.get_files_at(_team_directory())
	files.sort()
	for file_name in files:
		if not str(file_name).ends_with(".tres"):
			continue
		var resource := ResourceLoader.load(_team_directory() + str(file_name))
		if resource == null:
			continue
		if resource.get("team_id") == null or resource.get("member_card_ids") == null:
			continue
		_translate_team_card_ids(resource)
		result.append(resource)
	result.sort_custom(func(a: Resource, b: Resource) -> bool:
		var priority_a := int(a.get("priority")) if a.get("priority") != null else 99999
		var priority_b := int(b.get("priority")) if b.get("priority") != null else 99999
		if priority_a == priority_b:
			return str(a.get("title")).to_lower() < str(b.get("title")).to_lower()
		return priority_a < priority_b
	)
	return result


static func save_team(team: Resource, existing_path: String = "") -> Dictionary:
	if team == null:
		return {"error": ERR_INVALID_PARAMETER, "path": ""}
	var absolute_directory := _team_directory()
	var directory_error := DirAccess.make_dir_recursive_absolute(absolute_directory)
	if directory_error != OK and directory_error != ERR_ALREADY_EXISTS:
		return {"error": directory_error, "path": ""}
	var team_id := str(team.get("team_id")).strip_edges()
	if team_id.is_empty():
		return {"error": ERR_INVALID_PARAMETER, "path": ""}
	var save_path := existing_path
	if save_path.is_empty() or not _is_team_path(save_path):
		save_path = _team_directory() + team_id + ".tres"
	var save_error := ResourceSaver.save(team, save_path)
	if save_error == OK and team.resource_path != save_path:
		team.take_over_path(save_path)
	return {"error": save_error, "path": save_path if save_error == OK else ""}

static func delete_team(path: String) -> int:
	if not _is_team_path(path):
		return ERR_INVALID_PARAMETER
	var absolute_path := ProjectSettings.globalize_path(path) if path.begins_with("res://") else path
	if not FileAccess.file_exists(absolute_path):
		return ERR_FILE_NOT_FOUND
	return DirAccess.remove_absolute(absolute_path)

static func _translate_team_card_ids(team: Resource) -> void:
	# v16: старые database_id в командах переводятся на стандартные
	# (например, player_bush_guard -> custom_Brandi_Love у Brandi_Love).
	# Идентификаторы участников, стартовых карт и ключей обложек.
	var members_value: Variant = team.get("member_card_ids")
	if members_value is PackedStringArray or members_value is Array:
		var translated := PackedStringArray()
		for member_id in members_value:
			translated.append(CardDatabase.translate_legacy_card_id(str(member_id)))
		team.set("member_card_ids", translated)
	for property_name in ["player_deploy_card_id", "enemy_deploy_card_id"]:
		var value: Variant = team.get(property_name)
		if value != null and not str(value).strip_edges().is_empty():
			team.set(property_name, CardDatabase.translate_legacy_card_id(str(value)))
	var covers_value: Variant = team.get("alternate_covers")
	if covers_value is Dictionary:
		var rebuilt: Dictionary = {}
		for cover_key in covers_value.keys():
			rebuilt[CardDatabase.translate_legacy_card_id(str(cover_key))] = covers_value[cover_key]
		team.set("alternate_covers", rebuilt)
