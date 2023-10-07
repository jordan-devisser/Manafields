extends TileMap

@onready var grid_query = get_node("Grid_Query_Utility")
@onready var terrain_container = get_node("Terrain_Container")

@onready var terrain_placeholder_prefab = preload("res://prefabs/terrain/terrain_placeholder.tscn")

func _process(delta):
	pass

# build game board when match data is first initialised
func _on_event_bus_init_state_ready(init_state):
	# create_terrain(init_state['grid_array'])
	highlight_deployments(init_state['player_1_dz'], init_state['player_2_dz'])
	# highlight_objectives(init_state['objective_coords'])

func create_terrain(grid : Array):
	for x in range(grid.size()):
		for y in range(grid[x].size()):
			if grid[x][y] is String:
				if grid[x][y] == 'x':
					var terrain = terrain_placeholder_prefab.instantiate()
					terrain_container.add_child(terrain)
					terrain.position = grid_query.vector_from_grid_xy(Vector2(x,y))
					grid_query.snap_node_to_grid(terrain)
				
func highlight_deployments(player_1_dz : Dictionary, player_2_dz : Dictionary):
	var player_1_deployment_squares = get_all_squares_in_rect(player_1_dz['top_left'], player_1_dz['bottom_right'])
	var player_2_deployment_squares = get_all_squares_in_rect(player_2_dz['top_left'], player_2_dz['bottom_right'])

	for grid_xy in player_1_deployment_squares:
		set_cell(2, grid_xy, 4, Vector2i(0,0), 0)
	
	for grid_xy in player_2_deployment_squares:
		set_cell(2, grid_xy, 3, Vector2i(0,0), 0)

func highlight_objectives(objective_coords : Array):
	for obj in objective_coords:
		set_cell(3, obj, 5, Vector2i(0,0), 0)

func get_all_squares_in_rect(top_left : Vector2, bottom_right : Vector2):
	var coordinates = []
	
	for x in range(top_left.x, bottom_right.x + 1):
		for y in range(top_left.y, bottom_right.y + 1):
			var grid_xy = Vector2(x, y)
			coordinates.append(grid_xy)
	
	return coordinates
