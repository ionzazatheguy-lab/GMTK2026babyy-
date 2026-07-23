extends StaticBody3D


@onready var animation_player: AnimationPlayer = $"../Elevator/AnimationPlayer"
@onready var timer: Timer = $"../Timer"
@onready var collision_shape_3d_2: CollisionShape3D = $"../CollisionShape3D2"

@onready var player: CharacterBody3D = $"../../player"
@onready var marker_3d: Marker3D = $"../Marker3D"



var is_door_open = false

func _ready():
	animation_player.play("open_door")
	animation_player.seek(0,true)
	animation_player.stop()
func interact():
	if is_door_open == false:
		animation_player.play("open_door")
		timer.start()
		
		is_door_open = true
		


func _on_timer_timeout() -> void:
	collision_shape_3d_2.disabled =true
