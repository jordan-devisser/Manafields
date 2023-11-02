extends Order
class_name Ability_Order

var STANDARD_OUTPUT : String

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String):
	super(player_index, cost, receiving_unit_instance_id, receiving_unit_name)
	self.STANDARD_OUTPUT = self.receiving_unit_name + " received an Ability Order (Cost: " + str(self.cost) + ").\n"

func summarise() -> String:
	assert(false, "ERROR - Attempted to call summarise on base class Ability_Order. Use override on child class instead.")
	return ""
