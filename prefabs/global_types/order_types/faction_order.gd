extends Multi_Cost_Order
class_name Faction_Order

const MORALE_COST : int = 5

func _init(player_index : int, cost : int):
	super(player_index, cost, MORALE_COST)

func summarise() -> String:
	assert(false, "ERROR - Attempted to call summarise on base class Faction_Order. Use override on child class instead.")
	return ""
