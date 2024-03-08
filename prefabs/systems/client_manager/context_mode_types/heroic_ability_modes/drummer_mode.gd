extends Context_Mode
class_name Drummer_Mode

var grid_array : Array # DO NOT MUTATE

var grid_was_visible : bool

var drummer_unit : Unit

var eligible_units : Array # Array of Unit
var completed_units : Array # Array of Unit

var spaces_freed : Array # Array of Vector2
var spaces_taken : Array # Array of Vector2

var submittable_moves : Array # Array of Dicts, schema: { 'unit': Unit, 'new_pos': Vector2 }

var empty_square_tolerance : int = 0

const ABILITY_RANGE = 3

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)
	
	ui_manager.set_tooltip_constant("Pick 2 friendly units in range, move each of them up to 2 squares.")
	
	var unit = client_manager.selected_unit
	var order_points_cost = client_manager.evaluate_ability_cost(unit)
	
	# Show the Cancel / Confirm buttons, but disable the Confirm button (show it later when at least one target is selected)
	ui_manager.enable_cancel_confirm_buttons(order_points_cost, 0)
	ui_manager.disable_confirm_button(true)
	
	# Record initial state of grid toggle off/on (in order to set it back on cleanup)
	self.grid_was_visible = grid_manager.grid_visible
	
	# Toggle the grid on during movement if it is off
	if !self.grid_was_visible:
		grid_manager.show_grid()
	
	self.drummer_unit = client_manager.selected_unit
	client_manager.clear_selection()
	
	get_eligible_units_and_highlight()

func get_eligible_units_and_highlight():
	self.eligible_units = []
	
	if completed_units.size() >= 2:
		return
	
	# If the Drummer has moved himself with this ability, check at his new position instead
	var drummer_pos = drummer_unit.grid_xy
	if drummer_unit in completed_units:
		drummer_pos = spaces_taken[0]
	
	var ability_range_squares = grid_manager.get_ability_range_squares(drummer_pos, ABILITY_RANGE, true)
	var eligible_unit_squares = []
	
	for square in ability_range_squares:
		if grid_manager.is_within_grid(square) && square not in spaces_freed:
			var unit = client_manager.get_unit_at_position(square)
			if unit != null:
				if unit.player_index == client_manager.match_state.active_player && unit not in completed_units:
					# Do not allow selection of Heroes
					if !unit is Troops_Unit:
						continue

					# Do not allow selection of units that are adjacent to enemies
					if client_manager.get_adjacent_enemies_at_position(unit.grid_xy, unit.player_index, false).size() == 0:
						eligible_units.append(unit)
						eligible_unit_squares.append(square)
	
	grid_manager.highlight_healing_squares(ability_range_squares)
	grid_manager.highlight_march_squares(eligible_unit_squares)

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

func get_legal_squares(unit_data : Unit):
	var origin = unit_data.grid_xy
	var speed = 2
	var blocked_list = ['BT', 'OT']
	
	var frontier = [] # format: arrays with two values [node, distance]
	frontier.append([origin, 0])
	var reached = [] # ... ideally this would be a Set
	reached.append(origin)
	
	# collect all allied zombie unit squares, and open terrain squares, for removal after loop
	# (these squares can be moved or measured through but should not be highlighted etc)
	var allied_zombie_squares = []
	
	while frontier.size() > 0:
		var popped = frontier.pop_front()
		var current = popped[0]
		var distance = popped[1]
		
		if distance < speed:
			for next in get_neighbours(current, false):
				if next not in reached and grid_manager.is_within_grid(next):
					# skip over cells containing terrain
					if client_manager.match_state.grid_array[next.x][next.y] not in blocked_list:
						# if the square isn't blocked by a unit (take freed/taken squares into account)
						if (client_manager.match_state.grid_array[next.x][next.y] in [0] || next in spaces_freed) && next not in spaces_taken:
							frontier.append([next, distance + 1])
							# because Godot does not have Sets, manually check before adding to reached:
							if next not in reached:
								reached.append(next)

	# do not include the origin square in legal squares
	reached.erase(origin)
	
	return reached

func get_context_name() -> String:
	return "Drummer_Mode"

func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# Clear the existing square highlights
	grid_manager.remove_tile_highlights()
	
	# Destroy this context (flag false) if player clicks on an ineligible unit
	if unit_data not in self.eligible_units:
		return false
	
	# Pass new unit selection up to Client_Manager
	client_manager.set_selected_unit(unit_data)
	
	# Reset empty square click tolerance
	empty_square_tolerance = 0
	
	# Highlight the legal move squares for ONLY the selected unit
	var legal_squares = get_legal_squares(unit_data)
	grid_manager.highlight_march_squares(legal_squares)
	
	# Return true to indicate to Client_Manager that this action has been handled
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# If the player has not selected a unit, and they click an empty space, treat
	# it as a desire to cancel the order
	if client_manager.selected_unit == null:
		# Incremement a tolerance of empty square clicks before cancelling
		empty_square_tolerance += 1
		
		if empty_square_tolerance >= 3:
			return false
	
	return true

func pressed_confirm() -> bool:
	if submittable_moves.size() == 0:
		# TO-DO: Display a message to the user to indicate that they have not selected any units
		return true
	
	# Restore Drummer selection
	client_manager.set_selected_unit(drummer_unit)
	
	client_manager.submit_action_drummer_ability(submittable_moves)
	return true

func pressed_cancel() -> bool:
	# Abort this context
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	if client_manager.selected_unit == null:
		return false
	
	if unit_data.instance_id != client_manager.selected_unit.instance_id:
		return false
	
	if unit_data not in self.eligible_units:
		return false
		
	if unit_data in completed_units:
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
		assert(false, "ERROR: Attempted to drop unit during Drummer Order, but unit was not eligible to move!")
		return false
	
	if unit_data in self.completed_units:
		assert(false, "ERROR: Attempted to drop unit during Drummer Order, but unit had already moved!")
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
	
	# Enable the Confirm button, now that a target has been selected
	ui_manager.disable_confirm_button(false)

	# Make Unit Prefab into a Ghost and move to new position
	grid_manager.draw_unit_as_ghost(unit_data, target_coords)
	# THIS IS NAUGHTY
	client_manager.server_facade.submit_ghost_event(unit_data.instance_id, target_coords)
	
	# Clear the selection and highlights, and recheck all eligibilities
	client_manager.clear_selection()
	grid_manager.remove_tile_highlights()
	get_eligible_units_and_highlight()
	
	# Return true to flag that the action was handled
	return true

func toggle_grid() -> bool:
	# No behaviour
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
