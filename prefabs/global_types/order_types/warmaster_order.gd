extends Ability_Order
class_name Warmaster_Order

var target_unit_instance_id : String
var target_unit_name : String
var start_xy : Vector2
var end_xy : Vector2

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String,
			target_unit_instance_id : String, target_unit_name : String, start_xy : Vector2, end_xy : Vector2):
	super(player_index, cost, receiving_unit_instance_id, receiving_unit_name)
	self.target_unit_instance_id = target_unit_instance_id
	self.target_unit_name = target_unit_name
	self.start_xy = start_xy
	self.end_xy = end_xy

func summarise() -> String:
	var output = "" 
	output += self.STANDARD_OUTPUT
	output += "Pulled " + (self.target_unit_name as String) + " towards them."
	return output
