extends Node2D
class_name Client_Manager

enum Phase {AWAITING, MATCH_SETUP, DEPLOY_LOOP, PRIORITY, GAME_LOOP, GAME_OVER}
var phase : Phase = Phase.AWAITING

var local_player_index : int = -1

var context_mode : Context_Mode = null
var context_destroy_queue : Array[Dictionary] = [] # Contains Dict of scheme { context_mode : ContextMode, frames_alive : int }

var selected_unit : Unit = null

var local_army_list = null
var hotseat_opponent_army_list = null
@onready var local_army_list_validator = preload("res://prefabs/systems/client_manager/local_army_list_validator.tscn")

var match_state = null
@onready var server_facade = get_parent().get_node("Server_Facade")
var grid_manager # Instantiate at runtime
@onready var ui_manager = get_parent().get_node("UI_Manager")
@onready var event_bus = get_parent().get_node("Event_Bus")

var forced_grid_on : bool = false

var currently_rolling : bool = false
var deployment_confirmed : bool = false # For online use only

var poll_timer : Timer = null
var latest_mouse_pos : Vector2 = Vector2(-1, -1)

const ACTIVITY_STRINGS = {
	"Fight_Mode": "Opponent is considering a Fight Order...",
	"Fight_Mode_Rolling": "Opponent is rolling attacks for a Fight Order!",
	"March_Mode": "Opponent is considering a March Order...",
	"Move_Mode": "Opponent is considering a Move Order...",
	"Shoot_Mode": "Opponent is considering a Shoot Order...",
	"Shoot_Mode_Rolling": "Opponent is rolling attacks for a Shoot Order!",
	"Elves_Faction_Mode": "Opponent is considering their Elves Faction Order...",
	"Humans_Faction_Mode": "Opponent is considering their Humans Faction Order...",
	"Orcs_Faction_Mode": "Opponent is considering their Orcs Faction Order...",
	"Undead_Faction_Mode": "Opponent is considering their Undead Faction Order...",
	"Cleric_Mode": "Opponent is considering their Cleric Heroic Ability Order...",
	"Drummer_Mode": "Opponent is considering their Drummer Heroic Ability Order...",
	"Warmaster_Mode": "Opponent is considering their Warmaster Heroic Ability Order...",
	"Wizard_Mode": "Opponent is considering their Wizard Heroic Ability Order...",
	"None": ""
}

@onready var MAP_TOMBSTONES = preload("res://levels/tilemaps/the_tombstones.tscn")

func _init():
	# For online games, set local_player_index immediately
	if MatchSettings.is_online_game:
		self.local_player_index = NetworkSettings.local_player_index
	elif MatchSettings.is_hotseat_game:
		# Start local games as Player 1
		self.local_player_index = 0

func _ready():
	select_scenario()
	
	event_bus.flag_entered_phase_awaiting()
	ui_manager.get_node("DEBUG_Generic_Message_Label").visible = false
	
	if MatchSettings.is_online_game && NetworkSettings.local_player_index == 1:
		print("Registered poll timer!")

		poll_timer = Timer.new()
		poll_timer.wait_time = 0.5
		poll_timer.one_shot = false
		poll_timer.autostart = true
		
		poll_timer.connect("timeout", Callable(self, "poll_new_state"))
		self.add_child(poll_timer)
	
	if MatchSettings.is_online_game:
		print("Registered connection status timer!")
		
		var timer = Timer.new()
		timer.wait_time = 1.0
		timer.one_shot = false
		timer.autostart = true
		
		timer.connect("timeout", Callable(self, "poll_connection_status"))
		self.add_child(timer)

func select_scenario():
	if MatchSettings.scenario == "the_tombstones":
		grid_manager = load("res://levels/tilemaps/the_tombstones.tscn").instantiate()
	elif MatchSettings.scenario == "the_clearing":
		grid_manager = load("res://levels/tilemaps/the_clearing.tscn").instantiate()
	elif MatchSettings.scenario == "the_ritual_grounds":
		grid_manager = load("res://levels/tilemaps/the_ritual_grounds.tscn").instantiate()
	elif MatchSettings.scenario == "the_crucible":
		grid_manager = load("res://levels/tilemaps/the_crucible.tscn").instantiate()
	elif MatchSettings.scenario == "the_temple":
		grid_manager = load("res://levels/tilemaps/the_temple.tscn").instantiate()
	elif MatchSettings.scenario == "the_prison":
		grid_manager = load("res://levels/tilemaps/the_prison.tscn").instantiate()
	
	get_parent().add_child.call_deferred(grid_manager)

func _process(delta):
	process_finite_state()
	
	if MatchSettings.is_online_game && match_state != null:
		if (match_state.is_game_loop || match_state.is_game_over) && !currently_rolling:
			if grid_manager.mouse_is_on_game_board():
				var current_mouse_pos = grid_manager.grid_xy_from_mouse()

				# If the mouse position has changed since the last ClickEvent sent, send a new one
				if self.latest_mouse_pos != current_mouse_pos:
					server_facade.submit_click_event(current_mouse_pos)
				
				self.latest_mouse_pos = current_mouse_pos
	
	# DEBUG - Press Tab to switch hotseat player
	# if Input.is_action_just_pressed("ui_focus_next"):
		# DEBUG_rotate_hotseat_player()
	
	if Input.is_action_just_pressed("ui_filedialog_up_one_level"):
		print("C_M Phase: " + str(phase))
	
	# DEBUG - Hold Backspace to print a turn summary	
	if Input.is_action_pressed("ui_filedialog_up_one_level"):
		ui_manager.get_node("DEBUG_Generic_Message_Label").visible = true
		
	else:
		ui_manager.get_node("DEBUG_Generic_Message_Label").visible = false
	
	if phase == Phase.GAME_LOOP:
		evaluate_multi_cost_actions()

func process_finite_state():
	if phase == Phase.AWAITING:
		if MatchSettings.is_hotseat_game:
			process_hotseat_phase_awaiting()
		elif MatchSettings.is_online_game:
			process_online_phase_awaiting()
	elif phase == Phase.MATCH_SETUP:
		process_phase_match_setup()
	elif phase == Phase.DEPLOY_LOOP:
		process_debug_outputs()
		process_phase_deploy_loop()
	elif phase == Phase.PRIORITY:
		process_debug_outputs()
		process_phase_priority()
	elif phase == Phase.GAME_LOOP:
		process_debug_outputs()
		process_phase_game_loop()
	elif phase == Phase.GAME_OVER:
		process_debug_outputs()

func process_debug_outputs():
	var output_str = ""
	
	var current_player = str(local_player_index + 1)
	
	#var p1_deployed = "(complete)" if match_state.player_data[0].deployment_tray.size() == 0 else "(waiting)"
	#var p2_deployed = "(complete)" if match_state.player_data[1].deployment_tray.size() == 0 else "(waiting)"
	
	var p1_deployed = str(!match_state.player_data[0].can_deploy)
	var p2_deployed = str(!match_state.player_data[1].can_deploy)
	
	var p1_rolled_prio = str(match_state.player_data[0].prio_result) if match_state.player_data[0].awaiting_prio == false else "(SPACE)"
	var p2_rolled_prio = str(match_state.player_data[1].prio_result) if match_state.player_data[1].awaiting_prio == false else "(SPACE)"
	
	var p1_score = str(match_state.player_data[0].score)
	var p2_score = str(match_state.player_data[1].score)

	var p1_morale = str(match_state.player_data[0].morale)
	var p2_morale = str(match_state.player_data[1].morale)

	var tick_num = str(match_state.tick_num)
	
	var current_context
	if context_mode != null:
		current_context = context_mode.get_context_name()
	else:
		current_context = "NULL"
	var contexts_in_destroy_queue = str(context_destroy_queue.size())
	
	var active_player = str(match_state.active_player + 1)
	var order_points = str(match_state.order_points_remaining)
	
	output_str += "CURRENT PLAYER: " + current_player + "\n"
	output_str += "CONTEXT: " + current_context + "\n"
	
	if phase == Phase.DEPLOY_LOOP:
		output_str += "\nP2 DEPLOYED: " + p2_deployed + "\nP1 DEPLOYED: " + p1_deployed + "\n"
	elif phase == Phase.PRIORITY:
		output_str += "P2 PRIORITY: " + p2_rolled_prio + "\nP1 PRIORITY: " + p1_rolled_prio + "\n"
		if match_state.player_data[0].awaiting_prio == false && match_state.player_data[1].awaiting_prio == false:
			output_str += "\nPRESS SPACE TO START"
	elif phase == Phase.GAME_LOOP:
		output_str += "TICK: " + tick_num + "\n"
		
	if match_state != null:
		output_str += "\nCONTEXT: " + current_context + "\nTICK: " + str(tick_num) + "\n"
		output_str += "IS_DEPLOY_LOOP? " + str(match_state.is_deploy_loop) + "\n"
		output_str += "IS_PRIORITY? " + str(match_state.is_priority) + "\n"
		output_str += "IS_GAME_LOOP? " + str(match_state.is_game_loop) + "\n"
		output_str += "ACTIVE_PLAYER: " + str(match_state.active_player) + "\n"
	
	if selected_unit != null:
		output_str += "\nSELECTED UNIT: " + str(selected_unit.instance_id) + "\n"
		output_str += "UNIT NAME: " + str(selected_unit.unit_name) + "\n"
		output_str += "FACTION: " + str(selected_unit.faction) + "\n"
		output_str += "PLAYER_INDEX: " + str(selected_unit.player_index) + "\n"
	
	ui_manager.get_node("DEBUG_Generic_Message_Label").text = output_str

