extends Node3D

var am_open = false
@onready var door = $DoorAxis

func interact(): 
	if not am_open:
		open_door()
	else:
		close_door()
	am_open = not am_open
	
func open_door():
	var tween = get_tree().create_tween()
	tween.tween_property(door, "rotation_degrees", Vector3(0, 90, 0), 1.0)
	
func close_door():
	var tween = get_tree().create_tween()
	tween.tween_property(door, "rotation_degrees", Vector3(0, 0, 0), 1.0)

# interaction testing
#func _on_body_input_event(_camera: Node, event: InputEvent, event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
#	if event.is_pressed():
#		interact()
