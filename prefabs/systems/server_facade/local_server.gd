extends Game_Server
class_name Local_Server

var authoritative_match_state : Match_State = null
var rng : RandomNumberGenerator = null

var remote_client : Remote_Client = null # Server_Remote instance, for online play only

func _init(server_facade : Server_Facade):
	super(server_facade)
	
	# Initialise the dice roller, calling randomize() only once
	self.rng = RandomNumberGenerator.new()
	self.rng.randomize()

	if MatchSettings.is_online_game:
		remote_client = Remote_Client.new(self)

func _ready():
	pass
		
func perform_match_setup(p1_army_list : Dictionary, p2_army_list : Dictionary):
	# Create Match State in order to get instance IDs for units
	authoritative_match_state = Match_State.new()

	var unpacked_army_list_p1 = unpack_army_list(p1_army_list, 0)
	var unpacked_army_list_p2 = unpack_army_list(p2_army_list, 1)

	create_new_match_state(unpacked_army_list_p1, unpacked_army_list_p2)
	
	# In online game, signal to client that it is ok to load into the game
	if MatchSettings.is_online_game:
		NetworkSettings.connected_peer.matcha_peer.send_event("game_ready")
	
	send_new_state_to_client(true)

func resume_match(state : Match_State):
	authoritative_match_state = state
	
	# In online game, signal to client that it is ok to load into the game
	if MatchSettings.is_online_game:
		NetworkSettings.connected_peer.matcha_peer.send_event("game_ready")
	
	send_new_state_to_client(false)

func unpack_army_list(basic_list : Dictionary, player_index : int):
	var faction = basic_list["faction"]
	
	var general = create_new_hero(basic_list['general'], faction, create_instance_id(basic_list['general'], player_index), player_index, true)
	
	var heroes = []
	for basic_hero in basic_list['heroes']:
		var hero = create_new_hero(basic_hero, faction, create_instance_id(basic_hero, player_index), player_index, false)
		heroes.append(hero)
	
	var troops = []	
	for basic_troop in basic_list['troops']:
		var troop = create_new_troop(basic_troop, faction, create_instance_id(basic_troop, player_index), player_index)
		troops.append(troop)
	
	return Army_List.new(player_index, faction, general, heroes, troops)

func create_new_hero(unit_name : String, faction : String, instance_id : String, player_index : int, is_general : bool):
	var hero : Hero_Unit = null
	
	if unit_name == 'warmaster':
		hero = Warmaster_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0), is_general)
	elif unit_name == 'wizard':
		hero = Wizard_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0), is_general)
	elif unit_name == 'drummer':
		hero = Drummer_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0), is_general)
	elif unit_name == 'cleric':
		hero = Cleric_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0), is_general)
	else:
		assert(false, "ERROR - Did not recognise simple unit name string when attempting to create a Hero.")
		return null
	
	return hero

func create_new_troop(unit_name : String, faction : String, instance_id : String, player_index : int):
	var troop : Troops_Unit = null
	
	if unit_name == "infantry_level1":
		troop = Infantry_Level1_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0))
	elif unit_name == "infantry_level2":
		troop = Infantry_Level2_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0))
	elif unit_name == "infantry_level3":
		troop = Infantry_Level3_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0))
	elif unit_name == "cavalry_level1":
		troop = Cavalry_Level1_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0))
	elif unit_name == "cavalry_level2":
		troop = Cavalry_Level2_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0))
	elif unit_name == "cavalry_level3":
		troop = Cavalry_Level3_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0))
	elif unit_name == "archers_level1":
		troop = Archers_Level1_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0))
	elif unit_name == "archers_level2":
		troop = Archers_Level2_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0))
	elif unit_name == "archers_level3":
		troop = Archers_Level3_Unit.new(player_index, instance_id, faction, 0, Vector2(0,0))
	elif unit_name == "zombie":
		troop = Zombie_Unit.new(player_index, instance_id, 0, Vector2(0,0))
	else:
		assert(false, "ERROR - Did not recognise simple unit name string when attempting to create a Troop.")
		return null
	
	return troop

func create_new_match_state(player_1_army_list : Army_List, player_2_army_list : Army_List):
	authoritative_match_state.set_new_match_state(MatchSettings.scenario, player_1_army_list, player_2_army_list)

func create_instance_id(unit_name : String, player_index : int):
	var this_id = authoritative_match_state.next_instance_id
	authoritative_match_state.next_instance_id += 1
	return unit_name + "-" + str(player_index) + "-" + str(this_id)

func submit_action_deployment(player_index : int, submitted_deployments : Array):
	# submittable_deployments: Array of Dicts, schema { 'unit': String (instance_id), 'new_pos': Vector2 }
	
	# 1) Ensure that the player is allowed to deploy (their deployment tray is not empty)
	if authoritative_match_state.player_data[player_index].deployment_tray.size() == 0 || authoritative_match_state.player_data[player_index].can_deploy == false:
		print("SERVER FACADE: DEBUG - Attempted to deploy, but the player is not permitted to deploy at this time!")
		return
	
	# Store data about validation while iterating over submission
	var resolvable_deployments = [] # schema { 'unit': Unit, 'new_pos': Vector2 }
	
	var completed_units = []
	var spaces_taken = []
	
	# 2) For each submitted deployment:
	for deployment in submitted_deployments:
		var submitted_instance_id = deployment['unit']
		var pos = deployment['new_pos']
		
		# 2a) Check that the unit exists in tray
		var auth_unit = null
		for unit in authoritative_match_state.player_data[player_index].deployment_tray:
			if unit.instance_id == submitted_instance_id:
				auth_unit = unit
				break
		
		if auth_unit == null:
			print("SERVER FACADE: DEBUG - Attempted to deploy, but could not resolve one of the units from match state deployment tray!")
			return
		
		# 2b) Check that the unit is not already in completed_units
		if auth_unit in completed_units:
			print("SERVER FACADE: DEBUG - Attempted to deploy, but unit was found to be duplicated in submitted deployments!")
			return
		
		# 2c) Check that the destination is within the grid
		if !is_within_grid(pos):
			print("SERVER FACADE: DEBUG - Attempted to deploy, but the destination square was not on the grid!")
			return
		
		# 2d) Check that the destination does not appear in spaces_taken
		if pos in spaces_taken:
			print("SERVER FACADE: DEBUG - Attempted to deploy, but multiple units attempted to occupy the same square!")
			return
		
		# 2e) Check that the destination appears in the player's deployment squares
		if pos not in authoritative_match_state.scenario.player_deployment_squares[player_index]:
			print("SERVER FACADE: DEBUG - Attempted to deploy, but a destination square was not within the player's deployment zone!")
			return
		
		# 2f) Check that the destination does not contain terrain
		if authoritative_match_state.grid_array[pos.x][pos.y] in ["BT", "OT"]:
			print("SERVER FACADE: DEBUG - Attempted to deploy, but a destination square was found to contain terrain!")
			return
		
		# VALID DEPLOYMENT!
		
		# Create a resolvable_entry, using the auth_unit reference from the match state deploy tray
		resolvable_deployments.append({
			'unit': auth_unit,
			'new_pos': pos
		})
	
	# 3) With all deployments now validated, iterate over resolvable_deployments and resolve them:
	for deployment in resolvable_deployments:
		var auth_unit : Unit = deployment['unit']
		var pos : Vector2 = deployment['new_pos']
		
		# 3a) Place unit at coordinates in grid_array
		authoritative_match_state.grid_array[pos.x][pos.y] = auth_unit
		
		# 3b) Update the unit's grid_xy property
		authoritative_match_state.grid_array[pos.x][pos.y].grid_xy = pos
		
		# 3c) Remove the unit from the player's deployment tray
		authoritative_match_state.player_data[player_index].deployment_tray.erase(auth_unit)
	
	# 4) Set can_deploy to false
	authoritative_match_state.player_data[player_index].can_deploy = false
	
	# 5) Continue deploy loop (check for opponent's completion, progress to priority, etc.)
	continue_deployment_loop()

func submit_action_move_unit(submitted_unit_instance_id : String, player : int, coords : Vector2):
	# QUESTION 1: Is it currently the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to move, but it is not the game loop.")
		return
	
	# QUESTION 2: Is it the player's turn?
	if !authoritative_match_state.active_player == player:
		print("SERVER FACADE: DEBUG - Attempted to move, but local player is not active player!")
		return
		
	# QUESTION 3: Is there already a combat order pending? (FUTURE - Check for any other kind of orders that are not instantly resolved)
	if authoritative_match_state.pending_combat_data != null:
		print("SERVER FACADE: DEBUG - Attempted to move, but a combat roll is already pending in match state.")
		return
		
	# QUESTION 3: Does this unit exist in our auth state?
	var auth_unit = get_unit_by_instance_id(submitted_unit_instance_id)
	if auth_unit == null:
		print("SERVER FACADE: DEBUG - Attempted to move, but no corresponding unit was found in auth state?")
		return

	# QUESTION 4: Do they own this unit?
	if !auth_unit.player_index == player:
		print("SERVER FACADE: DEBUG - Attempted to move, but local player does not own this unit!")
		return

	# QUESTION 5: What does it cost to Move this unit?
	var move_cost = evaluate_move_cost(auth_unit)
	
	# QUESTION 6: Does the player have enough Order Points for the cost?
	if authoritative_match_state.order_points_remaining < move_cost:
		print("SERVER FACADE: DEBUG - Attempted to move, but active player does not have enough Order Points!")
		return
	
	# QUESTION 7: Is the target a legal move square?
	var legal_squares = get_legal_squares(player, auth_unit.speed, auth_unit.grid_xy, false, true, true, true)
	
	# Ensure that the destination square is in range - Also, do not allow the player to "Move" onto the square they are already on
	if auth_unit.grid_xy == coords || coords not in legal_squares: 
		print("SERVER FACADE: DEBUG - Attempted to move, but target square is not a legal move!")
		return
		
	# FOLLOWING VALIDATION:
	
	# 1) CREATE AN ORDER SUMMARY
	var move_order = Move_Order.new(player, move_cost, auth_unit.instance_id, auth_unit.pretty_name)

	# 2) RESOLVE UNIT MOVE
	resolve_move_unit(auth_unit, coords)
	
	# 4) SUBTRACT MOVE COST FROM ACTIVE PLAYER'S ORDER POINTS
	resolve_subtract_order_points(move_cost, "MOVE ORDER")
	
	# 5) ADD ORDER SUMMARY TO PLAYER'S TURN SUMMARY
	add_order_to_turn_summary(move_order)
	
	# 5) CONTINUE GAME LOOP (CHECK FOR TURN ROTATION, CHECK FOR GAME OVER, ETC) - New state gets sent through this method call
	continue_game_loop(false)

func evaluate_move_cost(unit_data: Unit):
	var move_cost = 0
	var ENEMY_RANGE = 4
	
	# Move Order costs 1 if there are enemies within 4
	var enemies = get_enemies_in_range(unit_data, ENEMY_RANGE)
	if enemies.size() > 0 && !unit_data is Zombie_Unit:
		move_cost = 1

	# Move Order costs 1 if unit has received any other orders this turn
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Combat_Order:
			if order.attacker_instance_id == unit_data.instance_id:
				move_cost = 1
		elif order is Move_Order || order is Ability_Order:
			if order.receiving_unit_instance_id == unit_data.instance_id:
				move_cost = 1
	
	# Move Order costs 2 if unit is adjacent to an enemy
	var enemies_adjacent = get_adjacent_enemies(unit_data, false).size() > 0
	if enemies_adjacent:
		move_cost = 2
	
	# Move Order resets to 0 if the elves passive is in effect
	if unit_data.faction == "elves":
		if elves_passive_applies(unit_data):
			move_cost = 0
	
	return move_cost

