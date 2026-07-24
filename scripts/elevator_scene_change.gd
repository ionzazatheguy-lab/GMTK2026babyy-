extends StaticBody3D
@onready var animation_player: AnimationPlayer = $"../Elevator/AnimationPlayer"
@onready var collision_shape_3d_2: CollisionShape3D = $"../CollisionShape3D2"
@onready var timer_2: Timer = $"../Timer2"
@onready var close: AudioStreamPlayer = $"../CLOSE"
@onready var player: CharacterBody3D = $"../../player"



var second_floor = "res://floors/second_floor.tscn"
var current
func interact():
	current = get_tree().current_scene.name
	print(current)
	collision_shape_3d_2.disabled = false
	animation_player.play_backwards("open_door")
	close.play()
	timer_2.start()
	


func _on_timer_2_timeout() -> void:
	print("yo")
	GameState.player_rotation_y = player.rotation.y
	if current == "first_floor":
		get_tree().change_scene_to_file(second_floor)