func process_phase_game_loop():
	if match_state.is_game_loop && match_state.active_player == local_player_index && context_mode == null:
		ui_manager.set_tooltip_constant("Remember:\nYou cannot control objectives until your General is outside of your territory.")
		ui_manager.enable_end_turn_button()
	else:
		ui_manager.disable_end_turn_button()
	
	if MatchSettings.is_hotseat_game && match_state.active_player != local_player_index:
		DEBUG_rotate_hotseat_player()
	
	# Process the garbage collection of discarded Context_Mode objects
	process_context_destroy_queue()
	
	if match_state.is_game_over: # phase == Phase.GAME_LOOP && match_state.is_game_over:
		print("Player " + str(local_player_index + 1) + " just progressed to GAME_OVER.")
		context_mode = null
		clear_selection()
		ui_manager.disable_cancel_confirm_buttons()
		ui_manager.disable_end_turn_button()
		ui_manager.nullify_normal_actions_menu()
		ui_manager.nullify_multi_cost_actions_menu()
		
		ui_manager.show_game_over_screen()
		phase = Phase.GAME_OVER

func poll_new_state():
	if match_state == null:
		server_facade.poll_new_state(-1)
	else:
		server_facade.poll_new_state(match_state.tick_num)

func poll_connection_status():
	# Update the online status of opponent
	ui_manager.update_player_panels()

func process_phase_priority():
	# If we are in hotseat multiplayer, and the local player has rolled, but the opponent has not - auto-rotate
	if MatchSettings.is_hotseat_game && match_state.is_priority && match_state.player_data[local_player_index].awaiting_prio == false:
		DEBUG_rotate_hotseat_player()
	
	# If it is the priority phase, create the relevant context
	if match_state.is_priority && context_mode == null:
		context_mode = Priority_Mode.new(self, grid_manager, ui_manager)
	
	if match_state.is_game_loop && context_mode == null:
		# Priority context has destroyed itself, progress phase
		phase = Phase.GAME_LOOP
		if grid_manager.grid_visible:
			grid_manager.hide_grid()
		event_bus.flag_entered_phase_game_loop()

func process_phase_deploy_loop():
	ui_manager.nullify_normal_actions_menu()
	ui_manager.nullify_multi_cost_actions_menu()
	
	if match_state.is_deploy_loop && context_mode == null:
		if match_state.player_data[local_player_index].can_deploy:
			context_mode = Deploy_Mode.new(self, grid_manager, ui_manager)
		elif MatchSettings.is_hotseat_game:
			# Auto-rotate when first player has completed deployment (only in hotseat multiplayer!)
			DEBUG_rotate_hotseat_player()
	elif MatchSettings.is_online_game && deployment_confirmed && context_mode is Deploy_Mode:
		# Destroy Deploy_Mode - sequence issue due to latency in receiving confirmation of deployment
		destroy_context_mode(true)

	# detect end of deployment and kick off priority
	if match_state.is_deploy_loop == false && match_state.is_priority == true:
		phase = Phase.PRIORITY
		event_bus.flag_entered_phase_priority()
		return

func process_phase_match_setup():
	if match_state == null:
		phase = Phase.AWAITING
		assert(false, "ERROR - Entered Phase.MATCH_SETUP before receiving init state from server.")
		return
	
	# send initial game state to event bus for broadcast, kicking off local gameobjects pipeline
	event_bus.submit_state(match_state)
	phase = Phase.DEPLOY_LOOP
	event_bus.flag_entered_phase_deploy_loop()

func process_hotseat_phase_awaiting():
	local_army_list = MatchSettings.p1_army_list_basic
	hotseat_opponent_army_list = MatchSettings.p2_army_list_basic
	
	if (local_army_list != null && hotseat_opponent_army_list != null) && match_state == null:
		var reply = server_facade.perform_match_setup(local_army_list, hotseat_opponent_army_list)
		
		if reply == null:
			return
		else:
			match_state = reply
			phase = Phase.MATCH_SETUP
			event_bus.flag_entered_phase_match_setup()

func process_online_phase_awaiting():
	# SET THIS FOR THE FIRST AND ONLY TIME
	self.local_player_index = NetworkSettings.local_player_index
	
	if MatchSettings.is_online_game && local_player_index == 1 && poll_timer == null:
		poll_timer = Timer.new()
		self.add_child(poll_timer)
		
		poll_timer.wait_time = 5.0
		poll_timer.one_shot = false
		poll_timer.autostart = true
		
		poll_timer.connect("timeout", Callable(self, "poll_new_state"))
	
		# Player 2 has nothing left to do in this phase
		return
	
	# Check for resumable match state, otherwise start a new game
	if MatchSettings.resume_state != null:
		server_facade.resume_match(MatchSettings.resume_state)
		MatchSettings.resume_state = null
	else:
		var p1_army_list = NetworkSettings.local_army_list
		var p2_army_list = NetworkSettings.connected_peer.army_list
		server_facade.perform_match_setup(p1_army_list, p2_army_list)
	
func process_context_destroy_queue():
	for item in context_destroy_queue:
		item['frames_alive'] += 1
		
		# Allow Context_Mode objects to accumulate for a few frames, then destroy.
		if item['frames_alive'] >= 3:
			item['context_mode'].free()
			context_destroy_queue.erase(item)
			
			# Destroy a maximum of one object per call to this method
			break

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
	#if context_mode is Rolling_Mode:
		#return
	
	print("SWITCHING HOTSEAT PLAYER")
	
	local_player_index = 1 - local_player_index
	
	# TODO: FLIP THE BOARD FOR PLAYER 2
	new_state_ready(match_state)
	
	if match_state.active_player == local_player_index:
		ui_manager.enable_end_turn_button()
	else:
		ui_manager.disable_end_turn_button()
	
	if context_mode != null:
		print("Context Mode destroyed! (Hotseat switching)")
		destroy_context_mode(true)

	clear_selection()
	event_bus.flag_switched_hotseat_player(local_player_index)

func submit_action_deployment(submitted_deployments : Array): # Array of Dicts, schema { 'unit': Unit, 'new_pos': Vector2 }
	# For each submitted deployment validated, create a new entry that uses instance_id instead of Unit objects
	var submittable_deployments = []
	
	var completed_units = []
	var spaces_taken = []
	
	# Is the number of submitted moves greater than the number of units in the player's army list?
	if submitted_deployments.size() != match_state.player_data[local_player_index].deployment_tray.size():
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to deploy, but there are a greater number of submitted deployments than units in the army list!")
		return
	
	for deployment in submitted_deployments:
		var unit_data = deployment['unit']
		var pos = deployment['new_pos']
		
		# Does the unit belong to this player?
		if unit_data.player_index != local_player_index:
			destroy_context_mode(true)
			print("CLIENT MANAGER: DEBUG - Attempted to deploy unit, but the unit does not belong to the local player!")
			return
		
		# Is the unit already in completed units?
		if unit_data in completed_units:
			destroy_context_mode(true)
			print("CLIENT MANAGER: DEBUG - Attempted to deploy unit, but the unit was submitted in duplicate!")
			return
		
		# Is the position inside the grid?
		if !grid_manager.is_within_grid(pos):
			destroy_context_mode(true)
			print("CLIENT MANAGER: DEBUG - Attempted to deploy unit, but the destination square was not on the grid!")
			return
		
		# Does the position contain terrain?
		if match_state.grid_array[pos.x][pos.y] in ["BT", "OT"]:
			destroy_context_mode(true)
			print("CLIENT MANAGER: DEBUG - Attempted to deploy unit, but the destination square contains terrain!")
			return
		
		# Is the position inside the player's deployment?
		if pos not in match_state.scenario.player_deployment_squares[local_player_index]:
			destroy_context_mode(true)
			print("CLIENT MANAGER: DEBUG - Attempted to deploy unit, but the destination square was not inside the player's deployment!")
			return
		
		# Is the position in spaces taken?
		if pos in spaces_taken:
			destroy_context_mode(true)
			print("CLIENT MANAGER: DEBUG - Attempted to deploy unit, but the destination square had already been deployed to!")
			return
		
		# POSITION VALIDATED
		
		# Add new submittable entry
		submittable_deployments.append({
			'unit': unit_data.instance_id,
			'new_pos': pos
		})
	
	server_facade.submit_action_deployment(local_player_index, submittable_deployments)

	# In online games, set deployment_confirmed to true (even before server accepts it). Server can force it back to false during new_state_ready()
	deployment_confirmed = true

	destroy_context_mode(true)

