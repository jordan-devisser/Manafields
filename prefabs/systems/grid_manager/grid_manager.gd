extends TileMap

# Instantiate these all at runtime
var units_container
var ghosts_container
var died_events_container

@onready var skull_prefab = preload("res://prefabs/ui_prefabs/skull_prefab.tscn")

@onready var unit_prefab = preload("res://prefabs/units/unit_prefab.tscn")

@onready var client_manager = get_parent().get_node("Client_Manager")
@onready var event_bus = get_parent().get_node("Event_Bus")

@onready var DEPLOYMENT_HIGHLIGHT_LAYER_ID = get_layer_id_by_name("Deployment")
const LIGHT_DEPLOYMENT_TILE_ID = 3
const DARK_DEPLOYMENT_TILE_ID = 4

@onready var SELECTED_UNIT_LAYER_ID = get_layer_id_by_name("Selected_Unit")
const SELECTED_UNIT_TILE_ID = 13

@onready var GRID_TILE_LAYER_ID = get_layer_id_by_name("Grid")
const GRID_TILE_ID = 1

@onready var TILE_HIGHLIGHT_LAYER_ID = get_layer_id_by_name("Legal_Squares")
const PLAYER_LEGAL_MOVE_TILE_ID = 2
const OPPONENT_LEGAL_MOVE_TILE_ID = 10
const ABILITY_SQUARE_TILE_ID = 17

const PLAYER_SHOOT_RANGE_TILE_ID = 21
const OPPONENT_SHOOT_RANGE_TILE_ID = 22

@onready var COMBAT_SQUARE_LAYER_ID = get_layer_id_by_name("Combat_Squares")
const COMBAT_SQUARE_TILE_ID = 11

@onready var OBJECTIVE_LAYER_ID = get_layer_id_by_name("Objectives")
const BLUE_OBJECTIVE_TILE_ID = 18
const RED_OBJECTIVE_TILE_ID = 19

@onready var TARGET_SQUARE_LAYER_ID = get_layer_id_by_name("Target_Squares")
const TARGET_SQUARE_TILE_ID = 20

@onready var FRIENDLY_UNIT_LAYER_ID = get_layer_id_by_name("Ownership_Highlights")
const FRIENDLY_UNIT_TILE_ID = 12

@onready var METEOR_LAYER_ID = get_layer_id_by_name("Meteors")
const METEOR_TILE_ID = 37

var grid_width : int
var grid_height : int

var grid_visible : bool = true

var initialised : bool = false
var invert_board : bool = false

var state : Match_State = null

var cell_quadrant_size = 32

func _ready():
	get_parent().get_node("Grid_Area").input_event.connect(self._on_grid_area_input_event)
	
	event_bus.state_ready.connect(self._on_event_bus_state_ready)
	event_bus.switched_hotseat_player.connect(self._on_event_bus_switched_hotseat_player)
	
	died_events_container = Node2D.new()
	self.add_child(died_events_container)
	
	units_container = Node2D.new()
	self.add_child(units_container)
	
	ghosts_container = Node2D.new()
	self.add_child(ghosts_container)

func get_layer_id_by_name(layer_name : String):
	for i in range(get_layers_count()):
		if get_layer_name(i) == layer_name:
			return i 
	assert(false, "ERROR - Could not find an index for TileMap layer name " + layer_name)

func _on_event_bus_state_ready(state : Match_State):
	self.state = state
	
	if initialised == false:
		grid_width = state.scenario.grid_width
		grid_height = state.scenario.grid_height
		draw_grid_lines()
		highlight_deployments(state.scenario.player_deployment_squares[0], state.scenario.player_deployment_squares[1])
		initialised = true
	
	# Do not delete units when new state arrives during deployment!
	if state.is_deploy_loop && state.player_data[client_manager.local_player_index].deployment_tray.size() != 0:
		return
	
	# If we are in a Hell Biome, update the pending meteor squares
	if state.is_game_loop && state.scenario is Scenario_Hell_Biome:
		update_meteor_squares(state.scenario.get_meteor_squares())
	else:
		clear_layer(METEOR_LAYER_ID)

	update_objective_control()
	redraw_all_units(false)
	redraw_unit_died_events()

