extends Node2D

enum Phase {AWAITING, MATCH_SETUP, DEPLOY_LOOP, PRIORITY, GAME_LOOP, GAME_OVER}
var phase : Phase = Phase.AWAITING

var local_player_index : int = 0

var context_mode : Context_Mode = null

enum Targetting {NONE, FIGHT, SHOOT, ABILITY}
var target_type : Targetting = Targetting.NONE

var targetting : bool = false
var valid_targets : Array
var target_unit : Unit = null

var currently_rolling : bool = false

var selected_unit : Unit = null

var local_army_list = null
@onready var local_army_list_validator = preload("res://prefabs/systems/client_manager/local_army_list_validator.tscn")

var match_state = null
@onready var server_facade = get_parent().get_node("Server_Facade")
@onready var grid_manager = get_parent().get_node("Grid_Manager")
@onready var ui_manager = get_parent().get_node("UI_Manager")
@onready var event_bus = get_parent().get_node("Event_Bus")

func _ready():
	event_bus.flag_entered_phase_awaiting()

func _process(delta):
	process_finite_state()
	
	# DEBUG - Press Tab to switch hotseat player
	if Input.is_action_just_pressed("ui_focus_next"):
		DEBUG_rotate_hotseat_player()
	# DEBUG - Press Backspace to print a turn summary	
	if Input.is_action_just_pressed("ui_filedialog_up_one_level") && phase == Phase.GAME_LOOP:
		print("DEBUG - REMOVED JSON SERIALISER!")

func process_finite_state():
	if phase == Phase.AWAITING:
		process_phase_awaiting()
	elif phase == Phase.MATCH_SETUP:
		process_phase_match_setup()
	elif phase == Phase.DEPLOY_LOOP:
		process_phase_deploy_loop()
		process_debug_outputs()
	elif phase == Phase.PRIORITY:
		process_phase_priority()
		process_debug_outputs()
	elif phase == Phase.GAME_LOOP:
		process_phase_game_loop()
		process_debug_outputs()
	elif phase == Phase.GAME_OVER:
		# DO GAME OVER STUFF
		pass

func process_debug_outputs():
	var output_str = ""
	
	var current_player = str(local_player_index + 1)
	
	var p1_deployed = "(complete)" if match_state.player_data[0].deployment_tray.size() == 0 else "(waiting)"
	var p2_deployed = "(complete)" if match_state.player_data[1].deployment_tray.size() == 0 else "(waiting)"
	
	var p1_rolled_prio = str(match_state.player_data[0].prio_result) if match_state.player_data[0].awaiting_prio == false else "(SPACE)"
	var p2_rolled_prio = str(match_state.player_data[1].prio_result) if match_state.player_data[1].awaiting_prio == false else "(SPACE)"
	
	var p1_score = str(match_state.player_data[0].score)
	var p2_score = str(match_state.player_data[1].score)

	var p1_morale = str(match_state.player_data[0].morale)
	var p2_morale = str(match_state.player_data[1].morale)

	var tick_num = str(match_state.tick_num)
	var active_player = str(match_state.active_player + 1)
	var order_points = str(match_state.order_points_remaining)
	
	output_str += "CURRENT PLAYER: " + current_player + "\n\n"
	
	if phase == Phase.DEPLOY_LOOP:
		output_str += "\nP2 DEPLOYED: " + p2_deployed + "\nP1 DEPLOYED: " + p1_deployed + "\n"
	elif phase == Phase.PRIORITY:
		output_str += "P2 PRIORITY: " + p2_rolled_prio + "\nP1 PRIORITY: " + p1_rolled_prio + "\n"
		if match_state.player_data[0].awaiting_prio == false && match_state.player_data[1].awaiting_prio == false:
			output_str += "\nPRESS SPACE TO START"
	elif phase == Phase.GAME_LOOP:
		output_str += "[PLAYER 2]\nSCORE: " + p2_score + "\nMORALE: " + p2_morale + "\n\n"
		output_str += "[PLAYER 1]\nSCORE: " + p1_score + "\nMORALE: " + p1_morale + "\n\n"
		output_str += "TICK: " + tick_num + "\n\n"
		output_str += "ACTIVE PLAYER: " + active_player + "\n"
		output_str += "ORDER POINTS: " + order_points
	
	ui_manager.get_node("DEBUG_Generic_Message_Label").text = output_str

