extends Scenario_Data
class_name Scenario_The_Clearing

var PLAYER_0_DEPLOYMENT_RECT : Array = [Vector2(0,16), Vector2(22,18)]
var PLAYER_1_DEPLOYMENT_RECT : Array = [Vector2(0,0), Vector2(22,2)]

var OBJECTIVE_CENTRE_SQUARES : Array = [Vector2(3,9), Vector2(11,9), Vector2(19,9)]

var BLOCKING_TERRAIN_RECTS : Array = [
	[Vector2(1,1), Vector2(2,3)],
	[Vector2(6,12), Vector2(7,16)],
	[Vector2(15,2), Vector2(16,6)],
	[Vector2(20,15), Vector2(21,17)]
]
var OPEN_TERRAIN_RECTS : Array = [
	[Vector2(6,5), Vector2(8,6)],
	[Vector2(14,12), Vector2(16,13)]
]

var GRID_WIDTH : int = 23
var GRID_HEIGHT : int = 19

func _init():
	super(PLAYER_0_DEPLOYMENT_RECT, PLAYER_1_DEPLOYMENT_RECT, OBJECTIVE_CENTRE_SQUARES, BLOCKING_TERRAIN_RECTS, OPEN_TERRAIN_RECTS, GRID_WIDTH, GRID_HEIGHT)
