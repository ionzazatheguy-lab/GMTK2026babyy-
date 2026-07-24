extends CharacterBody3D

@onready var head = $head
@onready var standin_collision = $standin_Collision
@onready var crouching_collision = $crouching_Collision
@onready var crouch_raycast: RayCast3D = $crouch_raycast
@onready var interactable_raycast: RayCast3D = $head/interactable_raycast
@onready var interact_label: Label = $UI/interact_label
@onready var animation_player: AnimationPlayer = $character_model/AnimationPlayer
@onready var walking_audio: AudioStreamPlayer = $walking_audio
@onready var hold_point: Marker3D = $head/hold_point

@onready var sprint_timer: Timer = $timers/sprint_timer
@onready var camera_3d = $head/Camera3D
@onready var cooldown_timer: Timer = $timers/cooldown_timer



@export var current_speed = 3.5

var can_sprint:bool = true
var was_on_floor := false

@export var direction = Vector3.ZERO
@export var current_jump_velocity = 6
@export var recoil_force = 20.0
@export var gravity = 15.0

@export var walking_speed = 3.5

@export var sprinting_speed = 8.0
@export var crouching_speed = 3.0
@export var mouse_sensi = 0.25
@export var lerp_a = 10.0
@export var crouch_depth = -0.5
@export var normal_jump = 7
@export var sprint_jumping = 8.5

var shake_trauma: float = 0.0
var cam_rest_pos: Vector3
var cam_rest_rot: Vector3
var shake_active: bool = false

func _ready():
	rotation.y = GameState.player_rotation_y
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	cam_rest_pos = camera_3d.position
	cam_rest_rot = camera_3d.rotation
	#if interact_label.visible == true:
		#interact_label.visible =  false
		
func _input(event):
	camera_movement(event)
	


func _physics_process(delta):
	apply_gravity(delta)
	
	#crouchingANDsprinting(delta)
	interaction()
	#Jumping()
	walking(delta)

	move_and_slide()

	
func apply_gravity(delta):
	if not is_on_floor():
		velocity += get_gravity() * delta
		
		
func walking(delta):
	var input_dir = Input.get_vector("left", "right", "forward", "backward")
	direction = lerp(direction , transform.basis * Vector3(input_dir.x, 0, input_dir.y).normalized(),delta*lerp_a)
	if direction.length() > 0.1:
		if not walking_audio.playing:
			walking_audio.play()
		#if input_dir.y > 0.1:
			## moving backward -> play Walk animation reversed
			#animation_player.play("Walk", -1, -1.0, true)
		#else:
			## moving forward/strafing -> play normally
			#animation_player.play("Walk", -1, 1.0)
		velocity.x = direction.x * current_speed
		velocity.z = direction.z * current_speed
	else:
		if walking_audio.playing:
			walking_audio.stop()
		#if animation_player.animation_finished:
			#animation_player.play("Idle")
		velocity.x = move_toward(velocity.x, 0, current_speed)
		velocity.z = move_toward(velocity.z, 0, current_speed)
	return input_dir
func Jumping():
	
	if Input.is_action_just_pressed("jump") and is_on_floor():
		
		velocity.y = current_jump_velocity
		
#func update_animation(input_dir):
	#var on_floor = is_on_floor()
	#
	## 1. Event-based one-shots (highest priority, checked first)
	#if on_floor and Input.is_action_just_pressed("jump"):
		#animation_player.play("Jump_Start")
		#was_on_floor = true
		#return
	##if on_floor and not was_on_floor:
		##animation_player.play("Jump_Start", -1, -1.0, true)
		##was_on_floor = on_floor
		##return
#
	#was_on_floor = on_floor
#
	## 2. Still mid one-shot -> don't interrupt
	#var current = animation_player.current_animation
	#if (current == "Jump_Start" or current == "Jump_Land") and animation_player.is_playing():
		#return
#
	## 3. Airborne looping anim
	#if not on_floor:
		#if current != "Jump":
			#animation_player.play("Jump")
		#return
#
	## 4. Grounded movement state
	#if direction.length() > 0.1:
		#if input_dir.y > 0.1:
			#animation_player.play("Walk", -1, -1.0, true)
		#else:
			#animation_player.play("Walk", -1, 1.0)
	#else:
		#animation_player.play("Idle")
#
func crouchingANDsprinting(delta):
	#if Input.is_action_pressed("crouch"):
		#crouching_collision.disabled = false
		#standin_collision.disabled = true
		#current_speed = crouching_speed
		#head.position.y = lerp(head.position.y , 1.8+crouch_depth , delta *lerp_a)
	#elif not crouch_raycast.is_colliding():
		#crouching_collision.disabled = true
		#standin_collision.disabled = false
		#head.position.y = lerp(head.position.y , 1.8 , delta*lerp_a)
	if Input.is_action_pressed("sprint") and can_sprint == true:
		current_speed = sprinting_speed
		if sprint_timer.is_stopped():
			sprint_timer.start()
			print("timer started")
			
		else:
			current_speed = walking_speed
	
func camera_movement(event):
	if event.is_action_pressed("ui_cancel"):  # Escape
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE 
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventMouseMotion:
		rotate_y(deg_to_rad(-event.relative.x * mouse_sensi))
		head.rotate_x(deg_to_rad(-event.relative.y * mouse_sensi))
		head.rotation.x = clamp(head.rotation.x ,deg_to_rad(-65),deg_to_rad(89))

func interaction():
	if interactable_raycast.is_colliding():
		interact_label.visible = true
		if Input.is_action_just_pressed("interact"):
			var interacted_obj = interactable_raycast.get_collider()
			var returnal = await interacted_obj.interact()
			if returnal and returnal == "lantern":
				interacted_obj.reparent(hold_point, false)
				interacted_obj.position = Vector3.ZERO
				interacted_obj.rotation = Vector3.ZERO
				
	else:
		interact_label.visible = false

func _on_sprint_timer_timeout() -> void:
	can_sprint = false
	cooldown_timer.start()
	#print("timer ended on cooldown for 5 sencondd")
	

func _on_cooldown_timer_timeout() -> void:
	#print("cooldown over can sprint now")
	can_sprint = true

func shake_camera(amount: float, decay: float = 6.0, max_offset: Vector3 = Vector3(0.03, 0.08, 0.0), max_rot: float = 0.04) -> void:
	shake_trauma = min(shake_trauma + amount, 1.0)
	if shake_active:
		return  # already shaking, just topped up trauma above

	shake_active = true
	while shake_trauma > 0.0:
		var delta := get_process_delta_time()
		shake_trauma = max(shake_trauma - decay * delta, 0.0)
		var t := shake_trauma * shake_trauma  # squared falloff = punchy jolt, smooth tail

		camera_3d.position = cam_rest_pos + Vector3(
			randf_range(-1.0, 1.0) * max_offset.x,
			randf_range(-1.0, 1.0) * max_offset.y,
			0.0
		) * t
		camera_3d.rotation = cam_rest_rot + Vector3(0.0, 0.0, randf_range(-1.0, 1.0) * max_rot) * t

		await get_tree().process_frame

	camera_3d.position = cam_rest_pos
	camera_3d.rotation = cam_rest_rot
	shake_active = false