func process_phase_game_loop():
	# TO-DO (FUTURE) - If it is not the local player's turn, occasionally poll for updates (? once per ~10 seconds)
	# TO-DO - Check for game over from match_state and progress Phase
	
	# Check if the local player has outstanding Fight Order roll
	if !currently_rolling && match_state.active_player == local_player_index && match_state.pending_combat_data != null:
		process_combat_roll()

func process_combat_roll():
	if match_state.pending_combat_data == null:
		assert(false, "ERROR - Attempted to launch dice roller without a Pending_Combat_Data in match state!")
		return
	
	var data : Pending_Combat_Data = match_state.pending_combat_data
	
	#var attacker = get_unit_by_instance_id(data.attacker_instance_id)
	#var target = get_unit_by_instance_id(data.target_instance_id)

	currently_rolling = true
	ui_manager.run_combat_roll(data.to_hit_results, data.to_hit_target, data.to_break_results, data.to_break_target, data.total_damage)

func process_phase_priority():
	if Input.is_action_just_pressed("ui_accept"):
		# if the local player hasn't rolled yet, and they press the prompt, begin rolling for priority:
		if match_state.player_data[local_player_index].awaiting_prio == true:
			ui_manager.run_priority_roll(match_state.player_data[local_player_index].prio_result)
		# if both players have rolled priority, and the local player has pressed the prompt to continue, enter game loop
		elif match_state.player_data[0].awaiting_prio == false && match_state.player_data[1].awaiting_prio == false:
			phase = Phase.GAME_LOOP
			event_bus.flag_entered_phase_game_loop()

func process_phase_deploy_loop():
	# detect end of deployment and kick off priority
	if match_state.is_deploy_loop == false && match_state.is_priority == true:
		phase = Phase.PRIORITY
		event_bus.flag_entered_phase_priority()
		return
	
	DEBUG_automate_deployment()

func process_phase_match_setup():
	if match_state == null:
		phase = Phase.AWAITING
		assert(false, "ERROR - Entered Phase.MATCH_SETUP before receiving init state from server.")
		return
	
	# send initial game state to event bus for broadcast, kicking off local gameobjects pipeline
	event_bus.submit_state(match_state)
	phase = Phase.DEPLOY_LOOP
	event_bus.flag_entered_phase_deploy_loop()
	
func process_phase_awaiting():
	# if server handshake has not been made, and local army list has not been
	# validated, validate local army list
	if match_state == null && local_army_list == null:
		# spin up an instance of the local army list validator
		var validator = local_army_list_validator.instantiate()
		add_child(validator)

		# NOTE: in future, user will construct and select army list in-app
		var army_list_from_json : Dictionary = DEBUG_army_list_from_json()

		validator.set_army_list(army_list_from_json)
		var is_valid = validator.is_valid()
		validator.queue_free()
		
		if is_valid:
			local_army_list = army_list_from_json
		else:
			assert(false, "ERROR: Army list invalid! Implement notifying user & allowing them to retry")
	
	# perform initialisation handshake with server, passing in locally validated army list
	if local_army_list != null && match_state == null:
		var reply = server_facade.perform_init_handshake(local_army_list)
		
		# !!!! THIS IS NOT ASYNC - In future, send init handshake with army list, and then poll occasionally for reply
		if reply == null:
			# HANDLE: SERVER SAYS NO, INVALID LIST, TRY AGAIN
			pass
		else:
			match_state = reply
			phase = Phase.MATCH_SETUP
			event_bus.flag_entered_phase_match_setup()

func DEBUG_army_list_from_json():
	var file_path = "res://user_data/army_lists/default_army_list.json"
	if FileAccess.file_exists(file_path):
		var file = FileAccess.open(file_path, FileAccess.READ)
		var parsed = JSON.parse_string(file.get_as_text())
		
		if parsed is Dictionary:
			file.close()
			return parsed
		else:
			file.close()
			assert(false, "ERROR: Local army list file could not be parsed as JSON!")
	else:
		assert(false, "ERROR! Army list file could not be found.")

# Be really careful of having this inside loops or per-frame process functions
func DEBUG_rotate_hotseat_player():
	local_player_index = 1 - local_player_index
	clear_selection()
	event_bus.flag_switched_hotseat_player(local_player_index)