func submit_action_fight(submitted_attacker_instance_id : String, player : int, submitted_target_instance_id : String):
	# QUESTION 1: Is it currently the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to fight, but it is not the game loop.")
		return
	
	# QUESTION 2: Is it the player's turn?
	if !authoritative_match_state.active_player == player:
		print("SERVER FACADE: DEBUG - Attempted to fight, but local player is not active player!")
		return
	
	# QUESTION 3: Is there already a combat order pending?
	if authoritative_match_state.pending_combat_data != null:
		print("SERVER FACADE: DEBUG - Attempted to fight, but a combat roll is already pending in match state.")
		return
		
	# QUESTION 4: Does the attacking unit exist in our auth state?
	var auth_attacker = get_unit_by_instance_id(submitted_attacker_instance_id)
	if auth_attacker == null:
		print("SERVER FACADE: DEBUG - Attempted to fight, but no corresponding unit was found in auth state for the attacker.")
		return

	# QUESTION 5: Does the targeted unit exist in our auth state?
	var auth_target = get_unit_by_instance_id(submitted_target_instance_id)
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
			if order.attacker_instance_id == auth_attacker.instance_id:
				has_fought = true
	
	if has_fought:
		print("SERVER FACADE: DEBUG - Attempted to fight with a unit that has already fought this turn!")
		return
	
	# QUESTION 8: What does it cost to Fight with this unit?
	var fight_cost = evaluate_fight_cost(auth_attacker)
	
	# QUESTION 9: Does the player have enough Order Points for the cost?
	if authoritative_match_state.order_points_remaining < fight_cost:
		print("SERVER FACADE: DEBUG - Attempted to fight, but active player does not have enough Order Points!")
		return
	
	# QUESTION 10: Is the target unit in the list of the attacker's valid targets?
	var legal_fight_squares = []
	
	var north = Vector2(auth_attacker.grid_xy.x, auth_attacker.grid_xy.y - 1)
	var south = Vector2(auth_attacker.grid_xy.x, auth_attacker.grid_xy.y + 1)
	var east = Vector2(auth_attacker.grid_xy.x + 1, auth_attacker.grid_xy.y)
	var west = Vector2(auth_attacker.grid_xy.x - 1, auth_attacker.grid_xy.y)
	
	if evaluate_can_fight_diagonally(auth_attacker):
		var northeast = Vector2(auth_attacker.grid_xy.x + 1, auth_attacker.grid_xy.y - 1)
		var northwest = Vector2(auth_attacker.grid_xy.x - 1, auth_attacker.grid_xy.y - 1)
		var southeast = Vector2(auth_attacker.grid_xy.x + 1, auth_attacker.grid_xy.y + 1)
		var southwest = Vector2(auth_attacker.grid_xy.x - 1, auth_attacker.grid_xy.y + 1)

		legal_fight_squares = [north, northeast, northwest, south, southeast, southwest, east, west]
	else:
		legal_fight_squares = [north, south, east, west]
	
	if auth_target.grid_xy not in legal_fight_squares:
		print("SERVER FACADE: DEBUG - Attempted to target an invalid unit with a Fight Order!")
		return
	
	# FOLLOWING VALIDATION:
	# - Unlike a Move Order, the order is not resolved immediately. Results must be rolled server side, sent to
	# the client, and the client then prompted to roll the results. Client rolls, then calls resolve_fight_order()
	
	# COMBAT RESOLUTION
	
	# 1) Determine number of dice to be rolled (hp remaining * melee_dice_per_hp)
	var num_dice
	if auth_attacker.faction == "orcs" && auth_attacker is Troops_Unit:
		# Orc Troops add 5 to their dice when injured (to a max of their total HP)
		var total = auth_attacker.hp_total
		var remaining = total - auth_attacker.hp_lost
		num_dice = min(total, remaining + 7)
	else:
		# All other units subtract their lost hp from their total to determine the number of dice they roll
		num_dice = auth_attacker.hp_total - auth_attacker.hp_lost
	
	# 2) Roll num dice To Hit, receive results as an Array of ints
	var TO_HIT_RESULTS = roll_dice(num_dice)

	# If the attack is an Infantry unit, determine the number of automatic 6's To Hit they are eligible for
	var num_auto_hits : int = 0
	if auth_attacker is Infantry_Unit:
		num_auto_hits = get_num_infantry_auto_hits(auth_attacker)

	# Apply auto-sixes
	if num_auto_hits > 0 && num_auto_hits <= num_dice:
		for i in range(0, num_auto_hits):
			TO_HIT_RESULTS[i] = 6
	elif num_auto_hits > 0 && num_auto_hits > num_dice:
		for i in range(0, num_dice):
			TO_HIT_RESULTS[i] = 6
	
	# 3) Determine the target value, and any buffs To Hit
	var to_hit_target = auth_attacker.melee.to_hit
	var buff_to_hit = objective_to_hit_buff_applies(auth_attacker)
	
	# 3a) Apply the buffs if applicable
	if buff_to_hit:
		to_hit_target -= 1
	
	# 4) Inspect To Hit results, taking To Hit buffs into account, determine number of successes
	var num_to_hit_successes = count_successful_rolls(TO_HIT_RESULTS, to_hit_target)
	
	# 5) Roll the successes again To Break, receive results as an Array of ints
	var TO_BREAK_RESULTS = roll_dice(num_to_hit_successes)
	
	# 7) Determine if the target has +1 To Armour
	var buff_to_armour = false
	
	# 8) Calculate the target (base + buff_to_armour - buff_to_break)
	var to_break_target = auth_target.armour + (buff_to_armour as int)
	
	# PLACEHOLDER - no auto breaks exist in the rules yet
	var num_auto_breaks : int = 0

	# 9) Inspect To Break results, taking modifiers into account, determine number of successes
	var num_to_break_successes = count_successful_rolls(TO_BREAK_RESULTS, to_break_target)
	
	# 10) Calculate total damage (Damage * number of To Break successes)
	# SOURCES OF +1 DAMAGE:
	# - Humans Faction Passive - Troops that have half HP or less remaining get +1 Damage
	# - Rock/Paper/Scissors - Awards +1 Damage if unit has advantage
	var bonus_damage = 0
	if unit_has_advantage(auth_attacker, auth_target):
		bonus_damage += 1
	if auth_attacker.faction == "humans":
		if humans_passive_applies(auth_attacker):
			bonus_damage += 1
	var TOTAL_DAMAGE = (auth_attacker.melee.damage + bonus_damage) * num_to_break_successes
	
	# MATCH STATE UPDATE
	
	# 1) Generate pending combat data
	var data = Pending_Melee_Data.new(player, auth_attacker.instance_id, auth_target.instance_id,
	buff_to_hit, false, buff_to_armour, to_hit_target, to_break_target, (auth_attacker.melee.damage + bonus_damage), TO_HIT_RESULTS,
	TO_BREAK_RESULTS, TOTAL_DAMAGE, num_auto_hits, num_auto_breaks)
	authoritative_match_state.pending_combat_data = data

	# 2) Send new state to client
	# 	NOTE: The order has not been added to the Turn, the Order Points have not been subtracted, 
	#	and the Damage has not been resolved. This gets done later in resolve_fight_order()
	send_new_state_to_client(true)

func evaluate_fight_cost(unit_data : Unit):
	if unit_data.faction != "orcs":
		return 1
	
	var orcs_ability_active = false
	var num_free_fights = 0
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Orcs_Order:
			orcs_ability_active = true
		elif order is Fight_Order:
			if order.cost == 0:
				num_free_fights += 1
	
	if orcs_ability_active && num_free_fights < 3:
		return 0
	else:
		return 1

func resolve_fight_order(player_index : int):
	# QUESTION 1) Is there a Fight Order pending resolution?
	if authoritative_match_state.pending_combat_data == null:
		print("SERVER FACADE: DEBUG - Attempted to resolve a Fight Order, but pending combat data was null.")
		return
	elif !authoritative_match_state.pending_combat_data is Pending_Melee_Data:
		print("SERVER FACADE: DEBUG - Attempted to resolve a Fight Order, but found an unexpected type in pending data.")
		return
		
	# QUESTION 2) Is the submitting player the same as the attacking player?
	if authoritative_match_state.pending_combat_data.attacking_player_id != player_index:
		print("SERVER FACADE: DEBUG - Attempted to resolve a Fight Order, but the player is not the attacking player!")
		return
	
	# QUESTION 3) Do the roll results exist?
	# Note: There is a minimum guarantee of 1 To Hit results, but To Break results are not guaranteed, nor is Damage
	if authoritative_match_state.pending_combat_data.to_hit_results.size() < 1:
		print("SERVER FACADE: DEBUG - Attempted to resolve a fight order, but no roll results were found in match state.")
		return
	
	# VALIDATED, NOW RESOLVE
	
	# 0) Fetch the attacker and target by instance id
	var auth_attacker = get_unit_by_instance_id(authoritative_match_state.pending_combat_data.attacker_instance_id)
	if auth_attacker == null:
		print("SERVER FACADE: DEBUG - Attempted to fetch pending attacker when resolving Fight Order, but no unit was found.")
		return
	
	var auth_target = get_unit_by_instance_id(authoritative_match_state.pending_combat_data.target_instance_id)
	if auth_target == null:
		print("SERVER FACADE: DEBUG - Attempted to fetch pending target when resolving Fight Order, but no unit was found.")
		return
	
	# 1) Calculate the cost of the Fight Order
	var fight_cost = evaluate_fight_cost(get_unit_by_instance_id(authoritative_match_state.pending_combat_data.attacker_instance_id))
	print("SERVER FACADE: DEBUG - Inside resolve_fight_order(), resolved fight cost to be " + str(fight_cost))
	
	# 2) Subtract the cost from Order Points
	resolve_subtract_order_points(fight_cost, "FIGHT ORDER")
	
	# 3) Determine if target was killed, resolve dead unit if so
	var target_killed = (auth_target.hp_lost + authoritative_match_state.pending_combat_data.total_damage) >= auth_target.hp_total
	
	# 4) Create an Order summary
	var fight_order = Fight_Order.new(player_index, fight_cost, auth_attacker.instance_id, auth_attacker.pretty_name,
	auth_target.instance_id, auth_target.pretty_name, authoritative_match_state.pending_combat_data.to_hit_results.size(), authoritative_match_state.pending_combat_data.to_break_results.size(),
	authoritative_match_state.pending_combat_data.total_damage, target_killed)
	
	# 5) Resolve damage or death
	if target_killed:
		resolve_dead_unit(auth_target)
	elif authoritative_match_state.pending_combat_data.total_damage > 0:
		resolve_unit_damage(auth_target, authoritative_match_state.pending_combat_data.total_damage)
	
	# 6) Remove all pending combat roll state
	reset_pending_combat_state()
	
	# 7) Add order to Turn summary
	add_order_to_turn_summary(fight_order)
	
	# 8) Add Event to this turn
	authoritative_match_state.events_this_turn.append(Unit_Fought_Event.new(auth_attacker.instance_id, auth_target.grid_xy))
	
	# 8) CONTINUE GAME LOOP (CHECK FOR TURN ROTATION, CHECK FOR GAME OVER, ETC) - New state gets sent through this method call
	continue_game_loop(false)

func submit_action_shoot(submitted_attacker_instance_id : String, player : int, submitted_target_instance_id : String):
	# QUESTION 1: Is it currently the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but it is not the game loop.")
		return
	
	# QUESTION 2: Is it the player's turn?
	if !authoritative_match_state.active_player == player:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but local player is not active player!")
		return

	# QUESTION 3: Is there already a combat order pending?
	if authoritative_match_state.pending_combat_data != null:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but a combat roll is already pending in match state.")
		return
	
	# QUESTION 4: Does the attacking unit exist in auth_state?
	var auth_attacker = get_unit_by_instance_id(submitted_attacker_instance_id)
	if auth_attacker == null:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but no corresponding unit was found in auth state for the attacker.")
		return
	
	# QUESTION 5: Does the targetted unit exist in auth_state?
	var auth_target = get_unit_by_instance_id(submitted_target_instance_id)
	if auth_target == null:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but no corresponding unit was found in auth state for the target.")
		return
	
	# QUESTION 6: Does the player own the attacking unit?
	if !auth_attacker.player_index == player:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but local player does not own the attacking unit!")
		print("Attacker player index: " + str(auth_attacker.player_index) + ", Submitted player index: " + str(player))
		return
	
	# QUESTION 7: Does the target belong to their opponent?
	if auth_target.player_index == player:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but local player owns the target unit!")
		return
	
	# QUESTION 8: Does the attacker have a shooting profile?
	if auth_attacker.shooting == null:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but the unit does not have a shooting profile!")
		return
	
	# QUESTION 9: Did the attacker already receive a Shoot Order this turn?
	var has_shot = false
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Shoot_Order:
			if order.attacker_instance_id == auth_attacker.instance_id:
				has_shot = true
	
	if has_shot:
		print("SERVER FACADE: DEBUG - Attempted to shoot with a unit that has already shot this turn!")
		return
	
	# QUESTION 10: Is the attacker adjacent to an enemy unit?
	var is_in_combat = false
	var adj_units = get_adjacent_units(auth_attacker, false)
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
	if auth_target is Hero_Unit:
		var target_adj_units = get_adjacent_units(auth_target, false)
		for adj_unit in target_adj_units:
			if adj_unit.player_index == auth_target.player_index && adj_unit is Hero_Unit == false:
				has_adjacent_allies = true
	
	if has_adjacent_allies:
		print("SEVER FACADE: DEBUG - Attempted to shoot, but target is a Hero and adjacent to an allied Troops unit.")
		return
	
	# QUESTION 14: Is the target in range / line of sight?
	var shoot_squares = get_legal_squares(player, auth_attacker.shooting.range, auth_attacker.grid_xy, false, true, false, false)
	
	if auth_target.grid_xy not in shoot_squares:
		print("SERVER FACADE: DEBUG - Attempted to shoot, but target is not in range!")
		return
	
	# VALIDATION COMPLETE!
	
	# FOLLOWING VALIDATION:
	# - Unlike a Move Order, the order is not resolved immediately. Results must be rolled server side, sent to
	# the client, and the client then prompted to roll the results. Client rolls, then calls resolve_shoot_order()
	
	# COMBAT RESOLUTION
	
	# 1) Determine number of dice to be rolled (hp remaining * melee_dice_per_hp)
	var num_dice = auth_attacker.hp_total - auth_attacker.hp_lost
	
	# 2) Roll num dice To Hit, receive results as an Array of ints
	var TO_HIT_RESULTS = roll_dice(num_dice)
	
	# If the attacker is an Archers unit, determine the number of automatic 6's To Hit they are eligible for
	var num_auto_hits : int = 0
	if auth_attacker is Archers_Unit:
		num_auto_hits = get_num_archers_auto_hits(auth_attacker)

	# Apply auto-sixes
	if num_auto_hits > 0 && num_auto_hits <= num_dice:
		for i in range(0, num_auto_hits):
			TO_HIT_RESULTS[i] = 6
	elif num_auto_hits > 0 && num_auto_hits > num_dice:
		for i in range(0, num_dice):
			TO_HIT_RESULTS[i] = 6

	# 3) Determine the target value, and any buffs To Hit
	var to_hit_target = auth_attacker.shooting.to_hit
	var buff_to_hit = objective_to_hit_buff_applies(auth_attacker)
	
	# 3a) Apply the buffs if applicable
	if buff_to_hit:
		to_hit_target -= 1
	
	# 4) Inspect To Hit results, taking To Hit buffs into account, determine number of successes
	var num_to_hit_successes = count_successful_rolls(TO_HIT_RESULTS, to_hit_target)
	
	# 5) Roll the successes again To Break, receive results as an Array of ints
	var TO_BREAK_RESULTS = roll_dice(num_to_hit_successes)
	
	# PLACEHOLDER - no auto break rules in place yet
	var num_auto_breaks : int = 0

	# 6) Determine if the target has +1 To Armour
	var buff_to_armour = false
	
	# 7) Calculate the target (base + buff_to_armour - buff_to_break)
	var to_break_target = auth_target.armour + (buff_to_armour as int)
	
	# 8) Inspect To Break results, taking modifiers into account, determine number of successes
	var num_to_break_successes = count_successful_rolls(TO_BREAK_RESULTS, to_break_target)
	
	# 9) Calculate total damage (Damage * number of To Break successes) - Add +1 Damage if the unit has advantage against its target
	var TOTAL_DAMAGE = (auth_attacker.shooting.damage + (unit_has_advantage(auth_attacker, auth_target) as int)) * num_to_break_successes
	
	# MATCH STATE UPDATE
	
	# 1) Generate pending combat data
	var data = Pending_Shoot_Data.new(player, auth_attacker.instance_id, auth_target.instance_id,
	buff_to_hit, false, buff_to_armour, to_hit_target, to_break_target, (auth_attacker.shooting.damage + (unit_has_advantage(auth_attacker, auth_target) as int)), TO_HIT_RESULTS,
	TO_BREAK_RESULTS, TOTAL_DAMAGE, num_auto_hits, num_auto_breaks)
	authoritative_match_state.pending_combat_data = data
	
	# 4) Send new state to client
	# 	NOTE: The order has not been added to the Turn, the Order Points have not been subtracted, 
	#	and the Damage has not been resolved. This gets done later in resolve_shoot_order()
	send_new_state_to_client(true)

