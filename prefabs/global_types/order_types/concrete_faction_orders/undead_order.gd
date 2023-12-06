extends Faction_Order
class_name Undead_Order

func _init(player_index : int, cost : int, num_targets : int):
	super(player_index, cost)

func summarise() -> String:
	return "Issued the Undead Faction Order!"