func DEBUG_automate_deployment():
	if match_state.player_data[local_player_index].deployment_tray.size() > 0:
		var coords = null

		while (coords == null):
			var index = RandomNumberGenerator.new().randi_range(0, match_state.scenario.player_deployment_squares[local_player_index].size() -1)
			var cell = match_state.scenario.player_deployment_squares[local_player_index][index]
			
			if match_state.grid_array[cell.x][cell.y] is int:
				coords = cell
		
		submit_action_deploy_unit(match_state.player_data[local_player_index].deployment_tray[0], coords)

func submit_action_deploy_unit(unit : Unit, coords : Vector2):
	if phase != Phase.DEPLOY_LOOP:
		assert(false, "ERROR: Attempted to deploy a unit outside of deployment loop!")
		return
	
	# check for valid deployment square (in player's DZ, and not occupied by any units or terrain)
	if match_state.scenario.player_deployment_squares[local_player_index].has(coords) && match_state.grid_array[coords.x][coords.y] is int:
		# check that player is permitted to deploy
		if match_state.player_data[local_player_index].can_deploy:
			# check that this unit still exists in deployment tray
			if match_state.player_data[local_player_index].deployment_tray.has(unit):
				# submit the deployment to the server
				server_facade.submit_action_deploy_unit(unit, local_player_index, coords)

func submit_action_move_unit(unit_data : Unit, coords : Vector2):
	# "snap" unit back to origin before validating move and awaiting new state from server
	grid_manager.redraw_all_units()
	
	if phase != Phase.GAME_LOOP:
		clear_selection()
		assert(false, "ERROR - Attempted to locally validate Move Order outside of game loop!")
		return
	
	if unit_data.player_index != local_player_index:
		clear_selection()
		print("CLIENT MANAGER: DEBUG - Attempted to move unit that does not belong to local player.")
		return
	
	if match_state.active_player != local_player_index:
		clear_selection()
		print("CLIENT MANAGER: DEBUG - Attempted to move unit while not the active player.")
		return
	
	# MOVE HAS BEEN VALIDATED BY THE MOVE_MODE CLASS.
	# SUBMIT THE MOVE TO THE SERVER, DESTROY THE CONTEXT MODE AND SUBMIT THE ACTION TO SERVER
	
	server_facade.submit_action_move_unit(unit_data, local_player_index, coords)
	destroy_context_mode()

func submit_action_fight(attacker : Unit, target : Unit):
	if phase != Phase.GAME_LOOP:
		clear_selection()
		assert(false, "ERROR - Attempted to locally validate Fight Order outside of game loop!")
		return
	
	if attacker.player_index != local_player_index:
		clear_selection()
		print("CLIENT MANAGER: DEBUG - Attempted to issue Fight Order to unit that does not belong to local player.")
		return
	
	if target.player_index == local_player_index || attacker.player_index == target.player_index:
		clear_selection()
		print("CLIENT MANAGER: DEBUG - Attempted to select friendly unit as target of a Fight Order.")
		return
	
	if match_state.active_player != local_player_index:
		clear_selection()
		print("CLIENT MANAGER: DEBUG - Attempted to issue Fight Order to unit while not the active player.")
		return
	
	# the check for Order Points is done inside this call
	var can_fight = evaluate_can_fight(attacker, evaluate_fight_cost(attacker))
	
	if can_fight:
		server_facade.submit_action_fight(attacker, local_player_index, target)
	else:
		clear_selection()
		print("CLIENT MANAGER: DEBUG - Can_fight determined to be false.")

func submit_action_shoot(attacker : Unit, target : Unit):
	if phase != Phase.GAME_LOOP:
		clear_selection()
		assert(false, "ERROR - Attempted to locally validate Shoot Order outside of game loop!")
		return
	
	if attacker.player_index != local_player_index:
		clear_selection()
		print("CLIENT MANAGER: DEBUG - Attempted to issue Shoot Order to unit that does not belong to local player.")
		return
	
	if target.player_index == local_player_index || attacker.player_index == target.player_index:
		clear_selection()
		print("CLIENT MANAGER: DEBUG - Attempted to select friendly unit as target of a Shoot Order.")
		return
	
	if match_state.active_player != local_player_index:
		clear_selection()
		print("CLIENT MANAGER: DEBUG - Attempted to issue Shoot Order to unit while not the active player.")
		return

	var can_shoot = evaluate_can_shoot(attacker, evaluate_shoot_cost(attacker))
	
	if can_shoot:
		server_facade.submit_action_shoot(attacker, local_player_index, target)
	else:
		clear_selection()
		print("CLIENT MANAGER: DEBUG _ Can_shoot determined to be false.")

