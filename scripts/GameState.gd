extends Node

var player_rotation = Vector3.ZERO
var player_rotation_y = 0.0

var mouse_sensitivity: float = 0.15
var master_volume: float = 1.0

var keys: Array[String] = []

func add_key(id:String):
	keys.append(id)
func has_key(id:String):
	return id in keys

func set_mouse_sensitivity(value: float) -> void:
	mouse_sensitivity = value

func set_master_volume(value: float) -> void:
	master_volume = value
	var bus_idx := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(bus_idx, value <= 0.0)
	if value > 0.0:
		AudioServer.set_bus_volume_db(bus_idx, linear_to_db(value))
