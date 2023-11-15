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
	# QUESTION 1: Is it currently the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to move, but it is not the game loop.")
		return
	
	# QUESTION 2: Is it the player's turn?
	if !authoritative_match_state.active_player == player:
		print("SERVER FACADE: DEBUG - Attempted to move, but local player is not active player!")
		return
		
	# QUESTION 3: Is there already a combat order pending? (FUTURE - Check for any other kind of orders that are not instantly resolved)
	if authoritative_match_state.active_player_awaiting_fight_roll || authoritative_match_state.active_player_awaiting_shoot_roll:
		print("SERVER FACADE: DEBUG - Attempted to move, but a combat roll is already pending in match state.")
		
	# QUESTION 3: Does this unit exist in our auth state?
	var auth_unit = get_authoritative_unit(submitted_unit)
	if auth_unit == null:
		print("SERVER FACADE: DEBUG - Attempted to move, but no corresponding unit was found in auth state?")
		return

	# QUESTION 4: Do they own this unit?
	if !auth_unit.player_index == player:
		print("SERVER FACADE: DEBUG - Attempted to move, but local player does not own this unit!")
		return
	
	# QUESTION 5: What does it cost to Move this unit? - (FUTURE - POSSIBLE THAT MOVES COST MORE THAN 1)
	var move_cost = evaluate_move_cost(auth_unit)
	
	# QUESTION 6: Does the player have enough Order Points for the cost?
	if authoritative_match_state.order_points_remaining < move_cost:
		print("SERVER FACADE: DEBUG - Attempted to move, but active player does not have enough Order Points!")
		return
	
	# QUESTION 7: Is the target a legal move square? - (FOR NOW, ACCEPT CLIENT SIDE VALIDATION OF LEGAL SQUARES)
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

func evaluate_move_cost(unit_data: Unit):
	var move_cost = 1
	
	# FUTURE - Remember to exempt elves from the checks below!
	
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
	
	var squares_to_check = [northwest, north, northeast, east, southeast, south, southwest, west]
	
	var adjacent_units = []
	
	for square in squares_to_check:
		if is_within_grid(square):
			if authoritative_match_state.grid_array[square.x][square.y] is Unit:
				if authoritative_match_state.grid_array[square.x][square.y].player_index != unit_data.player_index:
					move_cost = 2
					break
	
	return move_cost

