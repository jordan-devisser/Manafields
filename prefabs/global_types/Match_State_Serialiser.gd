extends RefCounted
class_name Match_State_Serialiser

static var flip_board : bool = false

# TOP-LEVEL SERIALISATION / DESERIALISATION

static func match_state_to_dict(state : Match_State, _flip_board : bool) -> Dictionary:
	flip_board = _flip_board
	
	var output = {}
	output["custom_class"] = "Match_State"

	output["is_deploy_loop"] = state.is_deploy_loop as bool
	output["is_priority"] = state.is_priority as bool
	output["is_game_loop"] = state.is_game_loop as bool
	output["is_game_over"] = state.is_game_over as bool

	if state.scenario != null:
		output["scenario"] = scenario_data_to_dict(state.scenario)
	else:
		output["scenario"] = null

	var player_data = []
	for data : Player_Data in state.player_data:
		player_data.append(player_data_to_dict(data))
	output["player_data"] = player_data

	var game_summary = []
	for turn in state.game_summary:
		game_summary.append(turn_to_dict(turn))
	output["game_summary"] = game_summary

	output["tick_num"] = state.tick_num as int

	var events_last_turn = []
	for event in state.events_last_turn:
		events_last_turn.append(event_to_dict(event))
	output["events_last_turn"] = events_last_turn

	var events_this_turn = []
	for event in state.events_this_turn:
		events_this_turn.append(event_to_dict(event))
	output["events_this_turn"] = events_this_turn

	output["player_score"] = [state.player_score[0] as int, state.player_score[1] as int]
	output["player_general_dead"] = [state.player_general_dead[0] as bool, state.player_general_dead[1] as bool]

	output["active_player"] = state.active_player as int
	output["order_points_remaining"] = state.order_points_remaining as int

	if state.pending_combat_data != null:
		output["pending_combat_data"] = pending_combat_data_to_dict(state.pending_combat_data)
	else:
		output["pending_combat_data"] = null

	output["grid_array"] = grid_array_to_dict(state.grid_array) as Array

	output["next_instance_id"] = state.next_instance_id as int

	return output

static func match_state_from_dict(state : Dictionary, _flip_board : bool) -> Match_State:
	flip_board = _flip_board
	
	# "Client" deserialises key-value state back to a native Match_State object
	
	var output : Match_State = Match_State.new()
	
	output.is_deploy_loop = state["is_deploy_loop"] as bool
	output.is_priority = state["is_priority"] as bool
	output.is_game_loop = state["is_game_loop"] as bool
	output.is_game_over = state["is_game_over"] as bool
	
	if state["scenario"] != null:
		output.scenario = scenario_data_from_dict(state["scenario"])
	else:
		output.scenario = null
	
	var player_data = []
	for data in state["player_data"]:
		player_data.append(player_data_from_dict(data))
	output.player_data = player_data

	var game_summary = []
	for turn in state["game_summary"]:
		game_summary.append(turn_from_dict(turn))
	output.game_summary = game_summary
	
	output.tick_num = state["tick_num"] as int
	
	var events_last_turn = []
	for event in state["events_last_turn"]:
		events_last_turn.append(event_from_dict(event))
	output.events_last_turn = events_last_turn

	var events_this_turn = []
	for event in state["events_this_turn"]:
		events_this_turn.append(event_from_dict(event))
	output.events_this_turn = events_this_turn
	
	output.player_score = [ state["player_score"][0], state["player_score"][1] ]
	output.player_general_dead = [ state["player_general_dead"][0], state["player_general_dead"][1] ]
	
	output.active_player = state["active_player"]
	output.order_points_remaining = state["order_points_remaining"]
	
	if state["pending_combat_data"] != null:
		output.pending_combat_data = pending_combat_data_from_dict(state["pending_combat_data"])
	else:
		output.pending_combat_data = null

	output.grid_array = grid_array_from_dict(state["grid_array"])
	
	output.next_instance_id = state["next_instance_id"]
	
	return output

# INTERNAL SERIALISATION OF CUSTOM CLASSES

