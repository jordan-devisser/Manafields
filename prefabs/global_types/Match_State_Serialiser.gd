extends RefCounted
class_name Match_State_Serialiser

# TOP-LEVEL SERIALISATION / DESERIALISATION

static func match_state_to_dict(state : Match_State) -> Dictionary:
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

static func match_state_from_dict(state : Dictionary) -> Match_State:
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
	else:
		assert(false, "ERROR - Tried to serialise a Scenario_Data type does that not exist!")
	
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
		output["died_pos"] = vector_to_dict(event.died_pos)
	elif event is Unit_Damaged_Event:
		output["custom_class"] = "Unit_Damaged_Event"
		output["damage_amount"] = event.damage_amount as int
	elif event is Unit_Moved_Event:
		output["custom_class"] = "Unit_Moved_Event"
		output["start_pos"] = vector_to_dict(event.start_pos)
		output["end_pos"] = vector_to_dict(event.end_pos)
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
	
	var to_hit_results = []
	for result in data.to_hit_results:
		to_hit_results.append(result)
	output["to_hit_results"] = to_hit_results
	
	var to_break_results = []
	for result in data.to_break_results:
		to_break_results.append(result)
	output["to_break_results"] = to_break_results
	
	output["total_damage"] = data.total_damage as int
	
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
	output["grid_xy"] = vector_to_dict(unit.grid_xy)
	
	if unit is Hero_Unit:
		output["is_general"] = unit.is_general as bool
	
	if unit is Zombie_Unit:
		output["custom_class"] = "Zombie_Unit"
	elif unit is Infantry_Unit:
		output["custom_class"] = "Infantry_Unit"
	elif unit is Cavalry_Unit:
		output["custom_class"] = "Cavalry_Unit"
	elif unit is Archers_Unit:
		output["custom_class"] = "Archers_Unit"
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

static func order_to_dict(order : Order) -> Dictionary:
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
	elif order is Undead_Order:
		output["custom_class"] = "Undead_Order"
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
	
	output["centre_square"] = vector_to_dict(obj.centre_square)
	output["controlling_player"] = obj.controlling_player as int
	
	return output

static func vector_to_dict(pos : Vector2) -> Dictionary:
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
	else:
		assert(false, "ERROR - Attempted to deserialise Scenario_Data object, but concrete type was not recognised!")
	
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
		output = Unit_Died_Event.new(unit_instance_id, vector_from_dict(dict["died_pos"]))
	elif dict["custom_class"] == "Unit_Damaged_Event":
		output = Unit_Damaged_Event.new(unit_instance_id, dict["damage_amount"])
	elif dict["custom_class"] == "Unit_Moved_Event":
		output = Unit_Moved_Event.new(unit_instance_id, vector_from_dict(dict["start_pos"]), vector_from_dict(dict["end_pos"]))
	elif dict["custom_class"] == "Unit_Healed_Event":
		output = Unit_Healed_Event.new(unit_instance_id, dict["healing_amount"])
	elif dict["custom_class"] == "Unit_Zombified_Event":
		output = Unit_Zombified_Event.new(unit_instance_id, dict["zombie_instance_id"])

static func pending_combat_data_from_dict(dict : Dictionary) -> Pending_Combat_Data:
	pass

static func grid_array_from_dict(dict : Dictionary) -> Array:
	pass

static func objective_from_dict(dict : Dictionary) -> Objective:
	pass

static func army_list_from_dict(dict : Dictionary) -> Army_List:
	pass

static func unit_from_dict(dict : Dictionary) -> Unit:
	pass

static func order_from_dict(dict : Dictionary) -> Order:
	pass

static func vector_from_dict(dict : Dictionary) -> Vector2:
	# NOTE: Deserialisation assumes Client / Player 2 status, so all Vector2 values should be flipped during unpacking.
	var vector = Vector2(dict.x, dict.y)
	return flip_vector(vector)

# UTILITIES

static func flip_vector(pos : Vector2) -> Vector2:
	# ASSUMPTION: Board size is 23 x 18
	const WIDTH = 22 # takes zero-index into account
	const HEIGHT = 18 # takes zero-index into account

	return Vector2(WIDTH - pos.x, HEIGHT - pos.y)
