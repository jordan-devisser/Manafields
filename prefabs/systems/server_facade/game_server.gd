extends Node2D
class_name Game_Server
# ABSTRACT CLASS - Children: Local_Server, Remote_Server

var server_facade : Server_Facade

func _init(server_facade : Server_Facade):
	self.server_facade = server_facade

func perform_match_setup(p1_army_list : Dictionary, p2_army_list : Dictionary):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_deployment(player_index : int, submitted_deployments : Array):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_move_unit(submitted_unit_instance_id : String, player : int, coords : Vector2):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_fight(submitted_attacker_instance_id : String, player : int, submitted_target_instance_id : String):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_shoot(submitted_attacker_instance_id : String, player : int, submitted_target_instance_id : String):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_end_turn(player_index : int):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_march(submitted_unit_instance_id : String, player_index : int, coords : Vector2): # Array of Dicts, schema: { 'unit': String (instance_id), 'new_pos': Vector2 }
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_cleric_ability(submitted_unit_instance_id : String, player_index : int, submitted_target_instance_id : String):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_wizard_ability(submitted_unit_instance_id : String, player_index : int):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_warmaster_ability(submitted_unit_instance_id : String, submitted_target_instance_id : String, player_index : int):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_drummer_ability(submitted_unit_instance_id : String, player_index : int, submittable_moves : Array): # Array of Dicts, schema: { 'unit': String (instance_id), 'new_pos': Vector2 }
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_humans_ability(player_index : int):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_orcs_ability(player_index : int):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_undead_ability(player_index : int):
	assert(false, "Called unimplemented method on abstract parent class!")

func submit_action_elves_ability(player_index : int, submittable_moves : Array): # schema { 'unit': String (instance_id), 'new_pos': Vector2 }
	assert(false, "Called unimplemented method on abstract parent class!")

func notify_roll_completed(player : int):
	assert(false, "Called unimplemented method on abstract parent class!")
