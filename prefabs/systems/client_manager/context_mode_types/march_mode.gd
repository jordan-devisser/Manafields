extends Context_Mode
class_name March_Mode

var grid_array : Array # DO NOT MUTATE

var grid_was_visible : bool
var empty_square_tolerance = 0

var player_units : Array # Array of Unit
var eligible_units : Array # Array of Unit
var completed_units : Array # Array of Unit

var spaces_freed : Array # Array of Vector2
var spaces_taken : Array # Array of Vector2

var submittable_moves : Array # Array of Dicts, schema: { 'unit': Unit, 'new_pos': Vector2 }

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.set_tooltip_constant("All friendly units (that are not in combat) can move 1 square.\n(Cannot end adjacent to enemies)")
	
	# DO NOT MUTATE
	self.grid_array = client_manager.match_state.grid_array
	
	client_manager.clear_selection()
	
	# Show Confirm / Cancel buttons, but disable Confirm button until at least 1 move is made
	var order_points_cost = client_manager.evaluate_march_order_points_cost()
	var morale_points_cost = client_manager.evaluate_march_morale_cost()
	ui_manager.enable_cancel_confirm_buttons(order_points_cost, morale_points_cost)
	ui_manager.disable_confirm_button(true)
	
	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	# ONLY PERFORM THIS ONCE - high compute cost
	self.player_units = get_player_units()
	
	refresh_list_and_highlight_all()

func get_player_units():
	var units = []
	
	# Fetch all units belonging to the player
	for x in grid_array.size():
		for y in grid_array[x].size():
			if grid_array[x][y] is Unit:
				if grid_array[x][y].player_index == client_manager.local_player_index:
					units.append(grid_array[x][y])
	
	return units

func refresh_list_and_highlight_all():
	grid_manager.remove_tile_highlights()
	refresh_eligibility_list()
	for unit in self.eligible_units:
		var legal_squares = get_legal_squares(unit)
		grid_manager.highlight_march_squares(legal_squares)

func refresh_eligibility_list():
	self.eligible_units = []

	var units = []
	var for_removal = []
	
	# 1) Iterate over all the player's units, do not consider any that
	# have been marked as already marching
	for unit in self.player_units:
		if unit not in completed_units:
			units.append(unit)
	
	# 3) Iterate over all friendly units that have not marched, remove those adjacent to enemies
	for unit in units:
		var in_combat : bool = false
		
		var adjacent_units = get_adjacent_units_at_position(unit.grid_xy, false)
		for adj in adjacent_units:
			if adj.player_index != unit.player_index:
				in_combat = true
				break
		
		if in_combat:
			for_removal.append(unit)
			continue
	
	# 4) Remove all units found to be ineligible
	for unit in for_removal:
		units.erase(unit)
	for_removal = []
	
	# 5) Assign remaning units as eligible
	self.eligible_units = units
	
func get_legal_squares(unit_data : Unit):
	# 1) Get unit's N,S,E,W squares
	var x = unit_data.grid_xy.x
	var y = unit_data.grid_xy.y
	
	var north = Vector2(x, y - 1)
	var east = Vector2(x + 1, y)
	var south = Vector2(x, y + 1)
	var west = Vector2(x - 1, y)
	
	var squares_to_check = [north, south, east, west]
	
	var legal_squares = []
	
	# 2) For each square, determine the legality of that square. Add it to legal_squares if it passes all checks
	for square in squares_to_check:
		# 2a) Square must be inside the grid
		if !grid_manager.is_within_grid(square):
			continue

		# 2b) Square must not be in spaces_taken (implies a ghost is occupying this space)
		if square in spaces_taken:
			continue

		# 2c) Square must not point to a terrain piece in the grid
		if grid_array[square.x][square.y] in ["BT", "OT"]:
			continue
		
		# 2d) If the square points to a Unit, that square must be flagged as freed
		if grid_array[square.x][square.y] is Unit && square not in spaces_freed:
			continue
		
		# 2c) If the marching unit is not a zombie, the square must not be adjacent to enemies
		if !unit_data is Zombie_Unit:
			var enemies_adjacent = false
			var adj_units = get_adjacent_units_at_position(square, true)

			for unit in adj_units:
				if unit.player_index != client_manager.match_state.active_player:
					enemies_adjacent = true
			
			if enemies_adjacent:
				continue

		# 2d) Reaching this 
		legal_squares.append(square)
	
	return legal_squares

func get_adjacent_units_at_position(pos : Vector2, include_diagonals : bool):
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
	
	var squares_to_check
	
	if include_diagonals:
		squares_to_check = [northwest, north, northeast, east, southeast, south, southwest, west]
	else:
		squares_to_check = [north, south, east, west]

	var adjacent_units = []
	
	for square in squares_to_check:
		if grid_manager.is_within_grid(square):
			if grid_array[square.x][square.y] is Unit:
				adjacent_units.append(grid_array[square.x][square.y])
	
	return adjacent_units

