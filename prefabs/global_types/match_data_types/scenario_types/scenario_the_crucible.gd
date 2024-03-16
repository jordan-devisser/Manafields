extends Scenario_Hell_Biome
class_name Scenario_The_Crucible

var PLAYER_0_DEPLOYMENT_RECTS : Array = [[Vector2(0,16), Vector2(22,18)], [Vector2(0,13), Vector2(2,15)], [Vector2(20,13), Vector2(22,15)]] # Array of Array[Vector2, Vector2]
var PLAYER_1_DEPLOYMENT_RECTS : Array = [[Vector2(0,0), Vector2(22,2)], [Vector2(0,3), Vector2(2,5)], [Vector2(20,3), Vector2(22,5)]] # Array of Array[Vector2, Vector2]

var OBJECTIVE_CENTRE_SQUARES : Array = [Vector2(6,8), Vector2(16,10), Vector2(9,13), Vector2(13,5)]

var BLOCKING_TERRAIN_RECTS : Array = [
	[Vector2(9,3), Vector2(10,7)],
	[Vector2(12,11), Vector2(13,15)]
]
var OPEN_TERRAIN_RECTS : Array = [
	[Vector2(3,10), Vector2(4,11)],
	[Vector2(5,11), Vector2(7,12)],
	[Vector2(5,2), Vector2(6,3)],
	[Vector2(16,15), Vector2(17,16)],
	[Vector2(15,6), Vector2(17,7)],
	[Vector2(18,7), Vector2(19,8)]
]

var GRID_WIDTH : int = 23
var GRID_HEIGHT : int = 19

var METEORS : Array = [
	[Vector2(8,13), Vector2(14,5)],
	[Vector2(7,6), Vector2(15,12)],
	[Vector2(6,10), Vector2(16,8)],
	[Vector2(3,6), Vector2(19,12)],
	[Vector2(5,13), Vector2(17,5)],
	[Vector2(8,9), Vector2(14,9)],
	[Vector2(2,8), Vector2(20,10)],
	[Vector2(9,10), Vector2(13,8)],
	[Vector2(6,8), Vector2(16,10)],
	[Vector2(4,7), Vector2(18,11)]
]

func _init():
	super(PLAYER_0_DEPLOYMENT_RECTS, PLAYER_1_DEPLOYMENT_RECTS, OBJECTIVE_CENTRE_SQUARES, BLOCKING_TERRAIN_RECTS, OPEN_TERRAIN_RECTS, GRID_WIDTH, GRID_HEIGHT, METEORS)
