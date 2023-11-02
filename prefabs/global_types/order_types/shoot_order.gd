extends Combat_Order
class_name Shoot_Order

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String,
			target_unit_instance_id : String, target_unit_name : String, target_unit_killed : bool, num_hits : int,
			num_breaks : int, total_damage : int):
	super(player_index, cost, receiving_unit_instance_id, receiving_unit_name, target_unit_instance_id, target_unit_name, target_unit_killed, num_hits, num_breaks, total_damage)
	self.INTERNAL_ORDER_STRING = "Shoot Order"
