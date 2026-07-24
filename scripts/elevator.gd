extends StaticBody3D
@onready var animation_player: AnimationPlayer = $"../Elevator/AnimationPlayer"
@onready var timer: Timer = $"../Timer"
@onready var collision_shape_3d_2: CollisionShape3D = $"../CollisionShape3D2"
@onready var button_collision: CollisionShape3D = $button_collision
@onready var player: CharacterBody3D = $"../../player"
@onready var marker_3d: Marker3D = $"../Marker3D"
@onready var audio_stream_player: AudioStreamPlayer = $"../AudioStreamPlayer"
@onready var creepy_music: AudioStreamPlayer = $"../creepy_music"
@onready var mesh_instance_3d: MeshInstance3D = $"../MeshInstance3D"
@onready var eleavtor_moving: AudioStreamPlayer = $"../eleavtor_moving"
@onready var camera_shake_timer: Timer = $"../camera_shake_timer"


var is_door_open = false
func _ready():
	eleavtor_moving.play()
	creepy_music.play()
	animation_player.play("open_door")
	
	animation_player.seek(0,true)
	animation_player.stop()
	mesh_instance_3d.queue_free()
	LoadingScreen.fade_out.bind().call_deferred()

func interact():
	if is_door_open == false:
		creepy_music.playing = false
		eleavtor_moving.playing = false
		camera_shake_timer.start()
		
		
func _on_timer_timeout() -> void:
	collision_shape_3d_2.disabled =true


func _on_camera_shake_timer_timeout() -> void:
	if player: player.shake_camera(1)
	animation_player.play("open_door")
	audio_stream_player.play()
	timer.start()
		
	is_door_open = true