func notify_roll_completed():
	server_facade.notify_roll_completed(local_player_index)
	currently_rolling = false

func evaluate_normal_actions(unit_data : Unit):
	# If we are in the game loop:
	if phase == Phase.GAME_LOOP:
		# determine if the clicked unit belongs to the local player
		var own_unit = (unit_data.player_index == local_player_index) && match_state.active_player == local_player_index
		
		# If player owns the unit AND it is their turn
		if match_state.active_player == local_player_index && own_unit:
			var move_cost = evaluate_move_cost(unit_data)
			var can_move = evaluate_can_move(unit_data, move_cost)
			
			var fight_cost = evaluate_fight_cost(unit_data)
			var can_fight = evaluate_can_fight(unit_data, fight_cost)
			
			var shoot_cost = -1
			var can_shoot = false
			
			if unit_data.shooting != null:
				shoot_cost = evaluate_shoot_cost(unit_data)
				can_shoot = evaluate_can_shoot(unit_data, shoot_cost)
			
			# SHALLOW - need to perform better checks on all of these
			var ability_cost = -1
			var can_ability = false
			
			if unit_data is Hero_Unit:
				ability_cost = 1 # evaluate_ability_cost(unit_data)
				can_ability = true # evaluate_can_ability(unit_data, ability_cost)
			
			# TO-DO: faction ability cost / can faction ability
			var faction_cost = -1
			var can_faction = false
			
			# TO-DO: march cost / can march
			var march_cost = -1
			var can_march = false
			
			if can_move: # Apply active movement highlight during player's turn, if unit is elligible
				grid_manager.highlight_move_squares(unit_data.player_index, unit_data.speed, unit_data.grid_xy, own_unit, true)
			
			ui_manager.update_actions_menu(can_move, move_cost, can_fight, fight_cost, can_shoot, shoot_cost, can_ability, ability_cost)
			
			# set Move Order to default selection (if unit belongs to player and it is their turn, checked already)
			ui_manager.set_selected_order("MOVE")
		else:
			ui_manager.nullify_actions_menu()
			
			# Apply a non-active move highlight to enemy units, or friendly units when selected off-turn
			grid_manager.highlight_move_squares(unit_data.player_index, unit_data.speed, unit_data.grid_xy, false, false)

func evaluate_move_cost(unit_data : Unit):
	# Set Move Order to its default of 1, before checking special conditions
	var move_cost = 1
	
	# If enemy units are adjacent, move cost becomes 2
	var adjacent_units = get_adjacent_units(unit_data, true)
	
	for adj_unit in adjacent_units:
		if adj_unit.player_index != unit_data.player_index:
			move_cost = 2
			break
	
	if unit_data.faction == "elves":
		if elves_passive_applies(unit_data):
			move_cost = 0
	
	return move_cost

func evaluate_can_move(unit_data : Unit, move_cost : int):
	# 1) is there a legal space to move into
	var legal_square_exists = grid_manager.get_legal_squares(unit_data.player_index, unit_data.speed, unit_data.grid_xy, false, true).size() > 0
	if !legal_square_exists:
		print("CLIENT MANAGER: evaluate_can_move() failed - Legal square does not exist")
	
	# 2) does the player have enough OP
	var sufficient_order_points = match_state.order_points_remaining >= move_cost
	if !sufficient_order_points:
		print("CLIENT MANAGER: evaluate_can_move() failed - Player has insufficient Order Points")

	return legal_square_exists && sufficient_order_points

func evaluate_fight_cost(unit_data : Unit):
	# TO-DO: Check for any conditions that would influence the cost of fighting (e.g. Orcs Faction Order)
	return 1

