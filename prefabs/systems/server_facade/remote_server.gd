extends Game_Server
class_name Remote_Server

# For sending ActionEvents to
var peer = NetworkSettings.connected_peer.matcha_peer

func _init(server_facade : Server_Facade):
	super(server_facade)

	# Listen for NewStateEvents coming over the wire from Player 1
	peer.on_event("NewStateEvent", self._on_new_state_event.bind(peer))
	peer.on_event("ClickEvent", self._on_click_event.bind(peer))
	peer.on_event("ActivityEvent", self._on_activity_event.bind(peer))
	peer.on_event("GhostEvent", self._on_ghost_event.bind(peer))
	peer.on_event("CancelGhostEvent", self._on_cancel_ghost_event.bind(peer))
	
	# Signal to the server that the client has loaded into the game
	peer.send_event("game_ready")

# DESERIALISING (ALWAYS FLIP WHEN RECEIVING STATE)

func _on_new_state_event(state : Dictionary, _peer : MatchaPeer):
	# NOTE: FLIP MATCH STATE
	var match_state : Match_State = Match_State_Serialiser.match_state_from_dict(state, true)
	server_facade.new_state_ready(match_state)

func _on_click_event(pos : Dictionary, _peer : MatchaPeer):
	var grid_xy = Match_State_Serialiser.vector_from_dict(pos, true)
	server_facade.new_click_event(grid_xy)

func _on_activity_event(context_name : String, _peer : MatchaPeer):
	server_facade.new_activity_event(context_name)

func _on_ghost_event(instance_id : String, new_pos : Dictionary, _peer : MatchaPeer):
	var vector = Match_State_Serialiser.vector_from_dict(new_pos, true)
	server_facade.new_ghost_event(instance_id, vector)

func _on_cancel_ghost_event(_peer : MatchaPeer):
	print("(Remote Server) Client - received cancel ghost event!")
	server_facade.new_cancel_ghost_event()

# SERIALISING (ALWAYS FLIP (BACK TO NORMAL) WHEN SENDING ACTIONS)

func submit_action_deployment(player_index : int, submitted_deployments : Array): # Array of Dicts, schema { 'unit': String (instance_id), 'new_pos': Vector2 }
	var deployments = []
	for submitted_deployment in submitted_deployments:
		var deployment = {}
		deployment["unit"] = submitted_deployment.unit as String
		deployment["new_pos"] = Match_State_Serialiser.vector_to_dict(submitted_deployment.new_pos, true) as Dictionary
		
		deployments.append(deployment)
	
	peer.send_event("DeploymentActionEvent", [deployments])

func submit_action_move_unit(submitted_unit_instance_id : String, player : int, coords : Vector2):
	var coords_dict : Dictionary = Match_State_Serialiser.vector_to_dict(coords, true)
	
	peer.send_event("MoveActionEvent", [submitted_unit_instance_id, coords_dict])

func submit_action_fight(submitted_attacker_instance_id : String, player : int, submitted_target_instance_id : String):
	peer.send_event("FightActionEvent", [submitted_attacker_instance_id, submitted_target_instance_id])

func submit_action_shoot(submitted_attacker_instance_id : String, player : int, submitted_target_instance_id : String):
	peer.send_event("ShootActionEvent", [submitted_attacker_instance_id, submitted_target_instance_id])

func submit_action_end_turn(player_index : int):
	peer.send_event("EndTurnActionEvent")

func submit_action_march(submittable_moves : Array, player_index : int): # Array of Dicts, schema: { 'unit': String (instance_id), 'new_pos': Vector2 }
	var moves = []
	for submittable_move in submittable_moves:
		var move = {}
		move["unit"] = submittable_move.unit as String
		move["new_pos"] = Match_State_Serialiser.vector_to_dict(submittable_move.new_pos, true) as Dictionary
		
		moves.append(move)
	
	peer.send_event("MarchActionEvent", [moves])

func submit_action_cleric_ability(submitted_unit_instance_id : String, player_index : int, submitted_target_instance_id : String):
	peer.send_event("ClericActionEvent", [submitted_unit_instance_id, submitted_target_instance_id])

func submit_action_wizard_ability(submitted_unit_instance_id : String, player_index : int):
	peer.send_event("WizardActionEvent", [submitted_unit_instance_id])

func submit_action_warmaster_ability(submitted_unit_instance_id : String, submitted_target_instance_id : String, player_index : int):
	peer.send_event("WarmasterActionEvent", [submitted_unit_instance_id, submitted_target_instance_id])

func submit_action_drummer_ability(submitted_unit_instance_id : String, player_index : int, submittable_moves : Array): # Array of Dicts, schema: { 'unit': String (instance_id), 'new_pos': Vector2 }
	var moves = []
	for submittable_move in submittable_moves:
		var move = {}
		move["unit"] = submittable_move.unit as String
		move["new_pos"] = Match_State_Serialiser.vector_to_dict(submittable_move.new_pos, true) as Dictionary
		
		moves.append(move)
	
	peer.send_event("DrummerActionEvent", [submitted_unit_instance_id, moves])

func submit_action_humans_ability(player_index : int):
	peer.send_event("HumansActionEvent")

func submit_action_orcs_ability(player_index : int):
	peer.send_event("OrcsActionEvent")

func submit_action_undead_ability(player_index : int):
	peer.send_event("UndeadActionEvent")

func submit_action_elves_ability(player_index : int, submittable_moves : Array): # schema { 'unit': String (instance_id), 'new_pos': Vector2 }
	var moves = []
	for submittable_move in submittable_moves:
		var move = {}
		move["unit"] = submittable_move.unit as String
		move["new_pos"] = Match_State_Serialiser.vector_to_dict(submittable_move.new_pos, true) as Dictionary
		
		moves.append(move)
	
	peer.send_event("ElvesActionEvent", [moves])

func notify_roll_completed(player : int):
	peer.send_event("NotifyRollActionEvent")

func poll_new_state(local_tick_num : int):
	peer.send_event("PollStateActionEvent", [local_tick_num])

func submit_click_event(grid_xy : Vector2):
	peer.send_event("ClickEvent", [Match_State_Serialiser.vector_to_dict(grid_xy, true)])

func submit_activity_event(context_name : String):
	peer.send_event("ActivityEvent", [context_name])

func submit_ghost_event(instance_id : String, new_pos : Vector2):
	peer.send_event("GhostEvent", [instance_id, Match_State_Serialiser.vector_to_dict(new_pos, true)])

func submit_cancel_ghost_event():
	print("(Remote Server) - Client submitted cancel ghost event!")
	peer.send_event("CancelGhostEvent")
