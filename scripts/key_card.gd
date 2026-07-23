extends StaticBody3D

@onready var elevator_exit: AnimatableBody3D = $"../elevator_exit"


func interact():
	elevator_exit.open_door()
	self.queue_free()