func submit_action_fight(submitted_attacker : Unit, player : int, submitted_target : Unit):
	# QUESTION 1: Is it currently the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to fight, but it is not the game loop.")
		return
	
	# QUESTION 2: Is it the player's turn?
	if !authoritative_match_state.active_player == player:
		print("SERVER FACADE: DEBUG - Attempted to fight, but local player is not active player!")
		return
	
	# QUESTION 3: Is there already a combat order pending?
	if authoritative_match_state.active_player_awaiting_fight_roll || authoritative_match_state.active_player_awaiting_shoot_roll:
		print("SERVER FACADE: DEBUG - Attempted to fight, but a combat roll is already pending in match state.")
		
	# QUESTION 4: Does the attacking unit exist in our auth state?
	var auth_attacker = get_authoritative_unit(submitted_attacker)
	if auth_attacker == null:
		print("SERVER FACADE: DEBUG - Attempted to fight, but no corresponding unit was found in auth state for the attacker.")
		return

	# QUESTION 5: Does the targeted unit exist in our auth state?
	var auth_target = get_authoritative_unit(submitted_target)
	if auth_target == null:
		print("SERVER FACADE: DEBUG - Attempted to fight, but no corresponding unit was found in auth state for the target.")
		return

	# QUESTION 6: Do they own the attacker?
	if !auth_attacker.player_index == player:
		print("SERVER FACADE: DEBUG - Attempted to fight, but local player does not own the attacking unit!")
		return
	
	# QUESTION 7: Does their opponent own the target?
	if auth_target.player_index == player:
		print("SERVER FACADE: DEBUG - Attempted to fight, but local player owns the target unit!")
		return

	# QUESTION 8: Did the attacker already receive a Fight Order earlier in the turn?
	var has_fought = false
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Fight_Order:
			if order.receiving_unit_instance_id == auth_attacker.instance_id:
				has_fought = true
	
	if has_fought:
		print("SERVER FACADE: DEBUG - Attempted to fight with a unit that has already fought this turn!")
		return
	
	# QUESTION 8: What does it cost to Fight with this unit? - (FUTURE - POSSIBLE THAT FIGHTS COST 0, OR MORE THAN 1)
	var fight_cost = 1 # NOTE - THIS CHECK IS PERFORMED AGAIN DURING THE RESOLVE STEP
	
	# QUESTION 9: Does the player have enough Order Points for the cost?
	if authoritative_match_state.order_points_remaining < fight_cost:
		print("SERVER FACADE: DEBUG - Attempted to fight, but active player does not have enough Order Points!")
		return
	
	# QUESTION 10: Is the target unit in the list of the attacker's valid targets?
	var legal_target = true # TO-DO: IMPLEMENT SERVER-SIDE VALIDATION
	
	if !legal_target:
		print("SERVER FACADE: DEBUG - Attempted to target an invalid unit with a Fight Order!")
		return
	
	# FOLLOWING VALIDATION:
	# - Unlike a Move Order, the order is not resolved immediately. Results must be rolled server side, sent to
	# the client, and the client then prompted to roll the results. Client rolls, then calls resolve_fight_order()
	
	# COMBAT RESOLUTION
	
	# 1) Determine number of dice to be rolled (hp remaining * melee_dice_per_hp)
	var num_dice = (auth_attacker.hp - auth_attacker.hp_lost) * auth_attacker.melee_dice_per_hp
	
	# 2) Roll num dice To Hit, receive results as an Array of ints
	var TO_HIT_RESULTS = roll_dice(num_dice)
	
	# 3) Determine the target value, and any buffs To Hit
	var to_hit_target = auth_attacker.melee_to_hit
	var buff_to_hit = auth_attacker.buff_to_hit
	
	# 3a) Apply the buffs if applicable
	if buff_to_hit:
		to_hit_target -= 1
	
	# 4) Inspect To Hit results, taking To Hit buffs into account, determine number of successes
	var num_to_hit_successes = count_successful_rolls(TO_HIT_RESULTS, to_hit_target)
	
	# 5) Roll the successes again To Break, receive results as an Array of ints
	var TO_BREAK_RESULTS = roll_dice(num_to_hit_successes)
	
	# 6) Determine if the attacker has +1 To Break vs the target
	var buff_to_break = unit_has_advantage(auth_attacker, auth_target) || auth_attacker.buff_to_break
	
	# 7) Determine if the target has +1 To Armour
	var buff_to_armour = auth_target.buff_to_armour
	
	# 8) Calculate the target (base + buff_to_armour - buff_to_break)
	var to_break_target = auth_target.armour + (buff_to_armour as int) - (buff_to_break as int)
	
	# 9) Inspect To Break results, taking modifiers into account, determine number of successes
	var num_to_break_successes = count_successful_rolls(TO_BREAK_RESULTS, to_break_target)
	
	# 10) Calculate total damage (Damage * number of To Break successes)
	var TOTAL_DAMAGE = auth_attacker.melee_damage * num_to_break_successes
	
	# MATCH STATE UPDATE
	
	# 1) Set awaiting combat roll (used on the client side to initiate dice roll procedure)
	authoritative_match_state.active_player_awaiting_fight_roll = true
	
	# 2) Set pending attacker and target instance IDs
	authoritative_match_state.pending_attacker_instance_id = auth_attacker.instance_id
	authoritative_match_state.pending_target_instance_id = auth_target.instance_id

	# 3) Set hit, break and total damage results
	authoritative_match_state.active_player_hit_results = TO_HIT_RESULTS
	authoritative_match_state.active_player_break_results = TO_BREAK_RESULTS
	authoritative_match_state.active_player_damage_result = TOTAL_DAMAGE

	# DEBUG ONLY!
	print(auth_attacker.unit_name + " rolled " + str(num_to_hit_successes) + " successful hits against " + auth_target.unit_name + ": " + str(TO_HIT_RESULTS))
	print(auth_attacker.unit_name + " rolled " + str(num_to_break_successes) + " successful breaks against " + auth_target.unit_name + ": " + str(TO_BREAK_RESULTS))
	print(auth_attacker.unit_name + " dealt " + str(TOTAL_DAMAGE) + " Damage to " + auth_target.unit_name)
	
	# 4) Send new state to client
	# 	NOTE: The order has not been added to the Turn, the Order Points have not been subtracted, 
	#	and the Damage has not been resolved. This gets done later in resolve_fight_order()
	send_new_state_to_client(true)

