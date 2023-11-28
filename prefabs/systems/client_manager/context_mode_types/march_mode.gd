extends Context_Mode
class_name March_Mode

var fake_grid : Array # deep duplicated match state grid array

var elligible_units : Array[Unit]
var completed_units : Array[Unit]

var submittable_moves : Array[Dictionary] # schema: { 'unit': Unit, 'new_pos': Vector2 }

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	# THIS IS NOT GOING TO WORK. YOU STILL NEED TO ACCESS A UNIT'S GRID_XY AND YOU 
	# CAN'T MUTATE THAT FOR GHOSTS BECAUSE OF PASS BY REFERENCE
	self.fake_grid = client_manager.match_state.grid_array.duplicate(true)
	
	highlight_eligible_units()

func highlight_eligible_units():
	var units = []
	var for_removal = []
	
	# 1) Fetch all units belonging to the player
	for x in fake_grid.size():
		for y in fake_grid[x].size():
			if fake_grid[x][y] is Unit:
				if fake_grid[x][y].player_index == client_manager.local_player_index:
					units.append(fake_grid[x][y])
	
	# 2) Iterate over all units and remove them if they are not elligible
	for unit in units:
		# 2a) Remove units that have already moved as part of this order
		if unit in completed_units:
			for_removal.append(unit)
			continue
			
		# 2b) Remove units that are adjacent to enemy units
		var in_combat : bool = false
		
		var adjacent_units = get_adjacent_units_at_position(unit.grid_xy)
		for adj in adjacent_units:
			if adj.player_index != unit.player_index:
				in_combat = true
				break
		
		if in_combat:
			for_removal.append(unit)
			continue
	
	# 3) Remove all units found to be ineligible
	for unit in for_removal:
		units.erase(unit)
	for_removal = []
	
	# 4) Assign remaning units as elligible
	self.elligible_units = units
	
	# 5) For each eligible unit, determine their legal march squares and highlight them
	for unit in self.elligible_units:
		# TO-DO: get legal squares, highlight them
		pass
	
	
	
func get_legal_march_squares_at_position(pos : Vector2):
	var x = pos.x
	var y = pos.y
	
	var north = Vector2(x, y - 1)
	var east = Vector2(x + 1, y)
	var south = Vector2(x, y + 1)
	var west = Vector2(x - 1, y)
	
	var squares_to_check = [north, south, east, west]
	
	var legal_squares = []
	
	for square in squares_to_check:
		if !grid_manager.is_within_grid(square):
			continue

		var unit_on_square = false
		if fake_grid[square.x][square.y] is Unit:
				unit_on_square = true
		
		var terrain_on_square = false
		if fake_grid[square.x][square.y] in ["BT", "OT"]:
			terrain_on_square = true
		
		var enemies_adjacent = false
		var adj_units = get_adjacent_units_at_position(square)
		for unit in adj_units:
			if unit.player_index != client_manager.match_state.active_player:
				enemies_adjacent = true
		
		if !unit_on_square && !terrain_on_square && !enemies_adjacent:
			legal_squares.append(square)
	
	return legal_squares

func get_adjacent_units_at_position(pos : Vector2):
	var x = pos.x
	var y = pos.y
	
	var northwest = Vector2(x - 1, y - 1)
	var north = Vector2(x, y - 1)
	var northeast = Vector2(x + 1, y - 1)
	var east = Vector2(x + 1, y)
	var southeast = Vector2(x + 1, y + 1)
	var south = Vector2(x, y + 1)
	var southwest = Vector2(x - 1, y + 1)
	var west = Vector2(x - 1, y)
	
	var squares_to_check = [northwest, north, northeast, east, southeast, south, southwest, west]

	var adjacent_units = []
	
	for square in squares_to_check:
		if grid_manager.is_within_grid(square):
			if fake_grid[square.x][square.y] is Unit:
				adjacent_units.append(fake_grid[square.x][square.y])
	
	return adjacent_units

func get_context_name() -> String:
	return "March_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func empty_square_clicked(grid_xy : Vector2) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func pressed_confirm() -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func pressed_cancel() -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	assert(false, "ERROR - You have not implemented this method yet!")
	return false

func cleanup():
	assert(false, "ERROR - You have not implemented this method yet!")