func submit_action_move_unit(unit_data : Unit, coords : Vector2):
	# "snap" unit back to origin before validating move and awaiting new state from server
	grid_manager.redraw_all_units(false)
	
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to locally validate Move Order outside of game loop!")
		return
	
	if unit_data.player_index != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to move unit that does not belong to local player.")
		return
	
	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to move unit while not the active player.")
		return
	
	# MOVE HAS BEEN VALIDATED BY THE MOVE_MODE CLASS.
	# SUBMIT THE MOVE TO THE SERVER, DESTROY THE CONTEXT MODE AND SUBMIT THE ACTION TO SERVER
	
	server_facade.submit_action_move_unit(unit_data.instance_id, local_player_index, coords)
	destroy_context_mode(true)

func submit_action_march(unit_data : Unit, coords : Vector2):
	# "snap" unit back to origin before validating move and awaiting new state from server
	grid_manager.redraw_all_units(false)
	
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to locally validate March Order outside of game loop!")
		return
	
	if unit_data.player_index != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to March unit that does not belong to local player.")
		return
	
	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to March unit while not the active player.")
		return
	
	# MOVE HAS BEEN VALIDATED BY THE MARCH_MODE CLASS.
	# SUBMIT THE MARCH TO THE SERVER, DESTROY THE CONTEXT MODE AND SUBMIT THE ACTION TO SERVER
	
	server_facade.submit_action_march(unit_data.instance_id, local_player_index, coords)
	destroy_context_mode(true)

func submit_action_fight(attacker : Unit, target : Unit):
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to locally validate Fight Order outside of game loop!")
		return
	
	if attacker.player_index != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Fight Order to unit that does not belong to local player.")
		return
	
	if target.player_index == local_player_index || attacker.player_index == target.player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to select friendly unit as target of a Fight Order.")
		return
	
	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Fight Order to unit while not the active player.")
		return
	
	# the check for Order Points is done inside this call
	var can_fight = evaluate_can_fight(attacker, evaluate_fight_cost(attacker))
		
	if can_fight:
		server_facade.submit_action_fight(attacker.instance_id, local_player_index, target.instance_id)
	else:
		print("CLIENT MANAGER: DEBUG - Can_fight determined to be false.")
	
	destroy_context_mode(true)

func submit_action_shoot(attacker : Unit, target : Unit):
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to locally validate Shoot Order outside of game loop!")
		return
	
	if attacker.player_index != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Shoot Order to unit that does not belong to local player.")
		return
	
	if target.player_index == local_player_index || attacker.player_index == target.player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to select friendly unit as target of a Shoot Order.")
		return
	
	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Shoot Order to unit while not the active player.")
		return

	var can_shoot = evaluate_can_shoot(attacker, evaluate_shoot_cost(attacker))
	
	if can_shoot:
		server_facade.submit_action_shoot(attacker.instance_id, local_player_index, target.instance_id)
	else:
		print("CLIENT MANAGER: DEBUG _ Can_shoot determined to be false.")

	destroy_context_mode(true)

func submit_action_cleric_ability(target_unit : Unit):
	if selected_unit == null:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to submit Cleric Ability to Client_Manager, but unit selection was empty!")
		return
	
	if target_unit == null:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to submit Cleric Ability to Client_Manager, but target was null!")
		return
	
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to submit Cleric Ability to Client_Manager outside of game loop!")
		return
	
	if selected_unit.player_index != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Cleric Ability to unit that does not belong to local player.")
		return
	
	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Cleric Ability while not the active player.")
		return
	
	if !selected_unit is Cleric_Unit:
		print("CLIENT MANAGER: DEBUG - Attempted to issue Cleric Ability, selected unit is not a Cleric Unit!")
		return
	
	# Checks Order Points cost, previous use of ability this turn, etc
	var can_ability = evaluate_can_ability(selected_unit, evaluate_ability_cost(selected_unit))
	if !can_ability:
		print("CLIENT MANAGER: DEBUG - Attempted to issue Cleric Ability, but it was determined that this unit was not currently elligible.")
		return
	
	server_facade.submit_action_cleric_ability(selected_unit.instance_id, local_player_index, target_unit.instance_id)
	destroy_context_mode(true)

func submit_action_wizard_ability():
	if selected_unit == null:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to submit Wizard Ability to Client_Manager, but unit selection was empty!")
		return
	
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to submit Wizard Ability to Client_Manager outside of game loop!")
		return
	
	if selected_unit.player_index != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Wizard Ability to unit that does not belong to local player.")
		return
	
	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Wizard Ability while not the active player.")
		return
	
	if !selected_unit is Wizard_Unit:
		print("CLIENT MANAGER: DEBUG - Attempted to issue Wizard Ability, selected unit is not a Wizard Unit!")
		return
	
	# Checks Order Points cost, previous use of ability this turn, etc
	var can_ability = evaluate_can_ability(selected_unit, evaluate_ability_cost(selected_unit))
	if !can_ability:
		print("CLIENT MANAGER: DEBUG - Attempted to issue Wizard Ability, but it was determined that this unit was not currently elligible.")
		return
	
	server_facade.submit_action_wizard_ability(selected_unit.instance_id, local_player_index)
	destroy_context_mode(true)

func submit_action_warmaster_ability(target_unit : Unit):
	if selected_unit == null:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to submit Warmaster Ability to Client_Manager, but unit selection was empty!")
		return
	
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to submit Warmaster Ability to Client_Manager outside of game loop!")
		return
	
	if selected_unit.player_index != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Warmaster Ability to unit that does not belong to local player.")
		return
	
	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Warmaster Ability while not the active player.")
		return
	
	if !selected_unit is Warmaster_Unit:
		print("CLIENT MANAGER: DEBUG - Attempted to issue Warmaster Ability, selected unit is not a Warmaster Unit!")
		return
	
	if target_unit.player_index == match_state.active_player:
		print("CLIENT MANAGER: DEBUG - Attempted to issue Warmaster Ability, but the target was not an enemy unit!")
		return
	
	# Checks Order Points cost, previous use of ability this turn, etc
	var can_ability = evaluate_can_ability(selected_unit, evaluate_ability_cost(selected_unit))
	if !can_ability:
		print("CLIENT MANAGER: DEBUG - Attempted to issue Warmaster Ability, but it was determined that this unit was not currently elligible.")
		return
	
	server_facade.submit_action_warmaster_ability(selected_unit.instance_id, target_unit.instance_id, local_player_index)
	destroy_context_mode(true)

func submit_action_drummer_ability():
	if selected_unit == null:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to submit Warmaster Ability to Client_Manager, but unit selection was empty!")
		return
	
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to submit Warmaster Ability to Client_Manager outside of game loop!")
		return
	
	if selected_unit.player_index != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Drummer Ability from unit that does not belong to local player.")
		return
	
	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Drummer Ability while not the active player.")
		return
	
	if !selected_unit is Drummer_Unit:
		print("CLIENT MANAGER: DEBUG - Attempted to issue Drummer Ability, selected unit is not a Drummer Unit!")
		return
	
	server_facade.submit_action_drummer_ability(selected_unit.instance_id, local_player_index)
	destroy_context_mode(true)

func submit_action_humans_ability():
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to issue Humans Faction Ability outside of game loop!")
		return

	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Humans Faction Ability while not the active player.")
		return
	
	if match_state.player_data[match_state.active_player].army_list.faction != "humans":
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Humans Faction Ability, but the player's army is a different faction.")
		return
	
	if evaluate_can_faction() == false:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Humans Faction Ability, but the player was inelligible (did not meet the prerequisites).")
		return
	
	server_facade.submit_action_humans_ability(local_player_index)
	destroy_context_mode(true)

func submit_action_orcs_ability():
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to issue Orcs Faction Ability outside of game loop!")
		return

	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Orcs Faction Ability while not the active player.")
		return
	
	if match_state.player_data[match_state.active_player].army_list.faction != "orcs":
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Orcs Faction Ability, but the player's army is a different faction.")
		return
	
	if evaluate_can_faction() == false:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Orcs Faction Ability, but the player was inelligible (did not meet the prerequisites).")
		return
	
	server_facade.submit_action_orcs_ability(local_player_index)
	destroy_context_mode(true)