static func scenario_data_to_dict(data : Scenario_Data) -> Dictionary:
	# Serialise Scenario_Data object to dict

	# TYPES:
	# Scenario_Data
	# Scenario_The_Clearing
	
	# NOTE: Scenario_Data objects are all static, no need to serialise member variables (just the class name)
	
	var output = {}
	
	if data is Scenario_The_Clearing:
		output["custom_class"] = "Scenario_The_Clearing"
	elif data is Scenario_The_Tombstones:
		output["custom_class"] = "Scenario_The_Tombstones"
	elif data is Scenario_The_Ritual_Grounds:
		output["custom_class"] = "Scenario_The_Ritual_Grounds"
		output["current_meteor_index"] = data.current_meteor_index
	elif data is Scenario_The_Crucible:
		output["custom_class"] = "Scenario_The_Crucible"
		output["current_meteor_index"] = data.current_meteor_index
	elif data is Scenario_The_Temple:
		output["custom_class"] = "Scenario_The_Temple"
	elif data is Scenario_The_Prison:
		output["custom_class"] = "Scenario_The_Prison"
	else:
		assert(false, "ERROR - Tried to serialise a Scenario_Data type does that not exist!")
	
	var p1_deployment_squares = []
	for square in data.player_deployment_squares[0]:
		p1_deployment_squares.append(vector_to_dict(square, flip_board))
	
	var p2_deployment_squares = []
	for square in data.player_deployment_squares[1]:
		p2_deployment_squares.append(vector_to_dict(square, flip_board))
	
	output["player_deployment_squares"] = [p1_deployment_squares, p2_deployment_squares]
	
	var objectives = []
	for objective in data.objectives:
		objectives.append(objective_to_dict(objective))
	output["objectives"] = objectives
	
	return output

static func player_data_to_dict(data : Player_Data) -> Dictionary:
	# Serialise Player_Data object to dict
	
	var output = {}
	output["class_name"] = "Player_Data"
	
	output["player_index"] = data.player_index as int
	
	output["faction"] = data.faction as String
	output["army_list"] = army_list_to_dict(data.army_list) as Dictionary
	
	output["score"] = data.score as int
	output["morale"] = data.morale as int
	output["general_dead"] = data.general_dead as bool
	
	output["resigned"] = data.resigned as bool
	
	var deployment_tray = []
	for unit in data.deployment_tray:
		deployment_tray.append(unit_to_dict(unit))
	output["deployment_tray"] = deployment_tray
	
	var dead_unit_tray = []
	for unit in data.dead_unit_tray:
		dead_unit_tray.append(unit_to_dict(unit))
	output["dead_unit_tray"] = dead_unit_tray

	output["num_units"] = data.num_units as int
	
	output["can_deploy"] = data.can_deploy as bool
	
	output["prio_result"] = data.prio_result as int
	output["awaiting_prio"] = data.awaiting_prio as bool
	
	return output

static func turn_to_dict(turn : Turn) -> Dictionary:
	# Serialise Turn object to dict
	
	var output = {}
	output["custom_class"] = "Turn"
	
	output["player_index"] = turn.player_index as int
	
	var orders = []
	for order in turn.orders:
		orders.append(order_to_dict(order))
	output["orders"] = orders
	
	output["turn_complete"] = turn.turn_complete as bool
	output["turn_score"] = turn.turn_score as int
	
	output["player_general_died_this_turn"] = [turn.player_general_died_this_turn[0], turn.player_general_died_this_turn[1]]
	
	return output

static func event_to_dict(event : Event) -> Dictionary:
	# Serialise Event object to dict
	
	var output = {}
	
	if event is Unit_Died_Event:
		output["custom_class"] = "Unit_Died_Event"
		output["died_pos"] = vector_to_dict(event.died_pos, flip_board)
	elif event is Unit_Fought_Event:
		output["custom_class"] = "Unit_Fought_Event"
		output["target_pos"] = vector_to_dict(event.target_pos, flip_board)
	elif event is Unit_Shot_Event:
		output["custom_class"] = "Unit_Shot_Event"
		output["target_pos"] = vector_to_dict(event.target_pos, flip_board)
	elif event is Unit_Damaged_Event:
		output["custom_class"] = "Unit_Damaged_Event"
		output["damage_amount"] = event.damage_amount as int
	elif event is Unit_Moved_Event:
		output["custom_class"] = "Unit_Moved_Event"
		output["start_pos"] = vector_to_dict(event.start_pos, flip_board)
		output["end_pos"] = vector_to_dict(event.end_pos, flip_board)
	elif event is Unit_Healed_Event:
		output["custom_class"] = "Unit_Healed_Event"
		output["healing_amount"] = event.healing_amount as int
	elif event is Unit_Zombified_Event:
		output["custom_class"] = "Unit_Zombified_Event"
		output["zombie_instance_id"] = event.zombie_instance_id as String
	else:
		assert(false, "ERROR - Tried to serialise an Event object type does that not exist!")
	
	if event is Unit_State_Event:
		output["unit_instance_id"] = event.unit_instance_id as String
	
	return output

