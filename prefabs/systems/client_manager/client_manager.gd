extends Node2D

enum Phase {AWAITING, MATCH_SETUP, DEPLOY_LOOP, PRIORITY, GAME_LOOP, GAME_OVER}
var phase : Phase = Phase.AWAITING

# server assigns a player index that is used to access
# player-specific data from Match_State objects.
# DURING DEV: hotseat multiplayer requires this value
# to always be the current player. ALSO, display the
# value of this variable in the UI at all times
var local_player_index : int = 0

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
	
	var p1_deployed = "(complete)" if match_state.player_deployment_tray[0].size() == 0 else "(waiting)"
	var p2_deployed = "(complete)" if match_state.player_deployment_tray[1].size() == 0 else "(waiting)"
	
	var p1_rolled_prio = str(match_state.player_priority_results[0]) if match_state.player_awaiting_priority_roll[0] == false else "(waiting - press SPACE)"
	var p2_rolled_prio = str(match_state.player_priority_results[1]) if match_state.player_awaiting_priority_roll[1] == false else "(waiting - press SPACE)"
	
	var p1_score = str(match_state.player_score[0])
	var p2_score = str(match_state.player_score[1])
	var turn_num = str(match_state.turn_number)
	var active_player = str(match_state.active_player + 1)
	var order_points = str(match_state.order_points_remaining)
	
	if phase == Phase.DEPLOY_LOOP:
		output_str += "CURRENT PLAYER: " + current_player + "\n"
		output_str += "\nP1 DEPLOYED: " + p1_deployed + "\nP2 DEPLOYED: " + p2_deployed + "\n"
	elif phase == Phase.PRIORITY:
		output_str += "CURRENT PLAYER: " + current_player + "\n"
		output_str += "P1 PRIORITY: " + p1_rolled_prio + "\nP2 PRIORITY: " + p2_rolled_prio + "\n"
		if match_state.player_awaiting_priority_roll.all(func(value): return value == false):
			output_str += "\nPRESS SPACE TO START"
	elif phase == Phase.GAME_LOOP:
		output_str += "P1 SCORE: " + p1_score + "\nP2 SCORE: " + p2_score + "\n\n"
		output_str += "TURN: " + turn_num + "\n\n"
		output_str += "ACTIVE PLAYER: " + active_player + "\n"
		output_str += "ORDER POINTS: " + order_points
	
	ui_manager.get_node("DEBUG_Generic_Message_Label").text = output_str
	

func process_phase_game_loop():
	# DEBUG HOTSEAT ONLY
	if local_player_index != match_state.active_player:
		DEBUG_set_hotseat_player(match_state.active_player)

func process_phase_priority():
	# DEBUG - ROTATE HOTSEAT, allow other player to roll priority after opponent has done so
	if match_state.player_awaiting_priority_roll[local_player_index] == false && match_state.player_awaiting_priority_roll[get_passive_player_index()] == true:
		DEBUG_rotate_hotseat_player()
	
	# NOT DEBUG - if the local player hasn't rolled yet, and they press the prompt, begin rolling for priority:
	if match_state.player_awaiting_priority_roll[local_player_index] == true && Input.is_action_just_pressed("ui_accept"):
		ui_manager.run_priority_roll(match_state.player_priority_results[local_player_index])
	# if both players have rolled priority, and the local player has pressed the prompt to continue, enter game loop
	elif match_state.player_awaiting_priority_roll.all(func(value): return value == false) && Input.is_action_just_pressed("ui_accept"):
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
		print("ERROR - Reached match setup without init_data handshake received")
		return
	
	# send initial game state to event bus for broadcast, kicking off local gameobjects pipeline
	event_bus.submit_state(match_state)
	phase = Phase.DEPLOY_LOOP
	event_bus.flag_entered_phase_deploy_loop()
	
	# DEBUG - kick off hotseat swapping
	DEBUG_set_hotseat_player(local_player_index)
	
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
			return parsed
		else:
			assert(false, "ERROR: Local army list file could not be parsed as JSON!")
	else:
		assert(false, "ERROR! Army list file could not be found.")

