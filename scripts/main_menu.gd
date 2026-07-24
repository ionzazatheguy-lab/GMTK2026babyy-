extends Node3D

@onready var elevator = $elevator
@onready var camera = $Camera3D
@onready var ui = $UI

var intro_tween

func display_everything():
	camera.global_position = Vector3(0, 1, 0)
	elevator.get_node("button").interact()
	ui.show()
	
func _ready():
	ui.hide()
	camera.current = true
	#elevator.get_node("creepy_music").play()
	intro_tween = self.create_tween()
	intro_tween.tween_property(camera, "global_position", Vector3(0, 1, 0), 10.0)
	intro_tween.tween_callback(display_everything.bind())

func _input(event):
	if event.is_pressed():
		intro_tween.kill()
		display_everything()


func _on_button_pressed() -> void:
	ui.hide()
	create_tween().tween_property(camera, "global_position", Vector3(0, 1.5, elevator.global_position.z), 1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SPRING)
	await get_tree().create_timer(1.25).timeout
	LoadingScreen.fade_in()
	await get_tree().create_timer(1).timeout
	get_tree().change_scene_to_file("res://floors/first_floor.tscn")
	pass
