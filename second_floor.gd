extends Node3D


@onready var door_light: SpotLight3D = $door_light
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var book_shelf_fall: AudioStreamPlayer3D = $book_shelf_fall
@onready var second_door: StaticBody3D = $floor2/Door/door_anchor/StaticBody3D

@onready var first_door: StaticBody3D = $Door/door_anchor/StaticBody3D

var has_book_fallen = false


@export var normal_energy: float = 1.2
@export var min_flicker_energy: float = 0.0
@export var max_flicker_energy: float = 1.2

@export var min_gap: float = 0.5
@export var max_gap: float = 1

@export var flicker_count_min: int = 3
@export var flicker_count_max: int = 8
@export var min_flicker_time: float = 0.03
@export var max_flicker_time: float = 0.09

func _ready() -> void:
	
	animation_player.play("bookshelf_fall")
	
	animation_player.seek(0,true)
	animation_player.stop()
	
	randomize()
	if door_light:
		door_light.light_energy = normal_energy
		loop()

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
	second_door.interact()
