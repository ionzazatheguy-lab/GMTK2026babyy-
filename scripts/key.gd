extends StaticBody3D

@export var key_name:String
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

func interact():
	GameState.add_key(key_name)
	audio_stream_player.play()
	await audio_stream_player.finished
	self.queue_free()