func evaluate_can_fight(unit_data : Unit, fight_cost : int):
	assert(selected_unit == unit_data, "ERROR - Attempted to evaluate non-selected unit for Fight Order eligibility")
	
	var has_order_points = match_state.order_points_remaining >= fight_cost
	var fought_this_turn = false
	for order in match_state.game_summary[-1].orders:
		if order is Fight_Order:
			if order.attacker_instance_id == unit_data.instance_id:
				fought_this_turn = true
	
	return has_order_points && !fought_this_turn

func evaluate_shoot_cost(unit_data : Unit):
	var shoot_cost = 2
	
	# if the unit is archers, check to see if they have moved in the turn
	if unit_data is Archers_Unit:
		var has_moved = false
		for event in match_state.events_this_turn:
			if event is Unit_Moved_Event:
				if event.unit_instance_id == unit_data.instance_id:
					has_moved = true
		
		if has_moved == false:
			shoot_cost = 1
	
	return shoot_cost

func evaluate_can_shoot(unit_data : Unit, shoot_cost : int):
	assert(selected_unit == unit_data, "ERROR - Attempted to evaluate non-selected unit for Shoot Order eligibility")
	
	if unit_data.shooting == null:
		print("CLIENT MANAGER: DEBUG - Attempted to evaluate shooting eligibility for a unit with no shooting profile!")
		return false
	
	# CORE RULE: Units cannot shoot while adjacent to enemies
	var adj_units = get_adjacent_units(unit_data, true)
	for unit in adj_units:
		if unit.player_index != unit_data.player_index:
			return false
	
	var has_order_points = match_state.order_points_remaining >= shoot_cost
	var shot_this_turn = false
	for order in match_state.game_summary[-1].orders:
		if order is Shoot_Order:
			if order.attacker_instance_id == unit_data.instance_id:
				shot_this_turn = true
	
	return has_order_points && !shot_this_turn

func generate_fight_squares():
	targetting = true
	valid_targets = []
	target_type = Targetting.FIGHT
	
	var fight_squares = get_fight_squares(selected_unit)
	grid_manager.highlight_combat_squares(fight_squares)
	
	for square in fight_squares:
		if grid_manager.is_within_grid(square):
			if match_state.grid_array[square.x][square.y] is Unit:
				if match_state.grid_array[square.x][square.y].player_index not in [local_player_index, match_state.active_player]:
					valid_targets.append(match_state.grid_array[square.x][square.y])

func generate_shoot_squares():
	targetting = true
	valid_targets = []
	target_type = Targetting.SHOOT
	
	var shoot_squares = get_shoot_squares(selected_unit)
	
	# CORE RULE: Ensure that Heroes that are adjacent to friendly troops cannot be targeted
	for square in shoot_squares:
		if grid_manager.is_within_grid(square):
			if match_state.grid_array[square.x][square.y] is Unit:
				if match_state.grid_array[square.x][square.y].player_index not in [local_player_index, match_state.active_player]:
					if match_state.grid_array[square.x][square.y] is Hero_Unit == false:
						valid_targets.append(match_state.grid_array[square.x][square.y])
					else:
						var unit = match_state.grid_array[square.x][square.y]
						var adj_units = get_adjacent_units(unit, true)
						
						var can_be_shot = true
						
						for adj in adj_units:
							if adj.player_index == unit.player_index && adj is Hero_Unit == false:
								can_be_shot = false
						
						if can_be_shot:
							valid_targets.append(match_state.grid_array[square.x][square.y])
						else:
							# remove the hero square from shoot_squares before applying tile highlights
							shoot_squares.erase(square)
	
	grid_manager.highlight_combat_squares(shoot_squares)

func get_unit_by_instance_id(instance_id : String):
	for x in match_state.grid_array.size():
		for y in match_state.grid_array[x].size():
			if match_state.grid_array[x][y] is Unit:
				if match_state.grid_array[x][y].instance_id == instance_id:
					return match_state.grid_array[x][y]
	return null

func get_opponent_player_index():
	return 1 - local_player_index

