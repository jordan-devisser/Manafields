extends Node2D

var authoritative_match_state : Match_State = null
var next_instance_id : int = 0

@onready var client_manager = get_tree().get_root().get_node("Main").get_node("Client_Manager")

func perform_init_handshake(army_list : Dictionary):
	var unpacked_army_list_p1 = unpack_army_list(army_list, 0)
	var unpacked_army_list_p2 = unpack_army_list(army_list, 1)
	
	# TO-DO: WAIT FOR BOTH PLAYERS TO SUBMIT A LIST FIRST
	# this probably shouldn't be a return message or else we'll need an await
	# instead client should just hang until server sends new state??
	return create_new_match_state(unpacked_army_list_p1, unpacked_army_list_p2)

func unpack_army_list(basic_list : Dictionary, player_index : int):
	var unpacked = []
	
	var general = Unit.new()
	general.set_instance_details(create_instance_id(basic_list['general']), player_index, true)
	general.set_state(false, false, false, 0)
	general.set_unit_type(basic_list['general'])
	unpacked.append(general)
	
	for basic_hero in basic_list['heroes']:
		var hero = Unit.new()
		hero.set_instance_details(create_instance_id(basic_hero), player_index, false)
		hero.set_state(false, false, false, 0)
		hero.set_unit_type(basic_hero)
		unpacked.append(hero)
		
	for basic_troop in basic_list['troops']:
		var troop = Unit.new()
		troop.set_instance_details(create_instance_id(basic_troop), player_index, false)
		troop.set_state(false, false, false, 0)
		troop.set_unit_type(basic_troop)
		unpacked.append(troop)
	
	return unpacked

# Expect an array of Unit objects
func create_new_match_state(player_1_army_list : Array, player_2_army_list : Array):
	var match_state = Match_State.new()
	match_state.set_new_match_state(player_1_army_list, player_2_army_list)
	authoritative_match_state = match_state
	return match_state

func create_instance_id(unit_name : String):
	var this_id = next_instance_id
	next_instance_id += 1
	return unit_name + str(this_id)

# this method calls continue_deployment_loop() to continue the loop after each deployment	
func submit_action_deploy_unit(unit : Unit, player : int, coords : Vector2):
	# ensure that player is cleared to deploy a unit
	if authoritative_match_state.player_can_deploy[player]:
		# check that unit exists in tray
		if authoritative_match_state.player_deployment_tray[player].has(unit): # how do we know we can depend on this check? how are Units compared?
			# represent deployed unit in data model
			authoritative_match_state.grid_array[coords.x][coords.y] = unit
			# record the unit's position in its properties
			authoritative_match_state.grid_array[coords.x][coords.y].grid_xy = coords
			# remove unit from player's deployment tray
			authoritative_match_state.player_deployment_tray[player].erase(unit) # again - how do we know that we are accurately erasing the correct Unit?
			continue_deployment_loop()

func submit_action_move_unit(submitted_unit : Unit, player : int, coords : Vector2):
	# QUESTION 1: Is it the player's turn?
	if !authoritative_match_state.active_player == player:
		print("SERVER FACADE: DEBUG - Attempted to move, but local player is not active player!")
		return
		
	# QUESTION 2: Does this unit exist in our auth state?
	var auth_unit = get_authoritative_unit(submitted_unit)
	if auth_unit == null:
		print("SERVER FACADE: DEBUG - Attempted to move, but no corresponding unit was found in auth state?")
		return

	# QUESTION 3: Do they own this unit?
	if !auth_unit.player_index == player:
		print("SERVER FACADE: DEBUG - Attempted to move, but local player does not own this unit!")
		return
	
	# QUESTION 4: What does it cost to Move this unit? - (FUTURE - POSSIBLE THAT MOVES COST MORE THAN 1)
	var move_cost = 1
	
	# QUESTION 5: Does the player have enough Order Points for the cost?
	if authoritative_match_state.order_points_remaining < move_cost:
		print("SERVER FACADE: DEBUG - Attempted to move, but active player does not have enough Order Points!")
		return
	
	# QUESTION 6: Is the target a legal move square? - (FOR NOW, ACCEPT CLIENT SIDE VALIDATION OF LEGAL SQUARES)
	var legal_move = true
	if auth_unit.grid_xy == coords: # Do not allow the player to "Move" onto the square they are already on
		legal_move = false
	
	if !legal_move:
		print("SERVER FACADE: DEBUG - Attempted to move, but target square is not a legal move!")
		return
		
	# FOLLOWING VALIDATION:
	
	# 1) CREATE AN ORDER SUMMARY (BEFORE STATE CHANGES)
	var move_order = Move_Order.new(player, move_cost, auth_unit.instance_id, auth_unit.unit_name, auth_unit.grid_xy, coords)
	
	# 2) REMOVE UNIT FROM ORIGIN
	authoritative_match_state.grid_array[auth_unit.grid_xy.x][auth_unit.grid_xy.y] = 0
	
	# 3) UPDATE UNIT'S GRID_XY, AND PLACE UNIT AT TARGET
	auth_unit.grid_xy = Vector2(coords.x, coords.y)
	authoritative_match_state.grid_array[coords.x][coords.y] = auth_unit
	
	# 4) SUBTRACT MOVE COST FROM ACTIVE PLAYER'S ORDER POINTS
	authoritative_match_state.order_points_remaining -= move_cost
	
	# 5) ADD ORDER SUMMARY TO PLAYER'S TURN SUMMARY
	add_order_to_turn_summary(move_order)
	
	# 5) CONTINUE GAME LOOP (CHECK FOR TURN ROTATION, CHECK FOR GAME OVER, ETC) - New state gets sent through this method call
	continue_game_loop()