static func pending_combat_data_to_dict(data : Pending_Combat_Data) -> Dictionary:
	# Serialise Pending_Combat_Data object to dict
	
	var output = {}
	
	if data is Pending_Melee_Data:
		output["custom_class"] = "Pending_Melee_Data"
	elif data is Pending_Shoot_Data:
		output["custom_class"] = "Pending_Shoot_Data"
	else:
		assert(false, "ERROR - Tried to serialise a Pending_Combat_Data object type does that not exist!")
	
	output["attacking_player_id"] = data.attacking_player_id as int
	
	output["attacker_instance_id"] = data.attacker_instance_id as String
	output["target_instance_id"] = data.target_instance_id as String
	
	output["buff_to_hit"] = data.buff_to_hit as bool
	output["buff_to_break"] = data.buff_to_break as bool
	output["buff_to_armour"] = data.buff_to_armour as bool
	
	output["to_hit_target"] = data.to_hit_target as int
	output["to_break_target"] = data.to_break_target as int
	output["damage_per_dice"] = data.damage_per_dice as int
	
	var to_hit_results = []
	for result in data.to_hit_results:
		to_hit_results.append(result)
	output["to_hit_results"] = to_hit_results
	
	var to_break_results = []
	for result in data.to_break_results:
		to_break_results.append(result)
	output["to_break_results"] = to_break_results
	
	output["total_damage"] = data.total_damage as int

	output["num_auto_6_to_hit"] = data.num_auto_6_to_hit
	output["num_auto_6_to_break"] = data.num_auto_6_to_break
	
	return output

static func grid_array_to_dict(grid : Array) -> Array:
	var output = []
	
	for x in range(grid.size()):
		var y_column = []
		for y in range(grid[x].size()):
			if grid[x][y] in [0]:
				y_column.append(0)
			elif grid[x][y] in ["BT"]:
				y_column.append("BT")
			elif grid[x][y] in ["OT"]:
				y_column.append("OT")
			elif grid[x][y] is Unit:
				y_column.append(unit_to_dict(grid[x][y]))
			else:
				assert(false, "ERROR - Attempted to serialise a cell from grid_array, but did not recognise value!")
		output.append(y_column)
	
	return output

static func army_list_to_dict(list : Army_List) -> Dictionary:
	# Serialise Army_List object to dict
	
	var output = {}
	output["custom_class"] = "Army_List"
	
	output["player_index"] = list.player_index as int
	output["faction"] = list.faction as String
	
	output["total_points"] = list.total_points as int
	
	output["general"] = unit_to_dict(list.general)
	
	var heroes = []
	for hero in list.heroes:
		heroes.append(unit_to_dict(hero))
	output["heroes"] = heroes
	
	var troops = []
	for troop in list.troops:
		troops.append(unit_to_dict(troop))
	output["troops"] = troops
	
	return output

