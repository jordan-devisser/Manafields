extends Scenario_Forest_Biome
class_name Scenario_The_Clearing

var PLAYER_0_DEPLOYMENT_RECTS : Array = [[Vector2(0,16), Vector2(22,18)]] # Array of Array[Vector2, Vector2]
var PLAYER_1_DEPLOYMENT_RECTS : Array = [[Vector2(0,0), Vector2(22,2)]] # Array of Array[Vector2, Vector2]

var OBJECTIVE_CENTRE_SQUARES : Array = [Vector2(3,9), Vector2(11,9), Vector2(19,9)]

var BLOCKING_TERRAIN_RECTS : Array = [
	[Vector2(6,13), Vector2(7,16)],
	[Vector2(15,2), Vector2(16,5)]
]
var OPEN_TERRAIN_RECTS : Array = [
	[Vector2(1,4), Vector2(2,6)],
	[Vector2(7,5), Vector2(9,6)],
	[Vector2(13,12), Vector2(15,13)],
	[Vector2(20,12), Vector2(21,14)]
]

var GRID_WIDTH : int = 23
var GRID_HEIGHT : int = 19

var PORTALS = [Vector2(0,9), Vector2(22,9)]

func _init():
	super(PLAYER_0_DEPLOYMENT_RECTS, PLAYER_1_DEPLOYMENT_RECTS, OBJECTIVE_CENTRE_SQUARES, BLOCKING_TERRAIN_RECTS, OPEN_TERRAIN_RECTS, GRID_WIDTH, GRID_HEIGHT, PORTALS)
