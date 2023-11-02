extends Order
class_name Move_Order

var start_xy : Vector2
var end_xy : Vector2

func _init(player_index : int, cost : int, receiving_unit : String, start_xy : Vector2, end_xy : Vector2):
	super(player_index, cost, receiving_unit)
	self.start_xy = start_xy
	self.end_xy = end_xy