func get_fight_squares(unit : Unit):
	var x = unit.grid_xy.x
	var y = unit.grid_xy.y
	
	var fight_squares = []
	
	if unit is Infantry_Unit:
		var northwest = Vector2(x - 1, y - 1)
		var north = Vector2(x, y - 1)
		var northeast = Vector2(x + 1, y - 1)
		var east = Vector2(x + 1, y)
		var southeast = Vector2(x + 1, y + 1)
		var south = Vector2(x, y + 1)
		var southwest = Vector2(x - 1, y + 1)
		var west = Vector2(x - 1, y)
		
		fight_squares = [northwest, north, northeast, east, southeast, south, southwest, west]
	else:
		var north = Vector2(x, y - 1)
		var east = Vector2(x + 1, y)
		var south = Vector2(x, y + 1)
		var west = Vector2(x - 1, y)
		
		fight_squares = [north, south, east, west]
	
	var squares_to_remove = []

	for square in fight_squares:
		if !grid_manager.is_within_grid(square):
			squares_to_remove.append(square)
			break

		if match_state.grid_array[square.x][square.y] is Unit:
			if match_state.grid_array[square.x][square.y].player_index == unit.player_index:
				squares_to_remove.append(square)
		elif match_state.grid_array[square.x][square.y] in ["T"]:
			squares_to_remove.append(square)
	
	# Remove non-valid squares (bug previously when performing this inside previous loop)
	for square in squares_to_remove:
		fight_squares.erase(square)
	
	return fight_squares

func get_adjacent_enemies(unit_data : Unit, include_diagonals : bool):
	var enemies = []
	var adj_units = get_adjacent_units(unit_data, include_diagonals)
	for adj_unit in adj_units:
		if adj_unit.player_index != unit_data.player_index:
			enemies.append(adj_unit)
	return enemies

func get_adjacent_units(unit_data : Unit, include_diagonals : bool):
	var x = unit_data.grid_xy.x
	var y = unit_data.grid_xy.y
	
	var northwest = Vector2(x - 1, y - 1)
	var north = Vector2(x, y - 1)
	var northeast = Vector2(x + 1, y - 1)
	var east = Vector2(x + 1, y)
	var southeast = Vector2(x + 1, y + 1)
	var south = Vector2(x, y + 1)
	var southwest = Vector2(x - 1, y + 1)
	var west = Vector2(x - 1, y)
	
	var squares_to_check
	
	if include_diagonals:
		squares_to_check = [northwest, north, northeast, east, southeast, south, southwest, west]
	else:
		squares_to_check = [north, south, east, west]
	
	var adjacent_units = []
	
	for square in squares_to_check:
		if grid_manager.is_within_grid(square):
			if match_state.grid_array[square.x][square.y] is Unit:
				adjacent_units.append(match_state.grid_array[square.x][square.y])
	
	return adjacent_units

func get_shoot_squares(unit_data : Unit):
	if unit_data.shooting == null:
		assert(false, "ERROR - Attempted to highlight shooting squares for unit with no shooting profile!")
		return
	
	# Uses the same BFS algo as movement squares, but includes a 'false' flag that does not allow units to block
	var shoot_squares = grid_manager.get_legal_squares(unit_data.player_index, unit_data.shooting.range, unit_data.grid_xy, true, false)
	
	var squares_to_remove = []

	# Remove highlights from invalid squares or friendly unit squares
	for square in shoot_squares:
		if !grid_manager.is_within_grid(square):
			squares_to_remove.append(square)
			break

		if match_state.grid_array[square.x][square.y] is Unit:
			if match_state.grid_array[square.x][square.y].player_index == unit_data.player_index:
				squares_to_remove.append(square)
	
	# Remove non-valid squares (bug previously when performing this inside previous loop)
	for square in squares_to_remove:
		shoot_squares.erase(square)
	
	return shoot_squares

func unit_has_advantage(attacker : Unit, target : Unit):
	if attacker is Infantry_Unit && target is Cavalry_Unit:
		return true
	elif attacker is Cavalry_Unit && target is Archers_Unit:
		return true
	elif attacker is Archers_Unit && target is Infantry_Unit:
		return true
	else:
		return false

