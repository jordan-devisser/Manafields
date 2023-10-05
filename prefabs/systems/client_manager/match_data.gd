extends Node2D

@onready var event_bus = get_tree().get_root().get_node("Main").get_node("Event_Bus")

# GAME LOOP state
var turn_number : int = 0
var player_1_score : int = 0
var player_2_score : int = 0
var player_1_general_dead : bool = false
var player_2_general_dead : bool = false

var active_player : int # 0 = player_1, 1 = player_2
var order_points : int = 0
const MAX_ORDER_POINTS = 3

var turn_summary : Array

# DEPLOY LOOP state
var player_1_deployment_tray : Array = []
var player_2_deployment_tray : Array = []

# init_data fields
var grid_array : Array # 2D Array, 'x' = terrain
var objective_coords : Array = [] # Array of Vector2s
var player_1_dz : Dictionary # top-left : Vector2, bottom-right: Vector2
var player_2_dz : Dictionary # top-left : Vector2, bottom-right: Vector2
var player_1_army_list : Dictionary # general : String, heroes : Array, troops : Array
var player_2_army_list : Dictionary # general : String, heroes : Array, troops : Array

func init_game_state(init_data : Dictionary):
	# INIT_DATA SCHEMA:
	#	grid : 2D Array (x = terrain)
	#	objectives : Array of Dicts {x: x, y: y} for center squares
	#	player_1_dz : Dict representing a Rect {x1, y1, x2, y2}
	#	player_2_dz : Dict representing a Rect {x1, y1, x2, y2}
	#	player_1_army_list : Dict {general: String, heroes: Array[Strings], troops: Array[Strings]}
	#	player_2_army_list : Dict {general: String, heroes: Array[Strings], troops: Array[Strings]}
	
	# convert objective positions to Vector2 for native uses
	for pos in init_data['objectives']:
		objective_coords.append(Vector2(pos.x, pos.y))
	
	grid_array = init_data['grid']
	player_1_dz = init_data['player_1_dz']
	
	player_1_dz = {
		'top-left': Vector2(init_data['player_1_dz']['x1'], init_data['player_1_dz']['y1']),
		'bottom-right': Vector2(init_data['player_1_dz']['x2'], init_data['player_1_dz']['y2'])
	}
	player_2_dz = {
		'top-left': Vector2(init_data['player_2_dz']['x1'], init_data['player_2_dz']['y1']),
		'bottom-right': Vector2(init_data['player_2_dz']['x2'], init_data['player_2_dz']['y2'])
	}
	
	player_1_army_list = init_data['player_1_army_list']
	player_2_army_list = init_data['player_2_army_list']
	
	player_1_deployment_tray.append(player_1_army_list['general'])
	player_1_deployment_tray.append(player_1_army_list['heroes'])
	player_1_deployment_tray.append(player_1_army_list['troops'])
	
	player_2_deployment_tray.append(player_2_army_list['general'])
	player_2_deployment_tray.append(player_2_army_list['heroes'])
	player_2_deployment_tray.append(player_2_army_list['troops'])
	
	event_bus.submit_init_state({
		'grid_array' : grid_array,
		'objective_coords' : objective_coords,
		'player_1_dz': player_1_dz,
		'player_2_dz': player_2_dz,
		'player_1_army_list': player_1_army_list,
		'player_2_army_list': player_2_army_list,
		'player_1_deployment_tray': player_1_deployment_tray,
		'player_2_deployment_tray': player_2_deployment_tray
	})
	
	
func update_game_state(new_state : Dictionary):
	# Incremement turn
	# Update player scores
	# Update general_dead status for both players
	# Update active player & order points

	pass