func resolve_fight_order(player_index : int):
	# QUESTION 1) Is there a Fight Order pending resolution?
	if !authoritative_match_state.active_player_awaiting_fight_roll:
		print("SERVER FACADE: DEBUG - Attempted to resolve a fight order, but no fight roll was pending in match state.")
		return
	
	# QUESTION 2) Do the roll results exist?
	# Note: There is a minimum guarantee of 1 To Hit results, but To Break results are not guaranteed, nor is Damage
	if authoritative_match_state.active_player_hit_results.size() < 1:
		print("SERVER FACADE: DEBUG - Attempted to resolve a fight order, but no roll results were found in match state.")
		return
	
	# VALIDATED, NOW RESOLVE
	
	# 0) Fetch the attacker and target by instance id
	var auth_attacker = get_unit_by_instance_id(authoritative_match_state.pending_attacker_instance_id)
	if auth_attacker == null:
		print("SERVER FACADE: DEBUG - Attempted to fetch pending attacker when resolving Fight Order, but no unit was found.")
		return
	
	var auth_target = get_unit_by_instance_id(authoritative_match_state.pending_target_instance_id)
	if auth_target == null:
		print("SERVER FACADE: DEBUG - Attempted to fetch pending target when resolving Fight Order, but no unit was found.")
		return
	
	# 1) Calculate the cost of the Fight Order (FUTURE - FIGHT ORDERS COULD COST VARIABLE AMOUNT)
	var fight_cost = 1
	
	# 2) Subtract the cost from Order Points
	authoritative_match_state.order_points_remaining -= fight_cost
	
	# 3) Deal damage to the target
	auth_target.hp_lost += authoritative_match_state.active_player_damage_result
	
	# 4) Determine if target was killed, resolve dead unit if so
	var target_killed = auth_target.hp_lost >= auth_target.hp
	
	# 5) Determine whether cavalry push ability is in effect
	var target_pushed = false
	if !target_killed:
		if auth_attacker.unit_name == "cavalry":
			var last_turn = authoritative_match_state.game_summary[-1]
			if last_turn.player_index == auth_attacker.player_index:
				for order in last_turn.orders:
					if order is Move_Order:
						if order.receiving_unit_instance_id == auth_attacker.instance_id:
							target_pushed = true
	
	# 6) Resolve cavalry push ability if applicable
	if target_pushed:
		resolve_cavalry_push(auth_target, auth_attacker.grid_xy, 1)
	
	# 7) Create an Order summary
	var fight_order = Fight_Order.new(player_index, fight_cost, auth_attacker.instance_id, auth_attacker.unit_name, auth_target.instance_id, 
	auth_target.unit_name, target_killed, authoritative_match_state.active_player_hit_results.size(), authoritative_match_state.active_player_break_results.size(),
	authoritative_match_state.active_player_damage_result, target_pushed)
	
	if target_killed:
		resolve_dead_unit(auth_target, player_index)
	
	# 8) Remove all pending combat roll state
	reset_pending_combat_state()
	
	# 9) Add order to Turn summary
	add_order_to_turn_summary(fight_order)
	
	# 10) CONTINUE GAME LOOP (CHECK FOR TURN ROTATION, CHECK FOR GAME OVER, ETC) - New state gets sent through this method call
	continue_game_loop()

