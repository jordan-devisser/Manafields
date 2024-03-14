extends Scenario_Ice_Biome
class_name Scenario_The_Prison

var PLAYER_0_DEPLOYMENT_RECTS : Array = [[Vector2(3,16), Vector2(22,18)], [Vector2(20,9), Vector2(22,15)]] # Array of Array[Vector2, Vector2]
var PLAYER_1_DEPLOYMENT_RECTS : Array = [[Vector2(0,0), Vector2(19,2)], [Vector2(0,3), Vector2(2,9)]] # Array of Array[Vector2, Vector2]

var OBJECTIVE_CENTRE_SQUARES : Array = [Vector2(8,6), Vector2(7,11), Vector2(15,7), Vector2(14,12)]

var BLOCKING_TERRAIN_RECTS : Array = [
	[Vector2(14,2), Vector2(17,4)],
	[Vector2(11,7), Vector2(12,8)],
	[Vector2(10,9), Vector2(12,9)],
	[Vector2(10,10), Vector2(11,11)],
	[Vector2(5,14), Vector2(8,16)]
]
var OPEN_TERRAIN_RECTS : Array = [
	[Vector2(3,9), Vector2(5,10)],
	[Vector2(17,8), Vector2(19,9)]
]

var GRID_WIDTH : int = 23
var GRID_HEIGHT : int = 19

func _init():
	super(PLAYER_0_DEPLOYMENT_RECTS, PLAYER_1_DEPLOYMENT_RECTS, OBJECTIVE_CENTRE_SQUARES, BLOCKING_TERRAIN_RECTS, OPEN_TERRAIN_RECTS, GRID_WIDTH, GRID_HEIGHT)
