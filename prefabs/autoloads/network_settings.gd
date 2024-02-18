extends Node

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

func _process(delta):
	if peer_found == false && room != null:
		search_for_peer()
	
	if peer_found && local_handshake_complete == false:
		send_handshake()
	
	if local_handshake_complete && remote_handshake_complete:
		MatchSettings.is_hotseat_game = false
		MatchSettings.is_online_game = true

func create_game(army_list : Dictionary):
	# Set self as player 1
	local_player_index = 0
	local_army_list = army_list
	room = MatchaRoom.create_server_room()

func join_game(army_list : Dictionary, join_code : String):
	# Set self as player 2
	local_player_index = 1
	local_army_list = army_list
	room = MatchaRoom.create_client_room(join_code)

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

func send_handshake():
	connected_peer.matcha_peer.send_event("handshake", [{
		"army_list": local_army_list,
		"client_version": MenuGlobals.client_version
	}])
	
	local_handshake_complete = true

func _on_peer_handshake(init_dict : Dictionary, _peer : MatchaPeer):
	var army_list : Dictionary = init_dict.army_list
	var client_version : String = init_dict.client_version
	
	connected_peer.army_list = army_list
	connected_peer.client_version = client_version
	
	if client_version != MenuGlobals.client_version:
		print("CLIENT VERSIONS DID NOT MATCH! - Make this elegant.")
		# TODO: Elegantly inform player of client version mismatch
		get_tree().quit()
	
	remote_handshake_complete = true

# Player 1 will call this during game level setup to begin listening for [X]ActionEvents
func setup_remote_client_listeners(remote_client : Remote_Client):
	var peer = connected_peer.matcha_peer
	
	peer.on_event("EndTurnActionEvent", remote_client._on_end_turn_action_event.bind(peer))
	peer.on_event("NotifyRollActionEvent", remote_client._on_notify_roll_action_event.bind(peer))
	
	peer.on_event("DeploymentActionEvent", remote_client._on_deployment_action_event.bind(peer))
	
	peer.on_event("MoveActionEvent", remote_client._on_move_action_event.bind(peer))
	peer.on_event("MarchActionEvent", remote_client._on_march_action_event.bind(peer))
	peer.on_event("FightActionEvent", remote_client._on_fight_action_event.bind(peer))
	peer.on_event("ShootActionEvent", remote_client._on_shoot_action_event.bind(peer))
	
	peer.on_event("ClericActionEvent", remote_client._on_cleric_action_event.bind(peer))
	peer.on_event("WizardActionEvent", remote_client._on_wizard_action_event.bind(peer))
	peer.on_event("WarmasterActionEvent", remote_client._on_warmaster_action_event.bind(peer))
	peer.on_event("DrummerActionEvent", remote_client._on_drummer_action_event.bind(peer))
	
	peer.on_event("HumansActionEvent", remote_client._on_humans_action_event.bind(peer))
	peer.on_event("OrcsActionEvent", remote_client._on_orcs_action_event.bind(peer))
	peer.on_event("UndeadActionEvent", remote_client._on_undead_action_event.bind(peer))
	peer.on_event("ElvesActionEvent", remote_client._on_elves_action_event.bind(peer))
	
	peer.on_event("PollStateActionEvent", remote_client._on_poll_state_action_event.bind(peer))

# Player 2 will call this during game level setup to begin listening for NewStateEvents
func setup_remote_server_listeners(remote_server : Remote_Server):
	var peer = connected_peer.matcha_peer
	
	peer.on_event("NewStateEvent", remote_server._on_new_state_event.bind(peer))