static func unit_to_dict(unit : Unit) -> Dictionary:
	# Serialise Unit object to dict
	
	var output = {}
	
	# Common to all Unit objects
	output["player_index"] = unit.player_index as int
	output["instance_id"] = unit.instance_id as String
	output["faction"] = unit.faction as String
	
	output["hp_lost"] = unit.hp_lost as int
	output["grid_xy"] = vector_to_dict(unit.grid_xy, flip_board)
	
	if unit is Hero_Unit:
		output["is_general"] = unit.is_general as bool
	
	if unit is Zombie_Unit:
		output["custom_class"] = "Zombie_Unit"
	elif unit is Infantry_Level1_Unit:
		output["custom_class"] = "Infantry_Level1_Unit"
	elif unit is Infantry_Level2_Unit:
		output["custom_class"] = "Infantry_Level2_Unit"
	elif unit is Infantry_Level3_Unit:
		output["custom_class"] = "Infantry_Level3_Unit"
	elif unit is Cavalry_Level1_Unit:
		output["custom_class"] = "Cavalry_Level1_Unit"
	elif unit is Cavalry_Level2_Unit:
		output["custom_class"] = "Cavalry_Level2_Unit"
	elif unit is Cavalry_Level3_Unit:
		output["custom_class"] = "Cavalry_Level3_Unit"
	elif unit is Archers_Level1_Unit:
		output["custom_class"] = "Archers_Level1_Unit"
	elif unit is Archers_Level2_Unit:
		output["custom_class"] = "Archers_Level2_Unit"
	elif unit is Archers_Level3_Unit:
		output["custom_class"] = "Archers_Level3_Unit"
	elif unit is Cleric_Unit:
		output["custom_class"] = "Cleric_Unit"
	elif unit is Drummer_Unit:
		output["custom_class"] = "Drummer_Unit"
	elif unit is Wizard_Unit:
		output["custom_class"] = "Wizard_Unit"
	elif unit is Warmaster_Unit:
		output["custom_class"] = "Warmaster_Unit"
	else:
		assert(false, "ERROR - Attempted to serialise Unit object, but concrete type was not recognised!")
	
	return output

static func order_to_dict(order : Order_Type) -> Dictionary:
	# Serialise Order object to dict
	
	var output = {}
	
	# Common to all Order types
	output["player_index"] = order.player_index as int
	output["cost"] = order.cost as int
	
	# Check sub-types (still abstract at this level)
	if order is Multi_Cost_Order:
		output["morale_cost"] = order.morale_cost as int
	elif order is Combat_Order:
		output["attacker_instance_id"] = order.attacker_instance_id as String
		output["attacker_name"] = order.attacker_name as String
		output["target_instance_id"] = order.target_instance_id as String
		output["target_name"] = order.target_name as String
		output["num_hits"] = order.num_hits as int
		output["num_breaks"] = order.num_breaks as int
		output["total_damage"] = order.total_damage as int
		output["target_killed"] = order.target_killed as bool
	elif order is Ability_Order:
		output["receiving_unit_instance_id"] = order.receiving_unit_instance_id as String
		output["receiving_unit_name"] = order.receiving_unit_name as String
	
	# Check concrete types
	if order is Fight_Order:
		output["custom_class"] = "Fight_Order"
	elif order is Shoot_Order:
		output["custom_class"] = "Shoot_Order"
	elif order is Move_Order:
		output["custom_class"] = "Move_Order"
		output["receiving_unit_instance_id"] = order.receiving_unit_instance_id as String
		output["receiving_unit_name"] = order.receiving_unit_name as String
	elif order is Wizard_Order:
		output["custom_class"] = "Wizard_Order"
		output["num_targets"] = order.num_targets as int
	elif order is Warmaster_Order:
		output["custom_class"] = "Warmaster_Order"
		output["target_instance_id"] = order.target_instance_id as String
		output["target_name"] = order.target_name as String
	elif order is Cleric_Order:
		output["custom_class"] = "Cleric_Order"
		output["target_instance_id"] = order.target_instance_id as String
		output["target_name"] = order.target_name as String
		output["num_healed"] = order.num_healed as int
	elif order is Drummer_Order:
		output["custom_class"] = "Drummer_Order"
		
		var target_names = []
		for name in order.target_names:
			target_names.append(name)
		output["target_names"] = target_names
	elif order is March_Order:
		output["custom_class"] = "March_Order"
		output["num_targets"] = order.num_targets as int
		output["morale_cost"] = order.morale_cost as int
	elif order is Undead_Order:
		output["custom_class"] = "Undead_Order"
		output["num_zombies"] = order.num_zombies as int
		output["num_damage"] = order.num_damage as int
	elif order is Orcs_Order:
		output["custom_class"] = "Orcs_Order"
	elif order is Humans_Order:
		output["custom_class"] = "Humans_Order"
	elif order is Elves_Order:
		output["custom_class"] = "Elves_Order"
		
		var target_instance_ids = []
		for id in order.target_instance_ids:
			target_instance_ids.append(id as String)
		output["target_instance_ids"] = target_instance_ids
		
		var target_names = []
		for name in order.target_names:
			target_names.append(name as String)
		output["target_names"] = target_names
	else:
		assert(false, "ERROR - Tried to serialise Order object, but could not recognise concrete type!")
	
	return output

