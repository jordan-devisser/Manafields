extends Node
class_name Match_State

var turn_number : int
var player_1_score : int
var player_2_score : int

var player_1_general_dead : bool
var player_2_general_dead : bool

var active_player : int
var order_points : int
const MAX_ORDER_POINTS : int = 3

var turn_summary : Array

var player_1_deployment_tray : Array
var player_2_deployment_tray : Array

var player_1_can_deploy : bool = false
var player_2_can_deploy : bool = false

const GRID_WIDTH : int = 31
const GRID_HEIGHT : int = 23

var grid_array : Array
const OBJECTIVES : Array = [Vector2(5, 11), Vector2(15, 11), Vector2(25, 11)]
const PLAYER_1_DZ_RECT : Array = [Vector2(0, 18), Vector2(30, 22)]
const PLAYER_2_DZ_RECT : Array = [Vector2(0, 0), Vector2(30, 4)]

var player_1_dz_cells : Array
var player_2_dz_cells : Array

var player_1_army_list : Array
var player_2_army_list : Array

const TERRAIN_RECTS = [
	[Vector2(1,4), Vector2(3,5)],
	[Vector2(10,6), Vector2(11,7)],
	[Vector2(9,13), Vector2(11,19)],
	[Vector2(19,3), Vector2(21,9)],
	[Vector2(19,15), Vector2(20,16)],
	[Vector2(27,17), Vector2(29,18)]
]

func set_new_match_state(player_1_army_list : Array, player_2_army_list : Array):
	turn_number = 0
	player_1_score = 0
	player_2_score = 1
	
	player_1_general_dead = false
	player_2_general_dead = false
	
	active_player = 1
	order_points = MAX_ORDER_POINTS
	
	turn_summary = []
	
	self.player_1_army_list = player_1_army_list
	self.player_2_army_list = player_2_army_list
	
	player_1_deployment_tray = self.player_1_army_list
	player_2_deployment_tray = self.player_2_army_list
	
	player_1_can_deploy = true
	player_2_can_deploy = true
	
	grid_array = init_new_grid()
	
	player_1_dz_cells = get_all_cells_in_rect(PLAYER_1_DZ_RECT[0], PLAYER_1_DZ_RECT[1])
	player_2_dz_cells = get_all_cells_in_rect(PLAYER_2_DZ_RECT[0], PLAYER_2_DZ_RECT[1])
	
func init_new_grid():
	var grid = []
	
	# build 2D array representing game grid
	for i in range(GRID_WIDTH):
		var y_column = []
		for j in range(GRID_HEIGHT):
			y_column.append(0)
		grid.append(y_column)
	
	# mark terrain (with: 'x')
	for terrain in TERRAIN_RECTS:
		var cells_in_rect = get_all_cells_in_rect(terrain[0], terrain[1])
		for cell in cells_in_rect:
			var x = cell.x
			var y = cell.y
			grid[x][y] = 'x'
	
	for objective in OBJECTIVES:
		# add terrain piece at the centre of each objective
		grid[objective.x][objective.y] = 'x'
	
	return grid

func get_all_cells_in_rect(top_left : Vector2, bottom_right : Vector2):
	var cells = []
	
	for x in range(top_left.x, bottom_right.x + 1):
		for y in range(top_left.y, bottom_right.y + 1):
			var cell = Vector2(x, y)
			cells.append(cell)
	
	return cells
	
