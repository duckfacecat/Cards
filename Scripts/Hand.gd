# v137: без изменений от v136 (маркер версии — для проверки замены файлов).
class_name Hand
extends Control

const SPREAD := 140.0
const ARC := 30.0
const MAX_ROT := 9.0

var cards: Array[Card] = []

func _ready() -> void:
	resized.connect(relayout)
	mouse_filter = Control.MOUSE_FILTER_IGNORE 

func add_card(card: Card) -> void:
	card.top_level = false
	cards.append(card)
	add_child(card)
	relayout()

func remove_card(card: Card) -> void:
	if not cards.has(card): return
	cards.erase(card)
	card.queue_free()
	relayout()

func detach_card(card: Card) -> void:
	if cards.has(card):
		cards.erase(card)
		if card.get_parent() == self:
			remove_child(card)
		relayout()

func relayout() -> void:
	var n := cards.size()
	if n == 0: return
	
	var vp_width = get_viewport_rect().size.x
	var max_width: float = vp_width - 300.0
	var current_spread: float = SPREAD
	if n > 1:
		current_spread = min(SPREAD, max_width / (n - 1))
		
	var total: float = current_spread * (n - 1)
	var start_x: float = vp_width * 0.5 - total * 0.5
	
	for i in n:
		var c := cards[i]
		c.visible = true
		if not c.is_dragging:
			# v135: «ожидания призыва» — ЗАМЕТНО прозрачнее (0.3);
			# карта-призыв (стартовый призыв призывателя) — чуть прозрачная (0.85).
			if c.has_meta("casino_summon_ghost"):
				c.modulate = Color(1.0, 1.0, 1.0, 0.3)
			elif c.has_meta("casino_summon"):
				c.modulate = Color(1.0, 1.0, 1.0, 0.85)
			else:
				c.modulate = Color.WHITE
			
		var t: float = 0.5 if n == 1 else float(i) / float(n - 1)
		var x: float = start_x + i * current_spread
		var y: float = size.y - Card.CARD_SIZE.y - sin(t * PI) * ARC
		var rot: float = deg_to_rad(lerp(-MAX_ROT, MAX_ROT, t)) if n > 1 else 0.0
		
		c.home_position = Vector2(x - Card.CARD_SIZE.x * 0.5, y)
		c.home_rotation = rot
		c.base_z = i
		c.z_index = i
		
		if c.hand_tween and c.hand_tween.is_valid(): c.hand_tween.kill()
		
		if not c.is_dragging:
			c.hand_tween = create_tween().set_parallel().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
			c.hand_tween.tween_property(c, "position", c.home_position, 0.25)
			c.hand_tween.tween_property(c, "rotation", rot, 0.25)

func _can_drop_data(_pos: Vector2, data: Variant) -> bool:
	if data is Dictionary and data.has("card"):
		var card = data["card"]
		var battle = get_tree().current_scene
		if battle and battle.has_method("_return_card_to_hand"):
			# ИСПРАВЛЕНО: вместо несуществующего active_defense_type проверяем connections
			return card.is_on_board and card.played_turn == battle.turn and card.connections.is_empty()
	return false

func _drop_data(_pos: Vector2, data: Variant) -> void:
	if data is Dictionary and data.has("card"):
		get_tree().current_scene._return_card_to_hand(data["card"])
