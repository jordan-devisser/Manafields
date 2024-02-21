extends Combat_Order
class_name Fight_Order

func _init(player_index : int, cost : int, attacker_instance_id : String, attacker_name : String,
			target_instance_id : String, target_name : String, num_hits : int, num_breaks : int,
			total_damage : int, target_killed : bool):
	super(player_index, cost, attacker_instance_id, attacker_name, target_instance_id, target_name,
	num_hits, num_breaks, total_damage, target_killed)

func summarise() -> String:
	if target_killed:
		return attacker_name.to_pascal_case() + " killed " + target_name.to_pascal_case() + "! (Damage: " + str(total_damage) + ")"
	else:
		return attacker_name.to_pascal_case() + " attacked " + target_name.to_pascal_case() + "! (Damage: " + str(total_damage) + ")"
