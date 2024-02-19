extends Node

signal creating_server
signal joining_server
signal peer_discovered
signal handshake_sent
signal handshake_received
signal client_version_mismatch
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

var handshake_timer : Timer = null

func _process(delta):
	if peer_found == false && room != null:
		search_for_peer()
	
	elif peer_found && local_handshake_complete == false:
		send_handshake(false)
	
	elif local_handshake_complete && remote_handshake_complete && local_player_index == 1:
		waiting_for_server.emit()
	
	if !game_started && local_player_index == 0:
		if local_handshake_complete && remote_handshake_complete:
			progress_to_game()

func create_game(army_list : Dictionary):
	# Set self as player 1
	local_player_index = 0
	local_army_list = army_list
	room = MatchaRoom.create_server_room()
	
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

func send_handshake(request_again : bool):
	connected_peer.matcha_peer.send_event("handshake", [{
		"army_list": local_army_list,
		"client_version": MenuGlobals.client_version,
		"request_again": request_again
	}])
	
	handshake_sent.emit()
	
	set_handshake_timer()
	
	local_handshake_complete = true

func set_handshake_timer():
	handshake_timer = Timer.new()
	
	handshake_timer.wait_time = 3.0 # 3 seconds
	handshake_timer.one_shot = true
	handshake_timer.autostart = true
	
	handshake_timer.connect("timeout", Callable(self._on_handshake_timer_timeout))
	self.add_child(handshake_timer)

func _on_handshake_timer_timeout():
	print("Player " + str(local_player_index + 1) + "'s handshake timer timed out! Peer connection status: " + str(connected_peer.matcha_peer.is_connected))
	if remote_handshake_complete == false:
		print("Player " + str(local_player_index + 1) + " asked for a second handshake! Peer connection status: " + str(connected_peer.matcha_peer.is_connected))
		send_handshake(true)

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
	
	handshake_timer.stop()
	handshake_timer.queue_free()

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
		client_version_mismatch.emit()
	
	handshake_received.emit()
	remote_handshake_complete = true
	
	# If the handshake contains a request_again flag, send handshake once more
	if init_dict.request_again:
		send_handshake(false)

func _on_peer_game_ready(_peer : MatchaPeer):
	progress_to_game()
