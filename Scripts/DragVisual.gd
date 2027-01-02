extends Control

var visual_node: Control
var last_mouse: Vector2
var current_rot: float = 0.0
var current_scale: float = 1.0
var base_scale: Vector2 = Vector2.ONE
# v196: непустой колбэк — после переноса visual_node (призрак карты) возвращается в кэш
# призраков PlayerRoom, а не освобождается вместе с превью (см. _rehome_visual).
var rehome_callback: Callable

const ROTATION_FORCE := 0.00015
const SCALE_FORCE := 0.00005
const MAX_ROTATION := 0.25
const MAX_SCALE := 0.12
const SMOOTHING := 15.0

func _ready():
	last_mouse = get_viewport().get_mouse_position()
	# v196: покачивание применяется ТОЛЬКО к САМОЙ обёртке (одному узлу), а не к карте:
	# обёртка вращается и растягивается вокруг точки захвата (её верхний левый угол —
	# карта сдвинута на -grab_point и её точка захвата лежит именно там). Дочерние узлы
	# карты (шейдеры, глянец, маски) не меняют трансформ и не перерисовываются каждый кадр.
	base_scale = scale
	pivot_offset = Vector2.ZERO

func _process(delta):
	if not visual_node: return
	var mouse = get_viewport().get_mouse_position()
	var vel = (mouse - last_mouse) / max(delta, 0.001)
	last_mouse = mouse

	vel.x = clamp(vel.x, -3000.0, 3000.0)
	vel.y = clamp(vel.y, -3000.0, 3000.0)

	var target_rot = clamp(-vel.x * ROTATION_FORCE, -MAX_ROTATION, MAX_ROTATION)

	var stretch = clamp(vel.length() * SCALE_FORCE, 0.0, MAX_SCALE)
	var target_scale = 1.0 + stretch

	current_rot = lerp(current_rot, target_rot, delta * SMOOTHING)
	current_scale = lerp(current_scale, target_scale, delta * SMOOTHING)

	rotation = current_rot
	scale = base_scale * current_scale

# v196: конец переноса — Godot удаляет превью (эту обёртку) вместе с дочерними узлами.
# Если задан rehome_callback, призрак заранее отсоединяется от обёртки и передаётся
# колбэку (PlayerRoom кладёт его в кэш). Срабатывает на выходе из дерева или перед
# удалением обёртки — что наступит раньше; второй вызов ничего не делает.
func _exit_tree():
	_rehome_visual()

func _notification(what):
	if what == NOTIFICATION_PREDELETE:
		_rehome_visual()

func _rehome_visual():
	if rehome_callback.is_null() or not rehome_callback.is_valid():
		rehome_callback = Callable()
		return
	var callback := rehome_callback
	rehome_callback = Callable()
	if visual_node == null or not is_instance_valid(visual_node):
		return
	if visual_node.get_parent() == self:
		remove_child(visual_node)
	callback.call(visual_node)