static func objective_to_dict(obj : Objective) -> Dictionary:
	var output = {}
	output["custom_class"] = "Objective"
	
	output["centre_square"] = vector_to_dict(obj.centre_square, flip_board)
	output["controlling_player"] = obj.controlling_player as int
	
	return output

static func vector_to_dict(pos : Vector2, _force_flip : bool) -> Dictionary:
	if _force_flip:
		var new_vector = flip_vector(pos)
		
		return {
			"custom_class": "Vector2",
			"x": new_vector.x,
			"y": new_vector.y
		}
	else:
		return {
			"custom_class": "Vector2",
			"x": pos.x,
			"y": pos.y
		}

# INTERNAL DESERIALISATION OF CUSTOM CLASSES

static func scenario_data_from_dict(dict : Dictionary) -> Scenario_Data:
	var output : Scenario_Data
	
	if dict["custom_class"] == "Scenario_The_Clearing":
		output = Scenario_The_Clearing.new()
	elif dict["custom_class"] == "Scenario_The_Tombstones":
		output = Scenario_The_Tombstones.new()
	elif dict["custom_class"] == "Scenario_The_Ritual_Grounds":
		output = Scenario_The_Ritual_Grounds.new()
		output.current_meteor_index = dict["current_meteor_index"]
	elif dict["custom_class"] == "Scenario_The_Crucible":
		output = Scenario_The_Crucible.new()
		output.current_meteor_index = dict["current_meteor_index"]
	elif dict["custom_class"] == "Scenario_The_Temple":
		output = Scenario_The_Temple.new()
	elif dict["custom_class"] == "Scenario_The_Prison":
		output = Scenario_The_Prison.new()
	else:
		assert(false, "ERROR - Attempted to deserialise Scenario_Data object, but concrete type was not recognised!")
	
	var p1_deployment_squares = []
	for square in dict["player_deployment_squares"][0]:
		p1_deployment_squares.append(vector_from_dict(square, flip_board))
	
	var p2_deployment_squares = []
	for square in dict["player_deployment_squares"][1]:
		p2_deployment_squares.append(vector_from_dict(square, flip_board))
	
	output.player_deployment_squares = [p1_deployment_squares, p2_deployment_squares]
	
	var objectives = []
	for obj in dict["objectives"]:
		objectives.append(objective_from_dict(obj))
	output.objectives = objectives
	
	return output

static func player_data_from_dict(dict : Dictionary) -> Player_Data:
	var player_index = dict["player_index"]
	
	var faction = dict["faction"]
	var army_list = army_list_from_dict(dict["army_list"])
	
	var score = dict["score"]
	var morale = dict["morale"]
	var general_dead = dict["general_dead"]
	
	var resigned = dict["resigned"]
	
	var deployment_tray = []
	for unit in dict["deployment_tray"]:
		deployment_tray.append(unit_from_dict(unit))
	
	var dead_unit_tray = []
	for unit in dict["dead_unit_tray"]:
		dead_unit_tray.append(unit_from_dict(unit))
	
	var num_units = dict["num_units"]

	var can_deploy = dict["can_deploy"]
	
	var prio_result = dict["prio_result"]
	var awaiting_prio = dict["awaiting_prio"]
	
	var output = Player_Data.new(player_index, army_list)
	output.faction = faction
	output.score = score
	output.morale = morale
	output.general_dead = general_dead
	output.resigned = resigned
	output.deployment_tray = deployment_tray
	output.dead_unit_tray = dead_unit_tray
	output.num_units = num_units
	output.can_deploy = can_deploy
	output.prio_result = prio_result
	output.awaiting_prio = awaiting_prio
	
	return output

static func turn_from_dict(dict : Dictionary) -> Turn:
	var player_index = dict["player_index"]
	
	var orders = []
	for order in dict["orders"]:
		orders.append(order_from_dict(order))
	
	var turn_complete = dict["turn_complete"]
	var turn_score = dict["turn_score"]
	
	var player_general_died_this_turn = [ dict["player_general_died_this_turn"][0], dict["player_general_died_this_turn"][1] ]
	
	var output = Turn.new(player_index)
	output.orders = orders
	output.turn_complete = turn_complete
	output.turn_score = turn_score
	output.player_general_died_this_turn = player_general_died_this_turn
	
	return output

