extends Scenario_Hell_Biome
class_name Scenario_The_Ritual_Grounds

var PLAYER_0_DEPLOYMENT_RECTS : Array = [[Vector2(0,16), Vector2(22,18)]] # Array of Array[Vector2, Vector2]
var PLAYER_1_DEPLOYMENT_RECTS : Array = [[Vector2(0,0), Vector2(22,2)]] # Array of Array[Vector2, Vector2]

var OBJECTIVE_CENTRE_SQUARES : Array = [Vector2(6,7), Vector2(11,9), Vector2(16,11)]

var BLOCKING_TERRAIN_RECTS : Array = [
	[Vector2(4,2), Vector2(7,4)],
	[Vector2(3,8), Vector2(4,11)],
	[Vector2(18,7), Vector2(19,10)],
	[Vector2(15,14), Vector2(18,16)]
]
var OPEN_TERRAIN_RECTS : Array = [
	[Vector2(8,13), Vector2(11,14)],
	[Vector2(11,4), Vector2(14,5)]
]

var GRID_WIDTH : int = 23
var GRID_HEIGHT : int = 19

var METEORS : Array = [
	[Vector2(5,13), Vector2(17,5)],
	[Vector2(9,9), Vector2(14,9)],
	[Vector2(9,5), Vector2(13,13)],
	[Vector2(8,11), Vector2(14,7)],
	[Vector2(7,8), Vector2(15,10)],
	[Vector2(9,12), Vector2(13,6)],
	[Vector2(7,11), Vector2(15,7)],
	[Vector2(9,8), Vector2(13,10)],
	[Vector2(3,14), Vector2(19,4)],
	[Vector2(6,7), Vector2(16,11)]
]

func _init():
	super(PLAYER_0_DEPLOYMENT_RECTS, PLAYER_1_DEPLOYMENT_RECTS, OBJECTIVE_CENTRE_SQUARES, BLOCKING_TERRAIN_RECTS, OPEN_TERRAIN_RECTS, GRID_WIDTH, GRID_HEIGHT, METEORS)
