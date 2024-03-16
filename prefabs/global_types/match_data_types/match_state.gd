extends Node
class_name Match_State

# game phase variables
var is_deploy_loop : bool = false
var is_priority : bool = false
var is_game_loop : bool = false
var is_game_over : bool = false

var scenario : Scenario_Data = null

var player_data : Array = [] # Array containing two Player_Data objects

var game_summary : Array = [] # Array of Turn objects
var tick_num : int = 0 # ticks up each time state has changed for any reason (for clients to compare with server)

var events_last_turn : Array = [] # Array of Event objects
var events_this_turn : Array = [] # Array of Event objects

var player_score : Array = [0, 0] # int
var player_general_dead : Array = [false, false] # bool

var active_player : int = -1 # 0 or 1, -1 during deployment/priority/game-over
var order_points_remaining : int = -1

var pending_combat_data : Pending_Combat_Data = null # Pending_Melee_Data / Pending_Shoot_Data

var grid_array : Array

var next_instance_id : int = 0

const MAX_ORDER_POINTS : int = 3
const FIRST_TURN_ORDER_POINTS : int = 2
const WIN_CON_POINTS_LEAD : int = 12

const STARTING_MORALE : int = 0
const MORALE_PER_KILL : int = 1
const MAX_MORALE : int = 5

func set_new_match_state(scenario_name : String, player_1_army_list : Army_List, player_2_army_list : Army_List):
	if scenario_name == "the_clearing":
		scenario = Scenario_The_Clearing.new()
	elif scenario_name == "the_tombstones":
		scenario = Scenario_The_Tombstones.new()
	elif scenario_name == "the_ritual_grounds":
		scenario = Scenario_The_Ritual_Grounds.new()
	elif scenario_name == "the_crucible":
		scenario = Scenario_The_Crucible.new()
	elif scenario_name == "the_temple":
		scenario = Scenario_The_Temple.new()
	elif scenario_name == "the_prison":
		scenario = Scenario_The_Prison.new()

	is_deploy_loop = true

	# TO-DO: SERVER-SIDE VALIDATION OF ARMY LISTS
	player_data = []
	player_data.append(Player_Data.new(0, player_1_army_list))
	player_data.append(Player_Data.new(1, player_2_army_list))
	
	grid_array = scenario.init_grid()

func get_deep_copy(): # THIS WHOLE METHOD IS HACKY AND DANGEROUS BC CUSTOM CLASSES PASSED BY REFERENCE
	var copy = Match_State.new()
	
	copy.is_deploy_loop = is_deploy_loop
	copy.is_priority = is_priority
	copy.is_game_loop = is_game_loop
	copy.is_game_over = is_game_over
	
	copy.scenario = scenario

	copy.player_data = player_data.duplicate(true)

	copy.game_summary = game_summary.duplicate(true)
	copy.tick_num = tick_num

	copy.events_last_turn = events_last_turn.duplicate(true)
	copy.events_this_turn = events_this_turn.duplicate(true)

	copy.active_player = active_player
	copy.order_points_remaining = order_points_remaining
	
	copy.pending_combat_data = pending_combat_data

	copy.grid_array = grid_array.duplicate(true)

	return copy


