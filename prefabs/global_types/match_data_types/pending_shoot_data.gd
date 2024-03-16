extends Pending_Combat_Data
class_name Pending_Shoot_Data

func _init(attacking_player_id : int, attacker_instance_id : String, target_instance_id : String,
buff_to_hit : bool, buff_to_break : bool, buff_to_armour : bool,
to_hit_target : int, to_break_target : int, damage_per_dice : int, to_hit_results : Array, to_break_results : Array,
total_damage : int, num_auto_6_to_hit : int, num_auto_6_to_break : int):
	super(attacking_player_id, attacker_instance_id, target_instance_id, buff_to_hit, buff_to_break, buff_to_armour,
	to_hit_target, to_break_target, damage_per_dice, to_hit_results, to_break_results, total_damage, num_auto_6_to_hit, num_auto_6_to_break)