func submit_action_undead_ability(selected_units : Array):
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to issue Undead Faction Ability outside of game loop!")
		return

	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Undead Faction Ability while not the active player.")
		return
	
	if match_state.player_data[match_state.active_player].army_list.faction != "undead":
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Undead Faction Ability, but the player's army is a different faction.")
		return
	
	if evaluate_can_faction() == false:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Undead Faction Ability, but the player was inelligible (did not meet the prerequisites).")
		return
	
	# Ensure that no more than 3 units have been submitted
	if selected_units.size() == 0 || selected_units.size() > 3:
		print("CLIENT MANAGER: DEBUG - Attempted to issue Undead Faction Ability, but an invalid number of units was selected!")
		return

	# Check that each submitted unit is a Zombie belonging to the player
	var submittable_units = []

	for unit in selected_units:
		if unit.player_index != local_player_index:
			print("CLIENT MANAGER: DEBUG - Attempted to issue Undead Faction Ability, but one of the selected units did not belong to the player!")
			return
		
		if !unit is Zombie_Unit:
			print("CLIENT MANAGER: DEBUG - Attempted to issue Undead Faction Ability, but one of the selected units was not a Zombie!")
			return
		
		# Append instance_ids for server threshold
		submittable_units.append(unit.instance_id)

	server_facade.submit_action_undead_ability(submittable_units, local_player_index)
	destroy_context_mode(true)

func submit_action_elves_ability(context_submittable_moves : Array): # schema { 'unit': Unit, 'new_pos': Vector2 }
	if phase != Phase.GAME_LOOP:
		destroy_context_mode(true)
		assert(false, "ERROR - Attempted to submit Elves Ability to Client_Manager outside of game loop!")
		return
	
	if match_state.active_player != local_player_index:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Elves Ability while not the active player.")
		return
	
	if evaluate_can_faction() == false:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Elves Ability, but was not eligible to use this ability.")
		return
		
	# While validating moves, also create new submission with instance_ids for client-server threshold
	var submittable_moves = []
	
	var moved_enemy_unit = false
	for move in context_submittable_moves:
		if move['unit'].player_index != local_player_index:
			moved_enemy_unit = true
			break
		
		submittable_moves.append({
			'unit': move['unit'].instance_id,
			'new_pos': move['new_pos']
		})

	if moved_enemy_unit:
		destroy_context_mode(true)
		print("CLIENT MANAGER: DEBUG - Attempted to issue Elves Ability to a non-friendly unit.")
		return
	
	server_facade.submit_action_elves_ability(local_player_index, submittable_moves)
	destroy_context_mode(true)

func submit_action_end_turn():
	if match_state.active_player == local_player_index:
		if context_mode == null:
			server_facade.submit_action_end_turn(local_player_index)
		else:
			destroy_context_mode(true)
	else:
		assert(false, "ERROR: Attempted to end the turn manually, but it was not the local player's turn!")

func notify_roll_completed():
	server_facade.notify_roll_completed(local_player_index)
	currently_rolling = false
	destroy_context_mode(true)

func evaluate_normal_actions(unit_data : Unit):
	# If we are in the game loop:
	if phase == Phase.GAME_LOOP:
		# determine if the clicked unit belongs to the local player
		var own_unit = (unit_data.player_index == local_player_index) && match_state.active_player == local_player_index
		
		# If player owns the unit AND it is their turn - evaluate all action buttons (each evaluate is responsible for calling the ui.update_button method)
		if match_state.active_player == local_player_index && own_unit:
			var move_cost = evaluate_move_cost(unit_data)
			var can_move = evaluate_can_move(unit_data, move_cost)
			ui_manager.update_move_button(can_move, move_cost)
			
			var fight_cost = evaluate_fight_cost(unit_data)
			var can_fight = evaluate_can_fight(unit_data, fight_cost)
			ui_manager.update_fight_button(can_fight, fight_cost)
			
			var shoot_cost = -1
			var can_shoot = false
			
			if unit_data.shooting != null:
				shoot_cost = evaluate_shoot_cost(unit_data)
				can_shoot = evaluate_can_shoot(unit_data, shoot_cost)
			
			ui_manager.update_shoot_button(can_shoot, shoot_cost)
			
			var ability_cost = -1
			var can_ability = false
			
			if unit_data is Hero_Unit:
				ability_cost = evaluate_ability_cost(unit_data)
				can_ability = evaluate_can_ability(unit_data, ability_cost)
			
			ui_manager.update_ability_button(can_ability, ability_cost)
		else:
			ui_manager.nullify_normal_actions_menu()

func evaluate_multi_cost_actions():
	# If we are in the game loop:
	if phase == Phase.GAME_LOOP:
		
		# If it is the player's turn
		if match_state.active_player == local_player_index:
			var can_faction = evaluate_can_faction()
			ui_manager.update_faction_button(can_faction)
		else:
			ui_manager.nullify_multi_cost_actions_menu()

func evaluate_can_faction():
	const ORDER_POINTS_COST = 0
	const MORALE_COST = 5

	# Ensure that it is the active player's turn
	if match_state.active_player != local_player_index:
		return false
	
	# Ensure that the player has sufficient Order Points and Morale
	if match_state.order_points_remaining < ORDER_POINTS_COST:
		return false
	
	if match_state.player_data[local_player_index].morale < MORALE_COST:
		return false
	
	return true


func evaluate_ability_cost(unit_data : Unit):
	if !unit_data is Hero_Unit:
		assert(false, "ERROR - Attempted to evaluate Heroic Ability cost for non-Hero unit!")
		return
	
	var ability_cost = 1
	
	# If the Hero is the player's general, ability cost becomes 0
	if unit_data.is_general:
		ability_cost = 0
	
	return ability_cost

func evaluate_can_ability(unit_data : Unit, ability_cost : int):
	if !unit_data is Hero_Unit:
		assert(false, "ERROR - Attempted to evaluate Heroic Ability eligibility for non-Hero unit!")
		return
	
	if local_player_index != match_state.active_player:
		assert(false, "ERROR - Attempted to evaluate Heroic Ability eligibility when it was not the player's turn!")
		return
	
	# If the Hero has already used their ability this turn, return false
	var used_ability = false
	for order in match_state.game_summary[-1].orders:
		if order is Ability_Order:
			if order.receiving_unit_instance_id == unit_data.instance_id:
				used_ability = true
	
	# If the player does not have enough Order Points, return false
	var has_order_points = true
	if match_state.order_points_remaining < ability_cost:
		has_order_points = false

	return has_order_points && !used_ability

func evaluate_march_cost(unit_data : Unit):
	# Set March Order cost to its default of 0 (there are no other costs at this time)
	return 0

func evaluate_can_march(unit_data : Unit, march_cost : int):
	# Is it the player's turn?
	if match_state.active_player != unit_data.player_index:
		return false
	
	# Has the unit received any other orders this turn?
	for order in match_state.game_summary[-1].orders:
		if order is Combat_Order:
			if order.attacker_instance_id == unit_data.instance_id:
				return false
		elif order is Move_Order || order is March_Order || order is Ability_Order:
			if order.receiving_unit_instance_id == unit_data.instance_id:
				return false
	
	# Is the unit adjacent to enemies? (DO NOT include diagonals in this search)
	if get_adjacent_enemies(unit_data, false).size() > 0:
		return false

	# 1) is there a legal space to move into
	var legal_square_exists = grid_manager.get_legal_squares(unit_data.player_index, unit_data.speed, unit_data.grid_xy, false, true).size() > 0
	if !legal_square_exists:
		print("CLIENT MANAGER: evaluate_can_march() failed - Legal square does not exist")
		return false
	
	# 2) does the player have enough OP
	var sufficient_order_points = match_state.order_points_remaining >= march_cost
	if !sufficient_order_points:
		print("CLIENT MANAGER: evaluate_can_march() failed - Player has insufficient Order Points")
		return false

	return legal_square_exists && sufficient_order_points

func evaluate_move_cost(unit_data : Unit):
	# Set Move Order to its default of 1, before checking special conditions
	var move_cost = 0
	const ENEMY_RANGE = 4
	
	# If enemy units are within 4, cost becomes 1 (zombies ignore this)
	if !unit_data is Zombie_Unit:
		var squares = grid_manager.get_ability_range_squares(unit_data.grid_xy, ENEMY_RANGE, true)
		
		# Erase origin from checked squares
		squares.erase(unit_data.grid_xy)
		
		for square in squares:
			var unit_on_square = get_unit_at_position(square)
			if unit_on_square != null:
				if unit_on_square.player_index != unit_data.player_index:
					move_cost = 1
					break
	
	# If the unit has received any orders this turn, move cost becomes 1
	if match_state.game_summary.size() > 0:
		for order in match_state.game_summary[-1].orders:
			if order is Combat_Order:
				if order.attacker_instance_id == unit_data.instance_id:
					move_cost = 1
			if order is Move_Order || order is Ability_Order:
				if order.receiving_unit_instance_id == unit_data.instance_id:
					move_cost = 1
	
	# Move Orders cost 2 if the unit is adjacent to enemies
	var enemies_adjacent = get_adjacent_enemies(unit_data, false).size() > 0
	if enemies_adjacent:
		move_cost = 2
	
	# If the elves passive applies, the move cost reverts to 0
	if unit_data.faction == "elves":
		if elves_passive_applies(unit_data):
			move_cost = 0
	
	return move_cost

