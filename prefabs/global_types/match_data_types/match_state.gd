extends Node
class_name Match_State

# game phase variables
var is_deploy_loop : bool
var is_priority : bool
var is_game_loop : bool
var is_game_over : bool

var scenario : Scenario_Data

var game_summary : Array = [] # Array of Turn objects
var events_last_turn : Array = [] # Array of Event objects
var events_this_turn : Array = [] # Array of Event objects
var tick_num : int = 0 # ticks up each time state has changed for any reason (for clients to compare with server)

var player_score : Array = [0, 0] # int
var player_general_dead : Array = [false, false] # bool

var prio_winner : int
var player_priority_results : Array = [-1, -1] # int range 1-6
var player_awaiting_priority_roll : Array = [false, false] # bool

var active_player : int # 0 or 1
var order_points_remaining : int

var pending_combat_data : Pending_Combat_Data = null # Pending_Melee_Data / Pending_Shoot_Data

var player_army_list : Array = [] # Array containing two Army_List objects
var player_deployment_tray : Array = [[], []] # Array containing two Arrays of Unit objects
var player_dead_units_tray : Array = [[], []] # Array containing two Arrays of Unit objects
var player_can_deploy : Array = [true, true] # bool

var grid_array : Array

var MAX_ORDER_POINTS : int = 3
const WIN_CON_POINTS_LEAD : int = 12

func set_new_match_state(scenario_name : String, player_1_army_list : Army_List, player_2_army_list : Army_List):
	# TO-DO: ACTUALLY CHECK SCENARIO TYPE
	scenario = Scenario_The_Clearing.new()

	is_deploy_loop = true
	
	player_score.append(0) # init Player 1 score as 0
	player_score.append(0) # init Player 2 score as 0
	
	player_general_dead[0] = false
	player_general_dead[1] = false
	
	active_player = -1
	order_points_remaining = MAX_ORDER_POINTS
	
	game_summary = []
	
	player_army_list = []
	player_army_list.append(player_1_army_list)
	player_army_list.append(player_2_army_list)
	
	player_deployment_tray[0] = player_army_list[0].get_all_units().duplicate(true)
	player_deployment_tray[1] = player_army_list[1].get_all_units().duplicate(true)
	
	player_can_deploy[0] = true
	player_can_deploy[1] = true
	
	grid_array = scenario.init_grid()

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
	
	copy.pending_combat_data = pending_combat_data # DANGEROUS - PASSED BY REFERENCE

	copy.scenario = scenario # DANGEROUS - PASSED BY REFERENCE

	copy.game_summary = game_summary.duplicate(true)
	copy.tick_num = tick_num

	copy.player_deployment_tray = player_deployment_tray.duplicate(true)

	copy.player_can_deploy = player_can_deploy.duplicate(true)
	
	copy.grid_array = grid_array.duplicate(true)

	copy.player_army_list = player_army_list.duplicate(true)
	
	return copy