func update_objective_control():
	for objective in state.scenario.objectives:
		if objective.controlling_player == -1:
			erase_cell(OBJECTIVE_LAYER_ID, objective.centre_square)
		elif objective.controlling_player == client_manager.local_player_index:
			set_cell(OBJECTIVE_LAYER_ID, objective.centre_square, BLUE_OBJECTIVE_TILE_ID, Vector2i(0,0), 0)
		elif objective.controlling_player != client_manager.local_player_index:
			set_cell(OBJECTIVE_LAYER_ID, objective.centre_square, RED_OBJECTIVE_TILE_ID, Vector2i(0,0), 0)
		else:
			assert(false, "ERROR: Attempted to redraw objectives, but invalid controlling player index was found!")
			return

func update_meteor_squares(squares : Array):
	clear_layer(METEOR_LAYER_ID)
	for square in squares:
		if state.grid_array[square.x][square.y] not in ["BT", "OT"]:
			set_cell(METEOR_LAYER_ID, square, METEOR_TILE_ID, Vector2i(0,0), 0)

func draw_grid_lines():
	for x in range(grid_width):
		for y in range(grid_height):
			if str(state.grid_array[x][y]) not in ['BT', 'OT']:
				set_cell(GRID_TILE_LAYER_ID, Vector2(x,y), GRID_TILE_ID, Vector2i(0,0), 0)

func update_selected_unit_highlight(square : Vector2):
	clear_selected_unit_highlight()
	if state != null && state.is_game_loop:
		set_cell(SELECTED_UNIT_LAYER_ID, square, SELECTED_UNIT_TILE_ID, Vector2i(0,0), 0)

func clear_selected_unit_highlight():
	clear_layer(SELECTED_UNIT_LAYER_ID)

func get_unit_ghost(unit_data : Unit):
	for ghost in ghosts_container.get_children():
		if ghost.unit_data.instance_id == unit_data.instance_id:
			return ghost
	
	return null

func destroy_all_units(preserve_ghosts : bool):
	for unit in units_container.get_children():
		unit.queue_free()
	
	if !preserve_ghosts:
		for unit in ghosts_container.get_children():
			unit.queue_free()

func redraw_all_units(preserve_ghosts : bool):
	# STEP 1: Destroy all units (and ghosts, if indicated)
	destroy_all_units(preserve_ghosts)
	
	# STEP 2: Remove friendly unit tile highlights
	clear_layer(FRIENDLY_UNIT_LAYER_ID)
	
	# Get all instance_ids for units that shot and fought
	var fought_ids = []
	var shot_ids = []
	
	for event in state.events_last_turn:
		if event is Unit_Fought_Event:
			if event.unit_instance_id not in fought_ids:
				fought_ids.append(event.unit_instance_id)
		elif event is Unit_Shot_Event:
			if event.unit_instance_id not in shot_ids:
				shot_ids.append(event.unit_instance_id)
	
	for event in state.events_this_turn:
		if event is Unit_Fought_Event:
			if event.unit_instance_id not in fought_ids:
				fought_ids.append(event.unit_instance_id)
		elif event is Unit_Shot_Event:
			if event.unit_instance_id not in shot_ids:
				shot_ids.append(event.unit_instance_id)
	
	# STEP 3: Redraw all units from grid array data model (and draw friendly unit highlight if applicable)
	for x in range(state.grid_array.size()):
		for y in range(state.grid_array[x].size()):
			if state.grid_array[x][y] is Unit:
				var unit = state.grid_array[x][y]
				
				# If ghosts are being preserved, skip iterations for units that have a ghost representation
				if preserve_ghosts:
					if get_unit_ghost(unit) != null:
						continue
				
				# during deployment, don't create opponent's units (secret deployment)
				if state.is_deploy_loop && unit.player_index == client_manager.local_player_index:
					create_unit_from_data(unit, Vector2(x, y))
				elif !state.is_deploy_loop: # else, during normal game loop, draw all units
					var prefab = create_unit_from_data(unit, Vector2(x, y))
					prefab.set_fought_icon(unit.instance_id in fought_ids)
					prefab.set_shot_icon(unit.instance_id in shot_ids)
					
					# SET BOUNCING ARROW IF UNIT ELIGIBLE TO MOVE FOR FREE
					var cost = client_manager.evaluate_move_cost(unit)
					var can_move = client_manager.evaluate_can_move(unit, cost)
					if can_move && cost == 0:
						prefab.set_arrow_icon(true)
				
				# add friendly unit highlight tile
				if unit.player_index == client_manager.local_player_index:
					set_cell(FRIENDLY_UNIT_LAYER_ID, Vector2(x, y), FRIENDLY_UNIT_TILE_ID, Vector2i(0,0), 0)