func elves_passive_applies(unit_data : Unit):
	if unit_data.player_index != match_state.active_player:
		assert(false, "ERROR - Attempted to check for elves passive when it is not the player's turn!")
	
	if unit_data.faction != "elves":
		assert(false, "ERROR - Attempted to check for elves passive on a non-elves unit!")
	
	# Check that at least one other order has been given, to avoid out of bounds checks:
	if match_state.game_summary[-1].orders.size() == 0:
		return false
	
	# Unit cannot be Cavalry!	
	if unit_data is Cavalry_Unit:
		return false
	
	# Did the unit receive a Fight Order this turn?
	var fought_just_now = false
	var latest_order = match_state.game_summary[-1].orders[-1]
	if latest_order is Fight_Order:
		if latest_order.attacker_instance_id == unit_data.instance_id:
			fought_just_now = true
		else:
			return false
	else:
		return false
	
	# Is the unit still adjacent to enemies?
	if get_adjacent_enemies(unit_data, true).size() <= 0:
		return false
	
	# Has this unit already received a Move Order for 0 OP this turn?
	var is_eligible = true
	for order in match_state.game_summary[-1].orders:
		if order is Move_Order:
			if order.receiving_unit_instance_id == unit_data.instance_id && order.cost == 0:
				is_eligible = false
				break
	
	return is_eligible

func destroy_context_mode():
	if context_mode == null:
		assert(false, "ERROR - Attempted to destroy context mode, but none exists!")
		return
	
	# 1) Call the context mode's cleanup method to tidy up UI elements and selections etc
	context_mode.cleanup()
	
	# 2) Destroy the context mode
	#context_mode.free() <- THIS ISN'T WORKING, SORT OUT GARBAGE COLLECTION LATER
	context_mode = null
	
	# DEBUG ??? Clear unit selection - (Causing issue - multiple dead clicks between unit selection)
	clear_selection() # THIS IS NOT CORRECT, BUT IT FIXES A BUG ATM

func set_selected_unit(unit_data : Unit):
	selected_unit = unit_data
	grid_manager.update_selected_unit_highlight(unit_data.grid_xy)
	# TO-DO: Show stats sheet!

func select_new_unit(unit_data : Unit):
	# clear tile highlights, reset actions menu, unselect unit if any
	clear_selection()
	set_selected_unit(unit_data)

	# If we are in the game loop:
	if phase == Phase.GAME_LOOP:
		# determine if the clicked unit belongs to the local player
		var own_unit = (unit_data.player_index == local_player_index) && match_state.active_player == local_player_index
		
		# If player owns the unit AND it is their turn
		if match_state.active_player == local_player_index && own_unit:
			var move_cost = evaluate_move_cost(unit_data)
			var can_move = evaluate_can_move(unit_data, move_cost)
			
			var fight_cost = evaluate_fight_cost(unit_data)
			var can_fight = evaluate_can_fight(unit_data, fight_cost)
			
			var shoot_cost = -1
			var can_shoot = false
			
			if unit_data.shooting != null:
				shoot_cost = evaluate_shoot_cost(unit_data)
				can_shoot = evaluate_can_shoot(unit_data, shoot_cost)
			
			# SHALLOW - need to perform better checks on all of these
			var ability_cost = -1
			var can_ability = false
			
			if unit_data is Hero_Unit:
				ability_cost = 1 # evaluate_ability_cost(unit_data)
				can_ability = true # evaluate_can_ability(unit_data, ability_cost)
			
			# TO-DO: faction ability cost / can faction ability
			var faction_cost = -1
			var can_faction = false
			
			# TO-DO: march cost / can march
			var march_cost = -1
			var can_march = false
		else:
			ui_manager.nullify_actions_menu()

func target_new_unit(unit_data : Unit):
	if selected_unit == null:
		assert(false, "ERROR: Attempted to target a unit while selected_unit was null!")
	
	if unit_data in valid_targets:
		target_unit = unit_data
		targetting = false
	else:
		clear_selection()
		return
	
	if target_type == Targetting.FIGHT:
		submit_action_fight(selected_unit, target_unit)
	elif target_type == Targetting.SHOOT:
		submit_action_shoot(selected_unit, target_unit)

func clear_selection():
	selected_unit = null
	grid_manager.clear_selected_unit_highlight()
	ui_manager.nullify_actions_menu()
	grid_manager.remove_tile_highlights()
	
	# DELETE - FROM BEFORE THE CONTEXT_MODE REFACTOR
	#targetting = false
	#valid_targets = []
	#target_unit = null
	#target_type = Targetting.NONE

