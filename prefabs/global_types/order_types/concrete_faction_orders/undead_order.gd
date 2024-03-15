extends Faction_Order
class_name Undead_Order

var num_zombies : int
var num_damage : int

func _init(player_index : int, cost : int, num_zombies : int, num_damage : int):
	super(player_index, cost)

	self.num_zombies = num_zombies
	self.num_damage = num_damage

func summarise() -> String:
	return "Undead Order: " + str(num_zombies) + " Zombies blew up, dealing " + str(num_damage) + " total Damage!"