func evaluate_shoot_cost(unit_data : Unit):
	var shoot_cost = 2
	
	# if the unit is archers, check to see if they have moved in the turn
	if unit_data is Archers_Unit:
		var has_moved = false
		for event in authoritative_match_state.events_this_turn:
			if event is Unit_Moved_Event:
				if event.unit_instance_id == unit_data.instance_id:
					has_moved = true
		
		if has_moved == false:
			shoot_cost = 1
	
	return shoot_cost

func submit_action_end_turn(player_index : int):
	if authoritative_match_state.active_player == player_index:
		continue_game_loop(true)

func submit_action_march(submitted_unit_instance_id : String, player : int, coords : Vector2): # Array of Dicts, schema: { 'unit': String (instance_id), 'new_pos': Vector2 }
	# QUESTION 1: Is it currently the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to March, but it is not the game loop.")
		return
	
	# QUESTION 2: Is it the player's turn?
	if !authoritative_match_state.active_player == player:
		print("SERVER FACADE: DEBUG - Attempted to March, but local player is not active player!")
		return
		
	# QUESTION 3: Is there already a combat order pending? (FUTURE - Check for any other kind of orders that are not instantly resolved)
	if authoritative_match_state.pending_combat_data != null:
		print("SERVER FACADE: DEBUG - Attempted to March, but a combat roll is already pending in match state.")
		return
		
	# QUESTION 3: Does this unit exist in our auth state?
	var auth_unit = get_unit_by_instance_id(submitted_unit_instance_id)
	if auth_unit == null:
		print("SERVER FACADE: DEBUG - Attempted to March, but no corresponding unit was found in auth state?")
		return

	# QUESTION 4: Do they own this unit?
	if !auth_unit.player_index == player:
		print("SERVER FACADE: DEBUG - Attempted to March, but local player does not own this unit!")
		return
	
	# QUESTION ?: Has this unit already received an order this turn? (Units cannot march if they have received other orders in the turn)
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Combat_Order:
			if order.attacker_instance_id == auth_unit.instance_id:
				print("SERVER FACADE: DEBUG - Attempted to March, but this unit has already received an order!")
				return
		elif order is Move_Order || order is March_Order || order is Ability_Order:
			if order.receiving_unit_instance_id == auth_unit.instance_id:
				print("SERVER FACADE: DEBUG - Attempted to March, but this unit has already received an order!")
				return
	
	# QUESTION ?: Was the unit adjacent to enemies at the start of this move? (DO NOT include diagonals in this search)
	if get_adjacent_enemies(auth_unit, false).size() > 0:
		print("SERVER FACADE: DEBUG - Attempted to March, but this unit was adjacent to an enemy!")
		return false
	
	# QUESTION ?: Does the destination square have enemies adjacent, INCLUDING diagonally? (SKIP if unit is a Zombie)
	if !auth_unit is Zombie_Unit && get_adjacent_enemies_at_position(coords, player, true).size() > 0:
		print("SERVER FACADE: DEBUG - Attempted to March, but the destination square was adjacent to an enemy!")
		return false

	# QUESTION 5: What does it cost to Move this unit?
	var march_cost = 0
	
	# QUESTION 6: Does the player have enough Order Points for the cost?
	if authoritative_match_state.order_points_remaining < march_cost:
		print("SERVER FACADE: DEBUG - Attempted to March, but active player does not have enough Order Points!")
		return
	
	# QUESTION 7: Is the target a legal move square? (We have already ruled out destinations that are adjacent to enemies)
	var legal_squares = get_legal_squares(player, auth_unit.speed, auth_unit.grid_xy, false, true, true, true)
	
	# Ensure that the destination square is in range - Also, do not allow the player to "Move" onto the square they are already on
	if auth_unit.grid_xy == coords || coords not in legal_squares: 
		print("SERVER FACADE: DEBUG - Attempted to March, but target square is not a legal move!")
		return
		
	# FOLLOWING VALIDATION:
	
	# 1) CREATE AN ORDER SUMMARY
	var march_order = March_Order.new(player, march_cost, auth_unit.instance_id, auth_unit.pretty_name)

	# 2) RESOLVE UNIT MOVE
	resolve_move_unit(auth_unit, coords)
	
	# 4) SUBTRACT MARCH COST FROM ACTIVE PLAYER'S ORDER POINTS
	resolve_subtract_order_points(march_cost, "MARCH ORDER")
	
	# 5) ADD ORDER SUMMARY TO PLAYER'S TURN SUMMARY
	add_order_to_turn_summary(march_order)
	
	# 5) CONTINUE GAME LOOP (CHECK FOR TURN ROTATION, CHECK FOR GAME OVER, ETC) - New state gets sent through this method call
	continue_game_loop(false)

func submit_action_cleric_ability(submitted_unit_instance_id : String, player_index : int, submitted_target_instance_id : String):
	# 0) Is it the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to use Cleric Ability, but it is not the game loop.")
		return
	
	# 1) Is it the player's turn?
	if authoritative_match_state.active_player != player_index:
		print("SERVER FACADE: DEBUG - Attempted to use Cleric Ability, but player was not the active player!")
		return
	
	# 2) Does a corresponding unit exist in auth state?
	var auth_unit = get_unit_by_instance_id(submitted_unit_instance_id) as Unit
	if auth_unit == null:
		print("SERVER FACADE: DEBUG - Attempted to use Cleric Ability, but could not resolve a Cleric unit in authoritative state!")
		return
	
	# 3) Does a corresponding target exist in auth state?
	var auth_target = get_unit_by_instance_id(submitted_target_instance_id) as Unit
	if auth_target == null:
		print("SERVER FACADE: DEBUG - Attempted to use Cleric Ability, but could not resolve a target unit in authoritative state!")
		return

	# 4) Ensure that the target unit is not the unit that received the order (the Cleric cannot heal themselves)
	if auth_unit.instance_id == auth_target.instance_id:
		print("SERVER FACADE: DEBUG - Attempted to use Cleric Ability, but the Cleric attempted to heal themself!")
		return
	
	# 4) Is the unit that received the order a Hero?
	if !auth_unit is Hero_Unit:
		print("SERVER FACADE: DEBUG - Attempted to use Cleric Ability, but the specified unit is not a Hero Unit!")
		return
	
	# 5) Is the unit a Cleric?
	if !auth_unit is Cleric_Unit:
		print("SERVER FACADE: DEBUG - Attempted to use Cleric Ability, but the specified unit is not a Cleric Unit!")
		return
	
	# 6) Has this unit already used their ability on this turn?
	var used_ability_this_turn = false
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Cleric_Order:
			if order.receiving_unit_instance_id == auth_unit.instance_id:
				used_ability_this_turn = true
	
	if used_ability_this_turn:
		print("SERVER FACADE: DEBUG - Attempted to use Cleric Ability, but this unit has already used their ability this turn!")
		return
	
	# 7) What does it cost to use this ability? Does the player have enough Order Points?
	var ability_cost = evaluate_ability_cost(auth_unit)
	if authoritative_match_state.order_points_remaining < ability_cost:
		print("SERVER FACADE: DEBUG - Attempted to use Cleric Ability, but player does not have enough Order Points!")
		return
	
	# ORDER VALIDATED! NOW RESOLVE
	
	const ABILITY_RANGE = 3
	const HEALING_AMOUNT = 3
	
	# 1) Get all friendly units in range (including self)
	var squares_in_range = get_legal_squares(player_index, ABILITY_RANGE, auth_unit.grid_xy, true, false, false, false)
	
	# 2) Ensure the target is in range
	if auth_target.grid_xy not in squares_in_range:
		print("SERVER FACADE: DEBUG - Attempted to use Cleric Ability, but the target was not in range!")
		return
	
	# 2) Resolve healing on the target
	var original_hp_lost = auth_target.hp_lost
	resolve_heal_unit(auth_target, original_hp_lost)
	
	# 3) Subtract Order Points
	resolve_subtract_order_points(ability_cost, "ABILITY")
	
	# 4) Create Order object, add it to Turn summary
	var order = Cleric_Order.new(player_index, ability_cost, auth_unit.instance_id, auth_unit.pretty_name, auth_target.instance_id, auth_target.pretty_name, original_hp_lost)
	add_order_to_turn_summary(order)
	
	# 5) Continue game loop
	continue_game_loop(false)

