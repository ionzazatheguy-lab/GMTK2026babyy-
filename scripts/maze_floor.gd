extends Node3D

# maze_grid is a 2d array filled with integers representing column states
# default states are 0 = floor, 1 = column and -1 for OOB
var maze_grid = []
@onready var maze_grid_map = $GridMap
var directions = [0,1,2,3]
var item_spawn_locations = []
@onready var table = $table2
@onready var keycard = $key_card

@onready var table_hinter = $table2/MeshInstance3D
@onready var elevator_exit = $elevator_exit

@onready var behind_player_audio = $player/AudioStreamPlayer3D
@onready var general_audio = $AudioStreamPlayer
var whisper_timer = 15

func _process(delta):
	table_hinter.rotation.y += delta
	if Input.is_key_pressed(KEY_P):
		initialize_floor()
	whisper_timer -= delta
	if whisper_timer <= 0:
		whisper_timer = randi_range(15, 40)
		behind_player_audio.play()
	
func generate_maze(width = 11, height = 11):
	maze_grid.clear()
	item_spawn_locations.clear()
	var center = Vector2i(round(width / 2.0), round(height / 2.0))
	
	for y in height:
		var placeholder = []
		placeholder.resize(width)
		placeholder.fill(1)
		maze_grid.append(placeholder)
	
	maze_grid[0][center.x] = 0
	carve_maze(Vector2i(center.x, 0), Vector2i(width, height))
	pass

func carve_maze(pos: Vector2i, bounds: Vector2i):
	maze_grid[pos.y][pos.x] = 0
	
	if pos.y > bounds.y / 2:
		if randf() > 0.7:
			item_spawn_locations.push_back(pos)
	
	directions.shuffle()
	var picked_dirs = directions
	for direction in picked_dirs:
		var pos_in_direction = pick_direction(pos, direction, 2)
		
		if safe_lookup(Vector2i(pos_in_direction), bounds) == 1:
			var earlier = pick_direction(pos, direction, 1)
			maze_grid[earlier.y][earlier.x] = 0
			
			carve_maze(pos_in_direction, bounds)

# pick a direction and translaze the Vector2i that way
func pick_direction(current_pos: Vector2i, direction: int, steps: int = 1):
	var new_pos = Vector2i(current_pos.x, current_pos.y)
	
	match direction:
		0: new_pos.y =- steps
		1: new_pos.x += steps
		2: new_pos.y += steps
		3: new_pos.x -= steps
	
	return new_pos

# ensures the lookups don't throw and instead return -1
func safe_lookup(index: Vector2i, bounds: Vector2i):
	if (index.x > bounds.x - 1 or index.x < 0): return -1
	if (index.y > bounds.y - 1 or index.y < 0): return -1
	return maze_grid[index.y][index.x]

var meshlib = load("res://assets/maze_mesh_lib.tres")
var width = 11
var height = 11
var walls = [width + 1, height + 1, width + 1, height + 1]

func spawn_items(offset):
	# From the possible locations we pick one
	item_spawn_locations.shuffle()
	var table_loc = item_spawn_locations.pop_front()
	table.global_position = Vector3((table_loc.x - offset) * 2 + 1, table.global_position.y, table_loc.y * 2 + 1)
	keycard.global_position = Vector3((table_loc.x - offset) * 2 + 1, keycard.global_position.y, table_loc.y * 2 + 1)
	
	if maze_grid_map.get_cell_item(Vector3i(table_loc.x - offset, 0, table_loc.y)):
		print("Impossible solution generated?")
	
	item_spawn_locations.shuffle()
	var elev_loc = item_spawn_locations.pop_back()
	elevator_exit.global_position = Vector3((elev_loc.x - offset) * 2 + 1, elevator_exit.global_position.y, elev_loc.y * 2 + 1)
	

func spawn_entities(offset):
	var bounds = Vector2i(width, height)
	var ok_list = []
	# look at the rows and identify (1-2-1) formations, where shadows could spawn
	for y in range(0, height):
		var row = maze_grid[y]
		var frame_start = 0
		var frame_end = 2
		while frame_end < width:
			var arr = [safe_lookup(Vector2i(frame_start + 1, y - 1), bounds),
			maze_grid[y][frame_start],
			maze_grid[y][frame_start + 1],
			maze_grid[y][frame_end]]

			var ok = arr.all(func(val): return val == 0)

			if ok:
				ok_list.push_back(Vector2i(frame_start + 1, y))
				break
			frame_start += 1
			frame_end += 1
		pass

	ok_list.shuffle()
	for i in clamp(7, 0, ok_list.size()):
		var elem = ok_list[i]
		var area3d = Area3D.new()
		area3d.body_entered.connect(_on_body_enter_area3d.bind())
		
	pass

func _on_body_enter_area3d(body: Node3D):
	if body != player: return
	print("trickery time")
	
	pass

func initialize_floor():
	var offset = round(width / 2.0)
	
	generate_maze(width, height)
	for x in width:
		for y in height:
			maze_grid_map.set_cell_item(Vector3i(x - offset, 0, y), maze_grid[y][x])
			
	var pos = Vector2i(-1 - offset, -1)
	var along_x = true
	
	for i in 4:
		for steps in walls[i]:
			if along_x:
				pos.x += -1 if i > 1 else 1
			else:
				pos.y += -1 if i > 1 else 1
			maze_grid_map.set_cell_item(Vector3i(pos.x, 0, pos.y), 1)
		along_x = not along_x
	maze_grid_map.set_cell_item(Vector3i(0, 0, -1), 0)
	maze_grid_map.set_cell_item(Vector3i(-1, 0, -1), 0)
	
	spawn_items(offset)
	spawn_entities(offset)
	
@onready var player = $player
@onready var notifier = $test/VisibleOnScreenEnabler3D
@onready var shadow = $test/shadow
var true_visible_raycast = RayCast3D.new()

func _ready():
	add_child(true_visible_raycast)
	initialize_floor()
	#$player.hide()
	#$Camera3D.current = true
	

# lurking in the shadows
func _on_visible_on_screen_enabler_3d_screen_entered() -> void:
	true_visible_raycast.global_position = notifier.global_position
	true_visible_raycast.target_position = true_visible_raycast.to_local(player.global_position)
	true_visible_raycast.force_raycast_update()
	
	if true_visible_raycast.is_colliding():
		var collider = true_visible_raycast.get_collider()
		if collider == player:
			var normalized = (player.global_position - shadow.global_position).normalized()
			print(player.global_position)
			print(shadow.global_position)
			print(normalized)
			if normalized.x > normalized.z: normalized = Vector3(1,0,0)
			elif normalized.z > normalized.x: normalized = Vector3(0,0,1)

			var pos = Vector3(shadow.global_position.x, shadow.global_position.y, shadow.global_position.z)
			shadow.create_tween().tween_property(shadow, "global_position", Vector3(pos + normalized * -8), 1.0)
			await get_tree().create_timer(1.0).timeout
			shadow.global_position = pos


func _on_key_card_tree_exited() -> void:
	table_hinter.global_position = Vector3(elevator_exit.global_position.x, table_hinter.global_position.y, elevator_exit.global_position.z)
	pass # Replace with function body.
