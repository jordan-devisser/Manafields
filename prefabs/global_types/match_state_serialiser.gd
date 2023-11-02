extends Node
class_name Match_State_Serialiser


#
#		9) active_player : int
#		10) order_points_remaining : int
#		11) MAX_ORDER_POINTS : int
#
#		12) active_player_hit_results : Array[int]
#		13) active_player_break_results : Array[int]
#		14) active_player_awaiting_combat_roll : bool
#
#		15) player_army_list : Array[Array[Unit]]
#		16) player_deployment_tray : Array[Array[Unit]]
#		17) player_dead_units_tray : Array[Array[Unit]]
#			NOTE: These three Array attributes each contain two Arrays, which contain Units that need to be serialised
#		
#		18) player_can_deploy : Array[bool]
#
#		19) GRID_WIDTH : int
#		20) GRID_HEIGHT : int
#
#		21) grid_array : 2D Array [][]
#			NOTE: The most heavy duty! A 2D Array containing either '0', 'T' or Unit objects that need to be serialised
#
#		22) OBJECTIVES : Array[Vector2]
#		23) PLAYER_DZ_RECT : Array[Array[Vector2]]
#			# An Array containing two Arrays, containing Vector2 objects
#		24) TERRAIN_RECTS : Array[Array[Vector2]]
#			# An Array containing multiple Arrays, each of which contain Vector2 objects

var output_dict : Dictionary

func match_state_to_json(state : Match_State, filepath : String):
	# reset the output dict
	output_dict = {}
	
	#1) GAME PHASE VARIABLES
#		- is_deploy_loop : bool
#		- is_priority : bool
#		- is_game_loop : bool
#		_ is_game_over : bool
	output_dict["is_deploy_loop"] = state.is_deploy_loop as bool
	output_dict["is_priority"] = state.is_priority as bool
	output_dict["is_game_loop"] = state.is_game_loop as bool
	output_dict["is_game_over"] = state.is_game_over as bool
	
	#2) game_summary : Array[Turn] - Create game_summary key, with empty Array value, then call serialise() on each Turn object
#			NOTE: Turn objects contain Order objects that will have their contents serialised by the Turn method
	pass

#	3) tick_num : int
	output_dict["tick_num"] = state.tick_num as int
	
#	4) player_score : Array[int]
	output_dict["player_score"] = [state.player_score[0] as int, state.player_score[1] as int]
	
#	5) player_general_dead : Array[bool]
	output_dict["player_general_dead"] = [state.player_general_dead[0] as bool, state.player_general_dead[1] as bool]
	
#	6) prio_winner : int
	output_dict["prio_winner"] = state.prio_winner as int

#	7) player_priority_results : Array[int]
	output_dict["player_priority_results"] = [state.player_priority_results[0] as int, state.player_priority_results[1] as int]

#	8) player_awaiting_priority_roll : Array[bool]
	output_dict["player_awaiting_priority_roll"] = [state.player_awaiting_priority_roll[0] as bool, state.player_awaiting_priority_roll[1] as bool]
	
	
