extends Control

var visual_node: Control
var last_mouse: Vector2
var current_rot: float = 0.0
var current_scale: float = 1.0
var base_scale: Vector2 = Vector2.ONE

const ROTATION_FORCE := 0.00015
const SCALE_FORCE := 0.00005
const MAX_ROTATION := 0.25
const MAX_SCALE := 0.12
const SMOOTHING := 15.0

func _ready():
	last_mouse = get_viewport().get_mouse_position()
	if visual_node:
		base_scale = visual_node.scale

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
	
	visual_node.rotation = current_rot
	visual_node.scale = base_scale * current_scale