func redraw_unit_died_events():
	# STEP 1: Destroy all skull sprites
	for sprite in died_events_container.get_children():
		sprite.queue_free()
	
	var event_positions = []
	
	# Get position of all dead units last turn
	# Do not record the position if the square is now occupied, and only record the same position once
	for event in state.events_last_turn:
		if event is Unit_Died_Event:
			var pos = event.died_pos
			if state.grid_array[pos.x][pos.y] in [0]:
				if pos not in event_positions:
					event_positions.append(pos)
	
	# Do the same for unit died events this turn
	for event in state.events_this_turn:
		if event is Unit_Died_Event:
			var pos = event.died_pos
			if state.grid_array[pos.x][pos.y] in [0]:
				if pos not in event_positions:
					event_positions.append(pos)
	
	# Create a skull at all positions in array
	for pos in event_positions:
		var skull = skull_prefab.instantiate()
		died_events_container.add_child(skull)
		
		skull.position = vector_from_grid_xy(pos)
		snap_node_to_grid(skull)

func draw_unit_as_ghost(unit_data : Unit, new_pos : Vector2):
	var unit = null
	
	# Find the specified unit
	for unit_prefab in units_container.get_children():
		if unit_prefab.unit_data.instance_id == unit_data.instance_id:
			unit = unit_prefab
	
	if unit == null:
		print("GRID MANAGER: COULD NOT FIND A UNIT TO DRAW THEM AS A GHOST! Instance id was: " + unit_data.instance_id)
		return
	
	# Make the unit a "ghost"
	unit.modulate.a = 0.5
	
	# Reparent the unit under the Ghosts_Container
	unit.reparent(ghosts_container)
	
	# Ensure that the bouncing arrow is removed
	unit.set_arrow_icon(false)
	
	# Move the unit to new position
	unit.position = vector_from_grid_xy(new_pos)
	snap_node_to_grid(unit)
	unit.snap_pos = unit.position

func flip_board():
	for unit in units_container.get_children():
		var unit_grid_xy = grid_xy_from_node(unit)
		unit.position = flip_grid_xy(unit_grid_xy)

func create_unit_from_data(unit_data : Unit, grid_xy : Vector2):
	# STEP 1: Instantiate unit prefab, set its Sprite, pass its state into it
	var unit = unit_prefab.instantiate()
	units_container.add_child(unit)
	unit.init_unit(unit_data)
	
	# STEP 2: Place it at correct coordinates
	# STEP 3: Add it as child of Units_Container node
	unit.position = vector_from_grid_xy(grid_xy)
	snap_node_to_grid(unit)
	unit.snap_pos = unit.position
	
	# return unit from method in case it needs to be used elsewhere (e.g. for ghosting effects during secret deployment)
	return unit
	
func highlight_deployments(player_0_dz : Array, player_1_dz : Array):
	var dz_tile
	if MatchSettings.scenario in ["the_clearing", "the_temple"]:
		dz_tile = LIGHT_DEPLOYMENT_TILE_ID
	else:
		dz_tile = DARK_DEPLOYMENT_TILE_ID
	
	for grid_xy in player_0_dz:
		set_cell(DEPLOYMENT_HIGHLIGHT_LAYER_ID, grid_xy, dz_tile, Vector2i(0,0), 0)
	
	for grid_xy in player_1_dz:
		set_cell(DEPLOYMENT_HIGHLIGHT_LAYER_ID, grid_xy, dz_tile, Vector2i(0,0), 0)

func get_all_cells_in_rect(top_left : Vector2, bottom_right : Vector2):
	var cells = []
	
	for x in range(top_left.x, bottom_right.x + 1):
		for y in range(top_left.y, bottom_right.y + 1):
			var cell = Vector2(x, y)
			cells.append(cell)
	
	return cells

func vector_from_grid_xy(grid_xy : Vector2):
	var x = grid_xy.x * cell_quadrant_size
	var y = grid_xy.y * cell_quadrant_size
	return Vector2(x, y)

func grid_xy_from_vector(vector: Vector2):
	var x = floor(vector.x / cell_quadrant_size)
	var y = floor(vector.y / cell_quadrant_size)
	return Vector2(x, y)

func grid_xy_from_node(node: Node2D):
	var x = floor(node.position.x / cell_quadrant_size)
	var y = floor(node.position.y / cell_quadrant_size)
	return Vector2(x, y)

