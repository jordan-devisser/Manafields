extends Order
class_name Combat_Order

var target_unit_instance_id : String
var target_unit_name : String
var target_unit_killed : bool
var num_hits : int
var num_breaks : int
var total_damage : int

var INTERNAL_ORDER_STRING = ""

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String,
			target_unit_instance_id : String, target_unit_name : String, target_unit_killed : bool, num_hits : int,
			num_breaks : int, total_damage : int):
	super(player_index, cost, receiving_unit_instance_id, receiving_unit_name)
	self.target_unit_instance_id = target_unit_instance_id
	self.target_unit_name = target_unit_name
	self.target_unit_killed = target_unit_killed
	self.num_hits = num_hits
	self.num_breaks = num_breaks
	self.total_damage = total_damage

func summarise() -> String:
	var output = ""
	output += self.receiving_unit_name + " received a " + self.INTERNAL_ORDER_STRING + " (Cost: " + str(self.cost) + ")\n"
	output += "Dealt " + str(self.total_damage) + " damage to " + self.target_unit_name
	
	if self.target_unit_killed:
		output += ", killing them."
	else:
		output += "."
	
	return output


