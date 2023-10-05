extends Node2D

enum State {AWAITING, MATCH_SETUP, DEPLOY_LOOP, GAME_LOOP, GAME_OVER}
var game_state : State = State.AWAITING

var local_army_list = null
@onready var local_army_list_validator = preload("res://prefabs/systems/client_manager/local_army_list_validator.tscn")

var init_data = null
@onready var server_facade = get_parent().get_node("Server_Facade")
@onready var match_data = get_node("Match_Data")

func _process(delta):
	process_finite_state()

func process_finite_state():
	if game_state == State.AWAITING:
		process_state_awaiting()
	elif game_state == State.MATCH_SETUP:
		process_state_match_setup()
	elif game_state == State.DEPLOY_LOOP:
		# DO DEPLOY STUFF
		pass
	elif game_state == State.GAME_LOOP:
		# DO GAME LOOP STUFF
		pass
	elif game_state == State.GAME_OVER:
		# DO GAME OVER STUFF
		pass

func process_state_match_setup():
	if init_data == null:
		game_state = State.AWAITING
		print("ERROR - Reached match setup without init_data handshake received")
		return
	
	# send init data to Match_Data for filling in local data model
	# kick off Data -> Game World pipeline ?? where should grid live ??
	# change state to DEPLOY_LOOP
	match_data.init_game_state(init_data)
	game_state = State.DEPLOY_LOOP
	

func process_state_awaiting():
	# if server handshake has not been made, and local army list has not been
	# validated, validate local army list
	if init_data == null && local_army_list == null:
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
	if local_army_list != null && init_data == null:
		var reply = server_facade.perform_init_handshake(local_army_list)
		
		if reply == null:
			# HANDLE: SERVER SAYS NO, INVALID LIST, TRY AGAIN
			pass
		else:
			init_data = reply
			game_state = State.MATCH_SETUP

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