func submit_action_shoot(submitted_attacker : Unit, player : int, submitted_target : Unit):
	# QUESTION 1: Is it currently the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but it is not the game loop.")
		return
	
	# QUESTION 2: Is it the player's turn?
	if !authoritative_match_state.active_player == player:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but local player is not active player!")
		return

	# QUESTION 3: Is there already a combat order pending?
	if authoritative_match_state.active_player_awaiting_fight_roll || authoritative_match_state.active_player_awaiting_shoot_roll:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but a combat roll is already pending in match state.")
	
	# QUESTION 4: Does the attacking unit exist in auth_state?
	var auth_attacker = get_authoritative_unit(submitted_attacker)
	if auth_attacker == null:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but no corresponding unit was found in auth state for the attacker.")
		return
	
	# QUESTION 5: Does the targetted unit exist in auth_state?
	var auth_target = get_authoritative_unit(submitted_target)
	if auth_target == null:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but no corresponding unit was found in auth state for the target.")
		return
	
	# QUESTION 6: Does the player own the attacking unit?
	if !auth_attacker.player_index == player:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but local player does not own the attacking unit!")
		return
	
	# QUESTION 7: Does the target belong to their opponent?
	if auth_target.player_index == player:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but local player owns the target unit!")
		return
	
	# QUESTION 8: Does the attacker have a shooting profile?
	if auth_attacker.shooting_range < 1:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but the unit does not have a shooting profile!")
		return
	
	# QUESTION 9: Did the attacker already receive a Shoot Order this turn?
	var has_shot = false
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Shoot_Order:
			if order.receiving_unit_instance_id == auth_attacker.instance_id:
				has_shot = true
	
	if has_shot:
		print("SERVER FACADE: DEBUG - Attempted to shoot with a unit that has already shot this turn!")
		return
	
	# QUESTION 10: Is the attacker adjacent to an enemy unit?
	var is_in_combat = false
	var adj_units = get_adjacent_units(auth_attacker, true)
	for adj in adj_units:
		if adj.player_index != auth_attacker.player_index:
			is_in_combat = true
	
	if is_in_combat:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but unit is adjacent to an enemy!")
		return
			
	# QUESTION 11: What does it cost to shoot with this unit?
	var shoot_cost = evaluate_shoot_cost(auth_attacker)
	
	# QUESTION 12: Does the player have enough Order Points to shoot?
	if authoritative_match_state.order_points_remaining < shoot_cost:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but active player does not have enough Order Points!")
		return
	
	# QUESTION 13: Is the target a Hero, and if so are they adjacent to a friendly Troops unit?
	var has_adjacent_allies = false
	if auth_target.is_hero:
		var target_adj_units = get_adjacent_units(auth_target, true)
		for adj_unit in target_adj_units:
			if adj_unit.player_index == auth_target.player_index && adj_unit.is_hero == false:
				has_adjacent_allies = true
	
	if has_adjacent_allies:
		print("SEVER FACADE: DEBUG - Attempted to shoot, but target is a Hero and adjacent to an allied Troops unit.")
		return
	
	# QUESTION 14: Is the target in range / line of sight?
	var target_in_range = true # TO-DO: ADD SERVER-SIDE VALIDATION OF RANGE / TARGETTING!
	
	# VALIDATION COMPLETE!
	
	# FOLLOWING VALIDATION:
	# - Unlike a Move Order, the order is not resolved immediately. Results must be rolled server side, sent to
	# the client, and the client then prompted to roll the results. Client rolls, then calls resolve_shoot_order()
	
	# COMBAT RESOLUTION
	
	# 1) Determine number of dice to be rolled (hp remaining * melee_dice_per_hp)
	var num_dice = (auth_attacker.hp - auth_attacker.hp_lost) * auth_attacker.shooting_dice_per_hp
	
	# 2) Roll num dice To Hit, receive results as an Array of ints
	var TO_HIT_RESULTS = roll_dice(num_dice)
	
	# 3) Determine the target value, and any buffs To Hit
	var to_hit_target = auth_attacker.shooting_to_hit
	var buff_to_hit = auth_attacker.buff_to_hit
	
	# 3a) Apply the buffs if applicable
	if buff_to_hit:
		to_hit_target -= 1
	
	# 4) Inspect To Hit results, taking To Hit buffs into account, determine number of successes
	var num_to_hit_successes = count_successful_rolls(TO_HIT_RESULTS, to_hit_target)
	
	# 5) Roll the successes again To Break, receive results as an Array of ints
	var TO_BREAK_RESULTS = roll_dice(num_to_hit_successes)
	
	# 6) Determine if the attacker has +1 To Break vs the target
	var buff_to_break = unit_has_advantage(auth_attacker, auth_target) || auth_attacker.buff_to_break
	
	# 7) Determine if the target has +1 To Armour
	var buff_to_armour = auth_target.buff_to_armour
	
	# 8) Calculate the target (base + buff_to_armour - buff_to_break)
	var to_break_target = auth_target.armour + (buff_to_armour as int) - (buff_to_break as int)
	
	# 9) Inspect To Break results, taking modifiers into account, determine number of successes
	var num_to_break_successes = count_successful_rolls(TO_BREAK_RESULTS, to_break_target)
	
	# 10) Calculate total damage (Damage * number of To Break successes)
	var TOTAL_DAMAGE = auth_attacker.shooting_damage * num_to_break_successes
	
	# MATCH STATE UPDATE
	
	# 1) Set awaiting combat roll (used on the client side to initiate dice roll procedure)
	authoritative_match_state.active_player_awaiting_shoot_roll = true
	
	# 2) Set pending attacker and target instance IDs
	authoritative_match_state.pending_attacker_instance_id = auth_attacker.instance_id
	authoritative_match_state.pending_target_instance_id = auth_target.instance_id

	# 3) Set hit, break and total damage results
	authoritative_match_state.active_player_hit_results = TO_HIT_RESULTS
	authoritative_match_state.active_player_break_results = TO_BREAK_RESULTS
	authoritative_match_state.active_player_damage_result = TOTAL_DAMAGE

	# DEBUG ONLY!
	print(auth_attacker.unit_name + " rolled " + str(num_to_hit_successes) + " successful hits against " + auth_target.unit_name + ": " + str(TO_HIT_RESULTS))
	print(auth_attacker.unit_name + " rolled " + str(num_to_break_successes) + " successful breaks against " + auth_target.unit_name + ": " + str(TO_BREAK_RESULTS))
	print(auth_attacker.unit_name + " dealt " + str(TOTAL_DAMAGE) + " Damage to " + auth_target.unit_name)
	
	# 4) Send new state to client
	# 	NOTE: The order has not been added to the Turn, the Order Points have not been subtracted, 
	#	and the Damage has not been resolved. This gets done later in resolve_shoot_order()
	send_new_state_to_client(true)

