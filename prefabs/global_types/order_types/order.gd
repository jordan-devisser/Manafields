extends Node
class_name Order

var player_index : int = -1
var cost : int = -1
var receiving_unit : String = ""

func _init(player_index : int, cost : int, receiving_unit : String):
	self.player_index = player_index
	self.cost = cost
	self.receiving_unit = receiving_unit
