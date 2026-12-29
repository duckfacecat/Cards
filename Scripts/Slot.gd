class_name Slot
extends Panel

signal card_dropped_on_enemy(card: Card, enemy_slot: Slot, is_from_hand: bool)
signal slot_clicked(slot: Slot) 

var current_card: Card = null
var is_enemy_slot: bool = false

func _ready() -> void:
	custom_minimum_size = Card.CARD_SIZE
	size = Card.CARD_SIZE
	# Пустые ячейки остаются едва заметными ориентирами. Стиль одинаков
	# для обеих сторон поля; сама карта полностью перекрывает панель слота.
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.15, 0.15, 0.2, 0.025)
	style.set_corner_radius_all(10)
	style.set_border_width_all(1)
	style.border_color = Color(0.4, 0.4, 0.6, 0.045)
	add_theme_stylebox_override("panel", style)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if current_card:
			current_card.pressed.emit(current_card)
		else:
			slot_clicked.emit(self) 
		accept_event() 

func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	var battle = get_tree().current_scene
	if battle and "_busy" in battle and battle._busy: return false
	
	if data is Dictionary:
		if data.has("card"):
			var card = data["card"]
			if not is_instance_valid(card): return false
			if is_enemy_slot:
				if data.get("is_heal", false):
					return current_card != null and card.is_on_board and card.data.defense <= 0 and data.get("source_zone", "") != ""
				if card.data.defense > 0 and card.is_on_board:
					return true
				if current_card != null:
					if card.is_on_board and card.current_top <= 0 and card.current_front <= 0 and card.current_back <= 0:
						return false
					return true 
			else:
				if data.get("is_heal", false): return false
				if card.data.defense > 0: return false
				if battle and "player_energy" in battle:
					if card.is_on_board: return true
					if current_card == null: return card.data.cost <= battle.player_energy
					
		elif data.get("type") == "heal":
			if current_card != null:
				return true
	return false

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	var battle = get_tree().current_scene
	if battle and "_busy" in battle and battle._busy:
		return
	if data is Dictionary:
		if data.has("card"):
			var card: Card = data["card"]
			if not is_instance_valid(card) or card.get_parent() == self:
				return
			card.is_dragging = false
			card.modulate = Color.WHITE
			var is_from_hand := not card.is_on_board
			var grab_offset: Vector2 = data.get("grab_offset", card.size * 0.5)
			var visual_drop_position := get_global_mouse_position() - grab_offset
			if is_enemy_slot:
				if data.get("is_heal", false):
					if current_card == null:
						return
					var source_zone := str(data.get("source_zone", ""))
					var hit_hp := current_card._is_global_mouse_over_enemy_hp()
					if source_zone == "top" and hit_hp:
						if battle and battle.has_method("_create_flank_attack"):
							battle._create_flank_attack(card, current_card)
					else:
						if battle and battle.has_method("_try_block_via_zone"):
							await battle._try_block_via_zone(card, current_card, source_zone)
					return
				if card.data.defense > 0:
					if battle and battle.has_method("_move_enemy_card_manual"):
						await battle._move_enemy_card_manual(card, self, visual_drop_position)
				else:
					card_dropped_on_enemy.emit(card, self, is_from_hand)
			else:
				if data.get("is_heal", false) or card.data.defense > 0:
					return
				if battle and battle.has_method("_move_player_card_manual"):
					await battle._move_player_card_manual(card, self, visual_drop_position)

		elif data.get("type") == "heal":
			if current_card:
				current_card.heal_dropped_on_me.emit(data["source"], current_card)
		elif data.get("type") == "multi_def":
			var source = data["source"]
			if is_enemy_slot and current_card:
				if battle:
					battle._show_multi_def_menu(source, current_card)
