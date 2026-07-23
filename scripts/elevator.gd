extends StaticBody3D
@export_file var next_floor
@onready var animation_player: AnimationPlayer = $"../AnimationPlayer"


var is_door_open = false

func _ready():
	animation_player.play("eleavtor_open")
	animation_player.seek(0,true)
	animation_player.stop()
func interact():
	if is_door_open == false:
		animation_player.play("eleavtor_open")
		is_door_open = true
		
