extends Node3D

var ml = MeshLibrary.new()

func add_block(name, id):
	var block = self.get_node(name)
	
	ml.create_item(id)
	ml.set_item_mesh(id, block.get_node("Mesh").mesh)
	ml.set_item_shapes(id, [block.get_node("Shape").shape])

func build_mesh_lib():
	add_block("Floor", 0)
	add_block("Column", 1)
	add_block("BillboardColumn", 2)
	
	# Apply special transforms to Floor cell
	var transform = ml.get_item_mesh_transform(0)
	var shape = ml.get_item_shapes(0)[0]
	transform.origin.y = -1.4
	
	ml.set_item_mesh_transform(0, transform)
	ml.set_item_shapes(0, [shape, transform])
	ResourceSaver.save(ml, "res://assets/maze_mesh_lib.tres")
	
func _ready():
	build_mesh_lib()