func get_context_name() -> String:
	return "March_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# No change if clicked unit is already selected unit
	if client_manager.selected_unit != null:
		if unit_data.instance_id == client_manager.selected_unit.instance_id:
			return true
	
	# Clear the existing square highlights
	grid_manager.remove_tile_highlights()
	
	# Destroy this context (flag false) if player clicks on an ineligible unit
	# TEMPORARY: Gracefully exit instead - cancelling March Orders is bad UX
	if unit_data not in self.eligible_units:
		#return false
		return true
	
	# Pass new unit selection up to Client_Manager
	client_manager.set_selected_unit(unit_data)
	
	# Reset empty square click tolerance
	empty_square_tolerance = 0
	
	# Highlight the legal march squares for ONLY the selected unit
	var legal_squares = get_legal_squares(unit_data)
	grid_manager.highlight_march_squares(legal_squares)
	
	# Return true to indicate to Client_Manager that this action has been handled
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# TEMPORARY: IGNORE EMPTY SQUARE CLICKS
	return true
	
	# BEWARE! "Ghost" destination squares will trigger empty_square_click events!
	if grid_xy in spaces_taken:
		return true
	
	# If the player has not selected a unit, and they click an empty space, treat
	# it as a desire to cancel the order
	if client_manager.selected_unit == null:
		# Incremement a tolerance of empty square clicks before cancelling
		empty_square_tolerance += 1
		
		if empty_square_tolerance >= 3:
			return false
	
	# Check unit eligibility again for all units
	grid_manager.remove_tile_highlights()
	refresh_list_and_highlight_all()
	
	# Flag that this action has been handled
	return true

func pressed_confirm() -> bool:
	if submittable_moves.size() == 0:
		# TO-DO: Display a message to the user to indicate that they have not selected any units
		return true
		
	client_manager.submit_action_march(submittable_moves)
	return true

func pressed_cancel() -> bool:
	# Return false to trigger destruction of this context
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	if client_manager.selected_unit == null:
		return false
	
	if unit_data.instance_id != client_manager.selected_unit.instance_id:
		return false
	
	if unit_data not in self.eligible_units:
		return false
	
	# Only allow a unit to be dragged if the mouse is on a legal square
	var target_coords = grid_manager.grid_xy_from_mouse()
	var legal_squares = get_legal_squares(unit_data)
	
	if target_coords not in legal_squares:
		return false
	else:
		return true

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# No behaviour if dropped unit isn't selected unit (shouldn't occur)
	if !(unit_data == client_manager.selected_unit):
		return true
	
	if unit_data not in self.eligible_units:
		assert(false, "ERROR: Attempted to drop unit during march order, but unit was not eligible to march!")
		return false
	
	var legal_squares = get_legal_squares(unit_data)
	var target_coords = grid_manager.grid_xy_from_mouse()
	if target_coords not in legal_squares:
		# TO-DO: NEED A BEHAVIOUR HERE
		return true
	
	# Create an entry for the march to be passed to Client_Manager when all moves are complete
	submittable_moves.append({
		'unit': unit_data,
		'new_pos': target_coords
	})
	
	# Flag the square that the unit moved away from as freed
	spaces_freed.append(unit_data.grid_xy)
	
	# If the destination square was previously marked as freed, remove it
	if target_coords in spaces_freed:
		spaces_freed.erase(target_coords)
	
	# Mark the destination square as now being taken
	spaces_taken.append(target_coords)
	
	# The unit has completed their march - remove them from eligibility
	self.eligible_units.erase(unit_data)
	
	# Add the unit to completed
	completed_units.append(unit_data)
	
	# Enable the Confirm button
	ui_manager.disable_confirm_button(false)

	# Make Unit Prefab into a Ghost and move to new position
	grid_manager.draw_unit_as_ghost(unit_data, target_coords)
	# THIS IS NAUGHTY
	client_manager.server_facade.submit_ghost_event(unit_data.instance_id, target_coords)
	
	# Clear the selection and highlights, and recheck all eligibilities
	client_manager.clear_selection()
	grid_manager.remove_tile_highlights()
	refresh_list_and_highlight_all()
	
	# Return true to flag that the action was handled
	return true

func toggle_grid() -> bool:
	# No behaviour!
	return true

func cleanup():
	# Set grid visibility toggle back to user default prior to move context
	if self.grid_was_visible:
		grid_manager.show_grid()
	else:
		grid_manager.hide_grid()
	
	grid_manager.redraw_all_units(false)
	# THIS IS NAUGHTY
	client_manager.server_facade.submit_cancel_ghost_event()

	grid_manager.remove_tile_highlights()
	ui_manager.disable_cancel_confirm_buttons()
