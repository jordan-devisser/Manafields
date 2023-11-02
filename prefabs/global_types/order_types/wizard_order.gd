extends Ability_Order
class_name Wizard_Order

var targets : Array # List of Dicts, schema: { target_unit_instance_id, target_unit_name, start_xy, end_xy }

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String,
			targets : Array):
	super(player_index, cost, receiving_unit_instance_id, receiving_unit_name)
	self.targets = targets

func summarise() -> String:
	var output = "" 
	output += self.STANDARD_OUTPUT
	output += "Pushed "
	
	var i = 0 # iterator for sentence construction (comma list with full stop)
	var bounds = self.targets.size()
	for target in self.targets:
		var _target := target as Dictionary
		output += _target.target_unit_name as String
		if i < bounds - 1:
			output += ", "
		else:
			output += "."
		i += 1
	
	return output
