extends TileMap

@onready var grid_query = get_node("Grid_Query_Utility")

func _process(delta):
	pass

# build game board when match data is first initialised
func _on_event_bus_init_state_ready(init_state : Match_State):
	highlight_deployments(init_state.PLAYER_1_DZ, init_state.PLAYER_2_DZ)

				
func highlight_deployments(player_1_dz : Array, player_2_dz : Array):
	var player_1_deployment_squares = get_all_cells_in_rect(player_1_dz[0], player_1_dz[1])
	var player_2_deployment_squares = get_all_cells_in_rect(player_2_dz[0], player_2_dz[1])

	for grid_xy in player_1_deployment_squares:
		set_cell(2, grid_xy, 4, Vector2i(0,0), 0)
	
	for grid_xy in player_2_deployment_squares:
		set_cell(2, grid_xy, 3, Vector2i(0,0), 0)

func get_all_cells_in_rect(top_left : Vector2, bottom_right : Vector2):
	var cells = []
	
	for x in range(top_left.x, bottom_right.x + 1):
		for y in range(top_left.y, bottom_right.y + 1):
			var cell = Vector2(x, y)
			cells.append(cell)
	
	return cells