static func event_from_dict(dict : Dictionary) -> Event:
	# ASSUMPTION: All events are Unit_State_Events
	
	var output : Event
	var unit_instance_id = dict["unit_instance_id"]
	
	if dict["custom_class"] == "Unit_Died_Event":
		output = Unit_Died_Event.new(unit_instance_id, vector_from_dict(dict["died_pos"], flip_board))
	elif dict["custom_class"] == "Unit_Fought_Event":
		output = Unit_Fought_Event.new(unit_instance_id, vector_from_dict(dict["target_pos"], flip_board))
	elif dict["custom_class"] == "Unit_Shot_Event":
		output = Unit_Shot_Event.new(unit_instance_id, vector_from_dict(dict["target_pos"], flip_board))
	elif dict["custom_class"] == "Unit_Damaged_Event":
		output = Unit_Damaged_Event.new(unit_instance_id, dict["damage_amount"])
	elif dict["custom_class"] == "Unit_Moved_Event":
		output = Unit_Moved_Event.new(unit_instance_id, vector_from_dict(dict["start_pos"], flip_board), vector_from_dict(dict["end_pos"], flip_board))
	elif dict["custom_class"] == "Unit_Healed_Event":
		output = Unit_Healed_Event.new(unit_instance_id, dict["healing_amount"])
	elif dict["custom_class"] == "Unit_Zombified_Event":
		output = Unit_Zombified_Event.new(unit_instance_id, dict["zombie_instance_id"])
	
	return output

static func pending_combat_data_from_dict(dict : Dictionary) -> Pending_Combat_Data:
	var attacking_player_id = dict["attacking_player_id"]
	
	var attacker_instance_id = dict["attacker_instance_id"]
	var target_instance_id = dict["target_instance_id"]
	
	var buff_to_hit = dict["buff_to_hit"]
	var buff_to_break = dict["buff_to_break"]
	var buff_to_armour = dict["buff_to_armour"]
	
	var to_hit_target = dict["to_hit_target"]
	var to_break_target = dict["to_break_target"]
	var damage_per_dice = dict["damage_per_dice"]
	
	var to_hit_results = []
	for result in dict["to_hit_results"]:
		to_hit_results.append(result)
	
	var to_break_results = []
	for result in dict["to_break_results"]:
		to_break_results.append(result)
	
	var total_damage = dict["total_damage"]

	var num_auto_6_to_hit = dict["num_auto_6_to_hit"]
	var num_auto_6_to_break = dict["num_auto_6_to_break"]
	
	var output : Pending_Combat_Data
	
	if dict["custom_class"] == "Pending_Melee_Data":
		output = Pending_Melee_Data.new(attacking_player_id, attacker_instance_id, target_instance_id, buff_to_hit, buff_to_break, buff_to_armour, to_hit_target, to_break_target, damage_per_dice, to_hit_results, to_break_results, total_damage, num_auto_6_to_hit, num_auto_6_to_break)
	elif dict["custom_class"] == "Pending_Shoot_Data":
		output = Pending_Shoot_Data.new(attacking_player_id, attacker_instance_id, target_instance_id, buff_to_hit, buff_to_break, buff_to_armour, to_hit_target, to_break_target, damage_per_dice, to_hit_results, to_break_results, total_damage, num_auto_6_to_hit, num_auto_6_to_break)
	
	return output

static func grid_array_from_dict(dict_array : Array) -> Array:
	# THIS METHOD FLIPS THE GRID (FOR PLAYER 2)
	
	var output = []
	
	for x in range(dict_array.size()):
		var y_column = []
		for y in range(dict_array[x].size()):
			if dict_array[x][y] in [0]:
				y_column.append(0)
			elif dict_array[x][y] in ["BT"]:
				y_column.append("BT")
			elif dict_array[x][y] in ["OT"]:
				y_column.append("OT")
			elif dict_array[x][y] is Dictionary && dict_array[x][y].custom_class in [
				"Infantry_Level1_Unit", "Infantry_Level2_Unit", "Infantry_Level3_Unit",
				"Cavalry_Level1_Unit", "Cavalry_Level2_Unit", "Cavalry_Level3_Unit",
				"Archers_Level1_Unit", "Archers_Level2_Unit", "Archers_Level3_Unit",
			"Warmaster_Unit", "Wizard_Unit", "Drummer_Unit", "Cleric_Unit", "Zombie_Unit"
			]:
				y_column.append(unit_from_dict(dict_array[x][y]))
			else:
				assert(false, "ERROR - Attempted to deserialise a cell from grid_array, but did not recognise value! Value was: " + str(dict_array[x][y]) + " " + str(typeof(dict_array[x][y])))
		output.append(y_column)
	
	# Grid array has been deserialised, now flip (IF FLAGGED)
	if flip_board:
	
		var flipped_output = []
		
		# Iterate over the original in reverse order
		for i in range(output.size() - 1, -1, -1):
			# Get the current row and reverse it
			var row = output[i].duplicate()
			row.reverse()
			
			# Add the reversed row to the new array
			flipped_output.append(row)
		
		return flipped_output
	
	# Otherwise DO NOT flip the board
	return output

