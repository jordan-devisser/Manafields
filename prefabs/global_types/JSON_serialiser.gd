extends Node
class_name JSON_Serialiser


var output_dict : Dictionary

func write_json_to_file(filepath : String):
	var file = FileAccess.open(filepath, FileAccess.WRITE)
	var JSON_string = JSON.stringify(output_dict, '\t')
	file.store_line(JSON_string)
	file.close()

func match_state_to_json(state : Match_State, filepath : String):
	# reset the output dict
	output_dict = {}
	output_dict["custom_class"] = "Match_State"
	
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
	var turn_array = []
	for turn in state.game_summary:
		var _turn := turn as Turn # extra judicious type safety?
		turn_array.append(serialise_turn(_turn))
	output_dict["game_summary"] = turn_array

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
	
#	9) active_player : int
	output_dict["active_player"] = state.active_player as int

#	10) order_points_remaining : int
	output_dict["order_points_remaining"] = state.order_points_remaining as int

#	11) MAX_ORDER_POINTS : int	
	output_dict["MAX_ORDER_POINTS"] = state.MAX_ORDER_POINTS as int
	
#	12) pending_attacker_instance_id : String
	output_dict["pending_attacker_instance_id"] = state.pending_attacker_instance_id as String
	
#	13) pending_target_instance_id : String
	output_dict["pending_target_instance_id"] = state.pending_target_instance_id as String
	
#	14) active_player_hit_results : Array[int]
	var hit_results = []
	for result in state.active_player_hit_results:
		hit_results.append(result as int)
	output_dict["active_player_hit_results"] = hit_results

#	15) active_player_break_results : Array[int]
	var break_results = []
	for result in state.active_player_break_results:
		break_results.append(result as int)
	output_dict["active_player_break_results"] = break_results

# 	16) active_player_damage_result : int
	output_dict["active_player_damage_result"] = state.active_player_damage_result as int

#	17) active_player_awaiting_fight_roll : bool
	output_dict["active_player_awaiting_fight_roll"] = state.active_player_awaiting_fight_roll as bool

#	17) active_player_awaiting_shoot_roll : bool
	output_dict["active_player_awaiting_shoot_roll"] = state.active_player_awaiting_shoot_roll as bool
	
#	18) player_army_list : Array[Array[Unit]]
	var p1_army_list = []
	var p2_army_list = []
	
	for unit in state.player_army_list[0]:
		var _unit := unit as Unit
		p1_army_list.append(serialise_unit(_unit))
	
	for unit in state.player_army_list[1]:
		var _unit := unit as Unit
		p2_army_list.append(serialise_unit(_unit))
	
	output_dict["player_army_list"] = [p1_army_list, p2_army_list]

#	17) player_deployment_tray : Array[Array[Unit]]
	var p1_deploy_tray = []
	var p2_deploy_tray = []
	
	for unit in state.player_deployment_tray[0]:
		var _unit := unit as Unit
		p1_deploy_tray.append(serialise_unit(_unit))
	
	for unit in state.player_deployment_tray[1]:
		var _unit := unit as Unit
		p2_deploy_tray.append(serialise_unit(_unit))
	
	output_dict["player_deployment_tray"] = [p1_deploy_tray, p2_deploy_tray]

#	18) player_dead_units_tray : Array[Array[Unit]]
	var p1_dead_tray = []
	var p2_dead_tray = []
	
	for unit in state.player_dead_units_tray[0]:
		var _unit := unit as Unit
		p1_dead_tray.append(serialise_unit(_unit))
	
	for unit in state.player_dead_units_tray[1]:
		var _unit := unit as Unit
		p2_dead_tray.append(serialise_unit(_unit))
	
	output_dict["player_dead_units_tray"] = [p1_dead_tray, p2_dead_tray]

#	19) player_can_deploy : Array[bool]
	output_dict["player_can_deploy"] = [state.player_can_deploy[0] as bool, state.player_can_deploy[1] as bool]
	
#	20) GRID_WIDTH : int
	output_dict["GRID_WIDTH"] = state.GRID_WIDTH as int

#	21) GRID_HEIGHT : int
	output_dict["GRID_HEIGHT"] = state.GRID_HEIGHT as int
	
