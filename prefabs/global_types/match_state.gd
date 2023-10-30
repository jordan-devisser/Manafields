extends Node
class_name Match_State

var is_deploy_loop : bool
var is_priority : bool
var is_game_loop : bool
var is_game_over : bool

var turn_number : int
var player_score : Array = [0, 0] # int
const WIN_CON_POINTS_LEAD : int = 12

var player_general_dead : Array = [false, false] # bool

var player_priority_results : Array = [-1, -1] # int range 1-6
var player_awaiting_priority_roll : Array = [false, false] # bool

var active_player : int # 0 or 1
var order_points_remaining : int
const MAX_ORDER_POINTS : int = 3
var active_player_awaiting_combat_roll : bool = false

var turn_summary : Array
var tick_num : int = 0

var player_deployment_tray : Array = [[], []]

var player_can_deploy : Array = [true, true] # bool

const GRID_WIDTH : int = 31
const GRID_HEIGHT : int = 23

var grid_array : Array
const OBJECTIVES : Array = [Vector2(5, 11), Vector2(15, 11), Vector2(25, 11)]
const PLAYER_DZ_RECT : Array = [
	[Vector2(0, 18), Vector2(30, 22)],
	[Vector2(0, 0), Vector2(30, 4)]
	]

var player_dz_cells : Array = [[], []] # Array of Vector2s

var player_army_list : Array = [[], []] # Array of Unit objects

const TERRAIN_RECTS = [
	[Vector2(1,4), Vector2(3,5)],
	[Vector2(10,6), Vector2(11,7)],
	[Vector2(9,13), Vector2(11,19)],
	[Vector2(19,3), Vector2(21,9)],
	[Vector2(19,15), Vector2(20,16)],
	[Vector2(27,17), Vector2(29,18)]
]

func set_new_match_state(player_1_army_list : Array, player_2_army_list : Array):
	is_deploy_loop = true
	
	turn_number = 0
	player_score.append(0) # init Player 1 score as 0
	player_score.append(0) # init Player 2 score as 0
	
	player_general_dead[0] = false
	player_general_dead[1] = false
	
	active_player = -1
	order_points_remaining = MAX_ORDER_POINTS
	
	turn_summary = []
	
	player_army_list[0] = player_1_army_list
	player_army_list[1] = player_2_army_list
	
	player_deployment_tray[0] = player_army_list[0]
	player_deployment_tray[1] = player_army_list[1]
	
	player_can_deploy[0] = true
	player_can_deploy[1] = true
	
	grid_array = init_new_grid()
	
	player_dz_cells[0] = get_all_cells_in_rect(PLAYER_DZ_RECT[0][0], PLAYER_DZ_RECT[0][1])
	player_dz_cells[1] = get_all_cells_in_rect(PLAYER_DZ_RECT[1][0], PLAYER_DZ_RECT[1][1])

func get_deep_copy():
	var copy = Match_State.new()
	
	copy.is_deploy_loop = is_deploy_loop
	copy.is_priority = is_priority
	copy.is_game_loop = is_game_loop
	copy.is_game_over = is_game_over
	
	copy.turn_number = turn_number
	copy.player_score = player_score.duplicate(true)
	
	
	copy.player_general_dead = player_general_dead.duplicate(true)

	copy.player_priority_results = player_priority_results.duplicate(true)
	copy.player_awaiting_priority_roll = player_awaiting_priority_roll.duplicate(true)

	copy.active_player = active_player
	copy.order_points_remaining = order_points_remaining
	
	copy.active_player_awaiting_combat_roll = active_player_awaiting_combat_roll

	copy.turn_summary = turn_summary.duplicate(true)
	copy.tick_num = tick_num

	copy.player_deployment_tray = player_deployment_tray.duplicate(true)

	copy.player_can_deploy = player_can_deploy.duplicate(true)
	
	copy.grid_array = grid_array.duplicate(true)
	
	copy.player_dz_cells = player_dz_cells.duplicate(true)

	copy.player_army_list = player_army_list.duplicate(true)
	
	return copy
	
func init_new_grid():
	var grid = []
	
	# build 2D array representing game grid
	for i in range(GRID_WIDTH):
		var y_column = []
		for j in range(GRID_HEIGHT):
			y_column.append(0)
		grid.append(y_column)
	
	# mark terrain (with: 'x')
	for terrain in TERRAIN_RECTS:
		var cells_in_rect = get_all_cells_in_rect(terrain[0], terrain[1])
		for cell in cells_in_rect:
			var x = cell.x
			var y = cell.y
			grid[x][y] = 'T'
	
	return grid

func get_all_cells_in_rect(top_left : Vector2, bottom_right : Vector2):
	var cells = []
	
	for x in range(top_left.x, bottom_right.x + 1):
		for y in range(top_left.y, bottom_right.y + 1):
			var cell = Vector2(x, y)
			cells.append(cell)
	
	return cells

