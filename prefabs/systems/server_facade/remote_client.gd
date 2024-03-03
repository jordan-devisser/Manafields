extends Node
class_name Remote_Client

var server : Local_Server = null

# For sending NewStateEvents to
var peer = NetworkSettings.connected_peer.matcha_peer

func _init(local_server : Local_Server):
	self.server = local_server

	# Listen for ActionEvents coming over the wire from Player 2
	peer.on_event("EndTurnActionEvent", self._on_end_turn_action_event.bind(peer))
	peer.on_event("NotifyRollActionEvent", self._on_notify_roll_action_event.bind(peer))
	
	peer.on_event("DeploymentActionEvent", self._on_deployment_action_event.bind(peer))
	
	peer.on_event("MoveActionEvent", self._on_move_action_event.bind(peer))
	peer.on_event("MarchActionEvent", self._on_march_action_event.bind(peer))
	peer.on_event("FightActionEvent", self._on_fight_action_event.bind(peer))
	peer.on_event("ShootActionEvent", self._on_shoot_action_event.bind(peer))
	
	peer.on_event("ClericActionEvent", self._on_cleric_action_event.bind(peer))
	peer.on_event("WizardActionEvent", self._on_wizard_action_event.bind(peer))
	peer.on_event("WarmasterActionEvent", self._on_warmaster_action_event.bind(peer))
	peer.on_event("DrummerActionEvent", self._on_drummer_action_event.bind(peer))
	
	peer.on_event("HumansActionEvent", self._on_humans_action_event.bind(peer))
	peer.on_event("OrcsActionEvent", self._on_orcs_action_event.bind(peer))
	peer.on_event("UndeadActionEvent", self._on_undead_action_event.bind(peer))
	peer.on_event("ElvesActionEvent", self._on_elves_action_event.bind(peer))
	
	peer.on_event("PollStateActionEvent", self._on_poll_state_action_event.bind(peer))
	peer.on_event("ClickEvent", self._on_click_event.bind(peer))
	peer.on_event("ActivityEvent", self._on_activity_event.bind(peer))
	peer.on_event("GhostEvent", self._on_ghost_event.bind(peer))
	peer.on_event("CancelGhostEvent", self._on_cancel_ghost_event.bind(peer))

# SERIALISING (NEVER FLIP - FLIPPING ONLY OCCURS ON REMOTE_SERVER)

func publish_state(state : Match_State):
	# NOTE: DO NOT FLIP ON REMOTE_CLIENT, EVER
	var match_state_dict : Dictionary = Match_State_Serialiser.match_state_to_dict(state, false)
	peer.send_event("NewStateEvent", [match_state_dict])

	print("SERVER: Sent new state to client! Tick num was: " + str(state.tick_num))

func publish_click_event(grid_xy : Vector2):
	peer.send_event("ClickEvent", [Match_State_Serialiser.vector_to_dict(grid_xy, false)])

func publish_activity_event(context_name : String):
	peer.send_event("ActivityEvent", [context_name])

func publish_ghost_event(instance_id : String, new_pos : Vector2):
	peer.send_event("GhostEvent", [instance_id, Match_State_Serialiser.vector_to_dict(new_pos, false)])

func publish_cancel_ghost_event():
	print("(Remote_Client) - Server sent CancelGhostEvent")
	peer.send_event("CancelGhostEvent")

# DESERIALISING (NEVER FLIP - FLIPPING ONLY OCCURS ON REMOTE_SERVER)
# (PLAYER INDEX IS ALWAYS 1, THESE HANDLERS ARE FOR INCOMING P2 ACTIONS)

func _on_end_turn_action_event(_peer : MatchaPeer):
	server.submit_action_end_turn(1)

func _on_notify_roll_action_event(_peer : MatchaPeer):
	server.notify_roll_completed(1)

func _on_deployment_action_event(submitted_deployments : Array, _peer : MatchaPeer):
	var deployments = []
	for submitted_deployment in submitted_deployments:
		var deployment = {}
		deployment["unit"] = submitted_deployment.unit as String
		deployment["new_pos"] = Match_State_Serialiser.vector_from_dict(submitted_deployment.new_pos, false) as Vector2
		
		deployments.append(deployment)
	
	server.submit_action_deployment(1, deployments)

func _on_move_action_event(instance_id : String, coords : Dictionary, _peer : MatchaPeer):
	var unpacked_coords : Vector2 = Match_State_Serialiser.vector_from_dict(coords, false)
	
	server.submit_action_move_unit(instance_id, 1, unpacked_coords)

func _on_march_action_event(submittable_moves : Array, _peer : MatchaPeer):
	var moves = []
	for submitted_move in submittable_moves:
		var move = {}
		move["unit"] = submitted_move.unit as String
		move["new_pos"] = Match_State_Serialiser.vector_from_dict(submitted_move.new_pos, false) as Vector2
		
		moves.append(move)
	
	server.submit_action_march(moves, 1)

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

func _on_drummer_action_event(hero_instance_id : String, submittable_moves : Array, _peer : MatchaPeer):
	var moves = []
	for submitted_move in submittable_moves:
		var move = {}
		move["unit"] = submitted_move.unit as String
		move["new_pos"] = Match_State_Serialiser.vector_from_dict(submitted_move.new_pos, false) as Vector2
		
		moves.append(move)
	
	server.submit_action_drummer_ability(hero_instance_id, 1, moves)

func _on_humans_action_event(_peer : MatchaPeer):
	server.submit_action_humans_ability(1)

func _on_orcs_action_event(_peer : MatchaPeer):
	server.submit_action_orcs_ability(1)

func _on_undead_action_event(_peer : MatchaPeer):
	server.submit_action_undead_ability(1)

func _on_elves_action_event(submittable_moves : Array, _peer : MatchaPeer):
	var moves = []
	for submitted_move in submittable_moves:
		var move = {}
		move["unit"] = submitted_move.unit as String
		move["new_pos"] = Match_State_Serialiser.vector_from_dict(submitted_move.new_pos, false) as Vector2
		
		moves.append(move)
	
	server.submit_action_elves_ability(1, moves)

func _on_poll_state_action_event(local_tick_num : int, _peer : MatchaPeer):
	server.poll_new_state(local_tick_num)

func _on_click_event(pos : Dictionary, _peer : MatchaPeer):
	var grid_xy = Match_State_Serialiser.vector_from_dict(pos, false)
	server.new_click_event(grid_xy)

func _on_activity_event(context_name : String, _peer : MatchaPeer):
	server.new_activity_event(context_name)

func _on_ghost_event(instance_id : String, new_pos : Dictionary, _peer : MatchaPeer):
	var vector = Match_State_Serialiser.vector_from_dict(new_pos, false)
	server.new_ghost_event(instance_id, vector)

func _on_cancel_ghost_event(_peer : MatchaPeer):
	print("(Remote Client) Server received a cancel ghost event!")
	server.new_cancel_ghost_event()


