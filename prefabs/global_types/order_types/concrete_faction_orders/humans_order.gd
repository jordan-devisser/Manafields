extends Faction_Order
class_name Humans_Order


func _init(player_index : int, cost : int):
	super(player_index, cost)

func summarise() -> String:
	return "Humans Order: All friendly units have +1 Armour until their next turn!"
	
