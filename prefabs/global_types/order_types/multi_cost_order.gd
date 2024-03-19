extends Order_Type
class_name Multi_Cost_Order

var morale_cost : int

func _init(player_index : int, cost : int, morale_cost : int):
	super(player_index, cost)

	self.morale_cost = morale_cost

func summarise() -> String:
	assert(false, "ERROR - Attempted to call summarise on base class Faction_Order. Use override on child class instead.")
	return ""
