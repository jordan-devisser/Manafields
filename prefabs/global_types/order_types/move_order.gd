extends Order
class_name Move_Order

var receiving_unit_instance_id : String
var receiving_unit_name : String

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String):
	super(player_index, cost)
	self.receiving_unit_name = receiving_unit_name
	self.receiving_unit_instance_id = receiving_unit_instance_id

func summarise() -> String:
	return self.receiving_unit_name + " received a Move Order (Cost: " + str(self.cost) + ")"