func evaluate_shoot_cost(unit_data : Unit):
	var shoot_cost = 2
	
	# if the unit is archers, check to see if they have moved in the turn
	if unit_data.unit_name == "archers":
		var has_moved = false
		var this_turn = authoritative_match_state.game_summary[-1]
		for order in this_turn.orders:
			if order is Move_Order && order.receiving_unit_instance_id == unit_data.instance_id:
				has_moved = true
		
		if has_moved == false:
			shoot_cost = 1
	
	return shoot_cost

func resolve_shoot_order(player_index : int):
	# QUESTION 1) Is there a Shoot Order pending resolution?
	if !authoritative_match_state.active_player_awaiting_shoot_roll:
		print("SERVER FACADE: DEBUG - Attempted to resolve a shoot order, but no shoot roll was pending in match state.")
		return
	
	# QUESTION 2) Do the roll results exist?
	# Note: There is a minimum guarantee of 1 To Hit results, but To Break results are not guaranteed, nor is Damage
	if authoritative_match_state.active_player_hit_results.size() < 1:
		print("SERVER FACADE: DEBUG - Attempted to resolve a shoot order, but no roll results were found in match state.")
		return
	
	# VALIDATED, NOW RESOLVE
	
	# 0) Fetch the attacker and target by instance id
	var auth_attacker = get_unit_by_instance_id(authoritative_match_state.pending_attacker_instance_id)
	if auth_attacker == null:
		print("SERVER FACADE: DEBUG - Attempted to fetch pending attacker when resolving Shoot Order, but no unit was found.")
		return
	
	var auth_target = get_unit_by_instance_id(authoritative_match_state.pending_target_instance_id)
	if auth_target == null:
		print("SERVER FACADE: DEBUG - Attempted to fetch pending target when resolving Shoot Order, but no unit was found.")
		return
	
	# 1) Calculate the cost of the Fight Order (FUTURE - FIGHT ORDERS COULD COST VARIABLE AMOUNT)
	var shoot_cost = evaluate_shoot_cost(auth_attacker)
	
	# 2) Subtract the cost from Order Points
	authoritative_match_state.order_points_remaining -= shoot_cost
	
	# 3) Deal damage to the target
	auth_target.hp_lost += authoritative_match_state.active_player_damage_result
	
	# 4) Determine if target was killed, resolve dead unit if so
	var target_killed = auth_target.hp_lost >= auth_target.hp
	
	# 7) Create an Order summary
	var shoot_order = Shoot_Order.new(player_index, shoot_cost, auth_attacker.instance_id, auth_attacker.unit_name, auth_target.instance_id, 
	auth_target.unit_name, target_killed, authoritative_match_state.active_player_hit_results.size(), authoritative_match_state.active_player_break_results.size(),
	authoritative_match_state.active_player_damage_result)
	
	if target_killed:
		resolve_dead_unit(auth_target, player_index)
	
	# 8) Remove all pending combat roll state
	reset_pending_combat_state()
	
	# 9) Add order to Turn summary
	add_order_to_turn_summary(shoot_order)
	
	# 10) CONTINUE GAME LOOP (CHECK FOR TURN ROTATION, CHECK FOR GAME OVER, ETC) - New state gets sent through this method call
	continue_game_loop()
	
