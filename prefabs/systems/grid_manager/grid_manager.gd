extends TileMap

@onready var grid_query = get_node("Grid_Query_Utility")
@onready var units_container = get_node("Units_Container")
@onready var unit_prefab = preload("res://prefabs/units/unit_prefab.tscn")

const DEPLOYMENT_HIGHLIGHT_LAYER_ID = 2
const PLAYER_1_DEPLOYMENT_TILE_ID = 4
const PLAYER_2_DEPLOYMENT_TILE_ID = 3

var initialised : bool = false

func _process(delta):
	pass

# build game board when match data is first initialised
func _on_event_bus_state_ready(state : Match_State):
	if initialised == false:
		highlight_deployments(state.PLAYER_1_DZ, state.PLAYER_2_DZ)
		initialised = true
	
	redraw_all_units(state.grid_array)

func redraw_all_units(grid_array : Array):
	# STEP 1: Destroy all units
	for unit in units_container.get_children():
		unit.queue_free()
	
	# STEP 2: Redraw all units from grid array data model
	for x in range(grid_array.size()):
		for y in range(grid_array[x].size()):
			if grid_array[x][y] is Unit:
				create_unit_from_data(grid_array[x][y], Vector2(x, y))

func create_unit_from_data(unit_data : Unit, grid_xy : Vector2):
	# STEP 1: Instantiate unit prefab, set its Sprite, pass its state into it
	var unit = unit_prefab.instantiate()
	unit.init_unit(unit_data.unit_name, unit_data.is_general, unit_data.buff_to_hit, unit_data.buff_to_break, unit_data.buff_to_armour, unit_data.hp_lost)
	
	# STEP 2: Place it at correct coordinates
	# STEP 3: Add it as child of Units_Container node
	unit.position = grid_query.vector_from_grid_xy(grid_xy)
	grid_query.snap_node_to_grid(unit)
	units_container.add_child(unit)

func highlight_deployments(player_1_dz : Array, player_2_dz : Array):
	var player_1_deployment_squares = get_all_cells_in_rect(player_1_dz[0], player_1_dz[1])
	var player_2_deployment_squares = get_all_cells_in_rect(player_2_dz[0], player_2_dz[1])

	for grid_xy in player_1_deployment_squares:
		set_cell(DEPLOYMENT_HIGHLIGHT_LAYER_ID, grid_xy, PLAYER_1_DEPLOYMENT_TILE_ID, Vector2i(0,0), 0)
	
	for grid_xy in player_2_deployment_squares:
		set_cell(DEPLOYMENT_HIGHLIGHT_LAYER_ID, grid_xy, PLAYER_2_DEPLOYMENT_TILE_ID, Vector2i(0,0), 0)

func get_all_cells_in_rect(top_left : Vector2, bottom_right : Vector2):
	var cells = []
	
	for x in range(top_left.x, bottom_right.x + 1):
		for y in range(top_left.y, bottom_right.y + 1):
			var cell = Vector2(x, y)
			cells.append(cell)
	
	return cells

