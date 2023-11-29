extends Faction_Order
class_name Undead_Order

var num_targets : int

func _init(player_index : int, cost : int, num_targets : int):
	super(player_index, cost)

    self.num_targets = num_targets

func summarise() -> String:
	return "Issued the Undead Faction Order healed " + str(num_targets) + " units!"