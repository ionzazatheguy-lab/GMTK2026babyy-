extends AnimatableBody3D
@onready var animation_player: AnimationPlayer = $Elevator/AnimationPlayer
@onready var collision_shape_3d_2: CollisionShape3D = $CollisionShape3D2
@onready var timer: Timer = $Timer
@onready var open: AudioStreamPlayer = $OPEN
@onready var collision_shape_3d: CollisionShape3D = $StaticBody3D/CollisionShape3D
@onready var area_3d: Area3D = $Area3D





func _ready() -> void:
	animation_player.play("open_door")
	collision_shape_3d.disabled = true
	animation_player.seek(0,true)
	animation_player.stop()

func open_door():
	animation_player.play("open_door")
	open.play()
	timer.start()
	


func _on_timer_timeout() -> void:
	
	collision_shape_3d_2.disabled = true





func _on_area_3d_body_entered(body: Node3D) -> void:
	collision_shape_3d.disabled = false
