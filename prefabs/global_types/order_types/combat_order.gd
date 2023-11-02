extends Order
class_name Combat_Order

var target_unit : String
var target_killed : bool
var num_hits : int
var num_breaks : int
var total_damage : int

func _init(player_index : int, cost : int, receiving_unit : String,
			target_unit : String, target_killed : bool, num_hits : int,
			num_breaks : int, total_damage : int):
	super(player_index, cost, receiving_unit)
	self.target_unit = target_unit
	self.target_killed = target_killed
	self.num_hits = num_hits
	self.num_breaks = num_breaks
	self.total_damage = total_damage


