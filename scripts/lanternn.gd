extends Node3D
var ticker = 0
@onready var inner_light = $OmniLight3D
@export var light_range:float = 5.0
@export var light_energy:float = 1.0
@export var default_fuel = 33
var remaining_fuel_time = 33
var is_lit = false
@onready var counter = $Label3D 
@onready var keybind_tip = $KeybindTip
@onready var ticking = $TickingAudio
@onready var explosion = $ExplosionAudio

var fuel_consumed = false

func _ready() -> void:
	fuel_consumed = false
	remaining_fuel_time = default_fuel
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

@onready var player = $"../player"
func _process(delta: float) -> void:
	if is_lit:
		remaining_fuel_time -= delta
		counter.text = str(floori(remaining_fuel_time))
		if remaining_fuel_time <= 0:
			is_lit = false
			inner_light.hide()
			inner_light.omni_range = 0
			inner_light.light_energy = 0
			inner_light.show()
			if not ticking.playing: ticking.play(1)
			await get_tree().create_timer(5).timeout
			fuel_consumed = true
	elif fuel_consumed:
		remaining_fuel_time -= 0.5
		inner_light.omni_range = pow(1.1, abs(remaining_fuel_time))
		inner_light.light_energy = pow(1.1, abs(remaining_fuel_time))
		counter.text = str(floori(remaining_fuel_time))
		if remaining_fuel_time <= -80:
			player.global_position.y -= 0.2
		if remaining_fuel_time <= -90:
			ticking.stop()
			if not explosion.playing: explosion.play()
			LoadingScreen.fade_in(Color(1,1,1,1))
			await get_tree().create_timer(3).timeout
			get_tree().reload_current_scene()

func _physics_process(delta: float) -> void:
	inner_light.light_energy = 0.5 * sin(ticker) + 1
	ticker += delta

func _input(event):
	if event.is_action_pressed("lantern"):
		keybind_tip.hide()
		toggle_light()
