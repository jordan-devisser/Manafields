extends Faction_Order
class_name Orcs_Order

func _init(player_index : int, cost : int):
	super(player_index, cost)

func summarise() -> String:
	return "Issued the Orcs Faction Order!"