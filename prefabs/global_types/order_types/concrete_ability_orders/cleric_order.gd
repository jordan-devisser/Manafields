extends Ability_Order
class_name Cleric_Order

var num_targets : int

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String,
			num_targets : int):
	super(player_index, cost, receiving_unit_instance_id, receiving_unit_name)
	self.num_targets = num_targets

func summarise() -> String:
	return receiving_unit_name + " healed " + str(num_targets) + " allies with an Ability Order!"