static func army_list_from_dict(dict : Dictionary) -> Army_List:
	var player_index = dict["player_index"]
	var faction = dict["faction"]
	
	var total_points = dict["total_points"]
	
	var general = unit_from_dict(dict["general"])
	
	var heroes = []
	for hero in heroes:
		heroes.append(unit_from_dict(hero))
	
	var troops = []
	for troop in troops:
		troops.append(unit_from_dict(troop))
	
	var output = Army_List.new(player_index, faction, general, heroes, troops)
	return output

static func unit_from_dict(dict : Dictionary) -> Unit:
	# Common to all Unit objects
	var player_index = dict["player_index"]
	var instance_id = dict["instance_id"]
	var faction = dict["faction"]
	var hp_lost = dict["hp_lost"]
	var grid_xy = vector_from_dict(dict["grid_xy"], flip_board)
	
	var output : Unit
	
	if dict["custom_class"] in ["Warmaster_Unit", "Wizard_Unit", "Drummer_Unit", "Cleric_Unit"]:
		var is_general = dict["is_general"]
		
		if dict["custom_class"] == "Warmaster_Unit":
			output = Warmaster_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy, is_general)
		elif dict["custom_class"] == "Wizard_Unit":
			output = Wizard_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy, is_general)
		elif dict["custom_class"] == "Drummer_Unit":
			output = Drummer_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy, is_general)
		elif dict["custom_class"] == "Cleric_Unit":
			output = Cleric_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy, is_general)
	
	elif dict["custom_class"] in ["Zombie_Unit"]:
		output = Zombie_Unit.new(player_index, instance_id, hp_lost, grid_xy)
	
	elif dict["custom_class"] in ["Infantry_Level1_Unit", "Infantry_Level2_Unit", "Infantry_Level3_Unit"]:
		if dict["custom_class"] == "Infantry_Level1_Unit":
			output = Infantry_Level1_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy)
		elif dict["custom_class"] == "Infantry_Level2_Unit":
			output = Infantry_Level2_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy)
		elif dict["custom_class"] == "Infantry_Level3_Unit":
			output = Infantry_Level3_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy)
	
	elif dict["custom_class"] in ["Cavalry_Level1_Unit", "Cavalry_Level2_Unit", "Cavalry_Level3_Unit"]:
		if dict["custom_class"] == "Cavalry_Level1_Unit":
			output = Cavalry_Level1_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy)
		elif dict["custom_class"] == "Cavalry_Level2_Unit":
			output = Cavalry_Level2_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy)
		elif dict["custom_class"] == "Cavalry_Level3_Unit":
			output = Cavalry_Level3_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy)
	
	elif dict["custom_class"] in ["Archers_Level1_Unit", "Archers_Level2_Unit", "Archers_Level3_Unit"]:
		if dict["custom_class"] == "Archers_Level1_Unit":
			output = Archers_Level1_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy)
		elif dict["custom_class"] == "Archers_Level2_Unit":
			output = Archers_Level2_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy)
		elif dict["custom_class"] == "Archers_Level3_Unit":
			output = Archers_Level3_Unit.new(player_index, instance_id, faction, hp_lost, grid_xy)
	
	return output

