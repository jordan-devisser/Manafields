extends Ability_Order
class_name Cleric_Order

var targets : Array # List of Dicts, schema: { target_unit_instance_id, target_unit_name, hp_healed }

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String,
			targets : Array):
	super(player_index, cost, receiving_unit_instance_id, receiving_unit_name)
	self.targets = targets

func summarise() -> String:
	var output = "" 
	output += self.STANDARD_OUTPUT
	
	output += "Healed "
	
	var i = 0 # iterator for sentence construction (comma list with 'and')
	var bounds = self.targets.size()
	for target in self.targets:
		var _target := target as Dictionary
		output += (_target.target_unit_name as String)
		if i < bounds - 1:
			output += ", "
		i += 1
	output += " for 3 HP."
	
	return output