func submit_action_wizard_ability(submitted_unit_instance_id : String, player_index : int):
	# 0) Is it the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to use Wizard Ability, but it is not the game loop.")
		return
	
	# 1) Is it the player's turn?
	if authoritative_match_state.active_player != player_index:
		print("SERVER FACADE: DEBUG - Attempted to use Wizard Ability, but player was not the active player!")
		return
	
	# 2) Does a corresponding unit exist in auth state?
	var auth_unit = get_unit_by_instance_id(submitted_unit_instance_id) as Unit
	if auth_unit == null:
			print("SERVER FACADE: DEBUG - Attempted to use Wizard Ability, but could not resolve a unit in authoritative state!")
			return
	
	# 2) Is the unit a Hero?
	if !auth_unit is Hero_Unit:
		print("SERVER FACADE: DEBUG - Attempted to use Wizard Ability, but the specified unit is not a Hero Unit!")
		return
	
	# 3) Is the unit a Wizard?
	if !auth_unit is Wizard_Unit:
		print("SERVER FACADE: DEBUG - Attempted to use Wizard Ability, but the specified unit is not a Wizard Unit!")
		return
	
	# 4) Has this unit already used their ability on this turn?
	var used_ability_this_turn = false
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Wizard_Order:
			if order.receiving_unit_instance_id == auth_unit.instance_id:
				used_ability_this_turn = true
	
	if used_ability_this_turn:
		print("SERVER FACADE: DEBUG - Attempted to use Wizard Ability, but this unit has already used their ability this turn!")
		return
	
	# 5) What does it cost to use this ability? Does the player have enough Order Points?
	var ability_cost = evaluate_ability_cost(auth_unit)
	if authoritative_match_state.order_points_remaining < ability_cost:
		print("SERVER FACADE: DEBUG - Attempted to use Wizard Ability, but player does not have enough Order Points!")
		return
	
	# ORDER VALIDATED! NOW RESOLVE
	
	const ABILITY_RANGE = 5
	
	# 1) Determine targets in range
	var ability_squares = get_legal_squares(player_index, ABILITY_RANGE, auth_unit.grid_xy, false, false, false, false)
	var eligible_units = []
	for square in ability_squares:
		var unit = get_unit_on_square(square)
		if unit != null:
			if unit.player_index != authoritative_match_state.active_player:
				eligible_units.append(unit)
	
	# 2) Separate eligible units into the direction they will be pushed
	var push_right = []
	var push_left = []
	var push_up = []
	var push_down = []

	var wizard_x = auth_unit.grid_xy.x
	var wizard_y = auth_unit.grid_xy.y

	for target in eligible_units:
		var target_x = target.grid_xy.x
		var target_y = target.grid_xy.y

		# PUSH RIGHT IF: Target has same y, but greater x than Wizard
		if target_y == wizard_y && target_x > wizard_x:
			push_right.append(target)
		
		# PUSH LEFT IF: Target has same y, but lesser x than Wizard
		elif target_y == wizard_y && target_x < wizard_x:
			push_left.append(target)
		
		# PUSH UP IF: Target has a lesser y than Wizard
		elif target_y < wizard_y:
			push_up.append(target)
		
		# PUSH DOWN IF: Target has a greater y than Wizard
		elif target_y > wizard_y:
			push_down.append(target)
	
	# For each group of units, sort them by a coordinate so that they are ordered from furthest away to closest
	push_right.sort_custom(func(a,b): return a.grid_xy.x > b.grid_xy.x)
	push_left.sort_custom(func(a,b): return a.grid_xy.x < b.grid_xy.x)
	push_up.sort_custom(func(a,b): return a.grid_xy.y < b.grid_xy.y)
	push_down.sort_custom(func(a,b): return a.grid_xy.y > b.grid_xy.y)

	# Queue these moves, with their potential destination squares
	var moves = [] # Array of Dicts, schema: { target : Unit, first_square : Vector2, second_square : Vector2, third_square : Vector2 }

	for target in push_right:
		moves.append({
			"target": target,
			"first_square": Vector2(target.grid_xy.x + 1, target.grid_xy.y),
			"second_square": Vector2(target.grid_xy.x + 2, target.grid_xy.y),
			"third_square": Vector2(target.grid_xy.x + 3, target.grid_xy.y),
		})
	
	for target in push_left:
		moves.append({
			"target": target,
			"first_square": Vector2(target.grid_xy.x - 1, target.grid_xy.y),
			"second_square": Vector2(target.grid_xy.x - 2, target.grid_xy.y),
			"third_square": Vector2(target.grid_xy.x - 3, target.grid_xy.y),
		})
	
	for target in push_up:
		moves.append({
			"target": target,
			"first_square": Vector2(target.grid_xy.x, target.grid_xy.y - 1),
			"second_square": Vector2(target.grid_xy.x, target.grid_xy.y - 2),
			"third_square": Vector2(target.grid_xy.x, target.grid_xy.y - 3),
		})
	
	for target in push_down:
		moves.append({
			"target": target,
			"first_square": Vector2(target.grid_xy.x, target.grid_xy.y + 1),
			"second_square": Vector2(target.grid_xy.x, target.grid_xy.y + 2),
			"third_square": Vector2(target.grid_xy.x, target.grid_xy.y + 3),
		})

	# Resolve these moves
	var num_pushes_resolved : int = 0

	for move in moves:
		var target : Unit = move.target
		var first_square : Vector2 = move.first_square
		var second_square : Vector2 = move.second_square
		var third_square : Vector2 = move.third_square

		if is_within_grid(first_square):
			var first_value = authoritative_match_state.grid_array[first_square.x][first_square.y]
			if first_value not in [0]:
				# Nowhere for this unit to move - skip them entirely
				continue
		else:
			continue
		
		if is_within_grid(second_square):
			var second_value = authoritative_match_state.grid_array[second_square.x][second_square.y]
			if second_value not in [0]:
				# No second square for this unit to move into - resolve move to first square
				resolve_move_unit(target, first_square)
				num_pushes_resolved += 1
				continue
		else:
			# No second square for this unit to move into - resolve move to first square
			resolve_move_unit(target, first_square)
			num_pushes_resolved += 1
			continue
		
		if is_within_grid(third_square):
			var third_value = authoritative_match_state.grid_array[third_square.x][third_square.y]
			if third_value not in [0]:
				# No third square available, move to second
				resolve_move_unit(target, second_square)
				num_pushes_resolved += 1
				continue
			else:
				resolve_move_unit(target, third_square)
				num_pushes_resolved += 1
				continue
		else:
			# No third square available, move to second
			resolve_move_unit(target, second_square)
			num_pushes_resolved += 1
			continue
	
	# Subtract Order Points
	resolve_subtract_order_points(ability_cost, "ABILITY")
	
	# Create Order object, add it to Turn summary
	var order = Wizard_Order.new(player_index, ability_cost, auth_unit.instance_id, auth_unit.pretty_name, num_pushes_resolved)
	add_order_to_turn_summary(order)
	
	# 5) Continue game loop
	continue_game_loop(false)

func submit_action_warmaster_ability(submitted_unit_instance_id : String, submitted_target_instance_id : String, player_index : int):
	# 0) Is it the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to use Warmaster Ability, but it is not the game loop.")
		return
	
	# 1) Is it the player's turn?
	if authoritative_match_state.active_player != player_index:
		print("SERVER FACADE: DEBUG - Attempted to use Warmaster Ability, but player was not the active player!")
		return
	
	# 2) Does a corresponding unit exist in auth state for the Warmaster?
	var auth_unit = get_unit_by_instance_id(submitted_unit_instance_id) as Unit
	if auth_unit == null:
			print("SERVER FACADE: DEBUG - Attempted to use Warmaster Ability, but could not resolve a unit in authoritative state!")
			return
	
	# 3) Does a corresponding unit exist in auth state for the target?
	var auth_target = get_unit_by_instance_id(submitted_target_instance_id) as Unit
	if auth_target == null:
			print("SERVER FACADE: DEBUG - Attempted to use Warmaster Ability, but could not resolve a unit in authoritative state!")
			return
	
	# 4) Is the target an enemy unit?
	if auth_target.player_index == auth_unit.player_index:
		print("SERVER FACADE: DEBUG - Attempted to use Warmaster Ability, but the target was not an enemy unit!")
		return
	
	# 5) Is the unit a Hero?
	if !auth_unit is Hero_Unit:
		print("SERVER FACADE: DEBUG - Attempted to use Warmaster Ability, but the specified unit is not a Hero Unit!")
		return
	
	# 6) Is the unit a Warmaster?
	if !auth_unit is Warmaster_Unit:
		print("SERVER FACADE: DEBUG - Attempted to use Warmaster Ability, but the specified unit is not a Warmaster Unit!")
		return
	
	# 7) Has this unit already used their ability on this turn?
	var used_ability_this_turn = false
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Wizard_Order:
			if order.receiving_unit_instance_id == auth_unit.instance_id:
				used_ability_this_turn = true
	
	if used_ability_this_turn:
		print("SERVER FACADE: DEBUG - Attempted to use Warmaster Ability, but this unit has already used their ability this turn!")
		return
	
	# 8) What does it cost to use this ability? Does the player have enough Order Points?
	var ability_cost = evaluate_ability_cost(auth_unit)
	if authoritative_match_state.order_points_remaining < ability_cost:
		print("SERVER FACADE: DEBUG - Attempted to use Warmaster Ability, but player does not have enough Order Points!")
		return
	
	# 8) Determine if the movement is Left/Right/Up/Down
	var first_square
	var second_square
	var third_square
	var true_destination_square
	
	const ABILITY_RANGE = 4
	
	if auth_unit.grid_xy.x == auth_target.grid_xy.x:
		# Check that the distance on the shared axis is within the ability range
		if !(abs(auth_unit.grid_xy.x - auth_target.grid_xy.x) <= ABILITY_RANGE):
			print("SERVER FACADE: DEBUG - Attempted to use Warmaster Ability, but the target was not in range!")
			return
		
		if auth_target.grid_xy.y > auth_unit.grid_xy.y: 
			# Target is below
			first_square = Vector2(auth_target.grid_xy.x, auth_target.grid_xy.y - 1)
			second_square = Vector2(auth_target.grid_xy.x, auth_target.grid_xy.y - 2)
			third_square = Vector2(auth_target.grid_xy.x, auth_target.grid_xy.y - 3)
		elif auth_target.grid_xy.y < auth_unit.grid_xy.y: 
			# Target is above
			first_square = Vector2(auth_target.grid_xy.x, auth_target.grid_xy.y + 1)
			second_square = Vector2(auth_target.grid_xy.x, auth_target.grid_xy.y + 2)
			third_square = Vector2(auth_target.grid_xy.x, auth_target.grid_xy.y + 3)
	elif auth_unit.grid_xy.y == auth_target.grid_xy.y:
		# Check that the distance on the shared axis is within the ability range
		if !(abs(auth_unit.grid_xy.y - auth_target.grid_xy.y) <= ABILITY_RANGE):
			print("SERVER FACADE: DEBUG - Attempted to use Warmaster Ability, but the target was not in range!")
			return
		
		if auth_target.grid_xy.x > auth_unit.grid_xy.x:
			# Target is to the right
			first_square = Vector2(auth_target.grid_xy.x - 1, auth_target.grid_xy.y)
			second_square = Vector2(auth_target.grid_xy.x - 2, auth_target.grid_xy.y)
			third_square = Vector2(auth_target.grid_xy.x - 3, auth_target.grid_xy.y)
		elif auth_target.grid_xy.x < auth_unit.grid_xy.x:
			# Target is to the left
			first_square = Vector2(auth_target.grid_xy.x + 1, auth_target.grid_xy.y)
			second_square = Vector2(auth_target.grid_xy.x + 2, auth_target.grid_xy.y)
			third_square = Vector2(auth_target.grid_xy.x + 3, auth_target.grid_xy.y)
	else:
		print("SERVER FACADE: DEBUG - Attempted to resolve Warmaster Ability, but target was not found to share a cardinal direction with Warmaster!")
		return
	
	# 9) Check if the first square is empty, if not, deny the action
	if is_within_grid(first_square):
			if authoritative_match_state.grid_array[first_square.x][first_square.y] not in [0]:
				print("SERVER FACADE: DEBUG - Attempted to resolve Warmaster Ability, but the first square was blocked!")
				return
	
	# 10) Check if the second square is empty, if not, use the first square
	if is_within_grid(second_square):
		if authoritative_match_state.grid_array[second_square.x][second_square.y] not in [0]:
			true_destination_square = first_square
		else:
			# Check if the third square is empty, if not, use the second square, else use the third square
			if authoritative_match_state.grid_array[third_square.x][third_square.y] not in [0]:
				true_destination_square = second_square
			else:
				true_destination_square = third_square

	# ORDER VALIDATED! NOW RESOLVE
	
	# Resolve the move
	resolve_move_unit(auth_target, true_destination_square)
	
	# Subtract Order Points
	resolve_subtract_order_points(ability_cost, "ABILITY")
	
	# Create Order object, add it to Turn summary
	var order = Warmaster_Order.new(player_index, ability_cost, auth_unit.instance_id, auth_unit.pretty_name, auth_target.instance_id, auth_target.pretty_name)
	add_order_to_turn_summary(order)
	
	# 5) Continue game loop
	continue_game_loop(false)

func submit_action_drummer_ability(submitted_unit_instance_id : String, player_index : int):
	# 0) Is it the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to use Drummer Ability, but it is not the game loop.")
		return
	
	# 1) Is it the player's turn?
	if authoritative_match_state.active_player != player_index:
		print("SERVER FACADE: DEBUG - Attempted to use Drummer Ability, but player was not the active player!")
		return
	
	# 2) Does a corresponding unit exist in auth state for the Drummer?
	var auth_unit = get_unit_by_instance_id(submitted_unit_instance_id) as Unit
	if auth_unit == null:
			print("SERVER FACADE: DEBUG - Attempted to use Drummer Ability, but could not resolve a unit in authoritative state!")
			return
	
	# 3) Is the unit a Hero?
	if !auth_unit is Hero_Unit:
		print("SERVER FACADE: DEBUG - Attempted to use Drummer Ability, but the specified unit is not a Hero Unit!")
		return
	
	# 4) Is the unit a Drummer?
	if !auth_unit is Drummer_Unit:
		print("SERVER FACADE: DEBUG - Attempted to use Drummer Ability, but the specified unit is not a Warmaster Unit!")
		return
	
	# 5) Has this unit already used their ability on this turn?
	var used_ability_this_turn = false
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Drummer_Order:
			if order.receiving_unit_instance_id == auth_unit.instance_id:
				used_ability_this_turn = true
	
	if used_ability_this_turn:
		print("SERVER FACADE: DEBUG - Attempted to use Drummer Ability, but this unit has already used their ability this turn!")
		return
	
	# 6) What does it cost to use this ability? Does the player have enough Order Points?
	var ability_cost = evaluate_ability_cost(auth_unit)
	if authoritative_match_state.order_points_remaining < ability_cost:
		print("SERVER FACADE: DEBUG - Attempted to use Drummer Ability, but player does not have enough Order Points!")
		return

	# BASIC VALIDATION COMPLETE, NOW RESOLVE ALL HEALING
	
	const ABILITY_RANGE = 3
	const NON_COMBAT_HEALING = 2
	const COMBAT_HEALING = 3
	
	var eligible_units = []
	
	# Find all friendly Troops in range, add them to eligible units ONLY if they have taken damage
	var units_in_range = get_allies_in_range(auth_unit, ABILITY_RANGE)
	print("NUM ALLIES IN RANGE " + str(units_in_range.size()))
	
	for unit in units_in_range:
		if unit.player_index != auth_unit.player_index:
			continue
		
		if !unit is Troops_Unit:
			continue
		
		if unit.hp_lost == 0:
			continue
		
		eligible_units.append(unit)
	
	# Now iterate over these eligible units, and resolve healing on them for a value depending on whether or not they are adjacent to enemies
	for unit in eligible_units:
		var is_adjacent = get_adjacent_enemies(unit, false)
		if is_adjacent:
			resolve_heal_unit(unit, COMBAT_HEALING)
			print("SERVER: Healed unit " + unit.pretty_name + " for " + str(COMBAT_HEALING))
		else:
			resolve_heal_unit(unit, NON_COMBAT_HEALING)
			print("SERVER: Healed unit " + unit.pretty_name + " for " + str(NON_COMBAT_HEALING))
	
	# 2) Subtract Order Points from player
	resolve_subtract_order_points(ability_cost, "ABILITY")
	
	var drummer_order = Drummer_Order.new(authoritative_match_state.active_player, ability_cost, auth_unit.instance_id, auth_unit.pretty_name, eligible_units.size())
	
	# 5) Add the Order to game summary
	add_order_to_turn_summary(drummer_order)
	
	# 6) Continue the game loop (false indicates that a new turn should not be forced)
	continue_game_loop(false)

