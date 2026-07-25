# floater.gd — attach to a NEW empty child node, e.g. key/Floater
extends Node3D

@export var target_path: NodePath  # leave empty to float the direct parent
@export var float_speed: float = 2.0
@export var float_height: float = 0.15
@export var rotate_speed: float = 1.0

var target: Node3D
var start_y: float
var time_offset: float



func _ready() -> void:
	target = get_node(target_path) if target_path else get_parent()
	start_y = target.position.y
	time_offset = randf() * TAU

func _process(delta: float) -> void:
	if not is_instance_valid(target):
		set_process(false)
		return
	target.position.y = start_y + sin(Time.get_ticks_msec() / 1000.0 * float_speed + time_offset) * float_height
	target.rotate_y(rotate_speed * delta)
