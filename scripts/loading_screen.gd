extends Control

@onready var background = $Background

func fade_in(with_color = Color(0,0,0,1)):
	self.show()
	var tween = self.create_tween()
	tween.tween_property(background, "color", with_color, 1.0)

	
func fade_out():
	self.create_tween().tween_property(background, "color", Color(0,0,0,0), 1.0)
	await get_tree().create_timer(0.5).timeout
	self.hide()