func submit_action_humans_ability(player_index : int):
	# 0) Is it the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to use Faction Ability, but it is not the game loop.")
		return
	
	# 1) Is it the player's turn?
	if authoritative_match_state.active_player != player_index:
		print("SERVER FACADE: DEBUG - Attempted to use Humans Faction Ability, but player was not the active player!")
		return
	
	# 2) Is the player's faction Humans?
	if authoritative_match_state.player_data[player_index].army_list.faction != "humans":
		print("SERVER FACADE: DEBUG - Attempted to use Humans Faction Ability, but player was not playing Humans!")
		return
	
	# 3) Does the player have the requisite Morale points?
	const ORDER_POINTS_COST = 0
	const MORALE_COST = 5
	if authoritative_match_state.player_data[player_index].morale < MORALE_COST:
		print("SERVER FACADE: DEBUG - Attempted to use Humans Faction Ability, but player did not have enough Morale!")
		return
	
	# VALIDATED, NOW RESOLVE
	
	# 1) Set player's Morale back to 0
	authoritative_match_state.player_data[player_index].morale = 0
	
	# 2) Create the Order
	var order = Humans_Order.new(player_index, ORDER_POINTS_COST)
	
	# 3) Add it to Turn summary
	add_order_to_turn_summary(order)
	
	# 4) Continue game loop
	continue_game_loop(false)

func submit_action_orcs_ability(player_index : int):
	# 0) Is it the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to use Faction Ability, but it is not the game loop.")
		return
	
	# 1) Is it the player's turn?
	if authoritative_match_state.active_player != player_index:
		print("SERVER FACADE: DEBUG - Attempted to use Orcs Faction Ability, but player was not the active player!")
		return
	
	# 2) Is the player's faction Orcs?
	if authoritative_match_state.player_data[player_index].army_list.faction != "orcs":
		print("SERVER FACADE: DEBUG - Attempted to use Orcs Faction Ability, but player was not playing Orcs!")
		return
	
	# 3) Does the player have the requisite Morale points?
	const ORDER_POINTS_COST = 0
	const MORALE_COST = 5
	if authoritative_match_state.player_data[player_index].morale < MORALE_COST:
		print("SERVER FACADE: DEBUG - Attempted to use Orcs Faction Ability, but player did not have enough Morale!")
		return
	
	# VALIDATED, NOW RESOLVE
	
	# 1) Set player's Morale back to 0
	authoritative_match_state.player_data[player_index].morale = 0
	
	# 2) Create the Order
	var order = Orcs_Order.new(player_index, ORDER_POINTS_COST)
	
	# 3) Add it to Turn summary
	add_order_to_turn_summary(order)
	
	# 4) Continue game loop
	continue_game_loop(false)

func submit_action_undead_ability(submittable_units : Array, player_index : int):
	# 0) Is it the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to use Faction Ability, but it is not the game loop.")
		return
	
	# 1) Is it the player's turn?
	if authoritative_match_state.active_player != player_index:
		print("SERVER FACADE: DEBUG - Attempted to use Undead Faction Ability, but player was not the active player!")
		return
	
	# 2) Is the player's faction Undead?
	if authoritative_match_state.player_data[player_index].army_list.faction != "undead":
		print("SERVER FACADE: DEBUG - Attempted to use Undead Faction Ability, but player was not playing Undead!")
		return
	
	# 3) Does the player have the requisite Morale points?
	const ORDER_POINTS_COST = 0
	const MORALE_COST = 5
	if authoritative_match_state.player_data[player_index].morale < MORALE_COST:
		print("SERVER FACADE: DEBUG - Attempted to use Undead Faction Ability, but player did not have enough Morale!")
		return
	
	# BASIC VALIDATION COMPLETE

	# PER-UNIT VALIDATION
	var auth_units = []

	for unit in submittable_units:
		var auth_unit = get_unit_by_instance_id(unit) as Unit
		if auth_unit == null:
			print("SERVER FACADE: DEBUG - Attempted to use Undead Ability, but could not resolve a unit in authoritative state!")
			return
		
		if auth_unit.player_index != player_index:
			print("SERVER FACADE: DEBUG - Attempted to use Undead Ability, but player does not own a submitted unit!")
			return
		
		if !auth_unit is Zombie_Unit:
			print("SERVER FACADE: DEBUG - Attempted to use Undead Ability, but a submitted unit was not a Zombie!")
			return
		
		auth_units.append(auth_unit)
	
	# For each validated Zombie, find all adjacent units and resolve damage.
	const ZOMBIE_DAMAGE = 3
	var total_damage : int = 0
	
	for unit in auth_units:
		var adj_units = get_adjacent_units(unit, false)
		
		for adj_unit in adj_units:
			resolve_unit_damage(adj_unit, ZOMBIE_DAMAGE)
			total_damage += ZOMBIE_DAMAGE
	
	# Destroy the zombie units
	for unit in auth_units:
		resolve_dead_unit(unit)
	
	# 1) Set player's Morale back to 0
	authoritative_match_state.player_data[player_index].morale = 0
	
	# 2) Create the Order
	var order = Undead_Order.new(player_index, ORDER_POINTS_COST, auth_units.size(), total_damage)
	
	# 3) Add it to Turn summary
	add_order_to_turn_summary(order)
	
	# 4) Continue game loop
	continue_game_loop(false)

func submit_action_elves_ability(player_index : int, submittable_moves : Array): # schema { 'unit': String (instance_id), 'new_pos': Vector2 }
	# 0) Is it the game loop?
	if !authoritative_match_state.is_game_loop:
		print("SERVER FACADE: DEBUG - Attempted to use Faction Ability, but it is not the game loop.")
		return
	
	# 1) Is it the player's turn?
	if authoritative_match_state.active_player != player_index:
		print("SERVER FACADE: DEBUG - Attempted to use Elves Faction Ability, but player was not the active player!")
		return
	
	# 2) Is the player's faction Elves?
	if authoritative_match_state.player_data[player_index].army_list.faction != "elves":
		print("SERVER FACADE: DEBUG - Attempted to use Elves Faction Ability, but player was not playing Elves!")
		return
	
	# Do they have enough Morale points to use this ability?
	const ORDER_POINTS_COST = 0
	const MORALE_COST = 5
	if authoritative_match_state.player_data[player_index].morale < MORALE_COST:
		print("SERVER FACADE: DEBUG - Attempted to use Elves Faction Ability, but player did not have enough Morale!")
		return
	
	# VALIDATE INDIVIDUAL MOVES
	
	var completed_units = []
	var spaces_freed = []
	var spaces_taken = []
	
	var legal_squares = []
	
	# Determine all legal teleport destinations
	for objective in authoritative_match_state.scenario.objectives:
		for square in objective.all_squares:
			var grid_space_value = authoritative_match_state.grid_array[square.x][square.y]
			
			# Skip over grid spaces containing a unit
			if grid_space_value is Unit && square not in spaces_freed:
				continue
			
			# Skip over grid spaces containing terrain
			if grid_space_value in ["BT", "OT"]:
				continue
			
			# Skip over grid spaces containing a ghost
			if square in spaces_taken:
				continue
			
			# Finally, add the square to legal squares
			legal_squares.append(square)
	
	# FOR EACH SUBMITTED MOVE:
	
	var authorised_moves : Array = [] # same schema as submittable_moves
	
	for move in submittable_moves:
		var target_coords = move['new_pos']
		
		# Does the unit exist in auth state?
		var auth_unit = get_unit_by_instance_id(move['unit'])
		if auth_unit == null:
			print("SEVER FACADE: DEBUG - Attempted to resolve a move for the Elves Faction Ability, but one of the units was not found in auth state.")
			return
		
		# Has the unit been moved already?
		if auth_unit in completed_units:
			print("SEVER FACADE: DEBUG - Attempted to resolve a move for the Elves Faction Ability, but one of the units was selected more than once.")
			return
		
		# Is the destination in legal squares?
		if target_coords not in legal_squares:
			print("SEVER FACADE: DEBUG - Attempted to resolve a move for the Elves Faction Ability, but a destination square was not in legal squares.")
			return
		
		# MOVE VALIDATED, UPDATE TEMPORARY SPACES TAKEN / FREED, ETC
		
		# Add the unit to completed_units
		completed_units.append(auth_unit)
		
		# Create an authorised moves entry (for resolving outside of this loop)
		authorised_moves.append({
			'unit': auth_unit,
			'new_pos': target_coords
		})
		
		# Add their origin to spaces_freed
		spaces_freed.append(auth_unit.grid_xy)
		
		# Add their destination to spaces_taken
		spaces_taken.append(target_coords)
		
		# Recalculate legal squares
		legal_squares = []
		for objective in authoritative_match_state.scenario.objectives:
			for square in objective.all_squares:
				var grid_space_value = authoritative_match_state.grid_array[square.x][square.y]
				
				# Skip over grid spaces containing a unit
				if grid_space_value is Unit && square not in spaces_freed:
					continue
				
				# Skip over grid spaces containing terrain
				if grid_space_value in ["BT", "OT"]:
					continue
				
				# Skip over grid spaces containing a ghost
				if square in spaces_taken:
					continue
				
				# Finally, add the square to legal squares
				legal_squares.append(square)

	# AFTER ALL MOVES VALIDATED
	
	# Resolve all moves, record instance_id and unit_name for each, to be passed into the Order object
	var target_instance_ids = []
	var target_names = []
	for auth_move in authorised_moves:
		target_instance_ids.append(auth_move['unit'].instance_id)
		target_names.append(auth_move['unit'].pretty_name)
		resolve_move_unit(auth_move['unit'], auth_move['new_pos'])
	
	# Subtract Morale from the player
	authoritative_match_state.player_data[player_index].morale = 0
	
	# Create an Elves Order object
	var order = Elves_Order.new(player_index, 0, target_instance_ids, target_names)
	
	# Add it to Turn summary
	add_order_to_turn_summary(order)
	
	# Continue game loop
	continue_game_loop(false)

func evaluate_ability_cost(unit_data : Hero_Unit):
	if unit_data.is_general:
		return 0
	else:
		return 1

func evaluate_can_fight_diagonally(unit_data : Unit):
	if !unit_data is Infantry_Unit:
		return false
	
	var moved_this_turn : bool = false
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Move_Order:
			if order.receiving_unit_instance_id == unit_data.instance_id:
				moved_this_turn = true
	
	return moved_this_turn

func resolve_shoot_order(player_index : int):
	# QUESTION 1) Is there a Combat Order pending resolution?
	if authoritative_match_state.pending_combat_data == null:
		print("SERVER FACADE: DEBUG - Attempted to resolve a Shoot Order, but pending combat data was null.")
		return
	elif !authoritative_match_state.pending_combat_data is Pending_Shoot_Data:
		print("SERVER FACADE: DEBUG - Attempted to resolve a Shoot Order, but found an unexpected type in pending data.")
		return
	
	# QUESTION 2) Is the submitting player the same as the attacking player?
	if authoritative_match_state.pending_combat_data.attacking_player_id != player_index:
		print("SERVER FACADE: DEBUG - Attempted to resolve a Shoot Order, but the player is not the attacking player!")
		return
	
	# QUESTION 3) Do the roll results exist?
	# Note: There is a minimum guarantee of 1 To Hit results, but To Break results are not guaranteed, nor is Damage
	if authoritative_match_state.pending_combat_data.to_hit_results.size() < 1:
		print("SERVER FACADE: DEBUG - Attempted to resolve a Shoot Order, but no roll results were found in match state.")
		return
	
	# VALIDATED, NOW RESOLVE
	
	# 0) Fetch the attacker and target by instance id
	var auth_attacker = get_unit_by_instance_id(authoritative_match_state.pending_combat_data.attacker_instance_id)
	if auth_attacker == null:
		print("SERVER FACADE: DEBUG - Attempted to fetch pending attacker when resolving Shoot Order, but no unit was found.")
		return
	
	var auth_target = get_unit_by_instance_id(authoritative_match_state.pending_combat_data.target_instance_id)
	if auth_target == null:
		print("SERVER FACADE: DEBUG - Attempted to fetch pending target when resolving Shoot Order, but no unit was found.")
		return
	
	# 1) Calculate the cost of the Shoot Order
	var shoot_cost = evaluate_shoot_cost(auth_attacker)
	
	# 2) Subtract the cost from Order Points
	resolve_subtract_order_points(shoot_cost, "SHOOT ORDER")

	# 3) Determine if target was killed
	var target_killed = (auth_target.hp_lost + authoritative_match_state.pending_combat_data.total_damage) >= auth_target.hp_total
	
	# 4) Create an Order summary
	var shoot_order = Shoot_Order.new(player_index, shoot_cost, auth_attacker.instance_id, auth_attacker.pretty_name, auth_target.instance_id, 
	auth_target.pretty_name, authoritative_match_state.pending_combat_data.to_hit_results.size(), authoritative_match_state.pending_combat_data.to_break_results.size(),
	authoritative_match_state.pending_combat_data.total_damage, target_killed)
	
	# 5) Resolve damage / death
	if target_killed:
		resolve_dead_unit(auth_target)
	elif authoritative_match_state.pending_combat_data.total_damage > 0:
		resolve_unit_damage(auth_target, authoritative_match_state.pending_combat_data.total_damage)
	
	# 8) Remove all pending combat roll state
	reset_pending_combat_state()
	
	# 9) Add order to Turn summary
	add_order_to_turn_summary(shoot_order)
	
	# 10) Add Event to this turn
	authoritative_match_state.events_this_turn.append(Unit_Shot_Event.new(auth_attacker.instance_id, auth_target.grid_xy))
	
	# 10) CONTINUE GAME LOOP (CHECK FOR TURN ROTATION, CHECK FOR GAME OVER, ETC) - New state gets sent through this method call
	continue_game_loop(false)

