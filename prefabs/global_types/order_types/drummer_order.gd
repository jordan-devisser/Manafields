extends Ability_Order
class_name Drummer_Order

var target_unit_1_instance_id : String
var target_unit_1_name : String
var target_unit_1_start_xy : Vector2
var target_unit_1_end_xy : Vector2

var target_unit_2_instance_id : String
var target_unit_2_name : String
var target_unit_2_start_xy : Vector2
var target_unit_2_end_xy : Vector2

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String,
			target_unit_1_instance_id : String, target_unit_1_name : String, target_unit_1_start_xy : Vector2, target_unit_1_end_xy : Vector2,
			target_unit_2_instance_id : String, target_unit_2_name : String, target_unit_2_start_xy : Vector2, target_unit_2_end_xy : Vector2):
	super(player_index, cost, receiving_unit_instance_id, receiving_unit_name)
	self.target_unit_1_instance_id = target_unit_1_instance_id
	self.target_unit_1_name = target_unit_1_name
	self.target_unit_1_start_xy = target_unit_1_start_xy
	self.target_unit_1_end_xy = target_unit_1_end_xy
	
	self.target_unit_2_instance_id = target_unit_2_instance_id
	self.target_unit_2_name = target_unit_2_name
	self.target_unit_2_start_xy = target_unit_2_start_xy
	self.target_unit_2_end_xy = target_unit_2_end_xy

func summarise() -> String:
	var output = "" 
	output += self.STANDARD_OUTPUT
	output += (self.target_unit_1_name as String) + " and " + (self.target_unit_2_name as String) + " marched 2 squares."
	return output
