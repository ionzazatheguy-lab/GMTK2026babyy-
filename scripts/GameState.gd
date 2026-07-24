extends Node

var player_rotation = Vector3.ZERO
var player_rotation_y = 0.0

var keys: Array[String] = []

func add_key(id:String):
	keys.append(id)
func has_key(id:String):
	return id in keys
