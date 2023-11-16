extends Ability_Order
class_name Drummer_Order

var target_names : Array

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String,
			target_names : Array):
	super(player_index, cost, receiving_unit_instance_id, receiving_unit_name)
	self.target_names = target_names

func summarise() -> String:
	var output = receiving_unit_name + " inspired "
	
	var i = 0
	for name in target_names:
		if name is String:
			output += name
			if i == target_names.size() - 2:
				output += " and "
			else:
				output += ", "
	
	output += " to move with an Ability Order."
	return output