func resolve_cavalry_push(push_target : Unit, away_from : Vector2, distance : int):
	# 1) Determine which space the target should be pushed to
	var target_origin = push_target.grid_xy
	var new_pos = null
	
	if target_origin == Vector2(away_from.x, away_from.y - 1):
		# target is north from attacker, set new pos to north space
		new_pos = Vector2(target_origin.x, target_origin.y - 1)
	elif target_origin == Vector2(away_from.x, away_from.y + 1):
		# target is south from attacker, set new pos to south space
		new_pos = Vector2(target_origin.x, target_origin.y + 1)
	elif target_origin == Vector2(away_from.x + 1, away_from.y):
		# target is east from attacker, set new pos to east space
		new_pos = Vector2(target_origin.x + 1, target_origin.y)
	elif target_origin == Vector2(away_from.x - 1, away_from.y):
		# target is west from attacker, set new pos to west space
		new_pos = Vector2(target_origin.x - 1, target_origin.y)
	
	if new_pos == null:
		print("SERVER FACADE: DEBUG - Could not determine pushing cavalry unit's spatial relationship to target.")
		return
	
	# 2) Determine if that space is free
	var free_space = false
	if authoritative_match_state.grid_array[new_pos.x][new_pos.y] in [0]:
		free_space = true
	
	# 3) Move target to new space, update target unit's grid_xy property
	if free_space:
		push_target.grid_xy = new_pos
		authoritative_match_state.grid_array[new_pos.x][new_pos.y] = push_target
		authoritative_match_state.grid_array[target_origin.x][target_origin.y] = 0
	
func resolve_dead_unit(unit_data : Unit, player_index : int):
	# 1) Add unit to dead units tray
	authoritative_match_state.player_dead_units_tray[player_index].append(unit_data)
	
	# 2) If unit was the General, add flag
	if unit_data.is_general:
		authoritative_match_state.game_summary[-1].player_general_died_this_turn[player_index] = true
		authoritative_match_state.player_general_dead[player_index] = true
	
	# 3) Remove unit from board
	var x = unit_data.grid_xy.x
	var y = unit_data.grid_xy.y
	authoritative_match_state.grid_array[x][y] = 0

func unit_has_advantage(attacker : Unit, target : Unit):
	if attacker.unit_name == "infantry" && target.unit_name == "cavalry":
		return true
	elif attacker.unit_name == "cavalry" && target.unit_name == "archers":
		return true
	elif attacker.unit_name == "archers" && target.unit_name == "infantry":
		return true
	else:
		return false

func reset_pending_combat_state():
	authoritative_match_state.pending_attacker_instance_id = ""
	authoritative_match_state.pending_target_instance_id = ""
	authoritative_match_state.active_player_awaiting_fight_roll = false
	authoritative_match_state.active_player_awaiting_shoot_roll = false
	authoritative_match_state.active_player_hit_results = []
	authoritative_match_state.active_player_break_results = []
	authoritative_match_state.active_player_damage_result = 0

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
	else:
		return null

func get_unit_by_instance_id(instance_id : String):
	for x in authoritative_match_state.grid_array.size():
		for y in authoritative_match_state.grid_array[x].size():
			if authoritative_match_state.grid_array[x][y] is Unit:
				if authoritative_match_state.grid_array[x][y].instance_id == instance_id:
					return authoritative_match_state.grid_array[x][y]
	return null

