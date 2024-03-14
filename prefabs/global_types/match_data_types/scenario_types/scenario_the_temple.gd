extends Scenario_Forest_Biome
class_name Scenario_The_Temple

var PLAYER_0_DEPLOYMENT_RECTS : Array = [[Vector2(0,16), Vector2(22,18)], [Vector2(0,13), Vector2(2,15)]] # Array of Array[Vector2, Vector2]
var PLAYER_1_DEPLOYMENT_RECTS : Array = [[Vector2(0,0), Vector2(22,2)], [Vector2(20,3), Vector2(22,5)]] # Array of Array[Vector2, Vector2]

var OBJECTIVE_CENTRE_SQUARES : Array = [Vector2(3,7), Vector2(8,9), Vector2(14,9), Vector2(19,11)]

var BLOCKING_TERRAIN_RECTS : Array = [
	[Vector2(2,2), Vector2(6,3)],
	[Vector2(5,4), Vector2(6,4)],
	[Vector2(10,5), Vector2(13,6)],
	[Vector2(10,7), Vector2(11,8)],
	[Vector2(11,10), Vector2(12,11)],
	[Vector2(9,12), Vector2(12,13)],
	[Vector2(16,14), Vector2(17,14)],
	[Vector2(16,15), Vector2(20,16)]
]
var OPEN_TERRAIN_RECTS : Array = [
	[Vector2(4,12), Vector2(6,13)],
	[Vector2(16,5), Vector2(18,6)]
]

var GRID_WIDTH : int = 23
var GRID_HEIGHT : int = 19

var PORTALS = [Vector2(0,7), Vector2(22,11)]

func _init():
	super(PLAYER_0_DEPLOYMENT_RECTS, PLAYER_1_DEPLOYMENT_RECTS, OBJECTIVE_CENTRE_SQUARES, BLOCKING_TERRAIN_RECTS, OPEN_TERRAIN_RECTS, GRID_WIDTH, GRID_HEIGHT, PORTALS)
