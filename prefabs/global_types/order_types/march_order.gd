extends Order
class_name March_Order

var num_targets : int

func _init(player_index : int, cost : int, num_units : int):
	super(player_index, cost)
	self.num_targets = num_targets

func summarise() -> String:
	return "The March Order was issued to " + str(num_targets) + " units!"