func get_players_general(player_index : int):
	var general = null
	
	for unit in authoritative_match_state.player_army_list[player_index]:
		if unit.is_general:
			general = get_unit_by_instance_id(unit.instance_id)
		else:
			print("DEBUG - " + unit.instance_id + " was not deemed to be the general")
	
	# will be null if the player's general is dead
	return general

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
		if is_within_grid(square):
			if authoritative_match_state.grid_array[square.x][square.y] is Unit:
				adjacent_units.append(authoritative_match_state.grid_array[square.x][square.y])
	
	return adjacent_units

func get_neighbouring_squares(origin: Vector2, get_diagonals : bool):
	var north = Vector2(origin.x, origin.y - 1)
	var south = Vector2(origin.x, origin.y + 1)
	var east = Vector2(origin.x + 1, origin.y)
	var west = Vector2(origin.x - 1, origin.y)
	
	if get_diagonals == false:
		return [north, south, east, west]
	
	var northwest = Vector2(origin.x - 1, origin.y - 1)
	var northeast = Vector2(origin.x + 1, origin.y - 1)
	var southwest = Vector2(origin.x - 1, origin.y + 1)
	var southeast = Vector2(origin.x + 1, origin.y + 1)
	
	return [north, northeast, northwest, south, southeast, southwest, east, west]

func get_legal_squares(speed : int, origin : Vector2, include_origin : bool, terrain_blocks : bool, other_units_block : bool):
	if speed < 1:
		assert(false, "ERROR - Server Facade attempted to get legal squares for non-valid distance " + str(speed))
		return
	
	var blocked_list = []
	
	if terrain_blocks:
		blocked_list.append('T')
		
	var frontier = [] # format: arrays with two values [node, distance]
	frontier.append([origin, 0])
	var reached = [] # ... ideally this would be a Set
	reached.append(origin)
	
	while frontier.size() > 0:
		var popped = frontier.pop_front()
		var current = popped[0]
		var distance = popped[1]
		
		if distance < speed:
			for next in get_neighbouring_squares(current, false):
				if next not in reached and is_within_grid(next):
					# skip over cells containing terrain
					if authoritative_match_state.grid_array[next.x][next.y] not in blocked_list:
						# depending on boolean flag, do or do not skip over squares containing units
						if (other_units_block && !authoritative_match_state.grid_array[next.x][next.y] is Unit) || !other_units_block:
							frontier.append([next, distance + 1])
							# because Godot does not have Sets, manually check before adding to reached:
							if next not in reached:
								reached.append(next)
	
	if !include_origin:
		# do not include the origin square in legal squares
		reached.erase(origin)
	return reached

func get_unit_on_square(square : Vector2):
	if is_within_grid(square):
		if authoritative_match_state.grid_array[square.x][square.y] is Unit:
			return authoritative_match_state.grid_array[square.x][square.y]
		else:
			return null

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
		var turn_score = calculate_turn_score()
		authoritative_match_state.player_score[authoritative_match_state.active_player] += turn_score
		complete_turn_summary(turn_score)
		
		#3) ROTATE PLAYER TURN
		roll_new_turn()
	
	# 2) CHECK FOR GAME OVER STATE, END GAME IF SO
	if (authoritative_match_state.player_score[0] - authoritative_match_state.player_score[1] >= authoritative_match_state.WIN_CON_POINTS_LEAD):
		print("SERVER: DEBUG - Player 1 has won the game!")
		# TO-DO: MOVE TO GAMEOVER STATE
	elif (authoritative_match_state.player_score[1] - authoritative_match_state.player_score[0] >= authoritative_match_state.WIN_CON_POINTS_LEAD):
		print("SERVER: DEBUG - Player 2 has won the game!")
		# TO-DO: MOVE TO GAMEOVER STATE
	
	# 3) SEND OUT NEW STATE
	send_new_state_to_client(true)

