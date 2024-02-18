extends Game_Server
class_name Remote_Server

# For sending ActionEvents to
@onready var peer = NetworkSettings.connected_peer.matcha_peer

func _init(server_facade : Server_Facade):
	super(server_facade)
	
	# Listen for NewStateEvents coming over the wire from Player 1
	NetworkSettings.setup_remote_server_listeners(self)

# DESERIALISING

func _on_new_state_event(state : Dictionary, _peer : MatchaPeer):
	# TODO: Deserialise Match State, flip all Vectors, then deliver to Server_Facade
	#var match_state : Match_State = ???
	#server_facade.new_state_ready(match_state)
	assert(false, "Needs implementing!")
	pass

# SERIALISING

func submit_action_deployment(player_index : int, submitted_deployments : Array): # Array of Dicts, schema { 'unit': String (instance_id), 'new_pos': Vector2 }
	assert(false, "Needs implementation!")
	# Rebuild submitted deployments, with flipped Vectors as dicts
	# Send to peer as DeploymentActionEvent

func submit_action_move_unit(submitted_unit_instance_id : String, player : int, coords : Vector2):
	assert(false, "Needs implementation!")

func submit_action_fight(submitted_attacker_instance_id : String, player : int, submitted_target_instance_id : String):
	peer.send_event("FightActionEvent", [submitted_attacker_instance_id, submitted_target_instance_id])

func submit_action_shoot(submitted_attacker_instance_id : String, player : int, submitted_target_instance_id : String):
	peer.send_event("ShootActionEvent", [submitted_attacker_instance_id, submitted_target_instance_id])

func submit_action_end_turn(player_index : int):
	peer.send_event("EndTurnActionEvent")

func submit_action_march(submittable_moves : Array, player_index : int): # Array of Dicts, schema: { 'unit': String (instance_id), 'new_pos': Vector2 }
	assert(false, "Needs implementation!")

func submit_action_cleric_ability(submitted_unit_instance_id : String, player_index : int, submitted_target_instance_id : String):
	peer.send_event("ClericActionEvent", [submitted_unit_instance_id, submitted_target_instance_id])

func submit_action_wizard_ability(submitted_unit_instance_id : String, player_index : int):
	peer.send_event("WizardActionEvent", [submitted_unit_instance_id])

func submit_action_warmaster_ability(submitted_unit_instance_id : String, submitted_target_instance_id : String, player_index : int):
	peer.send_event("WarmasterActionEvent", [submitted_unit_instance_id, submitted_target_instance_id])

func submit_action_drummer_ability(submitted_unit_instance_id : String, player_index : int, submittable_moves : Array): # Array of Dicts, schema: { 'unit': String (instance_id), 'new_pos': Vector2 }
	assert(false, "Needs implementation!")

func submit_action_humans_ability(player_index : int):
	peer.send_event("HumansActionEvent")

func submit_action_orcs_ability(player_index : int):
	peer.send_event("OrcsActionEvent")

func submit_action_undead_ability(player_index : int):
	peer.send_event("UndeadActionEvent")

func submit_action_elves_ability(player_index : int, submittable_moves : Array): # schema { 'unit': String (instance_id), 'new_pos': Vector2 }
	assert(false, "Needs implementation!")

func notify_roll_completed(player : int):
	peer.send_event("NotifyRollActionEvent")

func poll_new_state(local_tick_num : int):
	peer.send_event("PollStateActionEvent", [local_tick_num])
