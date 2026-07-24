extends StaticBody3D

@onready var elevator_exit: AnimatableBody3D = $"../elevator_exit"
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer


func interact():
	audio_stream_player.play()
	elevator_exit.open_door()
	await audio_stream_player.finished
	self.queue_free()
