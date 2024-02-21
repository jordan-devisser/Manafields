extends Faction_Order
class_name Elves_Order

var target_instance_ids : Array
var target_names : Array

func _init(player_index : int, cost : int, target_instance_ids : Array, target_names : Array):
	super(player_index, cost)
	self.target_names = target_names

func summarise() -> String:
	var output = "Elves Order: Teleported "
	
	var i = 0
	for target in target_names:
		if target_names.size() == 1:
			output += target.to_pascal_case() + " "
		elif i == target_names.size() - 1:
			output += " and " + target.to_pascal_case() + " "
		else:
			output += target.to_pascal_case() + ", "
		
		i += 1
	
	output += "onto objective squares!"
	
	return output
