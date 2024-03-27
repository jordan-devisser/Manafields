extends Node

signal creating_server
signal joining_server
signal peer_discovered
signal handshake_sent
signal handshake_received
signal client_version_mismatch
signal server_attempted_resume
signal client_refused_resume
signal waiting_for_server
signal client_timed_out
signal peer_army_list_invalid
signal peer_rejected_list

var connected_peer = {
	"matcha_peer": null, # MatchaPeer
	"firebase_uid": null, # String (from MenuGlobals)
	"display_name": null, # String (from MenuGlobals)
	"player_index": null, # int
	"army_list": null, # Dictionary
	"client_version": null, # String (from MenuGlobals)
}

var local_player_index : int = -1

var local_handshake_complete : bool = false
var remote_handshake_complete : bool = false

var room : MatchaRoom = null
var peer_found : bool = false

var join_code : String

var local_army_list : Dictionary

var game_started : bool = false

var num_additional_handshakes : int = 0
var rolled_scenario = null

func _process(delta):
	# If a MatchaRoom exists, but no peer is found, search for a peer
	if peer_found == false && room != null:
		search_for_peer()
	
	# If a peer has been found, but we haven't sent a handshake yet, send a handshake
	#elif peer_found && local_handshake_complete == false:
		#send_handshake()
	elif peer_found && !game_started:
		send_handshake()
	
	# Player 1 (Server) Pre-game Procedure:
	if !game_started && local_player_index == 0:
		# If both handshakes complete, progress to the game level to initialise
		if local_handshake_complete && remote_handshake_complete:
			progress_to_game()
	
	# Player 2 (Client) Pre-game Procedure:
	elif !game_started && local_player_index == 1:
		# If both handshakes complete, wait for the server to begin the game:
		if local_handshake_complete && remote_handshake_complete:
			waiting_for_server.emit()

func create_game(army_list : Dictionary):
	# Set self as player 1
	local_player_index = 0
	local_army_list = army_list
	
	# Randomly roll a scenario for the game - ONLY if this is a new game
	if MatchSettings.resume_state == null:
		rolled_scenario = randomise_scenario()
	else:
		rolled_scenario = MatchSettings.scenario
	
	room = MatchaRoom.create_server_room()
	join_code = room.id.substr(0, 5) # Used to name save game files
	creating_server.emit()

func join_game(army_list : Dictionary, join_code : String):
	# Set self as player 2
	local_player_index = 1
	local_army_list = army_list
	room = MatchaRoom.create_client_room(join_code)
	
	joining_server.emit()

func progress_to_game():
	MatchSettings.is_hotseat_game = false
	MatchSettings.is_online_game = true
	
	MatchSettings.scenario = rolled_scenario
	
	# KICK OFF THE GAME!
	get_tree().change_scene_to_file("res://levels/default_level.tscn")
	game_started = true

func search_for_peer():
	# Iterate over connected peers, attempt first connection possible
	for peer : MatchaPeer in room.connected_peers:
		# Capture the MatchaPeer object for the connected peer, then destroy the lobby
		connected_peer.matcha_peer = peer
		connected_peer.player_index = 1 - local_player_index
		
		# Listen for a handshake from the peer
		peer.on_event("handshake", self._on_peer_handshake.bind(peer))

		# Listen for a list rejection from the peer
		peer.on_event("list_rejection", self._on_peer_list_rejection.bind(peer))
		
		# Emit "peer_discovered" for use on client lobby screens
		peer_discovered.emit()
		
		if local_player_index == 0:
			print("SERVER: Peer found!")
			
			# Listen for signal from client that they have successfully loaded in
			peer.on_event("game_ready", self._on_client_game_ready.bind(peer))
		elif local_player_index == 1:
			print("CLIENT: Peer found!")
			
			# Listen for the signal from server that it is ok to load in
			peer.on_event("game_ready", self._on_server_game_ready.bind(peer))
		
		peer_found = true