func submit_action_deploy_unit(unit : Unit, coords : Vector2):
	if phase != Phase.DEPLOY_LOOP:
		assert(false, "ERROR: Attempted to deploy a unit outside of deployment loop!")
		return
	
	# check for valid deployment square (in player's DZ, and not occupied by any units or terrain)
	if match_state.player_dz_cells[local_player_index].has(coords) && match_state.grid_array[coords.x][coords.y] is int:
		# check that player is permitted to deploy
		if match_state.player_can_deploy[local_player_index]:
			# check that this unit still exists in deployment tray
			if match_state.player_deployment_tray[local_player_index].has(unit):
				# submit the deployment to the server
				server_facade.submit_action_deploy_unit(unit, local_player_index, coords)
				
				# DEBUG - HOT SEAT DEV MODE ONLY - SWITCH TO PLAYER 2 WHEN PLAYER 1 DEPLOYMENT COMPLETE
				if local_player_index == 0 && match_state.player_deployment_tray[0].size() == 0:
					DEBUG_set_hotseat_player(1)
					server_facade.manual_request_new_state() # ABSOLUTELY DEBUG - this method is dangerous
					ui_manager.refresh_deployment_tray() # ? also debug - deployment tray should refresh upon new state from server

func new_state_ready(state : Match_State):
	self.match_state = state
	event_bus.submit_state(state)

func notify_roll_completed():
	server_facade.notify_roll_completed(local_player_index)

# THIS IS BROKEN SINCE 1-FOR-1 DEPLOYMENT WAS REMOVED
func DEBUG_automate_deployment():
	if match_state.player_deployment_tray[local_player_index].size() > 0:
		var coords = null
		
		while (coords == null):
			var index = RandomNumberGenerator.new().randi_range(0, match_state.player_dz_cells[local_player_index].size() -1)
			var cell = match_state.player_dz_cells[local_player_index][index]
			
			if match_state.grid_array[cell.x][cell.y] is int:
				coords = cell
		
		submit_action_deploy_unit(match_state.player_deployment_tray[local_player_index][0], coords)

func get_passive_player_index():
	return 1 - local_player_index
	
# Be really careful of having this inside loops or per-frame process functions
func DEBUG_rotate_hotseat_player():
	local_player_index = 1 - local_player_index
	event_bus.flag_switched_hotseat_player(local_player_index)

func DEBUG_set_hotseat_player(index : int):
	local_player_index = index
	event_bus.flag_switched_hotseat_player(local_player_index)

# Handle player clicking on unit game objects	
func _on_event_bus_unit_clicked(unit_data, click_position):
	# clear tile highlights, reset actions menu, unselect unit if any
	reset_selection()
	
	# 1) SHOW STATS SHEET (should happen during deploy loop as well as game loop)	
	ui_manager.game_board_selected_unit = unit_data

	# If we are in the game loop:
	if phase == Phase.GAME_LOOP:
		var own_unit = unit_data.player_index == local_player_index
		grid_manager.highlight_move_squares(unit_data.speed, unit_data.grid_xy, own_unit, false)
		
		# If player owns the unit AND it is their turn
		if match_state.active_player == local_player_index && unit_data.player_index == local_player_index:
			# 3) SHOW ACTIONS TRAY
			var can_move = true
			var can_fight = true # TO-DO: check for enemy in adjacent square first
			var can_shoot = unit_data.shooting_dice_per_hp > 0
			var can_ability = unit_data.ability.length() > 0
			
			ui_manager.update_actions_menu(can_move, can_fight, can_shoot, can_ability)
			# EXTRA: Pass in a short description of an ABILITY, if the unit has one, to be shown on-hover
			# EXTRA: Pass in the costs of Orders (including conditionally-affected costs)
		else:
			ui_manager.update_actions_menu(false, false, false, false)

func reset_selection():
	ui_manager.game_board_selected_unit = null
	ui_manager.update_actions_menu(false, false, false, false)
	grid_manager.remove_tile_highlights()

func _on_event_bus_empty_square_clicked():
	reset_selection()
