extends Order_Type
class_name Combat_Order

var attacker_instance_id : String
var attacker_name : String
var target_instance_id : String
var target_name : String
var num_hits : int
var num_breaks : int
var total_damage : int
var target_killed : bool

func _init(player_index : int, cost : int, attacker_instance_id : String, attacker_name : String,
			target_instance_id : String, target_name : String,
			num_hits : int, num_breaks : int, total_damage : int, target_killed : bool):
	super(player_index, cost)
	self.attacker_instance_id = attacker_instance_id
	self.attacker_name = attacker_name
	self.target_instance_id = target_instance_id
	self.target_name = target_name
	self.num_hits = num_hits
	self.num_breaks = num_breaks
	self.total_damage = total_damage
	self.target_killed = target_killed

func summarise() -> String:
	assert(false, "ERROR - Attempted to call summarise() on Combat_Order abstract class, call on concrete class instead.")
	return ""

