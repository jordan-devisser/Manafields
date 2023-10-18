extends Node2D

@onready var cell_quadrant_size = get_parent().cell_quadrant_size
@onready var invert_board : bool = get_parent().invert_board

@onready var grid_manager = get_parent()

# IF NOTHING BREAKS, DELETE THIS
#func spawn_at_vector(prefab_path: String, vector: Vector2):
	#var prefab = load(prefab_path).instantiate()
	#prefab.position = vector
	#snap_node_to_grid(prefab)
	#add_child(prefab)
	#return prefab
	
func snap_node_to_grid(node: Node2D):
	# add centering back to x,y for larger sprites
	var new_x = grid_xy_from_vector(node.position).x + 0.5 # <- magic number!
	var new_y = grid_xy_from_vector(node.position).y + 0.5 # <- magic number!
	
	# multiply by grid size to translate coordinates to game space
	node.position = Vector2(new_x, new_y) * cell_quadrant_size

func grid_xy_from_node(node: Node2D):
	var x = floor(node.position.x / cell_quadrant_size)
	var y = floor(node.position.y / cell_quadrant_size)
	return Vector2(x, y)

func grid_xy_from_vector(vector: Vector2):
	var x = floor(vector.x / cell_quadrant_size)
	var y = floor(vector.y / cell_quadrant_size)
	return Vector2(x, y)

func vector_from_grid_xy(grid_xy : Vector2):
	var x = grid_xy.x * cell_quadrant_size
	var y = grid_xy.y * cell_quadrant_size
	return Vector2(x, y)

func grid_xy_from_mouse():
	return grid_xy_from_vector(get_viewport().get_mouse_position())
