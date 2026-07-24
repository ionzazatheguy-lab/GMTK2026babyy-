extends StaticBody3D


@onready var animation_player: AnimationPlayer = $"../Elevator/AnimationPlayer"
@onready var timer: Timer = $"../Timer"
@onready var collision_shape_3d_2: CollisionShape3D = $"../CollisionShape3D2"
@onready var button_collision: CollisionShape3D = $button_collision

@onready var player: CharacterBody3D = $"../../player"
@onready var marker_3d: Marker3D = $"../Marker3D"
@onready var audio_stream_player: AudioStreamPlayer = $"../AudioStreamPlayer"
@onready var creepy_music: AudioStreamPlayer = $"../creepy_music"



var is_door_open = false

func _ready():
	button_collision.disabled = true
	creepy_music.play()
	animation_player.play("open_door")
	animation_player.seek(0,true)
	animation_player.stop()
	
func _process(delta: float) -> void:
	if not creepy_music.playing:
		button_collision.disabled = false
		
func interact():
	if is_door_open == false:
		animation_player.play("open_door")
		audio_stream_player.play()
		timer.start()
		
		is_door_open = true
		


func _on_timer_timeout() -> void:
	collision_shape_3d_2.disabled =true
