extends Node
class_name Scenario_Data

var player_deployment_squares : Array # Contains two Arrays of Vector2 objects, one array per player

var objectives : Array # Array of Objective objects

var blocking_terrain_squares : Array # Array of Vector2 coords for blocking squares
var open_terrain_squares : Array # Array of Vector2 coords for open terrain squares

var grid_width : int
var grid_height : int

const BLOCKING = 'BT'
const OPEN = 'OT'

func _init(player_0_deployment_rects : Array, player_1_deployment_rects : Array, objective_centre_squares : Array,
blocking_terrain_rects : Array, open_terrain_rects : Array, grid_width : int, grid_height : int):
	self.grid_width = grid_width
	self.grid_height = grid_height
	
	self.player_deployment_squares = [[], []]

	for rect in player_0_deployment_rects:
		self.player_deployment_squares[0].append_array(get_squares_in_rect(rect[0], rect[1]))

	for rect in player_1_deployment_rects:
		self.player_deployment_squares[1].append_array(get_squares_in_rect(rect[0], rect[1]))
	
	self.objectives = []
	for obj_square in objective_centre_squares:
		self.objectives.append(Objective.new(obj_square))
	
	self.blocking_terrain_squares = []
	for rect in blocking_terrain_rects:
		var squares_in_rect = get_squares_in_rect(rect[0], rect[1])
		for square in squares_in_rect:
			self.blocking_terrain_squares.append(square)
	
	self.open_terrain_squares = []
	for rect in open_terrain_rects:
		var squares_in_rect = get_squares_in_rect(rect[0], rect[1])
		for square in squares_in_rect:
			self.open_terrain_squares.append(square)

func get_squares_in_rect(top_left : Vector2, bottom_right : Vector2):
	var squares = []
	
	for x in range(top_left.x, bottom_right.x + 1):
		for y in range(top_left.y, bottom_right.y + 1):
			var square = Vector2(x, y)
			squares.append(square)
	
	return squares

func init_grid():
	var grid = []
	
	# Build the 2D array
	for i in range(grid_width):
		var y_column = []
		for j in range(grid_height):
			y_column.append(0)
		grid.append(y_column)
	
	# Mark blocking terrain
	for square in blocking_terrain_squares:
		var x = square.x
		var y = square.y
		grid[x][y] = BLOCKING
	
	# Mark open terrain
	for square in open_terrain_squares:
		var x = square.x
		var y = square.y
		grid[x][y] = OPEN
	
	return grid
