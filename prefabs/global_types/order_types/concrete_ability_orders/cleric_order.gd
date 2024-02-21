extends Ability_Order
class_name Cleric_Order

var target_instance_id : String
var target_name : String
var num_healed : int

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String,
			target_instance_id : String, target_name : String, num_healed : int):
	super(player_index, cost, receiving_unit_instance_id, receiving_unit_name)
	self.target_instance_id = target_instance_id
	self.target_name = target_name
	self.num_healed = num_healed

func summarise() -> String:
	return receiving_unit_name.to_pascal_case() + " healed " + target_name.to_pascal_case() + " for " + str(num_healed) + " HP!"