func evaluate_can_move(unit_data : Unit, move_cost : int):
	# Is it the player's turn?
	if match_state.active_player != unit_data.player_index:
		return false

	# 1) is there a legal space to move into
	var legal_square_exists = grid_manager.get_legal_squares(unit_data.player_index, unit_data.speed, unit_data.grid_xy, false, true).size() > 0
	if !legal_square_exists:
		print("CLIENT MANAGER: evaluate_can_move() failed - Legal square does not exist")
		return false
	
	# 2) does the player have enough OP
	var sufficient_order_points = match_state.order_points_remaining >= move_cost
	if !sufficient_order_points:
		print("CLIENT MANAGER: evaluate_can_move() failed - Player has insufficient Order Points")
		return false

	return legal_square_exists && sufficient_order_points

func evaluate_fight_cost(unit_data : Unit):
	if unit_data.faction != "orcs":
		return 1
	
	var orcs_ability_active = false
	var num_free_fights = 0
	for order in match_state.game_summary[-1].orders:
		if order is Orcs_Order:
			orcs_ability_active = true
		elif order is Fight_Order:
			if order.cost == 0:
				num_free_fights += 1
	
	if orcs_ability_active && num_free_fights < 3:
		return 0
	else:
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

func evaluate_can_fight_diagonally(unit_data : Unit):
	if !unit_data is Infantry_Unit:
		return false
	
	var moved_this_turn : bool = false
	for order in match_state.game_summary[-1].orders:
		if order is Move_Order:
			if order.receiving_unit_instance_id == unit_data.instance_id:
				moved_this_turn = true
	
	return moved_this_turn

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
	
	# CORE RULE: Units cannot shoot while cardinally adjacent to enemies
	var adj_units = get_adjacent_units(unit_data, false)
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

func undead_ability_active():
	if match_state.active_player == local_player_index && match_state.player_data[local_player_index].army_list.faction == "undead":
		var undead_ability_used = false
		var num_marches = 0
		
		for order in match_state.game_summary[-1].orders:
			if order is Undead_Order:
				undead_ability_used = true
			elif order is March_Order:
				if order.cost == 0:
					num_marches += 1
		
		if undead_ability_used && num_marches < 3:
			return true

func get_num_attacks(unit_data : Unit):
	if unit_data.faction == "orcs" && unit_data is Troops_Unit:
		var total = unit_data.hp_total
		var remaining = total - unit_data.hp_lost
		return min(total, remaining + 7)
	
	return unit_data.hp_total - unit_data.hp_lost

func get_melee_to_hit_target(unit_data : Unit):
	var to_hit_bonus = 0
	var base_to_hit = unit_data.melee.to_hit
	
	# CHECK FOR +1 HIT FROM HERO ON OBJECTIVE
	var has_hero_buff = false
	
	# Determine which objective (if any) the unit is standing on
	for objective in match_state.scenario.objectives:
		var squares = objective.get_all_squares()

		# Unit was found on this objective, now check for Hero
		if unit_data.grid_xy in squares:
			for square in squares:
				var value = match_state.grid_array[square.x][square.y]
				if value is Hero_Unit:
					if value.player_index == unit_data.player_index:
						has_hero_buff = true
	
	if has_hero_buff:
		to_hit_bonus += 1
	
	return base_to_hit - to_hit_bonus

func get_shooting_to_hit_target(unit_data : Unit):
	if unit_data.shooting == null:
		assert(false, "ERROR: Attempted to get shooting To Hit value, but unit has no shooting profile!")
		return
	
	var base_to_hit = unit_data.shooting.to_hit
	var to_hit_bonus = 0
	
	# CHECK FOR +1 HIT FROM HERO ON OBJECTIVE
	var has_hero_buff = false
	
	# Determine which objective (if any) the unit is standing on
	for objective in match_state.scenario.objectives:
		var squares = objective.get_all_squares()

		# Unit was found on this objective, now check for Hero
		if unit_data.grid_xy in squares:
			for square in squares:
				var value = match_state.grid_array[square.x][square.y]
				if value is Hero_Unit:
					if value.player_index == unit_data.player_index:
						has_hero_buff = true
	
	if has_hero_buff:
		to_hit_bonus += 1
	
	return base_to_hit - to_hit_bonus
	
	return base_to_hit

func get_to_break_target(unit_data : Unit):
	var to_break_bonus = 0
	var base_to_break = unit_data.armour
	
	return base_to_break - to_break_bonus
	
func get_melee_damage(attacker : Unit, target : Unit):
	var damage_bonus = 0
	var base_damage = attacker.melee.damage
	
	if attacker.faction == "humans" && attacker is Troops_Unit:
		var adjacent_allies = get_adjacent_allies_at_position(attacker.grid_xy, attacker.player_index, false)
		if adjacent_allies:
			damage_bonus += 1
	
	if unit_has_advantage(attacker, target):
		damage_bonus += 1
	
	return base_damage + damage_bonus

func get_num_auto_hits(unit_data : Unit, order_name : String):
	var num_auto_hits : int = 0
	
	if !unit_data is Infantry_Unit && !unit_data is Archers_Unit:
		num_auto_hits = 0
	
	if unit_data is Infantry_Unit && order_name == "Fight Order":
		# Unit must have been targeted by a Fight Order last turn

		# If we are on the first turn of the game, we can assume this is false
		if match_state.game_summary.size() < 2:
			num_auto_hits = 0

		for order in match_state.game_summary[-2].orders:
			if order is Fight_Order:
				if order.target_instance_id == unit_data.instance_id:
					if unit_data is Infantry_Level1_Unit:
						num_auto_hits = 1
					elif unit_data is Infantry_Level2_Unit:
						num_auto_hits = 2
					elif unit_data is Infantry_Level3_Unit:
						num_auto_hits = 3
	
	elif unit_data is Archers_Unit && order_name == "Shoot Order":
		# Unit must not have received any orders this turn or last turn

		# If we are not on at least the 3rd turn of the game, assume false
		if match_state.game_summary.size() < 3:
			num_auto_hits = 0
		else:
			# Set the archers auto-hit value, then reset it to 0 if any conditions broken
			if unit_data is Archers_Level1_Unit:
				num_auto_hits = 1
			elif unit_data is Archers_Level2_Unit:
				num_auto_hits = 2
			elif unit_data is Archers_Level3_Unit:
				num_auto_hits = 3
		
			# Previous turn check
			for order in match_state.game_summary[-3].orders:
				if order is Combat_Order:
					if order.attacker_instance_id == unit_data.instance_id:
						num_auto_hits = 0
				elif order is Move_Order:
					if order.receiving_unit_instance_id == unit_data.instance_id:
						num_auto_hits = 0
			
			# Current turn check
			for order in match_state.game_summary[-1].orders:
				if order is Combat_Order:
					if order.attacker_instance_id == unit_data.instance_id:
						num_auto_hits = 0
				elif order is Move_Order:
					if order.receiving_unit_instance_id == unit_data.instance_id:
						num_auto_hits = 0
	
	return num_auto_hits

func get_num_auto_breaks(unit_data : Unit):
	# PLACEHOLDER - no auto breaks exist in rules
	return 0

func get_shooting_damage(attacker : Unit, target : Unit):
	if attacker.shooting == null:
		assert(false, "ERROR - Attempted to get shooting damage for unit with no shooting profile!")
	
	var base_damage = attacker.shooting.damage
	var damage_bonus = 0
	
	if unit_has_advantage(attacker, target):
		damage_bonus += 1
	
	return base_damage + damage_bonus

func get_unit_by_instance_id(instance_id : String):
	for x in match_state.grid_array.size():
		for y in match_state.grid_array[x].size():
			if match_state.grid_array[x][y] is Unit:
				if match_state.grid_array[x][y].instance_id == instance_id:
					return match_state.grid_array[x][y]
	return null

func get_opponent_player_index():
	return 1 - local_player_index

func get_unit_at_position(pos : Vector2):
	if grid_manager.is_within_grid(pos):
		if match_state.grid_array[pos.x][pos.y] is Unit:
			return match_state.grid_array[pos.x][pos.y]
	
	return null

func get_all_player_units(player_index : int):
	var units = []
	
	for x in match_state.grid_array.size():
		for y in match_state.grid_array[x].size():
			if match_state.grid_array[x][y] is Unit:
				if match_state.grid_array[x][y].player_index == player_index:
					units.append(match_state.grid_array[x][y])
	
	return units

