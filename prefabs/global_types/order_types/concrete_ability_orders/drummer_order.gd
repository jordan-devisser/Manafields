extends Ability_Order
class_name Drummer_Order

var num_healed : int

func _init(player_index : int, cost : int, receiving_unit_instance_id : String, receiving_unit_name : String,
			num_healed : int):
	super(player_index, cost, receiving_unit_instance_id, receiving_unit_name)
	self.num_healed = num_healed

func summarise() -> String:
	if num_healed == 1:
		return receiving_unit_name + " healed " + str(num_healed) + " Troops unit."
	else:
		return receiving_unit_name + " healed " + str(num_healed) + " Troops units."