func grid_xy_from_mouse():
		return grid_xy_from_vector(get_global_mouse_position())

func mouse_is_on_game_board():
	var mouse_pos = grid_xy_from_mouse()
	var x_within = mouse_pos.x >= 0 && mouse_pos.x <= grid_width
	var y_within = mouse_pos.y >= 0 && mouse_pos.y <= grid_height
	return x_within && y_within

func snap_node_to_grid(node: Node2D):
	# add centering back to x,y for larger sprites
	var new_x = grid_xy_from_vector(node.global_position).x + 0.5 # <- magic number!
	var new_y = grid_xy_from_vector(node.global_position).y + 0.5 # <- magic number!
	
	# multiply by grid size to translate coordinates to game space
	node.global_position = Vector2(new_x, new_y) * cell_quadrant_size

func flip_grid_xy(vector : Vector2):
	return Vector2(grid_width - vector.x - 0.5, grid_height - vector.y - 0.5) * cell_quadrant_size

func _on_event_bus_switched_hotseat_player(player_index):
	if state != null:
		redraw_all_units(false)

func highlight_move_squares(player_index : int, speed : int, origin : Vector2, own_unit : bool, other_units_block : bool):
	remove_tile_highlights()
	
	var tile
	if own_unit:
		tile = PLAYER_LEGAL_MOVE_TILE_ID
	else:
		tile = OPPONENT_LEGAL_MOVE_TILE_ID
	
	var squares = get_legal_squares(player_index, speed, origin, false, other_units_block)
	for square in squares:
		set_cell(TILE_HIGHLIGHT_LAYER_ID, square, tile, Vector2i(0,0), 0)

func highlight_shoot_squares(player_index : int, speed : int, origin : Vector2, own_unit : bool, other_units_block : bool, shooting_range : int):
	var tile
	if own_unit:
		tile = PLAYER_SHOOT_RANGE_TILE_ID
	else:
		tile = OPPONENT_SHOOT_RANGE_TILE_ID
	
	# First, get the move squares for the unit
	var move_squares = get_legal_squares(player_index, speed, origin, false, other_units_block)
	
	# Then, get the legal shooting squares, but only add them to the array if they DO NOT appear in move squares
	var shoot_squares = []
	for square in get_legal_squares(player_index, shooting_range, origin, true, false):
		if square not in move_squares:
			shoot_squares.append(square)
	
	for square in shoot_squares:
		set_cell(TILE_HIGHLIGHT_LAYER_ID, square, tile, Vector2i(0,0), 0)

func highlight_march_squares(squares : Array):
	for square in squares:
		set_cell(TILE_HIGHLIGHT_LAYER_ID, square, PLAYER_LEGAL_MOVE_TILE_ID, Vector2i(0,0), 0)

func highlight_healing_squares(squares : Array):
	for square in squares:
		set_cell(TILE_HIGHLIGHT_LAYER_ID, square, ABILITY_SQUARE_TILE_ID, Vector2i(0,0), 0)

func highlight_red_squares(squares : Array):
	for square in squares:
		set_cell(TILE_HIGHLIGHT_LAYER_ID, square, COMBAT_SQUARE_TILE_ID, Vector2i(0,0), 0)

func is_within_grid(coords : Vector2):
	var width_ok = coords.x >= 0 && coords.x < grid_width
	var height_ok = coords.y >= 0 && coords.y < grid_height
	return width_ok && height_ok

func get_neighbours(origin: Vector2, get_diagonals : bool):
	var north = Vector2(origin.x, origin.y - 1)
	var south = Vector2(origin.x, origin.y + 1)
	var east = Vector2(origin.x + 1, origin.y)
	var west = Vector2(origin.x - 1, origin.y)
	
	if get_diagonals == false:
		return [north, south, east, west]
	
	var northwest = Vector2(origin.x - 1, origin.y - 1)
	var northeast = Vector2(origin.x + 1, origin.y - 1)
	var southwest = Vector2(origin.x - 1, origin.y + 1)
	var southeast = Vector2(origin.x + 1, origin.y + 1)
	
	return [north, northeast, northwest, south, southeast, southwest, east, west]

