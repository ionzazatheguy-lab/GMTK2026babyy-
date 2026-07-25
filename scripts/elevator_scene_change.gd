extends StaticBody3D
@onready var animation_player: AnimationPlayer = $"../Elevator/AnimationPlayer"
@onready var collision_shape_3d_2: CollisionShape3D = $"../CollisionShape3D2"
@onready var timer_2: Timer = $"../Timer2"
@onready var close: AudioStreamPlayer = $"../CLOSE"
@onready var player: CharacterBody3D = $"../../player"


var second_floor = "res://floors/second_floor.tscn"
var maze_floor = "res://floors/maze_floor.tscn"
var final_floor = "res://floors/final_floor.tscn"
var menu = "res://assets/scenes/main_menu.tscn"
var current
func interact():
	current = get_tree().current_scene.name
	print(current)
	collision_shape_3d_2.disabled = false
	animation_player.play_backwards("open_door")
	close.play()
	_mark_level_complete()
	await get_tree().create_timer(1).timeout
	LoadingScreen.fade_in()
	timer_2.start()

func _mark_level_complete() -> void:
	var level = get_tree().get_first_node_in_group("level_controller")
	if level:
		level.mark_level_complete()
	

func _on_timer_2_timeout() -> void:
	print("yo")
	GameState.player_rotation_y = player.rotation.y
	var next_floor
	match current:
		"first_floor": next_floor = maze_floor
		"maze_floor": next_floor = second_floor
		"second_floor":next_floor = final_floor
		"final_floor":next_floor = menu
	get_tree().change_scene_to_file(next_floor)
