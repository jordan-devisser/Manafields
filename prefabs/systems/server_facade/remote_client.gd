extends Node
class_name Remote_Client

var server : Local_Server = null

# For sending NewStateEvents to
@onready var peer = NetworkSettings.connected_peer.matcha_peer

func _init(local_server : Local_Server):
	self.server = local_server
	
	# Listen for ActionEvents coming over the wire from Player 2
	NetworkSettings.setup_remote_client_listeners(self)

# SERIALISING

func publish_state(state : Match_State):
	# SERIALISE MATCH_STATE DATA TO BE SENT OVER THE WIRE
	# Do not flip Vectors! That occurs only on the P2 side
	pass

# DESERIALISING (PLAYER INDEX IS ALWAYS 1, THESE HANDLERS ARE FOR INCOMING P2 ACTIONS)

func _on_end_turn_action_event(_peer : MatchaPeer):
	server.submit_action_end_turn(1)

func _on_notify_roll_action_event(_peer : MatchaPeer):
	server.notify_roll_completed(1)

func _on_deployment_action_event(submitted_deployments : Dictionary, _peer : MatchaPeer):
	# Deserialise submitted deployments from schema
	assert(false, "Needs implementing!")

func _on_move_action_event(instance_id : String, coords : Dictionary, _peer : MatchaPeer):
	# Deserialise Vector2 coords
	assert(false, "Needs implementing!")

func _on_march_action_event(submittable_moves : Dictionary, _peer : MatchaPeer):
	# Deserialise submittable moves from schema
	assert(false, "Needs implementing!")

func _on_fight_action_event(attacker_instance_id : String, target_instance_id : String, _peer : MatchaPeer):
	server.submit_action_fight(attacker_instance_id, 1, target_instance_id)

func _on_shoot_action_event(attacker_instance_id : String, target_instance_id : String, _peer : MatchaPeer):
	server.submit_action_shoot(attacker_instance_id, 1, target_instance_id)

func _on_cleric_action_event(hero_instance_id : String, target_instance_id : String, _peer : MatchaPeer):
	server.submit_action_cleric_ability(hero_instance_id, 1, target_instance_id)

func _on_wizard_action_event(hero_instance_id : String, _peer : MatchaPeer):
	server.submit_action_wizard_ability(hero_instance_id, 1)

func _on_warmaster_action_event(hero_instance_id : String, target_instance_id : String, _peer : MatchaPeer):
	server.submit_action_warmaster_ability(hero_instance_id, target_instance_id, 1)

func _on_drummer_action_event(hero_instance_id : String, submittable_moves : Dictionary, _peer : MatchaPeer):
	# Deserialise submittable_moves from schema
	assert(false, "Needs implementing!")

func _on_humans_action_event(_peer : MatchaPeer):
	server.submit_action_humans_ability(1)

func _on_orcs_action_event(_peer : MatchaPeer):
	server.submit_action_orcs_ability(1)

func _on_undead_action_event(_peer : MatchaPeer):
	server.submit_action_undead_ability(1)

func _on_elves_action_event(submittable_moves : Dictionary, _peer : MatchaPeer):
	# Deserialise submittable moves from schema
	assert(false, "Needs implementing!")

func _on_poll_state_action_event(local_tick_num : int, _peer : MatchaPeer):
	server.poll_new_state(local_tick_num)