func get_adjacent_enemies(unit_data : Unit, include_diagonals : bool):
	var enemies = []
	var adj_units = get_adjacent_units(unit_data, include_diagonals)
	for adj_unit in adj_units:
		if adj_unit.player_index != unit_data.player_index:
			enemies.append(adj_unit)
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
		if grid_manager.is_within_grid(square):
			if match_state.grid_array[square.x][square.y] is Unit:
				adjacent_units.append(match_state.grid_array[square.x][square.y])
	
	return adjacent_units

func get_adjacent_enemies_at_position(pos : Vector2, player_index : int, include_diagonals : bool):
	var enemies = []
	var adj_units = get_adjacent_units_at_position(pos, include_diagonals)
	for adj_unit in adj_units:
		if adj_unit.player_index != player_index:
			enemies.append(adj_unit)
	return enemies

func get_adjacent_allies_at_position(pos : Vector2, player_index : int, include_diagonals : bool):
	var allies = []
	var adj_units = get_adjacent_units_at_position(pos, include_diagonals)
	for adj_unit in adj_units:
		if adj_unit.player_index == player_index:
			allies.append(adj_unit)
	return allies

func get_heroic_context_mode(unit_data : Unit):
	if !unit_data is Hero_Unit:
		assert(false, "ERROR - Attempted to create a context mode for a Heroic Ability, but the selected unit is not a Hero!")
		false
	
	if unit_data is Warmaster_Unit:
		if MatchSettings.is_online_game:
			server_facade.submit_activity_event("Warmaster_Mode")
		return Warmaster_Mode.new(self, grid_manager, ui_manager)
	elif unit_data is Wizard_Unit:
		if MatchSettings.is_online_game:
			server_facade.submit_activity_event("Wizard_Mode")
		return Wizard_Mode.new(self, grid_manager, ui_manager)
	elif unit_data is Cleric_Unit:
		if MatchSettings.is_online_game:
			server_facade.submit_activity_event("Cleric_Mode")
		return Cleric_Mode.new(self, grid_manager, ui_manager)
	elif unit_data is Drummer_Unit:
		if MatchSettings.is_online_game:
			server_facade.submit_activity_event("Drummer_Mode")
		return Drummer_Mode.new(self, grid_manager, ui_manager)
	else:
		assert(false, "ERROR - Could not resolve the concrete type for provided Hero Unit when attempting to get context mode for ability.")

func get_faction_context_mode(faction_str : String):
	if faction_str == "humans":
		if MatchSettings.is_online_game:
			server_facade.submit_activity_event("Humans_Faction_Mode")
		return Humans_Faction_Mode.new(self, grid_manager, ui_manager)
	elif faction_str == "elves":
		if MatchSettings.is_online_game:
			server_facade.submit_activity_event("Elves_Faction_Mode")
		return Elves_Faction_Mode.new(self, grid_manager, ui_manager)
	elif faction_str == "orcs":
		if MatchSettings.is_online_game:
			server_facade.submit_activity_event("Orcs_Faction_Mode")
		return Orcs_Faction_Mode.new(self, grid_manager, ui_manager)
	elif faction_str == "undead":
		if MatchSettings.is_online_game:
			server_facade.submit_activity_event("Undead_Mode")
		return Undead_Faction_Mode.new(self, grid_manager, ui_manager)
	else:
		assert(false, "ERROR - Could not resolve the concrete type for Faction Order context mode.")

"""
func get_unit_state_report() -> Unit_State_Report:
	var report = Unit_State_Report.new()

	var active_player_index = match_state.active_player
	var inactive_player_index = 1 - match_state.active_player

	var active_player_units = get_all_player_units(active_player_index)
	var inactive_player_units = get_all_player_units(inactive_player_index)

	# Iterate over all active player units and fetch:
		# Units eligible for a free Move, Fight, Shoot or Ability order
		# Infantry units eligible for auto-6's
		# Archers units elgiible for auto-6's
	var eligible_for_free_order = []
	var has_auto_sixes_buff = []
	for unit in active_player_units:
		var eligible : bool = false


		if !eligible:
			var move_cost = evaluate_move_cost(unit)
			var can_move = evaluate_can_move(unit, move_cost)

			if can_move && move_cost == 0:
				eligible = true
		
		if !eligible:
			var fight_cost = evaluate_fight_cost(unit)
			var can_fight = evaluate_can_fight(unit, fight_cost)

			if can_fight && fight_cost == 0:
				eligible = true
		
		if !eligible:
			var ability_cost = evaluate_ability_cost(unit)
			var can_ability = evaluate_can_ability(unit, ability_cost)

			if can_ability && ability_cost == 0:
				eligible = true
		
		# If at least one of the three checks above passed, add this unit as being eligible for a free order
		if eligible:
			eligible_for_free_order.append(unit.instance_id)

		# If this unit is also eligible for auto 6's To Hit, add them to that as well
		if unit is Infantry_Unit || unit is Archers_Unit:
			if get_num_auto_hits(unit) > 0:
				has_auto_sixes_buff.append(unit.instance_id)
		
	report.eligible_for_free_order = eligible_for_free_order
	report.has_auto_sixes_buff = has_auto_sixes_buff
	
	# Iterate over all Orders in latest game_summary Turn object, for orders received THIS TURN, and fetch:
		# Units that received a Fight Order
		# Units that received a Shoot Order
		# Units that received an Ability Order
		# A Humans Ability Order - if so, add all of that player's units
		# An Orcs Ability Order - if so, add all of that player's units
	var received_fight_order_this_turn = []
	var received_shoot_order_this_turn = []
	var received_ability_order_this_turn = []
	var humans_ability_applies = []
	var orcs_ability_applies = []

	if match_state.game_summary.size() > 0:
		for order in match_state.game_summary[-1].orders:
			if order is Fight_Order:
				received_fight_order_this_turn.append(order.attacker_instance_id)
			elif order is Shoot_Order:
				received_shoot_order_this_turn.append(order.attacker_instance_id)
			elif order is Ability_Order:
				received_ability_order_this_turn.append(order.receiving_unit_instance_id)
			elif order is Humans_Order:
				# Append all units from the active player (since it is their turn, and they have issued this order)
				humans_ability_applies.append_array(active_player_units)
			elif order is Orcs_Order:
				orcs_ability_applies.append_array(active_player_units)
	
	report.received_fight_order_this_turn = received_fight_order_this_turn
	report.received_shoot_order_this_turn = received_shoot_order_this_turn
	report.received_ability_order_this_turn = received_ability_order_this_turn
	report.orcs_ability_applies = orcs_ability_applies

	# Iterate over all orders in previous game_summary Turn object (if it exists!), for orders received LAST TURN, and fetch:
		# Units that received a Fight Order
		# Units that received a Shoot Order
		# Units that received an Ability Order
		# A Humans Ability Order - if so, add all of that player's units
	var received_fight_order_last_turn = []
	var received_shoot_order_last_turn = []
	var received_ability_order_last_turn = []

	if match_state.game_summary.size() > 1:
		for order in match_state.game_summary[-2].orders:
			if order is Fight_Order:
				received_fight_order_last_turn.append(order.attacker_instance_id)
			elif order is Shoot_Order:
				received_shoot_order_last_turn.append(order.attacker_instance_id)
			elif order is Ability_Order:
				received_ability_order_last_turn.append(order.receiving_unit_instance_id)
			elif order is Humans_Order:
				# Append all units from the inactive player (since the order was issued last turn, and it is no longer their turn)
				# NOTE: This appends units found to those found previously when searching the current turn
				humans_ability_applies.append_array(inactive_player_units)
	
	report.received_fight_order_last_turn = received_fight_order_last_turn
	report.received_shoot_order_last_turn = received_shoot_order_last_turn
	report.received_ability_order_last_turn = received_ability_order_last_turn

	# This is the first time we set this - after having fetched it now from both the current turn and the previous turn
	report.humans_ability_applies = humans_ability_applies
	
	# Iterate over events_this_turn and fetch:
		# Units that moved
		# Units that teleported
		# Track units that were damaged and healed, save whichever happened last
	var moved_this_turn = []
	var teleported_this_turn = []
	var damaged_this_turn = []
	var healed_this_turn = []

	for event in match_state.events_this_turn:
		if event is Unit_Moved_Event:
			moved_this_turn.append(event.unit_instance_id)
		elif event is Unit_Teleported_Event:
			teleported_this_turn.append(event.unit_instance_id)
		elif event is Unit_Damaged_Event:
			if damaged_this_turn.count(event.unit_instance_id) == 0:
				damaged_this_turn.append(event.unit_instance_id)
			
			if healed_this_turn.count(event.unit_instance_id) > 0:
				healed_this_turn.remove(event.unit_instance_id)
		elif event is Unit_Healed_Event:
			if healed_this_turn.count(event.unit_instance_id) == 0:
				healed_this_turn.append(event.unit_instance_id)
			
			if damaged_this_turn.count(event.unit_instance_id) > 0:
				damaged_this_turn.remove(event.unit_instance_id)

	report.moved_this_turn = moved_this_turn
	report.teleported_this_turn = teleported_this_turn
	report.damaged_this_turn = damaged_this_turn
	report.healed_this_turn = healed_this_turn

	# Iterate over events_last_turn and fetch:
		# Units that moved
		# Units that teleported
	var moved_last_turn = []
	var teleported_last_turn = []

	for event in match_state.events_last_turn:
		if event is Unit_Moved_Event:
			moved_last_turn.append(event.unit_instance_id)
		elif event is Unit_Teleported_Event:
			teleported_last_turn.append(event.unit_instance_id)
	
	report.moved_last_turn = moved_last_turn
	report.teleported_last_turn = teleported_last_turn
	
	# Check for pending_combat_data, and fetch:
		# Unit that is attacking
		# Unit that is targeted
	var currently_attacking = []
	var currently_targeted = []

	if match_state.pending_combat_data != null:
		currently_attacking.append(match_state.pending_combat_data.attacker_instance_id)
		currently_targeted.append(match_state.pending_combat_data.target_instance_id)
	
	report.currently_attacking = currently_attacking
	report.currently_targeted = currently_targeted
	
	# Iterate over objectives in scenario_data, and fetch:
		# All units receiving a hero objective buff
	var has_objective_buff = []

	for objective in match_state.scenario_data.objectives:
		var p1_has_hero : bool = false
		var p2_has_hero : bool = false

		# First, iterate in search of a Hero on that objective
		for obj_square in objective.all_squares:
			var value = match_state.grid_array[obj_square.x][obj_square.y]
			if value is Hero_Unit:
				if value.player_index == 0:
					p1_has_hero = true
				elif value.player_index == 1:
					p2_has_hero = true
		
		# Having fetched Heroes, now check for eligible units (if a Hero exists)
		for obj_square in objective.all_squares:
			var value = match_state.grid_array[obj_square.x][obj_square.y]
			if value is Unit:
				if value.player_index == 0 && p1_has_hero:
					has_objective_buff.append(value.instance_id)
				elif value.player_index == 1 && p2_has_hero:
					has_objective_buff.append(value.instance_id)
	
	report.has_objective_buff = has_objective_buff

	return report
"""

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
		return
	
	if unit_data.faction != "elves":
		print("ERROR - Attempted to check for elves passive on a non-elves unit!")
		return
	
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
	if get_adjacent_enemies(unit_data, false).size() <= 0:
		return false
	
	# Has this unit already received a Move Order for 0 OP this turn?
	var is_eligible = true
	for order in match_state.game_summary[-1].orders:
		if order is Move_Order:
			if order.receiving_unit_instance_id == unit_data.instance_id && order.cost == 0:
				is_eligible = false
				break
	
	return is_eligible

