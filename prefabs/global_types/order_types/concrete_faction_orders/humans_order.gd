extends Faction_Order
class_name Humans_Order

var num_targets : int
var damage_each : int

func _init(player_index : int, cost : int, num_targets : int, damage_each : int):
	super(player_index, cost)
	self.num_targets = num_targets
	self.damage_each = damage_each

func summarise() -> String:
	return "Issued the Humans Faction Order, dealing " + str(damage_each) + " Damage to " + str(num_targets) + " units on objectives!"
	
