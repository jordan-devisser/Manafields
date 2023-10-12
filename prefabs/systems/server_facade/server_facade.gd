extends Node2D

var authoritative_match_state : Match_State = null
var next_instance_id : int = 0

@onready var client_manager = get_tree().get_root().get_node("Main").get_node("Client_Manager")
	
# submit local army list to server for validation, receive match init data in reply
func perform_init_handshake(army_list : Dictionary):
	# SIMULATED STEP 1: Server receives army list and validates it
			# Send two copies of the same list, implement player 2 later
	# SIMULATED STEP 2: Server packs it into an Object
	# SIMULATED STEP 2: Server responds with all init data for the match
			# Includes: grid array, objective coordinates, deployment zones, and unpacked army lists
	
	var unpacked_army_list = unpack_army_list(army_list)
	return create_new_match_state(unpacked_army_list, unpacked_army_list)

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
	
func submit_action_deploy_unit(unit : Unit, coords : Vector2):
	if authoritative_match_state.player_1_deployment_tray.has(unit):
		authoritative_match_state.grid_array[coords.x][coords.y] = unit
		var index = authoritative_match_state.player_1_deployment_tray.find(unit)
		print("Erasing " + authoritative_match_state.player_1_deployment_tray[index].unit_name)
		authoritative_match_state.player_1_deployment_tray.erase(unit)
		send_new_state_to_client()

func send_new_state_to_client():
	client_manager.new_state_ready(authoritative_match_state)
