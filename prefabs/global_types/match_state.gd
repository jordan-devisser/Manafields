extends Node
class_name Match_State

# game phase variables
var is_deploy_loop : bool
var is_priority : bool
var is_game_loop : bool
var is_game_over : bool

var game_summary : Array = [] # Array of Turn objects
var events_last_turn : Array = [] # Array of Event objects
var events_this_turn : Array = [] # Array of Event objects
var tick_num : int = 0 # ticks up each time state has changed for any reason (for clients to compare with server)

var player_score : Array = [0, 0] # int
const WIN_CON_POINTS_LEAD : int = 12

var player_general_dead : Array = [false, false] # bool

var prio_winner : int
var player_priority_results : Array = [-1, -1] # int range 1-6
var player_awaiting_priority_roll : Array = [false, false] # bool

var active_player : int # 0 or 1
var order_points_remaining : int
var MAX_ORDER_POINTS : int = 3

var pending_attacker_instance_id : String
var pending_target_instance_id : String

var active_player_hit_results : Array # Array of integers
var active_player_break_results : Array # Array of integers
var active_player_damage_result : int
var active_player_awaiting_fight_roll : bool = false
var active_player_awaiting_shoot_roll : bool = false

var player_army_list : Array = [[], []] # Array containing two Arrays of Unit objects
var player_deployment_tray : Array = [[], []] # Array containing two Arrays of Unit objects
var player_dead_units_tray : Array = [[], []] # Array containing two Arrays of Unit objects

var player_can_deploy : Array = [true, true] # bool

var GRID_WIDTH : int = 23
var GRID_HEIGHT : int = 19

var grid_array : Array
var OBJECTIVES : Array = [Vector2(3, 9), Vector2(11, 9), Vector2(19, 9)]
var OBJECTIVE_SIZE : int = 2
var PLAYER_DZ_RECT : Array = [
	[Vector2(0, 16), Vector2(22, 18)],
	[Vector2(0, 0), Vector2(22, 2)]
]
	
var TERRAIN_RECTS = [
	[Vector2(1,1), Vector2(2,3)],
	[Vector2(6,5), Vector2(8,6)],
	[Vector2(6,12), Vector2(7,16)],
	[Vector2(15,2), Vector2(16,6)],
	[Vector2(14,12), Vector2(16,13)],
	[Vector2(20,15), Vector2(21,17)]
]

func set_new_match_state(player_1_army_list : Array, player_2_army_list : Array):
	is_deploy_loop = true
	
	player_score.append(0) # init Player 1 score as 0
	player_score.append(0) # init Player 2 score as 0
	
	player_general_dead[0] = false
	player_general_dead[1] = false
	
	active_player = -1
	order_points_remaining = MAX_ORDER_POINTS
	
	game_summary = []
	
	player_army_list[0] = player_1_army_list
	player_army_list[1] = player_2_army_list
	
	player_deployment_tray[0] = player_army_list[0].duplicate(true)
	player_deployment_tray[1] = player_army_list[1].duplicate(true)
	
	player_can_deploy[0] = true
	player_can_deploy[1] = true
	
	grid_array = init_new_grid()

func get_all_player_dz_cells(player_index : int):
	return get_all_cells_in_rect(PLAYER_DZ_RECT[player_index][0], PLAYER_DZ_RECT[player_index][1])

func get_deep_copy():
	var copy = Match_State.new()
	
	copy.is_deploy_loop = is_deploy_loop
	copy.is_priority = is_priority
	copy.is_game_loop = is_game_loop
	copy.is_game_over = is_game_over
	
	copy.player_score = player_score.duplicate(true)
	
	
	copy.player_general_dead = player_general_dead.duplicate(true)

	copy.prio_winner = prio_winner
	copy.player_priority_results = player_priority_results.duplicate(true)
	copy.player_awaiting_priority_roll = player_awaiting_priority_roll.duplicate(true)

	copy.active_player = active_player
	copy.order_points_remaining = order_points_remaining
	
	copy.pending_attacker_instance_id = pending_attacker_instance_id
	copy.pending_target_instance_id = pending_target_instance_id
	
	copy.active_player_hit_results = active_player_hit_results.duplicate(true)
	copy.active_player_break_results = active_player_break_results.duplicate(true)
	copy.active_player_damage_result = active_player_damage_result
	copy.active_player_awaiting_fight_roll = active_player_awaiting_fight_roll
	copy.active_player_awaiting_shoot_roll = active_player_awaiting_shoot_roll

	copy.game_summary = game_summary.duplicate(true)
	copy.tick_num = tick_num

	copy.player_deployment_tray = player_deployment_tray.duplicate(true)

	copy.player_can_deploy = player_can_deploy.duplicate(true)
	
	copy.grid_array = grid_array.duplicate(true)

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

