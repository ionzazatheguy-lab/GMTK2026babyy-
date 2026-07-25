extends Node3D  # your level scene node
@onready var light_1: SpotLight3D = $door_light
@onready var light_2: SpotLight3D = $door_light2
@onready var light_3: SpotLight3D = $door_light3
@onready var whispering: AudioStreamPlayer3D = $whispering
@onready var props: Node3D = $invisible_props
@onready var key_card: StaticBody3D = $key_card
@onready var shock: AudioStreamPlayer3D = $shock
@onready var monster: Node3D = $monster
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var player: CharacterBody3D = $player
@onready var jump_scare: Marker3D = $monster/jump_scare
@onready var walk_timer: Timer = $monster/walk_timer
@onready var man_scream_2: AudioStreamPlayer3D = $monster/man_scream2
@onready var monster_scream_2: AudioStreamPlayer = $monster/monster_scream2
@onready var door_3: AnimatableBody3D = $Door3
@onready var bg_music: AudioStreamPlayer = $monster/bg_music



var jumpscare_triggered: bool = false
var fade_rect: ColorRect
var lights: Array[SpotLight3D]
var base_energies: Array[float]
var elevator_exited = false
var ritual_room_entered = false
var key_card_taken = false
var horror_shock_played = false
var chase_scene_started = false

var level_complete: bool = false

@export var flicker_enabled: bool = true
@export var flicker_min: float = 0.3
@export var flicker_max: float = 1.0
@export var flicker_speed: float = 8.0

func _ready() -> void:
	monster.visible = false
	lights = [light_1, light_2, light_3]
	for l in lights:
		base_energies.append(l.light_energy)
	for prop in props.get_children():
		prop.visible = false
		for shape in prop.find_children("*", "CollisionShape3D", true, false):
			shape.disabled = true
	_setup_fade_overlay()
	add_to_group("level_controller")
			
func _process(_delta: float) -> void:
	
	if is_instance_valid(key_card) == false:
		key_card_taken = true
		reveal_props()
		
	if not flicker_enabled:
		return
	for i in lights.size():
		if not is_instance_valid(lights[i]):
			continue
		var n = sin(Time.get_ticks_msec() / 1000.0 * flicker_speed + i * 137.0)
		n += sin(Time.get_ticks_msec() / 1000.0 * flicker_speed * 2.3 + i * 71.0) * 0.5
		n = (n + 1.5) / 3.0
		var mult = lerp(flicker_min, flicker_max, clamp(n, 0.0, 1.0))
		lights[i].light_energy = base_energies[i] * mult
		
func _on_elevator_exited_body_entered(body: Node3D) -> void:
	if elevator_exited == false:
		elevator_exited = true
func _on_ritual_room_body_entered(body: Node3D) -> void:
	if ritual_room_entered == false:
		
		whispering.play()
		ritual_room_entered = true

func reveal_props() -> void:
	for prop in props.get_children():
		prop.visible = true
		for shape in prop.find_children("*", "CollisionShape3D", true, false):
			shape.disabled = false


func _on_key_card_recieved_body_entered(body: Node3D) -> void:
	if key_card_taken == true and horror_shock_played == false:
		horror_shock_played = true
		shock.play()


func _on_chase_scene_body_entered(body: Node3D) -> void:
	if chase_scene_started == false:
		bg_music.play(48)
		door_3.queue_free()
		monster.visible = true
		monster_scream_2.play()
		player.jumpscare_look_back(jump_scare)
		walk_timer.start()
		player.current_speed = 3.5
		chase_scene_started = true
		
func _setup_fade_overlay() -> void:
	var canvas := CanvasLayer.new()
	canvas.layer = 100
	add_child(canvas)
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	canvas.add_child(fade_rect)


func _on_walk_timer_timeout() -> void:
	animation_player.play("monster_walk")


func _on_hurt_box_body_entered(body: Node3D) -> void:
	if body == player and chase_scene_started and not jumpscare_triggered and not level_complete:
		jumpscare_triggered = true
		_do_jumpscare()

func mark_level_complete() -> void:
	level_complete = true

func _do_jumpscare() -> void:
	walk_timer.stop()
	animation_player.stop(true)
	player.controls_disabled = true
	player.jumpscare_move_head_to(jump_scare, monster)
	_hide_lantern()
	bg_music.stop()
	shock.play()
	man_scream_2.play()
	await get_tree().create_timer(1.0).timeout
	await _fade_to_black(2.5)
	get_tree().reload_current_scene()

func _hide_lantern() -> void:
	var lantern = get_tree().get_first_node_in_group("lantern")
	if lantern:
		lantern.visible = false

func _move_player_to_marker(marker: Marker3D, duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(player, "global_position", marker.global_position, duration)
	await tween.finished

	
	
func _fade_to_black(duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(fade_rect, "color:a", 1.0, duration)
	await tween.finished