func resolve_subtract_order_points(num_points : int, order_type : String):
	if authoritative_match_state.order_points_remaining - num_points < 0:
		print("SERVER FACADE: DEBUG - Somehow reduced Order Points below 0! Latest Order was " + order_type + ", COST: " + str(num_points))
		return
	
	authoritative_match_state.order_points_remaining -= num_points

func resolve_objective_control():
	# For each objective:
	#	1) Record current owner (-1, 0 or 1)
	# 	2) Get all units from that objective
	#	3) If there are no units on it at all, keep current owner
	# 	4) Count and compare num units for player 0, player 1
	# 	5) Else if players have equal numbers, set current owner to -1
	# 	6) Else if one player has greater numbers, set them as owner

	for objective in authoritative_match_state.scenario.objectives:
		var current_owner = objective.controlling_player
		var all_units = get_units_on_objective(objective)

		# No units found on the objective - jump to checking next objective
		if all_units.size() <= 0:
			continue

		# Count the number of units that each player has on the objective
		var player_num_units = [0, 0]
		var multiplier = [1, 1]

		# If the Humans Faction Ability was used this turn, ensure that Human units count as 2 this turn
		if authoritative_match_state.player_data[0].army_list.faction == "humans" or authoritative_match_state.player_data[1].army_list.faction == "humans":
			for order in authoritative_match_state.game_summary[-1].orders:
				if order is Humans_Order:
					multiplier[order.player_index] = 3
			
			# If there are at least two turns in the game summary, check if the Humans Faction Ability was used last turn also
			if authoritative_match_state.game_summary.size() >= 2:
				for order in authoritative_match_state.game_summary[-2].orders:
					if order is Humans_Order:
						multiplier[order.player_index] = 3

		for unit in all_units:
			player_num_units[unit.player_index] += 1 * multiplier[unit.player_index]
		
		# If the player's General is still in their deployment, reduce their num units to 0
		var p0_general = get_players_general(0)
		var p0_general_over_line = true
		if p0_general != null:
			if p0_general.grid_xy in authoritative_match_state.scenario.player_deployment_squares[0]:
				player_num_units[0] = 0
		
		var p1_general = get_players_general(1)
		var p1_general_over_line = true
		if p1_general != null:
			if p1_general.grid_xy in authoritative_match_state.scenario.player_deployment_squares[1]:
				player_num_units[1] = 0
		
		# If the players are tied, the objective becomes contested and no players control it
		if player_num_units[0] == player_num_units[1]:
			objective.controlling_player = -1
			continue
		
		# If one player has a greater number than the other, set them as controlling player
		if player_num_units[0] > player_num_units[1]:
			objective.controlling_player = 0
		else:
			objective.controlling_player = 1

func resolve_undead_passive(spawn_pos : Vector2, undead_player_index : int):
	# ASSUME THAT ELIGIBILITY HAS ALREADY BEEN CHECKED INSIDE undead_passive_applies()

	# Ensure that the space is empty
	if authoritative_match_state.grid_array[spawn_pos.x][spawn_pos.y] not in [0]:
		assert(false, "ERROR - Attempted to make a Zombie in a non-empty square!")
	
	# Create the new zombie
	print("Assigning zombie to player " + str(undead_player_index + 1))
	var new_instance_id = create_instance_id("zombie", undead_player_index)
	var zombie = Zombie_Unit.new(undead_player_index, new_instance_id, 0, spawn_pos)
	
	# Increment the undead player's num_units count
	authoritative_match_state.player_data[undead_player_index].num_units += 1

	# Add them to the grid_array
	authoritative_match_state.grid_array[spawn_pos.x][spawn_pos.y] = zombie

	# Return the new instance ID from this method for use elswhere (e.g. Unit_State_Events)
	return new_instance_id

func resolve_objective_healing():
	# For each objective:
	# 1) Get all units on objective, collect in two arrays (one for each player)
	# 2) Check for at least one Hero in each array
	# 3) If a Hero exists, heal 1 on all units in that array

	const HEAL_AMOUNT : int = 1

	for objective in authoritative_match_state.scenario.objectives:
		var squares = objective.get_all_squares()
		var units = [[], []]
		var has_hero = [false, false]

		# Get the values from all objective squares in the grid array
		for square in squares:
			var value = authoritative_match_state.grid_array[square.x][square.y]

			# If the value is a unit, add it to the player's array
			if value is Unit:
				units[value.player_index].append(value)
		
		# Flag whether or not a Hero is in the array
		for player_units in units:
			for unit in player_units:
				if unit is Hero_Unit:
					has_hero[unit.player_index] = true
		
		# Heal eligible units (that have lost HP)
		for i in units.size():
			if has_hero[i]:
				for eligible_unit in units[i]:
					if eligible_unit.hp_lost > 0:
						resolve_heal_unit(eligible_unit, HEAL_AMOUNT)

func resolve_heal_unit(unit_data : Unit, heal_amount : int):
	if unit_data.hp_lost <= 0:
		return
	
	if unit_data.hp_lost - heal_amount <= 0:
		unit_data.hp_lost = 0
	else:
		unit_data.hp_lost -= heal_amount
		
	authoritative_match_state.events_this_turn.append(Unit_Healed_Event.new(unit_data.instance_id, heal_amount))

func resolve_cavalry_impact(cav_unit : Cavalry_Unit, start_pos : Vector2, end_pos : Vector2):
	# 1) ONLY RESOLVE CAV IMPACTS ON ACTIVE PLAYER'S TURN (ie do not trigger if unit is pushed or pulled on enemy turn)
	if cav_unit.player_index != authoritative_match_state.active_player:
		return
	
	# 2) Ensure that the move wasn't somehow in place
	if start_pos == end_pos:
		return
	
	# 3) Ensure that the move didn't begin adjacent to enemies
	if get_adjacent_enemies_at_position(start_pos, cav_unit.player_index, false).size() > 0:
		return
	
	# 3) Ensure that the move was in a straight line
	var straight_line = false
	if (start_pos.x == end_pos.x) || (start_pos.y == end_pos.y):
		straight_line = true
	
	if !straight_line:
		return
	
	# 4) Determine distance of move and target enemy square
	var check_square := Vector2(0,0)
	var second_square := Vector2(0,0)
	var distance := 0
	
	if start_pos.x == end_pos.x && start_pos.y > end_pos.y:
		# MOVING UP
		check_square = Vector2(end_pos.x, end_pos.y - 1)
		second_square = Vector2(end_pos.x, end_pos.y - 2)
		distance = start_pos.y - end_pos.y
	elif start_pos.x == end_pos.x && start_pos.y < end_pos.y:
		# MOVING DOWN
		check_square = Vector2(end_pos.x, end_pos.y + 1)
		second_square = Vector2(end_pos.x, end_pos.y + 2)
		distance = end_pos.y - start_pos.y
	elif start_pos.x < end_pos.x && start_pos.y == end_pos.y:
		# MOVING RIGHT
		check_square = Vector2(end_pos.x + 1, end_pos.y)
		second_square = Vector2(end_pos.x + 2, end_pos.y)
		distance = end_pos.x - start_pos.x
	elif start_pos.x > end_pos.x && start_pos.y == end_pos.y:
		# MOVING LEFT
		check_square = Vector2(end_pos.x - 1, end_pos.y)
		second_square = Vector2(end_pos.x - 2, end_pos.y)
		distance = start_pos.x - end_pos.x
	else:
		return
	
	# 5) Look for an enemy unit in that space
	var target_unit : Unit = get_unit_on_square(check_square)
	if target_unit == null:
		return
	elif target_unit.player_index == cav_unit.player_index:
		# do not apply impact hits to allies
		return
	
	# 6) Calculate damage (don't allow damage to go below 0)
	var damage = max(0, distance)
	
	# If there is a unit or terrain behind the impacted unit, deal an extra 2 Damage
	var value = authoritative_match_state.grid_array[second_square.x][second_square.y]
	if value in ["BT", "OT"] || value is Unit:
		if cav_unit is Cavalry_Level1_Unit:
			damage += 1
		if cav_unit is Cavalry_Level2_Unit:
			damage += 2
		if cav_unit is Cavalry_Level3_Unit:
			damage += 3
	
	if damage <= 0:
		return

	# 7) If the damage would kill the target, resolve death, otherwise resolve damage
	if target_unit.hp_lost + damage >= target_unit.hp_total:
		resolve_dead_unit(target_unit)
	else:
		resolve_unit_damage(target_unit, damage)

func resolve_move_unit(unit_data : Unit, new_pos : Vector2):
	# ensure that the space they are moving into is empty
	if authoritative_match_state.grid_array[new_pos.x][new_pos.y] in [0]:
		var old_pos = unit_data.grid_xy

		# ON FOREST MAPS: Check for teleporting
		if authoritative_match_state.scenario is Scenario_Forest_Biome:
			if authoritative_match_state.scenario.is_portal(new_pos):
				# Check that the opposite portal is in fact empty
				var destination = authoritative_match_state.scenario.get_destination(new_pos)
				if authoritative_match_state.grid_array[destination.x][destination.y] in [0]:
					# The destination square is empty - update the new_pos!
					new_pos = destination
		
		# ON ICE MAPS: Resolve slide
		var second_unit_slide_event : Unit_Moved_Event = null
		if authoritative_match_state.scenario is Scenario_Ice_Biome:
			# 1) Determine whether the move was 2+ squares in a straight line
			var straight_line : bool = false
			var two_squares_min : bool = false
			var first_square
			var second_square

			if old_pos.x == new_pos.x:
				straight_line = true
				if abs(old_pos.y - new_pos.y) >= 2:
					two_squares_min = true

				if old_pos.y > new_pos.y:
					# MOVING UP
					first_square = Vector2(new_pos.x, new_pos.y - 1)
					second_square = Vector2(new_pos.x, new_pos.y - 2)
				else:
					# MOVING DOWN
					first_square = Vector2(new_pos.x, new_pos.y + 1)
					second_square = Vector2(new_pos.x, new_pos.y + 2)
			elif old_pos.y == new_pos.y:
				straight_line = true
				if abs(old_pos.x - new_pos.x) >= 2:
					two_squares_min = true

				if old_pos.x > new_pos.x:
					# MOVING LEFT
					first_square = Vector2(new_pos.x - 1, new_pos.y)
					second_square = Vector2(new_pos.x - 2, new_pos.y)
				else:
					# MOVING RIGHT
					first_square = Vector2(new_pos.x + 1, new_pos.y)
					second_square = Vector2(new_pos.x + 2, new_pos.y)

			if straight_line && two_squares_min:
				# 2) Determine whether the next square along is empty
				if is_within_grid(first_square):
					var first_value = authoritative_match_state.grid_array[first_square.x][first_square.y]

					if first_value in [0]:
						# 3a) Simply move the unit an extra square and exit this process
						new_pos = first_square
					
					# 3b) If the next square contains a unit, check the square behind them also
					elif first_value is Unit && is_within_grid(second_square):
						var second_value = authoritative_match_state.grid_array[second_square.x][second_square.y]

						# 4) If the square behind the second unit is empty, move both units, else no extra movement
						if second_value in [0]:
							# Original unit moves an extra square
							new_pos = first_square

							# Create a move event for the impacted unit, and resolve their move
							second_unit_slide_event = Unit_Moved_Event.new(first_value.instance_id, first_value.grid_xy, second_square)
							authoritative_match_state.grid_array[second_square.x][second_square.y] = first_value
							authoritative_match_state.grid_array[first_value.grid_xy.x][first_value.grid_xy.y] = 0
							first_value.grid_xy = second_square
				
		unit_data.grid_xy = new_pos
		authoritative_match_state.grid_array[new_pos.x][new_pos.y] = unit_data
		authoritative_match_state.grid_array[old_pos.x][old_pos.y] = 0
		
		# create an Event
		authoritative_match_state.events_this_turn.append(Unit_Moved_Event.new(unit_data.instance_id, old_pos, new_pos))
		
		# If a second unit was caused to slide, create an event for that too
		if second_unit_slide_event != null:
			authoritative_match_state.events_this_turn.append(second_unit_slide_event)

		# perform Cavalry impact hits if applicable (is cav, did not start move in combat)
		if unit_data is Cavalry_Unit:
			resolve_cavalry_impact(unit_data, old_pos, new_pos)