#	22) grid_array : 2D Array [][]
#		NOTE: The most heavy duty! A 2D Array containing either '0', 'T' or Unit objects that need to be serialised
	var output_grid_arr = []
	for x in range(state.grid_array.size()):
		var y_column = []
		for y in range(state.grid_array[x].size()):
			if state.grid_array[x][y] is int:
				if state.grid_array[x][y] == 0:
					y_column.append(0)
				else:
					assert(false, "ERROR - Found unexpected integer value when serialising grid_array. Value " + str(state.grid_array[x][y]))
			elif state.grid_array[x][y] is String:
				if state.grid_array[x][y] == 'T':
					y_column.append('T')
				else:
					assert(false, "ERROR - Found unexpected string value when serialising grid_array. Value " + str(state.grid_array[x][y]))
			elif state.grid_array[x][y] is Unit:
				y_column.append(serialise_unit(state.grid_array[x][y] as Unit) as Dictionary)
			else:
				assert(false, "ERROR - Found unexpected value when serialising grid_array. Value: " + str(state.grid_array[x][y]))
		output_grid_arr.append(y_column)
	
	output_dict["grid_array"] = output_grid_arr
	
#	23) OBJECTIVES : Array[Vector2] & OBJECTIVE_SIZE : int
	var objectives_array = []
	for objective in state.OBJECTIVES:
		objectives_array.append(serialise_vector(objective) as Dictionary)
	output_dict["OBJECTIVES"] = objectives_array
	output_dict["OBJECTIVE_SIZE"] = state.OBJECTIVE_SIZE as int
	
#	24) PLAYER_DZ_RECT : Array[Array[Vector2]]
	var player_1_rect = []
	for vector in state.PLAYER_DZ_RECT[0]:
		player_1_rect.append(serialise_vector(vector) as Dictionary)
	
	var player_2_rect = []
	for vector in state.PLAYER_DZ_RECT[1]:
		player_2_rect.append(serialise_vector(vector) as Dictionary)
	
	output_dict["PLAYER_DZ_RECT"] = [player_1_rect, player_2_rect]

#	25) TERRAIN_RECTS : Array[Array[Vector2]] - Example [ [ V(0,0), V(1,1) ], [ V(0,0), V(1,1) ] ]
	var terrain_rects = []
	for terrain_array in state.TERRAIN_RECTS:
		var inner_array = []
		for vector in terrain_array:
			inner_array.append(serialise_vector(vector) as Dictionary)
		terrain_rects.append(inner_array)
	output_dict["TERRAIN_RECTS"] = terrain_rects
	
# 	!) FINAL STEP: WRITE SERIALISED JSON TO FILE
	write_json_to_file(filepath)

func serialise_vector(vector : Vector2):
	return {"custom_class" : "Vector2", "x": vector.x, "y": vector.y}

func serialise_turn(turn : Turn):
	var turn_dict = {}
	turn_dict["custom_class"] = "Turn"
	turn_dict["player_index"] = turn.player_index as int
	turn_dict["turn_complete"] = turn.turn_complete as bool
	turn_dict["turn_score"] = turn.turn_score as int
	
	var dead_general_bools = []
	for value in turn.player_general_died_this_turn:
		dead_general_bools.append(value as bool)
	turn_dict["player_general_died_this_turn"] = dead_general_bools
	
	turn_dict["orders"] = []
	
	for order in turn.orders:
		turn_dict["orders"].append(serialise_order(order))
	
	return turn_dict

