extends Node3D

# maze_grid is a 2d array filled with integers representing column states
# default states are 0 = floor, 1 = column and -1 for OOB
var maze_grid = []
@onready var maze_grid_map = $GridMap
var directions = [0,1,2,3]
var item_spawn_locations = []
var table_scene = preload("res://assets/scenes/table.tscn")
var keycard_scene = preload("res://assets/scenes/key_card.tscn")

func generate_maze(width = 11, height = 11):
	maze_grid.clear()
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
var width = 21
var height = 21
var walls = [width + 1, height + 1, width + 1, height + 1]

func spawn_items(offset):
	# From the possible locations we pick one
	var spawn_at = item_spawn_locations.pick_random()
	#var table = table_scene.instantiate()

	maze_grid_map.set_cell_item(Vector3i(spawn_at.x - offset, 0, spawn_at.y), 2)
	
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
	
func _ready():
	initialize_floor()