func resolve_unit_damage(unit_data : Unit, damage_amount : int):
	if damage_amount < 0:
		assert(false, "ERROR - Attempted to assign negative damage to a unit!")
	
	if unit_data.hp_lost + damage_amount >= unit_data.hp_total:
		resolve_dead_unit(unit_data)
		return
		
	unit_data.hp_lost += damage_amount
	authoritative_match_state.events_this_turn.append(Unit_Damaged_Event.new(unit_data.instance_id, damage_amount))

func resolve_dead_unit(unit_data : Unit):
	# 1) Add unit to dead units tray
	authoritative_match_state.player_data[unit_data.player_index].dead_unit_tray.append(unit_data)
	
	# 2) Create Event for dead unit
	authoritative_match_state.events_this_turn.append(Unit_Died_Event.new(unit_data.instance_id, unit_data.grid_xy))
	
	# 3) Award 6 points to the opponent if this unit was the general
	if unit_data is Hero_Unit:
		if unit_data.is_general:
			# Award 6 points to the opponent
			authoritative_match_state.player_data[1 - unit_data.player_index].score += 6
			
			# Mark the player's general as dead
			authoritative_match_state.player_data[unit_data.player_index].general_dead = true

	# 3) Award a Morale point to the opponent, if the unit is not a Zombie
	if !unit_data is Zombie_Unit:
		resolve_award_morale(1 - unit_data.player_index)

	# 4) If the opponent's faction is Undead, check for passive (create a Zombie), resolve after unit is removed
	var undead_passive_applies = false
	if authoritative_match_state.player_data[1 - unit_data.player_index].faction in ["undead"]:
		undead_passive_applies = undead_passive_applies(unit_data)

	# 5) Remove unit from board
	var x = unit_data.grid_xy.x
	var y = unit_data.grid_xy.y
	authoritative_match_state.grid_array[x][y] = 0

	# 6) Resolve undead passive
	if undead_passive_applies:
		# Resolve the creation of the new zombie, capture the new instance_id
		var zombie_instance_id : String = resolve_undead_passive(Vector2(x, y), 1 - unit_data.player_index)

		# Create Event for newly created Zombie unit
		authoritative_match_state.events_this_turn.append(Unit_Zombified_Event.new(unit_data.instance_id, zombie_instance_id))

func resolve_award_morale(player_index : int):
	# 1) Ensure that the player is not already at their maximum Morale
	if authoritative_match_state.player_data[player_index].morale + 1 > authoritative_match_state.MAX_MORALE:
		return
	
	# 2) Award the morale
	authoritative_match_state.player_data[player_index].morale += authoritative_match_state.MORALE_PER_KILL

func unit_has_advantage(attacker : Unit, target : Unit):
	if attacker is Infantry_Unit && target is Cavalry_Unit:
		return true
	elif attacker is Cavalry_Unit && target is Archers_Unit:
		return true
	elif attacker is Archers_Unit && target is Infantry_Unit:
		return true
	else:
		return false

func reset_pending_combat_state():
	authoritative_match_state.pending_combat_data = null

func add_order_to_turn_summary(new_order : Order_Type):
	authoritative_match_state.game_summary[-1].orders.append(new_order)

func complete_turn_summary(turn_score : int):
	authoritative_match_state.game_summary[-1].turn_score = turn_score
	authoritative_match_state.game_summary[-1].turn_complete = true

func get_num_infantry_auto_hits(unit_data : Infantry_Unit):
	var num_auto_hits : int = 0
	# Unit must have been targeted by a Fight Order last turn

	# If we are on the first turn of the game, we can assume this is false
	if authoritative_match_state.game_summary.size() < 2:
		num_auto_hits = 0

	for order in authoritative_match_state.game_summary[-2].orders:
		if order is Fight_Order:
			if order.target_instance_id == unit_data.instance_id:
				if unit_data is Infantry_Level1_Unit:
					num_auto_hits = 1
				elif unit_data is Infantry_Level2_Unit:
					num_auto_hits = 2
				elif unit_data is Infantry_Level3_Unit:
					num_auto_hits = 3
	
	return num_auto_hits

func get_num_archers_auto_hits(unit_data : Archers_Unit):
	var num_auto_hits : int = 0
	# Unit must not have received any orders this turn or last turn

	# If we are not on at least the 3rd turn of the game, assume false
	if authoritative_match_state.game_summary.size() < 3:
		num_auto_hits = 0
	else:
		# Set the archers auto hit value, and then remove it if any conditions are broken
		if unit_data is Archers_Level1_Unit:
			num_auto_hits = 1
		elif unit_data is Archers_Level2_Unit:
			num_auto_hits = 2
		elif unit_data is Archers_Level3_Unit:
			num_auto_hits = 3
		
		# Previous turn check
		for order in authoritative_match_state.game_summary[-3].orders:
			if order is Combat_Order:
				if order.attacker_instance_id == unit_data.instance_id:
					num_auto_hits = 0
			elif order is Move_Order:
				if order.receiving_unit_instance_id == unit_data.instance_id:
					num_auto_hits = 0
		
		# Current turn check
		for order in authoritative_match_state.game_summary[-1].orders:
			if order is Combat_Order:
				if order.attacker_instance_id == unit_data.instance_id:
					num_auto_hits = 0
			elif order is Move_Order:
				if order.receiving_unit_instance_id == unit_data.instance_id:
					num_auto_hits = 0
	
	return num_auto_hits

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
	
	var unit_from_army_list = authoritative_match_state.player_data[player_index].army_list.general
	if unit_from_army_list is Hero_Unit:
		if unit_from_army_list.is_general:
			general = get_unit_by_instance_id(unit_from_army_list.instance_id)
	
	# will be null if the player's general is dead
	return general

func get_units_in_range(unit_data : Unit, distance : int):
	var squares = get_legal_squares(unit_data.player_index, distance, unit_data.grid_xy, false, false, false, false)
	
	var units = []
	
	for square in squares:
		if authoritative_match_state.grid_array[square.x][square.y] is Unit:
			units.append(authoritative_match_state.grid_array[square.x][square.y])
	
	return units

func get_allies_in_range(unit_data : Unit, distance : int):
	var units_in_range = get_units_in_range(unit_data, distance)
	var allies = []
	
	for unit in units_in_range:
		if unit.player_index == unit_data.player_index:
			allies.append(unit)
	
	return allies

func get_enemies_in_range(unit_data : Unit, distance : int):
	var units_in_range = get_units_in_range(unit_data, distance)
	var enemies = []
	
	for unit in units_in_range:
		if unit.player_index != unit_data.player_index:
			enemies.append(unit)
	
	return enemies

func get_adjacent_units(unit_data : Unit, include_diagonals : bool):
	return get_adjacent_units_at_position(unit_data.grid_xy, include_diagonals)

func get_adjacent_units_at_position(pos : Vector2, include_diagonals : bool):
	var x = pos.x
	var y = pos.y
	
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


func get_adjacent_allies(unit_data : Unit, include_diagonals : bool):
	var allies = []
	var adj_units = get_adjacent_units(unit_data, include_diagonals)
	for adj_unit in adj_units:
		if adj_unit.player_index == unit_data.player_index:
			allies.append(adj_unit)
	return allies

func get_adjacent_enemies(unit_data : Unit, include_diagonals : bool):
	var enemies = []
	var adj_units = get_adjacent_units(unit_data, include_diagonals)
	for adj_unit in adj_units:
		if adj_unit.player_index != unit_data.player_index:
			enemies.append(adj_unit)
	return enemies

func get_adjacent_enemies_at_position(pos : Vector2, player_index : int, include_diagonals : bool):
	var enemies = []
	var adj_units = get_adjacent_units_at_position(pos, include_diagonals)
	for adj_unit in adj_units:
		if adj_unit.player_index != player_index:
			enemies.append(adj_unit)
	return enemies

func get_units_on_objective(objective : Objective):
	var obj_squares = objective.get_all_squares()
	
	var units_on_obj = []
	for square in obj_squares:
		var unit = get_unit_on_square(square)
		if unit != null:
			units_on_obj.append(unit)
	
	return units_on_obj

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

func get_legal_squares(player_index : int, speed : int, origin : Vector2, include_origin : bool, blocking_terrain_blocks : bool, open_terrain_blocks : bool, other_units_block : bool):
	if speed < 1:
		assert(false, "ERROR - Server Facade attempted to get legal squares for non-valid distance " + str(speed))
		return
	
	var blocked_list = []
	
	if open_terrain_blocks:
		blocked_list.append('OT')
	
	if blocking_terrain_blocks:
		blocked_list.append('BT')
		
	var frontier = [] # format: arrays with two values [node, distance]
	frontier.append([origin, 0])
	var reached = [] # ... ideally this would be a Set
	reached.append(origin)
	
	# collect all allied zombie unit squares, and open terrain squares, for removal after loop
	# (these squares can be moved or measured through but should not be highlighted etc)
	var allied_zombie_squares = []
	var open_terrain_squares = []
	
	while frontier.size() > 0:
		var popped = frontier.pop_front()
		var current = popped[0]
		var distance = popped[1]
		
		if distance < speed:
			for next in get_neighbouring_squares(current, false):
				if next not in reached and is_within_grid(next):
					# skip over cells containing terrain
					if authoritative_match_state.grid_array[next.x][next.y] not in blocked_list:
						# ignore allied zombies
						var is_allied_zombie = false
						if authoritative_match_state.grid_array[next.x][next.y] is Zombie_Unit && other_units_block:
							if authoritative_match_state.grid_array[next.x][next.y].player_index == player_index:
								allied_zombie_squares.append(next)
								is_allied_zombie = true
						
						# collect Open Terrain squares for removal after the loop
						if authoritative_match_state.grid_array[next.x][next.y] in ['OT']:
							open_terrain_squares.append(next)
						
						# if units DON'T block - or, if units DO block, but the square 1) isn't a unit, 2) is an allied zombie - add square to frontier
						if !other_units_block || other_units_block && (!authoritative_match_state.grid_array[next.x][next.y] is Unit || is_allied_zombie):
							frontier.append([next, distance + 1])
							# because Godot does not have Sets, manually check before adding to reached:
							if next not in reached:
								reached.append(next)
	
	if !include_origin:
		# do not include the origin square in legal squares
		reached.erase(origin)
	
	# needed to create a separate array to avoid erasing from an array while iterating over it
	var legal_squares = []
	for square in reached:
		if square not in allied_zombie_squares && square not in open_terrain_squares:
			legal_squares.append(square)
	
	return legal_squares

func get_unit_on_square(square : Vector2):
	if is_within_grid(square):
		if authoritative_match_state.grid_array[square.x][square.y] is Unit:
			return authoritative_match_state.grid_array[square.x][square.y]
	
	return null

func humans_passive_applies(unit_data : Unit):
	if unit_data.faction != "humans":
		assert(false, "ERROR - Attempted to check for human passive buff, but the unit was not a human.")
	
	var adjacent_allies = get_adjacent_allies(unit_data, false)
	var is_troops = unit_data is Troops_Unit

	return adjacent_allies && is_troops

func elves_passive_applies(unit_data : Unit):
	if unit_data.player_index != authoritative_match_state.active_player:
		return false
	
	if unit_data.faction != "elves":
		return false
	
	# Check that at least one other order has been given, to avoid out of bounds checks:
	if authoritative_match_state.game_summary[-1].orders.size() == 0:
		return false
	
	# Unit cannot be Cavalry!	
	if unit_data is Cavalry_Unit:
		return false
	
	# Did the unit receive a Fight Order this turn?
	var fought_just_now = false
	var latest_order = authoritative_match_state.game_summary[-1].orders[-1]
	if latest_order is Fight_Order:
		if latest_order.attacker_instance_id == unit_data.instance_id:
			fought_just_now = true
		else:
			return false
	else:
		return false
	
	# Is the unit still adjacent to enemies?
	if get_adjacent_enemies(unit_data, false).size() <= 0:
		return false
	
	# Has this unit already received a Move Order for 0 OP this turn?
	var is_eligible = true
	for order in authoritative_match_state.game_summary[-1].orders:
		if order is Move_Order:
			if order.receiving_unit_instance_id == unit_data.instance_id && order.cost == 0:
				is_eligible = false
				break
	
	return is_eligible

func undead_passive_applies(dead_unit : Unit):
	if authoritative_match_state.player_data[1 - dead_unit.player_index].faction not in ["undead"]:
		assert(false, "ERROR - Attempted to check eligibility for undead passive when opponent faction is not undead.")

	const UNDEAD_PASSIVE_RANGE : int = 5

	# 1) Check if an enemy is within range of the unit that died
	var enemies = get_enemies_in_range(dead_unit, UNDEAD_PASSIVE_RANGE)

	# 2) Check whether there is a Hero in that collection of enemies
	var is_hero = false
	for enemy in enemies:
		if enemy is Hero_Unit:
			is_hero = true
			break
	
	if is_hero:
		return true
	else:
		return false

func objective_to_hit_buff_applies(unit_data : Unit):
	# Determine which objective (if any) the unit is standing on
	for objective in authoritative_match_state.scenario.objectives:
		var squares = objective.get_all_squares()

		# Unit was found on this objective, now check for Hero
		if unit_data.grid_xy in squares:
			for square in squares:
				var value = authoritative_match_state.grid_array[square.x][square.y]
				if value is Hero_Unit:
					if value.player_index == unit_data.player_index:
						return true
	
	return false

