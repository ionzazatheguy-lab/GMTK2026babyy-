extends StaticBody3D

@export var key_name = ""
var am_open = false

@onready var animation_player: AnimationPlayer = $"../../AnimationPlayer"
@onready var interact_collision: CollisionShape3D = $CollisionShape3D2
@onready var body_collision: CollisionShape3D = $"../../CollisionShape3D"
@onready var open_audio: AudioStreamPlayer3D = $"../../open_audio"
@onready var close_audio: AudioStreamPlayer3D = $"../../close_audio"

var has_key:bool = false
func _ready() -> void:
	animation_player.play("door_open")
	animation_player.seek(0,true)
	animation_player.stop()
	animation_player.play("key_putin")
	animation_player.seek(0,true)
	animation_player.stop()
	

func interact(): 
	if key_name == "":
		if not am_open:
			open_door()
		else:
			close_door()
		am_open = not am_open
	else:
		for i in GameState.keys:
			if i == key_name:
				has_key = true
				if not am_open:
					open_door()
				else:
					close_door()
				am_open = not am_open
		if has_key == false:
			return "no key"
	
func open_door():
	if key_name != "":
		animation_player.play("key_putin")
		await animation_player.animation_finished
	open_audio.play()
	animation_player.play("door_open")
	body_collision.disabled = true
	
func close_door():
	close_audio.play()
	animation_player.play_backwards("door_open")
	body_collision.disabled = false

# interaction testing
#func _on_body_input_event(_camera: Node, event: InputEvent, event_position: Vector3, _normal: Vector3, _shape_idx: int) -> void:
#	if event.is_pressed():
#		interact()
