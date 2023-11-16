extends Faction_Order
class_name Elves_Order

var target_names : Array

func _init(player_index : int, cost : int, target_names : Array):
	super(player_index, cost)
	self.target_names = target_names

func summarise() -> String:
	return "Issued the Elves Faction Order, teleporting: " + str(target_names)
