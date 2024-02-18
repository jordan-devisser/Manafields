extends Node
class_name Remote_Client

var local_server : Local_Server = null

func _init(local_server : Local_Server):
	self.local_server = local_server
	
	# Listen for ActionEvents coming over the wire from Player 2
	NetworkSettings.setup_remote_client_listeners(self)

func publish_state(state : Match_State):
	# SERIALISE MATCH_STATE DATA TO BE SENT OVER THE WIRE
	# Do not flip Vectors! That occurs only on the P2 side
	pass

# TODO: Define handlers for all Matcha ActionEvents expected from player 2
# Route them to Local_Server


