extends Node2D

const DUMMY_TERRAIN = [
	[Vector2(1,4), Vector2(3,5)],
	[Vector2(10,6), Vector2(11,7)],
	[Vector2(9,13), Vector2(11,19)],
	[Vector2(19,3), Vector2(21,9)],
	[Vector2(19,15), Vector2(20,16)],
	[Vector2(27,17), Vector2(29,18)]
]
const DUMMY_OBJECTIVES = [{'x':5,'y':11}, {'x':15,'y':11}, {'x':25,'y':11}]
const DUMMY_PLAYER_1_DZ = {'x1':0, 'y1':18, 'x2':30, 'y2': 22}
const DUMMY_PLAYER_2_DZ = {'x1':0, 'y1':0, 'x2':30, 'y2': 4}
	
# submit local army list to server for validation, receive match init data in reply
func perform_init_handshake(army_list : Dictionary):
	# SIMULATED STEP 1: Submit army list to server for validation
	# SIMULATED STEP 2: Army list is validated, server responds with all init data for the match
			# Includes: grid array, objective coordinates, deployment zones, and unpacked army lists
	
	var unpacked_army_list = unpack_army_list(army_list)
	return build_init_data(unpacked_army_list)

func unpack_army_list(basic_list : Dictionary):
	pass

func build_init_data(army_list : Dictionary):
	var dummy_init_data = {}
	# SCHEMA:
	#	grid : 2D Array (x = terrain)
	#	objectives : Array of Dicts {x: x, y: y} for center squares
	#	player_1_dz : Dict representing a Rect {x1, y1, x2, y2}
	#	player_2_dz : Dict representing a Rect {x1, y1, x2, y2}
	#	player_1_army_list : Dict {general: String, heroes: Array[Strings], troops: Array[Strings]}
	#	player_2_army_list : Dict {general: String, heroes: Array[Strings], troops: Array[Strings]}
	
	var grid_array = []
	const GRID_WIDTH = 31
	const GRID_HEIGHT = 23

	# build 2D array representing game grid
	for i in range(GRID_WIDTH):
		var y_column = []
		for j in range(GRID_HEIGHT):
			y_column.append(0)
		grid_array.append(y_column)
	
	# mark terrain (with: 'x')
	for terrain in DUMMY_TERRAIN:
		var squares_in_rect = get_all_squares_in_rect(terrain[0], terrain[1])
		for square in squares_in_rect:
			var x = square['x']
			var y = square['y']
			grid_array[x][y] = 'x'
	
	for objective in DUMMY_OBJECTIVES:
		# add terrain piece at the centre of each objective
		grid_array[objective.x][objective.y] = 'x'
	
	dummy_init_data['grid'] = grid_array
	dummy_init_data['objectives'] = DUMMY_OBJECTIVES
	dummy_init_data['player_1_dz'] = DUMMY_PLAYER_1_DZ
	dummy_init_data['player_2_dz'] = DUMMY_PLAYER_2_DZ
	dummy_init_data['player_1_army_list'] = army_list
	dummy_init_data['player_2_army_list'] = army_list
	
	return dummy_init_data
	
	
func get_all_squares_in_rect(top_left : Vector2, bottom_right : Vector2):
	var coordinates = []
	
	for x in range(top_left.x, bottom_right.x + 1):
		for y in range(top_left.y, bottom_right.y + 1):
			var coordinate_dict = {'x': x, 'y': y}
			coordinates.append(coordinate_dict)
	
	return coordinates