func destroy_context_mode(clear_selection : bool):
	if clear_selection:
		clear_selection()
	
	# Set all Order Buttons to default styling
	ui_manager.set_active_order_button("NONE")
	
	# Clear the tooltip
	ui_manager.clear_tooltip()
	
	if context_mode == null:
		return
	
	print("Cleaning up " + context_mode.get_context_name())
	
	if context_mode.get_context_name() == "Rolling_Mode":
		pass
	
	# 1) Call the context mode's cleanup method to tidy up UI elements and selections etc
	context_mode.cleanup()
	
	# 2) Add the context mode to the destroy queue, and clear the context_mode member in this class
	var destroy_dict = {
		'context_mode': context_mode,
		'frames_alive': 0
	}
	context_destroy_queue.append(destroy_dict)
	context_mode = null
	
	if MatchSettings.is_online_game && match_state != null:
		if match_state.is_game_loop:
			server_facade.submit_activity_event("None")

func set_selected_unit(unit_data : Unit):
	selected_unit = unit_data
	grid_manager.update_selected_unit_highlight(unit_data.grid_xy)
	ui_manager.stats_mini_frame.enable_frame(unit_data, false) # TO-DO: CALCULATE ARMOUR BUFF
	ui_manager.stats_panel_maximised.populate_stats_panel(unit_data)

func clear_selection():
	if selected_unit != null:
		selected_unit = null
		grid_manager.clear_selected_unit_highlight()
		ui_manager.nullify_normal_actions_menu()
		grid_manager.remove_tile_highlights()
		ui_manager.stats_mini_frame.disable_frame()
		ui_manager.stats_panel_maximised.visible = false

func new_state_ready(state : Match_State):
	if self.match_state == null && phase == Phase.AWAITING:
		# Check if the game is being resumed from a loaded save
		if state.is_game_loop:
			phase = Phase.GAME_LOOP
			if grid_manager.grid_visible:
				grid_manager.hide_grid()
			event_bus.flag_entered_phase_game_loop()
		else:
			phase = Phase.MATCH_SETUP
			event_bus.flag_entered_phase_match_setup()
	
	if self.match_state != null:
		# After each tick or turn roll over, clear tile highlights and unit selections
		if self.match_state.tick_num != state.tick_num:
			clear_selection()
		
		# If this is the first time we have moved to game_over, submit player win (if they won)
		if MatchSettings.is_online_game && self.match_state.is_game_loop && state.is_game_over:
			# Do not record stats for games resumed from a save
			if MatchSettings.resume_state == null:
				if state.player_data[local_player_index].score > state.player_data[1 - local_player_index].score:
					FirebaseHelpers.submit_player_win()
	
	self.match_state = state
	event_bus.submit_state(state)
	
	# ISSUE: Given latency, Deploy Mode tries to force itself on again while waiting for new state. Set boolean flag
	if match_state.player_data[local_player_index].can_deploy == false:
		deployment_confirmed = true
	else:
		deployment_confirmed = false
	
	# HOTSEAT MULTIPLAYER ONLY: In Game loop, switch to active player
	if MatchSettings.is_hotseat_game && match_state.is_game_loop && !context_mode is Priority_Mode:
		if match_state.active_player != local_player_index:
			DEBUG_rotate_hotseat_player()
	
	# In an online game, if it is the opponent's turn and they are rolling a combat, highlight attacker and target
	if MatchSettings.is_online_game && match_state.active_player != local_player_index:
		if match_state.pending_combat_data != null:
			var attacker_square = get_unit_by_instance_id(match_state.pending_combat_data.attacker_instance_id).grid_xy
			var target_square = get_unit_by_instance_id(match_state.pending_combat_data.target_instance_id).grid_xy
			grid_manager.highlight_red_squares([attacker_square, target_square])
		else:
			grid_manager.remove_target_square_highlights()
	
	# Remaining behaviours only relevant if it is local player's turn
	if phase == Phase.GAME_LOOP && match_state.active_player == local_player_index:
	
		if match_state.pending_combat_data != null:
			# If a context exists, destroy it
			if context_mode != null:
				destroy_context_mode(true)
			
			# Create Rolling_Mode context! (DEBUG - Back to using currently_rolling bool, issues with Rolling_Mode being destroyed...)
			context_mode = Rolling_Mode.new(self, grid_manager, ui_manager)
			currently_rolling = true
			
			# Start rolling!
			var data : Pending_Combat_Data = match_state.pending_combat_data
			var attacker_unit_data : Unit = get_unit_by_instance_id(data.attacker_instance_id)
			var target_unit_data : Unit = get_unit_by_instance_id(data.target_instance_id)
			#ui_manager.run_combat_roll(data.to_hit_results, data.to_hit_target, data.to_break_results, data.to_break_target, data.total_damage)
			ui_manager.run_combat_roll(data, attacker_unit_data, target_unit_data)
			
			# BUG - Context mode is destroyed instantly, hiding this activity event,
			# but ONLY when the server is the one rolling attacks...
			if MatchSettings.is_online_game:
				if data is Pending_Melee_Data:
					server_facade.submit_activity_event("Fight_Mode_Rolling")
				elif data is Pending_Shoot_Data:
					server_facade.submit_activity_event("Shoot_Mode_Rolling")
			
		# Evaluate March and Faction Order buttons
		evaluate_multi_cost_actions()

func new_click_event(grid_xy : Vector2):
	grid_manager.highlight_target_square(grid_xy)

