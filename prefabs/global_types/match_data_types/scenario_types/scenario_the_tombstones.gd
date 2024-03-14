extends Scenario_Ice_Biome
class_name Scenario_The_Tombstones

var PLAYER_0_DEPLOYMENT_RECTS : Array = [[Vector2(0,16), Vector2(22,18)]] # Array of Array[Vector2, Vector2]
var PLAYER_1_DEPLOYMENT_RECTS : Array = [[Vector2(0,0), Vector2(22,2)]] # Array of Array[Vector2, Vector2]

var OBJECTIVE_CENTRE_SQUARES : Array = [Vector2(3,8), Vector2(11,9), Vector2(19,10)]

var BLOCKING_TERRAIN_RECTS : Array = [
	[Vector2(6,5), Vector2(7,8)],
	[Vector2(17,1), Vector2(18,3)],
	[Vector2(4,15), Vector2(5,17)],
	[Vector2(8,12), Vector2(10,14)],
	[Vector2(12,4), Vector2(14,6)],
	[Vector2(15,10), Vector2(16,13)]
]
var OPEN_TERRAIN_RECTS : Array = [
	[Vector2(1,3), Vector2(3,4)],
	[Vector2(19,14), Vector2(21,15)]
]

var GRID_WIDTH : int = 23
var GRID_HEIGHT : int = 19

func _init():
	super(PLAYER_0_DEPLOYMENT_RECTS, PLAYER_1_DEPLOYMENT_RECTS, OBJECTIVE_CENTRE_SQUARES, BLOCKING_TERRAIN_RECTS, OPEN_TERRAIN_RECTS, GRID_WIDTH, GRID_HEIGHT)
