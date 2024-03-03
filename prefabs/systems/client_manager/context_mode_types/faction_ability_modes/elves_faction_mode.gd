extends Context_Mode
class_name Elves_Faction_Mode

var completed_units : Array = []
var spaces_freed : Array = []
var spaces_taken : Array = []

var legal_squares = []

var submittable_moves : Array = [] # schema { 'unit': Unit, 'new_pos': Vector2 }

func _init(client_manager : Node2D, grid_manager : Node2D, ui_manager : CanvasLayer):
	super(client_manager, grid_manager, ui_manager)

	ui_manager.set_tooltip_constant("Teleport up to 3 friendly units onto objectives, then press Confirm.")

	# Update legal squares once on init, and then after each ghost move
	legal_squares = get_legal_squares()
	
	highlight_eligible_units()
	
	# Show Confirm / Cancel, but disable Confirm button until at least one teleport is made
	ui_manager.enable_cancel_confirm_buttons(0, 5)
	ui_manager.disable_confirm_button(true)

func highlight_eligible_units():
	var highlight_squares = []

	for prefab in grid_manager.units_container.get_children():
		if prefab.unit_data.player_index == client_manager.match_state.active_player:
			highlight_squares.append(prefab.unit_data.grid_xy)
	
	grid_manager.highlight_healing_squares(highlight_squares)

func get_legal_squares():
	var legal_squares = []
	for objective in client_manager.match_state.scenario.objectives:
		for square in objective.all_squares:
			var grid_space_value = client_manager.match_state.grid_array[square.x][square.y]
			
			# Skip over grid spaces containing a unit
			if grid_space_value is Unit && square not in spaces_freed:
				continue
			
			# Skip over grid spaces containing terrain
			if grid_space_value in ["BT", "OT"]:
				continue
			
			# Skip over grid spaces containing a ghost
			if square in spaces_taken:
				continue
			
			# Finally, add the square to legal squares
			legal_squares.append(square)
	
	return legal_squares

func get_context_name() -> String:
	return "Elves_Faction_Mode"
	
func unit_clicked(unit_data : Unit, coords : Vector2) -> bool:
	# Only allow 3 teleports
	if completed_units.size() >= 3:
		return true
	
	# Do not allow selection of enemy units
	if unit_data.player_index != client_manager.match_state.active_player:
		# No behaviour
		return true
	
	# Clear the existing square highlights
	grid_manager.remove_tile_highlights()
	
	# Destroy this context (flag false) if player clicks on an ineligible unit
	if unit_data in completed_units:
		return false
	
	# Pass new unit selection up to Client_Manager
	client_manager.set_selected_unit(unit_data)
	
	# Highlight legal teleport squares
	grid_manager.highlight_march_squares(self.legal_squares)
	
	return true

func empty_square_clicked(grid_xy : Vector2) -> bool:
	# No behaviour
	return true

func pressed_confirm() -> bool:
	if submittable_moves.size() == 0:
		# TO-DO: Display a message to the user to indicate that they have not selected any units
		return true
	
	client_manager.clear_selection()
	
	client_manager.submit_action_elves_ability(submittable_moves)
	return true

func pressed_cancel() -> bool:
	# Abort context
	return false

func ok_to_drag(unit_data : Unit) -> bool:
	if client_manager.selected_unit == null:
		return false
	
	if unit_data.instance_id != client_manager.selected_unit.instance_id:
		return false
	
	if unit_data in completed_units:
		return false
	
	# Only allow dragging within the grid
	if !grid_manager.is_within_grid(grid_manager.grid_xy_from_mouse()):
		return false
	
	return true

func dragged_unit_dropped(unit_data : Unit, coords : Vector2) -> bool:
	# No behaviour if dropped unit isn't selected unit (shouldn't occur)
	if !(unit_data == client_manager.selected_unit):
		return true
	
	if unit_data in completed_units:
		return true
	
	var target_coords = grid_manager.grid_xy_from_mouse()
	if target_coords not in legal_squares:
		grid_manager.remove_tile_highlights()
		client_manager.clear_selection()
		grid_manager.redraw_all_units(true) # Preserve ghosts
		highlight_eligible_units()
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
	
	self.legal_squares = get_legal_squares()
	highlight_eligible_units()
	
	return true
	
func toggle_grid() -> bool:
	# No behaviour
	return true

func cleanup():
	grid_manager.redraw_all_units(false)
	# THIS IS NAUGHTY
	client_manager.server_facade.submit_cancel_ghost_event()

	grid_manager.remove_tile_highlights()
	ui_manager.disable_cancel_confirm_buttons()
