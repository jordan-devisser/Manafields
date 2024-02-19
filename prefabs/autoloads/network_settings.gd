extends Node

signal creating_server
signal joining_server
signal peer_discovered
signal performing_handshake
signal handshake_complete
signal waiting_for_server

var connected_peer = {
	"matcha_peer": null, # MatchaPeer
	"player_index": null, # int
	"army_list": null, # Dictionary
	"client_version": null, # String (from MenuGlobals)
}

var local_player_index : int = -1

var local_handshake_complete : bool = false
var remote_handshake_complete : bool = false

var room : MatchaRoom = null
var peer_found : bool = false

var local_army_list : Dictionary

var game_started : bool = false

func _process(delta):
	if peer_found == false && room != null:
		search_for_peer()
	
	if peer_found && local_handshake_complete == false:
		send_handshake()
	
	if !game_started && local_handshake_complete && remote_handshake_complete && local_player_index == 1:
		waiting_for_server.emit()
	elif local_handshake_complete && remote_handshake_complete:
		handshake_complete.emit()
	
	if !game_started && local_player_index == 0:
		if local_handshake_complete && remote_handshake_complete:
			progress_to_game()

func create_game(army_list : Dictionary):
	# Set self as player 1
	local_player_index = 0
	local_army_list = army_list
	room = MatchaRoom.create_server_room()
	#room = MatchaRoom.create_server_room({"peer_id":"test123", "id":"test123", "room_id":"test123"}) # <- "Tracker failure: invalid info_hash, Tracker: wss://tracker.files.fm:7073/announce
	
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
	
	# KICK OFF THE GAME!
	get_tree().change_scene_to_file("res://levels/default_level.tscn")
	game_started = true

func search_for_peer():
	# Iterate over connected peers, attempt first connection possible
	for peer : MatchaPeer in room.connected_peers:
		# Capture the MatchaPeer object for the connected peer, then destroy the lobby
		connected_peer.matcha_peer = peer
		connected_peer.player_index = 1 - local_player_index
		peer_found = true
		room = null
		
		# Listen for a handshake from the peer
		peer.on_event("handshake", self._on_peer_handshake.bind(peer))
		
		# Emit "peer_discovered" for use on client lobby screens
		peer_discovered.emit()
		
		if local_player_index == 0:
			print("SERVER: Peer found!")
		elif local_player_index == 1:
			print("CLIENT: Peer found!")
			
			# Listen for the signal from server that it is ok to load in
			peer.on_event("game_ready", self._on_peer_game_ready.bind(peer))

func send_handshake():
	connected_peer.matcha_peer.send_event("handshake", [{
		"army_list": local_army_list,
		"client_version": MenuGlobals.client_version
	}])
	
	performing_handshake.emit()
	
	local_handshake_complete = true

func cancel_networking():
	connected_peer = {
		"matcha_peer": null, # MatchaPeer
		"player_index": null, # int
		"army_list": null, # Dictionary
		"client_version": null, # String (from MenuGlobals)
	}
	
	local_player_index = -1
	
	local_handshake_complete = false
	remote_handshake_complete = false

	room = null
	peer_found = false

	local_army_list = {}
	
	MatchSettings.is_hotseat_game = false
	MatchSettings.is_online_game = false
	MatchSettings.p1_army_list_basic = {}
	MatchSettings.p2_army_list_basic = {}

func _on_peer_handshake(init_dict : Dictionary, _peer : MatchaPeer):
	var army_list : Dictionary = init_dict.army_list
	var client_version : String = init_dict.client_version
	
	connected_peer.army_list = army_list
	connected_peer.client_version = client_version
	
	if client_version != MenuGlobals.client_version:
		print("CLIENT VERSIONS DID NOT MATCH! - Make this elegant.")
		# TODO: Elegantly inform player of client version mismatch
		get_tree().quit()
	
	performing_handshake.emit()
	
	remote_handshake_complete = true

func _on_peer_game_ready(_peer : MatchaPeer):
	progress_to_game()