func serialise_order(order : Order):
	var order_dict = {}
	order_dict["custom_class"] = "Order"
	order_dict["player_index"] = order.player_index as int
	order_dict["cost"] = order.cost as int
	order_dict["receiving_unit_instance_id"] = order.receiving_unit_instance_id as String
	order_dict["receiving_unit_name"] = order.receiving_unit_name as String
	
	if order is Move_Order:
		var move_order := order as Move_Order
		order_dict["custom_subclass"] = "Move_Order"
		order_dict["start_xy"] = serialise_vector(move_order.start_xy) as Dictionary
		order_dict["end_xy"] = serialise_vector(move_order.end_xy) as Dictionary
	elif order is Combat_Order: 
		var combat_order := order as Combat_Order
		order_dict["target_unit_instance_id"] = combat_order.target_unit_instance_id as String
		order_dict["target_unit_name"] = combat_order.target_unit_name as String
		order_dict["target_unit_killed"] = combat_order.target_unit_killed as bool
		order_dict["num_hits"] = combat_order.num_hits as int
		order_dict["num_breaks"] = combat_order.num_breaks as int
		order_dict["total_damage"] = combat_order.total_damage as int
		if order is Fight_Order:
			var fight_order := order as Fight_Order
			order_dict["custom_subclass"] = "Fight_Order"
			order_dict["target_pushed"] = fight_order.target_pushed as bool
		elif order is Shoot_Order:
			var shoot_order := order as Shoot_Order
			order_dict["custom_subclass"] = "Shoot_Order"
	elif order is Ability_Order:
		if order is Warmaster_Order:
			var warmaster_order := order as Warmaster_Order
			order_dict["custom_subclass"] = "Warmaster_Order"
			order_dict["target_unit_instance_id"] = warmaster_order.target_unit_instance_id as String
			order_dict["target_unit_name"] = warmaster_order.target_unit_name as String
			order_dict["start_xy"] = serialise_vector(warmaster_order.start_xy) as Dictionary
			order_dict["end_xy"] = serialise_vector(warmaster_order.end_xy) as Dictionary
		elif order is Wizard_Order:
			var wizard_order := order as Wizard_Order
			order_dict["custom_subclass"] = "Wizard_Order"
			order_dict["targets"] = []
			for target in wizard_order.targets:
				var _target := target as Dictionary
				var target_dict = {}
				target_dict["target_unit_instance_id"] = _target["target_unit_instance_id"] as String
				target_dict["target_unit_name"] = _target["target_unit_name"] as String
				target_dict["start_xy"] = serialise_vector(_target["start_xy"]) as Dictionary
				target_dict["end_xy"] = serialise_vector(_target["end_xy"]) as Dictionary
				order_dict["targets"].append(target_dict)
		elif order is Drummer_Order:
			var drummer_order := order as Drummer_Order
			order_dict["custom_subclass"] = "Drummer_Order"
			order_dict["target_unit_1_instance_id"] = drummer_order.target_unit_1_instance_id as String
			order_dict["target_unit_1_name"] = drummer_order.target_unit_1_name as String
			order_dict["target_unit_1_start_xy"] = serialise_vector(drummer_order.target_unit_1_start_xy) as Dictionary
			order_dict["target_unit_1_end_xy"] = serialise_vector(drummer_order.target_unit_1_end_xy) as Dictionary

			order_dict["target_unit_2_instance_id"] = drummer_order.target_unit_2_instance_id as String
			order_dict["target_unit_2_name"] = drummer_order.target_unit_2_name as String
			order_dict["target_unit_2_start_xy"] = serialise_vector(drummer_order.target_unit_2_start_xy) as Dictionary
			order_dict["target_unit_2_end_xy"] = serialise_vector(drummer_order.target_unit_2_end_xy) as Dictionary
		elif order is Cleric_Order:
			var cleric_order := order as Cleric_Order
			order_dict["custom_subclass"] = "Cleric_Order"
			order_dict["targets"] = []
			for target in cleric_order.targets:
				var _target := target as Dictionary
				var target_dict = {}
				target_dict["target_unit_instance_id"] = _target["target_unit_instance_id"] as String
				target_dict["target_unit_name"] = _target["target_unit_name"] as String
				target_dict["hp_healed"] = serialise_vector(_target["hp_healed"]) as Dictionary
				order_dict["targets"].append(target_dict)
	else:
		assert(false, "ERROR - Could not determine Order subclass type when serialising!")
	
	return order_dict

func serialise_unit(unit : Unit):
	# NOTE ON SERIALISING / DESERIALISING UNITS:
	# To keep it lightweight, only three things are serialised:
	#	1) Instance details - instance_id (String), player_index (int), is_general (bool)
	#	2) State - buff_to_hit (bool), buff_to_break (bool), buff_to_armour (bool), hp_lost (int), grid_xy(Vector2)
	#	3) Unit name String - used to instantiate new Unit from template on deserialisation
	
	var unit_dict = {}
	unit_dict["custom_class"] = "Unit"
	
	# 1) Instance details
	unit_dict["instance_id"] = unit.instance_id as String
	unit_dict["player_index"] = unit.player_index as int
	unit_dict["is_general"] = unit.is_general as bool
	
	# 2) State
	unit_dict["buff_to_hit"] = unit.buff_to_hit as bool
	unit_dict["buff_to_break"] = unit.buff_to_break as bool
	unit_dict["buff_to_armour"] = unit.buff_to_armour as bool
	unit_dict["hp_lost"] = unit.hp_lost as int
	unit_dict["grid_xy"] = serialise_vector(unit.grid_xy) as Dictionary
	
	# 3) Unit Name
	unit_dict["unit_name"] = unit.unit_name as String
	
	return unit_dict
