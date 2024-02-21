extends Faction_Order
class_name Undead_Order

func _init(player_index : int, cost : int):
	super(player_index, cost)

func summarise() -> String:
	return "Undead Order: 3 Free March Orders this turn!"
