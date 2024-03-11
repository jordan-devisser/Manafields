extends Node2D
class_name Server_Facade

var server : Game_Server = null # Is either a Local_Server instance, or a Remote_Server instance
@onready var client_manager : Client_Manager = get_tree().get_root().get_node("Main").get_node("Client_Manager")

func _ready():
	if MatchSettings.is_hotseat_game:
		server = Local_Server.new(self)
	elif MatchSettings.is_online_game:
		var local_player_index = NetworkSettings.local_player_index
		
		if local_player_index == 0:
			server = Local_Server.new(self)
		elif local_player_index == 1:
			server = Remote_Server.new(self)

func perform_match_setup(p1_army_list : Dictionary, p2_army_list : Dictionary): # Array of Dicts, schema { 'unit': String (instance_id), 'new_pos': Vector2 }
	if server is Local_Server:
		server.perform_match_setup(p1_army_list, p2_army_list)

func resume_match(state : Match_State):
	if server is Local_Server:
		server.resume_match(state)

func submit_action_deployment(player_index : int, submitted_deployments : Array):
	server.submit_action_deployment(player_index, submitted_deployments)

func submit_action_move_unit(submitted_unit_instance_id : String, player : int, coords : Vector2):
	server.submit_action_move_unit(submitted_unit_instance_id, player, coords)

func submit_action_fight(submitted_attacker_instance_id : String, player : int, submitted_target_instance_id : String):
	server.submit_action_fight(submitted_attacker_instance_id, player, submitted_target_instance_id)

func submit_action_shoot(submitted_attacker_instance_id : String, player : int, submitted_target_instance_id : String):
	server.submit_action_shoot(submitted_attacker_instance_id, player, submitted_target_instance_id)

func submit_action_end_turn(player_index : int):
	server.submit_action_end_turn(player_index)

func submit_action_march(submitted_unit_instance_id : String, player_index : int, coords : Vector2): # Array of Dicts, schema: { 'unit': String (instance_id), 'new_pos': Vector2 }
	server.submit_action_march(submitted_unit_instance_id, player_index, coords)

func submit_action_cleric_ability(submitted_unit_instance_id : String, player_index : int, submitted_target_instance_id : String):
	server.submit_action_cleric_ability(submitted_unit_instance_id, player_index, submitted_target_instance_id)

func submit_action_wizard_ability(submitted_unit_instance_id : String, player_index : int):
	server.submit_action_wizard_ability(submitted_unit_instance_id, player_index)

func submit_action_warmaster_ability(submitted_unit_instance_id : String, submitted_target_instance_id : String, player_index : int):
	server.submit_action_warmaster_ability(submitted_unit_instance_id, submitted_target_instance_id, player_index)

func submit_action_drummer_ability(submitted_unit_instance_id : String, player_index : int, submittable_moves : Array): # Array of Dicts, schema: { 'unit': String (instance_id), 'new_pos': Vector2 }
	server.submit_action_drummer_ability(submitted_unit_instance_id, player_index, submittable_moves)

func submit_action_humans_ability(player_index : int):
	server.submit_action_humans_ability(player_index)

func submit_action_orcs_ability(player_index : int):
	server.submit_action_orcs_ability(player_index)

func submit_action_undead_ability(player_index : int):
	server.submit_action_undead_ability(player_index)

func submit_action_elves_ability(player_index : int, submittable_moves : Array): # schema { 'unit': String (instance_id), 'new_pos': Vector2 }
	server.submit_action_elves_ability(player_index, submittable_moves)

func notify_roll_completed(player : int):
	server.notify_roll_completed(player)

func poll_new_state(local_tick_num : int):
	server.poll_new_state(local_tick_num)

func submit_click_event(grid_xy : Vector2):
	server.submit_click_event(grid_xy)

func submit_activity_event(context_name : String):
	server.submit_activity_event(context_name)

func submit_ghost_event(instance_id : String, new_pos : Vector2):
	server.submit_ghost_event(instance_id, new_pos)

func submit_cancel_ghost_event():
	server.submit_cancel_ghost_event()

# Local_Server OR Remote_Server will deliver new state here to be sent to Client_Manager
func new_state_ready(state : Match_State):
	client_manager.new_state_ready(state)

func new_click_event(grid_xy : Vector2):
	client_manager.new_click_event(grid_xy)

func new_activity_event(context_name : String):
	client_manager.new_activity_event(context_name)

func new_ghost_event(instance_id : String, new_pos : Vector2):
	client_manager.new_ghost_event(instance_id, new_pos)

func new_cancel_ghost_event():
	print("new cancel ghost event received by server facade!")
	client_manager.new_cancel_ghost_event()
