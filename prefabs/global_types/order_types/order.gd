extends Node
class_name Order_Type

var player_index : int
var cost : int

func _init(player_index : int, cost : int):
	self.player_index = player_index
	self.cost = cost

func summarise() -> String:
	assert(false, "ERROR - Attempted to call summarise() on base Order Class. Method should be overridden on child class.")
	return ""
