extends Node
class_name Objective

var controlling_player : int = -1
var centre_square : Vector2 = Vector2(0,0)
var all_squares : Array # Array of Vector2

func _init(centre_square : Vector2):
	self.centre_square = centre_square
	self.all_squares = generate_squares()

func generate_squares():
	var x = centre_square.x
	var y = centre_square.y
	
	var north_w = Vector2(x - 1, y - 1)
	var north_1 = Vector2(x, y - 1)
	var north_2 = Vector2(x, y - 2)
	var north_e = Vector2(x + 1, y - 1)
	var east_1 = Vector2(x + 1, y)
	var east_2 = Vector2(x + 2, y)
	var south_e = Vector2(x + 1, y + 1)
	var south_1 = Vector2(x, y + 1)
	var south_2 = Vector2(x, y + 2)
	var south_w = Vector2(x - 1, y + 1)
	var west_1 = Vector2(x - 1, y)
	var west_2 = Vector2(x - 2, y)
	
	return [centre_square, north_w, north_1, north_2, north_e, east_1, east_2, south_e, south_1,
	south_2, south_w, west_1, west_2]

func get_all_squares():
	# Duplicated because Arrays are passed by reference
	return all_squares.duplicate()