func get_legal_squares(player_index : int, speed : int, origin : Vector2, allow_open_terrain : bool, other_units_block : bool):
	if speed < 1:
		assert(false, "ERROR - Attempted to highlight squares for unit with speed " + str(speed))
		return
	
	var blocked_list = ['BT']
	
	if !allow_open_terrain:
		blocked_list.append('OT')
		
	var frontier = [] # format: arrays with two values [node, distance]
	frontier.append([origin, 0])
	var reached = [] # ... ideally this would be a Set
	reached.append(origin)
	
	# collect all allied zombie unit squares, and open terrain squares, for removal after loop
	# (these squares can be moved or measured through but should not be highlighted etc)
	var allied_zombie_squares = []
	var open_terrain_squares = []
	
	while frontier.size() > 0:
		var popped = frontier.pop_front()
		var current = popped[0]
		var distance = popped[1]
		
		if distance < speed:
			for next in get_neighbours(current, false):
				if next not in reached and is_within_grid(next):
					# skip over cells containing terrain
					if state.grid_array[next.x][next.y] not in blocked_list:
						# ignore allied zombies
						var is_allied_zombie = false
						if state.grid_array[next.x][next.y] is Zombie_Unit && other_units_block:
							if state.grid_array[next.x][next.y].player_index == player_index:
								allied_zombie_squares.append(next)
								is_allied_zombie = true
						
						# collect Open Terrain squares for removal after the loop
						if state.grid_array[next.x][next.y] in ['OT']:
							open_terrain_squares.append(next)
						
						# if units DON'T block - or, if units DO block, but the square 1) isn't a unit, 2) is an allied zombie - add square to frontier
						if !other_units_block || other_units_block && (!state.grid_array[next.x][next.y] is Unit || is_allied_zombie):
							frontier.append([next, distance + 1])
							# because Godot does not have Sets, manually check before adding to reached:
							if next not in reached:
								reached.append(next)

	# do not include the origin square in legal squares
	reached.erase(origin)
	
	# needed to create a separate array to avoid erasing from an array while iterating over it
	var legal_squares = []
	for square in reached:
		if square not in allied_zombie_squares && square not in open_terrain_squares:
			legal_squares.append(square)
	
	return legal_squares

func get_ability_range_squares(origin : Vector2, range : int, include_origin : bool):
	var frontier = [] # format: arrays with two values [node, distance]
	frontier.append([origin, 0])
	var reached = [] # ... ideally this would be a Set
	reached.append(origin)
	
	var squares_to_remove = []
	
	while frontier.size() > 0:
		var popped = frontier.pop_front()
		var current = popped[0]
		var distance = popped[1]
		
		if distance < range:
			for next in get_neighbours(current, false):
				if next not in reached and is_within_grid(next):
					# If the tile is terrain, don't remove it from consideration, but mark the tile to be removed
					# after this BFS process
					if state.grid_array[next.x][next.y] in ["BT", "OT"]:
						squares_to_remove.append(next)
					
					frontier.append([next, distance + 1])
					# because Godot does not have Sets, manually check before adding to reached:
					if next not in reached:
						reached.append(next)

	# do not include the origin square in legal squares
	if !include_origin:
		reached.erase(origin)
	
	for square in squares_to_remove:
		reached.erase(square)
	
	return reached
	
func highlight_combat_squares(squares : Array):
	remove_tile_highlights()
	for square in squares:
		if is_within_grid(square):
			set_cell(COMBAT_SQUARE_LAYER_ID, square, COMBAT_SQUARE_TILE_ID, Vector2i(0,0), 0)

func highlight_target_square(square : Vector2):
	clear_layer(TARGET_SQUARE_LAYER_ID)
	if is_within_grid(square):
		set_cell(TARGET_SQUARE_LAYER_ID, square, TARGET_SQUARE_TILE_ID, Vector2i(0,0), 0)

func remove_target_square_highlights():
	clear_layer(TARGET_SQUARE_LAYER_ID)

func remove_tile_highlights():
	clear_layer(TILE_HIGHLIGHT_LAYER_ID)
	clear_layer(COMBAT_SQUARE_LAYER_ID)

# Detect empty square presses
func _on_grid_area_input_event(viewport, event, shape_idx):
	if Input.is_action_just_released("click"):
		var mouse_xy = grid_xy_from_mouse()
		if is_within_grid(mouse_xy):
			if !state.grid_array[mouse_xy.x][mouse_xy.y] is Unit:
				event_bus.flag_empty_square_clicked(mouse_xy)

func hide_grid():
	grid_visible = false
	set_layer_enabled(GRID_TILE_LAYER_ID, false)
	
func show_grid():
	grid_visible = true
	set_layer_enabled(GRID_TILE_LAYER_ID, true)