func new_state_ready(state : Match_State):
	#print("New state: Tick " + str(self.match_state.tick_num) + " -> " + str(state.tick_num))
	
	# after each tick or turn roll over, clear tile highlights and unit selections
	if self.match_state.tick_num != state.tick_num:
		clear_selection()
		currently_rolling = false # assume that new tick means rolling is completed
	
	self.match_state = state
	event_bus.submit_state(state)

func ok_to_drag(unit_data : Unit):
	if unit_data != selected_unit:
		return false
	
	var target_coords = grid_manager.grid_xy_from_mouse()
	
	if (unit_data.player_index == local_player_index) && (match_state.active_player == local_player_index) && grid_manager.mouse_is_on_game_board():
		if ui_manager.get_selected_order() == "MOVE":
			if target_coords in grid_manager.get_legal_squares(unit_data.player_index, unit_data.speed, unit_data.grid_xy, false, true):
				if evaluate_can_move(unit_data, evaluate_move_cost(unit_data)):
					return true
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2):
	# 1) If a context mode exists, pass the user action into it
	if context_mode != null:
		var action_handled : bool = context_mode.dragged_unit_dropped(unit_data, coords)
		
		# If a context mode returns false, it means that the context wants to be destroyed
		# in response to the given action
		if !action_handled:
			destroy_context_mode()

# Handle player clicking on unit game objects	
func _on_event_bus_unit_clicked(unit_data : Unit, click_position : Vector2):
	# TO-DO: Handle user actions outside of game loop!
	if phase != Phase.GAME_LOOP:
		return
	
	# If a context mode exists, route user actions to context mode!
	if context_mode != null:
		var action_handled : bool = context_mode.unit_clicked(unit_data, click_position)
		
		# If a context mode returns false, it means that the context wants to be destroyed
		# in response to the given action
		if !action_handled:
			destroy_context_mode()
		
		return
	
	# IF WE REACH THIS PART OF THE METHOD:
	#	It means that a unit has been clicked, no context mode exists, and it is the game loop.
	#	Client_Manager does some generic handling of user events, but usually defers to a Context_Mode
	#	when one exists.
	
	# 1) If a unit selection exists, clear that selection
	clear_selection()
	
	# 2) Set the newly clicked unit as the selected unit (adds selection icon, shows stats sheet)
	set_selected_unit(unit_data)
	
	# 3) Determine whether the unit clicked belongs to the player, and whether it's their turn
	var friendly_unit : bool = unit_data.player_index == local_player_index
	var is_player_turn : bool = match_state.active_player == local_player_index
	
	# 4) Show passive highlights for enemy units, or friendly units in off-turn
	if friendly_unit == false || is_player_turn == false:
		grid_manager.highlight_move_squares(unit_data.player_index, unit_data.speed, unit_data.grid_xy, false, true)
		return
	
	# 5) Reaching this part of the method implies that it is the player's turn, and they have clicked
	# on a friendly unit. Evaluate the available orders for that unit, and update their action buttons.
	evaluate_normal_actions(unit_data)
	
	# 6) If the unit is able to receive a Move Order, select this by default and kick off the context mode
	# NOTE: This requires another evaluation of move orders specifically
	var move_cost = evaluate_move_cost(unit_data)
	var can_move = evaluate_can_move(unit_data, move_cost)
	
	if can_move:
		# simulate a press on the Move Order button as a default selection mode
		_on_move_button_pressed()
		

func _on_event_bus_empty_square_clicked():
	# 1) If a context exists, pass the user event on
	if context_mode != null:
		context_mode.empty_square_clicked()
		return
	
	# 2) Otherwise, clear the selection
	clear_selection()

func _on_move_button_pressed():
	# 1) Ensure that we are in the game loop
	if phase != Phase.GAME_LOOP:
		return
	
	# 2) Ensure that we are not currently rolling
	if context_mode != null:
		if context_mode is Rolling_Mode:
			return
	
	# 3) If the button pressed corresponds to a different context mode, destroy the current one
	
	# DEBUG - REFER TO FLOW CHART TO PROPERLY IMPLEMENT THIS METHOD!!!!!!
	context_mode = Move_Mode.new(self, grid_manager, ui_manager)
	ui_manager.set_selected_order("MOVE")
	

func _on_fight_button_pressed():
	generate_fight_squares()

func _on_shoot_button_pressed():
	generate_shoot_squares()