static func order_from_dict(dict : Dictionary) -> Order_Type:
	# Common to all orders:
	var player_index = dict["player_index"]
	var cost = dict["cost"]
	
	var output : Order_Type
	
	if dict["custom_class"] in ["Fight_Order", "Shoot_Order"]:
		var attacker_instance_id = dict["attacker_instance_id"]
		var attacker_name = dict["attacker_name"]
		var target_instance_id = dict["target_instance_id"]
		var target_name = dict["target_name"]
		var num_hits = dict["num_hits"]
		var num_breaks = dict["num_breaks"]
		var total_damage = dict["total_damage"]
		var target_killed = dict["target_killed"]
		
		if dict["custom_class"] == "Fight_Order":
			output = Fight_Order.new(player_index, cost, attacker_instance_id, attacker_name, target_instance_id, target_name, num_hits, num_breaks, total_damage, target_killed)
		elif dict["custom_class"] == "Shoot_Order":
			output = Shoot_Order.new(player_index, cost, attacker_instance_id, attacker_name, target_instance_id, target_name, num_hits, num_breaks, total_damage, target_killed)
	
	elif dict["custom_class"] == "Move_Order":
		var receiving_unit_instance_id = dict["receiving_unit_instance_id"]
		var receiving_unit_name = dict["receiving_unit_name"]
		
		output = Move_Order.new(player_index, cost, receiving_unit_instance_id, receiving_unit_name)
	
	elif dict["custom_class"] in ["Wizard_Order", "Warmaster_Order", "Cleric_Order", "Drummer_Order"]:
		var receiving_unit_instance_id = dict["receiving_unit_instance_id"]
		var receiving_unit_name = dict["receiving_unit_name"]
		
		if dict["custom_class"] == "Wizard_Order":
			var num_targets = dict["num_targets"]
			output = Wizard_Order.new(player_index, cost, receiving_unit_instance_id, receiving_unit_name, num_targets)
			
		elif dict["custom_class"] == "Warmaster_Order":
			var target_instance_id = dict["target_instance_id"]
			var target_name = dict["target_name"]
			output = Warmaster_Order.new(player_index, cost, receiving_unit_instance_id, receiving_unit_name, target_instance_id, target_name)
			
		elif dict["custom_class"] == "Cleric_Order":
			var target_instance_id = dict["target_instance_id"]
			var target_name = ["target_name"]
			var num_healed = ["num_healed"]
			output = Cleric_Order.new(player_index, cost, receiving_unit_instance_id, receiving_unit_name, target_instance_id, target_name, num_healed)
			
		elif dict["custom_class"] == "Drummer_Order":
			var target_names = []
			for name in dict["target_names"]:
				target_names.append(name)
			output = Drummer_Order.new(player_index, cost, receiving_unit_instance_id, receiving_unit_name, target_names)
	
	elif dict["custom_class"] == "March_Order":
		var num_targets = dict["num_targets"]
		var morale_cost = dict["morale_cost"]
		output = March_Order.new(player_index, cost, morale_cost, num_targets)
		
	elif dict["custom_class"] == "Undead_Order":
		var num_zombies = dict["num_zombies"]
		var num_damage = dict["num_damage"]
		output = Undead_Order.new(player_index, cost, num_zombies, num_damage)
		
	elif dict["custom_class"] == "Orcs_Order":
		output = Orcs_Order.new(player_index, cost)
		
	elif dict["custom_class"] == "Humans_Order":
		output = Humans_Order.new(player_index, cost)
		
	elif dict["custom_class"] == "Elves_Order":
		var target_instance_ids = []
		for target in dict["target_instance_ids"]:
			target_instance_ids.append(target)
		
		var target_names = []
		for name in dict["target_names"]:
			target_names.append(name)

		output = Elves_Order.new(player_index, cost, target_instance_ids, target_names)

	return output

static func objective_from_dict(dict : Dictionary) -> Objective:
	var controlling_player = dict["controlling_player"]
	var centre_square = vector_from_dict(dict["centre_square"], flip_board)
	
	var output = Objective.new(centre_square)
	output.controlling_player = controlling_player
	
	return output

static func vector_from_dict(dict : Dictionary, _force_flip : bool) -> Vector2:
	# NOTE: Deserialisation assumes Client / Player 2 status, so all Vector2 values should be flipped during unpacking.
	var vector = Vector2(dict.x, dict.y)
	
	if _force_flip:
		return flip_vector(vector)
	else:
		return vector

# UTILITIES

static func flip_vector(pos : Vector2) -> Vector2:
	# ASSUMPTION: Board size is 23 x 18
	const WIDTH = 22 # takes zero-index into account
	const HEIGHT = 18 # takes zero-index into account

	return Vector2(WIDTH - pos.x, HEIGHT - pos.y)