func send_handshake():
	if local_player_index == 0:
		connected_peer.matcha_peer.send_event("handshake", [{
			"army_list": local_army_list,
			"firebase_uid": MenuGlobals.firebase_uid,
			"display_name": MenuGlobals.display_name,
			"client_version": MenuGlobals.client_version,
			"is_resumed_game": MatchSettings.resume_state != null,
			"scenario": rolled_scenario
		}])
	elif local_player_index == 1:
		connected_peer.matcha_peer.send_event("handshake", [{
			"army_list": local_army_list,
			"firebase_uid": MenuGlobals.firebase_uid,
			"display_name": MenuGlobals.display_name,
			"client_version": MenuGlobals.client_version,
			"new_game_only": MatchSettings.new_game_only
		}])
	
	handshake_sent.emit()
	local_handshake_complete = true
	
	if local_player_index == 0:
		print("SERVER: Sent handshake!")
	elif local_player_index == 1:
		print("CLIENT: Sent handshake!")

func cancel_networking():
	connected_peer = {
		"matcha_peer": null, # MatchaPeer
		"player_index": null, # int
		"firebase_uid": null, # String (from MenuGlobals)
		"display_name": null, # String (from MenuGlobals)
		"army_list": null, # Dictionary
		"client_version": null, # String (from MenuGlobals)
	}
	
	local_player_index = -1
	
	local_handshake_complete = false
	remote_handshake_complete = false

	room = null
	peer_found = false

	join_code = ""

	local_army_list = {}
	
	MatchSettings.is_hotseat_game = false
	MatchSettings.is_online_game = false
	MatchSettings.p1_army_list_basic = {}
	MatchSettings.p2_army_list_basic = {}
	MatchSettings.resume_state = null
	MatchSettings.new_game_only = true
	MatchSettings.scenario = ""

func _on_peer_handshake(init_dict : Dictionary, _peer : MatchaPeer):
	print("Player " + str(local_player_index + 1) + ": Received handshake!")
	
	var army_list : Dictionary = init_dict.army_list
	var client_version : String = init_dict.client_version
	
	connected_peer.display_name = init_dict.display_name
	connected_peer.firebase_uid = init_dict.firebase_uid
	connected_peer.army_list = army_list
	connected_peer.client_version = client_version
	
	# Do not allow a player to match with themselves
	if connected_peer.firebase_uid == MenuGlobals.firebase_uid:
		client_timed_out.emit()
		NetworkSettings.cancel_networking()
		return
	
	# Ensure client versions match
	if client_version != MenuGlobals.client_version:
		client_version_mismatch.emit()
		NetworkSettings.cancel_networking()
		return
	
	var validation_required : bool = true
	
	# Check if the game is being resumed, act according to preferences
	if local_player_index == 1:
		rolled_scenario = init_dict["scenario"]
		
		if init_dict.is_resumed_game == true:
			validation_required = false
			
			if MatchSettings.new_game_only == true:
				server_attempted_resume.emit()
				NetworkSettings.cancel_networking()
				return
	
	# Stop connection attempt if Client does not wish to play a loaded game
	if local_player_index == 0:
		if MatchSettings.resume_state != null:
			validation_required = false
		
		if init_dict.new_game_only == true:
			if MatchSettings.resume_state != null:
				client_refused_resume.emit()
				NetworkSettings.cancel_networking()
				return

	# NEW GAMES ONLY - Validate peer army list, abort if invalid
	if validation_required:
		if Basic_List_Validator.list_is_valid(army_list) == false:
			peer_army_list_invalid.emit()
			NetworkSettings.cancel_networking()
			return

	handshake_received.emit()
	remote_handshake_complete = true

func randomise_scenario():
	var scenarios = ["the_clearing", "the_tombstones", "the_ritual_grounds", "the_crucible", "the_temple", "the_prison"]
	var rng = RandomNumberGenerator.new()
	rng.randomize()
	
	return scenarios[rng.randi_range(0, scenarios.size() - 1)]

func _on_peer_list_rejection(_peer : MatchaPeer):
	peer_rejected_list.emit()
	NetworkSettings.cancel_networking()

func _on_client_game_ready(_peer : MatchaPeer):
	room = null

func _on_server_game_ready(_peer : MatchaPeer):
	progress_to_game()
	room = null