func submit_action_fight(attacker : Unit, local_player_index : int, target : Unit):
	

func add_order_to_turn_summary(new_order : Order):
	authoritative_match_state.game_summary[-1].orders.append(new_order)

func complete_turn_summary(turn_score : int):
	authoritative_match_state.game_summary[-1].turn_score = turn_score
	authoritative_match_state.game_summary[-1].turn_complete = true

# Never recycle a unit passed from a client back into AUTH STATE - always fetch it from AUTH STATE
func get_authoritative_unit(submitted_unit : Unit):
	var unit = null
	
	var submitted_x = submitted_unit.grid_xy.x
	var submitted_y = submitted_unit.grid_xy.y
	
	var auth_unit = authoritative_match_state.grid_array[submitted_x][submitted_y]
	if !auth_unit is Unit:
		# no unit found at the given unit origin
		return null
	
	if auth_unit.instance_id == submitted_unit.instance_id:
		return auth_unit

func continue_deployment_loop():
	# if both player's trays are empty
	if authoritative_match_state.player_deployment_tray.all(func(tray): return tray.size() == 0):
		authoritative_match_state.is_deploy_loop = false
		initiate_priority_roll()
	else:
		send_new_state_to_client(true)

func continue_game_loop():
	# 1) CHECK FOR END OF PLAYER TURN
	var turn_over = is_turn_over()
	
	# 2) IF TURN OVER, CALCULATE SCORE FOR PLAYER
	if turn_over:
		var turn_score = 0 # TO-DO: CALCULATE PLAYER SCORE THIS TURN
		authoritative_match_state.player_score[authoritative_match_state.active_player] += turn_score
		complete_turn_summary(turn_score)
		
		#3) ROTATE PLAYER TURN
		roll_new_turn()
	
	# 2) CHECK FOR GAME OVER STATE, END GAME IF SO
	if (authoritative_match_state.player_score[0] - authoritative_match_state.player_score[1] >= 12):
		print("SERVER: DEBUG - Player 1 has won the game!")
		# TO-DO: MOVE TO GAMEOVER STATE
	elif (authoritative_match_state.player_score[1] - authoritative_match_state.player_score[0] >= 12):
		print("SERVER: DEBUG - Player 2 has won the game!")
		# TO-DO: MOVE TO GAMEOVER STATE
	
	# 3) SEND OUT NEW STATE
	send_new_state_to_client(true)

func is_turn_over():
	# TO-DO: Account for situations such as Orcs who may have 0 Order Points but may still be able to issue orders
	return authoritative_match_state.order_points_remaining <= 0

func roll_new_turn(): # Apart from initialising game loop, this is the only time a new Turn object is ever created
	var new_player_index = 1 - authoritative_match_state.active_player
	authoritative_match_state.active_player = new_player_index
	authoritative_match_state.order_points_remaining = authoritative_match_state.MAX_ORDER_POINTS # (FUTURE - E.g. Elves may have 1 extra, or steal 1, etc.)
	authoritative_match_state.game_summary.append(Turn.new(new_player_index))

func initiate_priority_roll():
	authoritative_match_state.is_priority = true
	authoritative_match_state.player_priority_results = generate_priority_rolls()
	authoritative_match_state.player_awaiting_priority_roll = [true, true]
	send_new_state_to_client(true)

func generate_priority_rolls():
	var player_1_roll = 0
	var player_2_roll = 0
	
	# do not allow priority rolls to end in a tie
	while (player_1_roll == player_2_roll):
		player_1_roll = RandomNumberGenerator.new().randi_range(1, 6)
		player_2_roll = RandomNumberGenerator.new().randi_range(1, 6)
	
	if player_1_roll > player_2_roll:
		authoritative_match_state.prio_winner = 0
	else:
		authoritative_match_state.prio_winner = 1
	
	return [player_1_roll, player_2_roll]

func notify_roll_completed(player : int):
	# flag players that have completed their roll
	if authoritative_match_state.is_priority:
		authoritative_match_state.player_awaiting_priority_roll[player] = false
		send_new_state_to_client(true)
	
	# if both players have completed their roll, begin game loop
	if authoritative_match_state.player_awaiting_priority_roll.all(func(value): return value == false):
		authoritative_match_state.is_priority = false
		initialise_game_loop()

func initialise_game_loop():
	# set game_loop active, set turn number to 1
	authoritative_match_state.is_game_loop = true
	
	# determine the player that won priority
	if authoritative_match_state.player_priority_results[0] > authoritative_match_state.player_priority_results[1]:
		authoritative_match_state.active_player = 0
		authoritative_match_state.player_score = [0, 1] # handicap
		authoritative_match_state.game_summary.append(Turn.new(0))
	else:
		authoritative_match_state.active_player = 1
		authoritative_match_state.player_score = [1, 0] # handicap
		authoritative_match_state.game_summary.append(Turn.new(0))
	
	# top up player's Order Points
	authoritative_match_state.order_points_remaining = authoritative_match_state.MAX_ORDER_POINTS
	
	# send state to clients to kick off game loop
	send_new_state_to_client(true)
	
func send_new_state_to_client(increment_tick : bool):
	# Centralise the tick system to minimise side effects
	if increment_tick:
		authoritative_match_state.tick_num += 1
	client_manager.new_state_ready(authoritative_match_state.get_deep_copy()) # DEEP COPY ONLY NECESSARY BECAUSE OF FAKING A SERVER

func manual_request_new_state():
	# TO-DO: You can add some protections here if this gets messy - this is a dangerous method
	# that probably should not exist...
	send_new_state_to_client(false)