func calculate_turn_score():
	var player_index = authoritative_match_state.active_player
	var general = get_players_general(player_index)
	
	var top_dz_y = authoritative_match_state.PLAYER_DZ_RECT[1][1].y
	var bottom_dz_y = authoritative_match_state.PLAYER_DZ_RECT[0][0].y
	
	# 1) Is General over the deployment line (or dead)?
	var general_over_line = false
	if general != null:
		if general.grid_xy.y > top_dz_y && general.grid_xy.y < bottom_dz_y:
			general_over_line = true
	elif authoritative_match_state.player_general_dead[player_index]:
		general_over_line = true
	else:
		assert(false, "ERROR - Could not fetch the general from match state to evaluate player's score!")
	
	# 2) For each objective: are there more friendly units than enemy units on the objective? (Is the General on one the player controls?)
	var points_from_objectives = 0
	
	# (do not bother checking objectives if General is in deployment)
	if general_over_line:
		for obj in authoritative_match_state.OBJECTIVES:
			var obj_squares = get_legal_squares(2, obj, true, false, false)
			var general_on_objective = false
			
			var units_on_obj = []
			for square in obj_squares:
				var unit = get_unit_on_square(square)
				if unit != null:
					units_on_obj.append(unit)
			
			var player_num_units = [0, 0]
			for unit in units_on_obj:
				if unit.player_index == authoritative_match_state.active_player && unit.is_general:
					general_on_objective = true
				player_num_units[unit.player_index] += 1
			
			if authoritative_match_state.active_player == 0:
				if player_num_units[0] > player_num_units[1]:
					points_from_objectives += 1
					if general_on_objective:
						points_from_objectives += 1
			elif authoritative_match_state.active_player == 1:
				if player_num_units[1] > player_num_units[0]:
					points_from_objectives += 1
					if general_on_objective:
						points_from_objectives += 1
	
	# 3) Was the enemy General slain this turn?
	var general_slain_this_turn = authoritative_match_state.game_summary[-1].player_general_died_this_turn[1 - player_index] as int
	
	# 4) Return the total score: points_from_obj + general_slain
	return general_slain_this_turn + points_from_objectives

func is_turn_over():
	# TO-DO: Account for situations such as Orcs who may have 0 Order Points but may still be able to issue orders
	return authoritative_match_state.order_points_remaining <= 0

func roll_new_turn(): # Apart from initialising game loop, this is the only time a new Turn object is ever created
	var new_player_index = 1 - authoritative_match_state.active_player
	authoritative_match_state.active_player = new_player_index
	authoritative_match_state.order_points_remaining = authoritative_match_state.MAX_ORDER_POINTS # (FUTURE - E.g. Elves may have 1 extra, or steal 1, etc.)
	authoritative_match_state.game_summary.append(Turn.new(new_player_index))

func is_within_grid(coords : Vector2):
	var width_ok = coords.x >= 0 && coords.x < authoritative_match_state.GRID_WIDTH
	var height_ok = coords.y >= 0 && coords.y < authoritative_match_state.GRID_HEIGHT
	return width_ok && height_ok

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
		player_1_roll = roll_dice(1)[0]
		player_2_roll = roll_dice(1)[0]
	
	if player_1_roll > player_2_roll:
		authoritative_match_state.prio_winner = 0
	else:
		authoritative_match_state.prio_winner = 1
	
	return [player_1_roll, player_2_roll]

func roll_dice(num_dice : int):
	var results = []
	for dice in num_dice:
		var result = RandomNumberGenerator.new().randi_range(1, 6)
		results.append(result)
	return results

func DEBUG_roll_all_as_value(num_dice : int, value : int):
	var output = []
	for num in num_dice:
		output.append(value)
	return output

func count_successful_rolls(roll_results : Array, target_value : int):
	var count = 0
	for roll in roll_results:
		if roll >= target_value:
			count += 1
	return count

func notify_roll_completed(player : int):
	# flag players that have completed their roll
	if authoritative_match_state.is_priority:
		authoritative_match_state.player_awaiting_priority_roll[player] = false
		send_new_state_to_client(true)
	
		# if both players have completed their roll, begin game loop
		if authoritative_match_state.player_awaiting_priority_roll.all(func(value): return value == false):
			authoritative_match_state.is_priority = false
			initialise_game_loop()
			return
	
	# if a pending Fight roll was completed, resolve that combat
	if authoritative_match_state.active_player_awaiting_fight_roll:
		resolve_fight_order(player)
		return
	
	# if a pending Shoot roll was completed, resolve that combat
	if authoritative_match_state.active_player_awaiting_shoot_roll:
		resolve_shoot_order(player)
		return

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