func new_activity_event(context_name : String):
	# For most Activity Events, a simple tooltip update is all that is required
	if context_name in ACTIVITY_STRINGS:
		var opponent_activity_string = ACTIVITY_STRINGS[context_name]
		ui_manager.set_tooltip_constant(opponent_activity_string)
		return
	
	# For Rolled_To_Hit and Rolled_To_Break events, query the Pending_Combat_Data object for elaborate details
	
	elif context_name in ["Rolled_To_Hit"] && match_state.pending_combat_data != null:
		var num_rolls = match_state.pending_combat_data.to_hit_results.size()
		var target = match_state.pending_combat_data.to_hit_target

		var num_successes = match_state.pending_combat_data.to_hit_results.filter(func(a): return a >= target).size()

		ui_manager.set_tooltip_constant("Opponent rolled " + str(num_rolls) + " dice To Hit! (" + str(num_successes) + " successful rolls.)")
	
	elif context_name in ["Rolled_To_Break"] && match_state.pending_combat_data != null:
		var num_rolls = match_state.pending_combat_data.to_break_results.size()
		var target = match_state.pending_combat_data.to_break_target

		var num_successes = match_state.pending_combat_data.to_break_results.filter(func(a): return a >= target).size()
		var damage = match_state.pending_combat_data.total_damage

		ui_manager.set_tooltip_constant("Opponent rolled " + str(num_rolls) + " dice To Break! (" + str(num_successes) + " successful rolls. Dealt " + str(damage) + " Damage!)")

func new_ghost_event(instance_id : String, new_pos : Vector2):
	var unit = get_unit_by_instance_id(instance_id)
	if unit != null && grid_manager.is_within_grid(new_pos):
		grid_manager.draw_unit_as_ghost(unit, new_pos)

func new_cancel_ghost_event():
	grid_manager.redraw_all_units(false)

func ok_to_drag(unit_data : Unit):
	# TEMP FIX! DICE ROLLING NEEDS TO BE A CONTEXT MODE
	if context_mode is Rolling_Mode:
		return false
	
	if context_mode != null:
		return context_mode.ok_to_drag(unit_data)
	
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2):
	# TEMP FIX! DICE ROLLING NEEDS TO BE A CONTEXT MODE
	if context_mode is Rolling_Mode:
		return
	
	# 1) If a context mode exists, pass the user action into it
	if context_mode != null:
		var action_handled : bool = context_mode.dragged_unit_dropped(unit_data, coords)
		
		# If a context mode returns false, it means that the context wants to be destroyed
		# in response to the given action
		if !action_handled:
			destroy_context_mode(true)

# Handle player clicking on unit game objects	
func _on_event_bus_unit_clicked(unit_data : Unit, click_position : Vector2):
	# TEMP FIX! DICE ROLLING NEEDS TO BE A CONTEXT MODE
	if context_mode is Rolling_Mode || currently_rolling || match_state.is_game_over:
		return
	
	# Send a ClickEvent to online oppponent (ONLY during game loop)
	#if match_state != null && grid_manager.is_within_grid(unit_data.grid_xy):
		#if MatchSettings.is_online_game && match_state.is_game_loop:
			#server_facade.submit_click_event(unit_data.grid_xy)
	
	# If the Client_Manager has forced the grid on, switch it off again
	if forced_grid_on:
		forced_grid_on = false
		grid_manager.hide_grid()
	
	# If a context mode exists, route user actions to context mode!
	if context_mode != null:
		var action_handled : bool = context_mode.unit_clicked(unit_data, click_position)
		
		# If a context mode returns false, it means that the context wants to be destroyed
		# in response to the given action
		if !action_handled:
			destroy_context_mode(true)
			
			# Recursively call this method again to reselect the new unit
			_on_event_bus_unit_clicked(unit_data, click_position)
		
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
	
	# 4) Show passive highlights for enemy units, or friendly units in off-turn (toggle grid-on)
	if friendly_unit == false || is_player_turn == false:
		if grid_manager.grid_visible == false:
			forced_grid_on = true
			grid_manager.show_grid()
		
		grid_manager.highlight_move_squares(unit_data.player_index, unit_data.speed, unit_data.grid_xy, false, true)
		
		# If the unit has a shooting profile, also highlight their shoot range
		if unit_data.shooting != null:
			grid_manager.highlight_shoot_squares(unit_data.player_index, unit_data.speed, unit_data.grid_xy, false, true, unit_data.shooting.range)
		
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
		_on_event_bus_action_button_pressed("MOVE")

func _on_event_bus_empty_square_clicked(grid_xy : Vector2):
	ui_manager.hide_army_lists()
	
	# TEMP FIX! DICE ROLLING NEEDS TO BE A CONTEXT MODE
	if context_mode is Rolling_Mode || currently_rolling || match_state.is_game_over:
		return
	
	# Send a ClickEvent to online oppponent (ONLY during game loop)
	#if match_state != null && grid_manager.is_within_grid(grid_xy):
		#if MatchSettings.is_online_game && match_state.is_game_loop:
			#server_facade.submit_click_event(grid_xy)
	
	# 1) If a context exists, pass the user event on
	if context_mode != null:
		var action_handled : bool = context_mode.empty_square_clicked(grid_xy)
		
		# If a context mode returns false, it means that the context wants to be destroyed
		# in response to the given action
		if !action_handled:
			destroy_context_mode(true)
		
		return
	
	# 2) Otherwise, clear the selection
	clear_selection()
	
	# 3) If the grid was forced on, toggle it again
	if forced_grid_on:
		forced_grid_on = false
		grid_manager.hide_grid()

func _on_event_bus_action_button_pressed(button : String):
	# TEMP FIX! DICE ROLLING NEEDS TO BE A CONTEXT MODE
	if context_mode is Rolling_Mode || currently_rolling || match_state.is_game_over:
		return
	
	# 1) Ensure that we are in the game loop
	if phase != Phase.GAME_LOOP:
		return
	
	# 2) Check that we are the active player
	if match_state.active_player != local_player_index:
		return
	
	# 3) Ensure that a selected unit exists! (Except in ths case of FACTION)
	if selected_unit == null && !button in ["FACTION"]:
		return
	
	# 4) Do not allow action button presses if context is Rolling_Mode
	if context_mode != null:
		if context_mode is Rolling_Mode:
			return
		
		# 5) If the button corresponds to an order that should retain the unit
		# selection on Client_Manager (Move, Fight, Shoot, Ability), destroy existing context
		# but preserve the selection.
		# - Otherwise, if the order is March or Faction (contexts that handle unit
		# selection themselves), destroy the current context and remove the unit selection
		var clear_selected_unit = false
		
		if button in ["FACTION"]:
			clear_selected_unit = true
			
		destroy_context_mode(clear_selected_unit)
	
	# 6) Create the new context mode
	if button == "MOVE":
		context_mode = Move_Mode.new(self, grid_manager, ui_manager)
		if MatchSettings.is_online_game:
			server_facade.submit_activity_event("Move_Mode")
		ui_manager.set_selected_order("MOVE")
		ui_manager.set_active_order_button("MOVE")
	elif button == "FIGHT":
		context_mode = Fight_Mode.new(self, grid_manager, ui_manager)
		if MatchSettings.is_online_game:
			server_facade.submit_activity_event("Fight_Mode")
		ui_manager.set_selected_order("FIGHT")
		ui_manager.set_active_order_button("FIGHT")
	elif button == "SHOOT":
		context_mode = Shoot_Mode.new(self, grid_manager, ui_manager)
		if MatchSettings.is_online_game:
			server_facade.submit_activity_event("Shoot_Mode")
		ui_manager.set_selected_order("SHOOT")
		ui_manager.set_active_order_button("SHOOT")
	elif button == "ABILITY":
		context_mode = get_heroic_context_mode(selected_unit)
		ui_manager.set_selected_order("ABILITY")
		ui_manager.set_active_order_button("ABILITY")
	elif button == "FACTION":
		context_mode = get_faction_context_mode(match_state.player_data[match_state.active_player].army_list.faction)
		ui_manager.set_selected_order("FACTION")
		ui_manager.set_active_order_button("FACTION")

func _on_event_bus_confirm_button_pressed():
	# TEMP FIX! DICE ROLLING NEEDS TO BE A CONTEXT MODE
	if context_mode is Rolling_Mode || currently_rolling || match_state.is_game_over:
		return

	if context_mode != null:
		var action_handled : bool = context_mode.pressed_confirm()
		
		# If a context mode returns false, it means that the context wants to be destroyed
		# in response to the given action
		if !action_handled:
			destroy_context_mode(true)

func _on_event_bus_cancel_button_pressed():
	# TEMP FIX! DICE ROLLING NEEDS TO BE A CONTEXT MODE
	if context_mode is Rolling_Mode || currently_rolling || match_state.is_game_over:
		return
	
	if context_mode != null:
		var action_handled : bool = context_mode.pressed_cancel()
		
		# If a context mode returns false, it means that the context wants to be destroyed
		# in response to the given action
		if !action_handled:
			destroy_context_mode(true)

func toggle_grid():
	# TEMP FIX! DICE ROLLING NEEDS TO BE A CONTEXT MODE
	if context_mode is Rolling_Mode || currently_rolling || match_state.is_game_over:
		return
	
	if context_mode != null:
		context_mode.toggle_grid()
		return
	
	if grid_manager.grid_visible:
		grid_manager.hide_grid()
	else:
		grid_manager.show_grid()

