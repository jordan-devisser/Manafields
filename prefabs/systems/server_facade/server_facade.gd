extends Node2D

var authoritative_match_state : Match_State = null
var next_instance_id : int = 0

@onready var client_manager = get_tree().get_root().get_node("Main").get_node("Client_Manager")

func perform_init_handshake(army_list : Dictionary):
	var unpacked_army_list = unpack_army_list(army_list)
	
	# TO-DO: WAIT FOR BOTH PLAYERS TO SUBMIT A LIST FIRST
	return create_new_match_state(unpacked_army_list, unpacked_army_list.duplicate(true))

func unpack_army_list(basic_list : Dictionary):
	var unpacked = []
	
	var general = Unit.new()
	general.set_instance_details(create_instance_id(basic_list['general']), true)
	general.set_state(false, false, false, 0)
	general.set_unit_type(basic_list['general'])
	unpacked.append(general)
	print("DEBUG: Created unit " + general.unit_name + ", marked as the General.")
	
	for basic_hero in basic_list['heroes']:
		var hero = Unit.new()
		hero.set_instance_details(create_instance_id(basic_hero), false)
		hero.set_state(false, false, false, 0)
		hero.set_unit_type(basic_hero)
		unpacked.append(hero)
		print("DEBUG: Created unit " + hero.unit_name)
		
	for basic_troop in basic_list['troops']:
		var troop = Unit.new()
		troop.set_instance_details(create_instance_id(basic_troop), false)
		troop.set_state(false, false, false, 0)
		troop.set_unit_type(basic_troop)
		unpacked.append(troop)
		print("DEBUG: Created unit " + troop.unit_name)
	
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
		if authoritative_match_state.player_deployment_tray[player].has(unit):
			# represent deployed unit in data model
			authoritative_match_state.grid_array[coords.x][coords.y] = unit
			# remove unit from player's deployment tray
			authoritative_match_state.player_deployment_tray[player].erase(unit)
			# set player can deploy to false
			authoritative_match_state.player_can_deploy[player] = false
			continue_deployment_loop()

func continue_deployment_loop():
	# if both players can_deploy flag is set to false
	if authoritative_match_state.player_can_deploy.all(func(boolean): return boolean == false):
		# if both players have units left in their deployment tray
		if authoritative_match_state.player_deployment_tray.all(func(tray): return tray.size() > 0):
			# flip both players back to can_deploy true
			authoritative_match_state.player_can_deploy[0] = true
			authoritative_match_state.player_can_deploy[1] = true
			send_new_state_to_client()
		# if only player 1 has units left to deploy
		elif authoritative_match_state.player_deployment_tray[0].size() > 0:
			authoritative_match_state.player_can_deploy[0] = true
			send_new_state_to_client()
		# if only player 2 has units left to deploy
		elif authoritative_match_state.player_deployment_tray[1].size() > 0:
			authoritative_match_state.player_can_deploy[1] = true
			send_new_state_to_client()
		# if both player's trays are empty
		elif authoritative_match_state.player_deployment_tray.all(func(tray): return tray.size() == 0):
			authoritative_match_state.is_deploy_loop = false
			initiate_priority_roll()

func initiate_priority_roll():
	authoritative_match_state.is_priority = true
	authoritative_match_state.player_priority_results = generate_priority_rolls()
	authoritative_match_state.player_awaiting_priority_roll = [true, true]
	send_new_state_to_client()

func generate_priority_rolls():
	var player_1_roll = 0
	var player_2_roll = 0
	
	# do not allow priority rolls to end in a tie
	while (player_1_roll == player_2_roll):
		player_1_roll = RandomNumberGenerator.new().randi_range(1, 6)
		player_2_roll = RandomNumberGenerator.new().randi_range(1, 6)
	
	return [player_1_roll, player_2_roll]

func notify_roll_completed(player : int):
	# flag players that have completed their roll
	if authoritative_match_state.is_priority:
		authoritative_match_state.player_awaiting_priority_roll[player] = false
	
	# if both players have completed their roll, begin game loop
	if authoritative_match_state.player_awaiting_priority_roll.all(func(value): return value == false):
		authoritative_match_state.is_priority = false
		initialise_game_loop()

func initialise_game_loop():
	# set game_loop active, set turn number to 1
	authoritative_match_state.is_game_loop = true
	authoritative_match_state.turn_number = 1
	
	# determine the player that won priority
	if authoritative_match_state.player_priority_results[0] > authoritative_match_state.player_priority_results[1]:
		authoritative_match_state.active_player = 0
		authoritative_match_state.player_score = [0, 1] # handicap
	else:
		authoritative_match_state.active_player = 1
		authoritative_match_state.player_score = [1, 0] # handicap
	
	# top up player's Order Points
	authoritative_match_state.order_points_remaining = authoritative_match_state.MAX_ORDER_POINTS
	
	# send state to clients to kick off game loop
	send_new_state_to_client()
	
func send_new_state_to_client():
	client_manager.new_state_ready(authoritative_match_state)

func manual_request_new_state():
	# TO-DO: You can add some protections here if this gets messy
	client_manager.new_state_ready(authoritative_match_state)
