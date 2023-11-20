extends Node
class_name Turn

var player_index : int
var orders : Array
var turn_complete : bool
var turn_score : int

var player_general_died_this_turn : Array = [false, false]

func _init(player_index : int):
	self.player_index = player_index

func summarise():
	var output := ""
	
	for order in self.orders:
		output += order.summarise() + "\n"
	
	if self.turn_complete:
		output += "Score this turn: " + str(self.turn_score)

	return output
