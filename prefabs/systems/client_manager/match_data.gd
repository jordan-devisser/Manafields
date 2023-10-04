extends Node2D

# GAME LOOP state
var turn_number : int = 0
var player_1_score : int = 0
var player_2_score : int = 0
var player_1_general_dead : bool = false
var player_2_general_dead : bool = false

var active_player : int # 0 = player_1, 1 = player_2
var order_points : int = 0
const MAX_ORDER_POINTS = 3

# DEPLOY LOOP state
var player_1_deployed : bool = false
var player_2_deployed : bool = false
var player_1_deployment_tray : Dictionary
var player_2_deployment_tray : Dictionary

# init_data fields
var grid_array : Array
var objective_coords : Array = []
var player_1_dz : Dictionary
var player_2_dz : Dictionary
var player_1_army_list : Dictionary
var player_2_army_list : Dictionary

func init_game_state(init_data : Dictionary):
	# INIT_DATA SCHEMA:
	#	grid : 2D Array (x = terrain)
	#	objectives : Array of Dicts {x: x, y: y} for center squares
	#	player_1_dz : Dict representing a Rect {x1, y1, x2, y2}
	#	player_2_dz : Dict representing a Rect {x1, y1, x2, y2}
	#	player_1_army_list : Dict {general: String, heroes: Array[Strings], troops: Array[Strings]}
	#	player_2_army_list : Dict {general: String, heroes: Array[Strings], troops: Array[Strings]}
	
	overwrite_grid(init_data['grid'])
	
	# convert objective positions to Vector2 for native uses
	for pos in init_data['objectives']:
		objective_coords.append(Vector2(pos.x, pos.y))
	
	player_1_dz = init_data['player_1_dz']
	player_2_dz = init_data['player_2_dz']
	player_1_army_list = init_data['player_1_army_list']
	player_2_army_list = init_data['player_2_army_list']
	
func update_game_state(new_state : Dictionary):
	pass
	
func overwrite_grid(new_grid : Array):
	grid_array = new_grid
	
func new_turn():
	# TO-DO: ? write previous turn to game summary
	turn_number += 1
	
	# flip 0 (player_1) to 1 (player_2) or vice versa
	active_player = 1 - active_player
	order_points = MAX_ORDER_POINTS
	
