extends Node3D

@onready var elevator = $elevator
@onready var camera = $Camera3D

func _ready():
	elevator.get_node("button").interact()
	#elevator.get_node("creepy_music").play()
	self.create_tween().tween_property(camera, "global_position", Vector3(0, 1, 0), 10.0)


func _on_button_pressed() -> void:
	LoadingScreen.fade_in()
	await get_tree().create_timer(1).timeout
	get_tree().change_scene_to_file("res://floors/first_floor.tscn")
	pass
