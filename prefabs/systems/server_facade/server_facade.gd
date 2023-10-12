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
			# send_new_state_to_client()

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
			# TO-DO: PUSH OUT NEW STATE, MOVE GAME INTO PRIORITY ROLL
			pass
		
func send_new_state_to_client():
	client_manager.new_state_ready(authoritative_match_state)
