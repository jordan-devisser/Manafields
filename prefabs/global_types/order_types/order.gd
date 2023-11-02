extends Node
class_name Order

var player_index : int
var cost : int
var receiving_unit_instance_id : String
var receiving_unit_name : String

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String):
	self.player_index = player_index
	self.cost = cost
	self.receiving_unit_instance_id = receiving_unit_instance_id
	self.receiving_unit_name = receiving_unit_name

func summarise() -> String:
	assert(false, "ERROR - Attempted to call summarise() on base Order Class. Method should be overridden on child class.")
	return ""