func continue_deployment_loop():
	# if both player's trays are empty
	if authoritative_match_state.player_data[0].deployment_tray.size() == 0 && authoritative_match_state.player_data[1].deployment_tray.size() == 0:
		authoritative_match_state.is_deploy_loop = false
		initiate_priority_roll()
	else:
		send_new_state_to_client(true)

func continue_game_loop(force_new_turn : bool):
	# 1) CHECK FOR END OF PLAYER TURN
	var turn_over
	if force_new_turn:
		turn_over = true
	else:
		turn_over = is_turn_over()
	
	# 2) IF TURN OVER, CALCULATE SCORE FOR PLAYER
	if turn_over:
		var turn_score = calculate_turn_score()
		authoritative_match_state.player_data[authoritative_match_state.active_player].score += turn_score
		complete_turn_summary(turn_score)
		
		#3) ROTATE PLAYER TURN
		roll_new_turn()

		# If the new active player has zero units left alive, auto-skip their turn
		var active_player = authoritative_match_state.active_player
		if authoritative_match_state.player_data[active_player].dead_unit_tray.size() == authoritative_match_state.player_data[active_player].num_units:
			continue_game_loop(true)
	
	# 2) CHECK FOR GAME OVER STATE, END GAME IF SO
	if (authoritative_match_state.player_data[0].score - authoritative_match_state.player_data[1].score >= authoritative_match_state.WIN_CON_POINTS_LEAD):
		authoritative_match_state.is_game_loop = false
		authoritative_match_state.is_game_over = true
		resolve_game_over()
	elif (authoritative_match_state.player_data[1].score - authoritative_match_state.player_data[0].score >= authoritative_match_state.WIN_CON_POINTS_LEAD):
		authoritative_match_state.is_game_loop = false
		authoritative_match_state.is_game_over = true
		resolve_game_over()
	
	# 3) SEND OUT NEW STATE
	send_new_state_to_client(true)

func resolve_game_over():
	if !MatchSettings.is_online_game:
		return
	
	# Do not record stats for games resumed from save
	if MatchSettings.resume_state != null:
		return
	
	# It is the job of the client running the local server to submit the faction win (unless it is a mirror match)
	var factions = [authoritative_match_state.player_data[0].army_list.faction, authoritative_match_state.player_data[1].army_list.faction]
	
	var winner
	if authoritative_match_state.player_data[0].score > authoritative_match_state.player_data[1].score:
		winner = 0
	else:
		winner = 1
	
	FirebaseHelpers.submit_faction_results(factions[winner], factions[1 - winner])

func calculate_turn_score():
	# ONLY EVER RE-CHECK OBJECTIVE CONTROL AT THE /END/ OF PLAYER TURNS
	resolve_objective_control()

	var player_index = authoritative_match_state.active_player

	const POINTS_PER_OBJ = 1
	const POINTS_FOR_GENERAL = 1
	# NOTE: GENERAL SLAIN POINTS AWARDED DURING RESOLVE_DEAD_UNIT (Points are awarded regardless of active player, for edge cases)

	# 2) Award 1 point for having a General on an objective the player controls, and 1 for each objective they control
	var points_from_objectives = 0
	
	for obj in authoritative_match_state.scenario.objectives:
		var units_on_obj = get_units_on_objective(obj)
		var general_on_obj = false
		for unit in units_on_obj:
			if unit is Hero_Unit:
				if unit.player_index == authoritative_match_state.active_player && unit.is_general:
					general_on_obj = true
					break
		
		if obj.controlling_player == authoritative_match_state.active_player:
			points_from_objectives += POINTS_PER_OBJ
			if general_on_obj:
				points_from_objectives += POINTS_FOR_GENERAL
	
	# 4) Return the total score: points_from_obj + general_slain
	return points_from_objectives

func is_turn_over():
	# NOTE: This method returns true any time that the turn can appropriately be auto-rotated.
	# Returning False from this method indicates that the player still has some actions available to them on this turn.

	# Immediately exit this check if Order Points > 0
	if authoritative_match_state.order_points_remaining > 0:
		return false

	var active_player = authoritative_match_state.active_player
	
	# 4 POSSIBLE REASONS THAT A TURN MAY BE ON-GOING DESPITE ZERO ORDER POINTS:
	# 1) Player is Orcs and has activated their Faction Ability, but eligible units are remaining that can fight for 0 OP
	if authoritative_match_state.player_data[active_player].faction == "orcs":
		var used_orcs_ability = false
		var num_free_fights = 0
		for order in authoritative_match_state.game_summary[-1].orders:
			if order is Orcs_Order:
				used_orcs_ability = true
			elif order is Fight_Order:
				if order.cost == 0:
					num_free_fights += 1
		
		if used_orcs_ability && num_free_fights < 3:
			return false

	# 2) Player is Elves and has non-Cavalry units that fought and are eligible for a 0 OP Move Order
	if authoritative_match_state.player_data[active_player].faction == "elves":

		# Get each unit that received a Fight Order this turn, then check them for eligibility:
		for order in authoritative_match_state.game_summary[-1].orders:
			if order is Fight_Order:
				if elves_passive_applies(get_unit_by_instance_id(order.attacker_instance_id)):
					return false
	
	# 3) A Player (any faction) has a Faction Ability available that they may want to use
	if authoritative_match_state.player_data[active_player].morale >= authoritative_match_state.MAX_MORALE:
		return false

	# 4) A player's General has not used their free Heroic Ability
	if authoritative_match_state.player_data[active_player].general_dead == false:
		var general = get_unit_by_instance_id(authoritative_match_state.player_data[active_player].army_list.general.instance_id)
		var used_ability = false
		for order in authoritative_match_state.game_summary[-1].orders:
			if order is Ability_Order:
				if order.receiving_unit_instance_id == general.instance_id:
					used_ability = true
		
		if !used_ability:
			return false
	
	return false
	# ELSE: If Order Points are 0, rotate the turn
	#return authoritative_match_state.order_points_remaining <= 0

func roll_new_turn(): # Apart from initialising game loop, this is the only time a new Turn object is ever created
	var new_player_index = 1 - authoritative_match_state.active_player
	authoritative_match_state.active_player = new_player_index
	authoritative_match_state.order_points_remaining = authoritative_match_state.MAX_ORDER_POINTS
	authoritative_match_state.game_summary.append(Turn.new(new_player_index))
	
	# shift Events from this_turn to last_turn, and clear events_this_turn
	authoritative_match_state.events_last_turn = authoritative_match_state.events_this_turn
	authoritative_match_state.events_this_turn = []

	# resolve start-of-turn objective healing
	resolve_objective_healing()

	# IF HELL BIOME: Resolve meteors (only after each player has had a turn)
	if authoritative_match_state.scenario is Scenario_Hell_Biome:
		if authoritative_match_state.game_summary.size() % 2 != 0:
			var meteor_squares = authoritative_match_state.scenario.get_meteor_squares()

			# Check each square, deal damage to any units found
			for square in meteor_squares:
				var value = authoritative_match_state.grid_array[square.x][square.y]

				if value is Unit:
					resolve_unit_damage(value, authoritative_match_state.scenario.METEOR_DAMAGE)
			
			# Afterwards, randomise the meteors
			authoritative_match_state.scenario.randomize_meteors()

func is_within_grid(coords : Vector2):
	var width_ok = coords.x >= 0 && coords.x < authoritative_match_state.scenario.grid_width
	var height_ok = coords.y >= 0 && coords.y < authoritative_match_state.scenario.grid_height
	return width_ok && height_ok

func initiate_priority_roll():
	authoritative_match_state.is_priority = true
	var priority_results = generate_priority_rolls()
	authoritative_match_state.player_data[0].prio_result = priority_results[0]
	authoritative_match_state.player_data[1].prio_result = priority_results[1]
	authoritative_match_state.player_data[0].awaiting_prio = true
	authoritative_match_state.player_data[1].awaiting_prio = true
	send_new_state_to_client(true)

func generate_priority_rolls():
	var player_1_roll = 0
	var player_2_roll = 0
	
	# do not allow priority rolls to end in a tie
	while (player_1_roll == player_2_roll):
		player_1_roll = roll_dice(1)[0]
		player_2_roll = roll_dice(1)[0]
	
	return [player_1_roll, player_2_roll]

func roll_dice(num_dice : int):
	var results = []
	for dice in num_dice:
		var result = rng.randi_range(1, 6)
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

func submit_click_event(grid_xy : Vector2):
	if remote_client != null:
		remote_client.publish_click_event(grid_xy)

func submit_activity_event(context_name : String):
	if remote_client != null:
		remote_client.publish_activity_event(context_name)

func submit_ghost_event(instance_id : String, new_pos : Vector2):
	if remote_client != null:
		remote_client.publish_ghost_event(instance_id, new_pos)

func submit_cancel_ghost_event():
	if remote_client != null:
		remote_client.publish_cancel_ghost_event()

func new_click_event(grid_xy : Vector2):
	server_facade.new_click_event(grid_xy)

func new_activity_event(context_name : String):
	server_facade.new_activity_event(context_name)

func new_ghost_event(instance_id : String, new_pos : Vector2):
	server_facade.new_ghost_event(instance_id, new_pos)

func new_cancel_ghost_event():
	server_facade.new_cancel_ghost_event()

func notify_roll_completed(player : int):
	# flag players that have completed their roll
	if authoritative_match_state.is_priority:
		authoritative_match_state.player_data[player].awaiting_prio = false
		send_new_state_to_client(true)
	
		# if both players have completed their roll, begin game loop
		if authoritative_match_state.player_data[0].awaiting_prio == false && authoritative_match_state.player_data[1].awaiting_prio == false:
			authoritative_match_state.is_priority = false
			initialise_game_loop()
			return
	
	# if a pending combat roll was completed, resolve that combat
	elif authoritative_match_state.pending_combat_data != null:
		if authoritative_match_state.pending_combat_data is Pending_Melee_Data:
			resolve_fight_order(player)
			return
		elif authoritative_match_state.pending_combat_data is Pending_Shoot_Data:
			resolve_shoot_order(player)
			return

func initialise_game_loop():
	# set game_loop active, set turn number to 1
	authoritative_match_state.is_game_loop = true

	var PLAYER_HANDICAP : int = 1
	
	# determine the player that won priority
	if authoritative_match_state.player_data[0].prio_result > authoritative_match_state.player_data[1].prio_result:
		authoritative_match_state.active_player = 0
		authoritative_match_state.player_data[0].score = 0
		authoritative_match_state.player_data[1].score = PLAYER_HANDICAP

		authoritative_match_state.game_summary.append(Turn.new(0))
	else:
		authoritative_match_state.active_player = 1
		authoritative_match_state.player_data[0].score = PLAYER_HANDICAP
		authoritative_match_state.player_data[1].score = 0

		authoritative_match_state.game_summary.append(Turn.new(1))
	
	# top up player's Order Points
	authoritative_match_state.order_points_remaining = authoritative_match_state.FIRST_TURN_ORDER_POINTS
	
	# give players their start-of-game Morale
	authoritative_match_state.player_data[0].morale = authoritative_match_state.STARTING_MORALE
	authoritative_match_state.player_data[1].morale = authoritative_match_state.STARTING_MORALE

	# send state to clients to kick off game loop
	send_new_state_to_client(true)

func poll_new_state(local_tick_num : int):
	if authoritative_match_state == null:
		return
	
	# Compare authoritative tick num with reported tick num from remote Player 2
	# If Player 2 is behind, send new state
	if local_tick_num < authoritative_match_state.tick_num:
		send_new_state_to_client(false)

func send_new_state_to_client(increment_tick : bool):
	# Centralise the tick system to minimise side effects
	if increment_tick:
		authoritative_match_state.tick_num += 1

	# Publish new state to local player
	server_facade.new_state_ready(authoritative_match_state.get_deep_copy())
	
	# If this is an online game, also publish state to the Server_Remote
	if MatchSettings.is_online_game:
		if remote_client == null:
			assert(false, "ERROR - No Server_Remote setup for online game!")
		remote_client.publish_state(authoritative_match_state)

		# And save the game locally (only if at least two Turn objects exist in the game summary)
		if authoritative_match_state.game_summary.size() >= 2:
			save_game_to_disk()

func save_game_to_disk():
	if !MatchSettings.is_online_game:
		return
	
	var output_dict = {
		"save_name": NetworkSettings.join_code,
		"client_version": MenuGlobals.client_version,
		"scenario": MatchSettings.scenario,

		"p1_faction": authoritative_match_state.player_data[0].army_list.faction,
		"p2_faction": authoritative_match_state.player_data[1].army_list.faction,
		"p1_score": authoritative_match_state.player_data[0].score,
		"p2_score": authoritative_match_state.player_data[1].score,

		"match_state": Match_State_Serialiser.match_state_to_dict(authoritative_match_state, false)
	}

	# Check that the saves folder exists
	var has_dir = DirAccess.dir_exists_absolute("user://saves")
	if !has_dir:
		# Create the saves folder
		DirAccess.make_dir_absolute("user://saves")

	var file = FileAccess.open("user://saves/" + NetworkSettings.join_code + ".bin", FileAccess.WRITE)
	file.store_var(Seriously.pack_to_bytes(output_dict))
	file.close()
