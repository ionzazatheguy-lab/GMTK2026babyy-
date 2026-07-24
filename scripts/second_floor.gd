extends Node3D
@onready var door_light: SpotLight3D = $door_light
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var book_shelf_fall: AudioStreamPlayer3D = $book_shelf_fall
@onready var second_door: StaticBody3D = $floor2/Door/door_anchor/StaticBody3D
@onready var woman_crying: AudioStreamPlayer3D = $woman_crying/woman_crying
@onready var horror: AudioStreamPlayer = $ticket_recieved/horror
@onready var angry_knocking: AudioStreamPlayer3D = $to_elevator/angry_knocking
@onready var after_ticket_timer: Timer = $ticket_recieved/after_ticket_timer
@onready var first_door: StaticBody3D = $Door/door_anchor/StaticBody3D
var has_book_fallen = false
var second_door_openend = false
var has_woman_cried = false
var has_recieved_ticket = false
var has_had_knocking = false
var horror_default_volume_db: float = 0.0
var horror_tween: Tween
@export var normal_energy: float = 1.2
@export var min_flicker_energy: float = 0.0
@export var max_flicker_energy: float = 1.2
@export var min_gap: float = 0.5
@export var max_gap: float = 1
@export var flicker_count_min: int = 3
@export var flicker_count_max: int = 8
@export var min_flicker_time: float = 0.03
@export var max_flicker_time: float = 0.09
@export var horror_fade_in_time: float = 1.5
@export var horror_fade_out_time: float = 4
func _ready() -> void:
	
	animation_player.play("bookshelf_fall")
	
	animation_player.seek(0,true)
	animation_player.stop()
	
	randomize()
	if door_light:
		door_light.light_energy = normal_energy
		loop()
	
	horror_default_volume_db = horror.volume_db
func loop() -> void:
	var wait_time = randf_range(min_gap, max_gap)
	await get_tree().create_timer(wait_time).timeout
	await do_flicker_burst()
	loop()
func do_flicker_burst() -> void:
	var flickers = randi_range(flicker_count_min, flicker_count_max)
	for i in flickers:
		door_light.light_energy = randf_range(min_flicker_energy, max_flicker_energy)
		await get_tree().create_timer(randf_range(min_flicker_time, max_flicker_time)).timeout
	door_light.light_energy = normal_energy
func _on_room_2_enter_body_entered(body: Node3D) -> void:
	
	if has_book_fallen == false:
		first_door.interact()
		animation_player.play("bookshelf_fall")
		print("hello there")
		has_book_fallen = true
func _on_room_3_scare_body_entered(body: Node3D) -> void:
	if second_door_openend == false:
		second_door_openend = true
		second_door.interact()
	if has_recieved_ticket == true:
		fade_in_horror()
func _on_area_3d_body_entered(body: Node3D) -> void:
	if has_woman_cried == false:
		has_woman_cried = true
		woman_crying.play()
func _on_ticket_recieved_body_entered(body: Node3D) -> void:
	if has_recieved_ticket == false:
		
		has_recieved_ticket = true
func _on_to_elevator_body_entered(body: Node3D) -> void:
	if has_had_knocking == false and has_recieved_ticket == true:
		
		has_had_knocking = true
		angry_knocking.play()
func _on_room_4_scare_end_body_entered(body: Node3D) -> void:
	fade_out_horror()
func fade_in_horror() -> void:
	if horror_tween:
		horror_tween.kill()
	
	horror.volume_db = -80.0
	horror.play()
	
	horror_tween = create_tween()
	horror_tween.tween_property(horror, "volume_db", horror_default_volume_db, horror_fade_in_time)
func fade_out_horror() -> void:
	if horror_tween:
		horror_tween.kill()
	
	horror_tween = create_tween()
	horror_tween.tween_property(horror, "volume_db", -80.0, horror_fade_out_time)
	horror_tween.tween_callback(func(): horror.playing = false)
