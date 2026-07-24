extends Node3D
var ticker = 0
@onready var inner_light = $OmniLight3D
@export var light_range:float = 5.0
@export var light_energy:float = 1.0
@export var remaining_fuel_time = 33
var is_lit = false
@onready var counter = $Label3D 
@onready var keybind_tip = $KeybindTip

func _ready() -> void:
	inner_light.omni_range = light_range
	inner_light.light_energy = light_energy
	inner_light.hide()
	keybind_tip.hide()
	counter.text = str(remaining_fuel_time)

func interact():
	$CollisionShape3D.queue_free()
	keybind_tip.show()
	return "lantern"

func toggle_light():
	if remaining_fuel_time <= 0: return
	if is_lit:
		inner_light.hide()
	else:
		inner_light.show()
	is_lit = not is_lit

func _process(delta: float) -> void:
	if is_lit:
		remaining_fuel_time -= delta
		counter.text = str(floori(remaining_fuel_time))
		if remaining_fuel_time <= 0:
			is_lit = false
			inner_light.hide()

func _physics_process(delta: float) -> void:
	inner_light.light_energy = 0.5 * sin(ticker) + 1
	ticker += delta

func _input(event):
	if event.is_action_pressed("lantern"):
		keybind_tip.hide()
		toggle_light()
